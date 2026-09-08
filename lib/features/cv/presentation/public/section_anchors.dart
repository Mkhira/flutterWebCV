import 'package:flutter/widgets.dart';

/// Holds the GlobalKeys the [PublicNav] uses to scroll to each section, and
/// tracks which section currently sits under the nav so the active link can
/// be highlighted. The HTML version uses `#about`, `#work`, `#stack`,
/// `#projects` anchors; we translate those via `Scrollable.ensureVisible`.
class SectionAnchors {
  SectionAnchors();

  final GlobalKey about = GlobalKey(debugLabel: 'about');
  final GlobalKey work = GlobalKey(debugLabel: 'work');
  final GlobalKey stack = GlobalKey(debugLabel: 'stack');
  final GlobalKey projects = GlobalKey(debugLabel: 'projects');
  final GlobalKey publications = GlobalKey(debugLabel: 'publications');

  /// Ordered list used for active-section detection.
  late final List<GlobalKey> ordered = [about, work, stack, projects, publications];

  /// The key of the section whose top has scrolled past the nav, or `null`
  /// while the hero is still on screen.
  final ValueNotifier<GlobalKey?> active = ValueNotifier<GlobalKey?>(null);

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

  /// Recompute [active] from the sections' on-screen positions. Cheap enough
  /// to call from a scroll listener: five `localToGlobal` calls.
  void updateActive({double navHeight = 72}) {
    GlobalKey? current;
    for (final key in ordered) {
      final ctx = key.currentContext;
      final box = ctx?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize || !box.attached) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      if (top <= navHeight + 120) current = key;
    }
    if (active.value != current) active.value = current;
  }

  void dispose() => active.dispose();
}
