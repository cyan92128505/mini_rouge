import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/ability_type.dart';
import '../enums/combat_phase.dart';
import '../enums/dice_type.dart';
import 'dice_result.dart';

part 'combat_state.freezed.dart';
part 'combat_state.g.dart';

/// State of an active combat encounter
@freezed
class CombatState with _$CombatState {
  const factory CombatState({
    /// ID of the enemy being fought
    required String enemyId,

    /// Current enemy HP
    required int enemyHp,

    /// Maximum enemy HP
    required int enemyMaxHp,

    /// Enemy base damage
    required int enemyDamage,

    /// Enemy special abilities
    required List<AbilityType> enemyAbilities,

    /// Current combat round number
    @Default(1) int currentRound,

    /// Current phase of combat
    @Default(CombatPhase.playerRoll) CombatPhase phase,

    /// Results of the last dice roll (null if not rolled yet)
    List<DiceResult>? lastRoll,

    /// Result of the event die (null if not rolled yet)
    int? eventDieResult,

    /// Whether player has acted this turn
    @Default(false) bool playerActed,

    /// Accumulated damage from criticals
    @Default(0) int criticalBonusDamage,
  }) = _CombatState;

  const CombatState._();

  /// Whether the enemy is dead
  bool get isEnemyDead => enemyHp <= 0;

  /// Enemy HP as percentage (0.0 to 1.0)
  double get enemyHpPercent =>
      enemyMaxHp > 0 ? enemyHp / enemyMaxHp : 0;

  /// Total damage from last roll
  int get lastRollDamage {
    if (lastRoll == null) return 0;
    return lastRoll!
        .where((d) => !d.isMiss && d.type != DiceType.event)
        .fold(0, (sum, d) => sum + d.effectiveValue);
  }

  /// Whether player can reroll a die
  bool canRerollDie(int index) {
    if (lastRoll == null || phase != CombatPhase.playerAction) return false;
    if (index < 0 || index >= lastRoll!.length) return false;
    return !lastRoll![index].wasRerolled;
  }

  factory CombatState.fromJson(Map<String, dynamic> json) =>
      _$CombatStateFromJson(json);
}
