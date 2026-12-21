import 'dart:convert';

import '../../domain/models/game_snapshot.dart';
import '../services/local_storage_service.dart';

/// Single source of truth for saving and restoring HydroBubble game progression.
class GameProgressRepository {
  GameProgressRepository({LocalStorageService? storage})
    : _storage = storage ?? const LocalStorageService();

  static const String _snapshotKey = 'hydro_bubble_lab_snapshot_v1';

  final LocalStorageService _storage;

  Future<GameSnapshot> load() async {
    try {
      final raw = await _storage.readString(_snapshotKey);
      if (raw == null || raw.isEmpty) {
        return GameSnapshot.initial();
      }
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return GameSnapshot.fromJson(decoded);
      }
      return GameSnapshot.initial();
    } catch (_) {
      return GameSnapshot.initial();
    }
  }

  Future<void> save(GameSnapshot snapshot) async {
    try {
      final encoded = jsonEncode(snapshot.toJson());
      await _storage.writeString(_snapshotKey, encoded);
    } catch (_) {
      // Ignore storage write errors in restricted/private browser contexts.
    }
  }

  Future<void> clear() async {
    try {
      await _storage.remove(_snapshotKey);
    } catch (_) {
      // Ignore storage clear errors.
    }
  }
}
