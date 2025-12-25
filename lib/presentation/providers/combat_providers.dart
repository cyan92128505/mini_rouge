import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/models/enums/combat_phase.dart';
import '../../data/models/enums/feat_cost_type.dart';
import '../../data/models/enums/game_status.dart';
import '../../data/models/state/combat_state.dart';
import '../../data/models/state/dice_result.dart';
import 'config_providers.dart';
import 'game_providers.dart';

part 'combat_providers.g.dart';

/// Combat state notifier
@riverpod
class CombatNotifier extends _$CombatNotifier {
  @override
  CombatState? build() {
    // No combat initially
    return null;
  }

  /// Start combat with current event
  void startCombat(String eventId) {
    final game = ref.read(gameNotifierProvider);
    if (game == null) return;

    final manager = ref.read(gameManagerProvider);
    state = manager.startCombatFromEvent(game, eventId);
  }

  /// Roll dice for player attack
  void rollDice() {
    if (state == null) return;
    final player = ref.read(currentPlayerProvider);
    if (player == null) return;

    final manager = ref.read(gameManagerProvider);
    state = manager.rollCombatDice(state!, player);

    // Apply DOT damage if applicable
    if (player.hasDotDebuff) {
      final balance = ref.read(gameBalanceProvider);
      final gameNotifier = ref.read(gameNotifierProvider.notifier);
      final newPlayer = manager.applyCombatDamage(
        player,
        balance.dotDamage,
        ignoreArmor: true,
      );
      gameNotifier.updatePlayer(newPlayer);

      // Check for death
      if (newPlayer.isDead) {
        _handlePlayerDeath();
      }
    }
  }

  /// Reroll a die using feat
  bool rerollDie(int index, FeatCostType costType) {
    if (state == null) return false;
    final player = ref.read(currentPlayerProvider);
    if (player == null) return false;

    final manager = ref.read(gameManagerProvider);

    // Check if can afford
    if (!manager.canAffordFeat(player, costType)) return false;

    // Pay cost
    final newPlayer = manager.payFeatCost(player, costType);
    if (newPlayer == null) return false;

    // Reroll
    state = manager.rerollDie(state!, index, newPlayer);
    ref.read(gameNotifierProvider.notifier).updatePlayer(newPlayer);

    return true;
  }

  /// Execute player attack
  void executeAttack() {
    if (state == null) return;

    final manager = ref.read(gameManagerProvider);
    final result = manager.executePlayerAttack(state!);
    state = result.newCombatState;

    // Update statistics
    // (damage tracking could be added here)

    if (result.isEnemyDefeated) {
      _handleCombatVictory();
    }
  }

  /// Use combat consumable (bomb, etc.)
  void useCombatConsumable(String consumableId, int bonusDamage) {
    if (state == null) return;

    // Add bonus damage
    state = state!.copyWith(
      criticalBonusDamage: state!.criticalBonusDamage + bonusDamage,
    );

    // Remove consumable from player
    ref.read(gameNotifierProvider.notifier).useConsumable(consumableId);
  }

  /// Use stun consumable
  void useStunConsumable(String consumableId) {
    if (state == null) return;

    // Mark enemy as stunned (skip enemy attack)
    final manager = ref.read(gameManagerProvider);
    state = manager.themePack.balance.maxLevel > 0 ? state : state; // Keep state

    // We'll handle stun in executeEnemyAttack by checking a flag
    // For simplicity, just skip to resolution if in enemy attack phase
    if (state!.phase == CombatPhase.enemyAttack) {
      state = state!.copyWith(phase: CombatPhase.resolution);
    }

    ref.read(gameNotifierProvider.notifier).useConsumable(consumableId);
  }

  /// Use combat skill (double strike)
  void useCombatSkill() {
    if (state == null) return;

    // Double the damage
    final currentDamage = state!.lastRollDamage + state!.criticalBonusDamage;
    state = state!.copyWith(criticalBonusDamage: currentDamage);

    // Mark skill as used
    final gameNotifier = ref.read(gameNotifierProvider.notifier);
    final game = ref.read(gameNotifierProvider);
    if (game != null) {
      gameNotifier.updatePlayer(
        game.playerState.copyWith(combatSkillAvailable: false),
      );
    }
  }

