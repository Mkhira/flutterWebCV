import 'package:flutter/material.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../domain/cv_data.dart';

/// Core-expertise ticker sitting between the hero and the About section.
/// Mirrors the CORE EXPERTISE line of the résumé: a single mono row of
/// headline phrases separated by accent dots, drifting slowly leftwards and
/// looping seamlessly. With `prefers-reduced-motion` it renders as a static,
/// wrapping row instead so nothing on the page moves by itself.
class ExpertiseStrip extends StatefulWidget {
  const ExpertiseStrip({super.key, required this.cv});

  final CvData cv;

  @override
  State<ExpertiseStrip> createState() => _ExpertiseStripState();
}

class _ExpertiseStripState extends State<ExpertiseStrip>
    with SingleTickerProviderStateMixin {
  // One full loop of the row. The duration scales with item count so ten
  // phrases and three phrases drift at roughly the same pixels-per-second.
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: _loopFor(widget.cv.expertise.length),
  );

  bool _started = false;

  static Duration _loopFor(int items) =>
      Duration(seconds: (4 * items).clamp(12, 80));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(covariant ExpertiseStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cv.expertise.length != widget.cv.expertise.length) {
      _ctrl.duration = _loopFor(widget.cv.expertise.length);
      if (_started) _ctrl.repeat();
    }
  }

  void _syncMotion() {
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

  List<String> get _items => widget.cv.expertise
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final items = _items;
    if (items.isEmpty) return const SizedBox.shrink();

    final palette = context.palette;
    final reduce = context.reduceMotion;

    final shell = Container(
      decoration: BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: palette.border),
        ),
        color: palette.glassLight,
      ),
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: reduce
          ? _StaticRow(items: items)
          : _Marquee(controller: _ctrl, items: items),
    );

    // Announce the list once, plainly, instead of letting a screen reader
    // chase a moving row.
    return Semantics(
      label: 'Core expertise: ${items.join(', ')}',
      excludeSemantics: true,
      child: shell,
    );
  }
}

/// Reduced-motion fallback: the same phrases, wrapping and centred.
class _StaticRow extends StatelessWidget {
  const _StaticRow({required this.items});
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 0,
        runSpacing: 10,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            _Phrase(text: items[i]),
            if (i < items.length - 1) const _Dot(),
          ],
        ],
      ),
    );
  }
}

/// Two copies of the row laid side by side and translated by `-width * t`
/// so the moment copy A scrolls fully off, copy B is exactly where A began.
class _Marquee extends StatelessWidget {
  const _Marquee({required this.controller, required this.items});
  final AnimationController controller;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in items) ...[
          _Phrase(text: item),
          const _Dot(),
        ],
      ],
    );

    // The horizontal scroll view hands the row unbounded width so it lays out
    // at its natural length; scrolling itself is disabled and the outer
    // ClipRect trims whatever the translate pushes past the edges.
    return ClipRect(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: _Loop(controller: controller, row: row),
      ),
    );
  }
}

class _Loop extends StatefulWidget {
  const _Loop({required this.controller, required this.row});
  final AnimationController controller;
  final Widget row;

  @override
  State<_Loop> createState() => _LoopState();
}

class _LoopState extends State<_Loop> {
  final _rowKey = GlobalKey();
  double _rowWidth = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    final box = _rowKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    if (box.size.width != _rowWidth && mounted) {
      setState(() => _rowWidth = box.size.width);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Re-measure after every build so a font swap (Google Fonts arriving a
    // beat after first paint) keeps the loop seamless.
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, child) {
        final dx = -_rowWidth * widget.controller.value;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          KeyedSubtree(key: _rowKey, child: widget.row),
          widget.row,
        ],
      ),
    );
  }
}

class _Phrase extends StatelessWidget {
  const _Phrase({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Text(
      text.toUpperCase(),
      softWrap: false,
      style: CvText.mono(
        context,
        size: 11,
        letterSpacing: 0.18 * 11,
        color: palette.inkDim,
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Container(
        width: 5,
        height: 5,
        decoration: BoxDecoration(
          color: palette.accent,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
