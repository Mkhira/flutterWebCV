import 'package:flutter/widgets.dart';

/// Holds the GlobalKeys the [PublicNav] uses to scroll to each section. The
/// HTML version uses `#about`, `#work`, `#stack`, `#projects` anchors; we
/// translate those to Flutter via `Scrollable.ensureVisible`.
class SectionAnchors {
  SectionAnchors();

  final GlobalKey about = GlobalKey(debugLabel: 'about');
  final GlobalKey work = GlobalKey(debugLabel: 'work');
  final GlobalKey stack = GlobalKey(debugLabel: 'stack');
  final GlobalKey projects = GlobalKey(debugLabel: 'projects');
  final GlobalKey publications = GlobalKey(debugLabel: 'publications');

  void scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      alignment: 0.05,
    );
  }
}
