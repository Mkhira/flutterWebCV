import 'package:flutter/material.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../../../core/widgets/responsive_container.dart';
import '../../../../../core/widgets/section_header.dart';
import '../../../domain/cv_data.dart';
import '../../../domain/cv_insights.dart';

/// `<section id="about">` (HTML 1631). Quote + essay + a typographic
/// credibility statement. The original 3-up bento was distilled out: it sat on
/// the hero-metric template ban, and the same numbers now ride inside one
/// prose sentence with Instrument-Serif italic numerals.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key, required this.cv, required this.anchorKey});

  final CvData cv;
  final Key anchorKey;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < Breakpoints.tablet;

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
            const SizedBox(height: 64),
            _AboutStatement(years: cv.yearsOfExperience),
          ],
        ),
      ),
    );
  }
}

/// Credibility statement: one sentence, three italic-serif accent numerals.
/// Replaces the previous 3-up identical-card grid. Reads as a continuation of
/// the essay, not as a stat block.
class _AboutStatement extends StatelessWidget {
  const _AboutStatement({required this.years});
  final int years;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final size = (width * 0.024).clamp(22.0, 32.0).toDouble();

    final sans = CvText.sans(
      context,
      size: size,
      weight: FontWeight.w500,
      letterSpacing: -0.01 * size,
      color: palette.ink,
    ).copyWith(height: 1.45);
    final italic = CvText.display(
      context,
      size: size * 1.05,
      color: palette.accent,
      weight: FontWeight.w400,
    ).copyWith(height: 1.45, letterSpacing: -0.01 * size);

    return ConstrainedBox(
      // Match the essay's ~60ch ceiling so the statement reads as the same block.
      constraints: const BoxConstraints(maxWidth: 60 * 9.0),
      child: Text.rich(
        TextSpan(children: [
          TextSpan(text: years.toString().padLeft(2, '0'), style: italic),
          TextSpan(text: ' years shipping mobile apps, work used by ', style: sans),
          TextSpan(text: '100K+', style: italic),
          TextSpan(
              text: ' users across iOS and Android, ',
              style: sans),
          TextSpan(text: '200+', style: italic),
          TextSpan(text: ' production bugs eliminated.', style: sans),
        ]),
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
          // Decorative; not announced to screen readers.
          ExcludeSemantics(
            child: Text(
              '“',
              style: CvText.display(
                context,
                size: size * 1.4,
                color: palette.accent,
              ).copyWith(height: 0.5),
            ),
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

