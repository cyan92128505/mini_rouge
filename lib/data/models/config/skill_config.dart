import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/skill_type.dart';
import 'effect_config.dart';

part 'skill_config.freezed.dart';
part 'skill_config.g.dart';

/// Configuration for a character skill
@freezed
class SkillConfig with _$SkillConfig {
  const factory SkillConfig({
    /// Unique identifier
    required String id,

    /// Display name
    required String name,

    /// Description of what the skill does
    required String description,

    /// Type of skill (combat or explore) - raw string from JSON
    @JsonKey(name: 'type') required String rawType,

    /// Effect when skill is used
    required EffectConfig effect,
  }) = _SkillConfig;

  const SkillConfig._();

  /// Convert raw type string to SkillType enum
  SkillType get type => SkillType.fromId(rawType);

  factory SkillConfig.fromJson(Map<String, dynamic> json) =>
      _$SkillConfigFromJson(json);
}
