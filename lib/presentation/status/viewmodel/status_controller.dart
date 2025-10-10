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
  final String userAvatar;
  final String mediaUrl;
  final String mediaType; // 'image' or 'video'
  final Timestamp createdAt;
  final Timestamp expiresAt;

  StatusModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.mediaUrl,
    required this.mediaType,
    required this.createdAt,
    required this.expiresAt,
  });

  factory StatusModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StatusModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userAvatar: data['userAvatar'] ?? '',
      mediaUrl: data['mediaUrl'] ?? '',
      mediaType: data['mediaType'] ?? 'image',
      createdAt: data['createdAt'] ?? Timestamp.now(),
      expiresAt: data['expiresAt'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'userAvatar': userAvatar,
        'mediaUrl': mediaUrl,
        'mediaType': mediaType,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'expiresAt': expiresAt.millisecondsSinceEpoch,
      };

  factory StatusModel.fromJson(Map<String, dynamic> json) => StatusModel(
        id: json['id'] ?? '',
        userId: json['userId'] ?? '',
        userName: json['userName'] ?? '',
        userAvatar: json['userAvatar'] ?? '',
        mediaUrl: json['mediaUrl'] ?? '',
        mediaType: json['mediaType'] ?? 'image',
        createdAt: Timestamp.fromMillisecondsSinceEpoch(json['createdAt']),
        expiresAt: Timestamp.fromMillisecondsSinceEpoch(json['expiresAt']),
      );
}

class StatusController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final box = GetStorage(); // local storage

  final RxList<StatusModel> statuses = <StatusModel>[].obs;
  final RxInt currentIndex = 0.obs;
  final RxBool isUploading = false.obs;
  final RxBool isLoading = false.obs;

  VideoPlayerController? videoController;
  final RxBool isVideoInitialized = false.obs;

  final String statusesCollection = 'statuses';
  final int storyTTLHours = 24;

  StreamSubscription<QuerySnapshot>? _statusSubscription;

  @override
  void onInit() {
    super.onInit();
    _loadCachedStatuses(); // Load from local cache immediately
    _startListeningToActiveStatuses(); // then start realtime updates
  }

  @override
  void onClose() {
    _disposeVideo();
    _statusSubscription?.cancel();
    super.onClose();
  }

  /// Load locally cached statuses first for fast UI
  void _loadCachedStatuses() {
    final cached = box.read<List>('cached_statuses');
    if (cached != null) {
      try {
        final list = cached.map((e) => StatusModel.fromJson(Map<String, dynamic>.from(e))).toList();
        statuses.assignAll(list);
        if (statuses.isNotEmpty) {
          _maybeInitVideoForCurrent();
        }
      } catch (_) {}
    }
  }

  /// Save list to cache
  void _cacheStatuses(List<StatusModel> list) {
    final jsonList = list.map((s) => s.toJson()).toList();
    box.write('cached_statuses', jsonList);
  }

  /// Upload file (image or video) to Firebase Storage and create Firestore status document
  Future<void> publishStatus(File mediaFile, String mediaType, {String? optionalText}) async {
    final user = _auth.currentUser;
    if (user == null) {
      Get.snackbar('Error', 'User not authenticated');
      return;
    }

    isUploading.value = true;
    try {
      final timestamp = DateTime.now();
      final expiresAt = timestamp.add(Duration(hours: storyTTLHours));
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
        'expiresAt': Timestamp.fromDate(expiresAt),
      });

      Get.snackbar('Success', 'Status uploaded');
    } catch (e) {
      Get.snackbar('Error', 'Failed to upload: $e');
    } finally {
      isUploading.value = false;
    }
  }

  /// Real-time listener + caching
  void _startListeningToActiveStatuses() {
    final now = Timestamp.fromDate(DateTime.now());
    isLoading.value = true;

    _statusSubscription = _firestore
        .collection(statusesCollection)
        .where('expiresAt', isGreaterThan: now)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .listen((snapshot) {
      final list = snapshot.docs.map((d) => StatusModel.fromDoc(d)).toList();
      statuses.assignAll(list);
      _cacheStatuses(list); // ✅ save to local cache
      isLoading.value = false;

      if (currentIndex.value >= statuses.length) currentIndex.value = 0;
      _maybeInitVideoForCurrent();
    }, onError: (err) {
      isLoading.value = false;
      Get.snackbar('Error', 'Failed to load statuses: $err');
    });
  }

  Future<void> _maybeInitVideoForCurrent() async {
    _disposeVideo();
    if (statuses.isEmpty) return;
    final current = statuses[currentIndex.value];
    if (current.mediaType == 'video') {
      try {
        isVideoInitialized.value = false;
        videoController = VideoPlayerController.network(current.mediaUrl);
        await videoController!.initialize();
        videoController!.setLooping(true);
        await videoController!.play();
        isVideoInitialized.value = true;
      } catch (e) {
        Get.snackbar('Error', 'Video load failed: $e');
      }
    }
  }

  void _disposeVideo() {
    try {
      videoController?.pause();
      videoController?.dispose();
      videoController = null;
      isVideoInitialized.value = false;
    } catch (_) {}
  }

  Future<void> setCurrentIndex(int i) async {
    if (i < 0 || i >= statuses.length) return;
    currentIndex.value = i;
    await _maybeInitVideoForCurrent();
  }
}
