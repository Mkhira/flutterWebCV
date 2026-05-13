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
    );
  }
}
