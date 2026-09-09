import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../domain/cv_data.dart';

/// Builds a Microsoft Word (.docx) résumé from [cv], visually mirroring
/// `docs/Mohamed_Khaled_Khira_CV_Senior_Flutter_Engineer.docx`: centered name +
/// role + contact rows, dark-blue
/// section headings on a thin horizontal rule, single column, paragraph-style
/// bullets, hyperlinks for portfolio / pub.dev / mail / phone.
///
/// The file is a hand-built OOXML package — a ZIP whose entries are the XML
/// parts Word/Pages/Google Docs need to open it. No template asset is bundled.
class CvDocxService {
  const CvDocxService();

  static const _accent = '1F4163'; // dark-blue accent, matches HTML bg-3
  static const _ink = '111111';
  static const _muted = '555555';
  static const _rule = 'CCCCCC';

  /// Default filename — `Mohamed_Khaled_Khira_CV.docx`. Strips diacritics &
  /// punctuation the same way `CvPdfService.filenameFor` did so existing
  /// download habits keep working.
  static String filenameFor(CvData cv) {
    final safe = cv.personal.fullName
        .trim()
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'[^A-Za-z0-9_\-]'), '');
    if (safe.isEmpty) return 'CV.docx';
    return '${safe}_CV.docx';
  }

  Future<Uint8List> build(CvData cv) async {
    final hyperlinks = <_Hyperlink>[];
    final body = _buildBody(cv, hyperlinks);

    final files = <String, String>{
      '[Content_Types].xml': _contentTypes,
      '_rels/.rels': _packageRels,
      'word/_rels/document.xml.rels': _documentRels(hyperlinks),
      'word/document.xml': body,
      'word/styles.xml': _styles,
      'word/settings.xml': _settings,
      'docProps/core.xml': _coreProps(cv),
      'docProps/app.xml': _appProps,
    };

    final archive = Archive();
    files.forEach((path, content) {
      final bytes = utf8.encode(content);
      archive.addFile(ArchiveFile(path, bytes.length, bytes));
    });
    final encoded = ZipEncoder().encode(archive);
    return Uint8List.fromList(encoded!);
  }

  // ---------------------------------------------------------------------------
  // Document body
  // ---------------------------------------------------------------------------

  String _buildBody(CvData cv, List<_Hyperlink> links) {
    final buf = StringBuffer();
    buf.write(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
      '<w:body>',
    );

    _writeHeader(buf, cv, links);

    if (cv.summary.trim().isNotEmpty) {
      _writeSectionTitle(buf, 'Professional Summary');
      _writeBodyPara(buf, cv.summary);
      _writeSpacer(buf);
    }

    final expertise =
        cv.expertise.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (expertise.isNotEmpty) {
      _writeSectionTitle(buf, 'Core Expertise');
      _writeBodyPara(buf, expertise.join('  ·  '));
      _writeSpacer(buf);
    }

    final experience = cv.experience.where((e) => e.visible).toList();
    if (experience.isNotEmpty) {
      _writeSectionTitle(buf, 'Professional Experience');
      for (var i = 0; i < experience.length; i++) {
        _writeExperience(buf, experience[i]);
        if (i < experience.length - 1) _writeSpacer(buf, points: 4);
      }
      _writeSpacer(buf);
    }

    final projects = cv.projects.where((p) => p.visible).toList();
    if (projects.isNotEmpty) {
      _writeSectionTitle(buf, 'Selected Projects');
      for (var i = 0; i < projects.length; i++) {
        _writeProject(buf, projects[i], links);
        if (i < projects.length - 1) _writeSpacer(buf, points: 4);
      }
      _writeSpacer(buf);
    }

    final skills = cv.skills.where((s) => s.visible).toList();
    if (skills.isNotEmpty) {
      _writeSectionTitle(buf, 'Technical Skills');
      for (final group in skills) {
        _writeSkillGroup(buf, group);
      }
      _writeSpacer(buf);
    }

    final publications = cv.publications.where((p) => p.visible).toList();
    if (publications.isNotEmpty) {
      _writeSectionTitle(buf, 'Publications & Talks');
      for (var i = 0; i < publications.length; i++) {
        _writePublication(buf, publications[i], links);
        if (i < publications.length - 1) _writeSpacer(buf, points: 4);
      }
      _writeSpacer(buf);
    }

    final education = cv.education.where((e) => e.visible).toList();
    if (education.isNotEmpty) {
      _writeSectionTitle(buf, 'Education');
      for (final e in education) {
        _writeEducation(buf, e);
      }
      _writeSpacer(buf);
    }

    final languages = cv.languages.where((l) => l.visible).toList();
    if (languages.isNotEmpty) {
      _writeLanguages(buf, languages);
    }

    // A4 section with 1080-twip (0.75") margins, matching the PDF feel.
    buf.write(
      '<w:sectPr>'
      '<w:pgSz w:w="11906" w:h="16838"/>'
      '<w:pgMar w:top="1080" w:right="1080" w:bottom="1080" w:left="1080" '
      'w:header="708" w:footer="708" w:gutter="0"/>'
      '<w:cols w:space="708"/>'
      '<w:docGrid w:linePitch="360"/>'
      '</w:sectPr>',
    );

    buf.write('</w:body></w:document>');
    return buf.toString();
  }

  // ---------------------------------------------------------------------------
  // Header block (centered name + subtitle + contact rows + rule)
  // ---------------------------------------------------------------------------

  void _writeHeader(StringBuffer buf, CvData cv, List<_Hyperlink> links) {
    if (cv.personal.fullName.trim().isNotEmpty) {
      buf.write(
        '<w:p>'
        '<w:pPr><w:jc w:val="center"/><w:spacing w:after="60"/></w:pPr>'
        '<w:r>'
        '${_runProps(size: 52, bold: true, color: _accent, letterSpacing: 30)}'
        '<w:t xml:space="preserve">${_xml(cv.personal.fullName.toUpperCase())}</w:t>'
        '</w:r>'
        '</w:p>',
      );
    }

    if (cv.personal.title.trim().isNotEmpty) {
      buf.write(
        '<w:p>'
        '<w:pPr><w:jc w:val="center"/><w:spacing w:after="80"/></w:pPr>'
        '<w:r>'
        '${_runProps(size: 24, color: _accent)}'
        '<w:t xml:space="preserve">${_xml(cv.personal.title)}</w:t>'
        '</w:r>'
        '</w:p>',
      );
    }

    final primary = <_Frag>[];
    if (cv.personal.location.isNotEmpty) {
      primary.add(_Frag.text(cv.personal.location));
    }
    if (cv.personal.phone.isNotEmpty) {
      final tel = cv.personal.phone.replaceAll(RegExp(r'\s+'), '');
      primary.add(_Frag.link(cv.personal.phone, 'tel:$tel'));
    }
    if (cv.personal.email.isNotEmpty) {
      primary.add(_Frag.link(cv.personal.email, 'mailto:${cv.personal.email}'));
    }
    if (primary.isNotEmpty) {
      _writeContactRow(buf, primary, links);
    }

    final social = <_Frag>[];
    if (cv.personal.linkedin.isNotEmpty) {
      social.add(_Frag.labelledLink('LinkedIn', cv.personal.linkedin));
    }
    if (cv.personal.github.isNotEmpty) {
      social.add(_Frag.labelledLink('GitHub', cv.personal.github));
    }
    if (social.isNotEmpty) {
      _writeContactRow(buf, social, links);
    }

    if (cv.personal.portfolio.isNotEmpty) {
      _writeContactRow(
        buf,
        [_Frag.labelledLink('Portfolio', cv.personal.portfolio)],
        links,
      );
    }

    // Thin rule under the header.
    buf.write(
      '<w:p>'
      '<w:pPr>'
      '<w:pBdr><w:bottom w:val="single" w:sz="6" w:space="6" w:color="$_rule"/></w:pBdr>'
      '<w:spacing w:after="120"/>'
      '</w:pPr>'
      '</w:p>',
    );
  }

  void _writeContactRow(
    StringBuffer buf,
    List<_Frag> frags,
    List<_Hyperlink> links,
  ) {
    buf.write(
      '<w:p>'
      '<w:pPr><w:jc w:val="center"/><w:spacing w:after="40"/></w:pPr>',
    );
    for (var i = 0; i < frags.length; i++) {
      final f = frags[i];
      if (i > 0) {
        buf.write(_textRun('  |  ', size: 20, color: _muted));
      }
      if (f.label != null) {
        buf.write(_textRun('${f.label}: ', size: 20, color: _muted));
      }
      if (f.url != null) {
        final id = _registerLink(links, f.url!);
        buf.write(
          '<w:hyperlink r:id="$id">'
          '${_textRun(f.text, size: 20, color: _accent, underline: true)}'
          '</w:hyperlink>',
        );
      } else {
        buf.write(_textRun(f.text, size: 20, color: _muted));
      }
    }
    buf.write('</w:p>');
  }

  // ---------------------------------------------------------------------------
  // Sections
  // ---------------------------------------------------------------------------

  void _writeSectionTitle(StringBuffer buf, String label) {
    buf.write(
      '<w:p>'
      '<w:pPr>'
      '<w:pBdr><w:bottom w:val="single" w:sz="6" w:space="4" w:color="$_rule"/></w:pBdr>'
      '<w:spacing w:before="160" w:after="120"/>'
      '</w:pPr>'
      '<w:r>'
      '${_runProps(size: 22, bold: true, color: _accent, letterSpacing: 30)}'
      '<w:t xml:space="preserve">${_xml(label.toUpperCase())}</w:t>'
      '</w:r>'
      '</w:p>',
    );
  }

  void _writeBodyPara(StringBuffer buf, String text) {
    buf.write(
      '<w:p>'
      '<w:pPr><w:spacing w:after="80" w:line="280" w:lineRule="auto"/></w:pPr>'
      '${_textRun(text, size: 21, color: _ink)}'
      '</w:p>',
    );
  }

  void _writeExperience(StringBuffer buf, ExperienceItem item) {
    // Role on the left, date right-aligned via a right tab stop.
    final dates = [
      if (item.startDate.trim().isNotEmpty) item.startDate.trim(),
      if (item.endDate.trim().isNotEmpty) item.endDate.trim(),
    ].join(' – ');
    buf.write(
      '<w:p>'
      '<w:pPr>'
      '<w:tabs><w:tab w:val="right" w:pos="9740"/></w:tabs>'
      '<w:spacing w:after="40"/>'
      '</w:pPr>'
      '${_textRun(item.role, size: 23, bold: true, color: _ink)}'
      '${dates.isEmpty ? '' : '<w:r><w:tab/></w:r>${_textRun(dates, size: 20, color: _muted)}'}'
      '</w:p>',
    );

    final org = [
      if (item.company.isNotEmpty) item.company,
      if (item.location.isNotEmpty) item.location,
    ].join(' — ');
    if (org.isNotEmpty) {
      buf.write(
        '<w:p>'
        '<w:pPr><w:spacing w:after="80"/></w:pPr>'
        '${_textRun(org, size: 20, italic: true, color: _muted)}'
        '</w:p>',
      );
    }

    for (final bullet in item.bullets) {
      _writeBodyPara(buf, bullet);
    }
  }

  void _writeProject(
    StringBuffer buf,
    ProjectItem item,
    List<_Hyperlink> links,
  ) {
    buf.write('<w:p><w:pPr><w:spacing w:after="40"/></w:pPr>');
    if (item.name.isNotEmpty) {
      buf.write(_textRun(item.name, size: 23, bold: true, color: _ink));
    }
    final trailing = <String>[];
    if (item.role.isNotEmpty) trailing.add(item.role);
    if (item.tagline.isNotEmpty) trailing.add(item.tagline);
    if (trailing.isNotEmpty) {
      buf.write(
        _textRun(' — ${trailing.join(' · ')}', size: 21, color: _ink),
      );
    }

    final stores = <(String, String)>[
      if (item.linkUrl.isNotEmpty) (_linkLabel(item.linkUrl), item.linkUrl),
      if (item.repoUrl.isNotEmpty) (_linkLabel(item.repoUrl), item.repoUrl),
      if (item.iosUrl.isNotEmpty) ('iOS', item.iosUrl),
      if (item.androidUrl.isNotEmpty) ('Android', item.androidUrl),
    ];
    if (stores.isNotEmpty) {
      buf.write(_textRun('   [ ', size: 20, color: _muted));
      for (var i = 0; i < stores.length; i++) {
        if (i > 0) buf.write(_textRun(' | ', size: 20, color: _muted));
        final (label, url) = stores[i];
        final id = _registerLink(links, url);
        buf.write(
          '<w:hyperlink r:id="$id">'
          '${_textRun(label, size: 20, color: _accent, underline: true)}'
          '</w:hyperlink>',
        );
      }
      buf.write(_textRun(' ]', size: 20, color: _muted));
    }
    buf.write('</w:p>');

    for (final bullet in item.bullets) {
      _writeBullet(buf, bullet);
    }

    if (item.stack.isNotEmpty) {
      buf.write(
        '<w:p>'
        '<w:pPr><w:ind w:left="360"/><w:spacing w:after="60"/></w:pPr>'
        '${_textRun('Stack: ', size: 19, bold: true, color: _muted)}'
        '${_textRun(item.stack.join(' · '), size: 19, color: _muted)}'
        '</w:p>',
      );
    }
  }

  void _writeBullet(StringBuffer buf, String text) {
    buf.write(
      '<w:p>'
      '<w:pPr>'
      '<w:ind w:left="360" w:hanging="280"/>'
      '<w:spacing w:after="60" w:line="280" w:lineRule="auto"/>'
      '</w:pPr>'
      '${_textRun('• ', size: 21, color: _muted)}'
      '${_textRun(text, size: 21, color: _ink)}'
      '</w:p>',
    );
  }

  void _writeSkillGroup(StringBuffer buf, SkillGroup group) {
    buf.write(
      '<w:p>'
      '<w:pPr><w:spacing w:after="60" w:line="280" w:lineRule="auto"/></w:pPr>'
      '${_textRun('${group.category}: ', size: 21, bold: true, color: _ink)}'
      '${_textRun(group.items.join(', '), size: 21, color: _ink)}'
      '</w:p>',
    );
  }

  void _writePublication(
    StringBuffer buf,
    PublicationItem item,
    List<_Hyperlink> links,
  ) {
    buf.write('<w:p><w:pPr><w:spacing w:after="40"/></w:pPr>');
    if (item.title.isNotEmpty) {
      buf.write(_textRun(item.title, size: 23, bold: true, color: _ink));
    }
    if (item.kind.isNotEmpty) {
      buf.write(_textRun(' — ${item.kind}', size: 21, color: _muted));
    }
    if (item.link.trim().isNotEmpty) {
      final id = _registerLink(links, item.link.trim());
      buf.write(_textRun('   [ ', size: 20, color: _muted));
      buf.write(
        '<w:hyperlink r:id="$id">'
        '${_textRun('link', size: 20, color: _accent, underline: true)}'
        '</w:hyperlink>',
      );
      buf.write(_textRun(' ]', size: 20, color: _muted));
    }
    buf.write('</w:p>');

    if (item.description.trim().isNotEmpty) {
      _writeBodyPara(buf, item.description);
    }
  }

  void _writeEducation(StringBuffer buf, EducationItem e) {
    buf.write(
      '<w:p>'
      '<w:pPr><w:spacing w:after="40"/></w:pPr>'
      '${_textRun(e.degree, size: 22, bold: true, color: _ink)}'
      '</w:p>',
    );
    final detail = [
      if (e.school.isNotEmpty) e.school,
      if (e.startDate.isNotEmpty || e.endDate.isNotEmpty)
        '${e.startDate} – ${e.endDate}',
    ].join(' | ');
    if (detail.isNotEmpty) {
      buf.write(
        '<w:p>'
        '<w:pPr><w:spacing w:after="80"/></w:pPr>'
        '${_textRun(detail, size: 20, color: _muted)}'
        '</w:p>',
      );
    }
  }

  void _writeLanguages(StringBuffer buf, List<LanguageItem> items) {
    final joined = items.map((l) => '${l.name} (${l.level})').join(', ');
    buf.write(
      '<w:p>'
      '<w:pPr><w:spacing w:before="80" w:after="80"/></w:pPr>'
      '${_textRun('Spoken Languages: ', size: 21, bold: true, color: _ink)}'
      '${_textRun(joined, size: 21, color: _ink)}'
      '</w:p>',
    );
  }

  void _writeSpacer(StringBuffer buf, {int points = 8}) {
    buf.write('<w:p><w:pPr><w:spacing w:after="${points * 20}"/></w:pPr></w:p>');
  }

  // ---------------------------------------------------------------------------
  // Run helpers
  // ---------------------------------------------------------------------------

  String _textRun(
    String text, {
    int size = 21,
    bool bold = false,
    bool italic = false,
    bool underline = false,
    String color = _ink,
    int? letterSpacing,
  }) {
    return '<w:r>'
        '${_runProps(size: size, bold: bold, italic: italic, underline: underline, color: color, letterSpacing: letterSpacing)}'
        '<w:t xml:space="preserve">${_xml(text)}</w:t>'
        '</w:r>';
  }

  String _runProps({
    required int size,
    bool bold = false,
    bool italic = false,
    bool underline = false,
    required String color,
    int? letterSpacing,
  }) {
    final buf = StringBuffer('<w:rPr>');
    buf.write('<w:rFonts w:ascii="Calibri" w:hAnsi="Calibri" w:cs="Calibri"/>');
    if (bold) buf.write('<w:b/>');
    if (italic) buf.write('<w:i/>');
    if (underline) buf.write('<w:u w:val="single"/>');
    buf.write('<w:color w:val="$color"/>');
    buf.write('<w:sz w:val="$size"/><w:szCs w:val="$size"/>');
    if (letterSpacing != null) buf.write('<w:spacing w:val="$letterSpacing"/>');
    buf.write('</w:rPr>');
    return buf.toString();
  }

  /// Human label for a generic project link, derived from its host.
  static String _linkLabel(String url) {
    final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
    if (host.contains('pub.dev')) return 'pub.dev';
    if (host.contains('github.com')) return 'GitHub';
    if (host.contains('gitlab.com')) return 'GitLab';
    return 'Web';
  }

  String _registerLink(List<_Hyperlink> links, String url) {
    final existing = links.indexWhere((l) => l.url == url);
    if (existing >= 0) return links[existing].id;
    final id = 'rId${100 + links.length}';
    links.add(_Hyperlink(id: id, url: url));
    return id;
  }

  // ---------------------------------------------------------------------------
  // Static OOXML parts
  // ---------------------------------------------------------------------------

  static String _xml(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  static const _contentTypes =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
      '<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>'
      '<Override PartName="/word/settings.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.settings+xml"/>'
      '<Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>'
      '<Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/>'
      '</Types>';

  static const _packageRels =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
      '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/>'
      '<Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/>'
      '</Relationships>';

  static String _documentRels(List<_Hyperlink> links) {
    final buf = StringBuffer(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
      '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/settings" Target="settings.xml"/>',
    );
    for (final link in links) {
      buf.write(
        '<Relationship Id="${link.id}" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink" '
        'Target="${_xml(link.url)}" TargetMode="External"/>',
      );
    }
    buf.write('</Relationships>');
    return buf.toString();
  }

  static const _styles =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
      '<w:docDefaults>'
      '<w:rPrDefault><w:rPr>'
      '<w:rFonts w:ascii="Calibri" w:hAnsi="Calibri" w:cs="Calibri"/>'
      '<w:sz w:val="22"/><w:szCs w:val="22"/>'
      '<w:lang w:val="en-US"/>'
      '</w:rPr></w:rPrDefault>'
      '<w:pPrDefault><w:pPr><w:spacing w:after="120" w:line="280" w:lineRule="auto"/></w:pPr></w:pPrDefault>'
      '</w:docDefaults>'
      '<w:style w:type="paragraph" w:default="1" w:styleId="Normal">'
      '<w:name w:val="Normal"/><w:qFormat/>'
      '</w:style>'
      '</w:styles>';

  static const _settings =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:settings xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
      '<w:zoom w:percent="100"/>'
      '<w:defaultTabStop w:val="720"/>'
      '<w:compat>'
      '<w:compatSetting w:name="compatibilityMode" '
      'w:uri="http://schemas.microsoft.com/office/word" w:val="15"/>'
      '</w:compat>'
      '</w:settings>';

  static String _coreProps(CvData cv) {
    final title = '${cv.personal.fullName} — ${cv.personal.title}';
    return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<cp:coreProperties '
        'xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" '
        'xmlns:dc="http://purl.org/dc/elements/1.1/" '
        'xmlns:dcterms="http://purl.org/dc/terms/" '
        'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">'
        '<dc:title>${_xml(title)}</dc:title>'
        '<dc:creator>${_xml(cv.personal.fullName)}</dc:creator>'
        '</cp:coreProperties>';
  }

  static const _appProps =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties" '
      'xmlns:vt="http://schemas.openxmlformats.org/officeDocument/2006/docPropsVTypes">'
      '<Application>cvWebCreator</Application>'
      '</Properties>';
}

class _Hyperlink {
  const _Hyperlink({required this.id, required this.url});
  final String id;
  final String url;
}

class _Frag {
  const _Frag._(this.text, this.url, this.label);
  factory _Frag.text(String t) => _Frag._(t, null, null);
  factory _Frag.link(String t, String url) => _Frag._(t, url, null);
  factory _Frag.labelledLink(String label, String url) =>
      _Frag._(url, url, label);

  final String text;
  final String? url;
  final String? label;
}
