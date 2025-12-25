/// Category of consumable items
enum ConsumableCategory {
  /// Offensive consumables (used in combat)
  attack('attack'),

  /// Defensive consumables (healing, buffs)
  defense('defense');

  const ConsumableCategory(this.id);
  final String id;

  static ConsumableCategory fromId(String id) {
    return ConsumableCategory.values.firstWhere(
      (e) => e.id == id,
      orElse: () => throw ArgumentError('Unknown ConsumableCategory id: $id'),
    );
  }

  @override
  String toString() => id;
}
