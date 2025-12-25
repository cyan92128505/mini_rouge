import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/consumable_category.dart';
import '../enums/use_timing.dart';
import 'effect_config.dart';

part 'consumable_config.freezed.dart';
part 'consumable_config.g.dart';

/// Configuration for a consumable item
@freezed
class ConsumableConfig with _$ConsumableConfig {
  const factory ConsumableConfig({
    /// Unique identifier
    required String id,

    /// Display name
    required String name,

    /// Asset key for consumable image
    required String imageKey,

    /// Category (attack or defense) - raw string from JSON
    @JsonKey(name: 'category') required String rawCategory,

    /// When the consumable can be used - raw string from JSON
    @JsonKey(name: 'useTiming') required String rawUseTiming,

    /// Effect when consumed
    required EffectConfig effect,

    /// Price to buy from shop
    required int buyPrice,

    /// Price when selling (null if not sellable)
    int? sellPrice,
  }) = _ConsumableConfig;

  const ConsumableConfig._();

  /// Convert raw category string to ConsumableCategory enum
  ConsumableCategory get category => ConsumableCategory.fromId(rawCategory);

  /// Convert raw useTiming string to UseTiming enum
  UseTiming get useTiming => UseTiming.fromId(rawUseTiming);

  factory ConsumableConfig.fromJson(Map<String, dynamic> json) =>
      _$ConsumableConfigFromJson(json);
}
