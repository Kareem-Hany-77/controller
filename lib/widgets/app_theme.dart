import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colors from the design sheet.
/// Ink is the base. Off-white is text and the ticket. Magenta is the main
/// action. Cyan is free, info and secondary.
class AppColors {
  static const ink = Color(0xFF0B0C15);
  static const card = Color(0xFF151729);
  static const card2 = Color(0xFF1E2140); // buttons inside cards
  static const offWhite = Color(0xFFF4F1EA);
  static const magenta = Color(0xFFFF3DC8);
  static const cyan = Color(0xFF05D9E8);
  static const muted = Color(0xFFA9ACC8);
  static const line = Color(0xFF2E3252);

  /// [c] with opacity [o] (0 to 1).
  static Color tint(Color c, double o) => c.withAlpha((o * 255).round());
}

/// Space Grotesk 700 for headings, Inter 400 and 600 for text.
class AppText {
  static TextStyle heading(double size, {Color? color}) =>
      GoogleFonts.spaceGrotesk(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.offWhite,
        height: 1.15,
      );

  static TextStyle body(
    double size, {
    FontWeight w = FontWeight.w400,
    Color? color,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: w,
        color: color ?? AppColors.offWhite,
      );

  static TextStyle muted(double size, {FontWeight w = FontWeight.w400}) =>
      body(size, w: w, color: AppColors.muted);
}

class AppTheme {
  /// Design sheet: buttons are 52 high with radius 14, cards radius 18.
  static const double buttonHeight = 52;
  static const double buttonRadius = 14;
  static const double cardRadius = 18;

  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.ink,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.magenta,
        onPrimary: AppColors.ink,
        secondary: AppColors.cyan,
        onSecondary: AppColors.ink,
        surface: AppColors.card,
        onSurface: AppColors.offWhite,
        error: AppColors.magenta,
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
        bodyColor: AppColors.offWhite,
        displayColor: AppColors.offWhite,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.card2,
        contentTextStyle: AppText.body(14),
        behavior: SnackBarBehavior.floating,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.offWhite
              : AppColors.muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.magenta
              : AppColors.line,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }
}
