import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';

// Reusable Header Widget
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
        mainAxisAlignment: MainAxisAlignment.center,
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
          SizedBox(width: 48.w),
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

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.secondary,
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
          final availableHeight = constraints.maxHeight;

          return Column(
            children: [
              // Header and search bar section
              ClipRRect(
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(30.r)),
                child: Container(
                  color: AppColors.primary,
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        HeaderWidget(
                          title: "Contacts",
                          onBackPressed: () => Navigator.pop(context),
                        ),
                        Container(
                          color: AppColors.primary,
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Container(
                            height: 50.h,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Color(0xFFE5E7EB).withOpacity(0.5),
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
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: AppColors.primary,
                                          ),
                                          child: TextField(
                                            controller: _searchController, // Use state-managed controller
                                            style: TextStyle(color: Colors.white),
                                            decoration: InputDecoration(
                                              hintText: "Search Contacts...",
                                              hintStyle: TextStyle(
                                                color: Colors.white,
                                                fontSize: 14.sp,
                                              ),
                                              border: InputBorder.none,
                                              filled: true,
                                              fillColor: Color(0xFFE5E7EB).withOpacity(0.5),
                                              contentPadding: EdgeInsets.symmetric(
                                                vertical: 12.h,
                                              ),
                                            ),
                                            onSubmitted: (query) {
                                              if (query.isNotEmpty) {
                                                Navigator.pushNamed(context, '/invitecontactscreen', arguments: query);
                                              }
                                            }, // Navigate on Enter
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Scrollable content section
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: 16.w,
                    right: 16.w,
                    top: 12.h,
                    bottom: 12.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20.h),
                      /// Import + Scan QR
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {},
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
                                "Import",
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
                                "Scan QR",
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
                      /// Recent Contacts Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          HeadingText(
                            "Recent Contacts",
                            color: AppColors.textDark,
                            fontSize: 18.sp,
                            isBold: true,
                          ),
                          BodyText(
                            "4 contacts",
                            color: AppColors.textSecondary,
                            fontSize: 16.sp,
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      /// Contact List (reusable widget)
                      ContactTile(
                        initials: "AJ",
                        bgColor: Colors.purple,
                        name: "Alex Johnson",
                        phone: "+1 (555) 123-4567",
                      ),
                      ContactTile(
                        imageUrl:
                            "https://randomuser.me/api/portraits/women/44.jpg",
                        name: "Sarah Chen",
                        phone: "+1 (555) 987-6543",
                      ),
                      ContactTile(
                        imageUrl: "https://randomuser.me/api/portraits/men/32.jpg",
                        name: "Mike Rodriguez",
                        phone: "+1 (555) 456-7890",
                      ),
                      ContactTile(
                        initials: "JD",
                        bgColor: Colors.blue,
                        name: "Jane Doe",
                        phone: "+1 (555) 321-9876",
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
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
    highlightElevation: 0, // Remove blackish border on press
    child: Icon(Icons.add, color: Colors.white, size: 26.sp),
  ),
)
    );
  }
}

// Contact Tile
class ContactTile extends StatelessWidget {
  final String? imageUrl;
  final String? initials;
  final Color? bgColor;
  final String name;
  final String phone;

  const ContactTile({
    super.key,
    this.imageUrl,
    this.initials,
    this.bgColor,
    required this.name,
    required this.phone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// Avatar
          imageUrl != null
              ? CircleAvatar(
                  radius: 25.r,
                  backgroundImage: NetworkImage(imageUrl!),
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
                  name.isNotEmpty ? name : "No Name",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    fontSize: 17.53.sp,
                    color: Color(0xFF1F2937),
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                SizedBox(height: 4.h),
                Text(
                  phone.isNotEmpty ? phone : "No Phone",
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14.sp,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),

          /// Action Icon (Replaced with SVG)
          CircleAvatar(
            radius: 25.r,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: SvgPicture.asset(
              'assets/icons/chat_button.svg',
              height: 50.h,
              width: 50.w,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}