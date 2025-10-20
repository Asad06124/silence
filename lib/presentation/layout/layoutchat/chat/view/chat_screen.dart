import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/Get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:silence/core/constants/sign_language_type.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/layout/layoutchat/chat/custom_sign_keyboard.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/chat_controller.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/keyboard_controller.dart';
import 'package:silence/presentation/widgets/language_selection_dialogue.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'dart:developer' as developer;

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    final otherUid = args['otherUid'] as String? ?? '';
    final iconScrollController = ScrollController();

    developer.log(
      'ChatScreen initialized with otherUid: $otherUid',
      name: 'ChatScreen',
    );
    String formatMessagePreview(String message, String type) {
      if (type == 'image') {
        return 'Photo';
      } else if (type == 'video') {
        return 'Video';
      }
      return message; // leave icon untouched
    }

    final ChatController controller = Get.put(
      ChatController(otherUid: otherUid),
      tag: otherUid,
    );
    final SignKeyboardController signKeyboardController = Get.put(
      SignKeyboardController(),
    );

    // Scroll to the latest message when messages load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.messages.isNotEmpty) {
        controller.scrollController.jumpTo(
          controller.scrollController.position.maxScrollExtent,
        );
        developer.log('Scrolled to latest message', name: 'ChatScreen');
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          /// HEADER
          Obx(() {
            final other = controller.otherUser.value;
            return Container(
              width: double.infinity,
              height: 110.h,
              padding: EdgeInsets.only(
                left: 16.w,
                right: 16.w,
                top: 39.h,
                bottom: 12.h,
              ),
              decoration: BoxDecoration(color: AppColors.primary),
              child: Row(
                children: [
                  /// Back Button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),

                  /// Avatar with online dot
                  Stack(
                    children: [
                      ClipOval(
                        child: SizedBox(
                          width: 44.r,
                          height: 44.r,
                          child: CachedNetworkImage(
                            imageUrl: other?.profileImage ?? '',
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.0,
                              ),
                            ),
                            errorWidget: (context, url, error) =>
                                Container(), // Removed static image
                          ),
                        ),
                      ),
                      if (other?.isOnline == true)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: CircleAvatar(
                              radius: 8.r,
                              backgroundColor: const Color(0xFF4ADE80),
                              child: SvgPicture.asset(
                                "assets/icons/hand_icon.svg",
                                color: Colors.white,
                                width: 10.w,
                                height: 10.h,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(width: 12.w),

                  /// Name + Status
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        other?.name ?? 'Loading...',
                        style: GoogleFonts.poppins(
                          fontSize: 17.82.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 7.w),
                      Row(
                        children: [
                          SvgPicture.asset(
                            "assets/icons/hand_icon.svg",
                            width: 12.w,
                            height: 12.h,
                            color: other?.isOnline == true
                                ? const Color(0xFF86EFAC)
                                : const Color(0xFFBDBDBD),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            other == null
                                ? 'Loading...'
                                : (other.isOnline
                                      ? 'Online'
                                      : (other.lastSeen != null
                                            ? 'Last seen ${_formatLastSeen(other.lastSeen!)}'
                                            : 'Unknown')),
                            style: GoogleFonts.poppins(
                              fontSize: 13.36.sp,
                              fontWeight: FontWeight.w500,
                              color: other?.isOnline == true
                                  ? const Color(0xFF86EFAC)
                                  : const Color(0xFFD1D5DB),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),

          /// DATE BAR
          Obx(() {
            final date = controller.currentDate.value;
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  date != null
                      ? _formatDateHeader(date)
                      : 'Today, ${_humanReadableDate(DateTime.now())}',
                  style: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w400,
                    fontSize: 13.84.sp,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ),
            );
          }),

          /// CHAT LIST
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.messages.isEmpty) {
                return const Center(child: Text('No messages yet'));
              }

              // Scroll to bottom after messages are loaded
              WidgetsBinding.instance.addPostFrameCallback((_) {
                controller.scrollToBottom();
              });

              return ListView.builder(
                controller: controller.scrollController,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  return VisibilityDetector(
                    key: Key('message_$index'),
                    onVisibilityChanged: (info) {
                      if (info.visibleFraction > 0.5) {
                        final firstVisibleIndex = index - 1 >= 0
                            ? index - 1
                            : index;
                        controller.updateCurrentDate(firstVisibleIndex);
                        developer.log(
                          'Visibility changed for index $index: ${info.visibleFraction}, updating date to ${controller.currentDate.value}',
                          name: 'ChatScreen',
                        );
                      }
                    },
                    child:
                        controller.messages[index].senderId ==
                            controller.currentUid
                        ? SenderTile(
                            name: 'You',
                            message: controller.messages[index].text,
                            time: _formatTime(
                              controller.messages[index].timestamp,
                            ),
                            isSeen: controller.messages[index].isRead,
                            type: controller.messages[index].type,
                          )
                        : ReceiverTile(
                            name: controller.otherUser.value?.name ?? 'User',
                            message: controller.messages[index].text,
                            time: _formatTime(
                              controller.messages[index].timestamp,
                            ),
                            type: controller.messages[index].type,
                          ),
                  );
                },
              );
            }),
          ),

          /// BOTTOM BAR
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 22.h),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFF3E8FF))),
            ),
            child: Row(
              children: [
                /// + Button (Gallery Picker)
                GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        title: Text(
                          'Select Media',
                          style: GoogleFonts.poppins(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              leading: Icon(
                                Icons.image,
                                color: AppColors.primary,
                                size: 24.sp,
                              ),
                              title: Text(
                                'Photo',
                                style: GoogleFonts.poppins(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                              onTap: () async {
                                Navigator.pop(context);
                                try {
                                  final picker = ImagePicker();
                                  final file = await picker.pickImage(
                                    source: ImageSource.gallery,
                                  );
                                  if (file != null) {
                                    await controller.sendMediaMessage(
                                      file,
                                      'image',
                                    );
                                    developer.log(
                                      'Photo selected and sent',
                                      name: 'ChatScreen',
                                    );
                                  } else {
                                    Get.snackbar(
                                      'Cancelled',
                                      'No photo selected',
                                    );
                                  }
                                } catch (e) {
                                  Get.snackbar(
                                    'Error',
                                    'Failed to select photo: $e',
                                  );
                                  developer.log(
                                    'Error selecting photo: $e',
                                    name: 'ChatScreen',
                                  );
                                }
                              },
                            ),
                            ListTile(
                              leading: Icon(
                                Icons.videocam,
                                color: AppColors.primary,
                                size: 24.sp,
                              ),
                              title: Text(
                                'Video',
                                style: GoogleFonts.poppins(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                              onTap: () async {
                                Navigator.pop(context);
                                try {
                                  final picker = ImagePicker();
                                  final file = await picker.pickVideo(
                                    source: ImageSource.gallery,
                                  );
                                  if (file != null) {
                                    await controller.sendMediaMessage(
                                      file,
                                      'video',
                                    );
                                    developer.log(
                                      'Video selected and sent',
                                      name: 'ChatScreen',
                                    );
                                  } else {
                                    Get.snackbar(
                                      'Cancelled',
                                      'No video selected',
                                    );
                                  }
                                } catch (e) {
                                  Get.snackbar(
                                    'Error',
                                    'Failed to select video: $e',
                                  );
                                  developer.log(
                                    'Error selecting video: $e',
                                    name: 'ChatScreen',
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.poppins(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  child: Icon(Icons.add, color: AppColors.primary, size: 29.sp),
                ),
                SizedBox(width: 10.w),

                /// Typing Box
                Expanded(
                  child: Obx(
                    () => Container(
                      height: 52.h,
                      padding: EdgeInsets.symmetric(horizontal: 18.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(1000.r),
                        border: Border.all(
                          color: const Color(0xFFF3E8FF),
                          width: 1.15,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              controller:
                                  signKeyboardController.iconScrollController,
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Text input
                                  SizedBox(
                                    width: 200.w, // Adjustable width for text
                                    child: TextField(
                                      controller: controller.inputController,
                                      decoration: InputDecoration(
                                        hintText:
                                            signKeyboardController
                                                .selectedIcons
                                                .isEmpty
                                            ? 'Type your message...'
                                            : '',
                                        border: InputBorder.none,
                                      ),
                                    ),
                                  ),
                                  // Icons inside the text field area
                                  if (signKeyboardController
                                      .selectedIcons
                                      .isNotEmpty)
                                    Row(
                                      children: signKeyboardController
                                          .selectedIcons
                                          .map(
                                            (icon) => Padding(
                                              padding: EdgeInsets.only(
                                                left: 4.w,
                                              ),
                                              child: icon,
                                            ),
                                          )
                                          .toList(),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          // Hand icon inside the text field area
                          GestureDetector(
                            onTap: () {
                              signKeyboardController.toggleSignKeyboard();
                              if (signKeyboardController
                                  .isSignKeyboardVisible
                                  .value) {
                                FocusScope.of(
                                  context,
                                ).unfocus(); // Hide system keyboard
                              }
                            },
                            onLongPress: () {
                              final scrollOffset = controller
                                  .scrollController
                                  .offset; // Save scroll position
                              showDialog(
                                context: context,
                                builder: (_) => LanguageSelectionDialog(
                                  onLanguageSelected: (SignLanguageType type) {
                                    signKeyboardController.switchLanguage(type);
                                    FocusScope.of(
                                      context,
                                    ).unfocus(); // Hide text keyboard after language change
                                    Navigator.pop(context);
                                    // Restore scroll position
                                    Future.delayed(
                                      const Duration(milliseconds: 300),
                                      () {
                                        controller.scrollController.jumpTo(
                                          scrollOffset,
                                        );
                                      },
                                    );
                                  },
                                ),
                              );
                            },
                            child: Padding(
                              padding: EdgeInsets.only(left: 8.w),
                              child: SvgPicture.asset(
                                "assets/icons/hand_icon.svg",
                                width: 20.w,
                                height: 20.h,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),

                /// Send button
                GestureDetector(
                  onTap: () async {
                    if (signKeyboardController.selectedIcons.isNotEmpty) {
                      await signKeyboardController.sendIconsIfAny(otherUid);
                    } else {
                      controller.sendTextMessage();
                    }
                  },
                  child: CircleAvatar(
                    radius: 20.r,
                    backgroundColor: AppColors.primary,
                    child: SvgPicture.asset(
                      "assets/icons/send_icon.svg",
                      width: 20.w,
                      height: 20.h,
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// Sign Language Keyboard
          Obx(() {
            return signKeyboardController.isSignKeyboardVisible.value
                ? const SignLanguageKeyboard()
                : const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  static String _formatTime(DateTime t) {
    final hour = t.hour;
    final minute = t.minute.toString().padLeft(2, '0');
    final suffix = hour >= 12 ? 'PM' : 'AM';
    final h = hour % 12 == 0 ? 12 : hour % 12;
    return '$h:$minute $suffix';
  }

  static String _formatLastSeen(DateTime d) {
    final now = DateTime.now();
    final diff = now.difference(d);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} minutes ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  static String _formatDateHeader(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(d.year, d.month, d.day);
    final diff = today.difference(messageDate).inDays;

    if (diff == 0) return 'Today, ${_humanReadableDate(d)}';
    if (diff == 1) return 'Yesterday, ${_humanReadableDate(d)}';
    return '${_humanReadableDate(d)}, ${d.year}';
  }

  static String _humanReadableDate(DateTime d) {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[d.month - 1]} ${d.day}';
  }
}

// ... (keep MediaViewerScreen, ReceiverTile, SenderTile unchanged)
/// FULL-SCREEN MEDIA VIEWER
class MediaViewerScreen extends StatefulWidget {
  final String url;
  final String type;

  const MediaViewerScreen({super.key, required this.url, required this.type});

  @override
  State<MediaViewerScreen> createState() => _MediaViewerScreenState();
}

class _MediaViewerScreenState extends State<MediaViewerScreen> {
  VideoPlayerController? _videoController;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.type == 'video') {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.url))
        ..initialize()
            .then((_) {
              if (mounted) {
                setState(() {
                  _isInitialized = true;
                });
              }
            })
            .catchError((e) {
              developer.log(
                'Error initializing video: $e',
                name: 'MediaViewerScreen',
              );
              Get.snackbar('Error', 'Failed to load video');
            });
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: widget.type == 'image'
                ? CachedNetworkImage(
                    imageUrl: widget.url,
                    fit: BoxFit.contain,
                    placeholder: (context, url) => const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error, color: Colors.white, size: 40),
                  )
                : _isInitialized && _videoController != null
                ? AspectRatio(
                    aspectRatio: _videoController!.value.aspectRatio,
                    child: VideoPlayer(_videoController!),
                  )
                : const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
          ),
          if (widget.type == 'video' && _isInitialized)
            Center(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    if (_videoController!.value.isPlaying) {
                      _videoController!.pause();
                    } else {
                      _videoController!.play();
                    }
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    shape: BoxShape.circle,
                  ),
                  padding: EdgeInsets.all(10.w),
                  child: Icon(
                    _videoController!.value.isPlaying
                        ? Icons.pause
                        : Icons.play_arrow,
                    color: Colors.white,
                    size: 60.sp,
                  ),
                ),
              ),
            ),
          Positioned(
            top: 40.h,
            left: 16.w,
            child: IconButton(
              icon: Icon(Icons.close, color: Colors.white, size: 30.sp),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// RECEIVER MESSAGE TILE
/// RECEIVER MESSAGE TILE
class ReceiverTile extends StatelessWidget {
  final String name;
  final String message;
  final String time;
  final String type;

  const ReceiverTile({
    super.key,
    required this.name,
    required this.message,
    required this.time,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 222.w,
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18.r),
              topRight: Radius.circular(18.r),
              bottomRight: Radius.circular(18.r),
              bottomLeft: Radius.circular(9.r),
            ),
            border: Border(
              left: BorderSide(color: AppColors.primary, width: 4.w),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SvgPicture.asset(
                    "assets/icons/hand_icon.svg",
                    width: 16.w,
                    height: 16.h,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    name,
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.w500,
                      fontSize: 13.84.sp,
                      color: AppColors.primary,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 9.h),
              if (type == 'text')
                Text(
                  message,
                  style: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w400,
                    fontSize: 16.15.sp,
                    color: Colors.black,
                    height: 1.0,
                  ),
                )
              else if (type == 'icon')
                Wrap(
                  spacing: 4.w,
                  runSpacing: 4.h,
                  children: message.split(',').map((id) {
                    final parts = id.split('_');
                    if (parts.length == 2) {
                      return Image.asset(
                        'assets/signs/${parts[0]}/${parts[1]}.webp',
                        width: 40.w,
                        height: 40.h,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          print(
                            'Error loading asset for id: $id, error: $error',
                          ); // Debug log
                          return const Icon(Icons.error, color: Colors.red);
                        },
                      );
                    }
                    return const SizedBox.shrink(); // Fallback for invalid format
                  }).toList(),
                )
              else
                GestureDetector(
                  onTap: () {
                    Get.to(() => MediaViewerScreen(url: message, type: type));
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      type == 'image'
                          ? CachedNetworkImage(
                              imageUrl: message,
                              width: 100.w,
                              height: 100.h,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.error),
                            )
                          : Container(
                              width: 100.w,
                              height: 100.h,
                              color: Colors.grey[300],
                              child: const Icon(
                                Icons.videocam,
                                color: Colors.black,
                                size: 40,
                              ),
                            ),
                      if (type == 'video')
                        Icon(
                          Icons.play_circle_outline,
                          color: Colors.white.withOpacity(0.8),
                          size: 40.sp,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: 4.h),
        Padding(
          padding: EdgeInsets.only(left: 8.w),
          child: Text(
            time,
            style: TextStyle(fontSize: 10.sp, color: Colors.grey),
          ),
        ),
        SizedBox(height: 12.h),
      ],
    );
  }
}

/// SENDER MESSAGE TILE
class SenderTile extends StatelessWidget {
  final String name;
  final String message;
  final String time;
  final bool isSeen;
  final String type;

  const SenderTile({
    super.key,
    required this.name,
    required this.message,
    required this.time,
    required this.isSeen,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            width: 304.w,
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18.r),
                topRight: Radius.circular(18.r),
                bottomRight: Radius.circular(9.r),
                bottomLeft: Radius.circular(18.r),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      "assets/icons/hand_icon.svg",
                      width: 16.w,
                      height: 16.h,
                      color: Colors.white,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      name,
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w500,
                        fontSize: 13.84.sp,
                        color: Colors.white,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                if (type == 'text')
                  Text(
                    message,
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.w400,
                      fontSize: 16.15.sp,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  )
                else if (type == 'icon')
                  Wrap(
                    spacing: 4.w,
                    runSpacing: 4.h,
                    children: message.split(',').map((id) {
                      final parts = id.split('_');
                      if (parts.length == 2) {
                        return Image.asset(
                          'assets/signs/${parts[0]}/${parts[1]}.webp',
                          width: 40.w,
                          height: 40.h,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            print(
                              'Error loading asset for id: $id, error: $error',
                            ); // Debug log
                            return const Icon(Icons.error, color: Colors.red);
                          },
                        );
                      }
                      return const SizedBox.shrink(); // Fallback for invalid format
                    }).toList(),
                  )
                else
                  GestureDetector(
                    onTap: () {
                      Get.to(() => MediaViewerScreen(url: message, type: type));
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        type == 'image'
                            ? CachedNetworkImage(
                                imageUrl: message,
                                width: 100.w,
                                height: 100.h,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => const Center(
                                  child: CircularProgressIndicator(),
                                ),
                                errorWidget: (context, url, error) =>
                                    const Icon(Icons.error),
                              )
                            : Container(
                                width: 100.w,
                                height: 100.h,
                                color: Colors.grey[300],
                                child: const Icon(
                                  Icons.videocam,
                                  color: Colors.black,
                                  size: 40,
                                ),
                              ),
                        if (type == 'video')
                          Icon(
                            Icons.play_circle_outline,
                            color: Colors.white.withOpacity(0.8),
                            size: 40.sp,
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: 4.h),
        Padding(
          padding: EdgeInsets.only(right: 8.w),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                time,
                style: TextStyle(fontSize: 10.sp, color: Colors.grey),
              ),
              SizedBox(width: 4.w),
              Icon(
                isSeen ? Icons.done_all_rounded : Icons.done_rounded,
                size: 16.sp,
                color: isSeen ? AppColors.primary : Colors.grey,
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
      ],
    );
  }
}
