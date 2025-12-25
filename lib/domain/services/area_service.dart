import 'dart:math';

import '../../data/models/config/event_config.dart';
import '../../data/models/enums/event_type.dart';
import '../../data/models/state/area_state.dart';
import '../../data/models/state/node_state.dart';

/// Service for generating and managing areas
class AreaService {
  final Random _random;

  AreaService([Random? random]) : _random = random ?? Random();

  /// Grid layout:
  /// ```
  /// [0] -> [1] -> [2]
  ///  |      |      |
  ///  v      v      v
  /// [3] -> [4] -> [5]
  ///  |      |      |
  ///  v      v      v
  /// [6] -> [7] -> [8/exit]
  /// ```
  ///
  /// - Player starts at position 0
  /// - Can only move right or down
  /// - Position 8 is the exit
  /// - Must pass through exactly 4 nodes (start + 3 moves)

  /// Number of regular nodes (excluding exit)
  static const int nodeCount = 8;

  /// Exit position
  static const int exitPosition = 8;

  /// Grid width
  static const int gridWidth = 3;

  /// Grid height
  static const int gridHeight = 3;

  /// Generate a new area with random events
  ///
  /// [eventPool] - Available events to place
  /// [includeBoss] - If true, place boss event at exit
  /// [bossEventId] - ID of boss event to place
  AreaState generateArea({
    required List<EventConfig> eventPool,
    bool includeBoss = false,
    String? bossEventId,
  }) {
    // Build weighted event pool (excluding bosses)
    final weightedPool = <String>[];
    for (final event in eventPool) {
      if (event.type == EventType.boss) continue;
      for (var i = 0; i < event.weight; i++) {
        weightedPool.add(event.id);
      }
    }

    if (weightedPool.isEmpty) {
      throw StateError('Event pool is empty');
    }

    // Build event lookup map
    final eventLookup = <String, EventConfig>{};
    for (final event in eventPool) {
      eventLookup[event.id] = event;
    }

    // Generate nodes
    final nodes = <NodeState>[];
    for (var i = 0; i < nodeCount; i++) {
      String eventId;
      EventType eventType;

      // Position 7 (before exit) gets boss if this is boss area
      if (includeBoss && i == 7 && bossEventId != null) {
        eventId = bossEventId;
        eventType = EventType.boss;
      } else {
        eventId = weightedPool[_random.nextInt(weightedPool.length)];
        eventType = eventLookup[eventId]?.type ?? EventType.empty;
      }

      nodes.add(NodeState(
        position: i,
        eventId: eventId,
        eventType: eventType,
        isRevealed: i == 0, // Only starting node revealed
        isResolved: i == 0, // Starting node is already resolved (no event to handle)
      ));
    }

    return AreaState(
      nodes: nodes,
      visitedNodes: {0}, // Start at node 0
      revealedNodes: {0}, // Only starting node revealed
    );
  }

  /// Get valid move options from current position
  ///
  /// Returns set of positions player can move to
  Set<int> getValidMoves(int currentPosition) {
    if (currentPosition < 0 || currentPosition > nodeCount) {
      return {};
    }

    // Already at exit
    if (currentPosition == exitPosition) {
      return {};
    }

    final row = currentPosition ~/ gridWidth;
    final col = currentPosition % gridWidth;
    final moves = <int>{};

    // Can move right if not at rightmost column
    if (col < gridWidth - 1) {
      moves.add(currentPosition + 1);
    }

    // Can move down if not at bottom row
    if (row < gridHeight - 1) {
      moves.add(currentPosition + gridWidth);
    }

    // Special case: from position 5 or 7, can move to exit (8)
    if (currentPosition == 5 || currentPosition == 7) {
      moves.add(exitPosition);
    }

    return moves;
  }

  /// Check if a position is the exit
  bool isExit(int position) => position == exitPosition;

  /// Check if move from [from] to [to] is valid
  bool isValidMove(int from, int to) {
    return getValidMoves(from).contains(to);
  }

  /// Check if player can move from [from] to [to] within the given area
  ///
  /// Validates that the move is valid (right or down only)
  bool canMoveTo(AreaState area, int from, int to) {
    return isValidMove(from, to);
  }

  /// Move player to a node and update visited nodes
  AreaState moveToNode(AreaState area, int from, int to) {
    if (!canMoveTo(area, from, to)) return area;
    return visitNode(area, to);
  }

  /// Get row for a position
  int getRow(int position) => position ~/ gridWidth;

  /// Get column for a position
  int getCol(int position) => position % gridWidth;

  /// Get position from row and column
  int getPosition(int row, int col) => row * gridWidth + col;

  /// Check if position is on the optimal path (diagonal)
  bool isOnOptimalPath(int position) {
    // Optimal path: 0 -> 4 -> 8 (diagonal)
    return position == 0 || position == 4 || position == exitPosition;
  }

  /// Get all possible paths through the area
  ///
  /// Returns list of paths, each path is a list of positions
  List<List<int>> getAllPaths() {
    final paths = <List<int>>[];
    _findPaths(0, [0], paths);
    return paths;
  }

  void _findPaths(int current, List<int> path, List<List<int>> allPaths) {
    if (current == exitPosition) {
      allPaths.add(List.from(path));
      return;
    }

    for (final next in getValidMoves(current)) {
      path.add(next);
      _findPaths(next, path, allPaths);
      path.removeLast();
    }
  }

  /// Mark a node as visited in the area state
  AreaState visitNode(AreaState area, int position) {
    if (area.visitedNodes.contains(position)) return area;
    return area.copyWith(
      visitedNodes: {...area.visitedNodes, position},
    );
  }

  /// Reveal nodes adjacent to current position
  AreaState revealAdjacentNodes(AreaState area, int currentPosition) {
    final toReveal = getValidMoves(currentPosition);
    return area.copyWith(
      revealedNodes: {...area.revealedNodes, ...toReveal},
    );
  }

  /// Reveal specific nodes (e.g., from scout skill)
  AreaState revealNodes(AreaState area, Set<int> positions) {
    return area.copyWith(
      revealedNodes: {...area.revealedNodes, ...positions},
    );
  }

  /// Mark current node's event as resolved
  AreaState resolveNode(AreaState area, int position) {
    if (position < 0 || position >= area.nodes.length) return area;

    final nodes = List<NodeState>.from(area.nodes);
    nodes[position] = nodes[position].copyWith(isResolved: true);

    return area.copyWith(nodes: nodes);
  }

  /// Reveal adjacent nodes after moving
  AreaState revealAdjacentNodesWithState(AreaState area, int currentPosition) {
    final toReveal = getValidMoves(currentPosition);
    final nodes = List<NodeState>.from(area.nodes);

    for (final pos in toReveal) {
      if (pos < nodes.length) {
        nodes[pos] = nodes[pos].copyWith(isRevealed: true);
      }
    }

    return area.copyWith(
      nodes: nodes,
      revealedNodes: {...area.revealedNodes, ...toReveal},
    );
  }

  /// Get unrevealed node positions
  Set<int> getUnrevealedNodes(AreaState area) {
    final all = List.generate(nodeCount, (i) => i).toSet();
    return all.difference(area.revealedNodes);
  }

  /// Reveal random unrevealed nodes
  AreaState revealRandomNodes(AreaState area, int count) {
    final unrevealed = getUnrevealedNodes(area).toList();
    if (unrevealed.isEmpty) return area;

    unrevealed.shuffle(_random);
    final toReveal = unrevealed.take(count).toSet();

    return revealNodes(area, toReveal);
  }
}
