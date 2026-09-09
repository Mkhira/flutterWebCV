import 'package:equatable/equatable.dart';

/// Editable copy for one public section header: the small mono label under
/// the section number, the sans title prefix, the Instrument-Serif accent
/// word(s), and an optional sans trailing fragment (usually `.`).
class SectionCopy extends Equatable {
  const SectionCopy({
    this.label = '',
    this.title = '',
    this.italicWord = '',
    this.trailing = '',
  });

  final String label;
  final String title;
  final String italicWord;
  final String trailing;

  static const fieldKeys = ['label', 'title', 'italicWord', 'trailing'];

  SectionCopy copyWith({
    String? label,
    String? title,
    String? italicWord,
    String? trailing,
  }) {
    return SectionCopy(
      label: label ?? this.label,
      title: title ?? this.title,
      italicWord: italicWord ?? this.italicWord,
      trailing: trailing ?? this.trailing,
    );
  }

  String field(String key) => switch (key) {
        'label' => label,
        'title' => title,
        'italicWord' => italicWord,
        'trailing' => trailing,
        _ => '',
      };

  SectionCopy setField(String key, String value) => switch (key) {
        'label' => copyWith(label: value),
        'title' => copyWith(title: value),
        'italicWord' => copyWith(italicWord: value),
        'trailing' => copyWith(trailing: value),
        _ => this,
      };

  Map<String, dynamic> toJson() => {
        'label': label,
        'title': title,
        'italicWord': italicWord,
        'trailing': trailing,
      };

  /// Missing keys fall back to [fallback] so an export from before a field
  /// existed still renders the designed default instead of a blank heading.
  factory SectionCopy.fromJson(Object? raw, SectionCopy fallback) {
    if (raw is! Map<String, dynamic>) return fallback;
    return SectionCopy(
      label: raw['label'] as String? ?? fallback.label,
      title: raw['title'] as String? ?? fallback.title,
      italicWord: raw['italicWord'] as String? ?? fallback.italicWord,
      trailing: raw['trailing'] as String? ?? fallback.trailing,
    );
  }

  @override
  List<Object?> get props => [label, title, italicWord, trailing];
}

/// Every piece of public-page copy that is not already a CV record: hero
/// eyebrow and buttons, section headings, the About credibility sentence, the
/// contact banner, the footer. Lives inside [CvData] so it persists, exports
/// and imports alongside the résumé content.
///
/// Two conveniences for the editor:
/// * tokens — `{year}` becomes the current year and `{years}` the computed
///   years of experience (see [resolveCopyTokens]);
/// * accent markup — text wrapped in `*asterisks*` renders in the italic
///   accent face (see [parseAccentMarkup]).
class SiteCopy extends Equatable {
  const SiteCopy({
    this.heroEyebrow = 'Available · {year}',
    this.heroPrimaryCta = 'View Projects',
    this.heroContactCta = 'Get in Touch',
    this.heroDownloadCta = 'Download CV',
    this.navDownloadLabel = 'DOCX',
    this.aboutStatement =
        '*{years}* years shipping mobile apps, *5+* production apps on the App Store and Google Play rated *4.3+*, crash rate cut from *3.5%* to under *1%*.',
    this.about = const SectionCopy(
      label: 'About',
      title: 'A craftsman of ',
      italicWord: 'mobile experiences',
      trailing: '.',
    ),
    this.experience = const SectionCopy(
      label: 'Work',
      title: "Where I've ",
      italicWord: 'shipped',
      trailing: '.',
    ),
    this.skills = const SectionCopy(
      label: 'Stack',
      title: 'My ',
      italicWord: 'arsenal',
      trailing: '.',
    ),
    this.projects = const SectionCopy(
      label: 'Projects',
      title: 'Selected ',
      italicWord: 'works',
      trailing: '.',
    ),
    this.background = const SectionCopy(
      label: 'Background',
      title: 'Training & ',
      italicWord: 'languages',
      trailing: '.',
    ),
    this.publications = const SectionCopy(
      label: 'Publications',
      title: 'Words & ',
      italicWord: 'talks',
      trailing: '.',
    ),
    this.educationLabel = 'Education',
    this.languagesLabel = 'Languages',
    this.ctaEyebrow = 'Open to senior mobile roles · Remote or Riyadh',
    this.ctaTitle = "Let's *build* something.",
    this.heroYearsLabel = '{years}+ years in mobile',
    this.heroScrollLabel = 'SCROLL',
    this.navMenuLabel = 'NAVIGATE',
    this.experienceCounter = 'NO. {n} · {total} TOTAL',
    this.experienceCurrentLabel = 'NOW',
    this.projectIosLabel = 'iOS',
    this.projectAndroidLabel = 'Android',
    this.projectLinkLabel = 'Link',
    this.footerCopyright = '© {year} {name}',
    this.footerTopLabel = 'TOP',
    this.footerNote = '',
  });

