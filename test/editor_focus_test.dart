import 'package:cvwebcreator/app/theme.dart';
import 'package:cvwebcreator/features/cv/bloc/cv_cubit.dart';
import 'package:cvwebcreator/features/cv/data/cv_local_repository.dart';
import 'package:cvwebcreator/features/cv/presentation/dashboard/widgets/experience_editor.dart';
import 'package:cvwebcreator/features/cv/presentation/dashboard/widgets/skills_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Regression: list-editor cards used to be keyed on their own text, so every
/// keystroke in Role / Category recreated the card and dropped keyboard focus.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<CvCubit> pumpEditor(WidgetTester tester, Widget editor) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cubit = CvCubit(CvLocalRepository(prefs));
    await tester.pumpWidget(MaterialApp(
      theme: CvThemes.dark(),
      home: BlocProvider.value(
        value: cubit,
        child: Scaffold(body: SingleChildScrollView(child: editor)),
      ),
    ));
    await tester.pumpAndSettle();
    return cubit;
  }

  testWidgets('typing in the Role field keeps focus and the same State',
      (tester) async {
    final cubit = await pumpEditor(tester, const ExperienceEditor());
    final role = find.byType(TextField).first;
    await tester.tap(role);
    await tester.pumpAndSettle();
    final before = tester.state<EditableTextState>(find.byType(EditableText).first);

    await tester.enterText(role, 'Principal Engineer');
    await tester.pumpAndSettle();

    final after = tester.state<EditableTextState>(find.byType(EditableText).first);
    expect(identical(before, after), isTrue, reason: 'card State was recreated');
    expect(after.widget.focusNode.hasFocus, isTrue, reason: 'focus was lost');
    expect(cubit.state.experience.first.role, 'Principal Engineer');
  });

  testWidgets('typing in the Category field keeps focus', (tester) async {
    final cubit = await pumpEditor(tester, const SkillsEditor());
    final category = find.byType(TextField).first;
    await tester.tap(category);
    await tester.pumpAndSettle();

    await tester.enterText(category, 'Mobile');
    await tester.pumpAndSettle();

    final state = tester.state<EditableTextState>(find.byType(EditableText).first);
    expect(state.widget.focusNode.hasFocus, isTrue);
    expect(cubit.state.skills.first.category, 'Mobile');
  });
}
