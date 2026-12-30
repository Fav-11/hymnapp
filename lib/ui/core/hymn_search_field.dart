import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Library search trigger and search input field.
///
/// Minimum height 56, control radius 12, card background with a hairline
/// border, magnifying glass tinted with the selected accent.
class HymnSearchField extends StatelessWidget {
  const HymnSearchField({
    super.key,
    this.hintText = 'Search by title, number, or lyric',
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.controller,
    this.readOnly = false,
    this.showClearButton = false,
  });

  final String hintText;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextEditingController? controller;

  /// True for the search screen, where the user types into the field.
  final bool readOnly;

  /// Shows the clear button while text is present.
  final bool showClearButton;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: FsfSpace.inset),
        decoration: BoxDecoration(
          color: FsfColors.card,
          borderRadius: BorderRadius.circular(FsfRadius.control),
          border: Border.all(
            color: FsfColors.border,
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.search,
              size: 22,
              color: FsfColors.selectedAccent,
            ),
            SizedBox(width: FsfSpace.item),
            Expanded(
              child: TextField(
                controller: controller,
                readOnly: readOnly,
                onTap: onTap,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                textInputAction: TextInputAction.search,
                style: const TextStyle(
                  fontSize: 16,
                  color: FsfColors.foreground,
                ),
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: const TextStyle(
                    fontSize: 16,
                    color: FsfColors.mutedForeground,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
            if (showClearButton && (controller?.text.isNotEmpty ?? false))
              SizedBox(
                width: FsfTouch.minimum,
                height: FsfTouch.minimum,
                child: IconButton(
                  icon: const Icon(
                    Icons.cancel,
                    size: 22,
                    color: FsfColors.mutedForeground,
                  ),
                  onPressed: () {
                    controller?.clear();
                    onChanged?.call('');
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
