/// Type of character skill
enum SkillType {
  /// Skill used during combat (replaces attack)
  combat('combat'),

  /// Skill used during exploration
  explore('explore');

  const SkillType(this.id);
  final String id;

  static SkillType fromId(String id) {
    return SkillType.values.firstWhere(
      (e) => e.id == id,
      orElse: () => throw ArgumentError('Unknown SkillType id: $id'),
    );
  }

  @override
  String toString() => id;
}
