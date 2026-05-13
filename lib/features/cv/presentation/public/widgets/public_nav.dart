import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../../theme/bloc/theme_cubit.dart';
import '../section_anchors.dart';

/// Fixed top navigation that mirrors `<nav class="nav">` (HTML line 1581):
/// MK monogram · About/Work/Stack/Projects links · theme toggle · DOCX button.
class PublicNav extends StatelessWidget {
  const PublicNav({
    super.key,
    required this.anchors,
    required this.onDownloadDocx,
  });

  final SectionAnchors anchors;
  final VoidCallback onDownloadDocx;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < Breakpoints.mobile;
    final isCompact = width < Breakpoints.tablet;

    return Container(
      decoration: BoxDecoration(
        color: palette.navBg,
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 32,
        vertical: 14,
      ),
      child: Row(
        children: [
          _NavMark(palette: palette),
          const Spacer(),
          if (!isMobile) ...[
            _NavLink(label: 'About', onTap: () => anchors.scrollTo(anchors.about)),
            _NavLink(label: 'Work', onTap: () => anchors.scrollTo(anchors.work)),
            if (!isCompact)
              _NavLink(label: 'Stack', onTap: () => anchors.scrollTo(anchors.stack)),
            _NavLink(label: 'Projects', onTap: () => anchors.scrollTo(anchors.projects)),
            const SizedBox(width: 16),
          ],
          _ThemeToggle(),
          const SizedBox(width: 12),
          _DocxButton(onPressed: onDownloadDocx),
        ],
      ),
    );
  }
}

class _NavMark extends StatelessWidget {
  const _NavMark({required this.palette});
  final CvPalette palette;

  @override
  Widget build(BuildContext context) {
    return Text(
      'MK',
      style: CvText.mono(context, size: 13, weight: FontWeight.w600, color: palette.ink),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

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
            foregroundColor: palette.inkDim,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            minimumSize: const Size(44, 44),
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
          child: Text(label, style: CvText.mono(context, color: palette.inkDim)),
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
          icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, size: 18),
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
  const _DocxButton({required this.onPressed});
  final VoidCallback onPressed;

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
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.arrow_downward, size: 14),
              const SizedBox(width: 6),
              Text('DOCX', style: CvText.mono(context, color: onAccent)),
            ],
          ),
        ),
      ),
    );
  }
}
