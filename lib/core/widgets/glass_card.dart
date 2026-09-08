import 'package:flutter/material.dart';

import '../../app/design_tokens.dart';

/// Semi-transparent border-and-glass surface used for stack-cards, bento
/// tiles, and project tiles. Flat at rest; when [hoverLift] is on the card
/// brightens its border and picks up the brand-tinted ambient shadow on
/// hover, which is the only depth cue the system allows.
class GlassCard extends StatefulWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(28),
    this.radius = CvRadii.lg,
    this.borderColor,
    this.fillColor,
    this.hoverLift = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? borderColor;
  final Color? fillColor;
  final bool hoverLift;

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final lifted = widget.hoverLift && _hovered;
    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      transform: Matrix4.translationValues(0, lifted ? -3 : 0, 0),
      decoration: BoxDecoration(
        color: widget.fillColor ?? palette.glass,
        borderRadius: BorderRadius.circular(widget.radius),
        border: Border.all(
          color: lifted ? palette.borderHi : (widget.borderColor ?? palette.border),
        ),
        boxShadow: lifted ? palette.hoverAmbient : const <BoxShadow>[],
      ),
      padding: widget.padding,
      child: widget.child,
    );
    if (!widget.hoverLift) return card;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: card,
    );
  }
}
