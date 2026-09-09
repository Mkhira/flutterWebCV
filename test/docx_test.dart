import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:cvwebcreator/features/cv/data/cv_default_data.dart';
import 'package:cvwebcreator/features/cv/docx/cv_docx_service.dart';
import 'package:cvwebcreator/features/cv/domain/cv_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CvDocxService.filenameFor', () {
    test('replaces whitespace with underscores', () {
      const cv = CvData(
        personal: PersonalInfo(fullName: 'Mohamed Khaled Khira'),
      );
      expect(CvDocxService.filenameFor(cv), 'Mohamed_Khaled_Khira_CV.docx');
    });

    test('falls back to "CV.docx" when the name is empty', () {
      const cv = CvData();
      expect(CvDocxService.filenameFor(cv), 'CV.docx');
    });

    test('strips disallowed punctuation but keeps hyphens/underscores', () {
      const cv = CvData(personal: PersonalInfo(fullName: 'Jane O\'Brien-Smith'));
      final name = CvDocxService.filenameFor(cv);
      expect(name.endsWith('_CV.docx'), isTrue);
      expect(name.contains("'"), isFalse);
      expect(name.contains('-'), isTrue);
      expect(name.contains(' '), isFalse);
    });
  });

  group('CvDocxService.build', () {
    test('produces a valid ZIP byte stream', () async {
      const service = CvDocxService();
      final bytes = await service.build(defaultCvData);
      expect(bytes.length, greaterThan(1000));
      // Every .docx is a ZIP archive — first 4 bytes are `PK\x03\x04`.
      expect(bytes[0], 0x50);
      expect(bytes[1], 0x4B);
      expect(bytes[2], 0x03);
      expect(bytes[3], 0x04);
    });

    test('document.xml carries every visible record', () async {
      const service = CvDocxService();
      final bytes = await service.build(defaultCvData);
      final archive = ZipDecoder().decodeBytes(bytes);
      final doc = archive.files.firstWhere((f) => f.name == 'word/document.xml');
      final xml = utf8.decode(doc.content as List<int>);

      expect(xml, contains('MOHAMED KHALED KHIRA'));
      expect(xml, contains('Senior Flutter Engineer'));
      // Core expertise rides as a single dot-separated line under its own
      // heading, mirroring the canonical résumé.
      expect(xml, contains('CORE EXPERTISE'));
      expect(xml, contains('Flutter &amp; Dart  ·  Clean Architecture'));
      // Bullet text round-trips (small XML-safe excerpt).
      expect(xml, contains('mk_smart_search'));
      // Names containing "&" are XML-escaped in the document part.
      String esc(String v) => v.replaceAll('&', '&amp;');
      for (final exp in defaultCvData.experience) {
        expect(xml, contains(esc(exp.role)));
      }
      for (final proj in defaultCvData.projects) {
        expect(xml, contains(esc(proj.name)));
        if (proj.stack.isNotEmpty) {
          expect(xml, contains('Stack: '));
          expect(xml, contains(proj.stack.first));
        }
      }
    });

    test('handles a CV with only the bare minimum without throwing', () async {
      const service = CvDocxService();
      const cv = CvData(
        personal: PersonalInfo(fullName: 'X', title: 'Y'),
        summary: '',
      );
      final bytes = await service.build(cv);
      expect(bytes.length, greaterThan(500));
    });

    test('excludes hidden records', () async {
      const service = CvDocxService();
      final hidden = defaultCvData.copyWith(
        experience:
            defaultCvData.experience.map((e) => e.copyWith(visible: false)).toList(),
      );
      final bytes = await service.build(hidden);
      final archive = ZipDecoder().decodeBytes(bytes);
      final doc = archive.files.firstWhere((f) => f.name == 'word/document.xml');
      final xml = utf8.decode(doc.content as List<int>);
      // None of the (now hidden) experience roles should appear.
      for (final exp in defaultCvData.experience) {
        expect(xml.contains(exp.role), isFalse,
            reason: 'hidden role leaked into document: ${exp.role}');
      }
    });
    test('tel: hyperlink strips whitespace and generic links are labelled by host',
        () async {
      const cv = CvData(
        personal: PersonalInfo(fullName: 'A B', phone: '+966 550 493 860'),
        experience: [ExperienceItem(role: 'Dev', visible: true)],
        projects: [
          ProjectItem(
            name: 'Tool',
            linkUrl: 'https://github.com/x/y',
            stack: ['Node.js'],
            visible: true,
          ),
        ],
      );
      const service = CvDocxService();
      final archive = ZipDecoder().decodeBytes(await service.build(cv));
      final rels = utf8.decode(archive.files
          .firstWhere((f) => f.name == 'word/_rels/document.xml.rels')
          .content as List<int>);
      final doc = utf8.decode(archive.files
          .firstWhere((f) => f.name == 'word/document.xml')
          .content as List<int>);
      expect(rels, contains('tel:+966550493860'));
      expect(doc, contains('>GitHub<'));
      expect(doc, contains('Stack: '));
      // No stray " – " when both experience dates are blank.
      expect(doc, isNot(contains(' – </w:t>')));
    });
  });
}
