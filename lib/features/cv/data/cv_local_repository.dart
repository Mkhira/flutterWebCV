import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/cv_data.dart';
import 'cv_default_data.dart';

/// Thrown by [CvLocalRepository.importJson] when the input JSON is malformed
/// or missing the minimum required structure.
class CvImportException implements Exception {
  CvImportException(this.message);
  final String message;
  @override
  String toString() => 'CvImportException: $message';
}

/// Persists [CvData] in `SharedPreferences` under the same key the HTML app
/// uses (`cv_data_v7`), so JSON exported by either version is interchangeable.
class CvLocalRepository {
  CvLocalRepository(this._prefs);

  static const storageKey = 'cv_data_v7';

  final SharedPreferences _prefs;

  CvData load() {
    final raw = _prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return defaultCvData;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return defaultCvData;
      return _merge(defaultCvData, decoded);
    } catch (_) {
      // Corrupt blob in storage — fall back to defaults rather than crash.
      return defaultCvData;
    }
  }

  Future<void> save(CvData data) async {
    await _prefs.setString(storageKey, jsonEncode(data.toJson()));
  }

  Future<void> reset() async {
    await _prefs.remove(storageKey);
  }

  /// Pretty-printed JSON for download/sharing.
  String exportJson(CvData data) {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(data.toJson());
  }

  /// Parses [raw] into [CvData], validating it has at minimum a `personal`
  /// object and an `experience` list (matching the contract documented in
  /// the implementation plan). Missing optional fields fall back to defaults.
  CvData importJson(String raw) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (e) {
      throw CvImportException('Invalid JSON: $e');
    }
    if (decoded is! Map<String, dynamic>) {
      throw CvImportException('Top-level JSON must be an object.');
    }
    if (decoded['personal'] is! Map) {
      throw CvImportException('Missing or invalid "personal" object.');
    }
    if (decoded['experience'] is! List) {
      throw CvImportException('Missing or invalid "experience" list.');
    }
    return _merge(defaultCvData, decoded);
  }

  /// Merge incoming JSON onto the default skeleton so missing optional fields
  /// inherit defaults rather than become empty/null.
  CvData _merge(CvData base, Map<String, dynamic> incoming) {
    final personal = incoming['personal'] is Map<String, dynamic>
        ? PersonalInfo.fromJson(incoming['personal'] as Map<String, dynamic>)
        : base.personal;

    return base.copyWith(
      personal: personal,
      summary: incoming['summary'] is String
          ? incoming['summary'] as String
          : base.summary,
      quote: incoming['quote'] is String
          ? incoming['quote'] as String
          : base.quote,
      experience: incoming['experience'] is List
          ? (incoming['experience'] as List)
              .whereType<Map<String, dynamic>>()
              .map(ExperienceItem.fromJson)
              .toList(growable: false)
          : base.experience,
      skills: incoming['skills'] is List
          ? (incoming['skills'] as List)
              .whereType<Map<String, dynamic>>()
              .map(SkillGroup.fromJson)
              .toList(growable: false)
          : base.skills,
      projects: incoming['projects'] is List
          ? (incoming['projects'] as List)
              .whereType<Map<String, dynamic>>()
              .map(ProjectItem.fromJson)
              .toList(growable: false)
          : base.projects,
      education: incoming['education'] is List
          ? (incoming['education'] as List)
              .whereType<Map<String, dynamic>>()
              .map(EducationItem.fromJson)
              .toList(growable: false)
          : base.education,
      languages: incoming['languages'] is List
          ? (incoming['languages'] as List)
              .whereType<Map<String, dynamic>>()
              .map(LanguageItem.fromJson)
              .toList(growable: false)
          : base.languages,
      publications: incoming['publications'] is List
          ? (incoming['publications'] as List)
              .whereType<Map<String, dynamic>>()
              .map(PublicationItem.fromJson)
              .toList(growable: false)
          : base.publications,
      auth: incoming['auth'] is Map<String, dynamic>
          ? AuthSettings.fromJson(incoming['auth'] as Map<String, dynamic>)
          : base.auth,
    );
  }
}
