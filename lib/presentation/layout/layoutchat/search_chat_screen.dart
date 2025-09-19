import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/layout/layoutchat/inbox_screen.dart';

// ✅ Username List Item
class UsernameListItem extends StatelessWidget {
  final bool isOnline;
  final String avatarPath;
  final String name;
  final String username;
  final String firstSvgPath;
  final String secondSvgPath;
  final bool isSelected;

  const UsernameListItem({
    super.key,
    required this.isOnline,
    required this.avatarPath,
    required this.name,
    required this.username,
    required this.firstSvgPath,
    required this.secondSvgPath,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 2.h),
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
          OnlineAvatar(avatarPath: avatarPath, isOnline: isOnline, radius: 28),
          SizedBox(width: 15.w),

          /// Name + Username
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
                Text(
                  username,
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontWeight: FontWeight.w400,
                    fontSize: 15.79.sp,
                    height: 22.56 / 15.79,
                    color: const Color(0xFF9393A3),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),

          /// Two circular icons
          Row(
            children: [
              _buildIcon(firstSvgPath),
              SizedBox(width: 8.w),
              _buildIcon(secondSvgPath),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIcon(String svgPath) {
    return Container(
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFF3EFFF).withOpacity(0.5),
      ),
      child: SvgPicture.asset(svgPath, width: 22.w, height: 22.h),
    );
  }
}

class SearchChatScreen extends StatefulWidget {
  const SearchChatScreen({super.key});

  @override
  State<SearchChatScreen> createState() => _SearchChatScreenState();
}

class _SearchChatScreenState extends State<SearchChatScreen> {
  final TextEditingController _searchController = TextEditingController();

  /// ✅ Dummy chat list
  final List<Map<String, dynamic>> chats = [
    {
      "isOnline": true,
      "avatarPath": "assets/images/user1.png",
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

  /// ✅ Dummy usernames
  final List<Map<String, dynamic>> usernames = [
    {
      "isOnline": true,
      "avatarPath": "assets/images/user1.png",
      "name": "Alice",
      "username": "@alice_w",
      "firstSvgPath": "assets/icons/star.svg",
      "secondSvgPath": "assets/icons/more.svg",
    },
    {
      "isOnline": false,
      "avatarPath": "assets/images/user2.png",
      "name": "Bob",
      "username": "@bob22",
      "firstSvgPath": "assets/icons/star.svg",
      "secondSvgPath": "assets/icons/more.svg",
    },
  ];

  String searchQuery = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    /// ✅ filter chats
    final filteredChats = chats.where((chat) {
      final name = chat["name"].toString().toLowerCase();
      final message = chat["message"].toString().toLowerCase();
      return name.contains(searchQuery.toLowerCase()) ||
          message.contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.secondary,
      // Fix: Wrap the Column in a SingleChildScrollView to prevent overflow
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ✅ Header (Back button + Search bar)
            ClipRRect(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(30.r),
              ),
              child: Container(
                color: AppColors.primary,
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HeaderWidget(onBackPressed: () => Navigator.pop(context)),

                      /// Search bar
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
                                  color: const Color(
                                    0xFFE5E7EB,
                                  ).withOpacity(0.5),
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
                                        onChanged: (value) {
                                          setState(() {
                                            searchQuery = value;
                                          });
                                        },
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: "Search Chats...",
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

            /// ✅ Username List Section (vertical)
            Padding(
              padding: EdgeInsets.only(left: 20.w, right: 20.w, top: 12.h),
              child: HeadingText(
                "Peoples",
                isBold: true,
                color: Colors.black,
                fontSize: 19.sp,
                align: TextAlign.start,
              ),
            ),
            SizedBox(height: 12.h),
            // Fix: Replaced ListView.builder with Column to prevent nested scrolling issues
            Column(
              children: usernames.map((user) {
                return UsernameListItem(
                  isOnline: user["isOnline"],
                  avatarPath: 'assets/images/user_profile.png',
                  name: user["name"],
                  username: user["username"],
                  firstSvgPath: 'assets/icons/chat_icon_purple.svg',
                  secondSvgPath: 'assets/icons/call_icon_purple.svg',
                );
              }).toList(),
            ),
            SizedBox(height: 12.h),

            /// ✅ Chats list
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 1.h),
              child: HeadingText(
                "Chats",
                isBold: true,
                color: Colors.black,
                fontSize: 19.sp,
                align: TextAlign.start,
              ),
            ),
            // Fix: Replaced Expanded and ListView.builder with a Column
            filteredChats.isEmpty
                ? Center(
                    child: Text(
                      "No chats found",
                      style: TextStyle(color: Colors.white, fontSize: 16.sp),
                    ),
                  )
                : Column(
                    children: filteredChats.map((chat) {
                      return ChatItem(
                        isOnline: chat["isOnline"],
                        avatarPath: 'assets/images/user_profile.png',
                        name: chat["name"],
                        message: chat["message"],
                        time: chat["time"],
                        unreadCount: chat["unreadCount"],
                      );
                    }).toList(),
                  ),
          ],
        ),
      ),
    );
  }
}

/// ✅ Reusable HeaderWidget
class HeaderWidget extends StatelessWidget {
  final String? title;
  final VoidCallback? onBackPressed;

  const HeaderWidget({super.key, this.title, this.onBackPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white, size: 28.sp),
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
