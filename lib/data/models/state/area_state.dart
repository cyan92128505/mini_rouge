import 'package:freezed_annotation/freezed_annotation.dart';

import 'node_state.dart';

part 'area_state.freezed.dart';
part 'area_state.g.dart';

/// State of the current area
@freezed
class AreaState with _$AreaState {
  const factory AreaState({
    /// All nodes in this area (always 8 nodes + exit)
    required List<NodeState> nodes,

    /// Set of visited node positions
    required Set<int> visitedNodes,

    /// Set of revealed (visible) node positions
    required Set<int> revealedNodes,
  }) = _AreaState;

  const AreaState._();

  /// Create empty area state
  factory AreaState.empty() => const AreaState(
        nodes: [],
        visitedNodes: {},
        revealedNodes: {},
      );

  /// Check if a node is revealed
  bool isNodeRevealed(int position) => revealedNodes.contains(position);

  /// Check if a node is visited
  bool isNodeVisited(int position) => visitedNodes.contains(position);

  /// Get node at position (returns null if invalid position)
  NodeState? getNode(int position) {
    if (position < 0 || position >= nodes.length) return null;
    return nodes[position];
  }

  factory AreaState.fromJson(Map<String, dynamic> json) =>
      _$AreaStateFromJson(json);
}
