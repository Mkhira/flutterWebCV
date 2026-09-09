import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../../../core/widgets/glass_card.dart';
import '../../../../../core/widgets/responsive_container.dart';
import '../../../../../core/widgets/scroll_reveal.dart';
import '../../../../../core/widgets/section_header.dart';
import '../../../domain/cv_data.dart';

/// `<section id="projects">` (HTML 1681), reworked from editorial rows into a
/// responsive card grid: the first project is featured full-width, the rest
/// sit two-up on desktop and stack on phones. Each card carries its tagline,
/// role, bullets, a tech-stack chip row, and store / repo links.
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
    final visible = cv.projects.where((p) => p.visible).toList();
    final isMobile = MediaQuery.sizeOf(context).width < Breakpoints.tablet;

    return Padding(
      key: anchorKey,
      padding: EdgeInsets.symmetric(vertical: isMobile ? 80 : 120),
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader.fromCopy(number: '04', copy: cv.siteCopy.projects),
            const SizedBox(height: 48),
            LayoutBuilder(
              builder: (context, c) {
                const gap = 20.0;
                final twoUp = c.maxWidth >= 760;
                final half = (c.maxWidth - gap) / 2;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (var i = 0; i < visible.length; i++)
                      SizedBox(
                        width: (twoUp && i > 0) ? half : c.maxWidth,
                        child: ScrollReveal(
                          delay: Duration(milliseconds: 60 * (i % 2)),
                          child: _ProjectCard(
                            item: visible[i],
                            index: i,
                            featured: i == 0,
                            copy: cv.siteCopy,
                          ),
                        ),
                      ),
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

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.item,
    required this.index,
    required this.featured,
    required this.copy,
  });

  final ProjectItem item;
  final int index;
  final bool featured;
  final SiteCopy copy;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 640;
    final nameSize = featured
        ? (width * 0.04).clamp(32.0, 56.0).toDouble()
        : (width * 0.024).clamp(26.0, 34.0).toDouble();

    final links = <(IconData, String, String)>[
      if (item.iosUrl.isNotEmpty)
        (Icons.phone_iphone, copy.projectIosLabel, item.iosUrl),
      if (item.androidUrl.isNotEmpty)
        (Icons.android, copy.projectAndroidLabel, item.androidUrl),
      if (item.linkUrl.isNotEmpty)
        (Icons.link, _linkLabel(item.linkUrl, copy.projectLinkLabel), item.linkUrl),
      if (item.repoUrl.isNotEmpty)
        (Icons.code_rounded, _linkLabel(item.repoUrl, copy.projectLinkLabel), item.repoUrl),
    ];

    return GlassCard(
      hoverLift: true,
      radius: CvRadii.lg,
      padding: EdgeInsets.all(isMobile ? 24 : (featured ? 40 : 28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: faint index on the left, tagline pill on the right.
          Row(
            children: [
              Text(
                'P/${(index + 1).toString().padLeft(2, '0')}',
                style: CvText.mono(
                  context,
                  size: 10,
                  letterSpacing: 0.2 * 10,
                  color: palette.inkFaint,
                ),
              ),
              const Spacer(),
              if (item.tagline.isNotEmpty) _TaglinePill(text: item.tagline),
            ],
          ),
          SizedBox(height: featured ? 28 : 20),
          Semantics(
            header: true,
            headingLevel: 3,
            child: Text(
              item.name,
              style: CvText.sans(
                context,
                size: nameSize,
                weight: FontWeight.w700,
                letterSpacing: -0.035 * nameSize,
              ).copyWith(height: 1.0),
            ),
          ),
          if (item.role.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              item.role.toUpperCase(),
              style: CvText.mono(
                context,
                size: 11,
                letterSpacing: 0.1 * 11,
                color: palette.inkDim,
              ),
            ),
          ],
          if (item.bullets.isNotEmpty) ...[
            const SizedBox(height: 22),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: featured ? 72 * 8.0 : 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < item.bullets.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i == item.bullets.length - 1 ? 0 : 12,
                      ),
                      child: Text(
                        item.bullets[i],
                        style: CvText.sans(
                          context,
                          size: featured ? 15.5 : 14.5,
                          color: palette.inkDim,
                        ).copyWith(height: 1.65),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (item.stack.isNotEmpty) ...[
            const SizedBox(height: 24),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final s in item.stack) _StackChip(text: s)],
            ),
          ],
          if (links.isNotEmpty) ...[
            const SizedBox(height: 24),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (icon, label, url) in links)
                  _ProjectLink(icon: icon, label: label, url: url),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _linkLabel(String url, String fallback) {
    final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
    if (host.contains('pub.dev')) return 'pub.dev';
    if (host.contains('github.com')) return 'GitHub';
    if (host.contains('gitlab.com')) return 'GitLab';
    return fallback;
  }
}

class _TaglinePill extends StatelessWidget {
  const _TaglinePill({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: palette.signalSoft,
        borderRadius: BorderRadius.circular(CvRadii.pill),
        border: Border.all(color: palette.signalBorder),
      ),
      // signalInk instead of signal: light theme signal on signalSoft wash
      // falls below WCAG AA (4.0:1); signalInk is a darker brick in light and
      // unchanged in dark, both clearly above 4.5:1.
      child: Text(
        text.toUpperCase(),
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

/// Accent-tinted mono chip for one technology on the project.
class _StackChip extends StatelessWidget {
  const _StackChip({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: palette.accentFaint,
        borderRadius: BorderRadius.circular(CvRadii.pill),
        border: Border.all(color: palette.accentTagBorder),
      ),
      child: Text(
        text,
        style: CvText.mono(context, size: 10.5, color: palette.accent2),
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
                const SizedBox(width: 6),
                Icon(Icons.arrow_outward_rounded, size: 12, color: fg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
