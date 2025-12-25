import '../../data/models/config/config.dart';
import '../../data/models/enums/event_type.dart';
import '../../data/models/enums/feat_cost_type.dart';
import '../../data/models/enums/game_result.dart';
import '../../data/models/enums/game_status.dart';
import '../../data/models/persistence/game_record.dart';
import '../../data/models/state/combat_state.dart';
import '../../data/models/state/game_state.dart';
import '../../data/models/state/player_state.dart';
import '../../data/models/state/run_statistics.dart';
import '../services/area_service.dart';
import '../services/combat_service.dart';
import '../services/dice_service.dart';
import '../services/event_service.dart';
import '../services/navigation_service.dart';
import '../services/resource_service.dart';

/// Main game orchestrator that coordinates all game services
class GameManager {
  final ThemePack _themePack;
  final DiceService _diceService;
  final ResourceService _resourceService;
  final AreaService _areaService;
  final NavigationService _navigationService;
  final CombatService _combatService;
  final EventService _eventService;

  GameManager({
    required ThemePack themePack,
    DiceService? diceService,
    ResourceService? resourceService,
    AreaService? areaService,
    NavigationService? navigationService,
    CombatService? combatService,
    EventService? eventService,
  })  : _themePack = themePack,
        _diceService = diceService ?? DiceService(),
        _resourceService = resourceService ?? ResourceService(themePack.balance),
        _areaService = areaService ?? AreaService(),
        _navigationService = navigationService ??
            NavigationService(areaService ?? AreaService()),
        _combatService = combatService ??
            CombatService(
              diceService ?? DiceService(),
              themePack.balance,
            ),
        _eventService = eventService ??
            EventService(
              diceService ?? DiceService(),
              resourceService ?? ResourceService(themePack.balance),
            );

  /// Access to dice service for UI
  DiceService get diceService => _diceService;

  /// Start a new game with selected character
  GameState startNewGame(String characterId) {
    final character = _themePack.findCharacter(characterId);
    if (character == null) {
      throw ArgumentError('Character not found: $characterId');
    }

    final playerState = PlayerState.fromCharacter(character);
    final areaState = _generateArea(floor: 0, area: 0);

    return GameState(
      currentFloor: 0,
      currentArea: 0,
      currentNode: 0,
      playerState: playerState,
      areaState: areaState,
      status: GameStatus.inProgress,
      statistics: RunStatistics.empty(),
      startTime: DateTime.now(),
      themeId: _themePack.id,
    );
  }

  /// Generate a new area for the given floor and area index
  _generateArea({required int floor, required int area}) {
    final floorConfig = _themePack.findFloor(floor);
    if (floorConfig == null) {
      throw StateError('Floor not found: $floor');
    }

    // Check if this is the last area of the floor (boss area)
    final isLastArea = area >= floorConfig.areaCount - 1;

    // Get available events (non-boss events)
    final events = _themePack.events
        .where((e) => e.type != EventType.boss)
        .toList();

    // Get boss event ID if needed
    String? bossEventId;
    if (isLastArea) {
      bossEventId = _themePack.events
          .where((e) => e.type == EventType.boss)
          .map((e) => e.id)
          .firstOrNull;
    }

    return _areaService.generateArea(
      eventPool: events,
      includeBoss: isLastArea,
      bossEventId: bossEventId,
    );
  }

  /// Move player to target node
  GameState moveToNode(GameState state, int targetNode) {
    return _navigationService.moveTo(state, targetNode);
  }

  /// Check if player can move to target node
  bool canMoveToNode(GameState state, int targetNode) {
    return _navigationService.canMoveTo(state, targetNode);
  }

  /// Get available moves for current position
  Set<int> getAvailableMoves(GameState state) {
    return _navigationService.getAvailableMoves(state);
  }

  /// Mark current event as resolved
  GameState resolveCurrentEvent(GameState state) {
    return _navigationService.resolveCurrentNode(state);
  }

