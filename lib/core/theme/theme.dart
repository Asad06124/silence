import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true, // ✅ Enables Material 3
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
        systemOverlayStyle: const SystemUiOverlayStyle( // ✅ ensures white status bar icons
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light, // Android → white
          statusBarBrightness: Brightness.dark, // iOS → white
        ),
      ),

      // ✅ Material 3 TextTheme
      textTheme: TextTheme(
        displayLarge: AppTextStyles.heading,
        bodyLarge: AppTextStyles.body,
        bodyMedium: AppTextStyles.body.copyWith(
          color: AppColors.textDark,
        ),
        labelLarge: AppTextStyles.button,
      ),

      // ElevatedButton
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

      // FAB
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.secondary,
      ),

      // Input fields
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
        iconTheme: const IconThemeData(color: AppColors.secondary),
        systemOverlayStyle: const SystemUiOverlayStyle( // ✅ dark mode also safe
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
