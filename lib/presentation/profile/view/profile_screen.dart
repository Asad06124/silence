import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // Update these asset paths to your real SVGs
  static const String svgEdit = 'assets/icons/edit_personal.svg';
  static const String svgLanguage = 'assets/icons/profile_language.svg';
  static const String svgTerms = 'assets/icons/terms_conditions.svg';
  static const String svgPrivacy = 'assets/icons/privacy_policy.svg';
  static const String svgDelete = 'assets/icons/delete_profile.svg';
  static const String svgLogout = 'assets/icons/profile_logout.svg';

  @override
  Widget build(BuildContext context) {
    // Make sure ScreenUtil.init is called in your app (usually in main)
    final w = ScreenUtil().screenWidth;
    // Use fractions to keep the visual proportions you requested
    final headerHeight = 120.h;
    final headerWidth = (w * 0.95).clamp(400.w, 490.w);
    final avatarSize = 121.5.w; // square; use width scaling for consistent circle
    final avatarTopOverlap = headerHeight - (avatarSize / 2); // to overlap

    return Scaffold(
      backgroundColor: AppColors.secondary,
      body: SafeArea(
        bottom: true,
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Top block with header background and avatar overlapping
              Stack(
                clipBehavior: Clip.none,
                children: [
                  // Header background
                  Container(
                    width: double.infinity,
                    alignment: Alignment.center,
                    child: Container(
                      width: headerWidth,
                      height: headerHeight,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        // borderRadius: BorderRadius.only(
                        //   bottomLeft: Radius.circular(20.r),
                        //   bottomRight: Radius.circular(20.r),
                        // ),
                      ),
                    ),
                  ),

                  // Avatar (centered horizontally, overlapping the header)
                  Positioned(
                    top: avatarTopOverlap,
                    left: (w - avatarSize) / 2, // center horizontally
                    child: Container(
                      width: avatarSize,
                      height: avatarSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4.w),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 8.r,
                            offset: Offset(0, 4.h),
                          ),
                        ],
                        image: const DecorationImage(
                          fit: BoxFit.cover,
                          image: AssetImage('assets/images/user_profile.png'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Give a bit of space for the overlap (so following content sits under avatar)
              SizedBox(height: avatarSize / 2 + 8.h),

              // Name and email centered
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: [
                    Text(
                      'Alex Johnson', // replace with dynamic data
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        fontSize: 20.sp,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'alex.johnson@example.com', // replace with dynamic data
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w400,
                        fontSize: 14.sp,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 18.h),

              // Row with thin bordered items - currently single "Edit profile info" row
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    children: [
                      _buildBorderRow(
                        context,
                        iconPath: svgEdit,
                        title: 'Edit profile info',
                        onTap: () => Navigator.pushNamed(context, '/edit_profile'),
                      ),
                      // If you want more small rows in this block, add more _buildBorderRow calls here
                    ],
                  ),
                ),
              ),

              SizedBox(height: 18.h),

              // Middle card container: Language, Terms, Privacy
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Container(
                  width: double.infinity,
                  // approximate the requested dimension visually with responsive sizing
                  // user said width: 371 height: 187 border-radius 16
                  constraints: BoxConstraints(minHeight: 140.h),
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 6.r,
                        offset: Offset(0, 4.h),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildCardRow(
                        context,
                        iconPath: svgLanguage,
                        title: 'Language',
                        onTap: () => Navigator.pushNamed(context, '/language'),
                      ),
                      _buildSeparator(),
                      _buildCardRow(
                        context,
                        iconPath: svgTerms,
                        title: 'Terms & Conditions',
                        onTap: () => Navigator.pushNamed(context, '/terms'),
                      ),
                      _buildSeparator(),
                      _buildCardRow(
                        context,
                        iconPath: svgPrivacy,
                        title: 'Privacy Policy',
                        onTap: () => Navigator.pushNamed(context, '/privacy'),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 18.h),

              // Bottom container with Delete account and Logout
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Container(
                  width: double.infinity,
                  // requested width ~370.73 height ~131.2 border-radius 12
                  padding: EdgeInsets.symmetric(vertical: 6.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 6.r,
                        offset: Offset(0, 4.h),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildCardRow(
                        context,
                        iconPath: svgDelete,
                        title: 'Delete Account',
                        titleColor: Colors.red,
                        onTap: () => _confirmDelete(context),
                      ),
                      _buildSeparator(),
                      _buildCardRow(
                        context,
                        iconPath: svgLogout,
                        title: 'Logout',
                        onTap: () => _logout(context),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 30.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBorderRow(BuildContext context,
      {required String iconPath, required String title, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: 56.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: const Color(0xFFF6F6F6), width: 1.w),
          ),
        ),
        child: Row(
          children: [
            SvgPicture.asset(iconPath, width: 20.w, height: 20.h),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: const Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }

  Widget _buildCardRow(BuildContext context,
      {required String iconPath,
      required String title,
      VoidCallback? onTap,
      Color? titleColor}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
        child: Row(
          children: [
            // Circle icon background
            Container(
              width: 44.w,
              height: 44.w,
              decoration: BoxDecoration(
                color: const Color(0xFFF6F6F6),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgPicture.asset(iconPath, width: 20.w, height: 20.h),
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: titleColor ?? const Color(0xFF0F172A),
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: const Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }

  Widget _buildSeparator() {
    return Container(
      height: 1.h,
      color: const Color(0xFFF6F6F6),
      margin: EdgeInsets.symmetric(horizontal: 14.w),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete account'),
        content: const Text('Are you sure you want to delete your account? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // TODO: add delete logic
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _logout(BuildContext context) {
    // TODO: Add logout logic (clear tokens, navigate)
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }
}
