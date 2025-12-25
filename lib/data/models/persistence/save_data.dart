import 'package:freezed_annotation/freezed_annotation.dart';

import '../state/game_state.dart';

part 'save_data.freezed.dart';
part 'save_data.g.dart';

/// Saved game data for continuing a run
@freezed
class SaveData with _$SaveData {
  const factory SaveData({
    /// Unique save ID
    required String id,

    /// When the save was created
    required DateTime timestamp,

    /// Complete game state
    required GameState gameState,

    /// Total play time
    required Duration playTime,

    /// Theme pack ID used
    required String themeId,
  }) = _SaveData;

  factory SaveData.fromJson(Map<String, dynamic> json) =>
      _$SaveDataFromJson(json);
}
