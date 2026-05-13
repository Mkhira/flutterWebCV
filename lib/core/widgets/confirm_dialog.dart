import 'package:flutter/material.dart';

import '../../app/design_tokens.dart';
import '../../app/theme.dart';

/// Shared "are you sure?" modal mirroring the HTML confirm flow
/// (`#confirm-modal`, line 1858). Returns `true` if the user confirmed.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Yes',
  String cancelLabel = 'Cancel',
  bool destructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final palette = ctx.palette;
      return AlertDialog(
        backgroundColor: palette.bg2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CvRadii.lg),
        ),
        title: Text(
          title,
          style: CvText.sans(ctx, size: 22, weight: FontWeight.w600),
        ),
        content: Text(
          message,
          style: CvText.sans(ctx, size: 14, color: palette.inkDim),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              cancelLabel,
              style: CvText.mono(ctx, color: palette.inkDim),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: destructive ? palette.signal : palette.accent,
            ),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
