import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: Colors.white,

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.heading.copyWith(
          color: AppColors.secondary,
        ),
        iconTheme: const IconThemeData(color: AppColors.secondary),

        // ✅ Force white status bar icons
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent, // transparent background
          statusBarIconBrightness: Brightness.light, // Android → white icons
          statusBarBrightness: Brightness.dark, // iOS → white icons
        ),
      ),

      textTheme: TextTheme(
        displayLarge: AppTextStyles.heading,
        bodyLarge: AppTextStyles.body,
        bodyMedium: AppTextStyles.body.copyWith(
          color: AppColors.textDark,
        ),
        labelLarge: AppTextStyles.button,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.secondary,
          textStyle: AppTextStyles.button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.secondary,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.secondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        hintStyle: AppTextStyles.body.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: Colors.black,

      appBarTheme: AppBarTheme(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.heading.copyWith(
          color: AppColors.secondary,
        ),
       // iconTheme: const IconThemeData(color: AppColors.secondary),

        // ✅ Keep white icons for dark mode too
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light, // Android → white
          statusBarBrightness: Brightness.dark, // iOS → white
        ),
      ),

      textTheme: TextTheme(
        displayLarge: AppTextStyles.heading.copyWith(color: Colors.white),
        bodyLarge: AppTextStyles.body.copyWith(color: Colors.white70),
        labelLarge: AppTextStyles.button.copyWith(color: Colors.white),
      ),
    );
  }
}
