import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';

class ChatItem extends StatelessWidget {
  final bool isOnline;
  final String avatarPath;
  final String name;
  final String message;
  final String time;
  final int unreadCount;

  const ChatItem({
    super.key,
    required this.isOnline,
    required this.avatarPath,
    required this.name,
    required this.message,
    required this.time,
    this.unreadCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isMessageEmpty = message.isEmpty;

    return Column(
      children: [
        GestureDetector(
          onTap: () {
            Get.toNamed('/chat'); // Placeholder route
          },
          onLongPress: () {
            Get.dialog(
              AlertDialog(
                title: const Text('Delete Chat?'),
                content: const Text('Are you sure you want to delete this chat? This will remove it from your chat list.'),
                actions: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
                  ),
                  TextButton(
                    onPressed: () {
                      Get.back();
                      Get.snackbar('Success', 'Chat deleted', snackPosition: SnackPosition.BOTTOM);
                    },
                    child: Text('Delete', style: TextStyle(color: AppColors.primary)),
                  ),
                ],
              ),
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w), // Matched vertical padding
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OnlineAvatar(
                  avatarPath: avatarPath,
                  isOnline: isOnline,
                  radius: 24, // Consistent avatar size
                ),
                SizedBox(width: 12.w), // Spacing between avatar and text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BodyText(
                            name,
                            color: const Color(0xff181E22),
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          BodyText(
                            time,
                            color: AppColors.textSecondary.withOpacity(0.5),
                            style: TextStyle(
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h), // Spacing between name and message
                      Text(
                        message,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: isMessageEmpty
                              ? const Color(0xffD8D8D8)
                              : const Color(0xff373132),
                        ),
                      ),
                    ],
                  ),
                ),
                if (unreadCount > 0)
                  Padding(
                    padding: EdgeInsets.only(top: 4.h), // Align with name
                    child: Container(
                      alignment: Alignment.center,
                      height: 20.h,
                      width: 20.w,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: BodyText(
                        unreadCount.toString(),
                        color: AppColors.textPrimary,
                        style: TextStyle(
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Divider(
          thickness: 0.5.h,
          color: const Color(0xffD8D8D8),
        ).marginOnly(left: 75.w), // Aligned with avatar
      ],
    );
  }
}

// Reusable Online Avatar Widget (Unchanged)
class OnlineAvatar extends StatelessWidget {
  final String avatarPath;
  final double radius;
  final bool isOnline;

  const OnlineAvatar({
    super.key,
    required this.avatarPath,
    this.radius = 25,
    this.isOnline = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CircleAvatar(
          radius: radius.r,
          backgroundImage: AssetImage(avatarPath),
          child: const Icon(Icons.person),
        ),
        if (isOnline)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 12.w,
              height: 12.h,
              decoration: BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.secondary, width: 2.w),
              ),
            ),
          ),
      ],
    );
  }
}