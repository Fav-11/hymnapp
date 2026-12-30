import 'package:flutter/material.dart';

/// fsfhymn design tokens.
/// Colors, spacing and radii come from the fsfhymn UI spec. Do not use
/// arbitrary values in screens; use these tokens instead.

/// Charcoal-first dark palette with warm ivory text and liturgical accents.
class FsfColors {
  FsfColors._();

  /// Page background: pure deep charcoal.
  static const Color background = Color(0xFF121212);

  /// Elevated cards and surfaces.
  static const Color card = Color(0xFF1B1B1D);

  /// Inputs and inset wells.
  static const Color input = Color(0xFF242426);

  /// Warm ivory primary text (prevents harsh white glare).
  static const Color foreground = Color(0xFFF5F0E8);

  /// Muted secondary text.
  static const Color mutedForeground = Color(0xFFA5A1A0);

  /// Liturgical deep burgundy, the primary accent.
  static const Color primary = Color(0xFF800020);

  /// Wine accent, used for badge fills.
  static const Color wine = Color(0xFFA83250);

  /// Highlight accent for icons and tints.
  static const Color selectedAccent = Color(0xFFD58B9B);

  /// Hairline borders and dividers.
  static const Color border = Color(0xFF343235);
}

/// Strict spacing steps. Do not invent padding values.
class FsfSpace {
  FsfSpace._();

  static const double inline = 4;
  static const double stack = 8;
  static const double item = 12;
  static const double inset = 16;
  static const double margin = 20;
  static const double group = 32;
  static const double pause = 48;
  static const double hero = 96;
}

/// Corner radii.
class FsfRadius {
  FsfRadius._();

  static const double control = 12;
  static const double card = 22;
  static const double hero = 28;
}

/// Minimum touch target sizes from the usability rules.
class FsfTouch {
  FsfTouch._();

  /// Smallest allowed tappable size.
  static const double minimum = 44;

  /// Primary call-to-action minimum height.
  static const double primaryButtonHeight = 52;
}
