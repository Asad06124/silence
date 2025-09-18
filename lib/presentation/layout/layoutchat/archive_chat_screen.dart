import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/layout/layoutchat/inbox_screen.dart';

// ✅ Archive Screen
class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> archivedChats = [
    {
      "isOnline": true,
      "avatarPath": "assets/images/user.png",
      "name": "Alice",
      "message": "See you tomorrow!",
      "time": "09:30 AM",
      "unreadCount": 2,
    },
    {
      "isOnline": false,
      "avatarPath": "assets/images/user2.png",
      "name": "Bob",
      "message": "Typing...",
      "time": "08:15 AM",
      "unreadCount": 0,
    },
    {
      "isOnline": true,
      "avatarPath": "assets/images/user3.png",
      "name": "Charlie",
      "message": "Got it, thanks!",
      "time": "Yesterday",
      "unreadCount": 1,
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondary,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // ✅ left align
        children: [
          /// ✅ Header (Back button + Search bar)
          ClipRRect(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(30.r)),
            child: Container(
              color: AppColors.primary,
              child: SafeArea(
                bottom: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HeaderWidget(
                      onBackPressed: () => Navigator.pop(context),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5E7EB).withOpacity(0.5),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.w),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.search,
                                    color: Colors.white,
                                    size: 20.sp,
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: TextField(
                                      controller: _searchController,
                                      style: const TextStyle(color: Colors.white),
                                      decoration: InputDecoration(
                                        hintText: "Search Archived Chats...",
                                        hintStyle: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14.sp,
                                        ),
                                        border: InputBorder.none,
                                        filled: true,
                                        fillColor: Colors.transparent,
                                        contentPadding: EdgeInsets.symmetric(
                                          vertical: 12.h,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ),

          /// ✅ Archive heading (aligned to start)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: HeadingText(
              "Archive",
              isBold: true,
              color: Colors.black,
              fontSize: 18.sp,
              align: TextAlign.start,
            ),
          ),

          /// ✅ Archived Chats List
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: archivedChats.length,
              itemBuilder: (context, index) {
                final chat = archivedChats[index];
                return ChatItem(
                  isOnline: chat["isOnline"],
                     avatarPath: 'assets/images/user_profile.png',
                  name: chat["name"],
                  message: chat["message"],
                  time: chat["time"],
                  unreadCount: chat["unreadCount"],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// ✅ Reusable HeaderWidget
class HeaderWidget extends StatelessWidget {
  final String? title;
  final VoidCallback? onBackPressed;

  const HeaderWidget({
    super.key,
    this.title,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: Colors.white,
              size: 28.sp,
            ),
            onPressed: onBackPressed ?? () => Navigator.pop(context),
          ),
          if (title != null && title!.isNotEmpty)
            Expanded(
              child: HeadingText(
                isBold: true,
                align: TextAlign.start,
                title!,
                color: Colors.white,
                fontSize: 28.sp,
              ),
            ),
        ],
      ),
    );
  }
}
