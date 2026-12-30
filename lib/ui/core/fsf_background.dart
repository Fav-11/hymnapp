import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// App-wide background: deep charcoal base with two soft red glows,
/// imitating the Hymn Admin login screen. The top-centre glow is the
/// primary burgundy; the bottom-right glow is the wine accent.
class FsfBackground extends StatelessWidget {
  const FsfBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return ColoredBox(
      color: FsfColors.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Top-centre glow (primary at 25% opacity in the admin design).
          Align(
            alignment: const Alignment(0, -0.83),
            child: _Glow(
              color: FsfColors.primary,
              opacity: 0.25,
              width: size.width * 2.0,
              height: size.width * 1.3,
            ),
          ),
          // Bottom-right glow (wine at 15% opacity in the admin design).
          Align(
            alignment: const Alignment(0.66, 1.04),
            child: _Glow(
              color: FsfColors.wine,
              opacity: 0.15,
              width: size.width * 1.3,
              height: size.width * 1.05,
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// A soft round light that fades out from its centre, like the blurred
/// circles on the admin login screen.
class _Glow extends StatelessWidget {
  const _Glow({
    required this.color,
    required this.opacity,
    required this.width,
    required this.height,
  });

  final Color color;
  final double opacity;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              color.withAlpha((opacity * 255).round()),
              color.withAlpha(0),
            ],
          ),
        ),
      ),
    );
  }
}
