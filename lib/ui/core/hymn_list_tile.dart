import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../data/models/hymn.dart';
import '../features/hymn_detail/hymn_detail_view.dart';
import '../features/offline/offline_access_view_model.dart';
import '../features/saved/saved_view_model.dart';

/// One tappable hymn row in a list. Meets the 44x44 touch target rule.
class HymnListTile extends StatelessWidget {
  const HymnListTile({
    super.key,
    required this.hymn,
    this.savedViewModel,
    this.offlineViewModel,
  });

  final Hymn hymn;
  final SavedViewModel? savedViewModel;
  final OfflineAccessViewModel? offlineViewModel;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(FsfRadius.control),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => HymnDetailView(
              hymn: hymn,
              savedViewModel: savedViewModel,
              offlineViewModel: offlineViewModel,
            ),
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: FsfTouch.minimum),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: FsfSpace.inset,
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
                  SizedBox(width: FsfSpace.item),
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
                  Icons.chevron_right,
                  size: 22,
                  color: FsfColors.mutedForeground,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
