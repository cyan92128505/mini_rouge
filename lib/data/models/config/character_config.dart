import 'package:freezed_annotation/freezed_annotation.dart';

import 'skill_config.dart';

part 'character_config.freezed.dart';
part 'character_config.g.dart';

/// Configuration for a playable character
@freezed
class CharacterConfig with _$CharacterConfig {
  const factory CharacterConfig({
    /// Unique identifier
    required String id,

    /// Display name
    required String name,

    /// Asset key for character image
    required String imageKey,

    /// Starting HP
    required int initialHp,

    /// Maximum HP cap
    required int maxHp,

    /// Starting armor value
    required int initialArmor,

    /// Starting supply (maintenance resource)
    required int initialSupply,

    /// Starting currency
    required int initialCurrency,

    /// Combat skill configuration
    required SkillConfig combatSkill,

    /// Exploration skill configuration
    required SkillConfig exploreSkill,
  }) = _CharacterConfig;

  factory CharacterConfig.fromJson(Map<String, dynamic> json) =>
      _$CharacterConfigFromJson(json);
}