  /// Advance to next area (after completing current area)
  GameState advanceToNextArea(GameState state) {
    // Consume supply
    var newPlayerState = _resourceService.consumeSupply(state.playerState);

    // Check for death
    if (newPlayerState.isDead) {
      return state.copyWith(
        playerState: newPlayerState,
        status: GameStatus.defeat,
      );
    }

    // Refresh skills
    newPlayerState = _resourceService.refreshSkills(newPlayerState);

    final currentFloor = _themePack.findFloor(state.currentFloor);
    if (currentFloor == null) {
      throw StateError('Current floor not found');
    }

    int newFloor = state.currentFloor;
    int newArea = state.currentArea + 1;

    // Check if need to advance to next floor
    if (newArea >= currentFloor.areaCount) {
      newFloor++;
      newArea = 0;

      // Check for victory
      if (newFloor >= _themePack.floorCount) {
        return state.copyWith(
          playerState: newPlayerState,
          status: GameStatus.victory,
        );
      }
    }

    // Generate new area
    final newAreaState = _generateArea(floor: newFloor, area: newArea);

    return state.copyWith(
      currentFloor: newFloor,
      currentArea: newArea,
      currentNode: 0,
      playerState: newPlayerState,
      areaState: newAreaState,
    );
  }

  /// Check if player is at exit
  bool isAtExit(GameState state) {
    return _navigationService.isAtExit(state);
  }

  // ============ Combat Methods ============

  /// Start combat from an event (combat or boss)
  CombatState startCombatFromEvent(GameState state, String eventId) {
    final event = _themePack.findEvent(eventId);
    if (event == null) {
      throw ArgumentError('Event not found: $eventId');
    }

    final typeConfig = event.typeConfig;
    String enemyId;

    if (typeConfig is CombatEventConfig) {
      // Randomly select enemy from pool
      final enemyPool = typeConfig.enemyPool;
      if (enemyPool.isEmpty) {
        throw StateError('Combat event has no enemies in pool');
      }
      enemyId = enemyPool[_diceService.rollD6() % enemyPool.length];
    } else if (typeConfig is BossEventConfig) {
      enemyId = typeConfig.bossId;
    } else {
      throw ArgumentError('Event is not a combat event: $eventId');
    }

    return startCombat(state, enemyId);
  }

  /// Start combat with enemy at current node
  CombatState startCombat(GameState state, String enemyId) {
    final enemy = _themePack.findEnemy(enemyId);
    if (enemy == null) {
      throw ArgumentError('Enemy not found: $enemyId');
    }

    return _combatService.initializeCombat(enemy, state.currentFloor);
  }

  /// Roll dice for combat
  CombatState rollCombatDice(CombatState combat, PlayerState player) {
    var newPlayer = player;

    // Apply DOT damage if player has DOT debuff
    if (player.hasDotDebuff) {
      newPlayer = _resourceService.applyDotDamage(player);
    }

    return _combatService.rollPlayerDice(combat, newPlayer);
  }

  /// Reroll a die in combat (feat)
  CombatState rerollDie(CombatState combat, int index, PlayerState player) {
    return _combatService.rerollDie(combat, index, player);
  }

  /// Execute player attack
  PlayerAttackResult executePlayerAttack(CombatState combat) {
    return _combatService.executePlayerAttack(combat);
  }

  /// Execute enemy attack
  EnemyAttackResult executeEnemyAttack(CombatState combat, PlayerState player) {
    return _combatService.executeEnemyAttack(combat, player);
  }

  /// Apply combat damage to player
  PlayerState applyCombatDamage(
    PlayerState player,
    int damage, {
    bool ignoreArmor = false,
  }) {
    return _resourceService.applyDamage(player, damage, ignoreArmor: ignoreArmor);
  }

  /// Apply debuffs from enemy attack
  PlayerState applyDebuffs(PlayerState player, EnemyAttackResult result) {
    var newPlayer = player;
    for (final debuff in result.appliedDebuffs) {
      newPlayer = _resourceService.addDebuff(newPlayer, debuff);
    }
    return newPlayer;
  }

  /// Apply weaken effect (lose XP)
  PlayerState applyWeakenEffect(PlayerState player) {
    return _resourceService.removeXp(player, _themePack.balance.weakenXpLoss);
  }

  /// Next combat round
  CombatState nextCombatRound(CombatState combat) {
    return _combatService.nextRound(combat);
  }

  /// Check if combat is over
  bool isCombatOver(CombatState combat, PlayerState player) {
    return _combatService.isCombatOver(combat, player);
  }

