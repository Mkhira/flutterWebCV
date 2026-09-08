import 'dart:convert';

import 'package:cvwebcreator/features/cv/bloc/cv_cubit.dart';
import 'package:cvwebcreator/features/cv/data/cv_default_data.dart';
import 'package:cvwebcreator/features/cv/data/cv_local_repository.dart';
import 'package:cvwebcreator/features/cv/domain/cv_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('CvData JSON round-trip', () {
    test('defaultCvData encodes and decodes back to itself', () {
      final json = defaultCvData.toJson();
      final restored = CvData.fromJson(json);
      expect(restored, defaultCvData);
    });

    test('experience bullets are preserved', () {
      final restored = CvData.fromJson(defaultCvData.toJson());
      expect(
        restored.experience.first.bullets.length,
        defaultCvData.experience.first.bullets.length,
      );
      expect(
        restored.experience.first.role,
        'Senior Mobile Developer (Flutter / MAUI / React Native)',
      );
    });

    test('PersonalInfo.fromJson tolerates missing optional fields', () {
      final p = PersonalInfo.fromJson({'fullName': 'Jane'});
      expect(p.fullName, 'Jane');
      expect(p.email, '');
    });
  });

  group('CvLocalRepository', () {
    test('load() returns defaults when storage is empty', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = CvLocalRepository(prefs);
      expect(repo.load(), defaultCvData);
    });

    test('save() then load() round-trips', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = CvLocalRepository(prefs);
      final edited =
          defaultCvData.copyWith(summary: 'hello world', quote: 'short');
      await repo.save(edited);
      expect(repo.load(), edited);
      expect(
        jsonDecode(prefs.getString('cv_data_v7')!)['summary'],
        'hello world',
      );
    });

    test('load() falls back to defaults on corrupt JSON', () async {
      SharedPreferences.setMockInitialValues({'cv_data_v7': '{not json'});
      final prefs = await SharedPreferences.getInstance();
      expect(CvLocalRepository(prefs).load(), defaultCvData);
    });

    test('importJson() rejects missing personal', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = CvLocalRepository(prefs);
      expect(
        () => repo.importJson('{"experience": []}'),
        throwsA(isA<CvImportException>()),
      );
    });

    test('importJson() rejects missing experience', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = CvLocalRepository(prefs);
      expect(
        () => repo.importJson('{"personal": {}}'),
        throwsA(isA<CvImportException>()),
      );
    });

    test('importJson() accepts well-formed JSON with minimum fields', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = CvLocalRepository(prefs);
      const raw = '{"personal": {"fullName": "Imported"}, "experience": []}';
      final result = repo.importJson(raw);
      expect(result.personal.fullName, 'Imported');
      expect(result.experience, isEmpty);
      // Missing optional sections inherit from defaults.
      expect(result.skills, defaultCvData.skills);
    });
  });

  group('CvCubit', () {
    late CvLocalRepository repo;
    late CvCubit cubit;

    setUp(() async {
      final prefs = await SharedPreferences.getInstance();
      repo = CvLocalRepository(prefs);
      cubit = CvCubit(repo);
    });

    test('initial state is defaults when storage empty', () {
      expect(cubit.state, defaultCvData);
    });

    test('updatePersonal persists', () async {
      cubit.updatePersonal(cubit.state.personal.copyWith(fullName: 'X Y'));
      expect(cubit.state.personal.fullName, 'X Y');
      // Wait for the fire-and-forget save to flush.
      await Future<void>.delayed(Duration.zero);
      expect(repo.load().personal.fullName, 'X Y');
    });

    test('ProjectItem.stack round-trips through JSON and defaults to empty', () {
      const item = ProjectItem(name: 'X', stack: ['Flutter', 'Hive']);
      final back = ProjectItem.fromJson(item.toJson());
      expect(back, item);
      expect(ProjectItem.fromJson({'name': 'Y'}).stack, isEmpty);
    });

    test('experience reorder moves the item', () {
      cubit.reorderExperience(0, 1);
      expect(cubit.state.experience[0].role, 'Mobile Developer (Flutter)');
      expect(
        cubit.state.experience[1].role,
        'Senior Mobile Developer (Flutter / MAUI / React Native)',
      );
    });

    test('add/update/remove experience', () {
      final start = cubit.state.experience.length;
      cubit.addExperience(const ExperienceItem(role: 'new', visible: true));
      expect(cubit.state.experience.length, start + 1);
      cubit.updateExperience(
        start,
        const ExperienceItem(role: 'changed', visible: false),
      );
      expect(cubit.state.experience[start].role, 'changed');
      expect(cubit.state.experience[start].visible, false);
      cubit.removeExperience(start);
      expect(cubit.state.experience.length, start);
    });

    test('resetToDefaults restores seed data', () {
      cubit.updateSummary('garbage');
      expect(cubit.state.summary, 'garbage');
      cubit.resetToDefaults();
      expect(cubit.state, defaultCvData);
    });

    test('exportJson then importJson round-trips', () {
      cubit.updateSummary('exported');
      final raw = cubit.exportJson();
      cubit.resetToDefaults();
      cubit.importJson(raw);
      expect(cubit.state.summary, 'exported');
    });

    test('importJson with bad payload throws and leaves state unchanged', () {
      final before = cubit.state;
      expect(
        () => cubit.importJson('null'),
        throwsA(isA<CvImportException>()),
      );
      expect(cubit.state, before);
    });
  });
}
