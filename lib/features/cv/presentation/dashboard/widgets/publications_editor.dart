import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../core/widgets/confirm_dialog.dart';
import '../../../bloc/cv_cubit.dart';
import '../../../domain/cv_data.dart';
import 'editable_entry_card.dart';
import 'editor_header.dart';

/// Editor for the "Publications & Talks" section.
class PublicationsEditor extends StatelessWidget {
  const PublicationsEditor({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CvCubit, CvData>(
      buildWhen: (a, b) => a.publications != b.publications,
      builder: (context, state) {
        final cubit = context.read<CvCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EditorHeader(
              prefix: 'Publications &',
              accentWord: 'talks',
              subtitle: 'Articles, talks, and other writing.',
              trailing: FilledButton.icon(
                onPressed: () => cubit.addPublication(),
                icon: const Icon(Icons.add, size: 14),
                label: const Text('ADD'),
              ),
            ),
            const SizedBox(height: 16),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: state.publications.length,
              onReorder: cubit.reorderPublication,
              itemBuilder: (context, i) {
                final p = state.publications[i];
                return _PublicationCard(
                  key: ValueKey('pub-$i-${p.title}'),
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

class _PublicationCard extends StatefulWidget {
  const _PublicationCard({super.key, required this.index, required this.item});
  final int index;
  final PublicationItem item;

  @override
  State<_PublicationCard> createState() => _PublicationCardState();
}

class _PublicationCardState extends State<_PublicationCard> {
  final _title = TextEditingController();
  final _kind = TextEditingController();
  final _description = TextEditingController();
  final _link = TextEditingController();

  @override
  void initState() {
    super.initState();
    _seed();
  }

  @override
  void didUpdateWidget(_PublicationCard old) {
    super.didUpdateWidget(old);
    if (old.item != widget.item) _seed();
  }

  void _seed() {
    if (_title.text != widget.item.title) _title.text = widget.item.title;
    if (_kind.text != widget.item.kind) _kind.text = widget.item.kind;
    if (_description.text != widget.item.description) {
      _description.text = widget.item.description;
    }
    if (_link.text != widget.item.link) _link.text = widget.item.link;
  }

  @override
  void dispose() {
    _title.dispose();
    _kind.dispose();
    _description.dispose();
    _link.dispose();
    super.dispose();
  }

  void _update(PublicationItem p) {
    context.read<CvCubit>().updatePublication(widget.index, p);
  }

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete publication?',
      message: '“${widget.item.title}” will be removed permanently.',
    );
    if (!ok || !mounted) return;
    context.read<CvCubit>().removePublication(widget.index);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= Breakpoints.tablet;
    final summary = widget.item.title.isEmpty
        ? '(new publication)'
        : (widget.item.kind.isEmpty
            ? widget.item.title
            : '${widget.item.kind} · ${widget.item.title}');
    return EditableEntryCard(
      index: widget.index,
      title: summary,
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
            SizedBox(
              width: half,
              child: LabeledField(
                label: 'Title',
                controller: _title,
                onChanged: (v) => _update(widget.item.copyWith(title: v)),
              ),
            ),
            SizedBox(
              width: half,
              child: LabeledField(
                label: 'Kind',
                hint: 'Talk · Article · Podcast',
                controller: _kind,
                onChanged: (v) => _update(widget.item.copyWith(kind: v)),
              ),
            ),
            SizedBox(
              width: c.maxWidth,
              child: LabeledField(
                label: 'Description',
                controller: _description,
                maxLines: 4,
                onChanged: (v) =>
                    _update(widget.item.copyWith(description: v)),
              ),
            ),
            SizedBox(
              width: c.maxWidth,
              child: LabeledField(
                label: 'Link',
                hint: 'https://…',
                controller: _link,
                onChanged: (v) => _update(widget.item.copyWith(link: v)),
              ),
            ),
          ],
        );
      }),
    );
  }
}