  static const defaults = SiteCopy();

  // Hero
  final String heroEyebrow;
  final String heroPrimaryCta;
  final String heroContactCta;
  final String heroDownloadCta;

  // Nav
  final String navDownloadLabel;

  // About
  final String aboutStatement;

  // Section headers (numbers 01–06 are derived from order, not stored).
  final SectionCopy about;
  final SectionCopy experience;
  final SectionCopy skills;
  final SectionCopy projects;
  final SectionCopy background;
  final SectionCopy publications;

  // Background column titles
  final String educationLabel;
  final String languagesLabel;

  // Contact banner
  final String ctaEyebrow;
  final String ctaTitle;

  // Footer
  final String footerNote;

  // Hero meta row + scroll cue
  final String heroYearsLabel;
  final String heroScrollLabel;

  // Mobile menu sheet heading
  final String navMenuLabel;

  // Experience card tags. `{n}` = card number, `{total}` = visible count.
  final String experienceCounter;
  final String experienceCurrentLabel;

  // Project link chip labels (GitHub / GitLab / pub.dev are derived from the
  // URL host; [projectLinkLabel] is the fallback for any other host).
  final String projectIosLabel;
  final String projectAndroidLabel;
  final String projectLinkLabel;

  // Footer copyright line (`{name}` = full name) and back-to-top button.
  final String footerCopyright;
  final String footerTopLabel;

  /// Keys of the plain string fields, in editor order.
  static const scalarKeys = [
    'heroEyebrow',
    'heroPrimaryCta',
    'heroContactCta',
    'heroDownloadCta',
    'navDownloadLabel',
    'aboutStatement',
    'educationLabel',
    'languagesLabel',
    'ctaEyebrow',
    'ctaTitle',
    'footerNote',
    'heroYearsLabel',
    'heroScrollLabel',
    'navMenuLabel',
    'experienceCounter',
    'experienceCurrentLabel',
    'projectIosLabel',
    'projectAndroidLabel',
    'projectLinkLabel',
    'footerCopyright',
    'footerTopLabel',
  ];

  /// Keys of the section-header groups, in page order.
  static const sectionKeys = [
    'about',
    'experience',
    'skills',
    'projects',
    'background',
    'publications',
  ];

  SectionCopy section(String key) => switch (key) {
        'about' => about,
        'experience' => experience,
        'skills' => skills,
        'projects' => projects,
        'background' => background,
        'publications' => publications,
        _ => const SectionCopy(),
      };

  /// Reads a field by key: a scalar (`heroEyebrow`) or a dotted section field
  /// (`about.title`). Unknown keys read as empty.
  String field(String key) {
    final dot = key.indexOf('.');
    if (dot > 0) {
      return section(key.substring(0, dot)).field(key.substring(dot + 1));
    }
    return switch (key) {
      'heroEyebrow' => heroEyebrow,
      'heroPrimaryCta' => heroPrimaryCta,
      'heroContactCta' => heroContactCta,
      'heroDownloadCta' => heroDownloadCta,
      'navDownloadLabel' => navDownloadLabel,
      'aboutStatement' => aboutStatement,
      'educationLabel' => educationLabel,
      'languagesLabel' => languagesLabel,
      'ctaEyebrow' => ctaEyebrow,
      'ctaTitle' => ctaTitle,
      'footerNote' => footerNote,
      'heroYearsLabel' => heroYearsLabel,
      'heroScrollLabel' => heroScrollLabel,
      'navMenuLabel' => navMenuLabel,
      'experienceCounter' => experienceCounter,
      'experienceCurrentLabel' => experienceCurrentLabel,
      'projectIosLabel' => projectIosLabel,
      'projectAndroidLabel' => projectAndroidLabel,
      'projectLinkLabel' => projectLinkLabel,
      'footerCopyright' => footerCopyright,
      'footerTopLabel' => footerTopLabel,
      _ => '',
    };
  }

