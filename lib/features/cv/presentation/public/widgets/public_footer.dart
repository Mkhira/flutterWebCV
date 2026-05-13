import 'package:flutter/material.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../domain/cv_data.dart';

/// `<footer class="footer">` (HTML 1724). © · location · typeface credit.
class PublicFooter extends StatelessWidget {
  const PublicFooter({super.key, required this.cv});

  final CvData cv;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isMobile = MediaQuery.sizeOf(context).width < Breakpoints.mobile;
    // Type credit removed: self-referential "Set in X & Y" is a 2015 portfolio
    // trope and reads as performance. Copyright + location is enough.
    final entries = [
      '© 2026 ${cv.personal.fullName}',
      cv.personal.location,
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
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final e in entries)
            Text(e, style: CvText.mono(context, color: palette.inkFaint)),
        ],
      ),
    );
  }
}
