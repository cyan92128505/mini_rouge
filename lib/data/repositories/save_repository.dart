import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/persistence/save_data.dart';
import '../models/state/game_state.dart';

/// Repository for managing game save data
class SaveRepository {
  static const String _boxName = 'saves';
  static const String _currentSaveKey = 'current';

  Box<String>? _box;

  /// Initialize the repository
  Future<void> init() async {
    _box = await Hive.openBox<String>(_boxName);
  }

  /// Check if repository is initialized
  bool get isInitialized => _box != null && _box!.isOpen;

  /// Save current game state
  Future<void> save(GameState state, String themeId) async {
    _ensureInitialized();

    final saveData = SaveData(
      id: _currentSaveKey,
      timestamp: DateTime.now(),
      gameState: state,
      playTime: state.playTime,
      themeId: themeId,
    );

    final json = jsonEncode(saveData.toJson());
    await _box!.put(_currentSaveKey, json);
  }

  /// Load saved game state
  SaveData? load() {
    _ensureInitialized();

    final json = _box!.get(_currentSaveKey);
    if (json == null) return null;

    try {
      final data = jsonDecode(json) as Map<String, dynamic>;
      return SaveData.fromJson(data);
    } catch (e) {
      // Corrupted save, return null
      return null;
    }
  }

  /// Check if a save exists
  bool hasSave() {
    _ensureInitialized();
    return _box!.containsKey(_currentSaveKey);
  }

  /// Delete current save
  Future<void> deleteSave() async {
    _ensureInitialized();
    await _box!.delete(_currentSaveKey);
  }

  /// Close the repository
  Future<void> close() async {
    await _box?.close();
    _box = null;
  }

  void _ensureInitialized() {
    if (!isInitialized) {
      throw StateError('SaveRepository not initialized. Call init() first.');
    }
  }
}
