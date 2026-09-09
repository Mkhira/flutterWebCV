import 'package:flutter/material.dart';

import '../../app/design_tokens.dart';
import '../../app/theme.dart';
import '../../features/cv/domain/site_copy.dart';

/// Shared section header mirroring `.section-header` (HTML 554-595):
/// 200 px left rail with a **block** mark (big sans accent number on top,
/// small mono ink-faint label below) and a clamp(40-80px) sans w700 title
/// with an Instrument-Serif italic accent word.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.number,
    required this.label,
    required this.title,
    required this.italicWord,
    this.trailing,
  });

  /// Two-digit section number, e.g. `01`.
  final String number;

  /// Section label, e.g. `About`.
  final String label;

  /// Title prefix in sans, e.g. `A craftsman of ` — keep the trailing space.
  final String title;

  /// Word(s) rendered as Instrument-Serif italic accent.
  final String italicWord;

  /// Optional sans-style trailing fragment, e.g. `.`.
  final String? trailing;

  /// Builds the header from dashboard-editable [SectionCopy]. An empty
  /// trailing fragment is treated as absent, and a space is inserted between
  /// the title and the accent word when the editor left it out, so
  /// "Selected" + "works" never renders as "Selectedworks".
  SectionHeader.fromCopy({
    Key? key,
    required String number,
    required SectionCopy copy,
  }) : this(
          key: key,
          number: number,
          label: copy.label,
          title: _spaced(copy.title, copy.italicWord),
          italicWord: copy.italicWord,
          trailing: copy.trailing.isEmpty ? null : copy.trailing,
        );

  static String _spaced(String title, String next) {
    if (title.isEmpty || next.isEmpty) return title;
    return title.endsWith(' ') ? title : '$title ';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return LayoutBuilder(
      builder: (context, c) {
        final stack = c.maxWidth < 760;
        // .section-title — clamp(40px, 6vw, 80px). We approximate `vw` via
        // the parent constraint width, capped at the HTML's max.
        final titleSize = (c.maxWidth * 0.06).clamp(40.0, 80.0).toDouble();

        // .section-mark
        final mark = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // .section-mark .num — display: block, sans 800 56px accent.
            Text(
              number,
              style: CvText.sans(
                context,
                size: 56,
                weight: FontWeight.w800,
                letterSpacing: -0.03 * 56,
                color: palette.accent,
              ).copyWith(height: 1.0),
            ),
            const SizedBox(height: 4),
            // Label — mono 11px UPPERCASE 0.2em ink-faint.
            Text(
              label.toUpperCase(),
              style: CvText.mono(
                context,
                size: 11,
                letterSpacing: 0.2 * 11,
                color: palette.inkFaint,
              ),
            ),
          ],
        );

        // .section-title — clamp(40-80px) sans 700, -0.04em, line-height 1.
        // .section-title em — Instrument Serif italic 400, -0.02em, accent.
        // Announced to screen readers as an H2 carrying the plain-text version
        // so the document outline matches the visual hierarchy.
        final titleSemanticLabel =
            '$title$italicWord${trailing ?? ''}'.trim();
        final titleSpan = Semantics(
          header: true,
          headingLevel: 2,
          label: titleSemanticLabel,
          excludeSemantics: true,
          child: Text.rich(
            TextSpan(children: [
              TextSpan(
                text: title,
                style: CvText.sans(
                  context,
                  size: titleSize,
                  weight: FontWeight.w700,
                  letterSpacing: -0.04 * titleSize,
                ).copyWith(height: 1.0),
              ),
              TextSpan(
                text: italicWord,
                style: CvText.display(
                  context,
                  size: titleSize,
                  color: palette.accent,
                  weight: FontWeight.w400,
                ).copyWith(
                  height: 1.0,
                  letterSpacing: -0.02 * titleSize,
                ),
              ),
              if (trailing != null)
                TextSpan(
                  text: trailing,
                  style: CvText.sans(
                    context,
                    size: titleSize,
                    weight: FontWeight.w700,
                    letterSpacing: -0.04 * titleSize,
                  ).copyWith(height: 1.0),
                ),
            ]),
          ),
        );

        if (stack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              mark,
              const SizedBox(height: 16),
              titleSpan,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(width: 200, child: mark),
            const SizedBox(width: 48),
            Expanded(child: titleSpan),
          ],
        );
      },
    );
  }
}
