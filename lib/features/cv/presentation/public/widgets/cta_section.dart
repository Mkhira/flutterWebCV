import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../../../core/widgets/responsive_container.dart';
import '../../../../../core/widgets/social_links.dart';
import '../../../domain/cv_data.dart';

/// `<section class="cta">` (HTML 1712): "Let's build something." pull-quote,
/// email + phone buttons, a one-tap copy-email action, and the social row.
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

  Future<void> _copyEmail(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: cv.personal.email));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Email copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isMobile = MediaQuery.sizeOf(context).width < Breakpoints.tablet;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 80 : 140),
      child: ResponsiveContainer(
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 24 : 64,
            vertical: isMobile ? 48 : 80,
          ),
          decoration: BoxDecoration(
            color: palette.glass,
            borderRadius: BorderRadius.circular(CvRadii.xl),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'OPEN TO SENIOR MOBILE ROLES · REMOTE OR RIYADH',
                textAlign: TextAlign.center,
                style: CvText.mono(context, color: palette.accent),
              ),
              const SizedBox(height: 20),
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
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (cv.personal.email.isNotEmpty) ...[
                    FilledButton(
                      onPressed: _openMail,
                      child: Text(cv.personal.email.toUpperCase()),
                    ),
                    Tooltip(
                      message: 'Copy email address',
                      child: OutlinedButton(
                        onPressed: () => _copyEmail(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                        child: const Icon(Icons.copy_rounded, size: 16),
                      ),
                    ),
                  ],
                  if (cv.personal.phone.isNotEmpty)
                    OutlinedButton(
                      onPressed: _openTel,
                      child: Text(cv.personal.phone),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              SocialLinks(
                personal: cv.personal,
                alignment: WrapAlignment.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
