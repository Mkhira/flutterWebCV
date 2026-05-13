import 'package:flutter/material.dart';

import '../../app/design_tokens.dart';

/// Semi-transparent border-and-glass surface used for stack-cards, bento
/// tiles, and project tiles. The HTML version layers a `backdrop-filter:
/// blur(...)` on top of the same fill — that's a v1.1 polish item per the
/// implementation plan (Phase 4 MVP scope).
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(28),
    this.radius = CvRadii.lg,
    this.borderColor,
    this.fillColor,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? borderColor;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: fillColor ?? palette.glass,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? palette.border),
      ),
      padding: padding,
      child: child,
    );
  }
}
