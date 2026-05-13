import 'package:cvwebcreator/app/app.dart';
import 'package:cvwebcreator/features/cv/bloc/cv_cubit.dart';
import 'package:cvwebcreator/features/cv/data/cv_default_data.dart';
import 'package:cvwebcreator/features/cv/data/cv_file_io.dart';
import 'package:cvwebcreator/features/cv/data/cv_local_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('downloadJson (non-web path)', () {
    setUp(() {
      // Make Clipboard.setData behave in the test environment.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        return null;
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    test('returns copiedToClipboard outcome', () async {
      final outcome = await downloadJson(
        json: '{"hello": "world"}',
        filename: 'cv_data.json',
      );
      expect(outcome, DownloadOutcome.copiedToClipboard);
    });
  });

  group('Export flow in dashboard', () {
    testWidgets('Export JSON copies the current state to the clipboard',
        (tester) async {
      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      String? clipboardPayload;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboardPayload = (call.arguments as Map)['text'] as String?;
        }
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(App(prefs: prefs));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.text('EDIT'));
      await tester.pump(const Duration(milliseconds: 300));
      // Phase 8: unlock via the password dialog first.
      await tester.enterText(find.byType(TextField), 'admin123');
      await tester.tap(find.widgetWithText(FilledButton, 'Enter'));
      await tester.pump(const Duration(milliseconds: 300));
      // Once we leave the public page its perpetual tickers dispose, so
      // pumpAndSettle is safe again.
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Export JSON'));
      await tester.pumpAndSettle();

      expect(clipboardPayload, isNotNull);
      expect(clipboardPayload, contains('Mohamed Khaled Khira'));
      expect(clipboardPayload, contains('experience'));
    });
  });

  group('Import flow', () {
    test('CvCubit.importJson replaces state on valid input', () async {
      final prefs = await SharedPreferences.getInstance();
      final cubit = CvCubit(CvLocalRepository(prefs));
      const raw = '''
{
  "personal": {"fullName": "Imported Person", "title": "Tester"},
  "experience": [
    {"role": "QA", "company": "Acme", "startDate": "2024", "endDate": "2025", "bullets": ["one"]}
  ]
}
''';
      cubit.importJson(raw);
      expect(cubit.state.personal.fullName, 'Imported Person');
      expect(cubit.state.experience.single.role, 'QA');
      // Sections missing from the import fall back to defaults.
      expect(cubit.state.skills, defaultCvData.skills);
    });

    test('CvCubit.importJson throws CvImportException on malformed input',
        () async {
      final prefs = await SharedPreferences.getInstance();
      final cubit = CvCubit(CvLocalRepository(prefs));
      expect(
        () => cubit.importJson('{"experience": []}'),
        throwsA(isA<CvImportException>()),
      );
      expect(
        () => cubit.importJson('not json'),
        throwsA(isA<CvImportException>()),
      );
    });
  });

  testWidgets('Export → Import round-trip preserves edits', (tester) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(App(prefs: prefs));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    final cubit = tester.element(find.byType(MaterialApp)).read<CvCubit>();
    cubit.updateSummary('round-trip-test');
    await tester.pump();
    final exported = cubit.exportJson();
    expect(exported, contains('round-trip-test'));

    cubit.resetToDefaults();
    expect(cubit.state.summary, isNot('round-trip-test'));

    cubit.importJson(exported);
    expect(cubit.state.summary, 'round-trip-test');
  });
}
