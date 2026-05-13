import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../../../core/widgets/responsive_container.dart';
import '../../../domain/cv_data.dart';

/// `<section class="cta">` (HTML 1712): "Let's build something." pull-quote
/// plus email + phone buttons.
class CtaSection extends StatelessWidget {
  const CtaSection({super.key, required this.cv});

  final CvData cv;

  Future<void> _openMail() async {
    if (cv.personal.email.isEmpty) return;
    await launchUrl(Uri.parse('mailto:${cv.personal.email}'));
  }

  Future<void> _openTel() async {
    if (cv.personal.phone.isEmpty) return;
    final digits = cv.personal.phone.replaceAll(RegExp(r'\s+'), '');
    await launchUrl(Uri.parse('tel:$digits'));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isMobile = MediaQuery.sizeOf(context).width < Breakpoints.tablet;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 80 : 140),
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text.rich(
              TextSpan(children: [
                TextSpan(
                  text: "Let's ",
                  style: CvText.sans(context, size: isMobile ? 36 : 64, weight: FontWeight.w500),
                ),
                TextSpan(
                  text: 'build',
                  style: CvText.display(context, size: isMobile ? 40 : 72, color: palette.accent),
                ),
                TextSpan(
                  text: ' something.',
                  style: CvText.sans(context, size: isMobile ? 36 : 64, weight: FontWeight.w500),
                ),
              ]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                if (cv.personal.email.isNotEmpty)
                  FilledButton(
                    onPressed: _openMail,
                    child: Text(cv.personal.email.toUpperCase()),
                  ),
                if (cv.personal.phone.isNotEmpty)
                  OutlinedButton(
                    onPressed: _openTel,
                    child: Text(cv.personal.phone),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
