import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../../../core/widgets/responsive_container.dart';
import '../../../../../core/widgets/section_header.dart';
import '../../../domain/cv_data.dart';

/// `<section id="projects">` (HTML 1681). Mirrors `.project*` CSS (lines
/// 903-1021): a 2-column grid — 200px faded number column + body column —
/// with top borders separating each row. Collapses to a single column under
/// 760 px wide.
class ProjectsSection extends StatelessWidget {
  const ProjectsSection({
    super.key,
    required this.cv,
    required this.anchorKey,
  });

  final CvData cv;
  final Key anchorKey;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final visible = cv.projects.where((p) => p.visible).toList();
    final isMobile = MediaQuery.sizeOf(context).width < Breakpoints.tablet;

    return Padding(
      key: anchorKey,
      padding: EdgeInsets.symmetric(vertical: isMobile ? 80 : 120),
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              number: '04',
              label: 'Projects',
              title: 'Selected ',
              italicWord: 'works',
              trailing: '.',
            ),
            const SizedBox(height: 48),
            // The HTML uses `border-top` on every `.project` and an extra
            // `border-bottom` on the last one — we replicate that with a
            // bottom-border Container around each entry plus a trailing rule.
            for (var i = 0; i < visible.length; i++)
              _ProjectRow(item: visible[i], index: i),
            if (visible.isNotEmpty)
              Container(
                height: 1,
                color: palette.border,
              ),
          ],
        ),
      ),
    );
  }
}

class _ProjectRow extends StatelessWidget {
  const _ProjectRow({required this.item, required this.index});
  final ProjectItem item;
  final int index;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 760;
    final nameSize = (width * 0.05).clamp(36.0, 64.0).toDouble();

    final number = Text(
      (index + 1).toString().padLeft(2, '0'),
      // 96 px sans 800, color bg-3 — the faint "watermark" digit from the HTML.
      style: CvText.sans(
        context,
        size: 96,
        weight: FontWeight.w800,
        letterSpacing: -0.05 * 96,
        color: palette.bg3,
      ),
    );

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (item.tagline.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: palette.signalSoft,
              borderRadius: BorderRadius.circular(CvRadii.pill),
              border: Border.all(color: palette.signalBorder),
            ),
            // signalInk instead of signal: light theme signal on signalSoft
            // wash falls below WCAG AA (4.0:1); signalInk is a darker brick in
            // light and unchanged in dark, both clearly above 4.5:1.
            child: Text(
              item.tagline.toUpperCase(),
              style: CvText.mono(
                context,
                size: 10,
                letterSpacing: 0.2 * 10,
                color: palette.signalInk,
              ),
            ),
          ),
        Semantics(
          header: true,
          headingLevel: 3,
          child: Text(
            item.name,
            style: CvText.sans(
              context,
              size: nameSize,
              weight: FontWeight.w700,
              letterSpacing: -0.04 * nameSize,
            ).copyWith(height: 1.0),
          ),
        ),
        const SizedBox(height: 12),
        if (item.role.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Text(
              item.role.toUpperCase(),
              style: CvText.mono(
                context,
                size: 12,
                letterSpacing: 0.1 * 12,
                color: palette.inkDim,
              ),
            ),
          ),
        // Bullets — 15px ink-dim with an accent → arrow prefix, capped at
        // ~60ch like .project-bullets in the HTML.
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 60 * 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final b in item.bullets) _ArrowBullet(text: b),
            ],
          ),
        ),
        if (item.iosUrl.isNotEmpty ||
            item.androidUrl.isNotEmpty ||
            item.linkUrl.isNotEmpty) ...[
          const SizedBox(height: 24),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (item.iosUrl.isNotEmpty)
                _ProjectLink(icon: Icons.phone_iphone, label: 'iOS', url: item.iosUrl),
              if (item.androidUrl.isNotEmpty)
                _ProjectLink(icon: Icons.android, label: 'Android', url: item.androidUrl),
              if (item.linkUrl.isNotEmpty)
                _ProjectLink(icon: Icons.link, label: 'Link', url: item.linkUrl),
            ],
          ),
        ],
      ],
    );

    final row = isMobile
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [number, const SizedBox(height: 16), body],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 200, child: number),
              const SizedBox(width: 48),
              Expanded(child: body),
            ],
          );

    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: palette.border)),
      ),
      padding: EdgeInsets.symmetric(vertical: isMobile ? 40 : 56),
      child: row,
    );
  }
}

class _ArrowBullet extends StatelessWidget {
  const _ArrowBullet({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Marker dropped in the distill pass: a repeated accent arrow before every
    // bullet across three projects was visual ritual. Each bullet is now a
    // short paragraph; the bottom margin alone separates them.
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        text,
        style: CvText.sans(context, size: 15, color: palette.inkDim)
            .copyWith(height: 1.65),
      ),
    );
  }
}

class _ProjectLink extends StatefulWidget {
  const _ProjectLink({
    required this.icon,
    required this.label,
    required this.url,
  });
  final IconData icon;
  final String label;
  final String url;

  @override
  State<_ProjectLink> createState() => _ProjectLinkState();
}

class _ProjectLinkState extends State<_ProjectLink> {
  bool _hovered = false;
  bool _focused = false;

  Future<void> _open() async {
    final uri = Uri.tryParse(widget.url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final highlighted = _hovered || _focused;
    final bg = highlighted ? palette.accent : palette.glass;
    // On-accent text in both themes is palette.bg — passes AA.
    final fg = highlighted ? palette.onAccent : palette.ink;
    final border = highlighted ? palette.accent : palette.borderHi;

    return Semantics(
      button: true,
      link: true,
      label: '${widget.label} link, opens in new tab',
      enabled: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (h) => setState(() => _hovered = h),
        onShowFocusHighlight: (f) => setState(() => _focused = f),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _open();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: _open,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(CvRadii.pill),
              border: Border.all(
                color: _focused ? palette.ink : border,
                width: _focused ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, size: 14, color: fg),
                const SizedBox(width: 8),
                Text(
                  widget.label.toUpperCase(),
                  style: CvText.mono(
                    context,
                    size: 11,
                    letterSpacing: 0.12 * 11,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
