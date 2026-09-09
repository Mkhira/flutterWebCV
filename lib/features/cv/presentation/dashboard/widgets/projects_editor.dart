import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../core/widgets/confirm_dialog.dart';
import '../../../bloc/cv_cubit.dart';
import '../../../domain/cv_data.dart';
import 'editable_entry_card.dart';
import 'editor_header.dart';

/// `<div id="sec-projects">` (HTML 1791).
class ProjectsEditor extends StatelessWidget {
  const ProjectsEditor({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CvCubit, CvData>(
      buildWhen: (a, b) => a.projects != b.projects,
      builder: (context, state) {
        final cubit = context.read<CvCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EditorHeader(
              prefix: '',
              accentWord: 'Projects',
              subtitle: 'One bullet per line.',
              trailing: FilledButton.icon(
                onPressed: () => cubit.addProject(),
                icon: const Icon(Icons.add, size: 14),
                label: const Text('ADD'),
              ),
            ),
            const SizedBox(height: 16),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: state.projects.length,
              onReorderItem: cubit.reorderProject,
              itemBuilder: (context, i) {
                final p = state.projects[i];
                return _ProjectCard(
                  key: ValueKey('proj-$i'),
                  index: i,
                  item: p,
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _ProjectCard extends StatefulWidget {
  const _ProjectCard({super.key, required this.index, required this.item});
  final int index;
  final ProjectItem item;

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  final _name = TextEditingController();
  final _role = TextEditingController();
  final _tagline = TextEditingController();
  final _link = TextEditingController();
  final _repo = TextEditingController();
  final _ios = TextEditingController();
  final _android = TextEditingController();
  final _bullets = TextEditingController();
  final _stack = TextEditingController();

  @override
  void initState() {
    super.initState();
    _seed();
  }

  @override
  void didUpdateWidget(_ProjectCard old) {
    super.didUpdateWidget(old);
    if (old.item != widget.item) _seed();
  }

  void _seed() {
    void set(TextEditingController c, String v) {
      if (c.text != v) c.text = v;
    }

    set(_name, widget.item.name);
    set(_role, widget.item.role);
    set(_tagline, widget.item.tagline);
    set(_link, widget.item.linkUrl);
    set(_repo, widget.item.repoUrl);
    set(_ios, widget.item.iosUrl);
    set(_android, widget.item.androidUrl);
    final joined = widget.item.bullets.join('\n');
    if (_bullets.text != joined) _bullets.text = joined;
    final stack = widget.item.stack.join(', ');
    if (_stack.text != stack) _stack.text = stack;
  }

  @override
  void dispose() {
    for (final c in [_name, _role, _tagline, _link, _repo, _ios, _android, _bullets, _stack]) {
      c.dispose();
    }
    super.dispose();
  }

  void _update(ProjectItem next) {
    context.read<CvCubit>().updateProject(widget.index, next);
  }

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete project?',
      message: '“${widget.item.name}” will be removed permanently.',
    );
    if (!ok || !mounted) return;
    context.read<CvCubit>().removeProject(widget.index);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= Breakpoints.tablet;
    return EditableEntryCard(
      index: widget.index,
      title: widget.item.name.isEmpty ? '(new project)' : widget.item.name,
      visible: widget.item.visible,
      onVisibilityChanged: (v) => _update(widget.item.copyWith(visible: v)),
      onDelete: _delete,
      reorderHandleIndex: widget.index,
      child: Column(
        children: [
          LayoutBuilder(builder: (context, c) {
            final half = isWide ? (c.maxWidth - 16) / 2 : c.maxWidth;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                SizedBox(width: half, child: LabeledField(label: 'Name', controller: _name, onChanged: (v) => _update(widget.item.copyWith(name: v)))),
                SizedBox(width: half, child: LabeledField(label: 'Role / subtitle', controller: _role, onChanged: (v) => _update(widget.item.copyWith(role: v)))),
                SizedBox(width: half, child: LabeledField(label: 'Tagline', controller: _tagline, onChanged: (v) => _update(widget.item.copyWith(tagline: v)))),
                SizedBox(width: half, child: LabeledField(label: 'Web URL (pub.dev, site)', controller: _link, onChanged: (v) => _update(widget.item.copyWith(linkUrl: v)))),
                SizedBox(width: half, child: LabeledField(label: 'Repo URL (GitHub)', controller: _repo, onChanged: (v) => _update(widget.item.copyWith(repoUrl: v)))),
                SizedBox(width: half, child: LabeledField(label: 'iOS URL', controller: _ios, onChanged: (v) => _update(widget.item.copyWith(iosUrl: v)))),
                SizedBox(width: half, child: LabeledField(label: 'Android URL', controller: _android, onChanged: (v) => _update(widget.item.copyWith(androidUrl: v)))),
              ],
            );
          }),
          const SizedBox(height: 16),
          LabeledField(
            label: 'Tech stack (comma-separated)',
            controller: _stack,
            hint: 'Flutter, BLoC, Hive',
            maxLines: 2,
            onChanged: (v) {
              final stack = v.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
              _update(widget.item.copyWith(stack: stack));
            },
          ),
          const SizedBox(height: 16),
          LabeledField(
            label: 'Bullets (one per line)',
            controller: _bullets,
            maxLines: 6,
            onChanged: (v) {
              final bullets = v.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
              _update(widget.item.copyWith(bullets: bullets));
            },
          ),
        ],
      ),
    );
  }
}
