import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/design_tokens.dart';
import '../../../auth/presentation/password_dialog.dart';
import '../../bloc/cv_cubit.dart';
import '../../docx/docx_share_helper.dart';
import 'section_anchors.dart';
import 'widgets/about_section.dart';
import 'widgets/archive_section.dart';
import 'widgets/cta_section.dart';
import 'widgets/edit_fab.dart';
import 'widgets/experience_section.dart';
import 'widgets/hero_section.dart';
import 'widgets/mesh_background.dart';
import 'widgets/projects_section.dart';
import 'widgets/public_footer.dart';
import 'widgets/public_nav.dart';
import 'widgets/publications_section.dart';
import 'widgets/skills_section.dart';

class PublicCvPage extends StatefulWidget {
  const PublicCvPage({super.key});

  @override
  State<PublicCvPage> createState() => _PublicCvPageState();
}

class _PublicCvPageState extends State<PublicCvPage> {
  final _anchors = SectionAnchors();

  Future<void> _onDownloadDocx() async {
    final cv = context.read<CvCubit>().state;
    try {
      await shareCvDocx(cv);
    } catch (e, stack) {
      // Surface a clean, actionable message to the user; keep the raw exception
      // in the debug log so we can still triage failures from a bug report.
      debugPrint('DOCX export failed: $e\n$stack');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Couldn't generate the DOCX. Try again, or export JSON from the dashboard.",
          ),
        ),
      );
    }
  }

  Future<void> _onEdit() async {
    final unlocked = await showPasswordDialog(context);
    if (!unlocked || !mounted) return;
    context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final cv = context.watch<CvCubit>().state;

    return Scaffold(
      backgroundColor: palette.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: MeshBackground()),
          Column(
            children: [
              PublicNav(anchors: _anchors, onDownloadDocx: _onDownloadDocx),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      HeroSection(
                        cv: cv,
                        onViewProjects: () =>
                            _anchors.scrollTo(_anchors.projects),
                      ),
                      AboutSection(cv: cv, anchorKey: _anchors.about),
                      ExperienceSection(cv: cv, anchorKey: _anchors.work),
                      SkillsSection(cv: cv, anchorKey: _anchors.stack),
                      ProjectsSection(cv: cv, anchorKey: _anchors.projects),
                      ArchiveSection(cv: cv),
                      PublicationsSection(
                        cv: cv,
                        anchorKey: _anchors.publications,
                      ),
                      CtaSection(cv: cv),
                      PublicFooter(cv: cv),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            right: 0,
            bottom: 0,
            // SafeArea keeps the FAB clear of the iPhone home-indicator gesture
            // zone and any Android system-nav inset. `minimum` enforces the
            // existing 20 px inset from EditFab's own padding when the device
            // reports no safe-area inset (web / desktop).
            child: SafeArea(
              minimum: EdgeInsets.zero,
              child: EditFab(onPressed: _onEdit),
            ),
          ),
        ],
      ),
    );
  }
}
