import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/tokens.dart';
import '../../../data/repositories/entitlement_repository.dart';
import '../../../data/services/account_service.dart';
import '../../features/auth/sign_in_view.dart';

/// Delete Account: explains the consequences, verifies the user's identity
/// with a recent (or fresh) magic-link sign-in, asks for a final explicit
/// confirmation, then asks the Cloudflare Worker to delete the account.
///
/// The deletion itself happens server-side; this screen only sends the
/// user's own access token. On success the local session and entitlement
/// cache are cleared. Saved offline hymns stay on the device by design —
/// they simply become read-only because the entitlement is gone.
class DeleteAccountView extends StatefulWidget {
  const DeleteAccountView({super.key, required this.entitlements});

  final EntitlementRepository entitlements;

  @override
  State<DeleteAccountView> createState() => _DeleteAccountViewState();
}

class _DeleteAccountViewState extends State<DeleteAccountView> {
  bool _understood = false;
  bool _isDeleting = false;
  bool _isVerifying = false;
  String? _error;

  Session? get _session => Supabase.instance.client.auth.currentSession;

  bool get _canContinue => _understood && !_isDeleting && !_isVerifying;

  Future<void> _onContinue() async {
    setState(() => _error = null);
    if (widget.entitlements.hasRecentSignIn) {
      await _confirmAndDelete();
      return;
    }
    // Stale session: require a fresh magic link before deleting. The email
    // goes to the account's registered address and never creates a new
    // account.
    setState(() => _isVerifying = true);
    try {
      final verified = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => const SignInView(
            title: 'Verify it is you',
            explanation:
                'Deleting your account is permanent, so we need to check it '
                'is really you. We will email a sign-in link to your '
                'registered address. Open it on this device to continue. '
                'This will not create a new account.',
            shouldCreateUser: false,
          ),
        ),
      );
      if (verified == true) await _confirmAndDelete();
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  Future<void> _confirmAndDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: FsfColors.card,
        title: const Text('Delete your account?',
            style: TextStyle(color: FsfColors.foreground)),
        content: const Text(
          'This permanently deletes your account and revokes your '
          'offline-access entitlement. It cannot be undone.',
          style: TextStyle(color: FsfColors.mutedForeground),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: FsfColors.wine,
              foregroundColor: FsfColors.foreground,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete account'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _delete();
  }

  Future<void> _delete() async {
    setState(() {
      _isDeleting = true;
      _error = null;
    });
    final AccountDeletionStatus status;
    try {
      final session = _session;
      if (session == null) {
        setState(() {
          _isDeleting = false;
          _error = 'You are signed out, so there is no account to delete.';
        });
        return;
      }
      // Make sure the access token is valid before sending it. If the
      // refresh fails, the account was most likely already deleted by an
      // earlier attempt; the Worker will reject the stale token and the
      // local state is cleaned up below.
      Session effective = session;
      try {
        final refreshed =
            await Supabase.instance.client.auth.refreshSession();
        effective = refreshed.session ?? session;
      } catch (_) {
        // Keep the current token; the Worker may still accept it.
      }
      status = await AccountService().deleteAccount(effective.accessToken);
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }

    switch (status) {
      case AccountDeletionStatus.deleted:
        await _finishDeletion();
        return;
      case AccountDeletionStatus.unauthorized:
        // The token was rejected: the session expired or the account was
        // already deleted. Sign out locally; the app returns to the free
        // signed-out experience either way.
        await _finishDeletion();
        return;
      case AccountDeletionStatus.networkError:
        setState(() => _error =
            'Could not reach the server. Check your connection and try '
            'again. Nothing has been deleted yet.');
        return;
      case AccountDeletionStatus.failed:
        setState(() => _error =
            'The deletion could not be completed. Your account is intact '
            'and your entitlement is already locked. Please try again.');
        return;
    }
  }

  /// Clears the local session and entitlement cache and returns to
  /// Settings. The offline hymn file deliberately stays on the device: the
  /// saved copies remain readable, they just cannot be added to.
  Future<void> _finishDeletion() async {
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (_) {
      // The session is already dead server-side; ignore local cleanup
      // failures.
    }
    await widget.entitlements.clearLocal();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Your account has been deleted. Reading hymns online stays free.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = Supabase.instance.client.auth.currentUser?.email ?? '';
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: FsfColors.foreground),
        title: const Text(
          'Delete Account',
          style: TextStyle(color: FsfColors.foreground, fontSize: 16),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(FsfSpace.inset),
              children: [
                Container(
                  padding: const EdgeInsets.all(FsfSpace.item),
                  decoration: BoxDecoration(
                    color: FsfColors.card,
                    borderRadius: BorderRadius.circular(FsfRadius.card),
                    border: Border.all(color: FsfColors.border, width: 0.5),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          size: 22, color: FsfColors.wine),
                      const SizedBox(width: FsfSpace.item),
                      Expanded(
                        child: Text(
                          email.isEmpty
                              ? 'This action is permanent.'
                              : 'This permanently deletes $email.',
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.4,
                            color: FsfColors.foreground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: FsfSpace.group),
                const Text(
                  'What will happen',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    color: FsfColors.mutedForeground,
                  ),
                ),
                const SizedBox(height: FsfSpace.stack),
                const _Consequence(
                  'Your account and email sign-in will be permanently '
                  'deleted.',
                ),
                const _Consequence(
                  'Your offline-saving entitlement will be revoked. '
                  'You will not be able to save new hymns offline.',
                ),
                const _Consequence(
                  'To get offline saving again you must sign in and complete '
                  'a new ₦500 purchase.',
                ),
                const _Consequence(
                  'Your ₦500 payment will not be refunded.',
                ),
                const _Consequence(
                  'Free online hymn reading stays available.',
                ),
                const _Consequence(
                  'Hymns already saved on this device remain readable, but '
                  'you cannot add more.',
                ),
                const SizedBox(height: FsfSpace.group),
                InkWell(
                  borderRadius: BorderRadius.circular(FsfRadius.control),
                  onTap: _isDeleting
                      ? null
                      : () => setState(() {
                            _understood = !_understood;
                            _error = null;
                          }),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: FsfSpace.stack),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _understood,
                          onChanged: _isDeleting
                              ? null
                              : (value) => setState(() {
                                    _understood = value ?? false;
                                    _error = null;
                                  }),
                          activeColor: FsfColors.primary,
                          checkColor: FsfColors.foreground,
                          side: const BorderSide(color: FsfColors.border),
                        ),
                        const Expanded(
                          child: Text(
                            'I understand this cannot be undone.',
                            style: TextStyle(
                              fontSize: 15,
                              color: FsfColors.foreground,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: FsfSpace.item),
                SizedBox(
                  height: FsfTouch.primaryButtonHeight,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: FsfColors.wine,
                      foregroundColor: FsfColors.foreground,
                    ),
                    onPressed: _canContinue ? _onContinue : null,
                    child: _isDeleting || _isVerifying
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: FsfColors.foreground,
                            ),
                          )
                        : Text(
                            widget.entitlements.hasRecentSignIn
                                ? 'Continue to final confirmation'
                                : 'Continue to verification',
                          ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: FsfSpace.item),
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: FsfColors.wine,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: FsfSpace.item),
                const Text(
                  'Deletion is processed securely on our servers. '
                  'Verification is required so nobody else can delete your '
                  'account from this device.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: FsfColors.mutedForeground,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One consequence row on the delete-account screen.
class _Consequence extends StatelessWidget {
  const _Consequence(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: FsfSpace.stack),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.close, size: 16, color: FsfColors.wine),
          ),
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
