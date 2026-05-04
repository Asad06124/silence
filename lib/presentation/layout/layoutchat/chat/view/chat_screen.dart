import 'dart:developer' as developer;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/Get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';
import 'package:silence/core/constants/sign_language_type.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/layout/layoutchat/chat/custom_sign_keyboard.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/chat_controller.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/keyboard_controller.dart';
import 'package:silence/presentation/layout/layoutchat/widgets/translation_selection_dialog.dart';
import 'package:silence/presentation/widgets/language_selection_dialogue.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    final otherUid = args['otherUid'] as String? ?? '';
    final iconScrollController = ScrollController();
    final FocusNode inputFocusNode = FocusNode();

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

    String formatLastSeen(DateTime lastSeen) {
      final locale =
          EasyLocalization.of(Get.context!)?.locale.languageCode ?? 'en';
      return timeago.format(lastSeen, locale: locale);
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
              height: 112.h,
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
                            errorWidget: (context, url, error) => Container(
                              width: 44.r,
                              height: 44.r,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                                color: AppColors.primary.withOpacity(0.2),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.person,
                                  size: 22.r, // smaller size
                                  color: Colors.white,
                                ),
                              ),
                            ),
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
                      SizedBox(height: 6.h), // ✅ Adds space above the name
                      Text(
                        other?.name ?? easy.tr('loading'),
                        style: GoogleFonts.poppins(
                          fontSize: 17.82.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4.w),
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
                                ? easy.tr('loading')
                                : (other.isOnline
                                      ? easy.tr('online')
                                      : (other.lastSeen != null
                                            ? easy.tr(
                                                'last_seen',
                                                args: [
                                                  formatLastSeen(
                                                    other.lastSeen!,
                                                  ),
                                                ],
                                              )
                                            : easy.tr('unknown'))),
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
                  const Spacer(),
                  Obx(() {
                    final isBlocked = controller.isBlockedByMe.value;

                    return Flexible(
                      child: PopupMenuButton<String>(
                        icon: Icon(Icons.more_vert, color: Colors.white),
                        onSelected: (value) async {
                          if (value == "block_toggle") {
                            if (isBlocked) {
                              await controller.blockService.unblockUser(
                                otherUid,
                              );
                              Get.snackbar("Success", "User unblocked");
                            } else {
                              await controller.blockService.blockUser(otherUid);
                              Get.snackbar("Success", "User blocked");
                            }
                            await controller.checkBlockStatus();
                          }

                          // if (value == "clear_chat") {
                          //   Get.defaultDialog(
                          //     title: "Clear Chat",
                          //     middleText: "Are you sure you want to clear chat?",
                          //     textConfirm: "Yes",
                          //     textCancel: "No",
                          //     onConfirm: () async {
                          //       Get.back();
                          //       await controller.clearChatForMe();
                          //     },
                          //   );
                          // }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: "block_toggle",
                            child: Text(isBlocked ? "Unblock" : "Block"),
                          ),
                          // PopupMenuItem(
                          //   value: "clear_chat",
                          //   child: Text("Clear Chat"),
                          // ),
                        ],
                      ),
                    );
                  }),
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
                  final message = controller.messages[index];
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
                    child: message.senderId == controller.currentUid
                        ? SenderTile(
                            name: 'You',
                            message: message.text,
                            messageId: message.id ?? 'msg_$index',
                            time: _formatTime(message.timestamp),
                            isSeen: message.isRead,
                            type: message.type,
                            otherUid: otherUid,
                            onTranslationSelected: (translatedText, language) {
                              controller.translationController.storeTranslation(
                                message.id ?? 'msg_$index',
                                translatedText,
                                language == 'English'
                                    ? 'en'
                                    : language == 'Arabic'
                                    ? 'ar'
                                    : language == 'Hebrew'
                                    ? 'he'
                                    : language == 'American Sign Language'
                                    ? 'asl'
                                    : language == 'Arabic Sign Language'
                                    ? 'arsl'
                                    : 'isl',
                                language == 'American Sign Language' ||
                                        language == 'Arabic Sign Language' ||
                                        language == 'Israeli Sign Language'
                                    ? 'icon'
                                    : 'text',
                              );
                              controller.update();
                            },
                          )
                        : ReceiverTile(
                            name: controller.otherUser.value?.name ?? 'User',
                            message: message.text,
                            messageId: message.id ?? 'msg_$index',
                            time: _formatTime(message.timestamp),
                            type: message.type,
                            otherUid: otherUid,
                            onTranslationSelected: (translatedText, language) {
                              controller.translationController.storeTranslation(
                                message.id ?? 'msg_$index',
                                translatedText,
                                language == 'English'
                                    ? 'en'
                                    : language == 'Arabic'
                                    ? 'ar'
                                    : language == 'Hebrew'
                                    ? 'he'
                                    : language == 'American Sign Language'
                                    ? 'asl'
                                    : language == 'Arabic Sign Language'
                                    ? 'arsl'
                                    : 'isl',
                                language == 'American Sign Language' ||
                                        language == 'Arabic Sign Language' ||
                                        language == 'Israeli Sign Language'
                                    ? 'icon'
                                    : 'text',
                              );
                              controller.update();
                            },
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
                          easy.tr('Select Media'),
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
                                easy.tr('Photo'),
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
                                      easy.tr('Cancelled'),
                                      easy.tr('No photo selected'),
                                    );
                                  }
                                } catch (e) {
                                  Get.snackbar(
                                    easy.tr('Error'),
                                    '${easy.tr('Failed to select photo:')} $e',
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
                                easy.tr('Video'),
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
                                      easy.tr('Cancelled'),
                                      easy.tr('No video selected'),
                                    );
                                  }
                                } catch (e) {
                                  Get.snackbar(
                                    easy.tr('Error'),
                                    '${easy.tr('Failed to select video:')} $e',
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
                              easy.tr('Cancel'),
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
                  child: Container(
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
                                // ✅ Keep fixed width for layout stability
                                SizedBox(
                                  width: 200.w,
                                  child: TextField(
                                    focusNode: inputFocusNode,
                                    controller: controller.inputController,
                                    maxLines: 1,
                                    textInputAction: TextInputAction.done,
                                    decoration: InputDecoration(
                                      hintText:
                                          signKeyboardController
                                              .selectedSignKeys
                                              .isEmpty
                                          ? easy.tr('Type your message...')
                                          : '',
                                      border: InputBorder.none,
                                    ),
                                  ),
                                ),

                                // ✅ Wrap icon rendering in Obx to isolate rebuilds
                                Obx(() {
                                  final icons =
                                      signKeyboardController.selectedSignKeys;
                                  if (icons.isEmpty)
                                    return const SizedBox.shrink();

                                  return Row(
                                    children: icons.map((sign) {
                                      if (sign.assetPath == '__SPACE__') {
                                        return SizedBox(width: 16.w);
                                      }
                                      return Padding(
                                        padding: EdgeInsets.only(left: 4.w),
                                        child: Image.asset(
                                          sign.assetPath,
                                          width: 40.w,
                                          height: 40.h,
                                          fit: BoxFit.contain,
                                          errorBuilder: (_, __, ___) =>
                                              const Icon(
                                                Icons.error,
                                                color: Colors.red,
                                              ),
                                        ),
                                      );
                                    }).toList(),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),

                        // Hand icon
                        GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onTap: () {
                            signKeyboardController.toggleSignKeyboard();
                            if (signKeyboardController
                                .isSignKeyboardVisible
                                .value) {
                              FocusScope.of(context).unfocus();
                            }
                          },
                          onLongPress: () {
                            final scrollOffset =
                                controller.scrollController.hasClients
                                ? controller.scrollController.offset
                                : 0.0;
                            showDialog(
                              context: context,
                              builder: (_) => LanguageSelectionDialog(
                                onLanguageSelected: (SignLanguageType type) {
                                  signKeyboardController.switchLanguage(type);
                                  FocusScope.of(context).unfocus();
                                  Navigator.pop(context);
                                  Future.delayed(
                                    const Duration(milliseconds: 300),
                                    () {
                                      if (controller
                                          .scrollController
                                          .hasClients) {
                                        controller.scrollController.jumpTo(
                                          scrollOffset,
                                        );
                                      }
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
                SizedBox(width: 10.w),

                /// Send button
                GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () async {
                    if (signKeyboardController.selectedSignKeys.isNotEmpty) {
                      await signKeyboardController.sendIconsIfAny(otherUid);
                    } else {
                      controller.sendTextMessage();
                      inputFocusNode
                          .requestFocus(); // ✅ Keeps system keyboard open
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

  static String _formatDateHeader(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(d.year, d.month, d.day);
    final diff = today.difference(messageDate).inDays;

    if (diff == 0) return '${easy.tr("today")}, ${_humanReadableDate(d)}';
    if (diff == 1) return '${easy.tr("yesterday")}, ${_humanReadableDate(d)}';
    return '${_humanReadableDate(d)}, ${d.year}';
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

  static String _formatTime(DateTime t) {
    final hour = t.hour;
    final minute = t.minute.toString().padLeft(2, '0');
    final suffix = hour >= 12 ? 'PM' : 'AM';
    final h = hour % 12 == 0 ? 12 : hour % 12;
    return '$h:$minute $suffix';
  }

  static String _humanReadableDate(DateTime d) {
    final months = [
      easy.tr('january'),
      easy.tr('february'),
      easy.tr('march'),
      easy.tr('april'),
      easy.tr('may'),
      easy.tr('june'),
      easy.tr('july'),
      easy.tr('august'),
      easy.tr('september'),
      easy.tr('october'),
      easy.tr('november'),
      easy.tr('december'),
    ];
    return '${months[d.month - 1]} ${d.day}';
  }
}

/// FULL-SCREEN MEDIA VIEWER
class MediaViewerScreen extends StatefulWidget {
  final String url;
  final String type;

  const MediaViewerScreen({super.key, required this.url, required this.type});

  @override
  State<MediaViewerScreen> createState() => _MediaViewerScreenState();
}

/// RECEIVER TILE
///
///
class ReceiverTile extends StatelessWidget {
  final String name;
  final String message;
  final String messageId;
  final String time;
  final String type;
  final String otherUid;
  final Function(String, String) onTranslationSelected;
  final Logger logger = Logger(printer: PrettyPrinter(methodCount: 2));

  ReceiverTile({
    super.key,
    required this.name,
    required this.message,
    required this.messageId,
    required this.time,
    required this.type,
    required this.otherUid,
    required this.onTranslationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final ChatController controller = Get.find<ChatController>(tag: otherUid);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onLongPress: () {
            if (type == 'text' || type == 'icon') {
              _showTranslationDialog(context, controller);
            }
          },
          child: Container(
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
                    GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: (type == 'text' || type == 'icon')
                          ? () => _showTranslationDialog(context, controller)
                          : null,
                      child: SvgPicture.asset(
                        "assets/icons/hand_icon.svg",
                        width: 17.w,
                        height: 17.h,
                      ),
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message,
                        style: TextStyle(
                          fontFamily: "Poppins",
                          fontWeight: FontWeight.w400,
                          fontSize: 16.15.sp,
                          color: Colors.black,
                          height: 1.0,
                        ),
                      ),
                      Obx(() {
                        final translatedValue = controller.translationController
                            .getTranslation(messageId);
                        final translationType = controller.translationController
                            .getTranslationType(messageId);
                        if (translatedValue == null)
                          return const SizedBox.shrink();
                        if (translationType == 'icon')
                          return _buildIconWrap(
                            translatedValue,
                            translationType!,
                          );
                        return Padding(
                          padding: EdgeInsets.only(top: 4.h),
                          child: Text(
                            translatedValue,
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w400,
                              fontSize: 14.sp,
                              color: Colors.grey,
                              height: 1.0,
                            ),
                          ),
                        );
                      }),
                      Obx(() {
                        final lang = controller.translationController
                            .getLanguage(messageId);
                        if (lang == null) return const SizedBox.shrink();
                        return Padding(
                          padding: EdgeInsets.only(top: 2.h),
                          child: Text(
                            '${easy.tr('Translated to')}: $lang',
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w400,
                              fontSize: 12.sp,
                              color: Colors.grey,
                              height: 1.0,
                            ),
                          ),
                        );
                      }),
                    ],
                  )
                else if (type == 'icon')
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildIconWrap(message, type),
                      Obx(() {
                        final translatedValue = controller.translationController
                            .getTranslation(messageId);
                        final translationType = controller.translationController
                            .getTranslationType(messageId);
                        if (translatedValue == null)
                          return const SizedBox.shrink();
                        if (translationType == 'icon')
                          return _buildIconWrap(
                            translatedValue,
                            translationType!,
                          );
                        return Padding(
                          padding: EdgeInsets.only(top: 4.h),
                          child: Text(
                            translatedValue,
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w400,
                              fontSize: 14.sp,
                              color: Colors.grey,
                              height: 1.0,
                            ),
                          ),
                        );
                      }),
                      Obx(() {
                        final lang = controller.translationController
                            .getLanguage(messageId);
                        if (lang == null) return const SizedBox.shrink();
                        return Padding(
                          padding: EdgeInsets.only(top: 2.h),
                          child: Text(
                            '${easy.tr('Translated to')}: $lang',
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w400,
                              fontSize: 12.sp,
                              color: Colors.grey,
                              height: 1.0,
                            ),
                          ),
                        );
                      }),
                    ],
                  )
                else
                  _buildMediaTile(message, type),
              ],
            ),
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

  Widget _buildIconWrap(String message, String translationType) {
    // ---------- 1. Text-only translation ----------
    if (translationType != 'icon') {
      return Text(
        message,
        style: TextStyle(
          fontFamily: "Poppins",
          fontWeight: FontWeight.w400,
          fontSize: 14.sp,
          color: Colors.grey,
          height: 1.0,
        ),
      );
    }

    // ---------- 2. Icon translation ----------
    final rawIcons = message.isEmpty
        ? []
        : message.split(',').where((id) => id.isNotEmpty).toList();
    if (rawIcons.isEmpty) return const SizedBox.shrink();

    // ---- Step 1: Group by __NEWLINE__ → list of words ----
    final List<List<String>> words = [];
    List<String> currentWord = [];

    for (var id in rawIcons) {
      if (id == '__NEWLINE__') {
        if (currentWord.isNotEmpty) {
          words.add(currentWord);
          currentWord = [];
        }
      } else {
        currentWord.add(id);
      }
    }
    if (currentWord.isNotEmpty) words.add(currentWord);

    // ---- Step 2: Detect language & RTL from first real icon ----
    final firstIcon = rawIcons.firstWhere(
      (id) => !id.startsWith('__'),
      orElse: () => 'asl_a',
    );
    final lang = firstIcon.split('_').first.toLowerCase();
    final isRtl = ['ar', 'arsl', 'he', 'isl'].contains(lang);

    // ---- Step 3: KEEP ORIGINAL ORDER → first word = first line ----
    final displayWords = words;

    // ---- Step 4: Build each word (reverse icons manually if RTL) ----
    final List<Widget> wordWidgets = displayWords.map((wordIcons) {
      final icons = isRtl ? wordIcons.reversed.toList() : wordIcons;

      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: isRtl
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: icons.map((id) {
          if (id == '__SPACE__') return SizedBox(width: 16.w);

          final parts = id.trim().split('_');
          if (parts.length < 2) {
            logger.w('Invalid icon ID: $id');
            return const Icon(Icons.error, color: Colors.red);
          }

          final language = parts[0].toLowerCase();
          final iconName = language == 'isl'
              ? id.replaceFirst('isl_', '')
              : parts.sublist(1).join('_');

          final assetPath = 'assets/keyboard/$language/$iconName.webp';

          return Image.asset(
            assetPath,
            width: 40.w,
            height: 40.h,
            fit: BoxFit.contain,
            errorBuilder: (c, e, s) =>
                const Icon(Icons.error, color: Colors.red),
          );
        }).toList(),
      );
    }).toList();

    // ---- Step 5: Stack words vertically with alignment ----
    return Align(
      alignment: isRtl ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isRtl
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: wordWidgets.asMap().entries.map((entry) {
          final widget = entry.value;
          return entry.key < wordWidgets.length - 1
              ? Column(
                  children: [
                    widget,
                    SizedBox(height: 12.h),
                  ],
                )
              : widget;
        }).toList(),
      ),
    );
  }

  Widget _buildMediaTile(String message, String type) {
    return GestureDetector(
      onTap: () => Get.to(() => MediaViewerScreen(url: message, type: type)),
      child: Stack(
        alignment: Alignment.center,
        children: [
          type == 'image'
              ? CachedNetworkImage(
                  imageUrl: message,
                  width: 100.w,
                  height: 100.h,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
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
    );
  }

  void _showTranslationDialog(BuildContext context, ChatController controller) {
    Get.dialog(
      TranslationSelectionDialog(
        messageId: messageId,
        messageText: message,
        onTranslationSelected: (translatedText, language) async {
          final langCode = language == 'English'
              ? 'en'
              : language == 'Arabic'
              ? 'ar'
              : language == 'Hebrew'
              ? 'he'
              : language == 'American Sign Language'
              ? 'asl'
              : language == 'Arabic Sign Language'
              ? 'arsl'
              : 'isl';
          try {
            if (type == 'text' && ['asl', 'arsl', 'isl'].contains(langCode)) {
              await controller.translationController.translateMessageToIcons(
                messageId,
                message,
                langCode,
              );
              final translated =
                  controller.translationController.getTranslation(messageId) ??
                  message;
              await onTranslationSelected(translated, language);
            } else if (type == 'icon' &&
                ['en', 'ar', 'he'].contains(langCode)) {
              final iconIds = message
                  .split(',')
                  .where((id) => id.isNotEmpty)
                  .toList();
              final nativeLang = iconIds.isNotEmpty
                  ? iconIds[0].startsWith('asl_')
                        ? 'en'
                        : iconIds[0].startsWith('arsl_')
                        ? 'ar'
                        : 'he'
                  : 'en';
              final nativeText = await controller.translationController
                  .translateIconsToText(iconIds, nativeLang);
              String translated;
              if (langCode == nativeLang) {
                translated = nativeText;
              } else {
                final tempMessageId =
                    'temp_${DateTime.now().millisecondsSinceEpoch}';
                await controller.translationController.translateMessage(
                  tempMessageId,
                  nativeText,
                  langCode,
                );
                translated =
                    controller.translationController.getTranslation(
                      tempMessageId,
                    ) ??
                    nativeText;
                controller.translationController.clearTranslation(
                  tempMessageId,
                );
              }
              controller.translationController.storeTranslation(
                messageId,
                translated,
                langCode,
                'text',
              );
              await onTranslationSelected(translated, language);
            } else {
              await controller.translationController.translateMessage(
                messageId,
                message,
                langCode,
              );
              final translated =
                  controller.translationController.getTranslation(messageId) ??
                  message;
              await onTranslationSelected(translated, language);
            }
            controller.update();
            logger.d(
              'Translation selected: $translatedText ($language) for messageId: $messageId',
            );
          } catch (e) {
            logger.e('Translation failed for messageId: $messageId', error: e);
            Get.snackbar('Error', 'Translation failed: $e');
          }
        },
        otherUid: otherUid,
        type: type,
      ),
    );
  }
}

class SenderTile extends StatelessWidget {
  final String name;
  final String message;
  final String messageId;
  final String time;
  final bool isSeen;
  final String type;
  final String otherUid;
  final Function(String, String) onTranslationSelected;
  final Logger logger = Logger(printer: PrettyPrinter(methodCount: 2));

  SenderTile({
    super.key,
    required this.name,
    required this.message,
    required this.messageId,
    required this.time,
    required this.isSeen,
    required this.type,
    required this.otherUid,
    required this.onTranslationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final ChatController controller = Get.find<ChatController>(tag: otherUid);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onLongPress: () {
              if (type == 'text' || type == 'icon') {
                _showTranslationDialog(context, controller);
              }
            },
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
                      GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: (type == 'text' || type == 'icon')
                            ? () => _showTranslationDialog(context, controller)
                            : null,
                        child: SvgPicture.asset(
                          "assets/icons/hand_icon.svg",
                          width: 17.w,
                          height: 17.h,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        easy.tr('you'),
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          message,
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w400,
                            fontSize: 16.15.sp,
                            color: Colors.white,
                            height: 1.0,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Obx(() {
                          final translatedValue = controller
                              .translationController
                              .getTranslation(messageId);
                          final translationType = controller
                              .translationController
                              .getTranslationType(messageId);
                          if (translatedValue == null)
                            return const SizedBox.shrink();
                          if (translationType == 'icon')
                            return _buildIconWrap(
                              translatedValue,
                              translationType!,
                            );
                          return Padding(
                            padding: EdgeInsets.only(top: 4.h),
                            child: Text(
                              translatedValue,
                              style: TextStyle(
                                fontFamily: "Poppins",
                                fontWeight: FontWeight.w400,
                                fontSize: 14.sp,
                                color: Colors.grey[300],
                                height: 1.0,
                              ),
                            ),
                          );
                        }),
                        SizedBox(height: 12.h),
                        Obx(() {
                          final lang = controller.translationController
                              .getLanguage(messageId);
                          if (lang == null) return const SizedBox.shrink();
                          return Padding(
                            padding: EdgeInsets.only(top: 2.h),
                            child: Text(
                              '${easy.tr('Translated to')}: $lang',
                              style: TextStyle(
                                fontFamily: "Poppins",
                                fontWeight: FontWeight.w400,
                                fontSize: 12.sp,
                                color: Colors.grey[300],
                                height: 1.0,
                              ),
                            ),
                          );
                        }),
                      ],
                    )
                  else if (type == 'icon')
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildIconWrap(message, type),
                        Obx(() {
                          final translatedValue = controller
                              .translationController
                              .getTranslation(messageId);
                          final translationType = controller
                              .translationController
                              .getTranslationType(messageId);
                          if (translatedValue == null)
                            return const SizedBox.shrink();
                          if (translationType == 'icon')
                            return _buildIconWrap(
                              translatedValue,
                              translationType!,
                            );
                          return Padding(
                            padding: EdgeInsets.only(top: 4.h),
                            child: Text(
                              translatedValue,
                              style: TextStyle(
                                fontFamily: "Poppins",
                                fontWeight: FontWeight.w400,
                                fontSize: 14.sp,
                                color: Colors.grey[300],
                                height: 1.0,
                              ),
                            ),
                          );
                        }),
                        Obx(() {
                          final lang = controller.translationController
                              .getLanguage(messageId);
                          if (lang == null) return const SizedBox.shrink();
                          return Padding(
                            padding: EdgeInsets.only(top: 2.h),
                            child: Text(
                              '${easy.tr('Translated to')}: $lang',
                              style: TextStyle(
                                fontFamily: "Poppins",
                                fontWeight: FontWeight.w400,
                                fontSize: 12.sp,
                                color: Colors.grey[300],
                                height: 1.0,
                              ),
                            ),
                          );
                        }),
                      ],
                    )
                  else
                    _buildMediaTile(message, type),
                ],
              ),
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

  Widget _buildIconWrap(String message, String translationType) {
    if (translationType != 'icon') {
      return Text(
        message,
        style: TextStyle(
          fontFamily: "Poppins",
          fontWeight: FontWeight.w400,
          fontSize: 14.sp,
          color: Colors.grey[300],
          height: 1.0,
        ),
      );
    }

    final rawIcons = message.isEmpty
        ? []
        : message.split(',').where((id) => id.isNotEmpty).toList();
    if (rawIcons.isEmpty) return const SizedBox.shrink();

    // Step 1: Group by __NEWLINE__ → list of words
    final List<List<String>> words = [];
    List<String> currentWord = [];

    for (var id in rawIcons) {
      if (id == '__NEWLINE__') {
        if (currentWord.isNotEmpty) {
          words.add(currentWord);
          currentWord = [];
        }
      } else {
        currentWord.add(id);
      }
    }
    if (currentWord.isNotEmpty) words.add(currentWord);

    // Step 2: Detect language from first real icon
    final firstIcon = rawIcons.firstWhere(
      (id) => !id.startsWith('__'),
      orElse: () => 'asl_a',
    );
    final lang = firstIcon.split('_').first.toLowerCase();
    final isRtl = ['ar', 'arsl', 'he', 'isl'].contains(lang);

    // Step 3: KEEP ORIGINAL ORDER → first word = first line
    final displayWords = words;

    // Step 4: Build each word (reverse icons manually if RTL)
    final List<Widget> wordWidgets = displayWords.map((wordIcons) {
      final icons = isRtl ? wordIcons.reversed.toList() : wordIcons;

      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: isRtl
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: icons.map((id) {
          if (id == '__SPACE__') return SizedBox(width: 16.w);

          final parts = id.trim().split('_');
          if (parts.length < 2) {
            logger.w('Invalid icon ID: $id');
            return const Icon(Icons.error, color: Colors.red);
          }

          final language = parts[0].toLowerCase();
          final iconName = language == 'isl'
              ? id.replaceFirst('isl_', '')
              : parts.sublist(1).join('_');

          final assetPath = 'assets/keyboard/$language/$iconName.webp';

          return Image.asset(
            assetPath,
            width: 40.w,
            height: 40.h,
            fit: BoxFit.contain,
            errorBuilder: (c, e, s) =>
                const Icon(Icons.error, color: Colors.red),
          );
        }).toList(),
      );
    }).toList();

    // Step 5: Stack words vertically with alignment
    return Align(
      alignment: isRtl ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isRtl
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: wordWidgets.asMap().entries.map((entry) {
          final widget = entry.value;
          return entry.key < wordWidgets.length - 1
              ? Column(
                  children: [
                    widget,
                    SizedBox(height: 12.h),
                  ],
                )
              : widget;
        }).toList(),
      ),
    );
  }

  Widget _buildMediaTile(String message, String type) {
    return GestureDetector(
      onTap: () => Get.to(() => MediaViewerScreen(url: message, type: type)),
      child: Stack(
        alignment: Alignment.center,
        children: [
          type == 'image'
              ? CachedNetworkImage(
                  imageUrl: message,
                  width: 100.w,
                  height: 100.h,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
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
    );
  }

  void _showTranslationDialog(BuildContext context, ChatController controller) {
    Get.dialog(
      TranslationSelectionDialog(
        messageId: messageId,
        messageText: message,
        onTranslationSelected: (translatedText, language) async {
          final langCode = language == 'English'
              ? 'en'
              : language == 'Arabic'
              ? 'ar'
              : language == 'Hebrew'
              ? 'he'
              : language == 'American Sign Language'
              ? 'asl'
              : language == 'Arabic Sign Language'
              ? 'arsl'
              : 'isl';
          try {
            if (type == 'text' && ['asl', 'arsl', 'isl'].contains(langCode)) {
              await controller.translationController.translateMessageToIcons(
                messageId,
                message,
                langCode,
              );
              final translated =
                  controller.translationController.getTranslation(messageId) ??
                  message;
              await onTranslationSelected(translated, language);
            } else if (type == 'icon' &&
                ['en', 'ar', 'he'].contains(langCode)) {
              final iconIds = message
                  .split(',')
                  .where((id) => id.isNotEmpty)
                  .toList();
              final nativeLang = iconIds.isNotEmpty
                  ? iconIds[0].startsWith('asl_')
                        ? 'en'
                        : iconIds[0].startsWith('arsl_')
                        ? 'ar'
                        : 'he'
                  : 'en';
              final nativeText = await controller.translationController
                  .translateIconsToText(iconIds, nativeLang);
              String translated;
              if (langCode == nativeLang) {
                translated = nativeText;
              } else {
                final tempMessageId =
                    'temp_${DateTime.now().millisecondsSinceEpoch}';
                await controller.translationController.translateMessage(
                  tempMessageId,
                  nativeText,
                  langCode,
                );
                translated =
                    controller.translationController.getTranslation(
                      tempMessageId,
                    ) ??
                    nativeText;
                controller.translationController.clearTranslation(
                  tempMessageId,
                );
              }
              controller.translationController.storeTranslation(
                messageId,
                translated,
                langCode,
                'text',
              );
              await onTranslationSelected(translated, language);
            } else {
              await controller.translationController.translateMessage(
                messageId,
                message,
                langCode,
              );
              final translated =
                  controller.translationController.getTranslation(messageId) ??
                  message;
              await onTranslationSelected(translated, language);
            }
            controller.update();
            logger.d(
              'Translation selected: $translatedText ($language) for messageId: $messageId',
            );
          } catch (e) {
            logger.e('Translation failed for messageId: $messageId', error: e);
            Get.snackbar('Error', 'Translation failed: $e');
          }
        },
        otherUid: otherUid,
        type: type,
      ),
    );
  }
}

class _MediaViewerScreenState extends State<MediaViewerScreen> {
  VideoPlayerController? _videoController;
  bool _isInitialized = false;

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

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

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
}
