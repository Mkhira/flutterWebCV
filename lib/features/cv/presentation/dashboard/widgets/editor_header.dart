import 'package:flutter/material.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';

/// Shared header used by each dashboard editor: sans prefix + Instrument-Serif
/// italic accent word, plus a subtitle hint line. Matches the `<h2 class="dash-h2">`
/// pattern in the HTML (e.g. line 1755, 1770, 1816).
class EditorHeader extends StatelessWidget {
  const EditorHeader({
    super.key,
    required this.prefix,
    required this.accentWord,
    required this.subtitle,
    this.trailing,
  });

  final String prefix;
  final String accentWord;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(children: [
                  TextSpan(
                    text: '$prefix ',
                    style: CvText.sans(context, size: 28, weight: FontWeight.w600),
                  ),
                  TextSpan(
                    text: accentWord,
                    style: CvText.display(context, size: 32, color: palette.accent),
                  ),
                ]),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: CvText.sans(context, size: 14, color: palette.inkDim),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
