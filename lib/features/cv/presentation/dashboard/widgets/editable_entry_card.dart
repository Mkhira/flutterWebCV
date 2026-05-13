import 'package:flutter/material.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';

/// Outer shell for an editor list item. Provides the surface + a top bar
/// with: index pill, drag handle, "visible" toggle, delete button.
class EditableEntryCard extends StatelessWidget {
  const EditableEntryCard({
    super.key,
    required this.index,
    required this.title,
    required this.visible,
    required this.onVisibilityChanged,
    required this.onDelete,
    required this.child,
    this.reorderHandleIndex,
  });

  /// Zero-based position in the parent list (used for the "No. 01" pill).
  final int index;

  /// Short caption shown next to the index pill (e.g. role + company).
  final String title;

  /// Current "visible" toggle value.
  final bool visible;

  final ValueChanged<bool> onVisibilityChanged;
  final VoidCallback onDelete;
  final Widget child;

  /// If non-null, this card lives inside a [ReorderableListView] and gets a
  /// drag handle that calls `ReorderableDragStartListener(index: ...)`.
  final int? reorderHandleIndex;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.bg2,
        borderRadius: BorderRadius.circular(CvRadii.lg),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (reorderHandleIndex != null) ...[
                ReorderableDragStartListener(
                  index: reorderHandleIndex!,
                  child: Icon(Icons.drag_indicator, size: 18, color: palette.inkFaint),
                ),
                const SizedBox(width: 8),
              ],
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: palette.accentSoft,
                  borderRadius: BorderRadius.circular(CvRadii.pill),
                ),
                child: Text(
                  'NO. ${(index + 1).toString().padLeft(2, '0')}',
                  style: CvText.mono(context, color: palette.accent),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: CvText.sans(context, size: 14, color: palette.inkDim),
                ),
              ),
              Tooltip(
                message: visible ? 'Hide from public CV' : 'Show on public CV',
                child: Switch(
                  value: visible,
                  onChanged: onVisibilityChanged,
                  activeThumbColor: palette.accent,
                ),
              ),
              IconButton(
                onPressed: onDelete,
                icon: Icon(Icons.delete_outline, color: palette.signal, size: 20),
                tooltip: 'Delete',
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

/// Small helper for labelled text fields used throughout the dashboard.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.keyboardType,
    this.maxLines = 1,
    this.hint,
    this.obscureText = false,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? hint;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: CvText.mono(context, color: palette.inkFaint)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: obscureText ? 1 : maxLines,
          minLines: !obscureText && maxLines > 1 ? (maxLines < 3 ? maxLines : 3) : null,
          obscureText: obscureText,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: palette.inkFaint),
          ),
          style: CvText.sans(context),
        ),
      ],
    );
  }
}
