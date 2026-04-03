import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
import 'package:permission_handler/permission_handler.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/contacts/viewmodel/contact_controller.dart';
import 'package:silence/presentation/widgets/loading_indicator.dart';
import 'package:silence/presentation/widgets/smoth_loader.dart';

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
        mainAxisAlignment: MainAxisAlignment.start, // Align left
        crossAxisAlignment: CrossAxisAlignment.center,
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
          SizedBox(width: 48.w),
        ],
      ),
    );
  }
}

class ContactTile extends StatelessWidget {
  final String? imageUrl;
  final String? initials;
  final Color? bgColor;
  final String name;
  final String phone;
  final VoidCallback? onChatTap;

  const ContactTile({
    super.key,
    this.imageUrl,
    this.initials,
    this.bgColor,
    required this.name,
    required this.phone,
    this.onChatTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasImage = imageUrl != null && imageUrl!.isNotEmpty;
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xF2F8F8F8),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0x4DFFFFFF), width: 1.1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// Avatar
          hasImage
              ? CircleAvatar(
                  radius: 25.r,
                  backgroundColor: Colors.grey.shade200,
                  child: CachedNetworkImage(
                    imageUrl: imageUrl!,
                    imageBuilder: (context, imageProvider) => CircleAvatar(
                      radius: 25.r,
                      backgroundImage: imageProvider,
                    ),
                    placeholder: (context, url) => Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => CircleAvatar(
                      radius: 25.r,
                      backgroundImage: const AssetImage(
                        'assets/images/user_profile.png',
                      ),
                    ),
                    fit: BoxFit.cover,
                  ),
                )
              : CircleAvatar(
                  radius: 25.r,
                  backgroundColor: bgColor ?? AppColors.primary,
                  child: Text(
                    initials ?? "",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16.sp,
                    ),
                  ),
                ),
          SizedBox(width: 14.w),

          /// Contact Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  name.isNotEmpty ? name : easy.tr('no_name'),
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    fontSize: 17.53.sp,
                    color: const Color(0xFF1F2937),
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                SizedBox(height: 4.h),
                Directionality(
                  textDirection: TextDirection.ltr, // Force numbers to LTR
                  child: Text(
                    phone.isNotEmpty ? phone : easy.tr('no_phone'),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14.sp,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),

          /// Chat action
          GestureDetector(
            onTap: onChatTap,
            child: CircleAvatar(
              radius: 25.r,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              child: SvgPicture.asset(
                'assets/icons/chat_button.svg',
                height: 50.h,
                width: 50.w,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ContactsController controller = Get.find<ContactsController>();
  bool _hasAskedPermissionThisSession = false;

  @override
  void initState() {
    super.initState();
    _hasAskedPermissionThisSession = false;
    _searchController.addListener(() {
      controller.searchQuery.value = _searchController.text;
    });
    _requestContactsPermission(); // Ask every time screen opens
  }

  Future<void> _requestContactsPermission() async {
    if (_hasAskedPermissionThisSession) return;

    final status = await Permission.contacts.status;
    if (status.isGranted) {
      await controller.importContacts();
      return;
    }

    if (status.isDenied || status.isPermanentlyDenied) {
      _hasAskedPermissionThisSession = true;
      final result = await Permission.contacts.request();
      if (result.isGranted) {
        await controller.importContacts();
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.secondary,
      body: Column(
        children: [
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
                      title: easy.tr('contacts'),
                      onBackPressed: () => Navigator.pop(context),
                    ),
                    Container(
                      color: AppColors.primary,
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
                                  style: const TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    hintText: easy.tr('search_contacts'),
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
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return SmoothLoader(isLoading: controller.isLoading.value);
              }

              final contacts = controller.filteredContacts;

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: controller.importContacts,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                              minimumSize: Size(140.w, 0),
                            ),
                            icon: Icon(
                              Icons.download,
                              color: Colors.white,
                              size: 18.sp,
                            ),
                            label: Text(
                              easy.tr('import'),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => Get.toNamed('/scanqr'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                              minimumSize: Size(140.w, 0),
                            ),
                            icon: Icon(
                              Icons.qr_code,
                              color: Colors.white,
                              size: 18.sp,
                            ),
                            label: Text(
                              easy.tr('scan_qr'),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        HeadingText(
                          easy.tr('recent_contacts'),
                          color: AppColors.textDark,
                          fontSize: 18.sp,
                          isBold: true,
                        ),
                        BodyText(
                          "${contacts.length} ${easy.tr('contacts')}",
                          color: AppColors.textSecondary,
                          fontSize: 16.sp,
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    ...contacts.map(
                      (c) => ContactTile(
                        imageUrl: c.imageUrl,
                        initials: c.initials,
                        bgColor: AppColors.primary,
                        name: c.name,
                        phone: c.phoneNumber,
                        onChatTap: () => controller.startChat(c),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFA855F7), Color(0xFFEC4899)],
          ),
          shape: BoxShape.circle,
        ),
        child: FloatingActionButton(
          onPressed: () => Get.toNamed('/invitecontactscreen'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          highlightElevation: 0,
          child: Icon(Icons.add, color: Colors.white, size: 26.sp),
        ),
      ),
    );
  }
}
