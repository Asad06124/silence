import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/status/viewmodel/status_controller.dart';
import 'package:video_player/video_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';

class StatusScreen extends StatefulWidget {
  const StatusScreen({super.key});

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> {
  final StatusController controller = Get.find<StatusController>();
  final currentUid = FirebaseAuth.instance.currentUser!.uid;
  final GetStorage box = GetStorage();
  final Duration cacheDuration = const Duration(days: 3);

  @override
  void initState() {
    super.initState();
    controller.isStatusScreenActive.value = true;
    controller.disposeVideo();
    controller.cancelImageTimer();
    _cleanupOldCache();

    final arguments = Get.arguments;
    if (kDebugMode) print('   - [StatusScreen Init] Arguments: $arguments');

    if (arguments != null && arguments['userId'] != null) {
      final userId = arguments['userId'] as String;
      final groupIndex = controller.groupedStatuses.indexWhere(
        (group) => group.isNotEmpty && group[0].userId == userId,
      );
      if (groupIndex != -1) {
        controller.goTo(groupIndex, 0);
      } else {
        controller.goTo(0, 0);
      }
    } else {
      controller.goTo(0, 0);
    }
  }

  @override
  void dispose() {
    controller.isStatusScreenActive.value = false;
    controller.disposeVideo();
    controller.cancelImageTimer();
    super.dispose();
  }

  Future<void> _cleanupOldCache() async {
    try {
      final keys = box.getKeys();
      final now = DateTime.now();

      for (final key in keys) {
        final data = box.read(key);
        if (data is Map &&
            data.containsKey('path') &&
            data.containsKey('timestamp')) {
          final ts = DateTime.tryParse(data['timestamp']);
          if (ts != null && now.difference(ts) > cacheDuration) {
            final file = File(data['path']);
            if (file.existsSync()) {
              await file.delete();
            }
            await box.remove(key);
          }
        }
      }

      if (kDebugMode) print('✅ Old cached files cleaned successfully.');
    } catch (e) {
      if (kDebugMode) print('⚠️ Cache cleanup failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.groupedStatuses.isEmpty) {
          return const Center(
            child: Text(
              'No active statuses',
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        final groupIndex = controller.groupIndex.value;
        final itemIndex = controller.itemIndex.value;
        final currentGroup = controller.groupedStatuses[groupIndex];
        final current = currentGroup[itemIndex];

        Widget mediaWidget;

        if (current.mediaType == 'video') {
          // Trigger video initialization
          WidgetsBinding.instance.addPostFrameCallback((_) {
            controller.tryInitializeVideo(current.mediaUrl, true);
          });

          mediaWidget = Obx(() {
            if (!controller.isVideoInitialized.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (controller.isVideoFailed.value) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Failed to load video',
                      style: TextStyle(color: Colors.white),
                    ),
                    ElevatedButton(
                      onPressed: () => controller.tryInitializeVideo(
                        current.mediaUrl,
                        false,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            if (controller.videoController != null) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width,
                    height: MediaQuery.of(context).size.height,
                    child: AspectRatio(
                      aspectRatio: controller.videoController!.value.aspectRatio
                          .clamp(0.5, 2.0),
                      child: VideoPlayerWidget(controller.videoController!),
                    ),
                  ),
                  if (controller.videoController!.value.isBuffering)
                    const CircularProgressIndicator(),
                ],
              );
            }
            return const Center(child: CircularProgressIndicator());
          });
        } else {
          mediaWidget = FutureBuilder<String>(
            future: controller.cacheMedia(current.mediaUrl),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasData &&
                  File(snapshot.data!).existsSync()) {
                return Image.file(
                  File(snapshot.data!),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                );
              } else {
                return CachedNetworkImage(
                  imageUrl: current.mediaUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  placeholder: (context, url) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) {
                    if (kDebugMode)
                      print(
                        '   - [StatusScreen] Image load error: $error, URL: $url',
                      );
                    return const Center(
                      child: Text(
                        'Failed to load image',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  },
                );
              }
            },
          );
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            final w = MediaQuery.of(context).size.width;
            final dx = details.globalPosition.dx;
            if (dx < w * 0.4) {
              controller.previous();
            } else {
              controller.next();
            }
          },
          child: Stack(
            children: [
              mediaWidget,
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black26,
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black38,
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 50.h,
                left: 20.w,
                right: 20.w,
                child: Row(
                  children: List.generate(currentGroup.length, (index) {
                    final isFilled = index <= itemIndex;
                    return Flexible(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2.w),
                        child: Container(
                          height: 4.h,
                          decoration: BoxDecoration(
                            color: isFilled
                                ? const Color(0xFFE5E7EB)
                                : const Color(0xFFE5E7EB).withOpacity(0.4),
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              Positioned(
                top: 80.h,
                left: 10.w,
                right: 10.w,
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        controller.isStatusScreenActive.value = false;
                        Get.back();
                      },
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    SizedBox(width: 2.w),
                    ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: current.profileImage.isNotEmpty
                            ? current.profileImage
                            : '', // fallback handled below
                        placeholder: (context, url) => Container(
                          width: 48.r,
                          height: 48.r,
                          color: AppColors.primary.withOpacity(0.5),
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (context, url, error) => Image.asset(
                          'assets/images/user_profile.png',
                          width: 48.r,
                          height: 48.r,
                          fit: BoxFit.cover,
                        ),
                        width: 48.r,
                        height: 48.r,
                        fit: BoxFit.cover,
                      ),
                    ),

                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            current.userName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _formatTimeAgo(current.createdAt.toDate()),
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (current.userId == currentUid)
                      PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_vert,
                          color: Colors.white,
                          size: 28,
                        ),
                        onSelected: (value) {
                          if (value == 'delete') {
                            controller.deleteStatus(current.id);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete Status'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              Positioned(
                right: 20.w,
                bottom: 40.h,
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => controller.likeStatus(current.id),
                      child: CircleAvatar(
                        radius: 32.r,
                        backgroundColor: const Color(0x33000000),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              'assets/icons/like_button.svg',
                              colorFilter: ColorFilter.mode(
                                current.likes.contains(currentUid)
                                    ? Colors.red
                                    : Colors.white,
                                BlendMode.srcIn,
                              ),
                              height: 28.h,
                              width: 28.w,
                            ),
                            Text(
                              current.likes.length.toString(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    GestureDetector(
                      onTap: controller.previous,
                      child: CircleAvatar(
                        radius: 32.r,
                        backgroundColor: const Color(0x33000000),
                        child: SvgPicture.asset(
                          'assets/icons/left_share.svg',
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                          height: 25.h,
                          width: 25.w,
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    GestureDetector(
                      onTap: controller.next,
                      child: CircleAvatar(
                        radius: 32.r,
                        backgroundColor: const Color(0x33000000),
                        child: SvgPicture.asset(
                          'assets/icons/right_share.svg',
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                          height: 25.h,
                          width: 25.w,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  String _formatTimeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} minutes ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    return '${diff.inDays} days ago';
  }
}

class VideoPlayerWidget extends StatelessWidget {
  final VideoPlayerController controller;
  const VideoPlayerWidget(this.controller, {super.key});

  @override
  Widget build(BuildContext context) {
    if (!controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    return VideoPlayer(controller);
  }
}
