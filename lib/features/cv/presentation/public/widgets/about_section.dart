import 'package:flutter/material.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../../../core/widgets/glass_card.dart';
import '../../../../../core/widgets/responsive_container.dart';
import '../../../../../core/widgets/section_header.dart';
import '../../../domain/cv_data.dart';

/// `<section id="about">` (HTML 1631). Mirrors `.about-quote`, `.about-essay`,
/// and `.about-bento` (CSS lines 598-686): a giant accented quote with a `"`
/// flourish, a max-60ch essay paragraph, then a 3-up bento of stat tiles.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key, required this.cv, required this.anchorKey});

  final CvData cv;
  final Key anchorKey;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < Breakpoints.tablet;

    final stats = [
      _BentoData(num: '06', unit: 'YRS', label: 'Building Flutter'),
      _BentoData(num: '100', unit: 'K+', label: 'Users served'),
      _BentoData(num: '200', unit: '+', label: 'Bugs eliminated'),
    ];

    return Padding(
      key: anchorKey,
      padding: EdgeInsets.symmetric(vertical: isMobile ? 80 : 120),
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              number: '01',
              label: 'About',
              title: 'A craftsman of ',
              italicWord: 'mobile experiences',
              trailing: '.',
            ),
            const SizedBox(height: 64),
            if (cv.quote.isNotEmpty) ...[
              _AboutQuote(quote: cv.quote),
              const SizedBox(height: 64),
            ],
            _AboutEssay(text: cv.summary),
            const SizedBox(height: 80),
            // .about-bento — 3 cols desktop, 1 col ≤760.
            LayoutBuilder(
              builder: (context, c) {
                final stack = c.maxWidth < 760;
                if (stack) {
                  return Column(
                    children: [
                      for (final s in stats) ...[
                        _BentoCard(data: s),
                        const SizedBox(height: 16),
                      ],
                    ],
                  );
                }
                return Row(
                  children: [
                    for (var i = 0; i < stats.length; i++) ...[
                      Expanded(child: _BentoCard(data: stats[i])),
                      if (i < stats.length - 1) const SizedBox(width: 16),
                    ],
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

class _AboutQuote extends StatelessWidget {
  const _AboutQuote({required this.quote});
  final String quote;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    // clamp(28px, 4vw, 56px)
    final size = (width * 0.04).clamp(28.0, 56.0).toDouble();
    return ConstrainedBox(
      // max-width: 22ch — width of ~22 lowercase chars at the chosen size.
      constraints: BoxConstraints(maxWidth: 22 * size * 0.55),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Giant accent `"` flourish. HTML uses 1.4em with line-height 0.5.
          Text(
            '“',
            style: CvText.display(
              context,
              size: size * 1.4,
              color: palette.accent,
            ).copyWith(height: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            quote,
            style: CvText.display(
              context,
              size: size,
              color: palette.ink,
            ).copyWith(height: 1.2),
          ),
        ],
      ),
    );
  }
}

class _AboutEssay extends StatelessWidget {
  const _AboutEssay({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ConstrainedBox(
      // 60ch ≈ 60 * ~9px = 540px at 17px text.
      constraints: const BoxConstraints(maxWidth: 60 * 9.0),
      child: Text(
        text,
        style: CvText.sans(context, size: 17, color: palette.inkDim)
            .copyWith(height: 1.7),
      ),
    );
  }
}

class _BentoData {
  const _BentoData({required this.num, required this.unit, required this.label});
  final String num;
  final String unit;
  final String label;
}

class _BentoCard extends StatelessWidget {
  const _BentoCard({required this.data});
  final _BentoData data;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GlassCard(
      // .bento — r-xl (32) radius, 32px padding, drop shadow.
      padding: const EdgeInsets.all(32),
      radius: CvRadii.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // .bento-num — sans 800 88px ink color, with .unit as mono 16px
          // accent superscript-aligned to the top.
          Text.rich(
            TextSpan(children: [
              TextSpan(
                text: data.num,
                style: CvText.sans(
                  context,
                  size: 88,
                  weight: FontWeight.w800,
                  letterSpacing: -0.05 * 88,
                  color: palette.ink,
                ).copyWith(height: 1.0),
              ),
              WidgetSpan(
                alignment: PlaceholderAlignment.top,
                child: Padding(
                  padding: const EdgeInsets.only(left: 4, top: 4),
                  child: Text(
                    data.unit,
                    style: CvText.mono(
                      context,
                      size: 16,
                      weight: FontWeight.w400,
                      letterSpacing: 0.05 * 16,
                      color: palette.accent,
                    ),
                  ),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          Text(
            data.label.toUpperCase(),
            style: CvText.mono(
              context,
              size: 11,
              letterSpacing: 0.18 * 11,
              color: palette.inkFaint,
            ),
          ),
        ],
      ),
    );
  }
}
