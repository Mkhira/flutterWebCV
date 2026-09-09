import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/design_tokens.dart';
import '../../../../core/widgets/scroll_reveal.dart';
import '../../../auth/bloc/auth_cubit.dart';
import '../../../auth/presentation/password_dialog.dart';
import '../../bloc/cv_cubit.dart';
import '../../docx/docx_share_helper.dart';
import 'section_anchors.dart';
import 'widgets/about_section.dart';
import 'widgets/archive_section.dart';
import 'widgets/cta_section.dart';
import 'widgets/edit_fab.dart';
import 'widgets/experience_section.dart';
import 'widgets/expertise_strip.dart';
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
  final _scroll = ScrollController();
  bool _showBackToTop = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _anchors.dispose();
    super.dispose();
  }

  void _onScroll() {
    _anchors.updateActive();
    final past = _scroll.offset > MediaQuery.sizeOf(context).height * 0.8;
    if (past != _showBackToTop) setState(() => _showBackToTop = past);
  }

  void _toTop() {
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
    );
  }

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
    // A restored Firebase session skips the dialog entirely.
    if (!context.read<AuthCubit>().state.unlocked) {
      final unlocked = await showPasswordDialog(context);
      if (!unlocked || !mounted) return;
    }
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
              PublicNav(
                cv: cv,
                anchors: _anchors,
                onDownloadDocx: _onDownloadDocx,
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: _scroll,
                  child: Column(
                    children: [
                      HeroSection(
                        cv: cv,
                        onViewProjects: () =>
                            _anchors.scrollTo(_anchors.projects),
                        onDownloadCv: _onDownloadDocx,
                      ),
                      ExpertiseStrip(cv: cv),
                      ScrollReveal(
                        child: AboutSection(cv: cv, anchorKey: _anchors.about),
                      ),
                      ScrollReveal(
                        child:
                            ExperienceSection(cv: cv, anchorKey: _anchors.work),
                      ),
                      ScrollReveal(
                        child: SkillsSection(cv: cv, anchorKey: _anchors.stack),
                      ),
                      ScrollReveal(
                        child: ProjectsSection(
                          cv: cv,
                          anchorKey: _anchors.projects,
                        ),
                      ),
                      ScrollReveal(child: ArchiveSection(cv: cv)),
                      ScrollReveal(
                        child: PublicationsSection(
                          cv: cv,
                          anchorKey: _anchors.publications,
                        ),
                      ),
                      ScrollReveal(child: CtaSection(cv: cv)),
                      PublicFooter(cv: cv, onBackToTop: _toTop),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            right: 0,
            bottom: 0,
            // SafeArea keeps the FABs clear of the iPhone home-indicator
            // gesture zone and any Android system-nav inset.
            child: SafeArea(
              minimum: EdgeInsets.zero,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedOpacity(
                    opacity: _showBackToTop ? 1 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: IgnorePointer(
                      ignoring: !_showBackToTop,
                      child: _BackToTop(onPressed: _toTop),
                    ),
                  ),
                  EditFab(onPressed: _onEdit),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackToTop extends StatelessWidget {
  const _BackToTop({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Tooltip(
        message: 'Back to top',
        child: Container(
          decoration: BoxDecoration(
            color: palette.glassHi,
            shape: BoxShape.circle,
            border: Border.all(color: palette.borderHi),
          ),
          child: IconButton(
            onPressed: onPressed,
            icon: const Icon(Icons.arrow_upward_rounded, size: 18),
            color: palette.ink,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          ),
        ),
      ),
    );
  }
}
