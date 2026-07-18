import 'dart:convert';

import 'package:hive_ce/hive.dart';

/// Persists mid-level progress so PLAY resumes where the user left off.
class GameSessionDatasource {
  GameSessionDatasource();

  /// In-memory store for unit tests (no Hive).
  GameSessionDatasource.memory() : _memory = <String, dynamic>{};

  static const boxName = 'game_session';

  Map<String, dynamic>? _memory;

  Future<void> init() async {
    if (_memory != null) return;
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox(boxName);
    }
  }

  Box get _box => Hive.box(boxName);

  dynamic _get(String key) {
    if (_memory != null) return _memory![key];
    return _box.get(key);
  }

  Future<void> _put(String key, dynamic value) async {
    if (_memory != null) {
      _memory![key] = value;
      return;
    }
    await _box.put(key, value);
  }

  Future<void> _clearAll() async {
    if (_memory != null) {
      _memory!.clear();
      return;
    }
    await _box.clear();
  }

  bool get hasSession => _get('levelId') != null;

  int? get levelId => _get('levelId') as int?;

  /// Atomic move steps: [{wellId, dr, dc}, ...]
  List<Map<String, dynamic>> get moves {
    final raw = _get('moves');
    if (raw is String && raw.isNotEmpty) {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }
    if (raw is List) {
      return raw
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }
    return [];
  }

  Future<void> saveSession({
    required int levelId,
    required List<Map<String, dynamic>> moves,
  }) async {
    await _put('levelId', levelId);
    await _put('moves', jsonEncode(moves));
    await _put('updatedAt', DateTime.now().toIso8601String());
  }

  Future<void> appendMove({
    required String wellId,
    required int dr,
    required int dc,
  }) async {
    final id = levelId;
    if (id == null) return;
    final next = [
      ...moves,
      {'wellId': wellId, 'dr': dr, 'dc': dc},
    ];
    await saveSession(levelId: id, moves: next);
  }

  Future<void> startLevel(int levelId) async {
    await saveSession(levelId: levelId, moves: []);
  }

  Future<void> clear() async {
    await _clearAll();
  }
}
