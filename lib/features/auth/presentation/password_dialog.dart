import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/design_tokens.dart';
import '../../../app/theme.dart';
import '../bloc/auth_cubit.dart';

/// Modal mirroring HTML `#login-modal` (line 1845). Returns `true` if the
/// user successfully unlocked.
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
  final _controller = TextEditingController();
  String? _localError;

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
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final ok = context.read<AuthCubit>().tryUnlock(_controller.text);
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _localError = 'Wrong password');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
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
                text: 'Enter your password to edit. Default: ',
                style: CvText.sans(context, size: 14, color: palette.inkDim),
              ),
              TextSpan(
                text: 'admin123',
                style: CvText.mono(context, color: palette.accent),
              ),
            ]),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _controller,
            obscureText: true,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Password'),
            onSubmitted: (_) => _submit(),
            inputFormatters: [LengthLimitingTextInputFormatter(64)],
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
        FilledButton(onPressed: _submit, child: const Text('Enter')),
      ],
    );
  }
}
