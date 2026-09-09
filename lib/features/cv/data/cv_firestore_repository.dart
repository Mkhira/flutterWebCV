import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/cv_data.dart';
import 'cv_local_repository.dart';
import 'cv_repository.dart';

/// Cloud-backed store: the published CV is one Firestore document
/// (`site/cv`) holding the JSON as a string plus metadata. Firestore rules
/// let anyone read it and only the owner's Firebase Auth account write it.
///
/// A [CvLocalRepository] sits underneath as a cache so the page can paint
/// before the network answers, and so a flaky connection never blanks the
/// site. Every [save] updates the cache immediately and schedules a remote
/// write; rapid edits (one per keystroke in the dashboard) collapse into a
/// single write per [debounce] window.
class CvFirestoreRepository implements CvRepository {
  CvFirestoreRepository({
    required FirebaseFirestore firestore,
    required CvLocalRepository cache,
    required bool Function() canPublish,
    this.debounce = const Duration(milliseconds: 800),
  })  : _firestore = firestore,
        _cache = cache,
        _canPublish = canPublish;

  static const collectionId = 'site';
  static const documentId = 'cv';
  static const schemaVersion = 1;

  final FirebaseFirestore _firestore;
  final CvLocalRepository _cache;

  /// Whether the current session is allowed to write. Visitors never
  /// publish; without this guard a local-only edit would surface as a
  /// permission error.
  final bool Function() _canPublish;
  final Duration debounce;

  final _syncState = ValueNotifier<CvSyncState>(CvSyncState.synced);
  Timer? _timer;
  CvData? _pending;
  Future<void>? _inFlight;

  DocumentReference<Map<String, dynamic>> get _doc =>
      _firestore.collection(collectionId).doc(documentId);

  @override
  ValueListenable<CvSyncState> get syncState => _syncState;

  @override
  CvData load() => _cache.load();

  @override
  String exportJson(CvData data) => _cache.exportJson(data);

  @override
  CvData importJson(String raw) => _cache.importJson(raw);

  @override
  Future<bool> hydrate() async {
    final snapshot = await _doc.get();
    final data = decodeDocument(snapshot.data());
    if (data == null) return false;
    await _cache.save(data);
    return true;
  }

  /// Turns a raw `site/cv` document into [CvData]; `null` when the document
  /// is missing or malformed so callers fall back to the cache/seed.
  static CvData? decodeDocument(Map<String, dynamic>? fields) {
    final raw = fields?['json'];
    if (raw is! String || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return CvLocalRepository.parse(decoded);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(CvData data) async {
    await _cache.save(data);
    if (!_canPublish()) {
      _syncState.value = CvSyncState.localOnly;
      return;
    }
    _pending = data;
    _syncState.value = CvSyncState.saving;
    _timer?.cancel();
    _timer = Timer(debounce, () => unawaited(_writePending()));
  }

  @override
  Future<void> flush() async {
    _timer?.cancel();
    _timer = null;
    if (_pending != null) await _writePending();
    await _inFlight;
  }

  Future<void> _writePending() async {
    // Serialize writes so an older payload can never land after a newer one.
    await _inFlight;
    final data = _pending;
    if (data == null) return;
    _pending = null;
    final write = _doc.set({
      'json': jsonEncode(data.toJson()),
      'schemaVersion': schemaVersion,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    _inFlight = write;
    try {
      await write;
      if (_pending == null) _syncState.value = CvSyncState.synced;
    } on FirebaseException catch (e) {
      _syncState.value = CvSyncState(
        CvSyncStatus.error,
        message: e.code == 'permission-denied'
            ? 'Not allowed to publish. Sign in with the owner account.'
            : 'Publish failed: ${e.message ?? e.code}',
      );
    } catch (e) {
      _syncState.value =
          CvSyncState(CvSyncStatus.error, message: 'Publish failed: $e');
    } finally {
      _inFlight = null;
    }
  }

  void dispose() {
    _timer?.cancel();
    _syncState.dispose();
  }
}
