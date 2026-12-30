import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../ui/core/hymn_empty_state.dart';
import '../../../ui/core/hymn_list_tile.dart';
import '../../../ui/core/hymn_page.dart';
import '../../../ui/core/hymn_search_field.dart';
import 'library_view_model.dart';
import '../offline/offline_access_view_model.dart';
import '../saved/saved_view_model.dart';

/// Library tab: wordmark header, search trigger, hymn collection list or
/// an honest empty state.
class LibraryView extends StatelessWidget {
  const LibraryView({
    super.key,
    required this.viewModel,
    this.savedViewModel,
    this.offlineViewModel,
    this.onGoSearch,
  });

  final LibraryViewModel viewModel;
  final SavedViewModel? savedViewModel;
  final OfflineAccessViewModel? offlineViewModel;
  final VoidCallback? onGoSearch;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: FsfColors.primary,
      onRefresh: viewModel.refresh,
      child: HymnPage(
        title: 'Hymns',
        header: HymnSearchField(
          onTap: onGoSearch,
          readOnly: true,
        ),
        body: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) {
            if (viewModel.isLoading) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: FsfSpace.pause),
                child: Center(
                  child: CircularProgressIndicator(
                    color: FsfColors.primary,
                  ),
                ),
              );
            }

            if (viewModel.hymns.isEmpty) {
              return HymnEmptyState(
                icon: Icons.menu_book,
                heading: 'No hymns yet',
                description:
                    'The hymn catalog is not connected. Check your internet '
                    'connection and try again.',
                actionLabel: 'Try again',
                onAction: viewModel.load,
              );
            }

            return Column(
              children: [
                ...viewModel.hymns.map(
                  (hymn) => HymnListTile(
                    hymn: hymn,
                    savedViewModel: savedViewModel,
                    offlineViewModel: offlineViewModel,
                  ),
                ),
                if (viewModel.isRefreshing)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: FsfSpace.item),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: FsfColors.primary,
                      ),
                    ),
                  ),
                if (viewModel.refreshError != null)
                  Padding(
                    padding: const EdgeInsets.all(FsfSpace.item),
                    child: Center(
                      child: Text(
                        viewModel.refreshError!,
                        style: TextStyle(
                          color: FsfColors.wine,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
