import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/fsf_links.dart';
import '../../../core/theme/tokens.dart';
import '../../../data/repositories/entitlement_repository.dart';
import '../../core/hymn_page.dart';
import '../../features/auth/sign_in_view.dart';
import '../offline/offline_access_view_model.dart';
import 'delete_account_view.dart';

/// Settings tab: account, offline access, saved offline hymns, legal,
/// support and about.
///
/// Free users can use everything here without signing in; sign-in is only
/// asked for when it is genuinely needed (restoring access, deleting the
/// account).
class SettingsView extends StatefulWidget {
  const SettingsView({
    super.key,
    required this.entitlements,
    required this.offline,
  });

  final EntitlementRepository entitlements;
  final OfflineAccessViewModel offline;

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  bool _isBusy = false;

  bool get _isSignedIn =>
      Supabase.instance.client.auth.currentSession != null;

  String? get _email => Supabase.instance.client.auth.currentUser?.email;

  @override
  Widget build(BuildContext context) {
    return HymnPage(
      title: 'Settings',
      body: ListenableBuilder(
        listenable: Listenable.merge([
          widget.entitlements,
          widget.offline,
        ]),
        builder: (context, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _accountSection(),
              const SizedBox(height: FsfSpace.group),
              _offlineAccessSection(),
              const SizedBox(height: FsfSpace.group),
              _legalSection(),
              const SizedBox(height: FsfSpace.group),
              _supportSection(),
              const SizedBox(height: FsfSpace.group),
              _aboutSection(),
              if (_isSignedIn) ...[
                const SizedBox(height: FsfSpace.group),
                _deleteAccountSection(),
              ],
            ],
          );
        },
      ),
    );
  }

  // ------------------------------------------------------------- Account

  Widget _accountSection() {
    return _SettingsSection(
      label: 'ACCOUNT',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.account_circle_outlined,
                  size: 20, color: FsfColors.selectedAccent),
              const SizedBox(width: FsfSpace.item),
              Expanded(
                child: Text(
                  _isSignedIn ? (_email ?? 'Signed in') : 'Not signed in',
                  style: Theme.of(context).textTheme.bodyMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: FsfSpace.stack),
          Text(
            _isSignedIn
                ? 'Your account keeps your offline-access purchase across '
                    'reinstalls and devices.'
                : 'Browsing and reading hymns is free without an account. '
                    'You only sign in to purchase or restore offline access.',
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: FsfColors.mutedForeground,
            ),
          ),
          const SizedBox(height: FsfSpace.item),
          if (_isSignedIn)
            _SettingsTile(
              icon: Icons.logout,
              label: 'Sign Out',
              onTap: _isBusy ? null : _signOut,
            )
          else
            _SettingsTile(
              icon: Icons.login,
              label: 'Sign In',
              onTap: _isBusy ? null : _signIn,
            ),
        ],
      ),
    );
  }

  Future<void> _signIn() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const SignInView()),
    );
  }

  Future<void> _signOut() async {
    setState(() => _isBusy = true);
    try {
      await Supabase.instance.client.auth.signOut();
      await widget.entitlements.clearLocal();
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Signed out.')),
      );
    }
  }

  // ------------------------------------------------------- Offline access

  Widget _offlineAccessSection() {
    final active = widget.entitlements.isPaid;
    return _SettingsSection(
      label: 'OFFLINE ACCESS',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                active ? Icons.verified : Icons.offline_pin_outlined,
                size: 20,
                color: active ? FsfColors.selectedAccent : FsfColors.mutedForeground,
              ),
              const SizedBox(width: FsfSpace.item),
              const Expanded(
                child: Text(
                  'Offline access',
                  style: TextStyle(fontSize: 16, color: FsfColors.foreground),
                ),
              ),
              _StatusBadge(active: active),
            ],
          ),
          const SizedBox(height: FsfSpace.stack),
          Text(
            active
                ? 'You can save hymns to your device and read them without '
                    'internet. This is a one-time purchase — yours for life.'
                : 'Offline saving is a one-time ₦500 purchase — no '
                    'subscription. Restore here if you have already paid.',
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: FsfColors.mutedForeground,
            ),
          ),
          const SizedBox(height: FsfSpace.item),
          _SettingsTile(
            icon: Icons.refresh,
            label: 'Restore / Refresh Access',
            onTap: _isBusy ? null : _restoreAccess,
          ),
        ],
      ),
    );
  }

  Future<void> _restoreAccess() async {
    setState(() => _isBusy = true);
    String message;
    try {
      if (!_isSignedIn) {
        final signedIn = await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (_) => const SignInView()),
        );
        if (signedIn != true) return;
      }
      final active = await widget.entitlements.refreshFromServer();
      message = active
          ? 'Offline access is active.'
          : 'No active purchase found for this account.';
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  // ---------------------------------------------------------------- Legal

  Widget _legalSection() {
    return _SettingsSection(
      label: 'LEGAL',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SettingsTile(
            icon: Icons.policy_outlined,
            label: 'Privacy Policy',
            trailing: const Icon(Icons.open_in_new,
                size: 18, color: FsfColors.mutedForeground),
            onTap: () => _openExternal(Uri.parse(FsfLinks.privacyPolicy)),
          ),
          _SettingsTile(
            icon: Icons.description_outlined,
            label: 'Terms of Service',
            trailing: const Icon(Icons.open_in_new,
                size: 18, color: FsfColors.mutedForeground),
            onTap: () => _openExternal(Uri.parse(FsfLinks.termsOfService)),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------- Support

  Widget _supportSection() {
    return _SettingsSection(
      label: 'HELP & SUPPORT',
      child: _SettingsTile(
        icon: Icons.mail_outline,
        label: 'Contact Support',
        subtitle: FsfLinks.supportEmail,
        trailing: const Icon(Icons.open_in_new,
            size: 18, color: FsfColors.mutedForeground),
        onTap: () => _openExternal(FsfLinks.supportEmailUri),
      ),
    );
  }

  // ---------------------------------------------------------------- About

  Widget _aboutSection() {
    return _SettingsSection(
      label: 'ABOUT FSF HYMN',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(FsfRadius.control),
                child: Image.asset(
                  'assets/fsflogo2.jpg',
                  width: 36,
                  height: 36,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: FsfSpace.item),
              const Expanded(
                child: Text(
                  'FSF Hymn',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: FsfColors.foreground,
                  ),
                ),
              ),
              FutureBuilder<PackageInfo>(
                future: PackageInfo.fromPlatform(),
                builder: (context, snapshot) {
                  final info = snapshot.data;
                  if (info == null) return const SizedBox.shrink();
                  return Text(
                    'v${info.version} (${info.buildNumber})',
                    style: const TextStyle(
                      fontSize: 13,
                      color: FsfColors.mutedForeground,
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: FsfSpace.item),
          const Text(
            'A Christian hymn library for worship and praise. Browse, search '
            'and read hymns — free forever online, with offline saving for '
            'a one-time purchase.',
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: FsfColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------- Delete account

  Widget _deleteAccountSection() {
    return _SettingsSection(
      label: 'DELETE ACCOUNT',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Permanently delete your account and revoke your offline-access '
            'entitlement. Your ₦500 payment is not refunded.',
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: FsfColors.mutedForeground,
            ),
          ),
          const SizedBox(height: FsfSpace.item),
          _SettingsTile(
            icon: Icons.no_accounts_outlined,
            label: 'Delete Account',
            labelColor: FsfColors.wine,
            trailing: const Icon(Icons.chevron_right,
                size: 20, color: FsfColors.mutedForeground),
            onTap: _isBusy
                ? null
                : () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) =>
                            DeleteAccountView(entitlements: widget.entitlements),
                      ),
                    ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------- Helpers

  Future<void> _openExternal(Uri uri) async {
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) _showCouldNotOpen();
    } catch (_) {
      if (mounted) _showCouldNotOpen();
    }
  }

  void _showCouldNotOpen() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not open this link. No supported app found.'),
      ),
    );
  }
}

// ------------------------------------------------------------- Widgets

/// Grouped settings card with an all-caps section label.
class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
            color: FsfColors.mutedForeground,
          ),
        ),
        const SizedBox(height: FsfSpace.stack),
        Container(
          padding: const EdgeInsets.all(FsfSpace.item),
          decoration: BoxDecoration(
            color: FsfColors.card,
            borderRadius: BorderRadius.circular(FsfRadius.card),
            border: Border.all(color: FsfColors.border, width: 0.5),
          ),
          child: child,
        ),
      ],
    );
  }
}

/// One tappable settings row.
class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.label,
    this.subtitle,
    this.trailing,
    this.labelColor,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final Widget? trailing;
  final Color? labelColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(FsfRadius.control),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: FsfTouch.minimum),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: FsfSpace.inline),
            child: Row(
              children: [
                Icon(icon, size: 20, color: FsfColors.selectedAccent),
                const SizedBox(width: FsfSpace.item),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          color: labelColor ?? FsfColors.foreground,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: FsfColors.mutedForeground,
                          ),
                        ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: FsfSpace.stack),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small pill showing the entitlement status.
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: FsfSpace.item,
        vertical: FsfSpace.inline,
      ),
      decoration: BoxDecoration(
        color: active
            ? FsfColors.primary.withValues(alpha: 0.35)
            : FsfColors.input,
        borderRadius: BorderRadius.circular(FsfSpace.item),
        border: Border.all(color: FsfColors.border, width: 0.5),
      ),
      child: Text(
        active ? 'ACTIVE' : 'NOT ACTIVE',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
          color: active ? FsfColors.selectedAccent : FsfColors.mutedForeground,
        ),
      ),
    );
  }
}
