import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/tokens.dart';

/// Email magic-link sign-in. Shown only when a user buys offline access,
/// restores a purchase, or re-verifies their identity (for example before
/// deleting their account). Returns true (popped) once the user is signed in.
class SignInView extends StatefulWidget {
  const SignInView({
    super.key,
    this.title = 'Sign in',
    this.explanation =
        'Use your email to keep your purchase across reinstalls and '
        'devices. No password needed.',
    this.shouldCreateUser = true,
  });

  /// Heading and app-bar title shown before the link is sent.
  final String title;

  /// Why the user is being asked to sign in.
  final String explanation;

  /// Whether Supabase may create an account for a new email address. This
  /// is false for identity re-verification, where the account must already
  /// exist.
  final bool shouldCreateUser;

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> {
  final TextEditingController _emailController = TextEditingController();
  StreamSubscription<AuthState>? _authSubscription;

  bool _isSending = false;
  bool _linkSent = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // The magic link opens the app via the deep link; Supabase turns it into
    // a session, and we pop back to the purchase flow.
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((
      state,
    ) {
      if (state.event == AuthChangeEvent.signedIn && mounted) {
        Navigator.of(context).pop(true);
      }
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendMagicLink() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = 'Enter a valid email address.');
      return;
    }
    setState(() {
      _isSending = true;
      _error = null;
    });
    try {
      await Supabase.instance.client.auth.signInWithOtp(
        email: email,
        emailRedirectTo: 'io.supabase.fsfhymn://login-callback',
        shouldCreateUser: widget.shouldCreateUser,
      );
      setState(() => _linkSent = true);
    } catch (_) {
      setState(() {
        _error = 'Could not send the email. Check your connection.';
      });
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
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
          widget.title,
          style: const TextStyle(color: FsfColors.foreground, fontSize: 16),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(FsfSpace.inset),
              children: [
                Text(
                  _linkSent ? 'Check your email' : widget.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: FsfColors.foreground,
                  ),
                ),
                const SizedBox(height: FsfSpace.item),
                Text(
                  _linkSent
                      ? 'We sent a sign-in link to '
                          '${_emailController.text.trim()}. Open it on this '
                          'device to continue.'
                      : widget.explanation,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: FsfColors.mutedForeground,
                  ),
                ),
                if (!_linkSent) ...[
                  const SizedBox(height: FsfSpace.group),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    style: const TextStyle(color: FsfColors.foreground),
                    decoration: InputDecoration(
                      hintText: 'you@example.com',
                      hintStyle: const TextStyle(
                        color: FsfColors.mutedForeground,
                      ),
                      filled: true,
                      fillColor: FsfColors.input,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(FsfRadius.control),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _sendMagicLink(),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: FsfSpace.item),
                    Text(
                      _error!,
                      style: const TextStyle(
                        color: FsfColors.wine,
                        fontSize: 14,
                      ),
                    ),
                  ],
                  const SizedBox(height: FsfSpace.group),
                  SizedBox(
                    height: FsfTouch.primaryButtonHeight,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: FsfColors.primary,
                        foregroundColor: FsfColors.foreground,
                      ),
                      onPressed: _isSending ? null : _sendMagicLink,
                      child: _isSending
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: FsfColors.foreground,
                              ),
                            )
                          : const Text('Send sign-in link'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
