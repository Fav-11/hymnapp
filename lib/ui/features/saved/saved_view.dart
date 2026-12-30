import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../data/models/hymn.dart';
import '../../../ui/core/hymn_empty_state.dart';
import '../../../ui/core/hymn_list_tile.dart';
import '../../../ui/core/hymn_page.dart';
import '../../../data/repositories/hymn_repository.dart';
import '../hymn_detail/hymn_detail_view.dart';
import '../offline/offline_access_view_model.dart';
import 'saved_view_model.dart';

/// Saved tab: bookmarked hymns, plus the offline library for paid users.
class SavedView extends StatefulWidget {
  const SavedView({
    super.key,
    required this.viewModel,
    required this.hymnRepository,
    this.offlineViewModel,
  });

  final SavedViewModel viewModel;
  final HymnRepository hymnRepository;
  final OfflineAccessViewModel? offlineViewModel;

  @override
  State<SavedView> createState() => _SavedViewState();
}

class _SavedViewState extends State<SavedView> {
  String _offlineFilter = '';

  @override
  Widget build(BuildContext context) {
    return HymnPage(
      title: 'Saved',
      body: ListenableBuilder(
        listenable: Listenable.merge([
          widget.viewModel,
          if (widget.offlineViewModel != null) ...[
            widget.offlineViewModel!,
            widget.offlineViewModel!.entitlements,
          ],
        ]),
        builder: (context, _) {
          if (!widget.viewModel.isLoaded) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: FsfSpace.pause),
              child: Center(
                child: CircularProgressIndicator(color: FsfColors.primary),
              ),
            );
          }

          final saved = widget.viewModel.savedTitles
              .map(widget.hymnRepository.byId)
              .whereType<Hymn>()
              .toList();

          final offline = widget.offlineViewModel;
          // Saved offline copies stay visible and readable even when the
          // entitlement is no longer active (refund, revocation, or account
          // deletion); new saves are what requires an active entitlement.
          final hasContent = saved.isNotEmpty ||
              (offline != null && offline.hymns.isNotEmpty);

          if (!hasContent) {
            return const HymnEmptyState(
              icon: Icons.bookmark_border,
              heading: 'Nothing saved yet',
              description:
                  'Hymns you save will appear here for quick access '
                  'during worship.',
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...saved.map(
                (hymn) => HymnListTile(
                  hymn: hymn,
                  savedViewModel: widget.viewModel,
                  offlineViewModel: widget.offlineViewModel,
                ),
              ),
              if (offline != null &&
                  (offline.isPaid || offline.hymns.isNotEmpty))
                _offlineSection(offline),
            ],
          );
        },
      ),
    );
  }

  /// The offline library: only for paid users, kept separate from bookmarks.
  Widget _offlineSection(OfflineAccessViewModel offline) {
    final all = offline.hymns;
    final query = _offlineFilter.trim().toLowerCase();
    final shown = query.isEmpty
        ? all
        : all
            .where((hymn) =>
                hymn.title.toLowerCase().contains(query) ||
                hymn.lyrics.toLowerCase().contains(query))
            .toList();
    final sizeKb = (offline.totalBytes / 1024).ceil();

    return Padding(
      padding: const EdgeInsets.only(top: FsfSpace.group),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'OFFLINE LIBRARY · ${all.length} hymn${all.length == 1 ? '' : 's'}'
                  ' · $sizeKb kB',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    color: FsfColors.mutedForeground,
                  ),
                ),
              ),
              const Icon(Icons.offline_pin,
                  size: 16, color: FsfColors.selectedAccent),
            ],
          ),
          const SizedBox(height: FsfSpace.stack),
          const Text(
            'Available without internet.',
            style: TextStyle(fontSize: 13, color: FsfColors.mutedForeground),
          ),
          if (!offline.isPaid) ...[
            const SizedBox(height: FsfSpace.stack),
            const Text(
              'Offline access is not active, so new saves are locked. Your '
              'saved hymns stay readable; sign in and purchase again to '
              'save more.',
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: FsfColors.mutedForeground,
              ),
            ),
          ],
          const SizedBox(height: FsfSpace.item),
          TextField(
            onChanged: (value) => setState(() => _offlineFilter = value),
            style: const TextStyle(color: FsfColors.foreground),
            decoration: InputDecoration(
              hintText: 'Search offline hymns',
              hintStyle: const TextStyle(color: FsfColors.mutedForeground),
              prefixIcon: const Icon(Icons.search,
                  size: 20, color: FsfColors.mutedForeground),
              filled: true,
              fillColor: FsfColors.input,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(FsfRadius.control),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: FsfSpace.item),
          if (shown.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: FsfSpace.item),
              child: Text(
                'No offline hymns match that search.',
                style:
                    TextStyle(fontSize: 14, color: FsfColors.mutedForeground),
              ),
            )
          else
            ...shown.map(
              (hymn) => _OfflineTile(
                hymn: hymn,
                onRemove: () => _confirmRemove(context, offline, hymn),
              ),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _confirmRemoveAll(context, offline),
              icon: const Icon(Icons.delete_sweep_outlined,
                  size: 18, color: FsfColors.wine),
              label: const Text(
                'Remove all saved copies',
                style: TextStyle(color: FsfColors.wine),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmRemoveAll(BuildContext context, OfflineAccessViewModel offline) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: FsfColors.card,
        title: const Text('Remove all saved copies',
            style: TextStyle(color: FsfColors.foreground)),
        content: const Text(
          'Remove every saved offline hymn from this device? The online '
          'library is not affected, and you can save them again while '
          'offline access is active.',
          style: TextStyle(color: FsfColors.mutedForeground),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              offline.clearAll();
            },
            child: const Text('Remove all',
                style: TextStyle(color: FsfColors.wine)),
          ),
        ],
      ),
    );
  }

  void _confirmRemove(
    BuildContext context,
    OfflineAccessViewModel offline,
    Hymn hymn,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: FsfColors.card,
        title: const Text('Remove from device',
            style: TextStyle(color: FsfColors.foreground)),
        content: Text(
          'Remove "${hymn.title}" from your offline library? '
          'You can save it again later.',
          style: const TextStyle(color: FsfColors.mutedForeground),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await offline.remove(hymn.title);
            },
            child: const Text('Remove',
                style: TextStyle(color: FsfColors.wine)),
          ),
        ],
      ),
    );
  }
}

/// An offline hymn row: tap to read, long-press to remove from the device.
class _OfflineTile extends StatelessWidget {
  const _OfflineTile({required this.hymn, required this.onRemove});

  final Hymn hymn;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(FsfRadius.control),
        onLongPress: onRemove,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => HymnDetailView(hymn: hymn),
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: FsfTouch.minimum),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: FsfSpace.inline,
              vertical: FsfSpace.item,
            ),
            child: Row(
              children: [
                if (hymn.number != null) ...[
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: FsfColors.input,
                      borderRadius: BorderRadius.circular(FsfRadius.control),
                    ),
                    child: Text(
                      '${hymn.number}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: FsfColors.selectedAccent,
                      ),
                    ),
                  ),
                  const SizedBox(width: FsfSpace.item),
                ],
                Expanded(
                  child: Text(
                    hymn.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const Icon(
                  Icons.offline_pin,
                  size: 18,
                  color: FsfColors.selectedAccent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
