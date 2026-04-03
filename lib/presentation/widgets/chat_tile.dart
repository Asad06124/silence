import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';

class ChatTile extends StatelessWidget {
  final bool isOnline;
  final String avatarPath;
  final String name;
  final String message;
  final String time;
  final int unreadCount;
  final bool isSelected;

  const ChatTile({
    super.key,
    required this.isOnline,
    required this.avatarPath,
    required this.name,
    required this.message,
    required this.time,
    this.unreadCount = 0,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(
        '/chatscreen',
        arguments: {'name': name, 'avatarPath': avatarPath},
      ),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 5.h),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 15.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF0F0FF) : Colors.white,
          borderRadius: BorderRadius.circular(15.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            OnlineAvatar(
              avatarPath: avatarPath,
              isOnline: isOnline,
              radius: 28,
            ),
            SizedBox(width: 15.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChatTypography(
                    text: name,
                    fontSize: 18.33,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A202C),
                  ),
                  SizedBox(height: 4.h),
                  if (unreadCount > 0)
                    ChatTypography(
                      text: message,
                      fontSize: 16.04,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      isUnread: true,
                    )
                  else if (message == 'Typing...')
                    ChatTypography(
                      text: message,
                      fontSize: 16.04,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF22C55E),
                      isTyping: true,
                    )
                  else
                    ChatTypography(
                      text: message,
                      fontSize: 16.04,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFFA0AEC0),
                    ),
                ],
              ),
            ),
            SizedBox(width: 10.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                BodyText(
                  time,
                  color: AppColors.textSecondary.withOpacity(0.6),
                  style: TextStyle(fontSize: 12.sp),
                ),
                if (unreadCount > 0)
                  Padding(
                    padding: EdgeInsets.only(top: 8.h),
                    child: UnreadBadge(count: unreadCount),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class UnreadBadge extends StatelessWidget {
  final int count;

  const UnreadBadge({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      constraints: BoxConstraints(minWidth: 20.w, minHeight: 20.h),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Center(
        child: Text(
          count.toString(),
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 10.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class OnlineAvatar extends StatelessWidget {
  final String avatarPath;
  final double radius;
  final bool isOnline;
  final bool hasUnseenStatus;
  final bool hasSeenStatus;

  const OnlineAvatar({
    super.key,
    required this.avatarPath,
    this.radius = 25,
    this.isOnline = false,
    this.hasUnseenStatus = false,
    this.hasSeenStatus = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: hasUnseenStatus
          ? BoxDecoration(
              border: Border.all(color: AppColors.primary, width: 1.w),
              shape: BoxShape.circle,
            )
          : hasSeenStatus
              ? BoxDecoration(
                  border: Border.all(color: const Color(0xFFD1D5DB), width: 1.w),
                  shape: BoxShape.circle,
                )
              : null,
      child: Stack(
        alignment: Alignment.bottomRight,
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: radius,
            backgroundImage: AssetImage(avatarPath),
          ),
          if (isOnline)
            Positioned(
              right: -4.w,
              bottom: -4.h,
              child: Container(
                width: 16.w,
                height: 16.h,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.secondary, width: 2.w),
                ),
              ),
            ),
        ],
      ),
    );
  }
}