import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/ability_type.dart';

part 'enemy_config.freezed.dart';
part 'enemy_config.g.dart';

/// Configuration for an enemy
@freezed
class EnemyConfig with _$EnemyConfig {
  const factory EnemyConfig({
    /// Unique identifier
    required String id,

    /// Display name
    required String name,

    /// Asset key for enemy image
    required String imageKey,

    /// HP values keyed by floor number
    required Map<String, int> hpByFloor,

    /// Damage values keyed by floor number
    required Map<String, int> damageByFloor,

    /// XP reward values keyed by floor number
    required Map<String, int> rewardXpByFloor,

    /// Currency reward values keyed by floor number
    @Default({}) Map<String, int> rewardCurrencyByFloor,

    /// Special abilities this enemy has
    @Default([]) @JsonKey(name: 'abilities') List<String> rawAbilities,

    /// Whether this is a boss enemy
    @Default(false) bool isBoss,
  }) = _EnemyConfig;

  const EnemyConfig._();

  /// Convert raw ability strings to AbilityType enums
  List<AbilityType> get abilities =>
      rawAbilities.map((id) => AbilityType.fromId(id)).toList();

  /// Get HP for a specific floor
  int getHpForFloor(int floor) {
    return hpByFloor[floor.toString()] ?? hpByFloor.values.first;
  }

  /// Get damage for a specific floor
  int getDamageForFloor(int floor) {
    return damageByFloor[floor.toString()] ?? damageByFloor.values.first;
  }

  /// Get XP reward for a specific floor
  int getXpRewardForFloor(int floor) {
    return rewardXpByFloor[floor.toString()] ?? rewardXpByFloor.values.first;
  }

  /// Get currency reward for a specific floor
  int getCurrencyRewardForFloor(int floor) {
    return rewardCurrencyByFloor[floor.toString()] ??
        rewardCurrencyByFloor.values.firstOrNull ??
        0;
  }

  factory EnemyConfig.fromJson(Map<String, dynamic> json) =>
      _$EnemyConfigFromJson(json);
}
