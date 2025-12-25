import 'package:freezed_annotation/freezed_annotation.dart';

part 'game_balance_config.freezed.dart';
part 'game_balance_config.g.dart';

/// Configuration for game balance values
@freezed
class GameBalanceConfig with _$GameBalanceConfig {
  const factory GameBalanceConfig({
    /// Maximum character level
    required int maxLevel,

    /// XP thresholds for each level (index = level - 1)
    required List<int> xpThresholds,

    /// Conversion ratio of excess XP to HP at max level
    required double xpToHpRatio,

    /// XP cost for feat (reroll)
    required int featXpCost,

    /// HP cost for feat (reroll)
    required int featHpCost,

    /// HP loss when supply is depleted
    required int supplyDepletionHpLoss,

    /// Maximum consumables player can hold
    required int maxConsumables,

    /// Maximum armor value
    @Default(5) int maxArmor,

    /// DOT debuff damage per roll
    @Default(1) int dotDamage,

    /// Reduce debuff penalty to dice
    @Default(1) int reducePenalty,

    /// Weaken ability XP loss
    @Default(2) int weakenXpLoss,

    /// Rest event heal amount
    @Default(3) int restHealAmount,

    /// Rest event search gold
    @Default(2) int restSearchGold,

    /// Check reward gold amount
    @Default(3) int checkRewardGold,

    /// Check risk damage amount
    @Default(2) int checkRiskDamage,

    /// Convert shrine cost
    @Default(3) int convertCost,

    /// Convert shrine heal amount
    @Default(4) int convertHeal,

    /// Treasure gold amount
    @Default(5) int treasureGold,

    /// Random event gold amount
    @Default(3) int randomEventGold,
  }) = _GameBalanceConfig;

  const GameBalanceConfig._();

  /// Get XP threshold for a specific level
  int getXpThreshold(int level) {
    if (level < 1) return 0;
    if (level > xpThresholds.length) return xpThresholds.last;
    return xpThresholds[level - 1];
  }

  /// Get dice count for a specific level (level = dice count)
  int getDiceCount(int level) => level.clamp(1, maxLevel);

  /// Create default balance config
  factory GameBalanceConfig.defaults() => const GameBalanceConfig(
        maxLevel: 6,
        xpThresholds: [0, 6, 12, 18, 24, 30],
        xpToHpRatio: 0.5,
        featXpCost: 1,
        featHpCost: 2,
        supplyDepletionHpLoss: 3,
        maxConsumables: 2,
      );

  factory GameBalanceConfig.fromJson(Map<String, dynamic> json) =>
      _$GameBalanceConfigFromJson(json);
}
