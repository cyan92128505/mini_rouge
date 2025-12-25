import 'package:freezed_annotation/freezed_annotation.dart';

import 'character_config.dart';
import 'consumable_config.dart';
import 'enemy_config.dart';
import 'event_config.dart';
import 'floor_config.dart';
import 'game_balance_config.dart';

part 'theme_pack.freezed.dart';
part 'theme_pack.g.dart';

/// Complete theme pack containing all game configuration
@freezed
class ThemePack with _$ThemePack {
  const factory ThemePack({
    /// Unique identifier for this theme
    required String id,

    /// Display name for this theme
    required String name,

    /// Game balance configuration
    required GameBalanceConfig balance,

    /// Floor configurations
    required List<FloorConfig> floors,

    /// Character configurations
    required List<CharacterConfig> characters,

    /// Enemy configurations
    required List<EnemyConfig> enemies,

    /// Event configurations
    required List<EventConfig> events,

    /// Consumable configurations
    required List<ConsumableConfig> consumables,
  }) = _ThemePack;

  const ThemePack._();

  /// Find a character by ID
  CharacterConfig? findCharacter(String id) {
    try {
      return characters.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Find an enemy by ID
  EnemyConfig? findEnemy(String id) {
    try {
      return enemies.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Find an event by ID
  EventConfig? findEvent(String id) {
    try {
      return events.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Find a consumable by ID
  ConsumableConfig? findConsumable(String id) {
    try {
      return consumables.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Find a floor by order
  FloorConfig? findFloor(int order) {
    try {
      return floors.firstWhere((f) => f.order == order);
    } catch (_) {
      return null;
    }
  }

  /// Get total number of floors
  int get floorCount => floors.length;

  factory ThemePack.fromJson(Map<String, dynamic> json) =>
      _$ThemePackFromJson(json);
}
