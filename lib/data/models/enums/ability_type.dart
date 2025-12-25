/// Types of special abilities that enemies can have
enum AbilityType {
  /// Apply reduce debuff on hit
  debuffReduce('ability_debuff_reduce'),

  /// Apply DOT debuff on hit
  debuffDot('ability_debuff_dot'),

  /// Apply blind debuff on hit
  debuffBlind('ability_debuff_blind'),

  /// Attack ignores armor
  ignoreArmor('ability_ignore_armor'),

  /// Reduce player XP on hit
  weaken('ability_weaken');

  const AbilityType(this.id);
  final String id;

  static AbilityType fromId(String id) {
    return AbilityType.values.firstWhere(
      (e) => e.id == id,
      orElse: () => throw ArgumentError('Unknown AbilityType id: $id'),
    );
  }

  @override
  String toString() => id;
}
