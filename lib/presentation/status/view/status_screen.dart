import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/status/viewmodel/status_controller.dart';
import 'package:video_player/video_player.dart';

class StatusScreen extends StatefulWidget {
  const StatusScreen({super.key});

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> {
  final StatusController controller = Get.put(StatusController());

  @override
  void initState() {
    super.initState();
    // optionally fetch once if you don't want real-time: controller.fetchActiveStatusesOnce();
  }

  @override
  void dispose() {
    Get.delete<StatusController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.statuses.isEmpty) {
          return const Center(
            child: Text(
              'No active statuses',
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        final current = controller.statuses[controller.currentIndex.value];

        Widget mediaWidget;
        if (current.mediaType == 'video' && controller.isVideoInitialized.value && controller.videoController != null) {
          mediaWidget = SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: controller.videoController!.value.size.width,
                height: controller.videoController!.value.size.height,
                child: VideoPlayerWidget(controller.videoController!),
              ),
            ),
          );
        } else {
          mediaWidget = Positioned.fill(
            child: Image.network(
              current.mediaUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Center(child: Text('Failed to load', style: TextStyle(color: Colors.white))),
            ),
          );
        }

        return Stack(
          children: [
            // Full-screen media (image/video)
            Positioned.fill(child: mediaWidget),

            // Overlay
            Positioned.fill(
              child: Container(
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
            ),

            // Progress indicators
            Positioned(
              top: 50.h,
              left: 20.w,
              right: 20.w,
              child: Row(
                children: List.generate(
                  controller.statuses.length,
                  (index) {
                    final isFilled = index <= controller.currentIndex.value;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2.w),
                        child: Container(
                          height: 4.h,
                          decoration: BoxDecoration(
                            color: isFilled ? const Color(0xFFE5E7EB) : const Color(0xFFE5E7EB).withOpacity(0.4),
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Top user info
            Positioned(
              top: 80.h,
              left: 10.w,
              right: 10.w,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                    onPressed: () => Get.back(),
                  ),
                  SizedBox(width: 2.w),
                  CircleAvatar(
                    radius: 24.r,
                    backgroundImage: current.userAvatar.isNotEmpty ? NetworkImage(current.userAvatar) as ImageProvider : const AssetImage('assets/images/user_profile.png'),
                    backgroundColor: AppColors.primary.withOpacity(0.5),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(current.userName, style: TextStyle(color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold)),
                        Text(
                          _formatTimeAgo(current.createdAt.toDate()),
                          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14.sp),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_vert, color: Colors.white, size: 28),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            // Bottom story text
            Positioned(
              left: 20.w,
              right: 20.w,
              bottom: 120.h,
              child: Text(
                '', // you can add a 'text' field and display: current.text
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  fontSize: 18.sp,
                  height: 31.59 / 20.31,
                  color: Colors.white,
                ),
                textAlign: TextAlign.start,
              ),
            ),

            // Bottom action icons
            Positioned(
              right: 20.w,
              bottom: 40.h,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32.r,
                    backgroundColor: const Color(0x33000000),
                    child: SvgPicture.asset('assets/icons/like_button.svg', colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn), height: 28.h, width: 28.w),
                  ),
                  SizedBox(width: 10.w),
                  CircleAvatar(
                    radius: 32.r,
                    backgroundColor: const Color(0x33000000),
                    child: SvgPicture.asset('assets/icons/left_share.svg', colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn), height: 25.h, width: 25.w),
                  ),
                  SizedBox(width: 10.w),
                  CircleAvatar(
                    radius: 32.r,
                    backgroundColor: const Color(0x33000000),
                    child: SvgPicture.asset('assets/icons/right_share.svg', colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn), height: 25.h, width: 25.w),
                  ),
                ],
              ),
            ),
          ],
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

/// Simple wrapper to use VideoPlayerController in a widget tree
class VideoPlayerWidget extends StatefulWidget {
  final VideoPlayerController controller;
  const VideoPlayerWidget(this.controller, {super.key});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_listener);
  }

  void _listener() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    return AspectRatio(aspectRatio: widget.controller.value.aspectRatio, child: VideoPlayer(widget.controller));
  }
}
