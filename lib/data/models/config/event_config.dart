import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/event_type.dart';
import 'event_type_config.dart';

part 'event_config.freezed.dart';
part 'event_config.g.dart';

/// Configuration for an event
@freezed
class EventConfig with _$EventConfig {
  const factory EventConfig({
    /// Unique identifier
    required String id,

    /// Type of event - raw string from JSON
    @JsonKey(name: 'type') required String rawType,

    /// Display name
    required String name,

    /// Asset key for event image
    required String imageKey,

    /// Weight for random selection (higher = more likely)
    required int weight,

    /// Type-specific configuration - raw JSON data
    @JsonKey(name: 'typeConfig') Map<String, dynamic>? rawTypeConfig,
  }) = _EventConfig;

  const EventConfig._();

  /// Convert raw type string to EventType enum
  EventType get type => EventType.fromId(rawType);

  /// Parse typeConfig from raw JSON data
  /// Infers the union type from rawType field
  EventTypeConfig? get typeConfig {
    if (rawTypeConfig == null) return null;

    // Add runtimeType based on event type for proper union deserialization
    final configWithType = Map<String, dynamic>.from(rawTypeConfig!);
    if (!configWithType.containsKey('runtimeType')) {
      // Map EventType to EventTypeConfig variant name
      final runtimeType = switch (type) {
        EventType.combat => 'combat',
        EventType.boss => 'boss',
        EventType.checkReward || EventType.checkRisk => 'check',
        EventType.random => 'random',
        EventType.convert => 'convert',
        EventType.shop => 'shop',
        EventType.rest => 'rest',
        _ => null,
      };
      if (runtimeType != null) {
        configWithType['runtimeType'] = runtimeType;
      }
    }

    return EventTypeConfig.fromJson(configWithType);
  }

  factory EventConfig.fromJson(Map<String, dynamic> json) =>
      _$EventConfigFromJson(json);
}
