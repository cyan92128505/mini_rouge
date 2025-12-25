import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/event_type.dart';

part 'node_state.freezed.dart';
part 'node_state.g.dart';

/// State of a single node in an area
@freezed
class NodeState with _$NodeState {
  const factory NodeState({
    /// Position in the area grid (0-7, 8 is exit)
    required int position,

    /// ID of the event at this node
    required String eventId,

    /// Type of event at this node
    required EventType eventType,

    /// Whether the node has been revealed
    @Default(false) bool isRevealed,

    /// Whether the event has been resolved
    @Default(false) bool isResolved,
  }) = _NodeState;

  factory NodeState.fromJson(Map<String, dynamic> json) =>
      _$NodeStateFromJson(json);
}
