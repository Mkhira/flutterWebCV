import 'cv_data.dart';

/// Facts derived from [CvData] so the public page never hard-codes numbers
/// that drift as the CV is edited (years of experience, initials, and so on).
extension CvInsights on CvData {
  /// Whole years between the earliest experience start date and today.
  /// Dates are free text ("Aug 2020"); we take the first 4-digit year found.
  /// Returns 0 when nothing parses so callers can hide the stat.
  int get yearsOfExperience {
    final years = experience
        .map((e) => _year(e.startDate))
        .whereType<int>()
        .toList();
    if (years.isEmpty) return 0;
    final earliest = years.reduce((a, b) => a < b ? a : b);
    final now = DateTime.now().year;
    return (now - earliest).clamp(0, 60);
  }

  /// Two-letter monogram from the full name, e.g. "Mohamed Khaled Khira" → MK.
  String get initials {
    final parts = personal.fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'CV';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  /// Distinct technologies across visible projects, in first-seen order.
  List<String> get projectStack {
    final seen = <String>{};
    final out = <String>[];
    for (final p in projects.where((p) => p.visible)) {
      for (final s in p.stack) {
        if (seen.add(s.toLowerCase())) out.add(s);
      }
    }
    return out;
  }

  static int? _year(String raw) {
    final m = RegExp(r'(19|20)\d{2}').firstMatch(raw);
    return m == null ? null : int.tryParse(m.group(0)!);
  }
}
