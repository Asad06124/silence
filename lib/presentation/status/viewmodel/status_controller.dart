// lib/presentation/status/viewmodel/status_controller.dart

import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:video_player/video_player.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';
import 'dart:convert';

class StatusModel {
  final String id;
  final String userId;
  final String userName;
  final String profileImage;
  final String mediaUrl;
  final String mediaType;
  final Timestamp createdAt;
  final List<String> viewedBy;
  final List<String> likes;

  StatusModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.profileImage,
    required this.mediaUrl,
    required this.mediaType,
    required this.createdAt,
    required this.viewedBy,
    required this.likes,
  });

  factory StatusModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StatusModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      profileImage: data['profileImage'] ?? '',
      mediaUrl: data['mediaUrl'] ?? '',
      mediaType: data['mediaType'] ?? 'image',
      createdAt: data['createdAt'] ?? Timestamp.now(),
      viewedBy: List<String>.from(data['viewedBy'] ?? []),
      likes: List<String>.from(data['likes'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'profileImage': profileImage,
        'mediaUrl': mediaUrl,
        'mediaType': mediaType,
        'createdAt': createdAt,
        'viewedBy': viewedBy,
        'likes': likes,
      };

  factory StatusModel.fromJson(Map<String, dynamic> json) => StatusModel(
        id: json['id'] ?? '',
        userId: json['userId'] ?? '',
        userName: json['userName'] ?? '',
        profileImage: json['profileImage'] ?? '',
        mediaUrl: json['mediaUrl'] ?? '',
        mediaType: json['mediaType'] ?? 'image',
        createdAt: json['createdAt'] is Timestamp
            ? json['createdAt']
            : Timestamp.fromMillisecondsSinceEpoch(json['createdAt'] ?? Timestamp.now().millisecondsSinceEpoch),
        viewedBy: List<String>.from(json['viewedBy'] ?? []),
        likes: List<String>.from(json['likes'] ?? []),
      );
}

