import 'package:flutter/material.dart';

class AppColors {
  // Primary palette
  static const primary = Color(0xFF2196F3);
  static const primaryDark = Color(0xFF1565C0);
  static const accent = Color(0xFFFF9800);

  // Board backgrounds
  static const boardWhite = Color(0xFFFFFFFF);
  static const boardLight = Color(0xFFF5F5F5);
  static const boardDark = Color(0xFF1E1E2E);
  static const boardBlack = Color(0xFF000000);

  // UI surfaces
  static const surfaceLight = Color(0xFFFFFFFF);
  static const surfaceDark = Color(0xFF2A2A3E);
  static const panelLight = Color(0xFFF8F9FA);
  static const panelDark = Color(0xFF1E1E2E);

  // Drawing colors
  static const List<Color> drawingColors = [
    Color(0xFF9C27B0), // Purple
    Color(0xFFFF9800), // Orange
    Color(0xFF4CAF50), // Green
    Color(0xFF2196F3), // Blue
    Color(0xFFF44336), // Red
    Color(0xFF000000), // Black
    Color(0xFFFFFFFF), // White
    Color(0xFFE91E63), // Pink
    Color(0xFF00BCD4), // Cyan
    Color(0xFFFFEB3B), // Yellow
    Color(0xFF795548), // Brown
    Color(0xFF607D8B), // Blue Grey
    Color(0xFF8BC34A), // Light Green
    Color(0xFFFF5722), // Deep Orange
  ];

  // Board background colors
  static const List<Color> boardColors = [
    Color(0xFF9C27B0),
    Color(0xFFFF9800),
    Color(0xFF4CAF50),
    Color(0xFF2196F3),
    Color(0xFFF44336),
    Color(0xFF000000),
    Color(0xFFFFFFFF),
    Color(0xFFE91E63),
    Color(0xFF00BCD4),
    Color(0xFFFFEB3B),
    Color(0xFF1A237E),
    Color(0xFF1B5E20),
    Color(0xFF4A148C),
    Color(0xFFBF360C),
  ];
}

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ),
    fontFamily: 'Cairo',
    scaffoldBackgroundColor: AppColors.boardWhite,
    cardColor: AppColors.surfaceLight,
    dividerColor: Colors.grey.shade200,
    iconTheme: const IconThemeData(color: Colors.black87, size: 22),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(6),
      ),
      textStyle: const TextStyle(color: Colors.white, fontSize: 12, fontFamily: 'Cairo'),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    ),
    fontFamily: 'Cairo',
    scaffoldBackgroundColor: AppColors.boardDark,
    cardColor: AppColors.surfaceDark,
    dividerColor: Colors.white12,
    iconTheme: const IconThemeData(color: Colors.white70, size: 22),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(6),
      ),
      textStyle: const TextStyle(color: Colors.white, fontSize: 12, fontFamily: 'Cairo'),
    ),
  );
}