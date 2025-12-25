import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/models/config/event_config.dart';
import '../../data/models/enums/event_type.dart';
import '../../data/models/enums/game_status.dart';
import '../../data/models/state/game_state.dart';
import '../../data/models/state/player_state.dart';
import '../../domain/managers/game_manager.dart';
import '../../domain/services/event_service.dart';
import 'config_providers.dart';
import 'repository_providers.dart';

part 'game_providers.g.dart';

/// Main game state notifier
@Riverpod(keepAlive: true)
class GameNotifier extends _$GameNotifier {
  @override
  GameState? build() {
    // Initially null - no game in progress
    return null;
  }

  GameManager get _manager => ref.read(gameManagerProvider);

  /// Start a new game with selected character
  void startNewGame(String characterId) {
    final gameState = _manager.startNewGame(characterId);
    state = gameState;
    _autoSave();
  }

  /// Load saved game
  void loadGame(GameState savedState) {
    state = savedState;
  }

  /// Move player to target node
  void moveToNode(int targetNode) {
    if (state == null) return;
    state = _manager.moveToNode(state!, targetNode);
    _autoSave();
  }

  /// Mark current event as resolved
  void resolveCurrentEvent() {
    if (state == null) return;
    state = _manager.resolveCurrentEvent(state!);
    _autoSave();
  }

  /// Advance to next area
  void advanceToNextArea() {
    if (state == null) return;
    state = _manager.advanceToNextArea(state!);
    _autoSave();
  }

  /// Update player state
  void updatePlayer(PlayerState player) {
    if (state == null) return;
    state = state!.copyWith(playerState: player);
    _autoSave();
  }

  /// Award combat victory rewards
  void awardCombatVictory(String enemyId) {
    if (state == null) return;
    state = _manager.awardCombatVictory(state!, enemyId);
    _autoSave();
  }

  /// Use consumable
  void useConsumable(String consumableId) {
    if (state == null) return;
    state = _manager.useConsumable(state!, consumableId);
    _autoSave();
  }

  /// Discard consumable
  void discardConsumable(String consumableId) {
    if (state == null) return;
    state = _manager.discardConsumable(state!, consumableId);
    _autoSave();
  }

  /// Use scout skill
  void useScoutSkill() {
    if (state == null) return;
    state = _manager.useScoutSkill(state!);
    _autoSave();
  }

  /// Use evade skill
  void useEvadeSkill() {
    if (state == null) return;
    state = _manager.useEvadeSkill(state!);
    _autoSave();
  }

  /// Apply check event result
  void applyCheckEventResult(CheckEventResult result) {
    if (state == null) return;
    state = _manager.applyCheckEventResult(state!, result);
    _autoSave();
  }

  /// Apply random event result
  void applyRandomEventResult(RandomEventResult result) {
    if (state == null) return;
    state = _manager.applyRandomEventResult(state!, result);
    _autoSave();
  }

  /// Apply rest choice
  void applyRestChoice(RestChoice choice, EventConfig event) {
    if (state == null) return;
    state = _manager.applyRestChoice(state!, choice, event);
    _autoSave();
  }

  /// Execute convert event
  void executeConvert(EventConfig event) {
    if (state == null) return;
    state = _manager.executeConvert(state!, event);
    _autoSave();
  }

  /// Buy shop item
  bool buyShopItem(String consumableId) {
    if (state == null) return false;
    final newState = _manager.buyShopItem(state!, consumableId);
    if (newState == null) return false;
    state = newState;
    _autoSave();
    return true;
  }

  /// Sell consumable
  void sellConsumable(String consumableId) {
    if (state == null) return;
    state = _manager.sellConsumable(state!, consumableId);
    _autoSave();
  }

  /// Handle game over
  void handleGameOver(GameStatus status) {
    if (state == null) return;
    state = state!.copyWith(status: status);

    // Create and save game record
    final record = _manager.createGameRecord(state!);
    ref.read(recordsRepositoryProvider).addRecord(record);

    // Delete save
    ref.read(saveRepositoryProvider).deleteSave();
  }

  /// End current game (abandon)
  void endGame() {
    if (state != null) {
      ref.read(saveRepositoryProvider).deleteSave();
    }
    state = null;
  }

  /// Abandon game (alias for endGame)
  void abandonGame() {
    endGame();
  }

  /// Leave current area and advance
  void leaveArea() {
    if (state == null) return;
    state = _manager.advanceToNextArea(state!);
    _autoSave();
  }

  /// Save current game
  Future<void> saveGame() async {
    await _autoSave();
  }

