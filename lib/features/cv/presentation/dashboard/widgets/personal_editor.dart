import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/design_tokens.dart';
import '../../../bloc/cv_cubit.dart';
import '../../../domain/cv_data.dart';
import 'editable_entry_card.dart';
import 'editor_header.dart';

/// `<div id="sec-personal">` (HTML 1754). Eight text fields for the
/// PersonalInfo block.
class PersonalEditor extends StatefulWidget {
  const PersonalEditor({super.key});

  @override
  State<PersonalEditor> createState() => _PersonalEditorState();
}

class _PersonalEditorState extends State<PersonalEditor> {
  late final _controllers = <String, TextEditingController>{
    'fullName': TextEditingController(),
    'title': TextEditingController(),
    'location': TextEditingController(),
    'phone': TextEditingController(),
    'email': TextEditingController(),
    'linkedin': TextEditingController(),
    'github': TextEditingController(),
    'portfolio': TextEditingController(),
  };

  void _sync(PersonalInfo p) {
    void set(String k, String v) {
      final c = _controllers[k]!;
      if (c.text != v) c.text = v;
    }

    set('fullName', p.fullName);
    set('title', p.title);
    set('location', p.location);
    set('phone', p.phone);
    set('email', p.email);
    set('linkedin', p.linkedin);
    set('github', p.github);
    set('portfolio', p.portfolio);
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _emit(String key, String value) {
    final cubit = context.read<CvCubit>();
    final p = cubit.state.personal;
    switch (key) {
      case 'fullName':
        cubit.updatePersonal(p.copyWith(fullName: value));
      case 'title':
        cubit.updatePersonal(p.copyWith(title: value));
      case 'location':
        cubit.updatePersonal(p.copyWith(location: value));
      case 'phone':
        cubit.updatePersonal(p.copyWith(phone: value));
      case 'email':
        cubit.updatePersonal(p.copyWith(email: value));
      case 'linkedin':
        cubit.updatePersonal(p.copyWith(linkedin: value));
      case 'github':
        cubit.updatePersonal(p.copyWith(github: value));
      case 'portfolio':
        cubit.updatePersonal(p.copyWith(portfolio: value));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CvCubit, CvData>(
      listenWhen: (a, b) => a.personal != b.personal,
      listener: (_, state) => _sync(state.personal),
      buildWhen: (a, b) => a.personal != b.personal,
      builder: (context, state) {
        // First-time sync.
        if (_controllers['fullName']!.text.isEmpty &&
            state.personal.fullName.isNotEmpty) {
          _sync(state.personal);
        }
        final isWide =
            MediaQuery.sizeOf(context).width >= Breakpoints.tablet;
        final fields = [
          ('Full Name', 'fullName'),
          ('Title', 'title'),
          ('Location', 'location'),
          ('Phone', 'phone'),
          ('Email', 'email'),
          ('LinkedIn URL', 'linkedin'),
          ('GitHub URL', 'github'),
          ('Portfolio URL', 'portfolio'),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const EditorHeader(
              prefix: 'Personal',
              accentWord: 'data',
              subtitle: 'Identification & contact channels.',
            ),
            const SizedBox(height: 24),
            LayoutBuilder(builder: (context, c) {
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (final (label, key) in fields)
                    SizedBox(
                      width: isWide ? (c.maxWidth - 16) / 2 : c.maxWidth,
                      child: LabeledField(
                        label: label,
                        controller: _controllers[key]!,
                        onChanged: (v) => _emit(key, v),
                      ),
                    ),
                ],
              );
            }),
          ],
        );
      },
    );
  }
}

