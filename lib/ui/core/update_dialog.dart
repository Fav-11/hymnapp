import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../../data/services/update_service.dart';
import '../../core/theme/tokens.dart';

/// Native channel that opens the package installer for a downloaded APK via
/// a FileProvider content:// URI (a plain file:// URI is forbidden across
/// apps on Android 7+ and unreadable by the installer).
const MethodChannel _installerChannel = MethodChannel('fsfhymn/installer');

/// Shows a mandatory update dialog styled like the payment sheet.
/// The user cannot dismiss it — they must update or close the app.
Future<void> showUpdateDialog({
  required BuildContext context,
  required UpdateInfo update,
  required Future<void> Function() onUpdateComplete,
}) async {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: FsfColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(FsfRadius.card)),
    ),
    isScrollControlled: true,
    enableDrag: false,
    isDismissible: false,
    builder: (_) => _UpdateDialog(update: update, onUpdateComplete: onUpdateComplete),
  );
}

class _UpdateDialog extends StatefulWidget {
  const _UpdateDialog({required this.update, required this.onUpdateComplete});

  final UpdateInfo update;
  final Future<void> Function() onUpdateComplete;

  @override
  State<_UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<_UpdateDialog> {
  bool _downloading = false;
  double _progress = 0.0;
  String? _error;

  Future<void> _startUpdate() async {
    final progress = ValueNotifier<double>(0.0);
    progress.addListener(() {
      if (mounted) setState(() => _progress = progress.value);
    });

    setState(() {
      _downloading = true;
      _progress = 0.0;
      _error = null;
    });

    try {
      final service = UpdateService(client: http.Client(), versionUrl: '');
      final filePath = await service.downloadApk(
        url: widget.update.url,
        progress: progress,
      );

      // Hand the downloaded APK to the Android package installer through
      // the FileProvider channel.
      final result = await _installerChannel.invokeMethod<String>(
        'installApk',
        {'path': filePath},
      );
      if (result == 'ok') {
        if (!mounted) return;
        await widget.onUpdateComplete();
      } else {
        if (!mounted) return;
        setState(() {
          _downloading = false;
          _error = 'The update downloaded but could not be opened. '
              'Please try again.';
        });
      }
    } on PlatformException {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _error = 'The update downloaded but the installer did not open. '
            'Please try again.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _error = 'Download failed. Check your connection and try again.';
      });
    } finally {
      progress.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(FsfSpace.inset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: FsfColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: FsfSpace.item),
            const Text(
              'App Update Available',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: FsfColors.foreground,
              ),
            ),
            const SizedBox(height: FsfSpace.item),
            Text(
              'Version ${widget.update.version}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: FsfColors.mutedForeground),
            ),
            const SizedBox(height: FsfSpace.item),
            if (widget.update.notes.isNotEmpty) ...[
              Text(
                widget.update.notes,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: FsfColors.foreground),
              ),
              const SizedBox(height: FsfSpace.item),
            ],
            if (_downloading) ...[
              const SizedBox(height: FsfSpace.stack),
              LinearProgressIndicator(
                value: _progress,
                backgroundColor: FsfColors.input,
                valueColor: AlwaysStoppedAnimation(FsfColors.primary),
                minHeight: 6,
              ),
              const SizedBox(height: FsfSpace.item),
              Text(
                '${(_progress * 100).toInt()}%',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: FsfColors.mutedForeground,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: FsfSpace.stack),
              SizedBox(
                height: FsfTouch.primaryButtonHeight,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: FsfColors.primary,
                    foregroundColor: FsfColors.foreground,
                  ),
                  onPressed: null,
                  child: const Text('Updating…'),
                ),
              ),
            ] else if (_error != null) ...[
              const SizedBox(height: FsfSpace.stack),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: FsfColors.wine, fontSize: 14),
              ),
              const SizedBox(height: FsfSpace.stack),
              SizedBox(
                height: FsfTouch.primaryButtonHeight,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: FsfColors.primary,
                    foregroundColor: FsfColors.foreground,
                  ),
                  onPressed: _startUpdate,
                  child: const Text('Try Again'),
                ),
              ),
            ] else ...[
              const SizedBox(height: FsfSpace.stack),
              SizedBox(
                height: FsfTouch.primaryButtonHeight,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: FsfColors.primary,
                    foregroundColor: FsfColors.foreground,
                  ),
                  onPressed: _startUpdate,
                  child: const Text('Update Now'),
                ),
              ),
            ],
            const SizedBox(height: FsfSpace.stack),
            const Text(
              'You must update to keep using the app.',
              textAlign: TextAlign.center,
              style: TextStyle(color: FsfColors.mutedForeground, fontSize: 12),
            ),
            const SizedBox(height: FsfSpace.item),
          ],
        ),
      ),
    );
  }
}