  /// Award combat victory rewards
  GameState awardCombatVictory(GameState state, String enemyId) {
    final enemy = _themePack.findEnemy(enemyId);
    if (enemy == null) return state;

    final xp = _combatService.calculateXpReward(enemy, state.currentFloor);
    final currency = _combatService.calculateCurrencyReward(enemy, state.currentFloor);

    var newPlayer = _resourceService.addXp(state.playerState, xp);
    newPlayer = _resourceService.addCurrency(newPlayer, currency);

    // Update statistics
    final newStats = state.statistics.copyWith(
      enemiesDefeated: state.statistics.enemiesDefeated + 1,
      bossesDefeated: enemy.isBoss
          ? state.statistics.bossesDefeated + 1
          : state.statistics.bossesDefeated,
      totalXpGained: state.statistics.totalXpGained + xp,
      totalCurrencyGained: state.statistics.totalCurrencyGained + currency,
    );

    return state.copyWith(
      playerState: newPlayer,
      statistics: newStats,
    );
  }

  // ============ Event Methods ============

  /// Get event config for current node
  EventConfig? getCurrentEvent(GameState state) {
    final node = state.areaState.getNode(state.currentNode);
    if (node == null) return null;
    return _themePack.findEvent(node.eventId);
  }

  /// Resolve check event
  CheckEventResult resolveCheckEvent(GameState state, EventConfig event) {
    final diceCount = _resourceService.getDiceCount(state.playerState);
    return _eventService.resolveCheckEvent(
      event: event,
      player: state.playerState,
      diceCount: diceCount,
    );
  }

  /// Apply check event result
  GameState applyCheckEventResult(GameState state, CheckEventResult result) {
    var newPlayer = state.playerState;

    if (result.reward != null) {
      newPlayer = _eventService.applyReward(newPlayer, result.reward!);
    }
    if (result.penalty != null) {
      newPlayer = _eventService.applyPenalty(newPlayer, result.penalty!);
    }

    return state.copyWith(playerState: newPlayer);
  }

  /// Resolve random event
  RandomEventResult resolveRandomEvent(EventConfig event) {
    return _eventService.resolveRandomEvent(
      event: event,
      player: PlayerState.empty(), // Player state not needed for random events
    );
  }

  /// Apply random event result
  GameState applyRandomEventResult(GameState state, RandomEventResult result) {
    if (result.outcome == null) return state;

    final newPlayer = _eventService.applyRandomOutcome(
      state.playerState,
      result.outcome!,
    );

    return state.copyWith(playerState: newPlayer);
  }

  /// Get rest options
  RestEventOptions getRestOptions(EventConfig event) {
    return _eventService.getRestOptions(event);
  }

  /// Apply rest choice
  GameState applyRestChoice(GameState state, RestChoice choice, EventConfig event) {
    final config = event.typeConfig as RestEventConfig;
    final newPlayer = _eventService.applyRestChoice(
      state.playerState,
      choice,
      config,
    );

    // Update statistics
    final newStats = state.statistics.copyWith(
      totalHpHealed: choice == RestChoice.heal
          ? state.statistics.totalHpHealed + config.healAmount
          : state.statistics.totalHpHealed,
    );

    return state.copyWith(
      playerState: newPlayer,
      statistics: newStats,
    );
  }

  /// Get convert event info
  ConvertEventInfo getConvertInfo(EventConfig event) {
    return _eventService.getConvertInfo(event);
  }

  /// Check if can afford convert
  bool canAffordConvert(GameState state, EventConfig event) {
    final config = event.typeConfig as ConvertEventConfig;
    return _eventService.canAffordConvert(state.playerState, config);
  }

  /// Execute convert event
  GameState executeConvert(GameState state, EventConfig event) {
    final config = event.typeConfig as ConvertEventConfig;
    final newPlayer = _eventService.executeConvert(state.playerState, config);
    return state.copyWith(playerState: newPlayer);
  }

  /// Get shop items
  List<ShopItem> getShopItems(EventConfig event) {
    return _eventService.getShopItems(event, _themePack.consumables);
  }

