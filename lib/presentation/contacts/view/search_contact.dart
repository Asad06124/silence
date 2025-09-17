import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';


class SearchContactScreen extends StatefulWidget {
  const SearchContactScreen({super.key});

  @override
  State<SearchContactScreen> createState() => _SearchContactScreenState();
}

class _SearchContactScreenState extends State<SearchContactScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _contacts = [
    {
      "name": "Alex Johnson",
      "phone": "+1 (555) 123-4567",
      "initials": "AJ",
      "bgColor": Colors.purple,
    },
    {
      "name": "Sarah Chen",
      "phone": "+1 (555) 987-6543",
      "imageUrl": "https://randomuser.me/api/portraits/women/44.jpg",
    },
    {
      "name": "Mike Rodriguez",
      "phone": "+1 (555) 456-7890",
      "imageUrl": "https://randomuser.me/api/portraits/men/32.jpg",
    },
    {
      "name": "Jane Doe",
      "phone": "+1 (555) 321-9876",
      "initials": "JD",
      "bgColor": Colors.blue,
    },
  ];
  List<Map<String, dynamic>> _filteredContacts = [];

  @override
  void initState() {
    super.initState();
    _filteredContacts = _contacts; // Initial list
    _searchController.addListener(_filterContacts);
  }

  void _filterContacts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredContacts = _contacts.where((contact) {
        final name = contact["name"].toString().toLowerCase();
        return name.contains(query);
      }).toList();
    });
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
      body: Column(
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
                      title: "Search Contacts",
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
                                        controller: _searchController,
                                        style: TextStyle(color: Colors.white),
                                        decoration: InputDecoration(
                                          hintText: "Search Contacts...",
                                          hintStyle: TextStyle(
                                            color: Colors.white,
                                            fontSize: 14.sp,
                                          ),
                                          border: InputBorder.none,
                                          filled: true,
                                          fillColor: Color(
                                            0xFFE5E7EB,
                                          ).withOpacity(0.5),
                                          contentPadding: EdgeInsets.symmetric(
                                            vertical: 12.h,
                                          ),
                                        ),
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
          // Scrollable contact list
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
                  SizedBox(height: 24.h),

                  /// Recent Contacts Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      HeadingText(
                        "Search Results",
                        color: AppColors.textDark,
                        fontSize: 18.sp,
                        isBold: true,
                      ),
                      BodyText(
                        "${_filteredContacts.length} contacts",
                        color: AppColors.textSecondary,
                        fontSize: 16.sp,
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),

                  /// Contact List
                  ..._filteredContacts
                      .map(
                        (contact) => ContactTile(
                          imageUrl: contact["imageUrl"],
                          initials: contact["initials"],
                          bgColor: contact["bgColor"],
                          name: contact["name"],
                          phone: contact["phone"],
                        ),
                      )
                      .toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// Reusable Header Widget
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
        mainAxisAlignment: MainAxisAlignment.center,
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

          /// Action Icon (Replaced with Rectangular Invite Button)
          /// Action Icon (Invite button with SVG only, no background)
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, '/invitecontactscreen');
            },
            child: SvgPicture.asset(
              'assets/icons/invite_icon.svg',
              height: 31.h,
              width: 31.w,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
