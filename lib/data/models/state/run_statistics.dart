import 'package:freezed_annotation/freezed_annotation.dart';

part 'run_statistics.freezed.dart';
part 'run_statistics.g.dart';

/// Statistics for the current game run
@freezed
class RunStatistics with _$RunStatistics {
  const factory RunStatistics({
    /// Total enemies defeated
    @Default(0) int enemiesDefeated,

    /// Total bosses defeated
    @Default(0) int bossesDefeated,

    /// Total XP gained
    @Default(0) int totalXpGained,

    /// Total currency gained
    @Default(0) int totalCurrencyGained,

    /// Total currency spent
    @Default(0) int totalCurrencySpent,

    /// Total HP healed
    @Default(0) int totalHpHealed,

    /// Total damage dealt
    @Default(0) int totalDamageDealt,

    /// Total damage taken
    @Default(0) int totalDamageTaken,

    /// Total dice rolled
    @Default(0) int totalDiceRolled,

    /// Total criticals rolled
    @Default(0) int totalCriticals,

    /// Total rerolls used
    @Default(0) int totalRerolls,

    /// Total consumables used
    @Default(0) int totalConsumablesUsed,

    /// Total skills used
    @Default(0) int totalSkillsUsed,
  }) = _RunStatistics;

  const RunStatistics._();

  /// Create empty statistics
  factory RunStatistics.empty() => const RunStatistics();

  factory RunStatistics.fromJson(Map<String, dynamic> json) =>
      _$RunStatisticsFromJson(json);
}
