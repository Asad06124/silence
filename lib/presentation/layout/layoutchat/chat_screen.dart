import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:silence/core/theme/app_colors.dart';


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
            height: 100.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20.r),
                bottomRight: Radius.circular(20.r),
              ),
            ),
            child: Row(
              children: [
                /// Back Button
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.arrow_back, color: Colors.white, size: 24.sp),
                ),
                SizedBox(width: 12.w),

                /// Avatar
                CircleAvatar(
                  radius: 22.r,
                  backgroundImage: AssetImage("assets/images/user_profile.png"),
                ),
                SizedBox(width: 12.w),

                /// Name + Status
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Sergey A.",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Row(
                      children: [
                        SvgPicture.asset(
                          "assets/icons/hand_icon.svg",
                          width: 12.w,
                          height: 12.h,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          "Online",
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.white,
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
            child: Text(
              "Today, August 19",
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey,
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
                  SizedBox(height: 12.h),
                  SenderTile(
                    name: "Ella",
                    message: "Hi there! 👋\nI will report to you as soon as possible.",
                    time: "12:25 PM",
                  ),
                  SizedBox(height: 12.h),
                  ReceiverTile(
                    name: "Sergey",
                    message: "Sound good! 🔥",
                    time: "12:28 PM",
                  ),
                  SizedBox(height: 12.h),
                  SenderTile(
                    name: "Ella",
                    message: "Okay! thanks Rahman!",
                    time: "12:30 PM",
                  ),
                ],
              ),
            ),
          ),

          /// BOTTOM BAR
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              children: [
                /// + Button
                GestureDetector(
                  onTap: () {},
                  child: Icon(Icons.add, color: AppColors.primary, size: 26.sp),
                ),
                SizedBox(width: 10.w),

                /// Text Field
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Type your message...",
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),

                /// Hand icon
                SvgPicture.asset("assets/icons/hand.svg", width: 26.w, height: 26.h),
                SizedBox(width: 10.w),

                /// Send button
                CircleAvatar(
                  radius: 20.r,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.send, color: Colors.white, size: 20.sp),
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
    return Container(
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
          left: BorderSide(
            color: AppColors.primary,
            width: 4.w,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset("assets/icons/hand_icon.svg", width: 16.w, height: 16.h),
              SizedBox(width: 6.w),
              Text(name, style: TextStyle(color: AppColors.primary, fontSize: 12.sp)),
            ],
          ),
          SizedBox(height: 6.h),
          Text(message, style: TextStyle(fontSize: 14.sp, color: Colors.black)),
          SizedBox(height: 6.h),
          Text(time, style: TextStyle(fontSize: 10.sp, color: Colors.grey)),
        ],
      ),
    );
  }
}

/// SENDER MESSAGE TILE
class SenderTile extends StatelessWidget {
  final String name;
  final String message;
  final String time;

  const SenderTile({
    super.key,
    required this.name,
    required this.message,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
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
                SvgPicture.asset("assets/icons/hand_icon.svg",
                    width: 16.w, height: 16.h, color: Colors.white),
                SizedBox(width: 6.w),
                Text(name,
                    style: TextStyle(color: Colors.white, fontSize: 12.sp)),
              ],
            ),
            SizedBox(height: 6.h),
            Text(message,
                style: TextStyle(fontSize: 14.sp, color: Colors.white)),
            SizedBox(height: 6.h),
            Text(time,
                style: TextStyle(fontSize: 10.sp, color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}
