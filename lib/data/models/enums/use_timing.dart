/// When a consumable can be used
enum UseTiming {
  /// Can only be used during combat
  combat('combat'),

  /// Can be used at any time
  any('any'),

  /// Must be used before a skill check
  beforeCheck('beforeCheck');

  const UseTiming(this.id);
  final String id;

  static UseTiming fromId(String id) {
    return UseTiming.values.firstWhere(
      (e) => e.id == id,
      orElse: () => throw ArgumentError('Unknown UseTiming id: $id'),
    );
  }

  @override
  String toString() => id;
}
