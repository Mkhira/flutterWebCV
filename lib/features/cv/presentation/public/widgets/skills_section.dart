import 'package:flutter/material.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../../../core/widgets/glass_card.dart';
import '../../../../../core/widgets/responsive_container.dart';
import '../../../../../core/widgets/section_header.dart';
import '../../../domain/cv_data.dart';

/// `<section id="stack">` (HTML 1670). Mirrors `.skills-bento` from the HTML
/// CSS (lines 803-839): a 6-column grid where tiles alternate two half-width
/// (span 3) entries followed by one full-width (span 6) entry — the "bento"
/// rhythm. Collapses to 3 cols ≤ 900 and 2 cols ≤ 600.
class SkillsSection extends StatelessWidget {
  const SkillsSection({
    super.key,
    required this.cv,
    required this.anchorKey,
  });

  final CvData cv;
  final Key anchorKey;

  /// Returns the grid span (out of [_columnsFor] columns) for a tile at
  /// position [i] in a list of [total] visible tiles, matching the HTML's
  /// `:nth-child(3n+...)` rules including the "lone last tile gets full width"
  /// rule (`.skill-tile:nth-child(3n+1):last-child`).
  static int _spanFor(int i, int total, int cols) {
    if (cols != 6) return cols; // tablet/mobile: every tile takes the full row.
    final pos = i % 3;
    if (pos == 2) return 6;
    if (pos == 0 && i == total - 1) return 6;
    return 3;
  }

  static int _columnsFor(double width) {
    if (width < 600) return 2;
    if (width < Breakpoints.tablet) return 3;
    return 6;
  }

  @override
  Widget build(BuildContext context) {
    final visible = cv.skills.where((s) => s.visible).toList();
    final isMobile = MediaQuery.sizeOf(context).width < Breakpoints.tablet;

    return Padding(
      key: anchorKey,
      padding: EdgeInsets.symmetric(vertical: isMobile ? 80 : 120),
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              number: '03',
              label: 'Stack',
              title: 'My ',
              italicWord: 'arsenal',
              trailing: '.',
            ),
            const SizedBox(height: 48),
            LayoutBuilder(
              builder: (context, c) {
                const gap = 16.0;
                final cols = _columnsFor(MediaQuery.sizeOf(context).width);
                final colWidth = (c.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (var i = 0; i < visible.length; i++)
                      SizedBox(
                        width: () {
                          final span = _spanFor(i, visible.length, cols);
                          return colWidth * span + gap * (span - 1);
                        }(),
                        child: _SkillTile(group: visible[i], index: i),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SkillTile extends StatelessWidget {
  const _SkillTile({required this.group, required this.index});

  final SkillGroup group;
  final int index;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GlassCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: "S/01" eyebrow on the left, filled accent count badge
          // on the right (matches .skill-tile-num + .badge in HTML).
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'S/${(index + 1).toString().padLeft(2, '0')}',
                style: CvText.mono(
                  context,
                  size: 10,
                  letterSpacing: 0.2 * 10,
                  color: palette.inkFaint,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: palette.accent,
                  borderRadius: BorderRadius.circular(CvRadii.pill),
                ),
                child: Text(
                  '${group.items.length}',
                  style: CvText.mono(
                    context,
                    size: 9,
                    weight: FontWeight.w500,
                    letterSpacing: 0.15 * 9,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.black
                        : Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Category — 28px sans bold (.skill-tile-name).
          Text(
            group.category,
            style: CvText.sans(
              context,
              size: 28,
              weight: FontWeight.w700,
              letterSpacing: -0.02 * 28,
            ),
          ),
          const SizedBox(height: 16),
          // Items as neutral pills (.skill-pill — pill-bg + border + ink-dim).
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in group.items) _SkillPill(text: s),
            ],
          ),
        ],
      ),
    );
  }
}

class _SkillPill extends StatelessWidget {
  const _SkillPill({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: palette.pillBg,
        borderRadius: BorderRadius.circular(CvRadii.pill),
        border: Border.all(color: palette.border),
      ),
      child: Text(
        text,
        style: CvText.mono(context, size: 11, color: palette.inkDim),
      ),
    );
  }
}