  /// Returns a copy with one field replaced, addressed the same way as
  /// [field]. Unknown keys return `this` unchanged.
  SiteCopy setField(String key, String value) {
    final dot = key.indexOf('.');
    if (dot > 0) {
      final name = key.substring(0, dot);
      final updated = section(name).setField(key.substring(dot + 1), value);
      return switch (name) {
        'about' => copyWith(about: updated),
        'experience' => copyWith(experience: updated),
        'skills' => copyWith(skills: updated),
        'projects' => copyWith(projects: updated),
        'background' => copyWith(background: updated),
        'publications' => copyWith(publications: updated),
        _ => this,
      };
    }
    return switch (key) {
      'heroEyebrow' => copyWith(heroEyebrow: value),
      'heroPrimaryCta' => copyWith(heroPrimaryCta: value),
      'heroContactCta' => copyWith(heroContactCta: value),
      'heroDownloadCta' => copyWith(heroDownloadCta: value),
      'navDownloadLabel' => copyWith(navDownloadLabel: value),
      'aboutStatement' => copyWith(aboutStatement: value),
      'educationLabel' => copyWith(educationLabel: value),
      'languagesLabel' => copyWith(languagesLabel: value),
      'ctaEyebrow' => copyWith(ctaEyebrow: value),
      'ctaTitle' => copyWith(ctaTitle: value),
      'footerNote' => copyWith(footerNote: value),
      'heroYearsLabel' => copyWith(heroYearsLabel: value),
      'heroScrollLabel' => copyWith(heroScrollLabel: value),
      'navMenuLabel' => copyWith(navMenuLabel: value),
      'experienceCounter' => copyWith(experienceCounter: value),
      'experienceCurrentLabel' => copyWith(experienceCurrentLabel: value),
      'projectIosLabel' => copyWith(projectIosLabel: value),
      'projectAndroidLabel' => copyWith(projectAndroidLabel: value),
      'projectLinkLabel' => copyWith(projectLinkLabel: value),
      'footerCopyright' => copyWith(footerCopyright: value),
      'footerTopLabel' => copyWith(footerTopLabel: value),
      _ => this,
    };
  }

  SiteCopy copyWith({
    String? heroEyebrow,
    String? heroPrimaryCta,
    String? heroContactCta,
    String? heroDownloadCta,
    String? navDownloadLabel,
    String? aboutStatement,
    SectionCopy? about,
    SectionCopy? experience,
    SectionCopy? skills,
    SectionCopy? projects,
    SectionCopy? background,
    SectionCopy? publications,
    String? educationLabel,
    String? languagesLabel,
    String? ctaEyebrow,
    String? ctaTitle,
    String? footerNote,
    String? heroYearsLabel,
    String? heroScrollLabel,
    String? navMenuLabel,
    String? experienceCounter,
    String? experienceCurrentLabel,
    String? projectIosLabel,
    String? projectAndroidLabel,
    String? projectLinkLabel,
    String? footerCopyright,
    String? footerTopLabel,
  }) {
    return SiteCopy(
      heroEyebrow: heroEyebrow ?? this.heroEyebrow,
      heroPrimaryCta: heroPrimaryCta ?? this.heroPrimaryCta,
      heroContactCta: heroContactCta ?? this.heroContactCta,
      heroDownloadCta: heroDownloadCta ?? this.heroDownloadCta,
      navDownloadLabel: navDownloadLabel ?? this.navDownloadLabel,
      aboutStatement: aboutStatement ?? this.aboutStatement,
      about: about ?? this.about,
      experience: experience ?? this.experience,
      skills: skills ?? this.skills,
      projects: projects ?? this.projects,
      background: background ?? this.background,
      publications: publications ?? this.publications,
      educationLabel: educationLabel ?? this.educationLabel,
      languagesLabel: languagesLabel ?? this.languagesLabel,
      ctaEyebrow: ctaEyebrow ?? this.ctaEyebrow,
      ctaTitle: ctaTitle ?? this.ctaTitle,
      footerNote: footerNote ?? this.footerNote,
      heroYearsLabel: heroYearsLabel ?? this.heroYearsLabel,
      heroScrollLabel: heroScrollLabel ?? this.heroScrollLabel,
      navMenuLabel: navMenuLabel ?? this.navMenuLabel,
      experienceCounter: experienceCounter ?? this.experienceCounter,
      experienceCurrentLabel: experienceCurrentLabel ?? this.experienceCurrentLabel,
      projectIosLabel: projectIosLabel ?? this.projectIosLabel,
      projectAndroidLabel: projectAndroidLabel ?? this.projectAndroidLabel,
      projectLinkLabel: projectLinkLabel ?? this.projectLinkLabel,
      footerCopyright: footerCopyright ?? this.footerCopyright,
      footerTopLabel: footerTopLabel ?? this.footerTopLabel,
    );
  }

