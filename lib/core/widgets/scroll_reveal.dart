import 'package:flutter/material.dart';

import '../../app/design_tokens.dart';

/// Fades + rises its child the first time it scrolls into view, the way the
/// HTML version's `IntersectionObserver` reveal worked. Once revealed it stays
/// revealed. Honors `prefers-reduced-motion` by rendering the final state.
///
/// Works with any ancestor [Scrollable]: it listens to that scrollable's
/// position and checks its own paint bounds against the viewport.
class ScrollReveal extends StatefulWidget {
  const ScrollReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 28,
    this.threshold = 0.88,
  });

  final Widget child;

  /// Optional stagger for grids of cards.
  final Duration delay;

  /// Vertical rise distance in logical pixels.
  final double offset;

  /// Fraction of the viewport height the widget's top must cross to reveal.
  final double threshold;

  @override
  State<ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<ScrollReveal> {
  ScrollPosition? _position;
  bool _revealed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _revealed = true;
      _detach();
      return;
    }
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _detach();
      _position = position;
      _position?.addListener(_check);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _detach() {
    _position?.removeListener(_check);
    _position = null;
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  void _check() {
    if (_revealed || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final viewportH = MediaQuery.sizeOf(context).height;
    if (top <= viewportH * widget.threshold) {
      _detach();
      if (widget.delay == Duration.zero) {
        setState(() => _revealed = true);
      } else {
        Future<void>.delayed(widget.delay, () {
          if (mounted) setState(() => _revealed = true);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 700);
    const curve = Curves.easeOutCubic;
    return AnimatedOpacity(
      opacity: _revealed ? 1 : 0,
      duration: duration,
      curve: curve,
      child: AnimatedSlide(
        offset: _revealed ? Offset.zero : Offset(0, widget.offset / 200),
        duration: duration,
        curve: curve,
        child: widget.child,
      ),
    );
  }
}
