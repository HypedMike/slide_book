import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/components/ds_buttons.dart';
import '../../shared/components/ds_inputs.dart';
import '../../shared/components/ds_section_label.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../repositories/auth_repository.dart';
import '../stores/auth_store.dart';

/// The Account block in Settings: email/password sign in or sign up, and
/// once signed in, who you are and a sign-out button. While signed in,
/// lesson summaries are also saved to Firestore.
class AccountSection extends ConsumerStatefulWidget {
  const AccountSection({super.key});

  @override
  ConsumerState<AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends ConsumerState<AccountSection> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _creating = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Enter your email and password.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = ref.read(authRepositoryProvider);
    try {
      if (_creating) {
        await auth.register(email, password);
      } else {
        await auth.signIn(email, password);
      }
      _password.clear();
    } catch (e) {
      if (mounted) setState(() => _error = AuthRepository.describeError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
    } catch (e) {
      if (mounted && !AuthRepository.isCancellation(e)) {
        setState(() => _error = AuthRepository.describeError(e));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    try {
      await ref.read(authRepositoryProvider).signOut();
    } catch (e) {
      if (mounted) setState(() => _error = AuthRepository.describeError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.watch(appColorsProvider);
    final user = ref.watch(authUserProvider).value;
    final caption = dsText(
      weight: FontWeight.w500,
      size: 13,
      color: colors.labelAssistive,
    );

    final Widget body;
    if (!ref.watch(authRepositoryProvider).isAvailable) {
      body = Text(
        'Login isn’t available: this build has no Firebase configuration.',
        style: caption,
      );
    } else if (user != null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            user.email,
            style: dsText(
              weight: FontWeight.w600,
              size: 14,
              color: colors.labelNormal,
            ),
          ),
          const SizedBox(height: 4),
          Text('Lesson summaries can be saved to your account.', style: caption),
          const SizedBox(height: 12),
          DSButton(label: 'Sign out', outlined: true, onPressed: _signOut),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sign in to save lesson summaries to the cloud.',
            style: caption,
          ),
          const SizedBox(height: 12),
          DSTextField(
            label: 'Email',
            hint: 'you@example.com',
            controller: _email,
          ),
          const SizedBox(height: 14),
          DSTextField(
            label: 'Password',
            hint: '••••••••',
            controller: _password,
            obscure: true,
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: dsText(
                weight: FontWeight.w500,
                size: 13,
                color: colors.statusNegative,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              DSButton(
                label: _creating ? 'Create account' : 'Sign in',
                onPressed: _busy ? null : _submit,
              ),
              const SizedBox(width: 16),
              DSTextButton(
                label: _creating
                    ? 'I already have an account'
                    : 'Create an account',
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _creating = !_creating;
                        _error = null;
                      }),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DSButton(
            label: 'Continue with Google',
            leadingIcon: Icons.login,
            outlined: true,
            onPressed: _busy ? null : _signInWithGoogle,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DSSectionLabel('Account'),
        const SizedBox(height: 12),
        body,
      ],
    );
  }
}
