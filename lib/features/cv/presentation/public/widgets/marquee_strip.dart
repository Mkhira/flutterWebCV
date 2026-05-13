import 'package:flutter/material.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';

/// Horizontal infinite-loop strip. Mirrors `.marquee` (HTML 1624). Items are
/// the 6 phrases the HTML JS injects (renderMarquee, HTML line 2087).
class MarqueeStrip extends StatefulWidget {
  const MarqueeStrip({super.key, this.items = _defaultItems});

  static const _defaultItems = <String>[
    'Flutter Engineer',
    'Clean Architecture',
    'BLoC Pattern',
    'iOS · Android',
    'Open Source',
    'Available 2026',
  ];

  final List<String> items;

  @override
  State<MarqueeStrip> createState() => _MarqueeStripState();
}

class _MarqueeStripState extends State<MarqueeStrip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: palette.border),
          bottom: BorderSide(color: palette.border),
        ),
        color: palette.bg2,
      ),
      height: 56,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return LayoutBuilder(
              builder: (context, c) {
                // Build a continuous row by duplicating the items so the
                // animation can scroll one full set width and seamlessly loop.
                return _MarqueeRow(
                  items: widget.items,
                  progress: _controller.value,
                  available: c.maxWidth,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _MarqueeRow extends StatelessWidget {
  const _MarqueeRow({
    required this.items,
    required this.progress,
    required this.available,
  });

  final List<String> items;
  final double progress;
  final double available;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tile = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in items) _MarqueeItem(text: item, palette: palette),
      ],
    );
    // Lay out two copies side by side and translate by -progress * setWidth.
    return Stack(
      children: [
        Positioned(
          top: 0,
          bottom: 0,
          left: -progress * 1000, // approximate; the second copy ensures continuity
          child: Row(children: [tile, tile, tile]),
        ),
      ],
    );
  }
}

class _MarqueeItem extends StatelessWidget {
  const _MarqueeItem({required this.text, required this.palette});
  final String text;
  final CvPalette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text.toUpperCase(), style: CvText.mono(context, color: palette.inkDim)),
          const SizedBox(width: 12),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: palette.accent,
            ),
          ),
        ],
      ),
    );
  }
}
