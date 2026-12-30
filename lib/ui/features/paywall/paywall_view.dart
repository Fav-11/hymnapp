import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/tokens.dart';
import '../../features/auth/sign_in_view.dart';
import '../offline/offline_access_view_model.dart';

/// Shows the paywall bottom sheet. Call this when an unpaid user taps the
/// download icon on a hymn.
Future<void> showPaywallSheet(
  BuildContext context, {
  required OfflineAccessViewModel offline,
  VoidCallback? onUnlocked,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: FsfColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(FsfRadius.card)),
    ),
    isScrollControlled: true,
    builder: (_) => _PaywallSheet(offline: offline, onUnlocked: onUnlocked),
  );
}

class _PaywallSheet extends StatefulWidget {
  const _PaywallSheet({required this.offline, this.onUnlocked});

  final OfflineAccessViewModel offline;
  final VoidCallback? onUnlocked;

  @override
  State<_PaywallSheet> createState() => _PaywallSheetState();
}

class _PaywallSheetState extends State<_PaywallSheet>
    with WidgetsBindingObserver {
  bool _isStarting = false;
  bool _isWaiting = false;
  bool _isRestoring = false;
  String? _message;
  Timer? _pollTimer;
  int _pollsLeft = 0;

  static const _pollInterval = Duration(seconds: 4);
  static const _maxPolls = 45; // about 3 minutes

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pollTimer?.cancel();
    super.dispose();
  }

  // When the user returns from the browser payment page, check at once.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isWaiting) {
      _checkOnce();
    }
  }

  Future<bool> _signInIfNeeded() async {
    if (widget.offline.entitlements.isSignedIn) return true;
    final signedIn = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const SignInView()),
    );
    return signedIn == true;
  }

  Future<void> _startPurchase() async {
    setState(() {
      _isStarting = true;
      _message = null;
    });
    try {
      final signedIn = await _signInIfNeeded();
      if (!signedIn) return;

      final url = await widget.offline.entitlements.startCheckout();
      if (!mounted) return;
      if (url == null) {
        setState(() {
          _message =
              'Could not start the payment. Check your connection and try again.';
        });
        return;
      }

      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      if (!mounted) return;
      setState(() {
        _isWaiting = true;
        _pollsLeft = _maxPolls;
        _message = null;
      });
      _pollTimer = Timer.periodic(_pollInterval, (_) => _pollTick());
    } finally {
      if (mounted) setState(() => _isStarting = false);
    }
  }

  Future<void> _pollTick() async {
    _pollsLeft--;
    if (_pollsLeft <= 0) {
      _pollTimer?.cancel();
      if (mounted) {
        setState(() {
          _isWaiting = false;
          _message =
              'Still waiting for the payment to confirm. It will unlock '
              'automatically next time you open the app.';
        });
      }
      return;
    }
    await _checkOnce();
  }

  Future<void> _checkOnce() async {
    final active = await widget.offline.refreshEntitlement();
    if (!mounted) return;
    if (active) {
      _pollTimer?.cancel();
      widget.onUnlocked?.call();
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _restorePurchase() async {
    setState(() {
      _isRestoring = true;
      _message = null;
    });
    try {
      final signedIn = await _signInIfNeeded();
      if (!signedIn) return;
      final active = await widget.offline.refreshEntitlement();
      if (!mounted) return;
      if (active) {
        widget.onUnlocked?.call();
        if (mounted) Navigator.of(context).pop();
      } else {
        setState(() {
          _message = 'No purchase found for this account.';
        });
      }
    } finally {
      if (mounted) setState(() => _isRestoring = false);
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
              'Unlock Offline Hymns',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: FsfColors.foreground,
              ),
            ),
            const SizedBox(height: FsfSpace.item),
            const Text(
              'Save any hymn to your device and read it without internet.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: FsfColors.mutedForeground),
            ),
            const SizedBox(height: FsfSpace.item),
            const _Benefit('Save unlimited hymns offline'),
            const _Benefit('Read them anytime, no data needed'),
            const _Benefit('One payment — yours for life'),
            const _Benefit('Stays on your device, even if the hymn is '
                'removed online'),
            const _Benefit('Works after reinstall'),
            const SizedBox(height: FsfSpace.item),
            if (_isWaiting)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: FsfSpace.item),
                child: Column(
                  children: [
                    CircularProgressIndicator(color: FsfColors.primary),
                    SizedBox(height: FsfSpace.item),
                    Text(
                      'Waiting for payment confirmation…',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: FsfColors.mutedForeground,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              )
            else
              SizedBox(
                height: FsfTouch.primaryButtonHeight,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: FsfColors.primary,
                    foregroundColor: FsfColors.foreground,
                  ),
                  onPressed: (_isStarting || _isRestoring) ? null : _startPurchase,
                  child: _isStarting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: FsfColors.foreground,
                          ),
                        )
                      : const Text('Unlock Offline Access — ₦500'),
                ),
              ),
            const SizedBox(height: FsfSpace.stack),
            TextButton(
              onPressed: (_isStarting || _isRestoring || _isWaiting)
                  ? null
                  : _restorePurchase,
              child: _isRestoring
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: FsfColors.mutedForeground,
                      ),
                    )
                  : const Text(
                      'Already paid? Restore purchase',
                      style: TextStyle(color: FsfColors.selectedAccent),
                    ),
            ),
            if (_message != null) ...[
              const SizedBox(height: FsfSpace.stack),
              Text(
                _message!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: FsfColors.wine, fontSize: 14),
              ),
            ],
            const SizedBox(height: FsfSpace.item),
            const Text(
              'Reading hymns online stays free. This only unlocks saving '
              'them offline.',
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

class _Benefit extends StatelessWidget {
  const _Benefit(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: FsfSpace.stack),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 18, color: FsfColors.primary),
          const SizedBox(width: FsfSpace.item),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: FsfColors.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
