import 'package:freezed_annotation/freezed_annotation.dart';

import '../config/character_config.dart';
import '../enums/debuff_type.dart';

part 'player_state.freezed.dart';
part 'player_state.g.dart';

/// Current state of the player
@freezed
class PlayerState with _$PlayerState {
  const factory PlayerState({
    /// ID of the character being played
    required String characterId,

    /// Current HP
    required int hp,

    /// Maximum HP
    required int maxHp,

    /// Current armor
    required int armor,

    /// Current XP
    required int xp,

    /// Current level (1-6)
    required int level,

    /// Current supply (maintenance resource)
    required int supply,

    /// Current currency
    required int currency,

    /// List of consumable IDs held
    required List<String> consumables,

    /// Set of active debuffs
    required Set<DebuffType> debuffs,

    /// Whether combat skill is available
    @Default(true) bool combatSkillAvailable,

    /// Whether explore skill is available
    @Default(true) bool exploreSkillAvailable,
  }) = _PlayerState;

  const PlayerState._();

  /// Create empty player state
  factory PlayerState.empty() => const PlayerState(
        characterId: '',
        hp: 0,
        maxHp: 0,
        armor: 0,
        xp: 0,
        level: 1,
        supply: 0,
        currency: 0,
        consumables: [],
        debuffs: {},
      );

  /// Create player state from character config
  factory PlayerState.fromCharacter(CharacterConfig config) => PlayerState(
        characterId: config.id,
        hp: config.initialHp,
        maxHp: config.maxHp,
        armor: config.initialArmor,
        xp: 0,
        level: 1,
        supply: config.initialSupply,
        currency: config.initialCurrency,
        consumables: [],
        debuffs: {},
      );

  /// Whether player is dead
  bool get isDead => hp <= 0;

  /// Whether player has any debuff
  bool get hasDebuff => debuffs.isNotEmpty;

  /// Whether player is blinded (can't see next nodes)
  bool get isBlinded => debuffs.contains(DebuffType.blind);

  /// Whether player has reduce debuff (dice penalty)
  bool get hasReduceDebuff => debuffs.contains(DebuffType.reduce);

  /// Whether player has DOT debuff (damage on roll)
  bool get hasDotDebuff => debuffs.contains(DebuffType.dot);

  /// Number of consumable slots used
  int get consumableCount => consumables.length;

  /// Whether player can add another consumable
  bool canAddConsumable(int maxConsumables) =>
      consumables.length < maxConsumables;

  factory PlayerState.fromJson(Map<String, dynamic> json) =>
      _$PlayerStateFromJson(json);
}
