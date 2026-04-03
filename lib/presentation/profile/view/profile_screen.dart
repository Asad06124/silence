import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' as easy;

import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/profile/viewmodel/profile_controller.dart';
import 'package:silence/presentation/profile/widgets/delete_bottom_sheet.dart';
import 'package:silence/presentation/profile/widgets/logout_bottom_sheet.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const String svgEdit = 'assets/icons/edit_personal.svg';
  static const String svgLanguage = 'assets/icons/profile_language.svg';
  static const String svgTerms = 'assets/icons/terms_conditions.svg';
  static const String svgPrivacy = 'assets/icons/privacy_policy.svg';
  static const String svgDelete = 'assets/icons/delete_profile.svg';
  static const String svgLogout = 'assets/icons/profile_logout.svg';

  // Fallback if no image
  Widget _buildDefaultFallback(double size) {
    return Container(
      width: size,
      height: size,
      color: Colors.grey.shade300,
      child: Center(
        child: Icon(
          Icons.person,
          size: size * 0.7,
          color: Colors.grey.shade600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = Get.put(ProfileController());
    final w = ScreenUtil().screenWidth;
    final headerHeight = 100.h;
    final avatarSize = 121.5.w;
    final avatarTopOverlap = headerHeight - (avatarSize / 2);
    final user = FirebaseAuth.instance.currentUser;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.secondary,
        body: StreamBuilder<DocumentSnapshot>(
          stream: user != null
              ? FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .snapshots()
              : null,
          builder: (context, snapshot) {
            String name = easy.tr('user_name');
           //tring email = easy.tr('user_email');
            String profileImage = '';

            if (snapshot.hasData && snapshot.data!.exists) {
              final data = snapshot.data!.data() as Map<String, dynamic>;
              name = data['name'] ?? easy.tr('user_name');
             //mail = data['email'] ?? user?.email ?? easy.tr('user_email');
              profileImage = data['profileImage'] ?? '';
            } else if (snapshot.hasError) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Get.snackbar(
                  easy.tr('error_title'),
                  easy.tr('error_fetch_user_data'),
                  duration: const Duration(seconds: 5),
                );
              });
            }

            return Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      // Header
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: double.infinity,
                            height: headerHeight +
                                MediaQuery.of(context).padding.top,
                            color: AppColors.primary,
                          ),
                          Positioned(
                            top: avatarTopOverlap +
                                MediaQuery.of(context).padding.top,
                            left: (w - avatarSize) / 2,
                            child: Container(
                              width: avatarSize,
                              height: avatarSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 6.w),
                                color: Colors.grey.shade200,
                              ),
                              child: ClipOval(
                                child: profileImage.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: profileImage,
                                        width: avatarSize,
                                        height: avatarSize,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => Center(
                                          child: SizedBox(
                                            width: avatarSize / 2,
                                            height: avatarSize / 2,
                                            child: CircularProgressIndicator(
                                              color: AppColors.primary,
                                              strokeWidth: 2,
                                            ),
                                          ),
                                        ),
                                        errorWidget: (context, url, error) =>
                                            _buildDefaultFallback(avatarSize),
                                      )
                                    : _buildDefaultFallback(avatarSize),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: avatarSize / 2 + 12.h),

                      // Name + Email
                      Text(
                        name,
                        style: TextStyle(
                          fontFamily: 'DM Sans',
                          fontWeight: FontWeight.w700,
                          fontSize: 20.sp,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      // SizedBox(height: 4.h),
                      // Text(
                        
                      //   email,
                      //   style: TextStyle(
                      //     fontFamily: 'DM Sans',
                      //     fontWeight: FontWeight.w400,
                      //     fontSize: 14.sp,
                      //     color: const Color(0xFF6B7280),
                      //   ),
                      // ),
                      SizedBox(height: 20.h),

                      // Section 1: Edit Profile
                      _buildSection(
                        children: [
                          _buildRow(
                            context,
                            iconPath: svgEdit,
                            title: easy.tr('edit_profile_info'),
                            onTap: () =>
                                Navigator.pushNamed(context, '/editprofile'),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),

                      // Section 2: Language, Terms, Privacy
                      _buildSection(
                        children: [
                          _buildRow(
                            context,
                            iconPath: svgLanguage,
                            title: easy.tr('language'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextButton(
                                  onPressed: () => Navigator.pushNamed(
                                      context, '/language'),
                                  child: Text(
                                    easy.tr('english'),
                                    style: TextStyle(
                                      fontFamily: 'DM Sans',
                                      fontWeight: FontWeight.w500,
                                      fontSize: 16.sp,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 4.w),
                                const Icon(Icons.chevron_right,
                                    color: Color(0xFF9CA3AF)),
                              ],
                            ),
                          ),
                          _buildDivider(),
                          _buildRow(
                            context,
                            iconPath: svgTerms,
                            title: easy.tr('terms_conditions'),
                            onTap: () => Navigator.pushNamed(
                                context, '/termsofservice'),
                          ),
                          _buildDivider(),
                          _buildRow(
                            context,
                            iconPath: svgPrivacy,
                            title: easy.tr('privacy_policy'),
                            onTap: () =>
                                Navigator.pushNamed(context, '/privacypolicy'),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),

                      // Section 3: Delete & Logout
                      _buildSection(
                        children: [
                          _buildRow(
                            context,
                            iconPath: svgDelete,
                            title: easy.tr('delete_account'),
                            titleColor: Colors.red,
                            onTap: () => _confirmDelete(context),
                          ),
                          _buildDivider(),
                          _buildRow(
                            context,
                            iconPath: svgLogout,
                            title: easy.tr('logout_account'),
                            titleColor: AppColors.primary,
                            onTap: () => _confirmLogout(context),
                          ),
                        ],
                      ),
                      SizedBox(height: 40.h),
                    ],
                  ),
                ),

                // Loading overlay
                Obx(() => controller.isLoading.value
                    ? Container(
                        color: Colors.white.withOpacity(0.7),
                        child: const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary),
                          ),
                        ),
                      )
                    : const SizedBox.shrink()),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSection({required List<Widget> children}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFF6F6F6),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildRow(
    BuildContext context, {
    required String iconPath,
    required String title,
    Color? titleColor,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgPicture.asset(iconPath, width: 22.w, height: 22.h),
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontWeight: FontWeight.w500,
                  fontSize: 15.sp,
                  color: titleColor ?? const Color(0xFF0F172A),
                ),
              ),
            ),
            trailing ??
                const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1.h,
      color: const Color(0xFFE5E7EB),
      margin: EdgeInsets.symmetric(horizontal: 14.w),
    );
  }

  void _confirmDelete(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => DeleteAccountBottomSheet(
        onDelete: () {
          Get.find<ProfileController>().deleteAccount();
        },
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => LogoutBottomSheet(
        onLogout: () {
          Get.find<ProfileController>().logout();
        },
      ),
    );
  }
}
