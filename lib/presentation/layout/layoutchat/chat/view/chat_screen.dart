import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/presentation/widgets/language_selection_dialogue.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          /// HEADER
          Container(
            width: double.infinity,
            height: 110.h,
            padding: EdgeInsets.only(
              left: 16.w,
              right: 16.w,
              top: 39.h,
              bottom: 12.h,
            ),
            decoration: BoxDecoration(color: AppColors.primary),
            child: Row(
              children: [
                /// Back Button
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 12.w),

                /// Avatar with online dot
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 22.r,
                      backgroundImage: AssetImage(
                        "assets/images/user_profile.png",
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 8.r,
                          backgroundColor: Color(0xFF4ADE80),
                          child: SvgPicture.asset(
                            "assets/icons/hand_icon.svg",
                            color: Colors.white,
                            width: 10.w,
                            height: 10.h,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 12.w),

                /// Name + Status
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Sergey A.",
                      style: GoogleFonts.poppins(
                        fontSize: 17.82.sp, // keeping your exact size
                        fontWeight: FontWeight.w700, // Bold
                        fontStyle: FontStyle.normal,
                        height: 1.0, // line-height: 100%
                        letterSpacing: 0, // letter-spacing: 0%
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 7.w),
                    Row(
                      children: [
                        SvgPicture.asset(
                          "assets/icons/hand_icon.svg",
                          width: 12.w,
                          height: 12.h,
                          color: Color(0xFF86EFAC),
                        ),
                        SizedBox(width: 4.w),

                        Text(
                          "Online",
                          style: GoogleFonts.poppins(
                            fontSize: 13.36.sp, // exact font size
                            fontWeight: FontWeight.w500, // Medium
                            fontStyle: FontStyle.normal,
                            height: 1.0, // line-height: 100%
                            letterSpacing: 0, // no spacing
                            color: const Color(0xFF86EFAC), // green
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          /// DATE CENTER
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                "Today, August 19",
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w400,
                  fontSize: 13.84.sp,
                  color: Color(0xFF6B7280),
                ),
              ),
            ),
          ),

          /// CHAT LIST
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ReceiverTile(
                    name: "Sergey",
                    message: "Hi Sergey! How about this project?",
                    time: "12:24 PM",
                  ),
                  SenderTile(
                    name: "Ella",
                    message:
                        "Hi there! 👋\nI will report to you as soon as possible.",
                    time: "12:25 PM",
                    isSeen: false, // Example: Not seen
                  ),
                  ReceiverTile(
                    name: "Sergey",
                    message: "Sound good! 🔥",
                    time: "12:28 PM",
                  ),
                  SenderTile(
                    name: "Ella",
                    message: "Okay! thanks Rahman!",
                    time: "12:30 PM",
                    isSeen: true, // Example: Seen
                  ),
                ],
              ),
            ),
          ),

          /// BOTTOM BAR
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 22.h),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFF3E8FF))),
            ),
            child: Row(
              children: [
                /// + Button
                GestureDetector(
                  onTap: () {},
                  child: Icon(Icons.add, color: AppColors.primary, size: 29.sp),
                ),
                SizedBox(width: 10.w),

                /// Typing Box
                Expanded(
                  child: Container(
                    height: 52.h,
                    padding: EdgeInsets.symmetric(horizontal: 18.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(1000.r),
                      border: Border.all(color: Color(0xFFF3E8FF), width: 1.15),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: "Type your message...",
                              border: InputBorder.none,
                            ),
                          ),
                        ),

                        /// Hand icon → opens language selection dialog
                        GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => const LanguageSelectionDialog(),
                            );
                          },
                          child: SvgPicture.asset(
                            "assets/icons/hand_icon.svg",
                            width: 20.w,
                            height: 20.h,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 10.w),

                /// Send button placeholder (use your svg here)
                CircleAvatar(
                  radius: 20.r,
                  backgroundColor: AppColors.primary,
                  child: SvgPicture.asset(
                    "assets/icons/send_icon.svg",
                    width: 20.w,
                    height: 20.h,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// RECEIVER MESSAGE TILE
class ReceiverTile extends StatelessWidget {
  final String name;
  final String message;
  final String time;

  const ReceiverTile({
    super.key,
    required this.name,
    required this.message,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 222.w,
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18.r),
              topRight: Radius.circular(18.r),
              bottomRight: Radius.circular(18.r),
              bottomLeft: Radius.circular(9.r),
            ),
            border: Border(
              left: BorderSide(color: AppColors.primary, width: 4.w),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SvgPicture.asset(
                    "assets/icons/hand_icon.svg",
                    width: 16.w,
                    height: 16.h,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    name,
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.w500, // Medium
                      fontSize: 13.84.sp,
                      color: AppColors.primary,
                      height: 1.0,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 9.h),
              Text(
                message,
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w400, // Regular
                  fontSize: 16.15.sp,
                  color: Colors.black,
                  height: 1.0,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 4.h),
        Padding(
          padding: EdgeInsets.only(left: 8.w),
          child: Text(
            time,
            style: TextStyle(fontSize: 10.sp, color: Colors.grey),
          ),
        ),
        SizedBox(height: 12.h),
      ],
    );
  }
}

/// SENDER MESSAGE TILE
class SenderTile extends StatelessWidget {
  final String name;
  final String message;
  final String time;
  final bool isSeen; // Added to track if message is seen

  const SenderTile({
    super.key,
    required this.name,
    required this.message,
    required this.time,
    this.isSeen = false, // Default to not seen
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            width: 304.w,
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18.r),
                topRight: Radius.circular(18.r),
                bottomRight: Radius.circular(9.r),
                bottomLeft: Radius.circular(18.r),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      "assets/icons/hand_icon.svg",
                      width: 16.w,
                      height: 16.h,
                      color: Colors.white,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      name,
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w500, // Medium
                        fontSize: 13.84.sp,
                        color: Colors.white,
                        height: 1.0,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Text(
                  message,
                  style: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w400, // Regular
                    fontSize: 16.15.sp,
                    color: Colors.white,
                    height: 1.0,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 4.h),
        Padding(
          padding: EdgeInsets.only(right: 8.w),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                time,
                style: TextStyle(fontSize: 10.sp, color: Colors.grey),
              ),
              SizedBox(width: 4.w),

              // ✅ Bold formal tick icons
              Icon(
                isSeen ? Icons.done_all_rounded : Icons.done_rounded,
                size: 16.sp, // slightly bigger for bold look
                color: isSeen ? AppColors.primary : Colors.grey,
              ),
            ],
          ),
        ),

        SizedBox(height: 12.h),
      ],
    );
  }
}
