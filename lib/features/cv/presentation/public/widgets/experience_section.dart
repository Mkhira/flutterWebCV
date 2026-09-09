import 'package:flutter/material.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../../../core/widgets/responsive_container.dart';
import '../../../../../core/widgets/scroll_reveal.dart';
import '../../../../../core/widgets/section_header.dart';
import '../../../domain/cv_data.dart';

/// `<section id="work">` (HTML 1657). Glass cards on a vertical timeline
/// rail: an accent node per role joined by a hairline, so the career reads
/// top-to-bottom as one continuous line. The rail collapses on phones.
class ExperienceSection extends StatelessWidget {
  const ExperienceSection({
    super.key,
    required this.cv,
    required this.anchorKey,
  });

  final CvData cv;
  final Key anchorKey;

  @override
  Widget build(BuildContext context) {
    final visible = cv.experience.where((e) => e.visible).toList();
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < Breakpoints.tablet;
    final showRail = width >= 760;

    return Padding(
      key: anchorKey,
      padding: EdgeInsets.symmetric(vertical: isMobile ? 80 : 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header lives inside the normal container width.
          ResponsiveContainer(
            child: SectionHeader.fromCopy(
              number: '02',
              copy: cv.siteCopy.experience,
            ),
          ),
          const SizedBox(height: 48),
          // Cards get their own slightly wider 1080 px shell, matching
          // `.stack-section > .stack-card { max-width: 1080px }`.
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < visible.length; i++)
                      ScrollReveal(
                        delay: Duration(milliseconds: 80 * i),
                        child: _TimelineRow(
                          showRail: showRail,
                          isFirst: i == 0,
                          isLast: i == visible.length - 1,
                          child: _ExperienceCard(
                            item: visible[i],
                            index: i,
                            total: visible.length,
                            copy: cv.siteCopy,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rail (node + connecting line) on the left, card on the right. The rail is
/// painted as a positioned overlay so the row is sized by the card alone —
/// `IntrinsicHeight` would be simpler, but `Wrap` inside the card reports an
/// inaccurate intrinsic height and overflows at tablet widths.
class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.showRail,
    required this.isFirst,
    required this.isLast,
    required this.child,
  });

  final bool showRail;
  final bool isFirst;
  final bool isLast;
  final Widget child;

  static const _railWidth = 48.0;
  static const _nodeTop = 40.0;
  static const _nodeSize = 12.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final card = Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
      child: child,
    );
    if (!showRail) return card;

    return Stack(
      // Pass the column's tight width through so every card spans the shell,
      // regardless of how long its title or bullets are.
      fit: StackFit.passthrough,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: _railWidth + 16),
          child: card,
        ),
        // Connecting line: from the top edge (or the node, for the first
        // entry) down to the bottom edge (or the node, for the last entry).
        Positioned(
          left: _railWidth / 2 - 0.5,
          top: isFirst ? _nodeTop + _nodeSize / 2 : 0,
          bottom: isLast ? null : 0,
          height: isLast ? _nodeTop : null,
          child: Container(width: 1, color: palette.borderHi),
        ),
        Positioned(
          left: _railWidth / 2 - _nodeSize / 2,
          top: _nodeTop,
          child: Container(
            width: _nodeSize,
            height: _nodeSize,
            decoration: BoxDecoration(
              color: isFirst ? palette.accent : palette.bg2,
              shape: BoxShape.circle,
              border: Border.all(color: palette.accent, width: 1.5),
              boxShadow: isFirst
                  ? [BoxShadow(color: palette.accentGlow, blurRadius: 14)]
                  : const [],
            ),
          ),
        ),
      ],
    );
  }
}

class _ExperienceCard extends StatefulWidget {
  const _ExperienceCard({
    required this.item,
    required this.index,
    required this.total,
    required this.copy,
  });

  final ExperienceItem item;
  final int index;
  final int total;
  final SiteCopy copy;

  @override
  State<_ExperienceCard> createState() => _ExperienceCardState();
}

class _ExperienceCardState extends State<_ExperienceCard> {
  bool _hovered = false;

  ExperienceItem get item => widget.item;
  int get index => widget.index;
  int get total => widget.total;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 640;
    final isTablet = width < 760;
    final titleSize = (width * 0.032).clamp(24.0, 38.0).toDouble();
    final isCurrent = item.endDate.trim().toLowerCase() == 'present';
    final counter = widget.copy.experienceCounter
        .replaceAll('{n}', (index + 1).toString().padLeft(2, '0'))
        .replaceAll('{total}', total.toString())
        .trim();

