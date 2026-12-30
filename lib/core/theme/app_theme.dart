import 'package:flutter/material.dart';

import 'tokens.dart';

/// Builds the fsfhymn dark theme from the design tokens.
ThemeData buildFsfTheme() {
  final colorScheme = ColorScheme.dark(
    primary: FsfColors.primary,
    onPrimary: FsfColors.foreground,
    secondary: FsfColors.wine,
    onSecondary: FsfColors.foreground,
    surface: FsfColors.background,
    onSurface: FsfColors.foreground,
    error: FsfColors.wine,
    onError: FsfColors.foreground,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    // Transparent so the app-wide gradient background (FsfBackground) shows
    // through every screen.
    scaffoldBackgroundColor: Colors.transparent,
    splashFactory: InkSparkle.splashFactory,
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w500,
        height: 42 / 34,
        color: FsfColors.foreground,
      ),
      titleMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: FsfColors.foreground,
      ),
      bodyLarge: TextStyle(
        fontSize: 17,
        height: 23 / 17,
        color: FsfColors.mutedForeground,
      ),
      bodyMedium: TextStyle(
        fontSize: 16,
        height: 22 / 16,
        color: FsfColors.foreground,
      ),
      labelMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
        color: FsfColors.foreground,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: FsfColors.card,
      indicatorColor: FsfColors.primary,
      surfaceTintColor: Colors.transparent,
      height: 68,
      labelTextStyle: WidgetStatePropertyAll(
        const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: FsfColors.mutedForeground,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 24,
          color: selected ? FsfColors.foreground : FsfColors.mutedForeground,
        );
      }),
    ),
    dividerTheme: const DividerThemeData(
      color: FsfColors.border,
      thickness: 0.5,
      space: 1,
    ),
  );
}
