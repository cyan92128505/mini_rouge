import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/enums/game_result.dart';
import '../models/persistence/game_record.dart';
import '../models/persistence/player_statistics.dart';

/// Repository for managing game records and statistics
class RecordsRepository {
  static const String _recordsBoxName = 'records';
  static const String _statsBoxName = 'statistics';
  static const String _statsKey = 'player_stats';

  Box<String>? _recordsBox;
  Box<String>? _statsBox;

  /// Initialize the repository
  Future<void> init() async {
    _recordsBox = await Hive.openBox<String>(_recordsBoxName);
    _statsBox = await Hive.openBox<String>(_statsBoxName);
  }

  /// Check if repository is initialized
  bool get isInitialized =>
      _recordsBox != null &&
      _recordsBox!.isOpen &&
      _statsBox != null &&
      _statsBox!.isOpen;

  /// Add a new game record
  Future<void> addRecord(GameRecord record) async {
    _ensureInitialized();

    final json = jsonEncode(record.toJson());
    await _recordsBox!.put(record.id, json);

    // Update statistics
    await _updateStatistics(record);
  }

  /// Get all game records (sorted by timestamp, newest first)
  List<GameRecord> getAllRecords() {
    _ensureInitialized();

    final records = <GameRecord>[];
    for (final key in _recordsBox!.keys) {
      final json = _recordsBox!.get(key);
      if (json != null) {
        try {
          final data = jsonDecode(json) as Map<String, dynamic>;
          records.add(GameRecord.fromJson(data));
        } catch (_) {
          // Skip corrupted records
        }
      }
    }

    records.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return records;
  }

  /// Get recent records (limited count)
  List<GameRecord> getRecentRecords([int limit = 10]) {
    return getAllRecords().take(limit).toList();
  }

  /// Get player statistics
  PlayerStatistics getStatistics() {
    _ensureInitialized();

    final json = _statsBox!.get(_statsKey);
    if (json == null) return PlayerStatistics.empty();

    try {
      final data = jsonDecode(json) as Map<String, dynamic>;
      return PlayerStatistics.fromJson(data);
    } catch (_) {
      return PlayerStatistics.empty();
    }
  }

  /// Clear all records and statistics
  Future<void> clearAll() async {
    _ensureInitialized();
    await _recordsBox!.clear();
    await _statsBox!.clear();
  }

  /// Update statistics based on a new record
  Future<void> _updateStatistics(GameRecord record) async {
    var stats = getStatistics();

    final isVictory = record.result == GameResult.victory;
    final characterId = record.characterId;

    // Update games per character
    final gamesPerChar = Map<String, int>.from(stats.gamesPerCharacter);
    gamesPerChar[characterId] = (gamesPerChar[characterId] ?? 0) + 1;

    // Update wins per character
    final winsPerChar = Map<String, int>.from(stats.winsPerCharacter);
    if (isVictory) {
      winsPerChar[characterId] = (winsPerChar[characterId] ?? 0) + 1;
    }

    // Update fastest win
    Duration? fastestWin = stats.fastestWin;
    if (isVictory) {
      if (fastestWin == null || record.playTime < fastestWin) {
        fastestWin = record.playTime;
      }
    }

    stats = stats.copyWith(
      totalGames: stats.totalGames + 1,
      totalWins: isVictory ? stats.totalWins + 1 : stats.totalWins,
      gamesPerCharacter: gamesPerChar,
      winsPerCharacter: winsPerChar,
      fastestWin: fastestWin,
      totalEnemiesDefeated: stats.totalEnemiesDefeated + record.enemiesDefeated,
      totalXpEarned: stats.totalXpEarned + record.totalXpGained,
      totalCurrencyEarned: stats.totalCurrencyEarned + record.totalCurrencyGained,
      mostEnemiesDefeated: record.enemiesDefeated > stats.mostEnemiesDefeated
          ? record.enemiesDefeated
          : stats.mostEnemiesDefeated,
    );

    final json = jsonEncode(stats.toJson());
    await _statsBox!.put(_statsKey, json);
  }

  /// Close the repository
  Future<void> close() async {
    await _recordsBox?.close();
    await _statsBox?.close();
    _recordsBox = null;
    _statsBox = null;
  }

  void _ensureInitialized() {
    if (!isInitialized) {
      throw StateError('RecordsRepository not initialized. Call init() first.');
    }
  }
}
