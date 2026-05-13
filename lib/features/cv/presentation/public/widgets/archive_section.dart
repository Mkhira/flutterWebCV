import 'package:flutter/material.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../../../core/widgets/responsive_container.dart';
import '../../../../../core/widgets/section_header.dart';
import '../../../domain/cv_data.dart';

/// `<section id="archive">` (HTML 1692). Mirrors `.archive-*` CSS
/// (lines 1024-1094): a two-column grid (Education left, Languages right) of
/// glass-cards. Collapses to a single column under 760 px.
class ArchiveSection extends StatelessWidget {
  const ArchiveSection({super.key, required this.cv});

  final CvData cv;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < Breakpoints.tablet;
    final education = cv.education.where((e) => e.visible).toList();
    final languages = cv.languages.where((l) => l.visible).toList();

    return Padding(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 80 : 120),
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              number: '05',
              label: 'Background',
              title: 'Training & ',
              italicWord: 'languages',
              trailing: '.',
            ),
            const SizedBox(height: 64),
            LayoutBuilder(
              builder: (context, c) {
                final stack = c.maxWidth < 760;
                final eduCol = _ArchiveColumn(
                  title: 'Education',
                  children: [for (final e in education) _EducationRow(item: e)],
                );
                final langCol = _ArchiveColumn(
                  title: 'Languages',
                  children: [for (final l in languages) _LanguageRow(item: l)],
                );
                if (stack) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [eduCol, const SizedBox(height: 48), langCol],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: eduCol),
                    const SizedBox(width: 64),
                    Expanded(child: langCol),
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

class _ArchiveColumn extends StatelessWidget {
  const _ArchiveColumn({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // .archive-head — mono 11px UPPERCASE 0.25em ink-faint.
        Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Text(
            title.toUpperCase(),
            style: CvText.mono(
              context,
              size: 11,
              letterSpacing: 0.25 * 11,
              color: palette.inkFaint,
            ),
          ),
        ),
        ...children,
      ],
    );
  }
}

/// Shared glass-card surface for both education and language rows
/// (`.archive-row` — r-md radius, 24×28 padding, glass-bg, border, soft shadow,
/// 12 px bottom margin).
class _ArchiveCard extends StatelessWidget {
  const _ArchiveCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      decoration: BoxDecoration(
        color: palette.glass,
        borderRadius: BorderRadius.circular(CvRadii.md),
        border: Border.all(color: palette.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _EducationRow extends StatelessWidget {
  const _EducationRow({required this.item});
  final EducationItem item;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return _ArchiveCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // .archive-degree — sans 22px w600, -0.02em.
          Text(
            item.degree,
            style: CvText.sans(
              context,
              size: 22,
              weight: FontWeight.w600,
              letterSpacing: -0.02 * 22,
            ),
          ),
          if (item.school.isNotEmpty) ...[
            const SizedBox(height: 6),
            // .archive-school — mono 11px UPPERCASE 0.12em, ACCENT.
            Text(
              item.school.toUpperCase(),
              style: CvText.mono(
                context,
                size: 11,
                letterSpacing: 0.12 * 11,
                color: palette.accent,
              ),
            ),
          ],
          if (item.startDate.isNotEmpty || item.endDate.isNotEmpty) ...[
            const SizedBox(height: 6),
            // .archive-meta — mono 10px UPPERCASE 0.18em ink-faint.
            Text(
              '${item.startDate} → ${item.endDate}'.toUpperCase(),
              style: CvText.mono(
                context,
                size: 10,
                letterSpacing: 0.18 * 10,
                color: palette.inkFaint,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({required this.item});
  final LanguageItem item;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return _ArchiveCard(
      // .archive-row.lang-row — flex space-between baseline.
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Flexible(
            child: Text(
              item.name,
              overflow: TextOverflow.ellipsis,
              // .archive-lang — display italic 26px w400.
              style: CvText.display(
                context,
                size: 26,
                color: palette.ink,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              item.level.toUpperCase(),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              // .archive-meta — mono 10px UPPERCASE 0.18em ink-faint.
              style: CvText.mono(
                context,
                size: 10,
                letterSpacing: 0.18 * 10,
                color: palette.inkFaint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
