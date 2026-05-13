import 'package:flutter/material.dart';

import '../../app/design_tokens.dart';

/// Centers content with a max width and adapts horizontal padding to the
/// current viewport, mirroring the `.container` rule from the HTML.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 1100,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width < Breakpoints.mobile
        ? 20.0
        : width < Breakpoints.tablet
            ? 32.0
            : 48.0;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontal),
          child: child,
        ),
      ),
    );
  }
}
