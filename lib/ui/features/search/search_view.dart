import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../ui/core/hymn_empty_state.dart';
import '../../../ui/core/hymn_list_tile.dart';
import '../../../ui/core/hymn_page.dart';
import '../../../ui/core/hymn_search_field.dart';
import 'search_view_model.dart';
import '../offline/offline_access_view_model.dart';
import '../saved/saved_view_model.dart';

/// Search tab: text field with clear button, results as you type, and
/// keyboard dismiss on submit.
class SearchView extends StatefulWidget {
  const SearchView({
    super.key,
    required this.viewModel,
    this.savedViewModel,
    this.offlineViewModel,
  });

  final SearchViewModel viewModel;
  final SavedViewModel? savedViewModel;
  final OfflineAccessViewModel? offlineViewModel;

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: FsfColors.primary,
      onRefresh: widget.viewModel.refresh,
      child: HymnPage(
        title: 'Search',
        header: HymnSearchField(
          controller: _controller,
          showClearButton: true,
          onChanged: widget.viewModel.updateQuery,
          onSubmitted: (query) {
            widget.viewModel.updateQuery(query);
            FocusScope.of(context).unfocus();
          },
        ),
        body: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, _) {
            final results = widget.viewModel.results;

            if (widget.viewModel.query.trim().isEmpty) {
              return const HymnEmptyState(
                icon: Icons.search,
                heading: 'Search the hymnal',
                description:
                    'Find a hymn by its title, its number, or any words in '
                    'the lyrics.',
              );
            }

            if (results.isEmpty) {
              return const HymnEmptyState(
                icon: Icons.search_off,
                heading: 'No matches',
                description:
                    'No hymn matches that title, number, or lyric. Try '
                    'fewer or different words.',
              );
            }

            return Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: FsfSpace.stack),
                    child: Text(
                      '${results.length} result${results.length == 1 ? '' : 's'}',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ),
                ...results.map(
                  (hymn) => HymnListTile(
                    hymn: hymn,
                    savedViewModel: widget.savedViewModel,
                    offlineViewModel: widget.offlineViewModel,
                  ),
                ),
                if (widget.viewModel.isRefreshing)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: FsfSpace.item),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: FsfColors.primary,
                      ),
                    ),
                  ),
                if (widget.viewModel.refreshError != null)
                  Padding(
                    padding: const EdgeInsets.all(FsfSpace.item),
                    child: Center(
                      child: Text(
                        widget.viewModel.refreshError!,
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
