import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/game_result.dart';

part 'game_record.freezed.dart';
part 'game_record.g.dart';

/// Record of a completed game
@freezed
class GameRecord with _$GameRecord {
  const factory GameRecord({
    /// Unique record ID
    required String id,

    /// When the game ended
    required DateTime timestamp,

    /// Character used
    required String characterId,

    /// Result (victory or defeat)
    required GameResult result,

    /// Final floor reached (0-indexed)
    required int finalFloor,

    /// Final area reached
    required int finalArea,

    /// Total play time
    required Duration playTime,

    /// Enemies defeated
    required int enemiesDefeated,

    /// Total XP gained
    required int totalXpGained,

    /// Total currency gained
    required int totalCurrencyGained,

    /// Cause of death (if defeated)
    String? deathCause,

    /// Theme pack used
    @Default('default') String themeId,
  }) = _GameRecord;

  factory GameRecord.fromJson(Map<String, dynamic> json) =>
      _$GameRecordFromJson(json);
}
