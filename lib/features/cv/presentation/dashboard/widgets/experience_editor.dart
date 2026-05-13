import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../../../core/widgets/confirm_dialog.dart';
import '../../../bloc/cv_cubit.dart';
import '../../../domain/cv_data.dart';
import 'editable_entry_card.dart';
import 'editor_header.dart';

/// `<div id="sec-experience">` (HTML 1775). CRUD + reorder + visibility for
/// the experience list.
class ExperienceEditor extends StatelessWidget {
  const ExperienceEditor({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return BlocBuilder<CvCubit, CvData>(
      buildWhen: (a, b) => a.experience != b.experience,
      builder: (context, state) {
        final cubit = context.read<CvCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EditorHeader(
              prefix: '',
              accentWord: 'Experience',
              subtitle: 'Drag to reorder.',
              trailing: FilledButton.icon(
                onPressed: () => cubit.addExperience(),
                icon: const Icon(Icons.add, size: 14),
                label: const Text('ADD'),
              ),
            ),
            const SizedBox(height: 16),
            if (state.experience.isEmpty)
              _Empty(palette: palette, label: 'No experience yet — tap Add to start.')
            else
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                itemCount: state.experience.length,
                onReorder: cubit.reorderExperience,
                itemBuilder: (context, i) {
                  final item = state.experience[i];
                  return _ExperienceCard(
                    key: ValueKey('exp-$i-${item.role}-${item.company}'),
                    index: i,
                    item: item,
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

class _ExperienceCard extends StatefulWidget {
  const _ExperienceCard({super.key, required this.index, required this.item});
  final int index;
  final ExperienceItem item;

  @override
  State<_ExperienceCard> createState() => _ExperienceCardState();
}

class _ExperienceCardState extends State<_ExperienceCard> {
  final _role = TextEditingController();
  final _company = TextEditingController();
  final _location = TextEditingController();
  final _startDate = TextEditingController();
  final _endDate = TextEditingController();
  final _bullets = TextEditingController();

  @override
  void initState() {
    super.initState();
    _seedFromItem();
  }

  @override
  void didUpdateWidget(_ExperienceCard old) {
    super.didUpdateWidget(old);
    if (old.item != widget.item) _seedFromItem();
  }

  void _seedFromItem() {
    void set(TextEditingController c, String v) {
      if (c.text != v) c.text = v;
    }

    set(_role, widget.item.role);
    set(_company, widget.item.company);
    set(_location, widget.item.location);
    set(_startDate, widget.item.startDate);
    set(_endDate, widget.item.endDate);
    final bulletsText = widget.item.bullets.join('\n');
    if (_bullets.text != bulletsText) _bullets.text = bulletsText;
  }

  @override
  void dispose() {
    for (final c in [_role, _company, _location, _startDate, _endDate, _bullets]) {
      c.dispose();
    }
    super.dispose();
  }

  void _update(ExperienceItem next) {
    context.read<CvCubit>().updateExperience(widget.index, next);
  }

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete experience?',
      message: '“${widget.item.role}” will be removed permanently.',
    );
    if (!ok || !mounted) return;
    context.read<CvCubit>().removeExperience(widget.index);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= Breakpoints.tablet;
    final summary = [
      if (widget.item.role.isNotEmpty) widget.item.role,
      if (widget.item.company.isNotEmpty) widget.item.company,
    ].join(' · ');

    return EditableEntryCard(
      index: widget.index,
      title: summary.isEmpty ? '(new entry)' : summary,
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
                SizedBox(width: half, child: LabeledField(label: 'Role', controller: _role, onChanged: (v) => _update(widget.item.copyWith(role: v)))),
                SizedBox(width: half, child: LabeledField(label: 'Company', controller: _company, onChanged: (v) => _update(widget.item.copyWith(company: v)))),
                SizedBox(width: half, child: LabeledField(label: 'Location', controller: _location, onChanged: (v) => _update(widget.item.copyWith(location: v)))),
                SizedBox(width: isWide ? (c.maxWidth - 32) / 4 : (c.maxWidth - 16) / 2, child: LabeledField(label: 'Start', controller: _startDate, onChanged: (v) => _update(widget.item.copyWith(startDate: v)))),
                SizedBox(width: isWide ? (c.maxWidth - 32) / 4 : (c.maxWidth - 16) / 2, child: LabeledField(label: 'End', controller: _endDate, onChanged: (v) => _update(widget.item.copyWith(endDate: v)))),
              ],
            );
          }),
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

class _Empty extends StatelessWidget {
  const _Empty({required this.palette, required this.label});
  final CvPalette palette;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(CvRadii.md),
        color: palette.pillBg,
        border: Border.all(color: palette.border),
      ),
      child: Text(label, style: CvText.mono(context, color: palette.inkFaint)),
    );
  }
}
