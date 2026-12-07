/// Noor Design System typography tokens extracted from Figma (`Noor DS`).
library;

import 'package:flutter/material.dart';

import 'noor_colors.dart';

/// Typography scale using the `Sora` font family.
abstract final class NoorTypography {
  static const String fontFamily = 'Sora';

  // Display
  static const TextStyle displayCollectorNumber = TextStyle(
    fontFamily: fontFamily,
    fontSize: 48,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: 0,
    color: NoorColors.textPrimary,
  );

  static const TextStyle displayPointBalance = TextStyle(
    fontFamily: fontFamily,
    fontSize: 48,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: 0,
    color: NoorColors.textPrimary,
  );

  // Headings
  static const TextStyle headingHero = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: 0,
    color: NoorColors.textPrimary,
  );

  static const TextStyle headingGreeting = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.35,
    letterSpacing: -0.6,
    color: NoorColors.textPrimary,
  );

  static const TextStyle headingSection = TextStyle(
    fontFamily: fontFamily,
    fontSize: 21,
    fontWeight: FontWeight.w400,
    height: 1.35,
    letterSpacing: 0,
    color: NoorColors.textPrimary,
  );

  static const TextStyle headingMonth = TextStyle(
    fontFamily: fontFamily,
    fontSize: 19,
    fontWeight: FontWeight.w400,
    height: 1.35,
    letterSpacing: 0,
    color: NoorColors.textPrimary,
  );

  // Labels
  static const TextStyle labelDate = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.35,
    letterSpacing: 0,
    color: NoorColors.textPrimary,
  );

  static const TextStyle labelMetric = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0,
    color: NoorColors.textPrimary,
  );

  static const TextStyle labelPrayer = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.35,
    letterSpacing: 0,
    color: NoorColors.textPrimary,
  );

  static const TextStyle labelTab = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.35,
    letterSpacing: 0,
    color: NoorColors.textPrimary,
  );

  static const TextStyle labelOverline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 1.4,
    color: NoorColors.textSecondary,
  );

  // Body
  static const TextStyle bodyStory = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0,
    color: NoorColors.textPrimary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 0,
    color: NoorColors.textSecondary,
  );

  // Captions & Symbols
  static const TextStyle captionDefault = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.35,
    letterSpacing: 0,
    color: NoorColors.textMuted,
  );

  static const TextStyle captionDefaultRegular = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.35,
    letterSpacing: 0,
    color: NoorColors.textMuted,
  );

  static const TextStyle captionCompact = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.35,
    letterSpacing: 0,
    color: NoorColors.textMuted,
  );

  static const TextStyle symbolArrow = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w400,
    height: 1.25,
    letterSpacing: 0,
    color: NoorColors.textPrimary,
  );

  /// Maps Noor DS styles onto Material [TextTheme].
  static TextTheme get textTheme => const TextTheme(
        displayLarge: displayCollectorNumber,
        displayMedium: displayPointBalance,
        headlineMedium: headingHero,
        headlineSmall: headingGreeting,
        titleLarge: headingSection,
        titleMedium: headingMonth,
        titleSmall: labelDate,
        bodyLarge: bodyStory,
        bodyMedium: bodySmall,
        bodySmall: captionDefaultRegular,
        labelLarge: labelMetric,
        labelMedium: labelPrayer,
        labelSmall: labelOverline,
      );
}
