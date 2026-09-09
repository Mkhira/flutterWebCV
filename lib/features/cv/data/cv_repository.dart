import 'package:flutter/foundation.dart';

import '../domain/cv_data.dart';

/// Where the app currently stands with respect to publishing edits.
enum CvSyncStatus {
  /// Nothing pending; what the cubit holds is what visitors see.
  synced,

  /// A remote write is queued or in flight.
  saving,

  /// The last remote write failed. [CvSyncState.message] explains why.
  error,

  /// Edits are kept on this device only (no remote backend, or not signed in).
  localOnly,
}

@immutable
class CvSyncState {
  const CvSyncState(this.status, {this.message});

  final CvSyncStatus status;
  final String? message;

  static const synced = CvSyncState(CvSyncStatus.synced);
  static const saving = CvSyncState(CvSyncStatus.saving);
  static const localOnly = CvSyncState(CvSyncStatus.localOnly);

  @override
  bool operator ==(Object other) =>
      other is CvSyncState &&
      other.status == status &&
      other.message == message;

  @override
  int get hashCode => Object.hash(status, message);
}

/// Storage contract the [CvCubit] talks to. Implementations must return a
/// usable [CvData] synchronously from [load] (a cached copy or the seed) so
/// the UI can paint immediately; remote refreshes happen through [hydrate].
abstract class CvRepository {
  /// Current best-known CV: the local cache, or the compiled-in seed.
  CvData load();

  /// Persist [data]. Implementations may debounce remote writes; the local
  /// cache must be updated before this future completes.
  Future<void> save(CvData data);

  /// Force any debounced remote write out now. No-op when nothing pending.
  Future<void> flush();

  /// Refresh the local cache from the remote source. Returns `true` when a
  /// remote copy existed and was applied.
  Future<bool> hydrate();

  /// Publishing state for the dashboard's status badge.
  ValueListenable<CvSyncState> get syncState;

  /// Pretty-printed JSON for download/sharing.
  String exportJson(CvData data);

  /// Parses [raw] into [CvData], validating minimum structure.
  CvData importJson(String raw);
}