    final pad = isCompact
        ? const EdgeInsets.symmetric(horizontal: 24, vertical: 28)
        : isTablet
            ? const EdgeInsets.symmetric(horizontal: 28, vertical: 32)
            : const EdgeInsets.symmetric(horizontal: 48, vertical: 44);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: palette.glass,
          borderRadius:
              BorderRadius.circular(isTablet ? CvRadii.lg : CvRadii.xl),
          border: Border.all(
            color: _hovered ? palette.borderHi : palette.border,
          ),
          // Flat at rest; brand-tinted lift on hover only.
          boxShadow: _hovered ? palette.hoverAmbient : const <BoxShadow>[],
        ),
        padding: pad,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (counter.isNotEmpty)
                      _CardTag(label: counter, palette: palette),
                    if (isCurrent && widget.copy.experienceCurrentLabel.trim().isNotEmpty)
                      _CurrentTag(
                        palette: palette,
                        label: widget.copy.experienceCurrentLabel,
                      ),
                  ],
                ),
                Text(
                  '${item.startDate} — ${item.endDate}'.toUpperCase(),
                  style: CvText.mono(
                    context,
                    size: 11,
                    letterSpacing: 0.1 * 11,
                    color: palette.inkFaint,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Semantics(
              header: true,
              headingLevel: 3,
              child: Text(
                item.role,
                style: CvText.sans(
                  context,
                  size: titleSize,
                  weight: FontWeight.w700,
                  letterSpacing: -0.03 * titleSize,
                ).copyWith(height: 1.05),
              ),
            ),
            const SizedBox(height: 12),
            _CardOrg(item: item, palette: palette),
            const SizedBox(height: 28),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 70 * 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < item.bullets.length; i++) ...[
                    _NumberedBullet(text: item.bullets[i], number: i + 1),
                    if (i < item.bullets.length - 1) const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardTag extends StatelessWidget {
  const _CardTag({required this.label, required this.palette});
  final String label;
  final CvPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: palette.accentTagBg,
        borderRadius: BorderRadius.circular(CvRadii.pill),
        border: Border.all(color: palette.accentTagBorder),
      ),
      // accent2 instead of accent: in light theme accent on the 10% accent
      // wash falls below WCAG AA (4.2:1); accent2 is the navy ink in light and
      // a lighter mint in dark, both clearly above 4.5:1 on the tag surface.
      child: Text(
        label,
        style: CvText.mono(
          context,
          size: 10,
          letterSpacing: 0.2 * 10,
          color: palette.accent2,
        ),
      ),
    );
  }
}

/// "NOW" pill for the role whose end date is "Present".
class _CurrentTag extends StatelessWidget {
  const _CurrentTag({required this.palette, required this.label});
  final CvPalette palette;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: palette.signalSoft,
        borderRadius: BorderRadius.circular(CvRadii.pill),
        border: Border.all(color: palette.signalBorder),
      ),
      child: Text(
        label,
        style: CvText.mono(
          context,
          size: 10,
          letterSpacing: 0.2 * 10,
          color: palette.signalInk,
        ),
      ),
    );
  }
}

class _CardOrg extends StatelessWidget {
  const _CardOrg({required this.item, required this.palette});
  final ExperienceItem item;
  final CvPalette palette;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(children: [
        TextSpan(
          text: item.company.toUpperCase(),
          style: CvText.mono(
            context,
            size: 12,
            letterSpacing: 0.1 * 12,
            color: palette.inkDim,
          ),
        ),
        if (item.location.isNotEmpty) ...[
          TextSpan(
            text: '  ·  ',
            style: CvText.mono(
              context,
              size: 12,
              letterSpacing: 0.1 * 12,
              color: palette.inkFaint,
            ),
          ),
          TextSpan(
            text: item.location.toUpperCase(),
            style: CvText.mono(
              context,
              size: 12,
              letterSpacing: 0.1 * 12,
              color: palette.inkFaint,
            ),
          ),
        ],
      ]),
    );
  }
}

class _NumberedBullet extends StatelessWidget {
  const _NumberedBullet({required this.text, required this.number});
  final String text;
  final int number;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 28,
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              number.toString().padLeft(2, '0'),
              style: CvText.mono(
                context,
                size: 10,
                letterSpacing: 0.05 * 10,
                color: palette.accent,
              ),
            ),
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: CvText.sans(context, size: 15, color: palette.inkDim)
                .copyWith(height: 1.6),
          ),
        ),
      ],
    );
  }
}
