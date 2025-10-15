import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import '../viewmodel/language_controller.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  final languageController = Get.find<LanguageController>();
  int _selectedIndex = -1;
  bool _localeChecked = false;

  final locales = const [
    Locale('en', 'US'),
    Locale('ar', 'EG'),
    Locale('he', 'IL'),
    Locale('it', 'IT'),
  ];

  final countryNames = ['united_states', 'egypt', 'israel', 'italy'];
  final languages = ['english', 'arabic', 'hebrew', 'italian'];
  final flags = [
    'assets/icons/us_flag.svg',
    'assets/icons/egypt_flag.svg',
    'assets/icons/israel_flag.svg',
    'assets/icons/italy_flag.svg',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_localeChecked) {
      final currentLocale = context.locale;
      _selectedIndex = locales.indexWhere((l) => l == currentLocale);
      if (_selectedIndex == -1) _selectedIndex = 0;
      _localeChecked = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondary,
      appBar: AppBar(
        backgroundColor: AppColors.secondary,
        elevation: 0,
        leading: IconButton(
          icon: SvgPicture.asset(
            'assets/icons/arrow.svg',
            width: 24.w,
            height: 24.h,
            colorFilter: ColorFilter.mode(AppColors.textDark, BlendMode.srcIn),
          ),
          onPressed: () => Get.back(),
        ),
        title: HeadingDm20(
          tr('language'),
          align: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: _handleDone,
            child: Text(
              tr('done'),
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontWeight: FontWeight.w700,
                fontSize: 16.sp,
                color: AppColors.primary,
              ),
            ),
          ),
          SizedBox(width: 20.w),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: ListView.builder(
          itemCount: locales.length,
          itemBuilder: (context, index) {
            return _buildLanguageItem(
              index,
              tr(countryNames[index]),
              tr(languages[index]),
              flags[index],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLanguageItem(int index, String country, String language, String flagAsset) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 10.h),
        padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 10.w),
        decoration: BoxDecoration(
          border: Border.all(
            color: _selectedIndex == index
                ? AppColors.primary
                : AppColors.textSecondary.withOpacity(0.5),
            width: 1.w,
          ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            SvgPicture.asset(flagAsset, width: 24.w, height: 24.h),
            SizedBox(width: 8.w),
            SubHeadingDm16(country, align: TextAlign.start),
            const Spacer(),
            SubHeadingDm16(language, align: TextAlign.center, color: const Color(0xFF666666)),
          ],
        ),
      ),
    );
  }

  Future<void> _handleDone() async {
    if (_selectedIndex == -1) _selectedIndex = 0;

    final selectedLocale = locales[_selectedIndex];

    await languageController.changeLanguage(context, selectedLocale);

    final bool isFirstTime = Get.arguments?['isFirstTime'] ?? false;
    if (isFirstTime) {
      Get.offNamed('/onboarding1');
    } else {
      Get.back();
    }
  }
}
