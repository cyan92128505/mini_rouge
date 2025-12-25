import '../../data/models/config/enemy_config.dart';
import '../../data/models/config/game_balance_config.dart';
import '../../data/models/enums/ability_type.dart';
import '../../data/models/enums/combat_phase.dart';
import '../../data/models/enums/debuff_type.dart';
import '../../data/models/state/combat_state.dart';
import '../../data/models/state/player_state.dart';
import 'dice_service.dart';

/// Service for handling combat mechanics
class CombatService {
  final DiceService _diceService;
  final GameBalanceConfig _balance;

  CombatService(this._diceService, this._balance);

  /// Initialize a new combat encounter
  CombatState initializeCombat(EnemyConfig enemy, int floor) {
    final hp = enemy.getHpForFloor(floor);
    final damage = enemy.getDamageForFloor(floor);

    return CombatState(
      enemyId: enemy.id,
      enemyHp: hp,
      enemyMaxHp: hp,
      enemyDamage: damage,
      enemyAbilities: enemy.abilities,
      currentRound: 1,
      phase: CombatPhase.playerRoll,
      lastRoll: null,
      eventDieResult: null,
      playerActed: false,
      criticalBonusDamage: 0,
    );
  }

  /// Roll dice for player attack phase
  CombatState rollPlayerDice(
    CombatState combat,
    PlayerState player,
  ) {
    if (combat.phase != CombatPhase.playerRoll) {
      throw StateError('Not in player roll phase');
    }

    final diceCount = _balance.getDiceCount(player.level);
    final result = _diceService.rollCombatDice(
      diceCount: diceCount,
      hasReduceDebuff: player.hasReduceDebuff,
      hasDotDebuff: player.hasDotDebuff,
    );

    return combat.copyWith(
      lastRoll: result.allDice,
      eventDieResult: result.eventDie.faceValue,
      criticalBonusDamage: result.criticalBonus,
      phase: CombatPhase.playerAction,
    );
  }

  /// Reroll a specific die (feat mechanic)
  CombatState rerollDie(
    CombatState combat,
    int dieIndex,
    PlayerState player,
  ) {
    if (combat.phase != CombatPhase.playerAction) {
      throw StateError('Not in player action phase');
    }

    if (combat.lastRoll == null) {
      throw StateError('No dice to reroll');
    }

    if (!combat.canRerollDie(dieIndex)) {
      throw StateError('Cannot reroll die at index $dieIndex');
    }

    final newRoll = _diceService.rerollDie(
      combat.lastRoll!,
      dieIndex,
      hasReduceDebuff: player.hasReduceDebuff,
    );

    // Check for new critical
    int newCriticalBonus = combat.criticalBonusDamage;
    if (newRoll[dieIndex].isCritical && !combat.lastRoll![dieIndex].isCritical) {
      newCriticalBonus += _diceService.processCriticalChain();
    }

    return combat.copyWith(
      lastRoll: newRoll,
      criticalBonusDamage: newCriticalBonus,
    );
  }

  /// Execute player attack with current dice
  PlayerAttackResult executePlayerAttack(CombatState combat) {
    if (combat.lastRoll == null) {
      throw StateError('No dice rolled');
    }

    final baseDamage = _diceService.calculateTotalDamage(combat.lastRoll!);
    final totalDamage = baseDamage + combat.criticalBonusDamage;
    final newEnemyHp = (combat.enemyHp - totalDamage).clamp(0, combat.enemyMaxHp);

    final newCombat = combat.copyWith(
      enemyHp: newEnemyHp,
      playerActed: true,
      phase: newEnemyHp <= 0 ? CombatPhase.resolution : CombatPhase.enemyAttack,
    );

    return PlayerAttackResult(
      damage: totalDamage,
      newEnemyHp: newEnemyHp,
      isEnemyDefeated: newEnemyHp <= 0,
      newCombatState: newCombat,
    );
  }

  /// Add bonus damage (from consumable like bomb)
  CombatState addBonusDamage(CombatState combat, int damage) {
    return combat.copyWith(
      criticalBonusDamage: combat.criticalBonusDamage + damage,
    );
  }

