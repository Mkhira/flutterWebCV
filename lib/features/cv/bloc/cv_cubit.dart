import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/cv_default_data.dart';
import '../data/cv_local_repository.dart';
import '../domain/cv_data.dart';

/// Holds the entire [CvData] in memory and writes through to disk on every
/// mutation. Exposes a fine-grained API instead of dumping the whole CvData
/// onto callers so the editor widgets stay readable.
class CvCubit extends Cubit<CvData> {
  CvCubit(this._repo) : super(_repo.load());

  final CvLocalRepository _repo;

  // ---------------------------------------------------------------------------
  // Top-level fields
  // ---------------------------------------------------------------------------

  void updatePersonal(PersonalInfo personal) {
    _emit(state.copyWith(personal: personal));
  }

  void updateSummary(String summary) {
    _emit(state.copyWith(summary: summary));
  }

  void updateQuote(String quote) {
    _emit(state.copyWith(quote: quote));
  }

  void updatePasswordHash(String hash) {
    _emit(state.copyWith(auth: state.auth.copyWith(passwordHash: hash)));
  }

  // ---------------------------------------------------------------------------
  // Experience CRUD + reorder
  // ---------------------------------------------------------------------------

  void addExperience([ExperienceItem? item]) {
    _emit(state.copyWith(experience: [
      ...state.experience,
      item ?? const ExperienceItem(visible: true),
    ]));
  }

  void updateExperience(int index, ExperienceItem item) {
    _emit(state.copyWith(experience: _replace(state.experience, index, item)));
  }

  void removeExperience(int index) {
    _emit(state.copyWith(experience: _removeAt(state.experience, index)));
  }

  void reorderExperience(int oldIndex, int newIndex) {
    _emit(state.copyWith(
      experience: _reorder(state.experience, oldIndex, newIndex),
    ));
  }

  // ---------------------------------------------------------------------------
  // Skills CRUD + reorder
  // ---------------------------------------------------------------------------

  void addSkillGroup([SkillGroup? item]) {
    _emit(state.copyWith(skills: [
      ...state.skills,
      item ?? const SkillGroup(visible: true),
    ]));
  }

  void updateSkillGroup(int index, SkillGroup item) {
    _emit(state.copyWith(skills: _replace(state.skills, index, item)));
  }

  void removeSkillGroup(int index) {
    _emit(state.copyWith(skills: _removeAt(state.skills, index)));
  }

  void reorderSkillGroup(int oldIndex, int newIndex) {
    _emit(state.copyWith(skills: _reorder(state.skills, oldIndex, newIndex)));
  }

  // ---------------------------------------------------------------------------
  // Projects CRUD + reorder
  // ---------------------------------------------------------------------------

  void addProject([ProjectItem? item]) {
    _emit(state.copyWith(projects: [
      ...state.projects,
      item ?? const ProjectItem(visible: true),
    ]));
  }

  void updateProject(int index, ProjectItem item) {
    _emit(state.copyWith(projects: _replace(state.projects, index, item)));
  }

  void removeProject(int index) {
    _emit(state.copyWith(projects: _removeAt(state.projects, index)));
  }

  void reorderProject(int oldIndex, int newIndex) {
    _emit(
      state.copyWith(projects: _reorder(state.projects, oldIndex, newIndex)),
    );
  }

  // ---------------------------------------------------------------------------
  // Education CRUD + reorder
  // ---------------------------------------------------------------------------

  void addEducation([EducationItem? item]) {
    _emit(state.copyWith(education: [
      ...state.education,
      item ?? const EducationItem(visible: true),
    ]));
  }

  void updateEducation(int index, EducationItem item) {
    _emit(state.copyWith(education: _replace(state.education, index, item)));
  }

  void removeEducation(int index) {
    _emit(state.copyWith(education: _removeAt(state.education, index)));
  }

  void reorderEducation(int oldIndex, int newIndex) {
    _emit(state.copyWith(
      education: _reorder(state.education, oldIndex, newIndex),
    ));
  }

  // ---------------------------------------------------------------------------
  // Languages CRUD + reorder
  // ---------------------------------------------------------------------------

  void addLanguage([LanguageItem? item]) {
    _emit(state.copyWith(languages: [
      ...state.languages,
      item ?? const LanguageItem(visible: true),
    ]));
  }

  void updateLanguage(int index, LanguageItem item) {
    _emit(state.copyWith(languages: _replace(state.languages, index, item)));
  }

  void removeLanguage(int index) {
    _emit(state.copyWith(languages: _removeAt(state.languages, index)));
  }

  void reorderLanguage(int oldIndex, int newIndex) {
    _emit(state.copyWith(
      languages: _reorder(state.languages, oldIndex, newIndex),
    ));
  }

  // ---------------------------------------------------------------------------
  // Publications CRUD + reorder
  // ---------------------------------------------------------------------------

  void addPublication([PublicationItem? item]) {
    _emit(state.copyWith(publications: [
      ...state.publications,
      item ?? const PublicationItem(visible: true),
    ]));
  }

  void updatePublication(int index, PublicationItem item) {
    _emit(state.copyWith(
      publications: _replace(state.publications, index, item),
    ));
  }

  void removePublication(int index) {
    _emit(state.copyWith(
      publications: _removeAt(state.publications, index),
    ));
  }

  void reorderPublication(int oldIndex, int newIndex) {
    _emit(state.copyWith(
      publications: _reorder(state.publications, oldIndex, newIndex),
    ));
  }

  // ---------------------------------------------------------------------------
  // Bulk operations: import / export / reset
  // ---------------------------------------------------------------------------

  String exportJson() => _repo.exportJson(state);

  /// Throws [CvImportException] on invalid input. Replaces state on success.
  void importJson(String raw) {
    final imported = _repo.importJson(raw);
    _emit(imported);
  }

  void resetToDefaults() {
    _emit(defaultCvData);
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  void _emit(CvData next) {
    emit(next);
    // Fire-and-forget persistence — UI doesn't await disk writes.
    _repo.save(next);
  }

  static List<T> _replace<T>(List<T> source, int index, T item) {
    final copy = List<T>.of(source);
    copy[index] = item;
    return List<T>.unmodifiable(copy);
  }

  static List<T> _removeAt<T>(List<T> source, int index) {
    final copy = List<T>.of(source)..removeAt(index);
    return List<T>.unmodifiable(copy);
  }

  static List<T> _reorder<T>(List<T> source, int oldIndex, int newIndex) {
    final copy = List<T>.of(source);
    // Matches ReorderableListView semantics: newIndex is the destination
    // before removal, so adjust when moving down.
    final target = newIndex > oldIndex ? newIndex - 1 : newIndex;
    final item = copy.removeAt(oldIndex);
    copy.insert(target, item);
    return List<T>.unmodifiable(copy);
  }
}
