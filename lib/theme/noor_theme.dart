/// Noor Design System [ThemeData] definition for Halal Reminders.
library;

import 'package:flutter/material.dart';

import 'noor_colors.dart';
import 'noor_spacing.dart';
import 'noor_typography.dart';

/// Provides the Material [ThemeData] configured with Noor DS tokens.
abstract final class NoorTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: NoorColors.accentPrimary,
      onPrimary: NoorColors.textInverse,
      primaryContainer: NoorColors.accentSubtle,
      onPrimaryContainer: NoorColors.textOnActive,
      secondary: NoorColors.statusSuccess,
      onSecondary: NoorColors.textInverse,
      secondaryContainer: NoorColors.statusSuccessSurface,
      onSecondaryContainer: NoorColors.textOnActive,
      error: NoorColors.statusError,
      onError: NoorColors.textInverse,
      surface: NoorColors.surfaceCard,
      onSurface: NoorColors.textPrimary,
      onSurfaceVariant: NoorColors.textSecondary,
      outline: NoorColors.borderSubtle,
      surfaceContainerLowest: NoorColors.surfaceCard,
      surfaceContainerLow: NoorColors.surfaceControl,
      surfaceContainer: NoorColors.surfaceCanvas,
      inverseSurface: NoorColors.surfaceInverse,
      onInverseSurface: NoorColors.textInverse,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: NoorTypography.fontFamily,
      scaffoldBackgroundColor: NoorColors.surfaceCanvas,
      textTheme: NoorTypography.textTheme,
      dividerTheme: const DividerThemeData(
        color: NoorColors.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      cardTheme: const CardThemeData(
        color: NoorColors.surfaceCard,
        elevation: 1.5,
        shadowColor: Color(0x12000000),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: NoorRadii.card,
          side: BorderSide(color: NoorColors.borderSubtle),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: NoorColors.surfaceInverse,
          foregroundColor: NoorColors.textInverse,
          elevation: 0,
          minimumSize: const Size(44, 44),
          padding: NoorSpacing.controlPadding,
          shape: const RoundedRectangleBorder(
            borderRadius: NoorRadii.control,
          ),
          textStyle: NoorTypography.labelTab,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: NoorColors.textPrimary,
          backgroundColor: NoorColors.surfaceCard,
          side: const BorderSide(color: NoorColors.borderSubtle),
          minimumSize: const Size(44, 44),
          padding: NoorSpacing.controlPadding,
          shape: const RoundedRectangleBorder(
            borderRadius: NoorRadii.control,
          ),
          textStyle: NoorTypography.labelTab,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(
            horizontal: NoorSpacing.s12,
            vertical: NoorSpacing.s8,
          ),
          textStyle: NoorTypography.labelTab,
        ),
      ),
      chipTheme: ChipThemeData(
        padding: const EdgeInsets.symmetric(
          horizontal: NoorSpacing.s12,
          vertical: 6,
        ),
        labelStyle: NoorTypography.labelTab,
        shape: const RoundedRectangleBorder(
          borderRadius: NoorRadii.pill,
          side: BorderSide(color: NoorColors.borderSubtle),
        ),
        selectedColor: NoorColors.statusSuccessSurface,
        backgroundColor: NoorColors.surfaceCard,
        checkmarkColor: NoorColors.accentPrimary,
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(
          horizontal: NoorSpacing.s16,
          vertical: 4,
        ),
        minVerticalPadding: NoorSpacing.s8,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: NoorColors.surfaceCard,
        contentPadding: NoorSpacing.controlPadding,
        border: OutlineInputBorder(
          borderRadius: NoorRadii.control,
          borderSide: BorderSide(color: NoorColors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: NoorRadii.control,
          borderSide: BorderSide(color: NoorColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: NoorRadii.control,
          borderSide: BorderSide(color: NoorColors.accentPrimary, width: 1.5),
        ),
      ),
    );
  }
}
