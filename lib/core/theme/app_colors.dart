import 'package:flutter/material.dart';

/// Palette for the Student Personal Planner.
///
/// The idea is "ink and amber": a warm, low-light dark theme that still
/// feels rich rather than flat grey, paired with a parchment light theme
/// that shares the same amber anchor so switching themes never feels like
/// a different app.
class AppColors {
  AppColors._();

  // Dark theme
  static const Color inkBackground = Color(0xFF10131A);
  static const Color inkSurface = Color(0xFF1A1E28);
  static const Color inkSurfaceRaised = Color(0xFF232837);
  static const Color inkBorder = Color(0xFF2B303D);
  static const Color inkTextPrimary = Color(0xFFF4EEE2);
  static const Color inkTextSecondary = Color(0xFFA5A6B2);
  static const Color inkTextFaint = Color(0xFF6E717F);

  // Light theme
  static const Color parchmentBackground = Color(0xFFFBF6ED);
  static const Color parchmentSurface = Color(0xFFFFFFFF);
  static const Color parchmentSurfaceRaised = Color(0xFFF6EFE1);
  static const Color parchmentBorder = Color(0xFFE7DECB);
  static const Color parchmentTextPrimary = Color(0xFF221C14);
  static const Color parchmentTextSecondary = Color(0xFF6F675A);
  static const Color parchmentTextFaint = Color(0xFF9B9285);

  // Shared accents
  static const Color amber = Color(0xFFD9A257);
  static const Color amberBright = Color(0xFFEFC17E);
  // Deeper than `amber` on purpose: white button labels on top of this
  // need to clear WCAG AA (4.5:1) in the light theme, which the lighter
  // amber falls short of.
  static const Color amberDeep = Color(0xFF9C6B2E);

  static const Color clay = Color(0xFFC97B63);
  static const Color sage = Color(0xFF8FA687);
  static const Color dustyBlue = Color(0xFF7690AC);
  static const Color plum = Color(0xFF9A7BA8);

  static const Color success = Color(0xFF8FA687);
  static const Color danger = Color(0xFFCB6357);
  static const Color warning = amber;

  // Fixed set used to tag courses with distinct, calm colors.
  static const List<Color> courseTagPalette = [
    amber,
    clay,
    sage,
    dustyBlue,
    plum,
  ];

  static Color courseColorFor(int index) {
    return courseTagPalette[index % courseTagPalette.length];
  }
}
