import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Honest empty state: circular wine badge, heading, description, and a
/// primary action button. Never shows placeholder hymn content.
class HymnEmptyState extends StatelessWidget {
  const HymnEmptyState({
    super.key,
    required this.icon,
    required this.heading,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String heading;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: FsfSpace.pause),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: FsfColors.wine,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 24, color: FsfColors.foreground),
          ),
          SizedBox(height: FsfSpace.margin),
          Text(
            heading,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: FsfSpace.stack),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: FsfSpace.margin),
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: FsfTouch.primaryButtonHeight,
              ),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: FsfColors.primary,
                  foregroundColor: FsfColors.foreground,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(FsfRadius.control),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
