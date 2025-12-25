import 'package:freezed_annotation/freezed_annotation.dart';

part 'effect_config.freezed.dart';
part 'effect_config.g.dart';

/// Configuration for an effect (used by consumables, skills, etc.)
@freezed
class EffectConfig with _$EffectConfig {
  const factory EffectConfig({
    /// Type of effect (e.g., 'heal', 'damage', 'reveal_nodes')
    required String type,

    /// Value of the effect
    required int value,

    /// Optional duration in turns
    int? duration,

    /// Optional target (e.g., 'self', 'enemy')
    String? target,
  }) = _EffectConfig;

  factory EffectConfig.fromJson(Map<String, dynamic> json) =>
      _$EffectConfigFromJson(json);
}
