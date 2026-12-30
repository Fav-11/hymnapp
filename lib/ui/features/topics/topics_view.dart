import 'package:flutter/material.dart';

import '../../../ui/core/hymn_empty_state.dart';
import '../../../ui/core/hymn_page.dart';

/// Categories tab. No topic data exists in the catalog yet, so this shows
/// the honest empty state with a call to action.
class TopicsView extends StatelessWidget {
  const TopicsView({super.key, this.onBrowseHymns});

  final VoidCallback? onBrowseHymns;

  @override
  Widget build(BuildContext context) {
    return HymnPage(
      title: 'Categories',
      body: HymnEmptyState(
        icon: Icons.grid_view,
        heading: 'No categories yet',
        description:
            'Hymn topics will appear here once the catalog includes them. '
            'You can still browse every hymn in the library.',
        actionLabel: onBrowseHymns == null ? null : 'Browse the library',
        onAction: onBrowseHymns,
      ),
    );
  }
}
