import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import '../viewmodel/language_controller.dart';
import 'package:logger/logger.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  final LanguageController languageController = Get.find<LanguageController>();
  final Logger logger = Logger();
  int _selectedIndex = -1;
  bool _localeChecked = false;
  bool _isLoading = false; // Loading state for Done button

  final locales = const [
    Locale('en', 'US'),
    Locale('ar', 'EG'),
    Locale('he', 'IL'),
  ];

  final countryNames = ['United States', 'مصر', 'ישראל'];
  final languages = ['English', 'العربية', 'עברית'];
  final flags = [
    'assets/icons/us.svg',
    'assets/icons/egypt_fl.svg',
    'assets/icons/israel_fl.svg',
  ];

  late final bool isFirstTime;
  SharedPreferences? _prefs; // Cache SharedPreferences

  @override
  void initState() {
    super.initState();
    isFirstTime = Get.arguments?['fromSplash'] ?? false;
    _initPrefs();
    logger.i('LanguageScreen: Initialized, isFirstTime=$isFirstTime');
  }

  Future<void> _initPrefs() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      logger.i('LanguageScreen: SharedPreferences initialized');
    } catch (e, s) {
      logger.e('LanguageScreen: Failed to initialize SharedPreferences', error: e, stackTrace: s);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_localeChecked) {
      final currentLocale = context.locale;
      _selectedIndex = locales.indexWhere((l) =>
          l.languageCode == currentLocale.languageCode &&
          l.countryCode == currentLocale.countryCode);
      if (_selectedIndex == -1) _selectedIndex = 0;
      languageController.currentLocale.value = currentLocale;
      _localeChecked = true;
      logger.i('LanguageScreen: Initial locale set to $currentLocale, selectedIndex=$_selectedIndex');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondary,
      appBar: AppBar(
        backgroundColor: AppColors.secondary,
        elevation: 0,
        leading: isFirstTime
            ? const SizedBox()
            : IconButton(
                icon: SvgPicture.asset(
                  'assets/icons/arrow.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: ColorFilter.mode(AppColors.textDark, BlendMode.srcIn),
                ),
                onPressed: () {
                  logger.i('LanguageScreen: Back button pressed');
                  Navigator.of(context).pop();
                },
              ),
        title: HeadingDm20(
          easy.tr('language'),
          align: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _handleDone, // Disable button during loading
            child: _isLoading
                ? SizedBox(
                    width: 24.w,
                    height: 24.h,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.w,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  )
                : Text(
                    easy.tr('Done'),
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
      body: Stack(
        children: [
          Obx(() => Directionality(
                textDirection: languageController.currentLocale.value.languageCode == 'ar' ||
                        languageController.currentLocale.value.languageCode == 'he'
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: ListView.builder(
                    itemCount: locales.length,
                    itemBuilder: (context, index) {
                      return _buildLanguageItem(
                        index,
                        countryNames[index],
                        languages[index],
                        flags[index],
                      );
                    },
                  ),
                ),
              )),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLanguageItem(
      int index, String country, String language, String flagAsset) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: _isLoading
          ? null
          : () async {
              setState(() {
                _selectedIndex = index;
              });
              await languageController.changeLanguage(context, locales[index]);
              logger.i('LanguageScreen: Tapped language - ${languages[index]} (${locales[index]})');
              Get.snackbar(
                easy.tr('language_saved'),
                '${languages[index]} selected',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: AppColors.primary,
                colorText: Colors.white,
                margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                duration: const Duration(seconds: 2),
              );
            },
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 10.h),
        padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 10.w),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.textSecondary.withOpacity(0.5),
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
            SubHeadingDm16(
              language,
              align: TextAlign.center,
              color: const Color(0xFF666666),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleDone() async {
    setState(() {
      _isLoading = true; // Show loading indicator
    });

    try {
      // Set default locale only if none selected and different from current
      if (_selectedIndex == -1) {
        _selectedIndex = 0;
        final currentLocale = context.locale;
        if (currentLocale != locales[_selectedIndex]) {
          await languageController.changeLanguage(context, locales[_selectedIndex]);
          logger.i('LanguageScreen: Default locale set to ${locales[_selectedIndex]}');
        }
      }

      logger.i('LanguageScreen: Done pressed, locale=${locales[_selectedIndex]}, isFirstTime=$isFirstTime');
      logger.i('LanguageScreen: Can pop: ${Navigator.of(context).canPop()}');

      // Navigate immediately
      setState(() {
        _isLoading = false; // Hide loading indicator
      });

      if (isFirstTime) {
        logger.i('LanguageScreen: Navigating to /onboarding1');
        Get.offAllNamed('/onboarding1');
      } else {
        logger.i('LanguageScreen: Navigating back');
        Navigator.of(context).pop();
      }

      // Save SharedPreferences after navigation
      if (_prefs == null) {
        _prefs = await SharedPreferences.getInstance();
      }
      _prefs!.setBool('hasSelectedLanguage', true).then((_) {
        logger.i('LanguageScreen: hasSelectedLanguage saved');
      });
    } catch (e, s) {
      logger.e('LanguageScreen: Error in _handleDone', error: e, stackTrace: s);
      setState(() {
        _isLoading = false;
      });
      Get.offNamed('/settings'); // Fallback to settings
    }
  }
}