import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondary,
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
          onPressed: () {},
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Icon(Icons.add, color: Colors.white, size: 26.sp),
        ),
      ),
      body: Column(
        children: [
          // Top area with AppBar and search bar
          ClipRRect(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(30.r),
            ),
            child: Container(
              color: AppColors.primary,
              child: SafeArea(
                child: Column(
                  children: [
                    // Header with title
                    Container(
                      color: AppColors.primary,
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                              size: 22.sp,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                          Expanded(
                            child: HeadingText(
                              "Contacts",
                              color: Colors.white,
                              fontSize: 22.sp,
                            ),
                          ),
                          SizedBox(width: 48.w),
                        ],
                      ),
                    ),
                    // Search bar
                    Container(
                      color: AppColors.primary,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          color: AppColors.primary, // Base color
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Stack(
                          children: [
                            // Base layer with primary color
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            // Overlay with second color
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
                                    child: TextField(
                                      style: TextStyle(
                                        color: Colors.white,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: "Search Contacts...",
                                        hintStyle: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14.sp,
                                        ),
                                        border: InputBorder.none,
                                        filled: true,
                                        fillColor: Color(0xFFE5E7EB).withOpacity(0.5), // Overlay color
                                        contentPadding: EdgeInsets.symmetric(vertical: 12.h),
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
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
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
                          onPressed: () {},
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
                        "12 contacts",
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
      ),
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
    // Debug print to check if name is being passed
    // print("ContactTile name: $name");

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
                  name.isNotEmpty
                      ? name
                      : "No Name", // Fallback if name is empty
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