import 'package:flutter/material.dart';

class AppColors {
  static const green = Color(0xFF1B4332);
  static const greenLight = Color(0xFF2D6A4F);
  static const gold = Color(0xFFD4AF37);
  static const ivory = Color(0xFFF8F9FA);
  static const paper = Color(0xFFFFFCF4);
  static const ink = Color(0xFF1F2933);
  static const muted = Color(0xFF6B7280);
  static const line = Color(0xFFE6E0D4);
}

class AppTheme {
  static ThemeData get light {
    final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.ivory,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.green,
        primary: AppColors.green,
        secondary: AppColors.gold,
        surface: AppColors.ivory,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.ivory,
        foregroundColor: AppColors.green,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.line),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, space: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.green.withOpacity(.12),
        labelTextStyle: MaterialStatePropertyAll(
          const TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700),
        ),
        iconTheme: const MaterialStatePropertyAll(IconThemeData(color: AppColors.green)),
      ),
      textTheme: base.textTheme.apply(
        fontFamily: 'Cairo',
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
    );
  }
}
