import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../data/local_hymns.dart';
import '../../../data/models/hymn.dart';
import '../offline/offline_access_view_model.dart';
import '../paywall/paywall_view.dart';
import '../saved/saved_view_model.dart';

/// Full-screen lyric reader, styled with the fsfhymn tokens.
/// Shows a bookmark toggle and the offline-save action.
class HymnDetailView extends StatefulWidget {
  const HymnDetailView({
    super.key,
    required this.hymn,
    this.savedViewModel,
    this.offlineViewModel,
  });

  final Hymn hymn;
  final SavedViewModel? savedViewModel;
  final OfflineAccessViewModel? offlineViewModel;

  @override
  State<HymnDetailView> createState() => _HymnDetailViewState();
}

class _HymnDetailViewState extends State<HymnDetailView> {
  Hymn get hymn => widget.hymn;

  /// Bundled hymns are already on the device; they need no offline save.
  bool get _isBundled =>
      kLocalHymns.any((local) => local['title'] == hymn.title);

  void _onDownloadPressed() {
    final offline = widget.offlineViewModel;
    if (offline == null) return;

    if (_isBundled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Already on your device.')),
      );
      return;
    }

    if (offline.isSavedOffline(hymn.title)) {
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: FsfColors.card,
        builder: (_) => SafeArea(
          child: ListTile(
            leading: const Icon(Icons.delete_outline,
                color: FsfColors.mutedForeground),
            title: const Text('Remove from offline library',
                style: TextStyle(color: FsfColors.foreground)),
            onTap: () async {
              Navigator.of(context).pop();
              await offline.remove(hymn.title);
            },
          ),
        ),
      );
      return;
    }

    if (!offline.isPaid) {
      showPaywallSheet(context, offline: offline);
      return;
    }

    offline.save(hymn).then((ok) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok
              ? 'Saved for offline reading.'
              : (offline.error ??
                  'Could not save. Check your connection and try again.')),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: FsfColors.foreground),
        title: Text(
          hymn.listLabel,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: FsfColors.foreground,
          ),
        ),
        actions: [
          if (widget.savedViewModel != null)
            ListenableBuilder(
              listenable: widget.savedViewModel!,
              builder: (context, _) {
                final saved = widget.savedViewModel!.isSaved(hymn.id);
                return IconButton(
                  tooltip: saved ? 'Remove from saved' : 'Save hymn',
                  icon: Icon(
                    saved ? Icons.bookmark : Icons.bookmark_border,
                    color: saved
                        ? FsfColors.selectedAccent
                        : FsfColors.mutedForeground,
                  ),
                  onPressed: () => widget.savedViewModel!.toggle(hymn.id),
                );
              },
            ),
          if (widget.offlineViewModel != null)
            ListenableBuilder(
              listenable: Listenable.merge(
                  [widget.offlineViewModel, widget.offlineViewModel!.entitlements]),
              builder: (context, _) {
                final offline = widget.offlineViewModel!;
                if (offline.isSavedOffline(hymn.title)) {
                  return IconButton(
                    tooltip: 'Saved offline',
                    icon: const Icon(Icons.download_done,
                        color: FsfColors.selectedAccent),
                    onPressed: _onDownloadPressed,
                  );
                }
                if (!offline.isPaid) {
                  return IconButton(
                    tooltip: 'Unlock offline access',
                    icon: const Icon(Icons.download,
                        color: FsfColors.mutedForeground),
                    onPressed: _onDownloadPressed,
                  );
                }
                if (offline.isSaving) {
                  return const IconButton(
                    onPressed: null,
                    icon: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: FsfColors.selectedAccent,
                      ),
                    ),
                  );
                }
                return IconButton(
                  tooltip: 'Save for offline reading',
                  icon: const Icon(Icons.download,
                      color: FsfColors.mutedForeground),
                  onPressed: _onDownloadPressed,
                );
              },
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 0.5,
            color: FsfColors.border,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(FsfSpace.inset),
              children: [
                if (hymn.number != null) ...[
                  Text(
                    '${hymn.number}',
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w500,
                      height: 42 / 34,
                      color: FsfColors.selectedAccent,
                    ),
                  ),
                  const SizedBox(height: FsfSpace.item),
                ],
                SelectableText(
                  hymn.lyrics.trim(),
                  style: const TextStyle(
                    fontSize: 17,
                    height: 1.6,
                    color: FsfColors.foreground,
                  ),
                ),
                const SizedBox(height: FsfSpace.group),
                // FSF logo at bottom centre of the reading content.
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: FsfSpace.group,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(FsfRadius.control),
                      child: Image.asset(
                        'assets/fsflogo.jpg',
                        fit: BoxFit.contain,
                        width: 120,
                        height: 120,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: FsfSpace.pause),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