class StatusController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final box = GetStorage();

  final RxList<StatusModel> flatStatuses = <StatusModel>[].obs;
  final RxList<List<StatusModel>> groupedStatuses = <List<StatusModel>>[].obs;
  final RxInt groupIndex = 0.obs;
  final RxInt itemIndex = 0.obs;
  final RxBool isUploading = false.obs;
  final RxBool isLoading = false.obs;
  VideoPlayerController? videoController;
  final RxBool isVideoInitialized = false.obs;
  final RxBool isStatusScreenActive = false.obs;
  bool _isNavigating = false;

  final String statusesCollection = 'statuses';
  final int storyTTLHours = 24;

  StreamSubscription<QuerySnapshot>? _statusSubscription;
  Timer? _imageTimer;
  final int imageDisplaySeconds = 5;

  @override
  void onInit() {
    super.onInit();
    _loadCachedStatuses();
    _startListeningToActiveStatuses();
    if (kDebugMode) {
      print('   - [StatusController] Initialized');
    }
  }

  @override
  void onClose() {
    // called when controller is disposed
    cancelImageTimer();
    // disposeVideo is async but we call it here without await (safe final cleanup happens elsewhere)
    disposeVideo();
    _clearCachedMedia();
    _statusSubscription?.cancel();
    if (kDebugMode) {
      print('   - [StatusController] Closed');
    }
    super.onClose();
  }

  void _loadCachedStatuses() {
    final cached = box.read<List>('cached_statuses');
    if (cached != null) {
      try {
        final list = cached.map((e) => StatusModel.fromJson(Map<String, dynamic>.from(e))).toList();
        flatStatuses.assignAll(list);
        _regroupAndApply(list);
        if (kDebugMode) {
          print('   - [StatusController] Loaded ${list.length} cached statuses');
        }
      } catch (e) {
        if (kDebugMode) {
          print('   - [Cache Load Error] $e');
        }
      }
    }
  }

  void _cacheStatuses(List<StatusModel> list) {
    final jsonList = list.map((s) => s.toJson()).toList();
    box.write('cached_statuses', jsonList);
  }

  Future<void> _clearCachedMedia() async {
    try {
      final directory = await getTemporaryDirectory();
      final dir = Directory(directory.path);
      await for (var entity in dir.list(recursive: false)) {
        if (entity is File && entity.path.contains('status_media_')) {
          try {
            await entity.delete();
            if (kDebugMode) {
              print('   - [Media Cache] Cleared cached file: ${entity.path}');
            }
          } catch (e) {
            if (kDebugMode) print('   - [Media Cache Delete Error] $e');
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('   - [Media Cache Clear Error] $e');
      }
    }
  }

  Future<void> publishStatus(File mediaFile, String mediaType, {String? optionalText}) async {
    final user = _auth.currentUser;
    if (user == null) {
      Get.snackbar('Error', 'User not authenticated');
      return;
    }

    isUploading.value = true;
    try {
      final timestamp = DateTime.now();
      final path = 'statuses/${user.uid}/${timestamp.millisecondsSinceEpoch}_${mediaFile.path.split('/').last}';
      final ref = _storage.ref().child(path);

      final uploadTask = ref.putFile(mediaFile);
      final snapshot = await uploadTask.whenComplete(() => null);
      final downloadUrl = await snapshot.ref.getDownloadURL();

      String userName = user.displayName ?? '';
      String userAvatar = '';
      try {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists) {
          final data = doc.data()!;
          userName = data['name'] ?? userName;
          userAvatar = data['profileImage'] ?? userAvatar;
        }
      } catch (e) {
        if (kDebugMode) {
          print('   - [User Data Fetch Error] $e');
        }
      }

      await _firestore.collection(statusesCollection).add({
        'userId': user.uid,
        'userName': userName,
        'profileImage': userAvatar,
        'mediaUrl': downloadUrl,
        'mediaType': mediaType,
        'text': optionalText ?? '',
        'createdAt': Timestamp.fromDate(timestamp),
        'viewedBy': [],
        'likes': [],
      });

      Get.snackbar('Success', 'Status uploaded');
      if (kDebugMode) {
        print('   - [StatusController] Status uploaded: $downloadUrl');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to upload: $e');
      if (kDebugMode) {
        print('   - [Status Upload Error] $e');
      }
    } finally {
      isUploading.value = false;
    }
  }

  void _startListeningToActiveStatuses() {
    isLoading.value = true;

    _statusSubscription = _firestore
        .collection(statusesCollection)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .listen((snapshot) {
      final now = DateTime.now();
      final list = snapshot.docs
          .map((d) => StatusModel.fromDoc(d))
          .where((status) => now.difference(status.createdAt.toDate()).inHours < storyTTLHours)
          .toList();

      flatStatuses.assignAll(list);
      _cacheStatuses(list);
      _regroupAndApply(list);
      isLoading.value = false;
      if (kDebugMode) {
        print('   - [StatusController] Loaded ${list.length} active statuses');
      }
    }, onError: (err) {
      isLoading.value = false;
      Get.snackbar('Error', 'Failed to load statuses: $err');
      if (kDebugMode) {
        print('   - [Status Stream Error] $err');
      }
    });
  }

  void _regroupAndApply(List<StatusModel> list) {
    final Map<String, List<StatusModel>> map = {};
    for (final s in list) {
      map.putIfAbsent(s.userId, () => []).add(s);
    }

    final grouped = map.values.toList();

    final currentUid = _auth.currentUser?.uid ?? '';
    grouped.sort((a, b) {
      if (a.isNotEmpty && a[0].userId == currentUid) return -1;
      if (b.isNotEmpty && b[0].userId == currentUid) return 1;
      return 0;
    });

    groupedStatuses.assignAll(grouped);

    if (groupIndex.value >= groupedStatuses.length) groupIndex.value = 0;
    if (groupedStatuses.isEmpty) {
      itemIndex.value = 0;
    } else {
      final currentGroup = groupedStatuses[groupIndex.value];
      if (itemIndex.value >= currentGroup.length) itemIndex.value = 0;
    }

    if (isStatusScreenActive.value) {
      // safe init (we don't await here because regroup can be called from stream handler)
      _maybeInitMediaForCurrent();
    }
    if (kDebugMode) {
      print('   - [StatusController] Regrouped statuses, groups: ${grouped.length}, current groupIndex: ${groupIndex.value}, itemIndex: ${itemIndex.value}');
    }
  }

  Future<String> _getLocalMediaPath(String url) async {
    final directory = await getTemporaryDirectory();
    final hash = md5.convert(utf8.encode(url)).toString();
    return '${directory.path}/status_media_$hash';
  }

  /// Downloads media to a local cached file if possible.
  /// Returns the local file path if download succeeded, otherwise returns the original URL.
  Future<String> _cacheMedia(String url) async {
    final localPath = await _getLocalMediaPath(url);
    final file = File(localPath);
    if (await file.exists()) {
      if (kDebugMode) {
        print('   - [Media Cache] Using cached media: $localPath');
      }
      return localPath;
    }

    try {
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 12));
      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);
        if (kDebugMode) {
          print('   - [Media Cache] Downloaded and cached media: $localPath');
        }
        return localPath;
      } else {
        if (kDebugMode) {
          print('   - [Media Cache] Server returned ${response.statusCode}, fallback to network URL');
        }
        return url;
      }
    } catch (e) {
      if (kDebugMode) {
        print('   - [Media Cache Error] $e');
      }
      // fallback to original URL on any error
      return url;
    }
  }

  /// Synchronous listener wrapper for video controller.
  /// We avoid making this `async` to prevent subtle re-entrancy issues in the video_player callbacks.
  void _videoListener() {
    try {
      final controller = videoController;
      if (controller == null) return;
      if (!controller.value.isInitialized) return;

      final atEnd = controller.value.position >= controller.value.duration;
      final isPlaying = controller.value.isPlaying;
      if (atEnd && !isPlaying) {
        // remove listener to avoid re-entry, then navigate to next
        try {
          controller.removeListener(_videoListener);
        } catch (_) {}
        if (kDebugMode) print('   - [Video Listener] Video ended, navigating to next');
        // call next but don't await here (keeps listener synchronous)
        next();
      }
    } catch (e) {
      if (kDebugMode) print('   - [Video Listener Error] $e');
    }
  }

  /// Fully dispose existing video controller and clear flags.
  Future<void> disposeVideo() async {
    if (videoController != null) {
      try {
        final controller = videoController!;
        // detach early to avoid listener being called during disposal
        try {
          controller.removeListener(_videoListener);
        } catch (_) {}
        // set to null first to avoid races
        videoController = null;
        isVideoInitialized.value = false;
        // pause/stop and dispose safely
        try {
          await controller.pause();
        } catch (_) {}
        try {
          await controller.dispose();
        } catch (e) {
          if (kDebugMode) print('   - [Video Disposal Error] dispose failed: $e');
        }
        if (kDebugMode) {
          print('   - [Video Disposal] Fully disposed video controller');
        }
      } catch (e) {
        if (kDebugMode) print('   - [Video Disposal Error] $e');
      }
    }
  }

  /// Public cancellation method used by UI (keeps semantics you expect).
  void cancelImageTimer() {
    if (_imageTimer != null) {
      try {
        _imageTimer!.cancel();
      } catch (_) {}
      _imageTimer = null;
      if (kDebugMode) {
        print('   - [Image Timer] Cancelled');
      }
    }
  }

  Future<bool> _tryInitializeVideo(String path, bool preferLocal) async {
    final isRemote = path.startsWith('http://') || path.startsWith('https://');
    final shouldUseLocal = !isRemote && preferLocal;

    try {
      // Ensure previous controller is fully disposed
      if (videoController != null) {
        await disposeVideo();
      }

      if (shouldUseLocal) {
        final f = File(path);
        if (!await f.exists()) {
          if (kDebugMode) print('   - [Video Init] Local file not found, will try network fallback');
          return await _tryInitializeVideo(path, false);
        }
        videoController = VideoPlayerController.file(f);
      } else {
        videoController = VideoPlayerController.networkUrl(Uri.parse(path));
      }

      // initialize with timeout
      final completer = Completer<void>();
      late Timer timeoutTimer;
      timeoutTimer = Timer(const Duration(seconds: 12), () {
        if (!completer.isCompleted) completer.completeError(Exception('Video init timeout'));
      });

      // Run initialize and complete the completer when done
      unawaited(videoController!.initialize().then((_) {
        if (!completer.isCompleted) completer.complete();
      }).catchError((err) {
        if (!completer.isCompleted) completer.completeError(err);
      }));

      await completer.future;
      timeoutTimer.cancel();

      // set it up
      videoController!.setLooping(false);
      try {
        videoController!.addListener(_videoListener);
      } catch (_) {}
      try {
        await videoController!.play();
      } catch (_) {}

      isVideoInitialized.value = true;
      if (kDebugMode) {
        print('   - [Video Init] Video initialized successfully (${shouldUseLocal ? 'local' : 'network'}): $path');
      }
      return true;
    } catch (e) {
      try {
        await disposeVideo();
      } catch (_) {}
      isVideoInitialized.value = false;
      if (kDebugMode) {
        print('   - [Video Init Error] Initialization failed for ($path): $e');
      }
      return false;
    }
  }

  Future<void> _maybeInitMediaForCurrent() async {
    if (!isStatusScreenActive.value) {
      if (kDebugMode) {
        print('   - [StatusController] Skipping media init: StatusScreen not active');
      }
      return;
    }

    if (_isNavigating) {
      if (kDebugMode) {
        print('   - [StatusController] Skipping media init: already navigating');
      }
      return;
    }

    _isNavigating = true;
    isLoading.value = true;

    // Cancel any timers and dispose prior video (await disposal)
    cancelImageTimer();
    await disposeVideo();

    if (groupedStatuses.isEmpty) {
      isLoading.value = false;
      _isNavigating = false;
      if (kDebugMode) print('   - [StatusController] No statuses, returning');
      Get.back();
      return;
    }

    final currentGroup = groupedStatuses[groupIndex.value];
    if (currentGroup.isEmpty) {
      isLoading.value = false;
      _isNavigating = false;
      if (kDebugMode) print('   - [StatusController] Current group empty, returning');
      Get.back();
      return;
    }

    final current = currentGroup[itemIndex.value];

    try {
      if (current.mediaType == 'video') {
        final cachedOrUrl = await _cacheMedia(current.mediaUrl);
        final isLocalCandidate = !(cachedOrUrl.startsWith('http://') || cachedOrUrl.startsWith('https://'));
        bool initialized = false;

        if (isLocalCandidate) {
          initialized = await _tryInitializeVideo(cachedOrUrl, true);
        }

        if (!initialized) {
          initialized = await _tryInitializeVideo(current.mediaUrl, false);
        }

        if (!initialized) {
          Get.snackbar('Error', 'Failed to load video');
          if (kDebugMode) print('   - [StatusController] Video failed to initialize for ${current.mediaUrl}');
        }
      } else {
        _imageTimer = Timer(Duration(seconds: imageDisplaySeconds), () {
          next();
        });
        if (kDebugMode) {
          print('   - [Image Init] Displaying image: ${current.mediaUrl}');
        }
      }

      // mark viewed (if not owner)
      final uid = _auth.currentUser?.uid;
      if (uid != null && current.userId != uid && !current.viewedBy.contains(uid)) {
        try {
          await _firestore.collection(statusesCollection).doc(current.id).update({
            'viewedBy': FieldValue.arrayUnion([uid]),
          });
          if (kDebugMode) {
            print('   - [Status View Update] Marked status ${current.id} as viewed by $uid');
          }
        } catch (e) {
          if (kDebugMode) {
            print('   - [Status View Update Error] $e');
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('   - [Media Init Error] $e');
      }
    } finally {
      isLoading.value = false;
      _isNavigating = false;
    }
  }

  Future<void> next() async {
    if (_isNavigating || !isStatusScreenActive.value) {
      if (kDebugMode) {
        print('   - [StatusController] Skipping next: Navigating or StatusScreen not active');
      }
      return;
    }
    _isNavigating = true;

    // cancel and dispose previous
    cancelImageTimer();
    await disposeVideo();

    if (groupedStatuses.isEmpty) {
      _isNavigating = false;
      Get.back();
      isStatusScreenActive.value = false;
      if (kDebugMode) {
        print('   - [Navigation] No statuses, returning to InboxScreen');
      }
      return;
    }

    final currentGroup = groupedStatuses[groupIndex.value];
    if (itemIndex.value < currentGroup.length - 1) {
      itemIndex.value++;
    } else {
      if (groupIndex.value < groupedStatuses.length - 1) {
        groupIndex.value++;
        itemIndex.value = 0;
      } else {
        _isNavigating = false;
        Get.back();
        isStatusScreenActive.value = false;
        if (kDebugMode) {
          print('   - [Navigation] No more statuses, returning to InboxScreen');
        }
        return;
      }
    }

    // initialize new media
    await _maybeInitMediaForCurrent();
    if (kDebugMode) {
      print('   - [Navigation] Navigated to next: groupIndex=${groupIndex.value}, itemIndex=${itemIndex.value}');
    }
    _isNavigating = false;
  }

  Future<void> previous() async {
    if (_isNavigating || !isStatusScreenActive.value) {
      if (kDebugMode) {
        print('   - [StatusController] Skipping previous: Navigating or StatusScreen not active');
      }
      return;
    }
    _isNavigating = true;

    cancelImageTimer();
    await disposeVideo();

    if (groupedStatuses.isEmpty) {
      _isNavigating = false;
      Get.back();
      isStatusScreenActive.value = false;
      if (kDebugMode) {
        print('   - [Navigation] No statuses, returning to InboxScreen');
      }
      return;
    }

    if (itemIndex.value > 0) {
      itemIndex.value--;
    } else {
      if (groupIndex.value > 0) {
        groupIndex.value--;
        final previousGroup = groupedStatuses[groupIndex.value];
        itemIndex.value = previousGroup.length - 1;
      } else {
        itemIndex.value = 0;
      }
    }

    await _maybeInitMediaForCurrent();
    if (kDebugMode) {
      print('   - [Navigation] Navigated to previous: groupIndex=${groupIndex.value}, itemIndex=${itemIndex.value}');
    }
    _isNavigating = false;
  }

  Future<void> goTo(int gIndex, int iIndex) async {
    if (_isNavigating) {
      if (kDebugMode) {
        print('   - [StatusController] Skipping goTo: Already navigating');
      }
      return;
    }
    if (gIndex < 0 || gIndex >= groupedStatuses.length) {
      if (kDebugMode) {
        print('   - [StatusController] Invalid groupIndex: $gIndex');
      }
      return;
    }
    final group = groupedStatuses[gIndex];
    if (iIndex < 0 || iIndex >= group.length) {
      if (kDebugMode) {
        print('   - [StatusController] Invalid itemIndex: $iIndex for groupIndex: $gIndex');
      }
      return;
    }

    _isNavigating = true;
    cancelImageTimer();
    await disposeVideo();
    groupIndex.value = gIndex;
    itemIndex.value = iIndex;
    isStatusScreenActive.value = true;
    await _maybeInitMediaForCurrent();
    if (kDebugMode) {
      print('   - [Navigation] Navigated to groupIndex=$gIndex, itemIndex=$iIndex');
    }
    _isNavigating = false;
  }

  int currentGroupLength() {
    if (groupedStatuses.isEmpty) return 0;
    return groupedStatuses[groupIndex.value].length;
  }

  StatusModel? currentStatus() {
    if (groupedStatuses.isEmpty) return null;
    final group = groupedStatuses[groupIndex.value];
    if (group.isEmpty) return null;
    return group[itemIndex.value];
  }

  Future<void> deleteStatus(String statusId) async {
    try {
      final docRef = _firestore.collection(statusesCollection).doc(statusId);
      final doc = await docRef.get();
      if (doc.exists && doc.data()!['userId'] == _auth.currentUser?.uid) {
        try {
          await _storage.refFromURL(doc.data()!['mediaUrl']).delete();
        } catch (e) {
          if (kDebugMode) print('   - [Delete] Error deleting media from storage: $e');
        }
        await docRef.delete();
        Get.snackbar('Success', 'Status deleted');
        if (kDebugMode) {
          print('   - [StatusController] Status deleted: $statusId');
        }

        // After deletion, adapt indexes safely
        if (groupedStatuses.isNotEmpty && groupIndex.value < groupedStatuses.length) {
          final currentGroup = groupedStatuses[groupIndex.value];
          if (itemIndex.value >= currentGroup.length - 1) {
            if (groupIndex.value < groupedStatuses.length - 1) {
              groupIndex.value++;
              itemIndex.value = 0;
              await _maybeInitMediaForCurrent();
            } else {
              Get.back();
              isStatusScreenActive.value = false;
              if (kDebugMode) {
                print('   - [StatusController] No more statuses after deletion, returning to InboxScreen');
              }
            }
          } else {
            itemIndex.value++;
            await _maybeInitMediaForCurrent();
          }
        } else {
          Get.back();
          isStatusScreenActive.value = false;
          if (kDebugMode) {
            print('   - [StatusController] No statuses left, returning to InboxScreen');
          }
        }
      } else {
        Get.snackbar('Error', 'Unauthorized or status not found');
        if (kDebugMode) {
          print('   - [StatusController] Delete failed: Unauthorized or status not found');
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete status: $e');
      if (kDebugMode) {
        print('   - [Delete Status Error] $e');
      }
    }
  }
Future<void> initializeVideo(String url) async {
  try {
    disposeVideo(); // if you do this already
    videoController = VideoPlayerController.network(url);

    await videoController!.initialize();
    videoController!.setLooping(true);
    videoController!.play();

    isVideoInitialized.value = true;
  } catch (e) {
    debugPrint('Error initializing video: $e');
    isVideoInitialized.value = false;
  }
}

  Future<void> likeStatus(String statusId) async {
    final user = _auth.currentUser;
    if (user == null) {
      Get.snackbar('Error', 'User not authenticated');
      return;
    }

    try {
      final docRef = _firestore.collection(statusesCollection).doc(statusId);
      final doc = await docRef.get();
      if (doc.exists) {
        final currentLikes = List<String>.from(doc.data()!['likes'] ?? []);
        if (currentLikes.contains(user.uid)) {
          await docRef.update({
            'likes': FieldValue.arrayRemove([user.uid]),
          });
          Get.snackbar('Success', 'Status unliked');
          if (kDebugMode) {
            print('   - [StatusController] Status unliked: $statusId');
          }
        } else {
          await docRef.update({
            'likes': FieldValue.arrayUnion([user.uid]),
          });
          Get.snackbar('Success', 'Status liked');
          if (kDebugMode) {
            print('   - [StatusController] Status liked: $statusId');
          }
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to like/unlike status: $e');
      if (kDebugMode) {
        print('   - [Like Status Error] $e');
      }
    }
  }
}
