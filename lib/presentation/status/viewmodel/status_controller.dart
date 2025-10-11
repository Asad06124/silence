// lib/presentation/status/viewmodel/status_controller.dart
import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:video_player/video_player.dart';

class StatusModel {
  final String id;
  final String userId;
  final String userName;
  final String profileImage;
  final String mediaUrl;
  final String mediaType; // 'image' or 'video'
  final Timestamp createdAt;

  StatusModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.profileImage,
    required this.mediaUrl,
    required this.mediaType,
    required this.createdAt,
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
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'profileImage': profileImage,
        'mediaUrl': mediaUrl,
        'mediaType': mediaType,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory StatusModel.fromJson(Map<String, dynamic> json) => StatusModel(
        id: json['id'] ?? '',
        userId: json['userId'] ?? '',
        userName: json['userName'] ?? '',
        profileImage: json['profileImage'] ?? '',
        mediaUrl: json['mediaUrl'] ?? '',
        mediaType: json['mediaType'] ?? 'image',
        createdAt: Timestamp.fromMillisecondsSinceEpoch(json['createdAt']),
      );
}

class StatusController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final box = GetStorage();

  // Flat list (all active statuses in last 24h) kept for caching/reference
  final RxList<StatusModel> flatStatuses = <StatusModel>[].obs;

  // Grouped statuses by user: represents story groups; each inner list is one user's statuses
  final RxList<List<StatusModel>> groupedStatuses = <List<StatusModel>>[].obs;

  // indices: userGroupIndex (outer) and itemIndex (inner)
  final RxInt groupIndex = 0.obs;
  final RxInt itemIndex = 0.obs;

  // loading states
  final RxBool isUploading = false.obs;
  final RxBool isLoading = false.obs;

  // video controller for the current item
  VideoPlayerController? videoController;
  final RxBool isVideoInitialized = false.obs;

  final String statusesCollection = 'statuses';
  final int storyTTLHours = 24; // hours to keep a status active

  StreamSubscription<QuerySnapshot>? _statusSubscription;
  Timer? _imageTimer; // auto-advance timer for images

  // image display duration in seconds (configurable)
  final int imageDisplaySeconds = 5;

  @override
  void onInit() {
    super.onInit();
    _loadCachedStatuses();
    _startListeningToActiveStatuses();
  }

  @override
  void onClose() {
    _cancelImageTimer();
    _disposeVideo();
    _statusSubscription?.cancel();
    super.onClose();
  }

  // ---------- CACHING ----------
  void _loadCachedStatuses() {
    final cached = box.read<List>('cached_statuses');
    if (cached != null) {
      try {
        final list = cached
            .map((e) => StatusModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        flatStatuses.assignAll(list);
        _regroupAndApply(list);
      } catch (_) {}
    }
  }

  void _cacheStatuses(List<StatusModel> list) {
    final jsonList = list.map((s) => s.toJson()).toList();
    box.write('cached_statuses', jsonList);
  }


  

  // ---------- UPLOAD ----------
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
      } catch (_) {}

      await _firestore.collection(statusesCollection).add({
        'userId': user.uid,
        'userName': userName,
        'userAvatar': userAvatar,
        'mediaUrl': downloadUrl,
        'mediaType': mediaType,
        'text': optionalText ?? '',
        'createdAt': Timestamp.fromDate(timestamp),
      });

      Get.snackbar('Success', 'Status uploaded');
    } catch (e) {
      Get.snackbar('Error', 'Failed to upload: $e');
    } finally {
      isUploading.value = false;
    }
  }

  // ---------- REALTIME LISTENING & GROUPING ----------
  void _startListeningToActiveStatuses() {
    isLoading.value = true;

    // Listen to all statuses ordered by createdAt; we'll filter by last 24h locally and group by user
    _statusSubscription = _firestore
        .collection(statusesCollection)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .listen((snapshot) {
      final now = DateTime.now();

      final list = snapshot.docs
          .map((d) => StatusModel.fromDoc(d))
          .where((status) {
            final created = status.createdAt.toDate();
            return now.difference(created).inHours < storyTTLHours;
          })
          .toList();

      flatStatuses.assignAll(list);

      // cache
      _cacheStatuses(list);

      // regroup by user and set default indices
      _regroupAndApply(list);

      isLoading.value = false;
    }, onError: (err) {
      isLoading.value = false;
      Get.snackbar('Error', 'Failed to load statuses: $err');
    });
  }

  void _regroupAndApply(List<StatusModel> list) {
    // Group statuses by userId preserving order (createdAt ascending)
    final Map<String, List<StatusModel>> map = {};
    for (final s in list) {
      map.putIfAbsent(s.userId, () => []).add(s);
    }

    final grouped = map.values.toList();

    groupedStatuses.assignAll(grouped);

    // If current indices are out-of-range after update, clamp them
    if (groupIndex.value >= groupedStatuses.length) groupIndex.value = 0;
    if (groupedStatuses.isEmpty) {
      itemIndex.value = 0;
    } else {
      final currentGroup = groupedStatuses[groupIndex.value];
      if (itemIndex.value >= currentGroup.length) itemIndex.value = 0;
    }

    // init media for the currently selected item
    _maybeInitMediaForCurrent();
  }

  // ---------- MEDIA (video/image) HANDLING ----------
  Future<void> _maybeInitMediaForCurrent() async {
    _cancelImageTimer();
    _disposeVideo();

    if (groupedStatuses.isEmpty) return;

    final currentGroup = groupedStatuses[groupIndex.value];
    if (currentGroup.isEmpty) return;

    final current = currentGroup[itemIndex.value];

    if (current.mediaType == 'video') {
      try {
        isVideoInitialized.value = false;
        videoController = VideoPlayerController.network(current.mediaUrl);
        await videoController!.initialize();
        videoController!.setLooping(false); // play once; when finished we move to next
        videoController!.play();
        isVideoInitialized.value = true;

        // advance when video ends
        videoController!.addListener(_videoListener);
      } catch (e) {
        isVideoInitialized.value = false;
        Get.snackbar('Error', 'Video load failed: $e');
      }
    } else {
      // image: start auto-advance timer
      _imageTimer = Timer(Duration(seconds: imageDisplaySeconds), () {
        next(); // auto-advance after display time
      });
    }
  }

  void _videoListener() {
    if (videoController == null) return;
    final controller = videoController!;
    if (!controller.value.isInitialized) return;
    // If video finished playing, advance to next
    if (controller.value.position >= controller.value.duration && !controller.value.isPlaying) {
      // stop listening and advance
      controller.removeListener(_videoListener);
      next();
    }
  }

  void _disposeVideo() {
    try {
      if (videoController != null) {
        try {
          videoController!.removeListener(_videoListener);
        } catch (_) {}
        videoController!.pause();
        videoController!.dispose();
      }
    } catch (_) {}
    videoController = null;
    isVideoInitialized.value = false;
  }

  void _cancelImageTimer() {
    if (_imageTimer != null) {
      _imageTimer!.cancel();
      _imageTimer = null;
    }
  }

  

  // ---------- NAVIGATION: next / previous ----------
  /// Move to next item (inside same group). If last item in group -> go to next group.
  Future<void> next() async {
    _cancelImageTimer();
    _disposeVideo();

    if (groupedStatuses.isEmpty) return;

    final currentGroup = groupedStatuses[groupIndex.value];
    if (itemIndex.value < currentGroup.length - 1) {
      itemIndex.value++;
    } else {
      // move to next group
      if (groupIndex.value < groupedStatuses.length - 1) {
        groupIndex.value++;
        itemIndex.value = 0;
      } else {
        // reached very end — close screen by default (like stories)
        Get.back();
        return;
      }
    }
    await _maybeInitMediaForCurrent();
  }

  /// Move to previous item. If at first item in group -> move to previous group's last item.
  Future<void> previous() async {
    _cancelImageTimer();
    _disposeVideo();

    if (groupedStatuses.isEmpty) return;

    if (itemIndex.value > 0) {
      itemIndex.value--;
    } else {
      if (groupIndex.value > 0) {
        groupIndex.value--;
        final previousGroup = groupedStatuses[groupIndex.value];
        itemIndex.value = previousGroup.length - 1;
      } else {
        // at very first item — maybe close or do nothing
        // we'll just stay at first
        itemIndex.value = 0;
      }
    }
    await _maybeInitMediaForCurrent();
  }



  // helper: go to specific group & item (used when tapping user strip etc)
  Future<void> goTo(int gIndex, int iIndex) async {
    if (gIndex < 0 || gIndex >= groupedStatuses.length) return;
    final group = groupedStatuses[gIndex];
    if (iIndex < 0 || iIndex >= group.length) return;
    _cancelImageTimer();
    _disposeVideo();
    groupIndex.value = gIndex;
    itemIndex.value = iIndex;
    await _maybeInitMediaForCurrent();
  }

  // optional: get current group length (used by UI)
  int currentGroupLength() {
    if (groupedStatuses.isEmpty) return 0;
    return groupedStatuses[groupIndex.value].length;
  }

  // optional: convenience to get current StatusModel
  StatusModel? currentStatus() {
    if (groupedStatuses.isEmpty) return null;
    final group = groupedStatuses[groupIndex.value];
    if (group.isEmpty) return null;
    return group[itemIndex.value];
  }
}
