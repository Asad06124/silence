// lib/presentation/layout/layoutchat/view/inbox_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/drawer/side_drawer_screen.dart';
import 'package:silence/presentation/layout/bottomnavigationbar/view/side_drawer_screen.dart';
import 'package:silence/presentation/layout/layoutchat/inbox/viewmodel/inbox_controller.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InboxController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        drawer: const SideDrawerScreen(),
        backgroundColor: AppColors.secondary,
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final chats = controller.chats;
          return Column(
            children: [
              // 🟦 Your header untouched
              _buildHeader(context),

              SizedBox(height: 15.h),

              // 🟦 Status avatars untouched
              _buildStatusRow(),

              // 🟩 Chat list (now dynamic)
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.only(top: 10.h),
                  itemCount: chats.length,
                  itemBuilder: (context, index) {
                    final chat = chats[index];
                    final otherId = chat.participants.firstWhere(
                      (id) => id != controller.repo.currentUid,
                      orElse: () => '',
                    );

                    final user = controller.userProfiles[otherId];
                    final name = user?.name ?? 'Unknown';
                    final message = chat.lastMessage ?? '';
                    final time = chat.lastMessageTimeString;
                    final unreadCount = chat.unreadCountFor(
                      controller.repo.currentUid,
                    );
                    final isTyping = chat.typing?[otherId] == true;

                    return ChatItem(
                      isOnline: user?.isOnline ?? false,
                      avatarPath:
                          user?.avatarUrl ??
                          'assets/images/user_profile.png', // ✅ fixed
                      name: name,
                      message: isTyping ? 'Typing...' : message,
                      time: time,
                      unreadCount: unreadCount,
                      isSelected: false,
                      onTap: () {
                        Get.toNamed(
                          '/chatscreen',
                          arguments: {'otherUid': otherId},
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(36.67.r),
          bottomRight: Radius.circular(36.67.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            offset: const Offset(0, 2),
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
      padding: EdgeInsets.only(
        top: 40.h,
        left: 20.w,
        right: 20.w,
        bottom: 14.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Builder(
                builder: (innerCtx) {
                  return GestureDetector(
                    onTap: () => Scaffold.of(innerCtx).openDrawer(),
                    child: SvgPicture.asset(
                      'assets/icons/menu.svg',
                      width: 45.w,
                      height: 45.h,
                    ),
                  );
                },
              ),
              GestureDetector(
                onTap: () => Get.toNamed('/contactscreen'),
                child: SvgPicture.asset(
                  'assets/icons/add_contact.svg',
                  width: 45.w,
                  height: 45.h,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          BodyText(
            'Good Morning!',
            color: AppColors.textPrimary,
            style: TextStyle(fontSize: 20.sp),
          ),
          Row(
            children: [
              SubHeadingDm16('Marvin McKinney', color: AppColors.textPrimary),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 10.0, bottom: 4.0),
                child: GestureDetector(
                  onTap: () => Get.toNamed('/searchchat'),
                  child: SvgPicture.asset(
                    'assets/icons/search_chat.svg',
                    width: 28.w,
                    height: 28.h,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow() {
    return SizedBox(
      height: 100.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        itemCount: 8,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Column(
              children: [
                GestureDetector(
                  onTap: () => Get.toNamed('/statusscreen'),
                  child: OnlineAvatar(
                    avatarPath: 'assets/images/user_profile.png',
                    isOnline: index % 2 == 0,
                    radius: 30,
                    hasUnseenStatus: index % 3 == 0,
                    hasSeenStatus: index % 3 != 0,
                  ),
                ),
                SizedBox(height: 5.h),
                SubHeadingDm16(
                  'Name $index',
                  fontSize: 15.sp,
                  color: const Color(0xFF1A202C),
                ),
              ],
            ),
          );
        },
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
          CircleAvatar(radius: radius, backgroundImage: AssetImage(avatarPath)),
          if (isOnline)
            Positioned(
              right: -2.w,
              bottom: -2.h,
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

class ChatItem extends StatelessWidget {
  final bool isOnline;
  final String avatarPath;
  final String name;
  final String message;
  final String time;
  final int unreadCount;
  final bool isSelected; // ✅ no default now, must be passed
  final VoidCallback? onTap;

  const ChatItem({
    super.key,
    required this.isOnline,
    required this.avatarPath,
    required this.name,
    required this.message,
    required this.time,
    this.unreadCount = 0,
    required this.isSelected, // ✅ required
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15.r),

      // ✅ No grey hover/splash effect
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,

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
