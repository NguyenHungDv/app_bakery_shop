import 'package:flutter/material.dart';

class AppColors {
  // Bảng màu – Rose Macaron 🌸
  static const Color blushWhite = Color(0xFFFFF0F5); // Màu nền chính
  static const Color deepRose = Color(0xFFE05A8A); // Màu CTA, giá, highlight
  static const Color petalPink = Color(0xFFF9B8D0); // Card, chip active
  static const Color softBlossom = Color(0xFFF7E6EF); // Nền card thứ cấp, input
  static const Color berryDark = Color(0xFF4A1A30); // Text tiêu đề chính
  static const Color mutedRose = Color(0xFFB07090); // Text phụ, placeholder

  // Màu trạng thái đơn hàng
  static const Color statusPendingBg = Color(0xFFFFF8E1);
  static const Color statusPendingText = Color(0xFF7A5500);
  
  static const Color statusConfirmedBg = Color(0xFFEEF3FF);
  static const Color statusConfirmedText = Color(0xFF1A3A8A);

  static const Color statusPreparingBg = Color(0xFFFFF0F5);
  static const Color statusPreparingText = Color(0xFF7D2D4F);

  static const Color statusShippingBg = Color(0xFFE8F4FD);
  static const Color statusShippingText = Color(0xFF0B4A7A);

  static const Color statusCompletedBg = Color(0xFFEDFAF3);
  static const Color statusCompletedText = Color(0xFF1A5C3A);

  static const Color statusCancelledBg = Color(0xFFF5F5F5);
  static const Color statusCancelledText = Color(0xFF555555);
}

class AppThemes {
  static ThemeData get lightTheme {
    return ThemeData(
      colorScheme: const ColorScheme.light(
        primary: AppColors.deepRose,
        secondary: AppColors.petalPink,
        surface: AppColors.blushWhite,
        onPrimary: Colors.white,
        onSurface: AppColors.berryDark,
      ),
      scaffoldBackgroundColor: AppColors.blushWhite,
      fontFamily: 'Nunito',
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.blushWhite,
        foregroundColor: AppColors.berryDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.berryDark,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.deepRose,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 28),
          elevation: 2,
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.deepRose,
          side: const BorderSide(color: AppColors.deepRose, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 28),
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 3,
        shadowColor: AppColors.petalPink.withValues(alpha: 0.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.softBlossom,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.deepRose, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
        hintStyle: const TextStyle(
          fontFamily: 'Nunito',
          color: AppColors.mutedRose,
          fontSize: 14,
        ),
        labelStyle: const TextStyle(
          fontFamily: 'Nunito',
          color: AppColors.berryDark,
          fontSize: 14,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontFamily: 'Poppins', fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.berryDark),
        displayMedium: TextStyle(fontFamily: 'Poppins', fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.berryDark),
        displaySmall: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.berryDark),
        bodyLarge: TextStyle(fontFamily: 'Nunito', fontSize: 16, color: AppColors.berryDark),
        bodyMedium: TextStyle(fontFamily: 'Nunito', fontSize: 14, color: AppColors.berryDark),
        bodySmall: TextStyle(fontFamily: 'Nunito', fontSize: 12, color: AppColors.mutedRose),
      ),
    );
  }
}
