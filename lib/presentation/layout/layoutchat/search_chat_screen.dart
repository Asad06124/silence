import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';

class SearchChatScreen extends StatefulWidget {
  const SearchChatScreen({super.key});

  @override
  State<SearchChatScreen> createState() => _SearchChatScreenState();
}

class _SearchChatScreenState extends State<SearchChatScreen> {
  final TextEditingController _searchController = TextEditingController();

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
                    /// Back button + title
                    HeaderWidget(
                      title: "Search Chat",
                      onBackPressed: () => Navigator.pop(context),
                    ),

                    /// Search bar
                    Container(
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

          /// ✅ Rest of screen (placeholder for now)
          Expanded(
            child: Center(
              child: Text(
                "Search Chat Results Here",
                style: TextStyle(color: Colors.white, fontSize: 16.sp),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable HeaderWidget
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
