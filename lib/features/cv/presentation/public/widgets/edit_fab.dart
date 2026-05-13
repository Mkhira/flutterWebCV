import 'package:flutter/material.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';

/// `<button class="edit-pin">` (HTML 1730). Floating action button bottom-right
/// that opens the password dialog (wired in Phase 5).
class EditFab extends StatelessWidget {
  const EditFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.all(20),
      // The visible label is the brand-correct uppercase mono "EDIT". The
      // tooltip + Semantics carry the longer-form explanation so SR users
      // hear what the button actually opens.
      child: Tooltip(
        message: 'Edit CV (password required)',
        child: Semantics(
          button: true,
          label: 'Edit CV',
          hint: 'Opens the password dialog, then the editor dashboard',
          excludeSemantics: true,
          child: FilledButton.icon(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: palette.ink,
              foregroundColor: palette.bg,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            ),
            icon: const Icon(Icons.edit, size: 14),
            label: Text('EDIT', style: CvText.mono(context, color: palette.bg)),
          ),
        ),
      ),
    );
  }
}