  /// Execute enemy attack phase
  EnemyAttackResult executeEnemyAttack(
    CombatState combat,
    PlayerState player,
  ) {
    if (combat.phase != CombatPhase.enemyAttack) {
      throw StateError('Not in enemy attack phase');
    }

    final eventDie = combat.eventDieResult ?? 1;

    // Event die 1 = miss
    if (eventDie == 1) {
      final newCombat = combat.copyWith(
        phase: CombatPhase.resolution,
      );

      return EnemyAttackResult(
        hit: false,
        damage: 0,
        ignoresArmor: false,
        appliedDebuffs: [],
        newCombatState: newCombat,
      );
    }

    // Event die 6 = ignore armor
    final ignoresArmor = eventDie == 6 ||
        combat.enemyAbilities.contains(AbilityType.ignoreArmor);

    // Calculate actual damage
    final baseDamage = combat.enemyDamage;
    final actualDamage = ignoresArmor
        ? baseDamage
        : (baseDamage - player.armor).clamp(0, baseDamage);

    // Collect debuffs to apply
    final appliedDebuffs = <DebuffType>[];
    for (final ability in combat.enemyAbilities) {
      switch (ability) {
        case AbilityType.debuffReduce:
          appliedDebuffs.add(DebuffType.reduce);
          break;
        case AbilityType.debuffDot:
          appliedDebuffs.add(DebuffType.dot);
          break;
        case AbilityType.debuffBlind:
          appliedDebuffs.add(DebuffType.blind);
          break;
        default:
          break;
      }
    }

    final newCombat = combat.copyWith(
      phase: CombatPhase.resolution,
    );

    return EnemyAttackResult(
      hit: true,
      damage: actualDamage,
      ignoresArmor: ignoresArmor,
      appliedDebuffs: appliedDebuffs,
      newCombatState: newCombat,
    );
  }

  /// Stun enemy (skip enemy attack this round)
  CombatState stunEnemy(CombatState combat) {
    if (combat.phase == CombatPhase.enemyAttack) {
      return combat.copyWith(phase: CombatPhase.resolution);
    }
    return combat;
  }

  /// Start next round of combat
  CombatState nextRound(CombatState combat) {
    if (combat.phase != CombatPhase.resolution) {
      throw StateError('Not in resolution phase');
    }

    return CombatState(
      enemyId: combat.enemyId,
      enemyHp: combat.enemyHp,
      enemyMaxHp: combat.enemyMaxHp,
      enemyDamage: combat.enemyDamage,
      enemyAbilities: combat.enemyAbilities,
      currentRound: combat.currentRound + 1,
      phase: CombatPhase.playerRoll,
      lastRoll: null,
      eventDieResult: null,
      playerActed: false,
      criticalBonusDamage: 0,
    );
  }

  /// Check if combat is over
  bool isCombatOver(CombatState combat, PlayerState player) {
    return combat.isEnemyDead || player.isDead;
  }

  /// Get combat result
  CombatResult getCombatResult(CombatState combat, PlayerState player) {
    if (combat.isEnemyDead) {
      return CombatResult.victory;
    }
    if (player.isDead) {
      return CombatResult.defeat;
    }
    return CombatResult.ongoing;
  }

  /// Calculate XP reward for defeating enemy
  int calculateXpReward(EnemyConfig enemy, int floor) {
    return enemy.getXpRewardForFloor(floor);
  }

  /// Calculate currency reward for defeating enemy
  int calculateCurrencyReward(EnemyConfig enemy, int floor) {
    return enemy.getCurrencyRewardForFloor(floor);
  }

  /// Use double strike skill (double damage)
  CombatState useDoubleStrike(CombatState combat) {
    final currentDamage = combat.lastRollDamage + combat.criticalBonusDamage;
    return combat.copyWith(
      criticalBonusDamage: currentDamage, // Effectively doubles total
    );
  }
}

/// Result of player attack
class PlayerAttackResult {
  final int damage;
  final int newEnemyHp;
  final bool isEnemyDefeated;
  final CombatState newCombatState;

  PlayerAttackResult({
    required this.damage,
    required this.newEnemyHp,
    required this.isEnemyDefeated,
    required this.newCombatState,
  });
}

/// Result of enemy attack
class EnemyAttackResult {
  final bool hit;
  final int damage;
  final bool ignoresArmor;
  final List<DebuffType> appliedDebuffs;
  final CombatState newCombatState;

  EnemyAttackResult({
    required this.hit,
    required this.damage,
    required this.ignoresArmor,
    required this.appliedDebuffs,
    required this.newCombatState,
  });
}

/// Overall combat result
enum CombatResult {
  ongoing,
  victory,
  defeat,
}
