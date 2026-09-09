import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../../../core/widgets/confirm_dialog.dart';
import '../../../../auth/bloc/auth_cubit.dart';
import '../../../bloc/cv_cubit.dart';
import '../../../data/cv_file_io.dart';
import '../../../data/cv_local_repository.dart';
import 'editable_entry_card.dart';
import 'editor_header.dart';

/// `<div id="sec-settings">` (HTML 1815). Password change (Phase 7) + working
/// Export/Import/Reset.
class SettingsEditor extends StatelessWidget {
  const SettingsEditor({super.key});

  static void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _onExport(BuildContext context) async {
    final cubit = context.read<CvCubit>();
    final json = cubit.exportJson();
    final outcome =
        await downloadJson(json: json, filename: 'cv_data.json');
    if (!context.mounted) return;
    switch (outcome) {
      case DownloadOutcome.downloaded:
        _showSnack(context, 'Downloaded cv_data.json');
      case DownloadOutcome.copiedToClipboard:
        _showSnack(context, 'JSON copied to clipboard.');
    }
  }

  Future<void> _onImport(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final bytes = result.files.first.bytes;
    if (bytes == null) {
      if (!context.mounted) return;
      _showSnack(context, 'Could not read file bytes.');
      return;
    }
    String text;
    try {
      text = utf8.decode(bytes);
    } catch (e) {
      if (!context.mounted) return;
      _showSnack(context, 'File is not valid UTF-8 text.');
      return;
    }
    if (!context.mounted) return;
    final ok = await showConfirmDialog(
      context,
      title: 'Replace all data?',
      message: 'This overwrites your current CV with the imported file.',
      confirmLabel: 'Replace',
    );
    if (!ok || !context.mounted) return;
    try {
      context.read<CvCubit>().importJson(text);
      _showSnack(context, 'Imported.');
    } on CvImportException catch (e) {
      _showSnack(context, 'Import failed: ${e.message}');
    } catch (e) {
      _showSnack(context, 'Import failed: $e');
    }
  }

  Future<void> _onSignOut(BuildContext context) async {
    final cv = context.read<CvCubit>();
    final auth = context.read<AuthCubit>();
    final router = GoRouter.of(context);
    // Make sure the last debounced edit reaches the cloud before the
    // session that authorises it ends.
    await cv.flush();
    await auth.lock();
    router.go('/');
  }

  Future<void> _onReset(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Reset to defaults?',
      message: 'All edits will be replaced with the seeded CV.',
      confirmLabel: 'Reset',
    );
    if (!ok || !context.mounted) return;
    context.read<CvCubit>().resetToDefaults();
    _showSnack(context, 'Reset to defaults.');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const EditorHeader(
          prefix: '',
          accentWord: 'Settings',
          subtitle: 'Account & data control.',
        ),
        const SizedBox(height: 24),
        _Section(
          title: 'Change password',
          body: const _PasswordChangeForm(),
        ),
        const SizedBox(height: 24),
        _Section(
          title: 'Session',
          body: OutlinedButton.icon(
            key: const Key('sign-out'),
            onPressed: () => _onSignOut(context),
            icon: const Icon(Icons.logout, size: 14),
            label: const Text('Sign out'),
          ),
        ),
        const SizedBox(height: 24),
        _Section(
          title: 'Data',
          body: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              OutlinedButton.icon(
                onPressed: () => _onExport(context),
                icon: const Icon(Icons.download, size: 14),
                label: const Text('Export JSON'),
              ),
              OutlinedButton.icon(
                onPressed: () => _onImport(context),
                icon: const Icon(Icons.upload, size: 14),
                label: const Text('Import JSON'),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: palette.signal),
                onPressed: () => _onReset(context),
                icon: const Icon(Icons.refresh, size: 14),
                label: const Text('Reset to defaults'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});
  final String title;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.bg2,
        borderRadius: BorderRadius.circular(CvRadii.lg),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(), style: CvText.mono(context, color: palette.inkFaint)),
          const SizedBox(height: 16),
          body,
        ],
      ),
    );
  }
}

class _PasswordChangeForm extends StatefulWidget {
  const _PasswordChangeForm();

  @override
  State<_PasswordChangeForm> createState() => _PasswordChangeFormState();
}

class _PasswordChangeFormState extends State<_PasswordChangeForm> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool _busy = false;

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final result = await context.read<AuthCubit>().changePassword(
          current: _current.text,
          next: _next.text,
          confirm: _confirm.text,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    if (result == null) {
      _current.clear();
      _next.clear();
      _confirm.clear();
      messenger.showSnackBar(
        const SnackBar(content: Text('Password updated.')),
      );
    } else {
      messenger.showSnackBar(SnackBar(content: Text(result)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabeledField(
          label: 'Current',
          controller: _current,
          onChanged: (_) {},
          obscureText: true,
        ),
        const SizedBox(height: 12),
        LabeledField(
          label: 'New (min 6 chars)',
          controller: _next,
          onChanged: (_) {},
          obscureText: true,
        ),
        const SizedBox(height: 12),
        LabeledField(
          label: 'Confirm new',
          controller: _confirm,
          onChanged: (_) {},
          obscureText: true,
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: const Text('Update password'),
        ),
      ],
    );
  }
}
