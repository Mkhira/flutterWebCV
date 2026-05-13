import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../core/widgets/confirm_dialog.dart';
import '../../../bloc/cv_cubit.dart';
import '../../../domain/cv_data.dart';
import 'editable_entry_card.dart';
import 'editor_header.dart';

/// `<div id="sec-education">` (HTML 1799).
class EducationEditor extends StatelessWidget {
  const EducationEditor({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CvCubit, CvData>(
      buildWhen: (a, b) => a.education != b.education,
      builder: (context, state) {
        final cubit = context.read<CvCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EditorHeader(
              prefix: '',
              accentWord: 'Education',
              subtitle: 'Degrees and dates.',
              trailing: FilledButton.icon(
                onPressed: () => cubit.addEducation(),
                icon: const Icon(Icons.add, size: 14),
                label: const Text('ADD'),
              ),
            ),
            const SizedBox(height: 16),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: state.education.length,
              onReorder: cubit.reorderEducation,
              itemBuilder: (context, i) {
                final e = state.education[i];
                return _EducationCard(
                  key: ValueKey('edu-$i-${e.degree}'),
                  index: i,
                  item: e,
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _EducationCard extends StatefulWidget {
  const _EducationCard({super.key, required this.index, required this.item});
  final int index;
  final EducationItem item;

  @override
  State<_EducationCard> createState() => _EducationCardState();
}

class _EducationCardState extends State<_EducationCard> {
  final _degree = TextEditingController();
  final _school = TextEditingController();
  final _startDate = TextEditingController();
  final _endDate = TextEditingController();

  @override
  void initState() {
    super.initState();
    _seed();
  }

  @override
  void didUpdateWidget(_EducationCard old) {
    super.didUpdateWidget(old);
    if (old.item != widget.item) _seed();
  }

  void _seed() {
    void set(TextEditingController c, String v) {
      if (c.text != v) c.text = v;
    }

    set(_degree, widget.item.degree);
    set(_school, widget.item.school);
    set(_startDate, widget.item.startDate);
    set(_endDate, widget.item.endDate);
  }

  @override
  void dispose() {
    for (final c in [_degree, _school, _startDate, _endDate]) {
      c.dispose();
    }
    super.dispose();
  }

  void _update(EducationItem e) {
    context.read<CvCubit>().updateEducation(widget.index, e);
  }

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete entry?',
      message: '“${widget.item.degree}” will be removed permanently.',
    );
    if (!ok || !mounted) return;
    context.read<CvCubit>().removeEducation(widget.index);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= Breakpoints.tablet;
    return EditableEntryCard(
      index: widget.index,
      title: widget.item.degree.isEmpty ? '(new entry)' : '${widget.item.degree} · ${widget.item.school}',
      visible: widget.item.visible,
      onVisibilityChanged: (v) => _update(widget.item.copyWith(visible: v)),
      onDelete: _delete,
      reorderHandleIndex: widget.index,
      child: LayoutBuilder(builder: (context, c) {
        final half = isWide ? (c.maxWidth - 16) / 2 : c.maxWidth;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(width: half, child: LabeledField(label: 'Degree', controller: _degree, onChanged: (v) => _update(widget.item.copyWith(degree: v)))),
            SizedBox(width: half, child: LabeledField(label: 'School', controller: _school, onChanged: (v) => _update(widget.item.copyWith(school: v)))),
            SizedBox(width: half, child: LabeledField(label: 'Start', controller: _startDate, onChanged: (v) => _update(widget.item.copyWith(startDate: v)))),
            SizedBox(width: half, child: LabeledField(label: 'End', controller: _endDate, onChanged: (v) => _update(widget.item.copyWith(endDate: v)))),
          ],
        );
      }),
    );
  }
}
