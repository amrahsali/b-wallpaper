import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color background    = Color(0xFF080810);
  static const Color surface       = Color(0xFF10101C);
  static const Color surfaceVariant= Color(0xFF1A1A2E);
  static const Color primary       = Color(0xFF00FF87);
  static const Color secondary     = Color(0xFFFFD700);
  static const Color cardBg        = Color(0xFF1A1A2E);
  static const Color border        = Color(0xFF2A2A4A);
  static const Color textPrimary   = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9E9EA8);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00FF87), Color(0xFF00C853)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF080810), Color(0xFF0D1B2A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppTheme {
  static ThemeData get dark => ThemeData(
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surface,
    ),
    textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      elevation: 0,
      iconTheme: IconThemeData(color: AppColors.textPrimary),
    ),
  );
}
