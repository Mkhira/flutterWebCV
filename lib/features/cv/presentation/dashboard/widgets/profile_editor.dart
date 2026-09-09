import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/cv_cubit.dart';
import '../../../domain/cv_data.dart';
import 'editable_entry_card.dart';
import 'editor_header.dart';

/// `<div id="sec-summary">` (HTML 1769). The HTML only edits `summary`, but
/// per the plan we also expose `quote` (read by the public About section) and
/// the core-expertise headline list (read by the ticker under the hero and
/// the DOCX export).
class ProfileEditor extends StatefulWidget {
  const ProfileEditor({super.key});

  @override
  State<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<ProfileEditor> {
  final _summary = TextEditingController();
  final _quote = TextEditingController();
  final _expertise = TextEditingController();

  static String _joinExpertise(List<String> items) => items.join('\n');

  static List<String> _splitExpertise(String raw) =>
      raw.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  void _sync(CvData state) {
    if (_summary.text != state.summary) _summary.text = state.summary;
    if (_quote.text != state.quote) _quote.text = state.quote;
    // Only overwrite the expertise box when its parsed value differs, so a
    // trailing newline the user is mid-typing isn't snapped away.
    final parsed = _splitExpertise(_expertise.text);
    if (!_sameList(parsed, state.expertise)) {
      _expertise.text = _joinExpertise(state.expertise);
    }
  }

  static bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static bool _changed(CvData a, CvData b) =>
      a.summary != b.summary ||
      a.quote != b.quote ||
      !_sameList(a.expertise, b.expertise);

  @override
  void dispose() {
    _summary.dispose();
    _quote.dispose();
    _expertise.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CvCubit, CvData>(
      listenWhen: _changed,
      listener: (_, s) => _sync(s),
      buildWhen: _changed,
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
            const SizedBox(height: 20),
            LabeledField(
              label: 'Core expertise (one per line)',
              controller: _expertise,
              onChanged: (raw) =>
                  cubit.updateExpertise(_splitExpertise(raw)),
              maxLines: 6,
              hint: 'Flutter & Dart\nOffline-First & Data Synchronization',
            ),
          ],
        );
      },
    );
  }
}
