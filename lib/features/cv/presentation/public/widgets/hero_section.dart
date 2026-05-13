import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../../../core/widgets/responsive_container.dart';
import '../../../domain/cv_data.dart';

/// `<section class="hero">` (HTML 1597). Mirrors `.hero*` CSS (lines 319-501):
/// min-height 100vh, centered content, glass eyebrow with pulsing dot, giant
/// w800 split-line title with serif italic last name, mono meta row, mono
/// uppercase pill CTAs, scroll cue in the bottom-left.
class HeroSection extends StatefulWidget {
  const HeroSection({
    super.key,
    required this.cv,
    required this.onViewProjects,
  });

  final CvData cv;
  final VoidCallback onViewProjects;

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
          Center(
            child: ResponsiveContainer(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Eyebrow(palette: palette, pulse: _pulse),
                  const SizedBox(height: 32),
                  // .hero-title — split first / last name into two reveal lines.
                  // Semantically a single H1 carrying the full name.
                  Semantics(
                    header: true,
                    headingLevel: 1,
                    label: cv.personal.fullName,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _RevealLine(
                          opacity: _interval(0.05, 0.5),
                          child: Text(
                            firstName,
                            style: CvText.sans(
                              context,
                              size: titleSize,
                              weight: FontWeight.w800,
                              letterSpacing: -0.05 * titleSize,
                            ).copyWith(height: 0.88),
                          ),
                        ),
                        if (lastName.isNotEmpty)
                          _RevealLine(
                            opacity: _interval(0.13, 0.6),
                            child: Text(
                              lastName,
                              style: CvText.display(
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
                      children: [
                        _HeroCta(
                          label: 'View Projects',
                          icon: Icons.arrow_forward,
                          onPressed: widget.onViewProjects,
                        ),
                        _HeroCta(
                          label: 'Get in Touch',
                          ghost: true,
                          onPressed: () async {
                            if (cv.personal.email.isEmpty) return;
                            await launchUrl(Uri.parse('mailto:${cv.personal.email}'));
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // .scroll-cue — absolute bottom-left. Hidden on short viewports
          // (landscape phones, split-screen tablets) where it would overlap the
          // hero meta row or the CTA buttons.
          if (viewportH >= 700)
            Positioned(
              left: isCompact ? 20 : 32,
              bottom: isCompact ? 20 : 32,
              child: _FadeIn(
                opacity: _interval(0.8, 1.0),
                child: _ScrollCue(palette: palette),
              ),
            ),
        ],
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow({required this.palette, required this.pulse});
  final CvPalette palette;
  final AnimationController pulse;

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
            'Available · 2026'.toUpperCase(),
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
    return Wrap(
      spacing: 32,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _MetaItem(text: cv.personal.location, palette: palette),
        _MetaItem(text: cv.personal.title, palette: palette),
        _MetaItem(text: '06+ years on Flutter', palette: palette),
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
    return Text(
      text,
      overflow: TextOverflow.ellipsis,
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
  const _ScrollCue({required this.palette});
  final CvPalette palette;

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
          'SCROLL',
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
