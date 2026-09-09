import 'package:flutter/material.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../domain/cv_data.dart';
import '../../../domain/cv_insights.dart';

/// `<footer class="footer">` (HTML 1724). © · location · back-to-top.
class PublicFooter extends StatelessWidget {
  const PublicFooter({super.key, required this.cv, this.onBackToTop});

  final CvData cv;
  final VoidCallback? onBackToTop;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isMobile = MediaQuery.sizeOf(context).width < Breakpoints.mobile;
    final year = DateTime.now().year;
    String resolve(String text) => resolveCopyTokens(
          text,
          years: cv.yearsOfExperience,
          year: year,
          name: cv.personal.fullName,
        ).trim();
    final copyright = resolve(cv.siteCopy.footerCopyright);
    final note = resolve(cv.siteCopy.footerNote);
    final topLabel = cv.siteCopy.footerTopLabel.trim();
    final entries = [
      if (copyright.isNotEmpty) copyright,
      if (cv.personal.location.isNotEmpty) cv.personal.location,
      if (note.isNotEmpty) note,
    ];

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 48,
        vertical: 32,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: Wrap(
        spacing: 24,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final e in entries)
            Text(e, style: CvText.mono(context, color: palette.inkFaint)),
          if (onBackToTop != null && topLabel.isNotEmpty)
            TextButton.icon(
              onPressed: onBackToTop,
              style: TextButton.styleFrom(
                foregroundColor: palette.inkDim,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              icon: const Icon(Icons.arrow_upward_rounded, size: 14),
              label: Text(topLabel, style: CvText.mono(context, color: palette.inkDim)),
            ),
        ],
      ),
    );
  }
}
