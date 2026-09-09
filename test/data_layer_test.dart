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

    test('expertise round-trips and is optional in older exports', () {
      expect(defaultCvData.expertise, isNotEmpty);
      final restored = CvData.fromJson(defaultCvData.toJson());
      expect(restored.expertise, defaultCvData.expertise);
      final legacy = CvData.fromJson({'personal': {}, 'experience': []});
      expect(legacy.expertise, isEmpty);
    });

    test('siteCopy round-trips, and older exports get the default wording', () {
      final restored = CvData.fromJson(defaultCvData.toJson());
      expect(restored.siteCopy, defaultCvData.siteCopy);
      expect(restored.siteCopy, SiteCopy.defaults);

      final legacy = CvData.fromJson({'personal': {}, 'experience': []});
      expect(legacy.siteCopy.about.italicWord, 'mobile experiences');
      expect(legacy.siteCopy.heroPrimaryCta, 'View Projects');

      // Partial siteCopy: only the overridden key changes.
      final partial = CvData.fromJson({
        'personal': {},
        'experience': [],
        'siteCopy': {
          'ctaTitle': 'Say *hi*.',
          'sections': {'projects': {'italicWord': 'builds'}},
        },
      });
      expect(partial.siteCopy.ctaTitle, 'Say *hi*.');
      expect(partial.siteCopy.projects.italicWord, 'builds');
      expect(partial.siteCopy.projects.title, 'Selected ');
      expect(partial.siteCopy.heroEyebrow, SiteCopy.defaults.heroEyebrow);
    });

    test('SiteCopy.setField addresses scalars and dotted section fields', () {
      final c = SiteCopy.defaults
          .setField('heroEyebrow', 'Hiring? {year}')
          .setField('skills.label', 'Toolbox')
          .setField('nope', 'ignored');
      expect(c.heroEyebrow, 'Hiring? {year}');
      expect(c.field('skills.label'), 'Toolbox');
      expect(c.skills.title, 'My ');
      expect(c.field('nope'), '');
    });

    test('every scalar key round-trips through field/setField/JSON', () {
      var c = SiteCopy.defaults;
      for (final k in SiteCopy.scalarKeys) {
        c = c.setField(k, 'v:$k');
      }
      for (final k in SiteCopy.scalarKeys) {
        expect(c.field(k), 'v:$k', reason: k);
      }
      final restored = SiteCopy.fromJson(c.toJson());
      expect(restored, c);
      // New chrome labels have non-empty defaults and survive older exports.
      final legacy = SiteCopy.fromJson({'heroEyebrow': 'x'});
      expect(legacy.footerCopyright, '© {year} {name}');
      expect(legacy.experienceCounter, 'NO. {n} · {total} TOTAL');
      expect(legacy.projectIosLabel, 'iOS');
    });

    test('copy tokens and accent markup resolve', () {
      expect(
        resolveCopyTokens('*{years}* yrs · {year}', years: 6, year: 2026),
        '*06* yrs · 2026',
      );
      expect(
        resolveCopyTokens('© {year} {name}', years: 1, year: 2026, name: 'Jane'),
        '© 2026 Jane',
      );
      final segs = parseAccentMarkup("Let's *build* something.");
      expect(segs.map((s) => s.text).toList(), ["Let's ", 'build', ' something.']);
      expect(segs.map((s) => s.accent).toList(), [false, true, false]);
      expect(stripAccentMarkup('a *b* c'), 'a b c');
      // Unbalanced asterisks stay literal.
      expect(parseAccentMarkup('5* rating').single.text, '5* rating');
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
      const item = ProjectItem(name: 'X', repoUrl: 'https://github.com/x/y', stack: ['Flutter', 'Hive']);
      final back = ProjectItem.fromJson(item.toJson());
      expect(back, item);
      expect(ProjectItem.fromJson({'name': 'Y'}).stack, isEmpty);
      expect(ProjectItem.fromJson({'name': 'Y'}).repoUrl, '');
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

    test('updateExpertise trims and drops blank lines', () {
      cubit.updateExpertise(['  Flutter & Dart ', '', '   ', 'Testing & CI/CD']);
      expect(cubit.state.expertise, ['Flutter & Dart', 'Testing & CI/CD']);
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
