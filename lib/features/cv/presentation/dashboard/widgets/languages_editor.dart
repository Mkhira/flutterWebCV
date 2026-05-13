import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../core/widgets/confirm_dialog.dart';
import '../../../bloc/cv_cubit.dart';
import '../../../domain/cv_data.dart';
import 'editable_entry_card.dart';
import 'editor_header.dart';

/// `<div id="sec-languages">` (HTML 1807).
class LanguagesEditor extends StatelessWidget {
  const LanguagesEditor({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CvCubit, CvData>(
      buildWhen: (a, b) => a.languages != b.languages,
      builder: (context, state) {
        final cubit = context.read<CvCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EditorHeader(
              prefix: '',
              accentWord: 'Languages',
              subtitle: 'Spoken / written.',
              trailing: FilledButton.icon(
                onPressed: () => cubit.addLanguage(),
                icon: const Icon(Icons.add, size: 14),
                label: const Text('ADD'),
              ),
            ),
            const SizedBox(height: 16),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: state.languages.length,
              onReorder: cubit.reorderLanguage,
              itemBuilder: (context, i) {
                final l = state.languages[i];
                return _LanguageCard(
                  key: ValueKey('lang-$i-${l.name}'),
                  index: i,
                  item: l,
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _LanguageCard extends StatefulWidget {
  const _LanguageCard({super.key, required this.index, required this.item});
  final int index;
  final LanguageItem item;

  @override
  State<_LanguageCard> createState() => _LanguageCardState();
}

class _LanguageCardState extends State<_LanguageCard> {
  final _name = TextEditingController();
  final _level = TextEditingController();

  @override
  void initState() {
    super.initState();
    _seed();
  }

  @override
  void didUpdateWidget(_LanguageCard old) {
    super.didUpdateWidget(old);
    if (old.item != widget.item) _seed();
  }

  void _seed() {
    if (_name.text != widget.item.name) _name.text = widget.item.name;
    if (_level.text != widget.item.level) _level.text = widget.item.level;
  }

  @override
  void dispose() {
    _name.dispose();
    _level.dispose();
    super.dispose();
  }

  void _update(LanguageItem l) {
    context.read<CvCubit>().updateLanguage(widget.index, l);
  }

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete language?',
      message: '“${widget.item.name}” will be removed permanently.',
    );
    if (!ok || !mounted) return;
    context.read<CvCubit>().removeLanguage(widget.index);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= Breakpoints.tablet;
    return EditableEntryCard(
      index: widget.index,
      title: widget.item.name.isEmpty ? '(new language)' : '${widget.item.name} · ${widget.item.level}',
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
            SizedBox(width: half, child: LabeledField(label: 'Name', controller: _name, onChanged: (v) => _update(widget.item.copyWith(name: v)))),
            SizedBox(width: half, child: LabeledField(label: 'Level', controller: _level, onChanged: (v) => _update(widget.item.copyWith(level: v)))),
          ],
        );
      }),
    );
  }
}
