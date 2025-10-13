import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/presentation/layout/layoutchat/search/viewmodel/search_controller.dart' as custom;
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/contacts/model/contact_model.dart';

// OnlineAvatar widget with CachedNetworkImage and loading indicator
class OnlineAvatar extends StatelessWidget {
  final String avatarPath;
  final bool isOnline;
  final double radius;

  const OnlineAvatar({
    super.key,
    required this.avatarPath,
    required this.isOnline,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CircleAvatar(
          radius: radius,
          backgroundColor: Colors.grey.shade200, // Background during loading
          child: avatarPath.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: avatarPath,
                  imageBuilder: (context, imageProvider) => CircleAvatar(
                    radius: radius,
                    backgroundImage: imageProvider,
                  ),
                  placeholder: (context, url) => Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  ),
                  errorWidget: (context, url, error) => CircleAvatar(
                    radius: radius,
                    backgroundImage: const AssetImage('assets/images/user_profile.png'),
                  ),
                  fit: BoxFit.cover,
                )
              : CircleAvatar(
                  radius: radius,
                  backgroundImage: const AssetImage('assets/images/user_profile.png'),
                ),
        ),
        if (isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: radius * 0.3,
              height: radius * 0.3,
              decoration: BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

// ChatItem widget (unchanged)
class ChatItem extends StatelessWidget {
  final bool isOnline;
  final String avatarPath;
  final String name;
  final String message;
  final String time;
  final int unreadCount;
  final bool isSelected;
  final VoidCallback? onTap;

  const ChatItem({
    super.key,
    required this.isOnline,
    required this.avatarPath,
    required this.name,
    required this.message,
    required this.time,
    required this.unreadCount,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
                    message,
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontWeight: FontWeight.w400,
                      fontSize: 15.79.sp,
                      height: 22.56 / 15.79,
                      color: const Color(0xFF9393A3),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(width: 10.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  time,
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 12.sp,
                    color: const Color(0xFF9393A3),
                  ),
                ),
                if (unreadCount > 0)
                  Container(
                    margin: EdgeInsets.only(top: 4.h),
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(
                      '$unreadCount',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// UsernameListItem widget (unchanged)
class UsernameListItem extends StatelessWidget {
  final bool isOnline;
  final String avatarPath;
  final String name;
  final String username;
  final String firstSvgPath;
  final String secondSvgPath;
  final bool isSelected;
  final VoidCallback? onTap;

  const UsernameListItem({
    super.key,
    required this.isOnline,
    required this.avatarPath,
    required this.name,
    required this.username,
    required this.firstSvgPath,
    required this.secondSvgPath,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
            Row(
              children: [
                _buildIcon(firstSvgPath),
                SizedBox(width: 8.w),
                _buildIcon(secondSvgPath),
              ],
            ),
          ],
        ),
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
  final FocusNode _searchFocusNode = FocusNode();
  final custom.SearchController _searchControllerX = Get.put(custom.SearchController());

  int? selectedIndex;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondary,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Container(
                          height: 50.h,
                          decoration: BoxDecoration(
                            color: const Color(0x33FFFFFF),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Padding(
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
                                    focusNode: _searchFocusNode,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: InputDecoration(
                                      hintText: "Search...",
                                      hintStyle: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16.sp,
                                      ),
                                      border: InputBorder.none,
                                      filled: true,
                                      fillColor: Colors.transparent,
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 12.h,
                                      ),
                                    ),
                                    onChanged: (value) {
                                      _searchControllerX.updateSearchQuery(value);
                                    },
                                    onSubmitted: (value) {
                                      _searchFocusNode.requestFocus();
                                      _searchControllerX.updateSearchQuery(value);
                                    },
                                  ),
                                ),
                                SizedBox(width: 12.w),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 20.w, right: 20.w, top: 12.h),
              child: HeadingText(
                "People",
                isBold: true,
                color: Colors.black,
                fontSize: 19.sp,
                align: TextAlign.start,
              ),
            ),
            SizedBox(height: 12.h),
            Obx(() {
              return _searchControllerX.peopleResults.isEmpty
                  ? Center(
                      child: Text(
                        "No people found",
                        style: TextStyle(color: Colors.white, fontSize: 16.sp),
                      ),
                    )
                  : Column(
                      children: _searchControllerX.peopleResults.map((user) {
                        return UsernameListItem(
                          isOnline: false,
                          avatarPath: user.imageUrl?.isNotEmpty == true
                              ? user.imageUrl!
                              : 'assets/images/user_profile.png',
                          name: user.name ?? 'Unknown',
                          username: user.phoneNumber,
                          firstSvgPath: 'assets/icons/chat_icon_purple.svg',
                          secondSvgPath: 'assets/icons/call_icon_purple.svg',
                          onTap: () => _searchControllerX.startChatWithUser(user),
                        );
                      }).toList(),
                    );
            }),
            SizedBox(height: 12.h),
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
            Obx(() {
              return _searchControllerX.chatResults.isEmpty
                  ? Center(
                      child: Text(
                        "No chats found",
                        style: TextStyle(color: Colors.white, fontSize: 16.sp),
                      ),
                    )
                  : Column(
                      children: List.generate(_searchControllerX.chatResults.length, (index) {
                        final chat = _searchControllerX.chatResults[index];
                        return ChatItem(
                          isOnline: chat['isOnline'],
                          avatarPath: chat['avatarPath'].isNotEmpty
                              ? chat['avatarPath']
                              : 'assets/images/user_profile.png',
                          name: chat['name'],
                          message: chat['message'],
                          time: chat['time'],
                          unreadCount: chat['unreadCount'],
                          isSelected: selectedIndex == index,
                          onTap: () {
                            setState(() {
                              selectedIndex = index;
                            });
                            Get.toNamed('/chatscreen', arguments: {
                              'otherUid': chat['otherUserId'],
                              'name': chat['name'],
                              'avatarPath': chat['avatarPath'],
                            });
                          },
                        );
                      }),
                    );
            }),
          ],
        ),
      ),
    );
  }
}

// Reusable HeaderWidget (unchanged)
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