import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart'; // Assuming GetX for navigation, can be replaced with standard Navigator

// Define your AppColors. If they are already defined in app_colors.dart, you can remove this.
// class AppColors {

//   static const Color lightGreyBackground = Color(0xFFE5E7EB); // For the progress indicators
// }

class StatusScreen extends StatefulWidget {
  const StatusScreen({super.key});

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> {
  // Example data for multiple statuses
  final int _numStatuses = 3;
  int _currentStatusIndex = 0; // Currently viewing the first status

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Background behind the status image
      body: Stack(
        children: [
          // 1. Full-screen Status Image/Video
          Positioned.fill(
            child: Image.asset(
              'assets/images/mountains.png', // Replace with your actual status image path
              fit: BoxFit.cover,
            ),
          ),

          // Dark overlay for text readability (optional, but helps with light backgrounds)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black26, // Top subtle dark
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black38, // Bottom darker for text
                  ],
                ),
              ),
            ),
          ),

          // 2. Status Progress Indicators
          Positioned(
            top: 50.h, // Adjusted for status bar and a bit of padding
            left: 20.w,
            right: 20.w,
            child: Row(
              children: List.generate(_numStatuses, (index) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 2.w,
                    ), // Space between lines
                    child: _StatusProgressIndicator(
                      isFilled:
                          index <=
                          _currentStatusIndex, // Fill if it's current or already seen
                    ),
                  ),
                );
              }),
            ),
          ),

          // 3. Top User Info Bar
          Positioned(
            top: 80.h, // Below progress indicators
            left: 10.w,
            right: 10.w,
            child: Row(
              children: [
                // Back Icon
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 28,
                  ),
                  onPressed: () {
                    // Handle back action
                    Get.back(); // Using GetX back, replace with Navigator.pop(context) if not using GetX
                  },
                ),
                SizedBox(width: 8.w),

                // Circular Avatar
                CircleAvatar(
                  radius: 24.r,
                  backgroundImage: const AssetImage(
                    'assets/images/user_profile.png',
                  ), // User's avatar
                  backgroundColor: AppColors.primary.withOpacity(
                    0.5,
                  ), // Fallback color
                ),
                SizedBox(width: 12.w),

                // Name and Time
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Alex Johnson',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '25 minutes ago', // Dynamic time
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  ),
                ),

                // Three Dot Icon
                IconButton(
                  icon: const Icon(
                    Icons.more_vert,
                    color: Colors.white,
                    size: 28,
                  ),
                  onPressed: () {
                    // Handle more options
                  },
                ),
              ],
            ),
          ),

          // 4. Story Text at the Bottom
          Positioned(
            left: 20.w,
            right: 20.w,
            bottom: 120.h, // Above the action icons
            child: Text(
              'Amazing sunset from my weekend hike! 🌄', // Dynamic story text
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
                fontSize: 20.31.sp,
                height: 31.59 / 20.31, // Calculate line-height from px values
                color: Colors.white,
                // leading-trim: NONE is not a direct Flutter property, handled by height
                // letter-spacing: 0% is default
              ),
              textAlign: TextAlign.start,
            ),
          ),

          // 5. Bottom Action Icons
      // 5. Bottom Action Icons
Positioned(
  right: 20.w,
  bottom: 40.h,
  child: Row(
    children: [
      // Heart Icon (now with a circular background)
      CircleAvatar(
        radius: 32.r, // Adjust radius to match the others
        backgroundColor: const Color(0x33000000), // Apply the specified color
        child: SvgPicture.asset(
          'assets/icons/like_button.svg',
          colorFilter: const ColorFilter.mode(
            Colors.white,
            BlendMode.srcIn,
          ),
          height: 28.h,
          width: 28.w,
        ),
      ),
      SizedBox(width: 10.w),

      // Reply Icon
      CircleAvatar(
        radius: 32.r,
        backgroundColor: const Color(0x33000000),
        child: SvgPicture.asset(
          'assets/icons/left_share.svg',
          colorFilter: const ColorFilter.mode(
            Colors.white,
            BlendMode.srcIn,
          ),
          height: 25.h,
          width: 25.w,
        ),
      ),
      SizedBox(width: 10.w),

      // Share Icon
      CircleAvatar(
        radius: 32.r,
        backgroundColor: const Color(0x33000000),
        child: SvgPicture.asset(
          'assets/icons/right_share.svg',
          colorFilter: const ColorFilter.mode(
            Colors.white,
            BlendMode.srcIn,
          ),
          height: 25.h,
          width: 25.w,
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

// Custom widget for the status progress indicators
class _StatusProgressIndicator extends StatelessWidget {
  final bool isFilled;

  const _StatusProgressIndicator({required this.isFilled});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 134.62660217285156.w, // Using .w for responsive width
      height: 4.512820720672607.h, // Using .h for responsive height
      decoration: BoxDecoration(
        color: isFilled
            ? const Color(0xFFE5E7EB)
            : const Color(0xFFE5E7EB).withOpacity(0.4),
        borderRadius: BorderRadius.circular(
          11280.92.r,
        ), // Very high radius for pill shape
      ),
    );
  }
}
