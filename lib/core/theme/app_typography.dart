import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Type system: Fraunces for anything that wants a bit of personality
/// (big numbers, headings, the odd label), Manrope for everything else.
/// The serif keeps the calm dashboard from reading like a generic
/// sans-only productivity template.
class AppTypography {
  AppTypography._();

  static TextTheme textTheme(Color primary, Color secondary) {
    final display = GoogleFonts.fraunces(color: primary);
    final body = GoogleFonts.manrope(color: primary);
    final bodyMuted = GoogleFonts.manrope(color: secondary);

    return TextTheme(
      displayLarge: display.copyWith(fontSize: 44, fontWeight: FontWeight.w600, height: 1.05, letterSpacing: -0.5),
      displayMedium: display.copyWith(fontSize: 34, fontWeight: FontWeight.w600, height: 1.1, letterSpacing: -0.3),
      displaySmall: display.copyWith(fontSize: 26, fontWeight: FontWeight.w600, height: 1.15),
      headlineMedium: display.copyWith(fontSize: 22, fontWeight: FontWeight.w600, height: 1.2),
      headlineSmall: display.copyWith(fontSize: 19, fontWeight: FontWeight.w600, height: 1.25),
      titleLarge: body.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
      titleMedium: body.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
      titleSmall: body.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
      bodyLarge: body.copyWith(fontSize: 16, fontWeight: FontWeight.w500, height: 1.4),
      bodyMedium: body.copyWith(fontSize: 14, fontWeight: FontWeight.w500, height: 1.4),
      bodySmall: bodyMuted.copyWith(fontSize: 12, fontWeight: FontWeight.w500, height: 1.35),
      labelLarge: body.copyWith(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.2),
      labelMedium: bodyMuted.copyWith(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.4),
      labelSmall: bodyMuted.copyWith(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6),
    );
  }
}
