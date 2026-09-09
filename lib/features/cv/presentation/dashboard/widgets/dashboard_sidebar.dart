import 'package:flutter/material.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../dashboard_section.dart';

/// Left rail on desktop: matches `<aside class="dash-sidebar">` (HTML 1735).
class DashboardSidebar extends StatelessWidget {
  const DashboardSidebar({
    super.key,
    required this.active,
    required this.onSelect,
    required this.onExit,
  });

  final DashboardSection active;
  final ValueChanged<DashboardSection> onSelect;
  final VoidCallback onExit;

  static IconData iconFor(DashboardSection s) {
    switch (s) {
      case DashboardSection.personal:
        return Icons.person_outline;
      case DashboardSection.summary:
        return Icons.description_outlined;
      case DashboardSection.siteCopy:
        return Icons.text_fields_outlined;
      case DashboardSection.experience:
        return Icons.work_outline;
      case DashboardSection.skills:
        return Icons.layers_outlined;
      case DashboardSection.projects:
        return Icons.folder_outlined;
      case DashboardSection.education:
        return Icons.school_outlined;
      case DashboardSection.languages:
        return Icons.translate_outlined;
      case DashboardSection.publications:
        return Icons.menu_book_outlined;
      case DashboardSection.settings:
        return Icons.settings_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: 240,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: palette.bg2,
        border: Border(right: BorderSide(color: palette.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text.rich(
              TextSpan(children: [
                TextSpan(
                  text: 'Studio',
                  style: CvText.display(context, size: 26, color: palette.ink),
                ),
                TextSpan(
                  text: '\nCV Editor',
                  style: CvText.mono(context, color: palette.inkFaint),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 32),
          for (final s in DashboardSection.values)
            _SidebarTab(
              section: s,
              active: s == active,
              onTap: () => onSelect(s),
            ),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: onExit,
            icon: const Icon(Icons.arrow_back, size: 14),
            label: Text('Back to site', style: CvText.mono(context)),
          ),
        ],
      ),
    );
  }
}

class _SidebarTab extends StatelessWidget {
  const _SidebarTab({
    required this.section,
    required this.active,
    required this.onTap,
  });

  final DashboardSection section;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(CvRadii.md),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: active ? palette.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(CvRadii.md),
        ),
        child: Row(
          children: [
            Icon(
              DashboardSidebar.iconFor(section),
              size: 16,
              color: active ? palette.accent : palette.inkDim,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                section.label,
                overflow: TextOverflow.ellipsis,
                style: CvText.sans(
                  context,
                  size: 14,
                  weight: active ? FontWeight.w600 : FontWeight.w400,
                  color: active ? palette.ink : palette.inkDim,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal scrolling tab strip used at the top of the dashboard on mobile.
class DashboardTabStrip extends StatelessWidget {
  const DashboardTabStrip({
    super.key,
    required this.active,
    required this.onSelect,
  });

  final DashboardSection active;
  final ValueChanged<DashboardSection> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.bg2,
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            for (final s in DashboardSection.values) ...[
              ChoiceChip(
                selected: s == active,
                onSelected: (_) => onSelect(s),
                label: Text(s.label),
                labelStyle: CvText.mono(
                  context,
                  color: s == active ? palette.accent : palette.inkDim,
                ),
                selectedColor: palette.accentSoft,
                backgroundColor: palette.pillBg,
                shape: StadiumBorder(side: BorderSide(color: palette.border)),
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }
}
