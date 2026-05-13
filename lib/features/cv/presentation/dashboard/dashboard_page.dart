import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/design_tokens.dart';
import 'dashboard_section.dart';
import 'widgets/dashboard_sidebar.dart';
import 'widgets/education_editor.dart';
import 'widgets/experience_editor.dart';
import 'widgets/languages_editor.dart';
import 'widgets/personal_editor.dart';
import 'widgets/profile_editor.dart';
import 'widgets/projects_editor.dart';
import 'widgets/publications_editor.dart';
import 'widgets/settings_editor.dart';
import 'widgets/skills_editor.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DashboardSection _active = DashboardSection.personal;

  Widget _editor() {
    switch (_active) {
      case DashboardSection.personal:
        return const PersonalEditor();
      case DashboardSection.summary:
        return const ProfileEditor();
      case DashboardSection.experience:
        return const ExperienceEditor();
      case DashboardSection.skills:
        return const SkillsEditor();
      case DashboardSection.projects:
        return const ProjectsEditor();
      case DashboardSection.education:
        return const EducationEditor();
      case DashboardSection.languages:
        return const LanguagesEditor();
      case DashboardSection.publications:
        return const PublicationsEditor();
      case DashboardSection.settings:
        return const SettingsEditor();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isWide = MediaQuery.sizeOf(context).width >= Breakpoints.tablet;

    final main = SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 48 : 20,
        vertical: 32,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 880),
        child: _editor(),
      ),
    );

    if (isWide) {
      return Scaffold(
        backgroundColor: palette.bg,
        body: Row(
          children: [
            DashboardSidebar(
              active: _active,
              onSelect: (s) => setState(() => _active = s),
              onExit: () => context.go('/'),
            ),
            Expanded(child: main),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: palette.bg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 18),
          onPressed: () => context.go('/'),
          tooltip: 'Back to site',
        ),
        title: Text(_active.label),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: DashboardTabStrip(
            active: _active,
            onSelect: (s) => setState(() => _active = s),
          ),
        ),
      ),
      body: main,
    );
  }
}
