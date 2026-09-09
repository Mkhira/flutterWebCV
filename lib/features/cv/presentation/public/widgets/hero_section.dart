import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../../../core/widgets/responsive_container.dart';
import '../../../../../core/widgets/social_links.dart';
import '../../../domain/cv_data.dart';
import '../../../domain/cv_insights.dart';

/// `<section class="hero">` (HTML 1597). Mirrors `.hero*` CSS (lines 319-501):
/// min-height 100vh, centered content, glass eyebrow with pulsing dot, giant
/// w800 split-line title with serif italic last name, mono meta row, mono
/// uppercase pill CTAs, scroll cue in the bottom-left.
class HeroSection extends StatefulWidget {
  const HeroSection({
    super.key,
    required this.cv,
    required this.onViewProjects,
    this.onDownloadCv,
  });

  final CvData cv;
  final VoidCallback onViewProjects;

  /// Triggers the DOCX export. Recruiters land on the hero looking for the
  /// résumé, so the download sits next to the primary CTA and not only in
  /// the nav bar.
  final VoidCallback? onDownloadCv;

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with TickerProviderStateMixin {
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  // Slow infinite pulse for the availability dot.
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  bool _motionStarted = false;

  Animation<double> _interval(double start, double end) => CurvedAnimation(
    parent: _reveal,
    curve: Interval(start, end, curve: Curves.easeOutCubic),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect prefers-reduced-motion: leave the reveal at its final value and
    // the pulse at full opacity instead of starting either ticker.
    final reduce = context.reduceMotion;
    if (reduce) {
      _reveal.value = 1.0;
      _pulse.stop();
      _pulse.value = 0.0; // 0.0 → full opacity, full scale (no pulse).
      _motionStarted = false;
    } else if (!_motionStarted) {
      _reveal.forward();
      _pulse.repeat(reverse: true);
      _motionStarted = true;
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final size = MediaQuery.sizeOf(context).width;
    final viewportH = MediaQuery.sizeOf(context).height;
    final isCompact = size < 640;

    final cv = widget.cv;
    final copy = cv.siteCopy;
    final parts = cv.personal.fullName.trim().split(' ');
    final firstName = parts.length > 1
        ? parts.sublist(0, parts.length - 1).join(' ')
        : cv.personal.fullName;
    final lastName = parts.length > 1 ? parts.last : '';

    // .hero-title — clamp(72px, 14vw, 220px). Use the viewport width.
    final titleSize = (size * 0.14).clamp(72.0, 220.0).toDouble();

    return Container(
      constraints: BoxConstraints(minHeight: viewportH),
      padding: EdgeInsets.fromLTRB(
        isCompact ? 20 : 32,
        isCompact ? 100 : 120,
        isCompact ? 20 : 32,
        isCompact ? 48 : 64,
      ),
      child: Stack(
        children: [
          // Faint engineering grid behind the hero copy. Uses the palette's
          // canvasDot / canvasLine tokens, which the HTML reserved for this.
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _GridPainter(
                  line: palette.canvasLine,
                  dot: palette.canvasDot,
                ),
              ),
            ),
          ),
          Center(
            child: ResponsiveContainer(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (copy.heroEyebrow.trim().isNotEmpty) ...[
                    _Eyebrow(
                      palette: palette,
                      pulse: _pulse,
                      text: resolveCopyTokens(
                        copy.heroEyebrow,
                        years: cv.yearsOfExperience,
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                  // .hero-title — split first / last name into two reveal lines.
                  // Semantically a single H1 carrying the full name.
                  Semantics(
                    header: true,
                    headingLevel: 1,
                    label: cv.personal.fullName,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // One word per reveal line. At 14vw two first names
                        // never fit side by side, and letting Flutter wrap
                        // them would break mid-word on phones.
                        for (final (i, line) in firstName.split(' ').indexed)
                          _RevealLine(
                            opacity: _interval(0.05 + 0.04 * i, 0.5 + 0.04 * i),
                            // A single long word can exceed a phone's width
                            // at the 72 px floor; scale it down rather than
                            // let it break mid-word.
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                line,
                                softWrap: false,
                                style: CvText.sans(
                                  context,
                                  size: titleSize,
                                  weight: FontWeight.w800,
                                  letterSpacing: -0.05 * titleSize,
                                ).copyWith(height: 0.88),
                              ),
                            ),
                          ),
                        if (lastName.isNotEmpty)
                          _RevealLine(
                            opacity: _interval(0.13, 0.6),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                lastName,
                                softWrap: false,
                                style:
                                    CvText.display(
                                      context,
                                      size: titleSize,
                                      color: palette.accent,
                                      weight: FontWeight.w400,
                                    ).copyWith(
                                      height: 0.88,
                                      letterSpacing: -0.05 * titleSize,
                                    ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  _FadeIn(
                    opacity: _interval(0.45, 0.85),
                    child: _MetaRow(cv: cv, palette: palette),
                  ),
                  const SizedBox(height: 56),
                  _FadeIn(
                    opacity: _interval(0.55, 0.95),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      // Each button is dashboard-editable; a blank label
                      // removes the button.
                      children: [
                        if (copy.heroPrimaryCta.trim().isNotEmpty)
                          _HeroCta(
                            label: copy.heroPrimaryCta,
                            icon: Icons.arrow_forward,
                            onPressed: widget.onViewProjects,
                          ),
                        if (copy.heroContactCta.trim().isNotEmpty)
                          _HeroCta(
                            label: copy.heroContactCta,
                            ghost: true,
                            onPressed: () async {
                              if (cv.personal.email.isEmpty) return;
                              await launchUrl(
                                Uri.parse('mailto:${cv.personal.email}'),
                              );
                            },
                          ),
                        if (widget.onDownloadCv != null &&
                            copy.heroDownloadCta.trim().isNotEmpty)
                          _HeroCta(
                            label: copy.heroDownloadCta,
                            icon: Icons.arrow_downward,
                            ghost: true,
                            onPressed: widget.onDownloadCv!,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  _FadeIn(
                    opacity: _interval(0.65, 1.0),
                    child: SocialLinks(personal: cv.personal, size: 38),
                  ),
                ],
              ),
            ),
          ),
          // .scroll-cue — absolute bottom-left. Hidden on short viewports
          // (landscape phones, split-screen tablets) and on phone widths,
          // where the stacked CTAs push the social row down into the cue's
          // corner and the page obviously scrolls anyway.
          if (!isCompact && viewportH >= 700)
            Positioned(
              left: isCompact ? 20 : 32,
              bottom: isCompact ? 20 : 32,
              child: _FadeIn(
                opacity: _interval(0.8, 1.0),
                child: _ScrollCue(
                  palette: palette,
                  label: cv.siteCopy.heroScrollLabel,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow({
    required this.palette,
    required this.pulse,
    required this.text,
  });
  final CvPalette palette;
  final AnimationController pulse;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 16, 8),
      decoration: BoxDecoration(
        color: palette.glass,
        borderRadius: BorderRadius.circular(CvRadii.pill),
        border: Border.all(color: palette.borderHi),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Pulsing availability dot in the brand accent. Previously a
          // hardcoded `#4ADE80` Tailwind emerald — a third saturated color
          // outside the palette. The accent and its theme-tinted glow carry
          // the same "live signal" intent without breaking the maritime system.
          AnimatedBuilder(
            animation: pulse,
            builder: (context, _) {
              // 1.0 → 0.4 opacity / 1.0 → 0.85 scale, mirroring the HTML keyframes.
              final t = pulse.value;
              return Opacity(
                opacity: 0.4 + (1 - t) * 0.6,
                child: Transform.scale(
                  scale: 0.85 + (1 - t) * 0.15,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: palette.accent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: palette.accentGlow, blurRadius: 10),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 10),
          Text(
            text.toUpperCase(),
            style: CvText.mono(
              context,
              size: 11,
              letterSpacing: 0.18 * 11,
              color: palette.inkDim,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.cv, required this.palette});
  final CvData cv;
  final CvPalette palette;

  @override
  Widget build(BuildContext context) {
    // Icons removed in the distill pass: the icon-on-stat pattern read as
    // corporate-resume scaffolding. Mono labels carry the row alone, separated
    // by generous Wrap spacing.
    final years = cv.yearsOfExperience;
    return Wrap(
      spacing: 32,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (cv.personal.location.isNotEmpty)
          _MetaItem(text: cv.personal.location, palette: palette),
        if (cv.personal.title.isNotEmpty)
          _MetaItem(text: cv.personal.title, palette: palette),
        if (years > 0 && cv.siteCopy.heroYearsLabel.trim().isNotEmpty)
          _MetaItem(
            text: resolveCopyTokens(
              cv.siteCopy.heroYearsLabel,
              years: years,
              name: cv.personal.fullName,
            ),
            palette: palette,
          ),
      ],
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.text, required this.palette});
  final String text;
  final CvPalette palette;

  @override
  Widget build(BuildContext context) {
    // mono 12px, 0.05em, ink-dim (NOT uppercase) — preserved from the HTML.
    // Wraps rather than truncating so long titles stay readable on phones.
    return Text(
      text,
      softWrap: true,
      style: CvText.mono(
        context,
        size: 12,
        letterSpacing: 0.05 * 12,
        color: palette.inkDim,
      ),
    );
  }
}

/// The hero's stadium CTA pill. Two variants: solid (accent fill, on-accent
/// label) and ghost (transparent fill, ink label, hairline border). Mono 12px
/// uppercase, 0.12em tracking. Keyboard-operable via FocusableActionDetector.
class _HeroCta extends StatefulWidget {
  const _HeroCta({
    required this.label,
    required this.onPressed,
    this.icon,
    this.ghost = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool ghost;

  @override
  State<_HeroCta> createState() => _HeroCtaState();
}

class _HeroCtaState extends State<_HeroCta> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final highlighted = _hovered || _focused;
    // .btn-magnetic:hover — bg becomes inverse-ink, color becomes inverse.
    Color bg;
    Color fg;
    Color border;
    if (highlighted) {
      bg = palette.inverseInk;
      fg = palette.inverse;
      border = palette.inverseInk;
    } else if (widget.ghost) {
      bg = Colors.transparent;
      fg = palette.ink;
      border = palette.borderHi;
    } else {
      bg = palette.accent;
      // Pure white on Sea-Glass Teal fails AA (~1.7:1). The on-accent foreground
      // is always palette.bg in both themes, which passes AA cleanly.
      fg = palette.onAccent;
      border = palette.accent;
    }

    return Semantics(
      button: true,
      enabled: true,
      label: widget.label,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (h) => setState(() => _hovered = h),
        onShowFocusHighlight: (f) => setState(() => _focused = f),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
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
                Text(
                  widget.label.toUpperCase(),
                  style: CvText.mono(
                    context,
                    size: 12,
                    letterSpacing: 0.12 * 12,
                    color: fg,
                  ),
                ),
                if (widget.icon != null) ...[
                  const SizedBox(width: 10),
                  Icon(widget.icon, size: 14, color: fg),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScrollCue extends StatefulWidget {
  const _ScrollCue({required this.palette, required this.label});
  final CvPalette palette;
  final String label;

  @override
  State<_ScrollCue> createState() => _ScrollCueState();
}

class _ScrollCueState extends State<_ScrollCue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _ctrl.stop();
      _started = false;
    } else if (!_started) {
      _ctrl.repeat();
      _started = true;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = context.reduceMotion;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: CvText.mono(
            context,
            size: 10,
            letterSpacing: 0.25 * 10,
            color: widget.palette.inkFaint,
          ),
        ),
        const SizedBox(height: 12),
        // Animated 1×40 line that grows top→bottom then shrinks bottom→top.
        // Reduced motion: render the line at full extent, no animation.
        if (reduce)
          Container(width: 1, height: 40, color: widget.palette.inkFaint)
        else
          AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) {
              final t = _ctrl.value;
              // 0-0.5: grow from top. 0.5-1.0: shrink from top (origin bottom).
              final grow = t < 0.5;
              final scale = grow ? (t / 0.5) : (1 - (t - 0.5) / 0.5);
              return Align(
                alignment: grow ? Alignment.topCenter : Alignment.bottomCenter,
                child: Container(
                  width: 1,
                  height: 40 * scale.clamp(0, 1).toDouble(),
                  color: widget.palette.inkFaint,
                ),
              );
            },
          ),
      ],
    );
  }
}

class _RevealLine extends StatelessWidget {
  const _RevealLine({required this.opacity, required this.child});
  final Animation<double> opacity;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedBuilder(
        animation: opacity,
        builder: (context, c) {
          // Mirror the HTML's "rise" keyframe: translateY(110%) → 0.
          return Transform.translate(
            offset: Offset(0, (1 - opacity.value) * 40),
            child: Opacity(opacity: opacity.value, child: c),
          );
        },
        child: child,
      ),
    );
  }
}

class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.opacity, required this.child});
  final Animation<double> opacity;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: opacity,
      builder: (context, c) => Opacity(opacity: opacity.value, child: c),
      child: child,
    );
  }
}

/// Subtle dotted grid: hairlines every 96 px with a dot at each crossing.
class _GridPainter extends CustomPainter {
  const _GridPainter({required this.line, required this.dot});
  final Color line;
  final Color dot;

  static const _step = 96.0;

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = line.withValues(alpha: line.a * 0.55)
      ..strokeWidth = 1;
    final dotPaint = Paint()..color = dot.withValues(alpha: dot.a * 0.5);
    for (var x = _step; x < size.width; x += _step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (var y = _step; y < size.height; y += _step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
    for (var x = _step; x < size.width; x += _step) {
      for (var y = _step; y < size.height; y += _step) {
        canvas.drawCircle(Offset(x, y), 1.2, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.line != line || old.dot != dot;
}
