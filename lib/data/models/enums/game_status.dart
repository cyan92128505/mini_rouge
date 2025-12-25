/// Current status of the game
enum GameStatus {
  /// Game is in progress
  inProgress,

  /// Player has won (defeated final boss)
  victory,

  /// Player has lost (HP reached 0)
  defeat,
}