  /// Buy shop item
  GameState? buyShopItem(GameState state, String consumableId) {
    final consumable = _themePack.findConsumable(consumableId);
    if (consumable == null) return null;

    final newPlayer = _eventService.buyItem(state.playerState, consumable);
    if (newPlayer == null) return null;

    final newStats = state.statistics.copyWith(
      totalCurrencySpent: state.statistics.totalCurrencySpent + consumable.buyPrice,
    );

    return state.copyWith(
      playerState: newPlayer,
      statistics: newStats,
    );
  }

  /// Sell consumable
  GameState sellConsumable(GameState state, String consumableId) {
    final consumable = _themePack.findConsumable(consumableId);
    if (consumable == null) return state;

    final newPlayer = _eventService.sellItem(state.playerState, consumable);
    return state.copyWith(playerState: newPlayer);
  }

  // ============ Consumable Methods ============

  /// Use a consumable
  GameState useConsumable(GameState state, String consumableId) {
    final consumable = _themePack.findConsumable(consumableId);
    if (consumable == null) return state;

    var newPlayer = _resourceService.removeConsumable(state.playerState, consumableId);

    // Apply consumable effect
    switch (consumable.effect.type) {
      case 'heal':
        newPlayer = _resourceService.heal(newPlayer, consumable.effect.value);
        break;
      case 'remove_debuffs':
        newPlayer = _resourceService.removeAllDebuffs(newPlayer);
        break;
      // Combat consumables are handled separately
      default:
        break;
    }

    final newStats = state.statistics.copyWith(
      totalConsumablesUsed: state.statistics.totalConsumablesUsed + 1,
    );

    return state.copyWith(
      playerState: newPlayer,
      statistics: newStats,
    );
  }

  /// Discard a consumable
  GameState discardConsumable(GameState state, String consumableId) {
    final newPlayer = _resourceService.removeConsumable(
      state.playerState,
      consumableId,
    );
    return state.copyWith(playerState: newPlayer);
  }

  // ============ Skill Methods ============

  /// Use scout skill (reveal nodes)
  GameState useScoutSkill(GameState state) {
    return _navigationService.useScoutSkill(state, 3);
  }

  /// Use evade skill (skip node)
  GameState useEvadeSkill(GameState state) {
    return _navigationService.skipCurrentNode(state);
  }

  /// Mark combat skill as used
  GameState useCombatSkill(GameState state) {
    final newPlayer = _resourceService.useCombatSkill(state.playerState);
    final newStats = state.statistics.copyWith(
      totalSkillsUsed: state.statistics.totalSkillsUsed + 1,
    );
    return state.copyWith(
      playerState: newPlayer,
      statistics: newStats,
    );
  }

  /// Mark explore skill as used
  GameState useExploreSkill(GameState state) {
    final newPlayer = _resourceService.useExploreSkill(state.playerState);
    final newStats = state.statistics.copyWith(
      totalSkillsUsed: state.statistics.totalSkillsUsed + 1,
    );
    return state.copyWith(
      playerState: newPlayer,
      statistics: newStats,
    );
  }

  // ============ Feat Methods ============

  /// Pay feat cost for reroll
  PlayerState? payFeatCost(PlayerState player, FeatCostType costType) {
    return _resourceService.payFeatCost(player, costType);
  }

  /// Check if can afford feat
  bool canAffordFeat(PlayerState player, FeatCostType costType) {
    return _resourceService.canAffordFeat(player, costType);
  }

  // ============ Game End Methods ============

  /// Handle player death
  GameState handlePlayerDeath(GameState state, String cause) {
    return state.copyWith(status: GameStatus.defeat);
  }

  /// Create game record from completed game
  GameRecord createGameRecord(GameState state) {
    return GameRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      characterId: state.playerState.characterId,
      result: state.status == GameStatus.victory
          ? GameResult.victory
          : GameResult.defeat,
      finalFloor: state.currentFloor,
      finalArea: state.currentArea,
      playTime: state.playTime,
      enemiesDefeated: state.statistics.enemiesDefeated,
      totalXpGained: state.statistics.totalXpGained,
      totalCurrencyGained: state.statistics.totalCurrencyGained,
      deathCause: state.status == GameStatus.defeat ? 'HP reached 0' : null,
      themeId: state.themeId,
    );
  }

  // ============ Getters ============

  ThemePack get themePack => _themePack;
  GameBalanceConfig get balance => _themePack.balance;
}
