import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/game_status.dart';
import 'area_state.dart';
import 'player_state.dart';
import 'run_statistics.dart';

part 'game_state.freezed.dart';
part 'game_state.g.dart';

/// Complete state of the current game
@freezed
class GameState with _$GameState {
  const factory GameState({
    /// Current floor number (0-indexed)
    required int currentFloor,

    /// Current area number within floor (0-indexed)
    required int currentArea,

    /// Current node position within area (0-7)
    required int currentNode,

    /// Player state
    required PlayerState playerState,

    /// Current area state
    required AreaState areaState,

    /// Game status (in progress, victory, defeat)
    required GameStatus status,

    /// Statistics for this run
    required RunStatistics statistics,

    /// When the game started
    required DateTime startTime,

    /// ID of the theme pack being used
    @Default('default') String themeId,
  }) = _GameState;

  const GameState._();

  /// Create initial game state
  factory GameState.initial() => GameState(
        currentFloor: 0,
        currentArea: 0,
        currentNode: 0,
        playerState: PlayerState.empty(),
        areaState: AreaState.empty(),
        status: GameStatus.inProgress,
        statistics: RunStatistics.empty(),
        startTime: DateTime.now(),
      );

  /// Whether the game is over (win or lose)
  bool get isGameOver =>
      status == GameStatus.victory || status == GameStatus.defeat;

  /// Whether the game is still in progress
  bool get isInProgress => status == GameStatus.inProgress;

  /// Total play time
  Duration get playTime => DateTime.now().difference(startTime);

  factory GameState.fromJson(Map<String, dynamic> json) =>
      _$GameStateFromJson(json);
}
