import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/design_tokens.dart';
import '../../../app/site_config.dart';
import '../../../app/theme.dart';
import '../bloc/auth_cubit.dart';

/// Sign-in modal for the editor. Returns `true` if the user unlocked.
Future<bool> showPasswordDialog(BuildContext context) async {
  final unlocked = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => const _PasswordDialog(),
  );
  return unlocked ?? false;
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog();

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  static const emailFieldKey = Key('login-email');
  static const passwordFieldKey = Key('login-password');

  final _email = TextEditingController(text: SiteConfig.ownerEmail);
  final _password = TextEditingController();
  String? _localError;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Clear any stale error from a previous open.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AuthCubit>().clearError();
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final auth = context.read<AuthCubit>();
    setState(() {
      _busy = true;
      _localError = null;
    });
    final ok = await auth.tryUnlock(
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _busy = false;
      _localError = auth.state.error ?? 'Wrong password';
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final auth = context.read<AuthCubit>();
    final hint = auth.bootstrapHint;
    return AlertDialog(
      backgroundColor: palette.bg2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CvRadii.lg),
      ),
      title: Text.rich(
        TextSpan(children: [
          TextSpan(
            text: 'Editor ',
            style: CvText.sans(context, size: 22, weight: FontWeight.w600),
          ),
          TextSpan(
            text: 'access',
            style: CvText.display(context, size: 26, color: palette.accent),
          ),
        ]),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(children: [
              TextSpan(
                text: auth.requiresEmail
                    ? 'Sign in with the owner account to edit.'
                    : 'Enter your password to edit. ',
                style: CvText.sans(context, size: 14, color: palette.inkDim),
              ),
              if (hint != null)
                TextSpan(
                  text: hint,
                  style: CvText.mono(context, color: palette.accent),
                ),
            ]),
          ),
          const SizedBox(height: 18),
          if (auth.requiresEmail) ...[
            TextField(
              key: emailFieldKey,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(hintText: 'Email'),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            key: passwordFieldKey,
            controller: _password,
            obscureText: true,
            autofocus: true,
            autofillHints: const [AutofillHints.password],
            decoration: const InputDecoration(hintText: 'Password'),
            onSubmitted: (_) => _submit(),
            inputFormatters: [LengthLimitingTextInputFormatter(128)],
          ),
          if (_localError != null) ...[
            const SizedBox(height: 12),
            Text(
              _localError!.toUpperCase(),
              style: CvText.mono(context, color: palette.signal),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            'Cancel',
            style: CvText.mono(context, color: palette.inkDim),
          ),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Enter'),
        ),
      ],
    );
  }
}
