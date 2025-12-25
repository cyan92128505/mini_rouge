import 'package:freezed_annotation/freezed_annotation.dart';

part 'player_statistics.freezed.dart';
part 'player_statistics.g.dart';

/// Lifetime player statistics across all games
@freezed
class PlayerStatistics with _$PlayerStatistics {
  const factory PlayerStatistics({
    /// Total games played
    @Default(0) int totalGames,

    /// Total games won
    @Default(0) int totalWins,

    /// Games played per character (keyed by character ID)
    @Default({}) Map<String, int> gamesPerCharacter,

    /// Wins per character (keyed by character ID)
    @Default({}) Map<String, int> winsPerCharacter,

    /// Fastest win time (null if no wins)
    Duration? fastestWin,

    /// Highest damage dealt in one hit
    @Default(0) int highestDamageInOneHit,

    /// Most enemies defeated in a single run
    @Default(0) int mostEnemiesDefeated,

    /// Total enemies defeated across all games
    @Default(0) int totalEnemiesDefeated,

    /// Total XP earned across all games
    @Default(0) int totalXpEarned,

    /// Total currency earned across all games
    @Default(0) int totalCurrencyEarned,
  }) = _PlayerStatistics;

  const PlayerStatistics._();

  /// Calculate overall win rate
  double get winRate => totalGames > 0 ? totalWins / totalGames : 0;

  /// Get win rate for a specific character
  double getCharacterWinRate(String characterId) {
    final games = gamesPerCharacter[characterId] ?? 0;
    final wins = winsPerCharacter[characterId] ?? 0;
    return games > 0 ? wins / games : 0;
  }

  /// Create empty statistics
  factory PlayerStatistics.empty() => const PlayerStatistics();

  factory PlayerStatistics.fromJson(Map<String, dynamic> json) =>
      _$PlayerStatisticsFromJson(json);
}
