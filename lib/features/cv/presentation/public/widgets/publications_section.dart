import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../../../core/widgets/responsive_container.dart';
import '../../../../../core/widgets/section_header.dart';
import '../../../domain/cv_data.dart';

/// Renders the "Publications & Talks" section from the CV PDF. Mirrors the
/// `ArchiveSection` card style so it lives consistently in the public view.
class PublicationsSection extends StatelessWidget {
  const PublicationsSection({super.key, required this.cv, this.anchorKey});

  final CvData cv;
  final Key? anchorKey;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < Breakpoints.tablet;
    final items = cv.publications.where((p) => p.visible).toList();
    if (items.isEmpty) return const SizedBox.shrink();

    return Padding(
      key: anchorKey,
      padding: EdgeInsets.symmetric(vertical: isMobile ? 80 : 120),
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              number: '06',
              label: 'Publications',
              title: 'Words & ',
              italicWord: 'talks',
              trailing: '.',
            ),
            const SizedBox(height: 64),
            for (final p in items) _PublicationCard(item: p),
          ],
        ),
      ),
    );
  }
}

class _PublicationCard extends StatelessWidget {
  const _PublicationCard({required this.item});
  final PublicationItem item;

  Future<void> _open() async {
    if (item.link.trim().isEmpty) return;
    final uri = Uri.tryParse(item.link.trim());
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hasLink = item.link.trim().isNotEmpty;

    final card = Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.kind.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                item.kind.toUpperCase(),
                style: CvText.mono(
                  context,
                  size: 11,
                  letterSpacing: 0.18 * 11,
                  color: palette.accent,
                ),
              ),
            ),
          Text(
            item.title,
            style: CvText.sans(
              context,
              size: 22,
              weight: FontWeight.w600,
              letterSpacing: -0.02 * 22,
            ),
          ),
          if (item.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              item.description,
              style: CvText.sans(
                context,
                size: 15,
                color: palette.inkDim,
              ).copyWith(height: 1.5),
            ),
          ],
          if (hasLink) ...[
            const SizedBox(height: 12),
            Text(
              item.link,
              style: CvText.mono(
                context,
                size: 11,
                letterSpacing: 0.1 * 11,
                color: palette.accent,
              ),
            ),
          ],
        ],
      ),
    );

    if (!hasLink) return card;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: _open, child: card),
    );
  }
}