  /// Execute enemy attack
  void executeEnemyAttack() {
    if (state == null) return;
    final player = ref.read(currentPlayerProvider);
    if (player == null) return;

    final manager = ref.read(gameManagerProvider);
    final result = manager.executeEnemyAttack(state!, player);
    state = result.newCombatState;

    if (result.hit) {
      // Apply damage
      var newPlayer = manager.applyCombatDamage(
        player,
        result.damage,
        ignoreArmor: result.ignoresArmor,
      );

      // Apply debuffs
      newPlayer = manager.applyDebuffs(newPlayer, result);

      // Check for weaken
      if (state!.enemyAbilities.any((a) => a.name == 'ability_weaken')) {
        newPlayer = manager.applyWeakenEffect(newPlayer);
      }

      ref.read(gameNotifierProvider.notifier).updatePlayer(newPlayer);

      // Check for death
      if (newPlayer.isDead) {
        _handlePlayerDeath();
      }
    }
  }

  /// Start next round
  void nextRound() {
    if (state == null) return;

    final manager = ref.read(gameManagerProvider);
    state = manager.nextCombatRound(state!);
  }

  /// End combat
  void endCombat() {
    state = null;
  }

  void _handleCombatVictory() {
    final gameNotifier = ref.read(gameNotifierProvider.notifier);
    gameNotifier.awardCombatVictory(state!.enemyId);
    gameNotifier.resolveCurrentEvent();
  }

  void _handlePlayerDeath() {
    ref.read(gameNotifierProvider.notifier).handleGameOver(GameStatus.defeat);
    endCombat();
  }
}

// ============ Derived Providers ============

/// Whether in combat
@riverpod
bool isInCombat(IsInCombatRef ref) {
  return ref.watch(combatNotifierProvider) != null;
}

/// Current combat phase
@riverpod
CombatPhase? combatPhase(CombatPhaseRef ref) {
  return ref.watch(combatNotifierProvider)?.phase;
}

/// Enemy HP
@riverpod
int enemyHp(EnemyHpRef ref) {
  return ref.watch(combatNotifierProvider)?.enemyHp ?? 0;
}

/// Enemy max HP
@riverpod
int enemyMaxHp(EnemyMaxHpRef ref) {
  return ref.watch(combatNotifierProvider)?.enemyMaxHp ?? 0;
}

/// Enemy HP percentage
@riverpod
double enemyHpPercent(EnemyHpPercentRef ref) {
  return ref.watch(combatNotifierProvider)?.enemyHpPercent ?? 0;
}

/// Last dice roll
@riverpod
List<DiceResult>? lastDiceRoll(LastDiceRollRef ref) {
  return ref.watch(combatNotifierProvider)?.lastRoll;
}

/// Event die result
@riverpod
int? eventDieResult(EventDieResultRef ref) {
  return ref.watch(combatNotifierProvider)?.eventDieResult;
}

/// Total damage from current roll
@riverpod
int currentRollDamage(CurrentRollDamageRef ref) {
  final combat = ref.watch(combatNotifierProvider);
  if (combat == null) return 0;
  return combat.lastRollDamage + combat.criticalBonusDamage;
}

/// Current combat round
@riverpod
int combatRound(CombatRoundRef ref) {
  return ref.watch(combatNotifierProvider)?.currentRound ?? 0;
}

/// Whether player can reroll
@riverpod
bool canReroll(CanRerollRef ref) {
  final combat = ref.watch(combatNotifierProvider);
  if (combat == null) return false;
  if (combat.phase != CombatPhase.playerAction) return false;
  if (combat.lastRoll == null) return false;

  // Check if any die hasn't been rerolled
  return combat.lastRoll!.any((d) => !d.wasRerolled);
}

/// Whether player can afford reroll with XP
@riverpod
bool canAffordXpReroll(CanAffordXpRerollRef ref) {
  final player = ref.watch(currentPlayerProvider);
  if (player == null) return false;

  final balance = ref.watch(gameBalanceProvider);
  return player.xp >= balance.featXpCost;
}

/// Whether player can afford reroll with HP
@riverpod
bool canAffordHpReroll(CanAffordHpRerollRef ref) {
  final player = ref.watch(currentPlayerProvider);
  if (player == null) return false;

  final balance = ref.watch(gameBalanceProvider);
  return player.hp > balance.featHpCost;
}

/// Whether enemy is defeated
@riverpod
bool isEnemyDefeated(IsEnemyDefeatedRef ref) {
  return ref.watch(combatNotifierProvider)?.isEnemyDead ?? false;
}