  Map<String, dynamic> toJson() => {
        for (final k in scalarKeys) k: field(k),
        'sections': {
          for (final k in sectionKeys) k: section(k).toJson(),
        },
      };

  /// Every missing key falls back to [defaults], so JSON exported before a
  /// field existed (or hand-edited) never blanks a heading.
  factory SiteCopy.fromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) return defaults;
    final sections = raw['sections'];
    SectionCopy sec(String key) => SectionCopy.fromJson(
          sections is Map<String, dynamic> ? sections[key] : null,
          defaults.section(key),
        );
    String str(String key) => raw[key] as String? ?? defaults.field(key);
    return SiteCopy(
      heroEyebrow: str('heroEyebrow'),
      heroPrimaryCta: str('heroPrimaryCta'),
      heroContactCta: str('heroContactCta'),
      heroDownloadCta: str('heroDownloadCta'),
      navDownloadLabel: str('navDownloadLabel'),
      aboutStatement: str('aboutStatement'),
      about: sec('about'),
      experience: sec('experience'),
      skills: sec('skills'),
      projects: sec('projects'),
      background: sec('background'),
      publications: sec('publications'),
      educationLabel: str('educationLabel'),
      languagesLabel: str('languagesLabel'),
      ctaEyebrow: str('ctaEyebrow'),
      ctaTitle: str('ctaTitle'),
      footerNote: str('footerNote'),
      heroYearsLabel: str('heroYearsLabel'),
      heroScrollLabel: str('heroScrollLabel'),
      navMenuLabel: str('navMenuLabel'),
      experienceCounter: str('experienceCounter'),
      experienceCurrentLabel: str('experienceCurrentLabel'),
      projectIosLabel: str('projectIosLabel'),
      projectAndroidLabel: str('projectAndroidLabel'),
      projectLinkLabel: str('projectLinkLabel'),
      footerCopyright: str('footerCopyright'),
      footerTopLabel: str('footerTopLabel'),
    );
  }

  @override
  List<Object?> get props => [
        heroEyebrow,
        heroPrimaryCta,
        heroContactCta,
        heroDownloadCta,
        navDownloadLabel,
        aboutStatement,
        about,
        experience,
        skills,
        projects,
        background,
        publications,
        educationLabel,
        languagesLabel,
        ctaEyebrow,
        ctaTitle,
        footerNote,
        heroYearsLabel,
        heroScrollLabel,
        navMenuLabel,
        experienceCounter,
        experienceCurrentLabel,
        projectIosLabel,
        projectAndroidLabel,
        projectLinkLabel,
        footerCopyright,
        footerTopLabel,
      ];
}

// ---------------------------------------------------------------------------
// Tokens & accent markup
// ---------------------------------------------------------------------------

/// Replaces `{year}` with the current calendar year, `{years}` with the
/// zero-padded years of experience and `{name}` with the full name, so copy
/// like `Available · {year}` never goes stale.
String resolveCopyTokens(
  String text, {
  required int years,
  int? year,
  String name = '',
}) {
  return text
      .replaceAll('{years}', years.toString().padLeft(2, '0'))
      .replaceAll('{year}', (year ?? DateTime.now().year).toString())
      .replaceAll('{name}', name);
}

/// One run of copy: [accent] is true for text that was wrapped in asterisks.
class CopySegment {
  const CopySegment(this.text, {this.accent = false});
  final String text;
  final bool accent;
}

final _accentPattern = RegExp(r'\*([^*]+)\*');

/// Splits `Let's *build* something.` into
/// `[Let's ][build (accent)][ something.]`. Unbalanced or empty asterisks are
/// left as literal text.
List<CopySegment> parseAccentMarkup(String text) {
  final out = <CopySegment>[];
  var cursor = 0;
  for (final m in _accentPattern.allMatches(text)) {
    if (m.start > cursor) out.add(CopySegment(text.substring(cursor, m.start)));
    out.add(CopySegment(m.group(1)!, accent: true));
    cursor = m.end;
  }
  if (cursor < text.length) out.add(CopySegment(text.substring(cursor)));
  return out;
}

/// Plain-text rendering of accent markup (for semantics labels and tests).
String stripAccentMarkup(String text) =>
    parseAccentMarkup(text).map((s) => s.text).join();
