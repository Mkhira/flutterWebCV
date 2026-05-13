import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/cv_cubit.dart';
import '../../../domain/cv_data.dart';
import 'editable_entry_card.dart';
import 'editor_header.dart';

/// `<div id="sec-summary">` (HTML 1769). The HTML only edits `summary`, but
/// per the plan we also expose `quote` since the public About section reads it.
class ProfileEditor extends StatefulWidget {
  const ProfileEditor({super.key});

  @override
  State<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<ProfileEditor> {
  final _summary = TextEditingController();
  final _quote = TextEditingController();

  void _sync(CvData state) {
    if (_summary.text != state.summary) _summary.text = state.summary;
    if (_quote.text != state.quote) _quote.text = state.quote;
  }

  @override
  void dispose() {
    _summary.dispose();
    _quote.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CvCubit, CvData>(
      listenWhen: (a, b) => a.summary != b.summary || a.quote != b.quote,
      listener: (_, s) => _sync(s),
      buildWhen: (a, b) => a.summary != b.summary || a.quote != b.quote,
      builder: (context, state) {
        if (_summary.text.isEmpty && state.summary.isNotEmpty) _sync(state);
        final cubit = context.read<CvCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const EditorHeader(
              prefix: 'Profile',
              accentWord: 'brief',
              subtitle: 'A short essay shown on the about section.',
            ),
            const SizedBox(height: 24),
            LabeledField(
              label: 'Summary',
              controller: _summary,
              onChanged: cubit.updateSummary,
              maxLines: 8,
            ),
            const SizedBox(height: 20),
            LabeledField(
              label: 'Pull quote',
              controller: _quote,
              onChanged: cubit.updateQuote,
              maxLines: 3,
              hint: "I build mobile apps the way they're supposed to feel.",
            ),
          ],
        );
      },
    );
  }
}
