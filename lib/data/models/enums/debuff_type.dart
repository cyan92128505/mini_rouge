/// Types of debuffs that can affect the player
enum DebuffType {
  /// All dice results -1
  reduce('debuff_reduce'),

  /// HP loss on each roll
  dot('debuff_dot'),

  /// Cannot preview next nodes
  blind('debuff_blind');

  const DebuffType(this.id);
  final String id;

  static DebuffType fromId(String id) {
    return DebuffType.values.firstWhere(
      (e) => e.id == id,
      orElse: () => throw ArgumentError('Unknown DebuffType id: $id'),
    );
  }
}
