import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/design_tokens.dart';
import '../../bloc/cv_cubit.dart';
import 'dashboard_section.dart';
import 'widgets/dashboard_sidebar.dart';
import 'widgets/sync_status_badge.dart';
import 'widgets/education_editor.dart';
import 'widgets/experience_editor.dart';
import 'widgets/languages_editor.dart';
import 'widgets/personal_editor.dart';
import 'widgets/profile_editor.dart';
import 'widgets/projects_editor.dart';
import 'widgets/publications_editor.dart';
import 'widgets/settings_editor.dart';
import 'widgets/site_copy_editor.dart';
import 'widgets/skills_editor.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DashboardSection _active = DashboardSection.personal;

  Future<void> _exit() async {
    // Push any debounced edit to the cloud before leaving the editor.
    final cv = context.read<CvCubit>();
    final router = GoRouter.of(context);
    await cv.flush();
    router.go('/');
  }

  Widget _editor() {
    switch (_active) {
      case DashboardSection.personal:
        return const PersonalEditor();
      case DashboardSection.summary:
        return const ProfileEditor();
      case DashboardSection.siteCopy:
        return const SiteCopyEditor();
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Align(
              alignment: Alignment.centerRight,
              child: SyncStatusBadge(),
            ),
            const SizedBox(height: 12),
            _editor(),
          ],
        ),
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
              onExit: _exit,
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
          onPressed: _exit,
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
