// lib/presentation/chat/chat_screen.dart
import 'package:cached_network_image/cached_network_image.dart'; // <-- MODIFICATION: Add import
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/layout/layoutchat/chat/viewmodel/chat_controller.dart';
import 'package:silence/presentation/widgets/language_selection_dialogue.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Expect `otherUid` to be passed via Get.arguments as a String
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    final otherUid = args['otherUid'] as String? ?? '';

    final ChatController controller = Get.put(
      ChatController(otherUid: otherUid),
    );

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
                      // --- MODIFICATION START: Replaced CircleAvatar with CachedNetworkImage ---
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
                            errorWidget: (context, url, error) => Image.asset(
                              "assets/images/user_profile.png",
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      // --- MODIFICATION END ---
                      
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
                        other?.name ?? 'User',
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
                                        : 'Offline')),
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

          /// DATE CENTER (static for now)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                "Today, ${_humanReadableDate(DateTime.now())}",
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w400,
                  fontSize: 13.84.sp,
                  color: const Color(0xFF6B7280),
                ),
              ),
            ),
          ),

          /// CHAT LIST
          Expanded(
            child: Obx(() {
              // --- MODIFICATION START: Added loading logic ---
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.messages.isEmpty) {
                return const Center(child: Text('No messages yet'));
              }

              return ListView.builder(
                controller: controller.scrollController,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final m = controller.messages[index];
                  if (m.senderId == controller.currentUid) {
                    return SenderTile(
                      name: 'You',
                      message: m.text,
                      time: _formatTime(m.timestamp),
                      isSeen: m.isRead,
                    );
                  } else {
                    return ReceiverTile(
                      name: controller.otherUser.value?.name ?? 'User',
                      message: m.text,
                      time: _formatTime(m.timestamp),
                    );
                  }
                },
              );
              // --- MODIFICATION END ---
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
                /// + Button (TODO: file picker)
                GestureDetector(
                  onTap: () {
                    Get.snackbar('Attach', 'Media / attachments coming soon');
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
                      children: [
                        Expanded(
                          child: TextField(
                            controller: controller.inputController,
                            decoration: const InputDecoration(
                              hintText: "Type your message...",
                              border: InputBorder.none,
                            ),
                          ),
                        ),

                        /// Hand icon → opens language selection dialog
                        GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => const LanguageSelectionDialog(),
                            );
                          },
                          child: SvgPicture.asset(
                            "assets/icons/hand_icon.svg",
                            width: 20.w,
                            height: 20.h,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 10.w),

                /// Send button
                GestureDetector(
                  onTap: () {
                    controller.sendTextMessage();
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
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  static String _humanReadableDate(DateTime d) {
    // simple month day
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June', 'July',
      'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[d.month - 1]} ${d.day}';
  }
}

/// RECEIVER MESSAGE TILE
class ReceiverTile extends StatelessWidget {
  final String name;
  final String message;
  final String time;

  const ReceiverTile({
    super.key,
    required this.name,
    required this.message,
    required this.time,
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

  const SenderTile({
    super.key,
    required this.name,
    required this.message,
    required this.time,
    this.isSeen = false,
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