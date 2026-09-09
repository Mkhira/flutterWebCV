import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../../theme/bloc/theme_cubit.dart';
import '../../../domain/cv_data.dart';
import '../../../domain/cv_insights.dart';
import '../section_anchors.dart';

/// Fixed top navigation mirroring `<nav class="nav">` (HTML line 1581):
/// monogram · About/Work/Stack/Projects links · theme toggle · DOCX button.
/// Glass-blurred over the mesh background, highlights the active section,
/// and collapses the links into a bottom-sheet menu on phones.
class PublicNav extends StatelessWidget {
  const PublicNav({
    super.key,
    required this.cv,
    required this.anchors,
    required this.onDownloadDocx,
  });

  final CvData cv;
  final SectionAnchors anchors;
  final VoidCallback onDownloadDocx;

  /// Nav links reuse each section's dashboard-editable label; a blanked
  /// label drops the link.
  List<_NavEntry> get _entries => [
        _NavEntry(cv.siteCopy.about.label, anchors.about),
        _NavEntry(cv.siteCopy.experience.label, anchors.work),
        _NavEntry(cv.siteCopy.skills.label, anchors.stack),
        _NavEntry(cv.siteCopy.projects.label, anchors.projects),
      ].where((e) => e.label.trim().isNotEmpty).toList();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < Breakpoints.mobile;
    final isCompact = width < Breakpoints.tablet;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          decoration: BoxDecoration(
            color: palette.navBg,
            border: Border(bottom: BorderSide(color: palette.border)),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 32,
            vertical: 12,
          ),
          child: Row(
            children: [
              _NavMark(initials: cv.initials, onTap: () => anchors.scrollToTop()),
              const Spacer(),
              if (!isMobile) ...[
                ValueListenableBuilder<GlobalKey?>(
                  valueListenable: anchors.active,
                  builder: (context, active, _) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Tablets drop the third (stack) link to keep the
                        // row from crowding the theme + download buttons.
                        for (final e in _entries)
                          if (!isCompact || e.key != anchors.stack)
                            _NavLink(
                              label: e.label,
                              active: active == e.key,
                              onTap: () => anchors.scrollTo(e.key),
                            ),
                      ],
                    );
                  },
                ),
                const SizedBox(width: 16),
              ],
              _ThemeToggle(),
              const SizedBox(width: 12),
              _DocxButton(
                onPressed: onDownloadDocx,
                compact: isMobile,
                label: cv.siteCopy.navDownloadLabel,
              ),
              if (isMobile) ...[
                const SizedBox(width: 8),
                _MenuButton(
                  entries: _entries,
                  anchors: anchors,
                  heading: cv.siteCopy.navMenuLabel,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NavEntry {
  const _NavEntry(this.label, this.key);
  final String label;
  final GlobalKey key;
}

extension on SectionAnchors {
  void scrollToTop() {
    final ctx = about.currentContext;
    if (ctx == null) return;
    final position = Scrollable.maybeOf(ctx)?.position;
    position?.animateTo(
      0,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
    );
  }
}

class _NavMark extends StatelessWidget {
  const _NavMark({required this.initials, required this.onTap});
  final String initials;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: 'Back to top',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CvRadii.pill),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(CvRadii.pill),
            border: Border.all(color: palette.borderHi),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: palette.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                initials,
                style: CvText.mono(
                  context,
                  size: 13,
                  weight: FontWeight.w600,
                  color: palette.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.onTap,
    this.active = false,
  });
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      // 44 px tap height (iOS HIG / Material accessibility minimum).
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        child: TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: active ? palette.ink : palette.inkDim,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            minimumSize: const Size(44, 44),
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: CvText.mono(
                  context,
                  color: active ? palette.ink : palette.inkDim,
                ),
              ),
              const SizedBox(height: 4),
              // Active indicator: a 1px accent rule that grows in.
              AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                height: 1.5,
                width: active ? 18 : 0,
                color: palette.accent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    // Tooltip + Semantics announce the action and the current state so a
    // screen-reader user hears `Theme, dark, switch to light theme` instead of
    // a bare `Toggle theme`.
    final nextTheme = isDark ? 'light' : 'dark';
    return Container(
      decoration: BoxDecoration(
        color: palette.pillBg,
        borderRadius: BorderRadius.circular(CvRadii.pill),
        border: Border.all(color: palette.border),
      ),
      child: Semantics(
        toggled: isDark,
        label: 'Theme',
        value: isDark ? 'Dark' : 'Light',
        hint: 'Switch to $nextTheme theme',
        child: IconButton(
          onPressed: () => context.read<ThemeCubit>().toggle(),
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, anim) =>
                RotationTransition(turns: anim, child: FadeTransition(opacity: anim, child: child)),
            child: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              key: ValueKey(isDark),
              size: 18,
            ),
          ),
          color: palette.ink,
          tooltip: 'Switch to $nextTheme theme',
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          padding: const EdgeInsets.all(10),
        ),
      ),
    );
  }
}

class _DocxButton extends StatelessWidget {
  const _DocxButton({
    required this.onPressed,
    this.compact = false,
    this.label = 'DOCX',
  });
  final VoidCallback onPressed;
  final bool compact;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final onAccent = palette.onAccent;
    return Tooltip(
      message: 'Download CV as DOCX',
      child: Semantics(
        button: true,
        label: 'Download CV as DOCX',
        excludeSemantics: true,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: palette.accent,
            foregroundColor: onAccent,
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 14 : 18,
              vertical: 12,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.arrow_downward, size: 14),
              if (!compact && label.trim().isNotEmpty) ...[
                const SizedBox(width: 6),
                Text(
                  label.toUpperCase(),
                  style: CvText.mono(context, color: onAccent),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Phone-only hamburger that opens the section links in a bottom sheet.
class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.entries,
    required this.anchors,
    required this.heading,
  });
  final List<_NavEntry> entries;
  final SectionAnchors anchors;
  final String heading;

  Future<void> _open(BuildContext context) async {
    final palette = context.palette;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.bg2,
      barrierColor: palette.modalOverlay,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(CvRadii.lg)),
      ),
      builder: (sheet) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: palette.borderHi,
                    borderRadius: BorderRadius.circular(CvRadii.pill),
                  ),
                ),
                if (heading.trim().isNotEmpty)
                  Text(
                    heading,
                    style: CvText.mono(sheet, color: palette.inkFaint),
                  ),
                const SizedBox(height: 8),
                for (final e in entries)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      e.label,
                      style: CvText.sans(
                        sheet,
                        size: 22,
                        weight: FontWeight.w600,
                      ),
                    ),
                    trailing: Icon(
                      Icons.arrow_outward_rounded,
                      size: 18,
                      color: palette.accent,
                    ),
                    onTap: () {
                      Navigator.of(sheet).pop();
                      anchors.scrollTo(e.key);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.pillBg,
        borderRadius: BorderRadius.circular(CvRadii.pill),
        border: Border.all(color: palette.border),
      ),
      child: IconButton(
        onPressed: () => _open(context),
        icon: const Icon(Icons.menu_rounded, size: 18),
        color: palette.ink,
        tooltip: 'Open menu',
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        padding: const EdgeInsets.all(10),
      ),
    );
  }
}
