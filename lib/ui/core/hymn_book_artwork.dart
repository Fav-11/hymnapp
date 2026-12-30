import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// 4:3 cloth-bound book artwork with hero radius and hairline border.
class HymnBookArtwork extends StatelessWidget {
  const HymnBookArtwork({
    super.key,
    this.imagePath = 'assets/173387.jpg',
    this.onTap,
  });

  final String imagePath;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(FsfRadius.hero),
            border: Border.all(
              color: FsfColors.border,
              width: 0.5,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(FsfRadius.hero),
            child: Image.asset(
              imagePath,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
      ),
    );
  }
}
