import '../../data/models/state/game_state.dart';
import 'area_service.dart';

/// Service for handling player navigation through areas
class NavigationService {
  final AreaService _areaService;

  NavigationService(this._areaService);

  /// Check if player can move to target node
  bool canMoveTo(GameState state, int targetNode) {
    // Can't move if game is over
    if (state.isGameOver) return false;

    // Can't move if current event is not resolved
    if (!_isCurrentEventResolved(state)) return false;

    // Check if move is valid
    return _areaService.isValidMove(state.currentNode, targetNode);
  }

  /// Check if current node's event has been resolved
  bool _isCurrentEventResolved(GameState state) {
    final currentNode = state.currentNode;

    // Exit position is always "resolved"
    if (_areaService.isExit(currentNode)) {
      return true;
    }

    // Check if current node is resolved
    final node = state.areaState.getNode(currentNode);
    return node?.isResolved ?? true;
  }

  /// Execute movement to target node
  ///
  /// Returns updated game state with new position and revealed nodes
  GameState moveTo(GameState state, int targetNode) {
    if (!canMoveTo(state, targetNode)) {
      throw StateError('Cannot move to node $targetNode');
    }

    // Update area state
    var newAreaState = state.areaState;

    // Mark new node as visited
    newAreaState = _areaService.visitNode(newAreaState, targetNode);

    // Reveal adjacent nodes (unless blinded)
    if (!state.playerState.isBlinded) {
      newAreaState = _areaService.revealAdjacentNodes(newAreaState, targetNode);
    }

    return state.copyWith(currentNode: targetNode, areaState: newAreaState);
  }

  /// Check if player has reached the exit
  bool isAtExit(GameState state) {
    return _areaService.isExit(state.currentNode);
  }

  /// Get available movement options
  Set<int> getAvailableMoves(GameState state) {
    if (!_isCurrentEventResolved(state)) {
      return {};
    }

    return _areaService.getValidMoves(state.currentNode);
  }

  /// Get nodes that are visible to the player
  Set<int> getVisibleNodes(GameState state) {
    return state.areaState.revealedNodes;
  }

  /// Check if a specific node is visible
  bool isNodeVisible(GameState state, int position) {
    return state.areaState.isNodeRevealed(position);
  }

  /// Check if a specific node has been visited
  bool isNodeVisited(GameState state, int position) {
    return state.areaState.isNodeVisited(position);
  }

  /// Use scout skill to reveal hidden nodes
  GameState useScoutSkill(GameState state, int nodesToReveal) {
    if (!state.playerState.exploreSkillAvailable) {
      throw StateError('Explore skill is not available');
    }

    // Reveal random unrevealed nodes
    final newAreaState = _areaService.revealRandomNodes(
      state.areaState,
      nodesToReveal,
    );

    // Mark skill as used
    final newPlayerState = state.playerState.copyWith(
      exploreSkillAvailable: false,
    );

    return state.copyWith(areaState: newAreaState, playerState: newPlayerState);
  }

  /// Skip current node without resolving (evade skill)
  GameState skipCurrentNode(GameState state) {
    if (!state.playerState.exploreSkillAvailable) {
      throw StateError('Explore skill is not available');
    }

    // Mark current node as resolved (skipped)
    final newAreaState = _areaService.resolveNode(
      state.areaState,
      state.currentNode,
    );

    // Mark skill as used
    final newPlayerState = state.playerState.copyWith(
      exploreSkillAvailable: false,
    );

    return state.copyWith(areaState: newAreaState, playerState: newPlayerState);
  }

  /// Mark current node as resolved after event completion
  GameState resolveCurrentNode(GameState state) {
    final newAreaState = _areaService.resolveNode(
      state.areaState,
      state.currentNode,
    );

    return state.copyWith(areaState: newAreaState);
  }

  /// Calculate minimum remaining moves to exit
  int getMinMovesToExit(int currentPosition) {
    if (_areaService.isExit(currentPosition)) return 0;

    final row = _areaService.getRow(currentPosition);
    final col = _areaService.getCol(currentPosition);

    // Manhattan distance to bottom-right corner
    return (2 - row) + (2 - col);
  }

  /// Get path info for current position
  PathInfo getPathInfo(GameState state) {
    final current = state.currentNode;
    final availableMoves = getAvailableMoves(state);
    final minMoves = getMinMovesToExit(current);
    final isAtExit = _areaService.isExit(current);

    return PathInfo(
      currentPosition: current,
      currentRow: _areaService.getRow(current),
      currentCol: _areaService.getCol(current),
      availableMoves: availableMoves,
      minMovesToExit: minMoves,
      isAtExit: isAtExit,
      visitedCount: state.areaState.visitedNodes.length,
    );
  }
}

/// Information about current path state
class PathInfo {
  final int currentPosition;
  final int currentRow;
  final int currentCol;
  final Set<int> availableMoves;
  final int minMovesToExit;
  final bool isAtExit;
  final int visitedCount;

  PathInfo({
    required this.currentPosition,
    required this.currentRow,
    required this.currentCol,
    required this.availableMoves,
    required this.minMovesToExit,
    required this.isAtExit,
    required this.visitedCount,
  });

  bool get canMoveRight => availableMoves.contains(currentPosition + 1);
  bool get canMoveDown => availableMoves.contains(currentPosition + 3);
}
