import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Standard page wrapper for fsfhymn screens.
///
/// Provides the branded header row, the large screen title, a readable
/// content width, and keyboard/safe-area handling.
class HymnPage extends StatelessWidget {
  const HymnPage({
    super.key,
    required this.title,
    required this.body,
    this.header,
    this.bottomBar,
  });

  /// Large display heading below the wordmark.
  final String title;

  /// Page content, laid out below the header.
  final Widget body;

  /// Optional widget between the title and the body (for example a search
  /// field that must scroll with the content).
  final Widget? header;

  /// Optional widget pinned above the bottom edge (scroll-to-top buttons).
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final viewPadding = MediaQuery.viewPaddingOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final width = MediaQuery.sizeOf(context).width;
    final contentWidth = width.clamp(0.0, 600.0);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: viewPadding.bottom),
              child: Center(
                child: SizedBox(
                  width: contentWidth,
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      FsfSpace.inset,
                      FsfSpace.stack,
                      FsfSpace.inset,
                      FsfSpace.group,
                    ),
                    children: [
                      const _BrandedRow(),
                      SizedBox(height: FsfSpace.group),
                      Text(
                        title,
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      if (header != null) ...[
                        SizedBox(height: FsfSpace.margin),
                        header!,
                      ],
                      SizedBox(height: FsfSpace.margin),
                      body,
                    ],
                  ),
                ),
              ),
            ),
            if (bottomBar != null)
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(bottom: viewPadding.bottom),
                  child: bottomBar!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BrandedRow extends StatelessWidget {
  const _BrandedRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: FsfColors.primary,
            borderRadius: BorderRadius.circular(FsfRadius.control),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(FsfRadius.control),
            child: Image.asset(
              'assets/fsflogo2.jpg',
              fit: BoxFit.cover,
              width: 36,
              height: 36,
            ),
          ),
        ),
        SizedBox(width: FsfSpace.item),
        const Text(
          'fsfhymn',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: FsfColors.foreground,
          ),
        ),
      ],
    );
  }
}
