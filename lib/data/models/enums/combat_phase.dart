/// Current phase in combat
enum CombatPhase {
  /// Player is rolling dice
  playerRoll,

  /// Player can take actions (use consumables, skills, reroll)
  playerAction,

  /// Enemy is attacking
  enemyAttack,

  /// Combat round is resolving
  resolution,
}