  /// Heal player by amount
  void healPlayer(int amount) {
    if (state == null) return;
    final player = state!.playerState;
    final newHp = (player.hp + amount).clamp(0, player.maxHp);
    state = state!.copyWith(
      playerState: player.copyWith(hp: newHp),
    );
    _autoSave();
  }

  /// Damage player by amount
  void damagePlayer(int amount) {
    if (state == null) return;
    final player = state!.playerState;
    final newHp = (player.hp - amount).clamp(0, player.maxHp);
    state = state!.copyWith(
      playerState: player.copyWith(hp: newHp),
    );
    if (newHp <= 0) {
      handleGameOver(GameStatus.defeat);
    }
    _autoSave();
  }

  /// Add currency
  void addCurrency(int amount) {
    if (state == null) return;
    final player = state!.playerState;
    state = state!.copyWith(
      playerState: player.copyWith(currency: player.currency + amount),
    );
    _autoSave();
  }

  /// Spend currency
  void spendCurrency(int amount) {
    if (state == null) return;
    final player = state!.playerState;
    if (player.currency < amount) return;
    state = state!.copyWith(
      playerState: player.copyWith(currency: player.currency - amount),
    );
    _autoSave();
  }

  /// Add consumable to inventory
  void addConsumable(String consumableId) {
    if (state == null) return;
    final player = state!.playerState;
    if (player.consumables.length >= 2) return; // Max 2 consumables
    state = state!.copyWith(
      playerState: player.copyWith(
        consumables: [...player.consumables, consumableId],
      ),
    );
    _autoSave();
  }

  /// Auto-save current state
  Future<void> _autoSave() async {
    if (state == null || state!.isGameOver) return;

    final saveRepo = ref.read(saveRepositoryProvider);
    await saveRepo.save(state!, state!.themeId);
  }
}

// ============ Derived Providers ============

/// Whether a game is in progress
@riverpod
bool isGameInProgress(IsGameInProgressRef ref) {
  final game = ref.watch(gameNotifierProvider);
  return game != null && game.isInProgress;
}

/// Current player state
@riverpod
PlayerState? currentPlayer(CurrentPlayerRef ref) {
  return ref.watch(gameNotifierProvider)?.playerState;
}

/// Current floor number
@riverpod
int currentFloor(CurrentFloorRef ref) {
  return ref.watch(gameNotifierProvider)?.currentFloor ?? 0;
}

/// Current area number
@riverpod
int currentArea(CurrentAreaRef ref) {
  return ref.watch(gameNotifierProvider)?.currentArea ?? 0;
}

/// Current node position
@riverpod
int currentNode(CurrentNodeRef ref) {
  return ref.watch(gameNotifierProvider)?.currentNode ?? 0;
}

/// Number of dice player can roll
@riverpod
int playerDiceCount(PlayerDiceCountRef ref) {
  final player = ref.watch(currentPlayerProvider);
  if (player == null) return 1;
  return player.level;
}

/// Available moves from current position
@riverpod
Set<int> availableMoves(AvailableMovesRef ref) {
  final game = ref.watch(gameNotifierProvider);
  if (game == null) return {};

  final manager = ref.read(gameManagerProvider);
  return manager.getAvailableMoves(game);
}

/// Whether player is at exit
@riverpod
bool isAtExit(IsAtExitRef ref) {
  final game = ref.watch(gameNotifierProvider);
  if (game == null) return false;

  final manager = ref.read(gameManagerProvider);
  return manager.isAtExit(game);
}

/// Current event at player's position
@riverpod
EventConfig? currentEvent(CurrentEventRef ref) {
  final game = ref.watch(gameNotifierProvider);
  if (game == null) return null;

  final manager = ref.read(gameManagerProvider);
  return manager.getCurrentEvent(game);
}

/// Whether current event is resolved
@riverpod
bool isCurrentEventResolved(IsCurrentEventResolvedRef ref) {
  final game = ref.watch(gameNotifierProvider);
  if (game == null) return true;

  final node = game.areaState.getNode(game.currentNode);
  return node?.isResolved ?? true;
}

/// Whether game is over
@riverpod
bool isGameOver(IsGameOverRef ref) {
  final game = ref.watch(gameNotifierProvider);
  return game?.isGameOver ?? false;
}

/// Game status
@riverpod
GameStatus? gameStatus(GameStatusRef ref) {
  return ref.watch(gameNotifierProvider)?.status;
}

/// Check if current event is combat
@riverpod
bool isCurrentEventCombat(IsCurrentEventCombatRef ref) {
  final event = ref.watch(currentEventProvider);
  if (event == null) return false;
  return event.type == EventType.combat || event.type == EventType.boss;
}
