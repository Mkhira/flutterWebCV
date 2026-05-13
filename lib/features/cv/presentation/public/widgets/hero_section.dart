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
  )..forward();

  // Slow infinite pulse for the availability dot.
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  Animation<double> _interval(double start, double end) => CurvedAnimation(
        parent: _reveal,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      );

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
                        ).copyWith(height: 0.88, letterSpacing: -0.05 * titleSize),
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
                        _MagneticButton(
                          label: 'View Projects',
                          icon: Icons.arrow_forward,
                          onPressed: widget.onViewProjects,
                        ),
                        _MagneticButton(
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
          // .scroll-cue — absolute bottom-left.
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
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Green pulsing availability dot (#4ade80).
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
                      color: const Color(0xFF4ADE80),
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(color: Color(0xFF4ADE80), blurRadius: 10),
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
    return Wrap(
      spacing: 32,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _MetaItem(icon: Icons.place_outlined, text: cv.personal.location, palette: palette),
        _MetaItem(icon: Icons.work_outline, text: cv.personal.title, palette: palette),
        _MetaItem(icon: Icons.flash_on_outlined, text: '06+ years on Flutter', palette: palette),
      ],
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.text, required this.palette});
  final IconData icon;
  final String text;
  final CvPalette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: palette.accent),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            // .hero-meta-row .item — mono 12px, 0.05em, ink-dim (NOT uppercase).
            style: CvText.mono(
              context,
              size: 12,
              letterSpacing: 0.05 * 12,
              color: palette.inkDim,
            ),
          ),
        ),
      ],
    );
  }
}

/// .btn-magnetic — mono 12px UPPERCASE 0.12em pill. Two variants:
/// solid (accent bg + white text) and ghost (transparent + border-hi).
class _MagneticButton extends StatefulWidget {
  const _MagneticButton({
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
  State<_MagneticButton> createState() => _MagneticButtonState();
}

class _MagneticButtonState extends State<_MagneticButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // .btn-magnetic:hover — bg becomes inverse-ink, color becomes inverse.
    Color bg;
    Color fg;
    Color border;
    if (_hovered) {
      bg = palette.inverseInk;
      fg = palette.inverse;
      border = palette.inverseInk;
    } else if (widget.ghost) {
      bg = Colors.transparent;
      fg = palette.ink;
      border = palette.borderHi;
    } else {
      bg = palette.accent;
      fg = isDark ? Colors.white : Colors.white;
      border = palette.accent;
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(CvRadii.pill),
            border: Border.all(color: border),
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
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
