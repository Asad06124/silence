import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';

class AppHeader extends StatelessWidget {
  final String title;
  final bool showSearch;
  final TextEditingController? searchController;
  final VoidCallback? onBackPressed;
  final ValueChanged<String>? onSearchSubmitted;

  const AppHeader({
    super.key,
    required this.title,
    this.showSearch = false,
    this.searchController,
    this.onBackPressed,
    this.onSearchSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(30.r)),
      child: Container(
        color: AppColors.primary,
        child: SafeArea(
          bottom: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top bar with back + title
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white, size: 28.sp),
                      onPressed: onBackPressed ?? () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: HeadingText(
                        title,
                        isBold: true,
                        align: TextAlign.start,
                        color: Colors.white,
                        fontSize: 24.sp,
                      ),
                    ),
                    SizedBox(width: 48.w), // spacing for symmetry
                  ],
                ),
              ),

              // Optional search field
              if (showSearch)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  child: Container(
                    height: 50.h,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      children: [
                        SizedBox(width: 12.w),
                        Icon(Icons.search, color: Colors.white, size: 20.sp),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: TextField(
                            controller: searchController,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: "Search...",
                              hintStyle: TextStyle(color: Colors.white70, fontSize: 14.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                            ),
                            onSubmitted: onSearchSubmitted,
                          ),
                        ),
                        SizedBox(width: 12.w),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
