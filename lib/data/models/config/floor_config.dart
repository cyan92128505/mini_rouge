import 'package:freezed_annotation/freezed_annotation.dart';

part 'floor_config.freezed.dart';
part 'floor_config.g.dart';

/// Configuration for a floor (dungeon level)
@freezed
class FloorConfig with _$FloorConfig {
  const factory FloorConfig({
    /// Unique identifier
    required String id,

    /// Display name
    required String name,

    /// Order in the dungeon (0-indexed)
    required int order,

    /// Number of areas in this floor
    required int areaCount,

    /// Difficulty multiplier for this floor
    required double difficultyMultiplier,

    /// ID of the boss for this floor
    required String bossId,
  }) = _FloorConfig;

  factory FloorConfig.fromJson(Map<String, dynamic> json) =>
      _$FloorConfigFromJson(json);
}
