import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../../app/design_tokens.dart';

/// Animated mesh-blob backdrop matching `<div class="mesh-bg">` (HTML 126-190).
/// Four large blurred circles in accent / accent-2 / signal colours drift
/// slowly through their own translate+scale keyframes. Sits behind all
/// content with `IgnorePointer` so it never intercepts taps.
class MeshBackground extends StatefulWidget {
  const MeshBackground({super.key});

  @override
  State<MeshBackground> createState() => _MeshBackgroundState();
}

class _MeshBackgroundState extends State<MeshBackground>
    with TickerProviderStateMixin {
  late final _b1 = AnimationController(vsync: this, duration: const Duration(seconds: 22))..repeat();
  late final _b2 = AnimationController(vsync: this, duration: const Duration(seconds: 26))..repeat();
  late final _b3 = AnimationController(vsync: this, duration: const Duration(seconds: 28))..repeat();
  late final _b4 = AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();

  @override
  void dispose() {
    _b1.dispose();
    _b2.dispose();
    _b3.dispose();
    _b4.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    // [data-theme="light"] .mesh-blob { opacity: 0.4; filter: blur(140px); }
    final blurSigma = isDark ? 60.0 : 70.0; // CSS blur radius / 2.

    return IgnorePointer(
      child: ClipRect(
        // LayoutBuilder OUTSIDE the Stack so the Positioned children below
        // can resolve percentage-anchored coordinates without breaking
        // Stack's "direct Positioned child" requirement.
        child: LayoutBuilder(
          builder: (context, c) {
            return Stack(
              children: [
                // b1: 600×600, accent, top:-180 left:-120, 22s.
                _Blob(
                  controller: _b1,
                  size: 600,
                  color: palette.accent,
                  opacity: isDark ? 0.55 : 0.40,
                  blurSigma: blurSigma,
                  left: -120,
                  top: -180,
                  path: const [
                    _Keyframe(t: 0.00, dx: 0, dy: 0, scale: 1.00),
                    _Keyframe(t: 0.33, dx: 120, dy: -80, scale: 1.15),
                    _Keyframe(t: 0.66, dx: -60, dy: 100, scale: 0.90),
                    _Keyframe(t: 1.00, dx: 0, dy: 0, scale: 1.00),
                  ],
                ),
                // b2: 520×520, accent-2, top:30% right:-160, 26s.
                _Blob(
                  controller: _b2,
                  size: 520,
                  color: palette.accent2,
                  opacity: isDark ? 0.40 : 0.30,
                  blurSigma: blurSigma,
                  right: -160,
                  top: c.maxHeight * 0.30,
                  path: const [
                    _Keyframe(t: 0.0, dx: 0, dy: 0, scale: 1.00),
                    _Keyframe(t: 0.5, dx: -100, dy: 80, scale: 1.10),
                    _Keyframe(t: 1.0, dx: 0, dy: 0, scale: 1.00),
                  ],
                ),
                // b3: 720×720, accent, bottom:-260 left:28%, 28s.
                _Blob(
                  controller: _b3,
                  size: 720,
                  color: palette.accent,
                  opacity: isDark ? 0.32 : 0.25,
                  blurSigma: blurSigma,
                  left: c.maxWidth * 0.28,
                  bottom: -260,
                  path: const [
                    _Keyframe(t: 0.0, dx: 0, dy: 0, scale: 1.00),
                    _Keyframe(t: 0.4, dx: 80, dy: -60, scale: 0.85),
                    _Keyframe(t: 0.8, dx: -90, dy: 40, scale: 1.10),
                    _Keyframe(t: 1.0, dx: 0, dy: 0, scale: 1.00),
                  ],
                ),
                // b4: 420×420, signal, top:55% left:55%, 24s.
                _Blob(
                  controller: _b4,
                  size: 420,
                  color: palette.signal,
                  opacity: isDark ? 0.22 : 0.18,
                  blurSigma: blurSigma,
                  left: c.maxWidth * 0.55,
                  top: c.maxHeight * 0.55,
                  path: const [
                    _Keyframe(t: 0.00, dx: 0, dy: 0, scale: 1.00),
                    _Keyframe(t: 0.33, dx: -80, dy: 80, scale: 1.20),
                    _Keyframe(t: 0.66, dx: 120, dy: -50, scale: 0.95),
                    _Keyframe(t: 1.00, dx: 0, dy: 0, scale: 1.00),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Keyframe {
  const _Keyframe({required this.t, required this.dx, required this.dy, required this.scale});
  final double t;
  final double dx;
  final double dy;
  final double scale;
}

class _Blob extends StatelessWidget {
  const _Blob({
    required this.controller,
    required this.size,
    required this.color,
    required this.opacity,
    required this.blurSigma,
    required this.path,
    this.left,
    this.right,
    this.top,
    this.bottom,
  });

  final AnimationController controller;
  final double size;
  final Color color;
  final double opacity;
  final double blurSigma;
  final List<_Keyframe> path;
  final double? left;
  final double? right;
  final double? top;
  final double? bottom;

  /// Piecewise-linear interpolation through [path] at progress [t] (0..1).
  ({double dx, double dy, double scale}) _sample(double t) {
    for (var i = 0; i < path.length - 1; i++) {
      final a = path[i];
      final b = path[i + 1];
      if (t >= a.t && t <= b.t) {
        final local = (t - a.t) / (b.t - a.t);
        return (
          dx: lerpDouble(a.dx, b.dx, local)!,
          dy: lerpDouble(a.dy, b.dy, local)!,
          scale: lerpDouble(a.scale, b.scale, local)!,
        );
      }
    }
    return (dx: 0, dy: 0, scale: 1);
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final s = _sample(controller.value);
          return Transform.translate(
            offset: Offset(s.dx, s.dy),
            child: Transform.scale(
              scale: s.scale,
              child: ImageFiltered(
                imageFilter:
                    ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: opacity),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
