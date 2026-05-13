import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/widgets/confirm_dialog.dart';
import '../../../bloc/cv_cubit.dart';
import '../../../domain/cv_data.dart';
import 'editable_entry_card.dart';
import 'editor_header.dart';

/// `<div id="sec-skills">` (HTML 1783). Skill groups: category + comma-separated
/// items + visibility.
class SkillsEditor extends StatelessWidget {
  const SkillsEditor({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CvCubit, CvData>(
      buildWhen: (a, b) => a.skills != b.skills,
      builder: (context, state) {
        final cubit = context.read<CvCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EditorHeader(
              prefix: '',
              accentWord: 'Stack',
              subtitle: 'Group by category. Comma-separate items.',
              trailing: FilledButton.icon(
                onPressed: () => cubit.addSkillGroup(),
                icon: const Icon(Icons.add, size: 14),
                label: const Text('ADD'),
              ),
            ),
            const SizedBox(height: 16),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: state.skills.length,
              onReorder: cubit.reorderSkillGroup,
              itemBuilder: (context, i) {
                final group = state.skills[i];
                return _SkillsCard(
                  key: ValueKey('skill-$i-${group.category}'),
                  index: i,
                  group: group,
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _SkillsCard extends StatefulWidget {
  const _SkillsCard({super.key, required this.index, required this.group});
  final int index;
  final SkillGroup group;

  @override
  State<_SkillsCard> createState() => _SkillsCardState();
}

class _SkillsCardState extends State<_SkillsCard> {
  final _category = TextEditingController();
  final _items = TextEditingController();

  @override
  void initState() {
    super.initState();
    _seed();
  }

  @override
  void didUpdateWidget(_SkillsCard old) {
    super.didUpdateWidget(old);
    if (old.group != widget.group) _seed();
  }

  void _seed() {
    if (_category.text != widget.group.category) _category.text = widget.group.category;
    final joined = widget.group.items.join(', ');
    if (_items.text != joined) _items.text = joined;
  }

  @override
  void dispose() {
    _category.dispose();
    _items.dispose();
    super.dispose();
  }

  void _update(SkillGroup g) {
    context.read<CvCubit>().updateSkillGroup(widget.index, g);
  }

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete skill group?',
      message: '“${widget.group.category}” will be removed permanently.',
    );
    if (!ok || !mounted) return;
    context.read<CvCubit>().removeSkillGroup(widget.index);
  }

  @override
  Widget build(BuildContext context) {
    return EditableEntryCard(
      index: widget.index,
      title: widget.group.category.isEmpty ? '(new group)' : '${widget.group.category} · ${widget.group.items.length}',
      visible: widget.group.visible,
      onVisibilityChanged: (v) => _update(widget.group.copyWith(visible: v)),
      onDelete: _delete,
      reorderHandleIndex: widget.index,
      child: Column(
        children: [
          LabeledField(
            label: 'Category',
            controller: _category,
            onChanged: (v) => _update(widget.group.copyWith(category: v)),
          ),
          const SizedBox(height: 12),
          LabeledField(
            label: 'Items (comma-separated)',
            controller: _items,
            onChanged: (v) {
              final items = v.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
              _update(widget.group.copyWith(items: items));
            },
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}
