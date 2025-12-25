import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_type_config.freezed.dart';
part 'event_type_config.g.dart';

/// Type-specific configuration for events
@freezed
class EventTypeConfig with _$EventTypeConfig {
  /// Configuration for combat events
  const factory EventTypeConfig.combat({
    /// Pool of enemy IDs that can be encountered
    required List<String> enemyPool,
  }) = CombatEventConfig;

  /// Configuration for boss events
  const factory EventTypeConfig.boss({
    /// Boss enemy ID
    required String bossId,

    /// Number of phases (each with separate HP)
    @Default(1) int phases,
  }) = BossEventConfig;

  /// Configuration for check events (reward or risk)
  const factory EventTypeConfig.check({
    /// Rewards keyed by event die result (1-6)
    required Map<String, RewardConfig> rewardsByDie,

    /// Penalties keyed by event die result (for risk events)
    Map<String, PenaltyConfig>? penaltiesByDie,
  }) = CheckEventConfig;

  /// Configuration for random events
  const factory EventTypeConfig.random({
    /// Outcomes keyed by event die result (1-6)
    required Map<String, RandomOutcomeConfig> outcomesByDie,
  }) = RandomEventConfig;

  /// Configuration for convert events
  const factory EventTypeConfig.convert({
    /// What resource to consume
    required String consumeType,

    /// Amount to consume
    required int consumeAmount,

    /// What to receive
    required String receiveType,

    /// Amount to receive
    required int receiveAmount,
  }) = ConvertEventConfig;

  /// Configuration for shop events
  const factory EventTypeConfig.shop({
    /// Items available in this shop
    required List<String> itemPool,

    /// Number of items to display
    @Default(3) int itemCount,
  }) = ShopEventConfig;

  /// Configuration for rest events
  const factory EventTypeConfig.rest({
    /// HP to restore if choosing heal
    required int healAmount,

    /// Supply to restore if choosing resupply
    required int supplyAmount,

    /// XP to gain if choosing train
    required int trainAmount,
  }) = RestEventConfig;

  factory EventTypeConfig.fromJson(Map<String, dynamic> json) =>
      _$EventTypeConfigFromJson(json);
}

/// Configuration for a reward
@freezed
class RewardConfig with _$RewardConfig {
  const factory RewardConfig({
    /// Type of reward (hp, xp, currency, consumable, etc.)
    required String type,

    /// Amount of reward
    required int amount,

    /// Optional specific item ID (for consumables)
    String? itemId,
  }) = _RewardConfig;

  factory RewardConfig.fromJson(Map<String, dynamic> json) =>
      _$RewardConfigFromJson(json);
}

/// Configuration for a penalty
@freezed
class PenaltyConfig with _$PenaltyConfig {
  const factory PenaltyConfig({
    /// Type of penalty (damage, debuff, lose_currency, etc.)
    required String type,

    /// Amount of penalty
    required int amount,

    /// Optional debuff type if type is 'debuff'
    String? debuffType,
  }) = _PenaltyConfig;

  factory PenaltyConfig.fromJson(Map<String, dynamic> json) =>
      _$PenaltyConfigFromJson(json);
}

/// Configuration for a random event outcome
@freezed
class RandomOutcomeConfig with _$RandomOutcomeConfig {
  const factory RandomOutcomeConfig({
    /// Description of the outcome
    required String description,

    /// Whether this is a positive outcome
    required bool isPositive,

    /// Reward if positive
    RewardConfig? reward,

    /// Penalty if negative
    PenaltyConfig? penalty,
  }) = _RandomOutcomeConfig;

  factory RandomOutcomeConfig.fromJson(Map<String, dynamic> json) =>
      _$RandomOutcomeConfigFromJson(json);
}
