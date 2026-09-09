import 'package:equatable/equatable.dart';

import 'site_copy.dart';

export 'site_copy.dart';

/// Immutable representation of the entire CV. JSON field names mirror the
/// HTML version's `DEFAULT_DATA` shape exactly so JSON exported from the HTML
/// app (`cv_data_v7`) round-trips into the Flutter app and vice versa.

class PersonalInfo extends Equatable {
  const PersonalInfo({
    this.fullName = '',
    this.title = '',
    this.location = '',
    this.phone = '',
    this.email = '',
    this.linkedin = '',
    this.github = '',
    this.portfolio = '',
  });

  final String fullName;
  final String title;
  final String location;
  final String phone;
  final String email;
  final String linkedin;
  final String github;
  final String portfolio;

  PersonalInfo copyWith({
    String? fullName,
    String? title,
    String? location,
    String? phone,
    String? email,
    String? linkedin,
    String? github,
    String? portfolio,
  }) {
    return PersonalInfo(
      fullName: fullName ?? this.fullName,
      title: title ?? this.title,
      location: location ?? this.location,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      linkedin: linkedin ?? this.linkedin,
      github: github ?? this.github,
      portfolio: portfolio ?? this.portfolio,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'title': title,
        'location': location,
        'phone': phone,
        'email': email,
        'linkedin': linkedin,
        'github': github,
        'portfolio': portfolio,
      };

  factory PersonalInfo.fromJson(Map<String, dynamic> json) => PersonalInfo(
        fullName: json['fullName'] as String? ?? '',
        title: json['title'] as String? ?? '',
        location: json['location'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        email: json['email'] as String? ?? '',
        linkedin: json['linkedin'] as String? ?? '',
        github: json['github'] as String? ?? '',
        portfolio: json['portfolio'] as String? ?? '',
      );

  @override
  List<Object?> get props =>
      [fullName, title, location, phone, email, linkedin, github, portfolio];
}

class ExperienceItem extends Equatable {
  const ExperienceItem({
    this.role = '',
    this.company = '',
    this.location = '',
    this.startDate = '',
    this.endDate = '',
    this.bullets = const [],
    this.visible = true,
  });

  final String role;
  final String company;
  final String location;
  final String startDate;
  final String endDate;
  final List<String> bullets;
  final bool visible;

  ExperienceItem copyWith({
    String? role,
    String? company,
    String? location,
    String? startDate,
    String? endDate,
    List<String>? bullets,
    bool? visible,
  }) {
    return ExperienceItem(
      role: role ?? this.role,
      company: company ?? this.company,
      location: location ?? this.location,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      bullets: bullets ?? this.bullets,
      visible: visible ?? this.visible,
    );
  }

  Map<String, dynamic> toJson() => {
        'role': role,
        'company': company,
        'location': location,
        'startDate': startDate,
        'endDate': endDate,
        'bullets': bullets,
        'visible': visible,
      };

  factory ExperienceItem.fromJson(Map<String, dynamic> json) => ExperienceItem(
        role: json['role'] as String? ?? '',
        company: json['company'] as String? ?? '',
        location: json['location'] as String? ?? '',
        startDate: json['startDate'] as String? ?? '',
        endDate: json['endDate'] as String? ?? '',
        bullets: _stringList(json['bullets']),
        visible: json['visible'] as bool? ?? true,
      );

  @override
  List<Object?> get props =>
      [role, company, location, startDate, endDate, bullets, visible];
}

class SkillGroup extends Equatable {
  const SkillGroup({
    this.category = '',
    this.items = const [],
    this.visible = true,
  });

  final String category;
  final List<String> items;
  final bool visible;

  SkillGroup copyWith({
    String? category,
    List<String>? items,
    bool? visible,
  }) {
    return SkillGroup(
      category: category ?? this.category,
      items: items ?? this.items,
      visible: visible ?? this.visible,
    );
  }

  Map<String, dynamic> toJson() => {
        'category': category,
        'items': items,
        'visible': visible,
      };

  factory SkillGroup.fromJson(Map<String, dynamic> json) => SkillGroup(
        category: json['category'] as String? ?? '',
        items: _stringList(json['items']),
        visible: json['visible'] as bool? ?? true,
      );

  @override
  List<Object?> get props => [category, items, visible];
}

class ProjectItem extends Equatable {
  const ProjectItem({
    this.name = '',
    this.role = '',
    this.tagline = '',
    this.iosUrl = '',
    this.androidUrl = '',
    this.linkUrl = '',
    this.repoUrl = '',
    this.bullets = const [],
    this.stack = const [],
    this.visible = true,
  });

  final String name;
  final String role;
  final String tagline;
  final String iosUrl;
  final String androidUrl;
  final String linkUrl;

  /// Source repository, shown as a GitHub / GitLab chip next to [linkUrl].
  final String repoUrl;
  final List<String> bullets;

  /// Technologies used on the project, rendered as chips on the public page
  /// and as a "Stack:" line in the DOCX. Optional in JSON for backwards
  /// compatibility with exports from the HTML version.
  final List<String> stack;
  final bool visible;

  ProjectItem copyWith({
    String? name,
    String? role,
    String? tagline,
    String? iosUrl,
    String? androidUrl,
    String? linkUrl,
    String? repoUrl,
    List<String>? bullets,
    List<String>? stack,
    bool? visible,
  }) {
    return ProjectItem(
      name: name ?? this.name,
      role: role ?? this.role,
      tagline: tagline ?? this.tagline,
      iosUrl: iosUrl ?? this.iosUrl,
      androidUrl: androidUrl ?? this.androidUrl,
      linkUrl: linkUrl ?? this.linkUrl,
      repoUrl: repoUrl ?? this.repoUrl,
      bullets: bullets ?? this.bullets,
      stack: stack ?? this.stack,
      visible: visible ?? this.visible,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'role': role,
        'tagline': tagline,
        'iosUrl': iosUrl,
        'androidUrl': androidUrl,
        'linkUrl': linkUrl,
        'repoUrl': repoUrl,
        'bullets': bullets,
        'stack': stack,
        'visible': visible,
      };

  factory ProjectItem.fromJson(Map<String, dynamic> json) => ProjectItem(
        name: json['name'] as String? ?? '',
        role: json['role'] as String? ?? '',
        tagline: json['tagline'] as String? ?? '',
        iosUrl: json['iosUrl'] as String? ?? '',
        androidUrl: json['androidUrl'] as String? ?? '',
        linkUrl: json['linkUrl'] as String? ?? '',
        repoUrl: json['repoUrl'] as String? ?? '',
        bullets: _stringList(json['bullets']),
        stack: _stringList(json['stack']),
        visible: json['visible'] as bool? ?? true,
      );

  @override
  List<Object?> get props => [
        name,
        role,
        tagline,
        iosUrl,
        androidUrl,
        linkUrl,
        repoUrl,
        bullets,
        stack,
        visible,
      ];
}

class EducationItem extends Equatable {
  const EducationItem({
    this.degree = '',
    this.school = '',
    this.startDate = '',
    this.endDate = '',
    this.visible = true,
  });

  final String degree;
  final String school;
  final String startDate;
  final String endDate;
  final bool visible;

  EducationItem copyWith({
    String? degree,
    String? school,
    String? startDate,
    String? endDate,
    bool? visible,
  }) {
    return EducationItem(
      degree: degree ?? this.degree,
      school: school ?? this.school,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      visible: visible ?? this.visible,
    );
  }

  Map<String, dynamic> toJson() => {
        'degree': degree,
        'school': school,
        'startDate': startDate,
        'endDate': endDate,
        'visible': visible,
      };

  factory EducationItem.fromJson(Map<String, dynamic> json) => EducationItem(
        degree: json['degree'] as String? ?? '',
        school: json['school'] as String? ?? '',
        startDate: json['startDate'] as String? ?? '',
        endDate: json['endDate'] as String? ?? '',
        visible: json['visible'] as bool? ?? true,
      );

  @override
  List<Object?> get props => [degree, school, startDate, endDate, visible];
}

class LanguageItem extends Equatable {
  const LanguageItem({
    this.name = '',
    this.level = '',
    this.visible = true,
  });

  final String name;
  final String level;
  final bool visible;

  LanguageItem copyWith({String? name, String? level, bool? visible}) {
    return LanguageItem(
      name: name ?? this.name,
      level: level ?? this.level,
      visible: visible ?? this.visible,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'level': level,
        'visible': visible,
      };

  factory LanguageItem.fromJson(Map<String, dynamic> json) => LanguageItem(
        name: json['name'] as String? ?? '',
        level: json['level'] as String? ?? '',
        visible: json['visible'] as bool? ?? true,
      );

  @override
  List<Object?> get props => [name, level, visible];
}

class PublicationItem extends Equatable {
  const PublicationItem({
    this.title = '',
    this.kind = '',
    this.description = '',
    this.link = '',
    this.visible = true,
  });

  final String title;
  final String kind;
  final String description;
  final String link;
  final bool visible;

  PublicationItem copyWith({
    String? title,
    String? kind,
    String? description,
    String? link,
    bool? visible,
  }) {
    return PublicationItem(
      title: title ?? this.title,
      kind: kind ?? this.kind,
      description: description ?? this.description,
      link: link ?? this.link,
      visible: visible ?? this.visible,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'kind': kind,
        'description': description,
        'link': link,
        'visible': visible,
      };

  factory PublicationItem.fromJson(Map<String, dynamic> json) =>
      PublicationItem(
        title: json['title'] as String? ?? '',
        kind: json['kind'] as String? ?? '',
        description: json['description'] as String? ?? '',
        link: json['link'] as String? ?? '',
        visible: json['visible'] as bool? ?? true,
      );

  @override
  List<Object?> get props => [title, kind, description, link, visible];
}

class CvData extends Equatable {
  const CvData({
    this.personal = const PersonalInfo(),
    this.summary = '',
    this.quote = '',
    this.expertise = const [],
    this.experience = const [],
    this.skills = const [],
    this.projects = const [],
    this.education = const [],
    this.languages = const [],
    this.publications = const [],
    this.siteCopy = SiteCopy.defaults,
  });

  final PersonalInfo personal;
  final String summary;
  final String quote;

  /// Short "core expertise" headline phrases (e.g. `Offline-First & Data
  /// Synchronization`). Shown as a ticker strip under the hero and as a
  /// one-line section in the DOCX, mirroring the CORE EXPERTISE block in the
  /// canonical résumé. Optional in JSON for older exports.
  final List<String> expertise;
  final List<ExperienceItem> experience;
  final List<SkillGroup> skills;
  final List<ProjectItem> projects;
  final List<EducationItem> education;
  final List<LanguageItem> languages;
  final List<PublicationItem> publications;

  /// Public-page wording (headings, hero buttons, banner, footer). Not part
  /// of the résumé itself, so the DOCX export ignores it.
  final SiteCopy siteCopy;

  CvData copyWith({
    PersonalInfo? personal,
    String? summary,
    String? quote,
    List<String>? expertise,
    List<ExperienceItem>? experience,
    List<SkillGroup>? skills,
    List<ProjectItem>? projects,
    List<EducationItem>? education,
    List<LanguageItem>? languages,
    List<PublicationItem>? publications,
    SiteCopy? siteCopy,
  }) {
    return CvData(
      personal: personal ?? this.personal,
      summary: summary ?? this.summary,
      quote: quote ?? this.quote,
      expertise: expertise ?? this.expertise,
      experience: experience ?? this.experience,
      skills: skills ?? this.skills,
      projects: projects ?? this.projects,
      education: education ?? this.education,
      languages: languages ?? this.languages,
      publications: publications ?? this.publications,
      siteCopy: siteCopy ?? this.siteCopy,
    );
  }

  Map<String, dynamic> toJson() => {
        'personal': personal.toJson(),
        'summary': summary,
        'quote': quote,
        'expertise': expertise,
        'experience': experience.map((e) => e.toJson()).toList(),
        'skills': skills.map((e) => e.toJson()).toList(),
        'projects': projects.map((e) => e.toJson()).toList(),
        'education': education.map((e) => e.toJson()).toList(),
        'languages': languages.map((e) => e.toJson()).toList(),
        'publications': publications.map((e) => e.toJson()).toList(),
        'siteCopy': siteCopy.toJson(),
      };

  factory CvData.fromJson(Map<String, dynamic> json) => CvData(
        personal: json['personal'] is Map<String, dynamic>
            ? PersonalInfo.fromJson(json['personal'] as Map<String, dynamic>)
            : const PersonalInfo(),
        summary: json['summary'] as String? ?? '',
        quote: json['quote'] as String? ?? '',
        expertise: _stringList(json['expertise']),
        experience: _list(json['experience'], ExperienceItem.fromJson),
        skills: _list(json['skills'], SkillGroup.fromJson),
        projects: _list(json['projects'], ProjectItem.fromJson),
        education: _list(json['education'], EducationItem.fromJson),
        languages: _list(json['languages'], LanguageItem.fromJson),
        publications: _list(json['publications'], PublicationItem.fromJson),
        siteCopy: SiteCopy.fromJson(json['siteCopy']),
      );

  @override
  List<Object?> get props => [
        personal,
        summary,
        quote,
        expertise,
        experience,
        skills,
        projects,
        education,
        languages,
        publications,
        siteCopy,
      ];
}

// ---------------------------------------------------------------------------
// Private helpers
// ---------------------------------------------------------------------------

List<String> _stringList(Object? raw) {
  if (raw is! List) return const [];
  return raw.map((e) => e?.toString() ?? '').toList(growable: false);
}

List<T> _list<T>(Object? raw, T Function(Map<String, dynamic>) build) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map<String, dynamic>>()
      .map(build)
      .toList(growable: false);
}
