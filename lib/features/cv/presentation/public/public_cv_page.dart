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
import 'widgets/marquee_strip.dart';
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
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('DOCX export failed: $e')),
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
                      const MarqueeStrip(),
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
            child: EditFab(onPressed: _onEdit),
          ),
        ],
      ),
    );
  }
}
