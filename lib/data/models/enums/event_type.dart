/// Types of events that can occur at nodes in the game
enum EventType {
  combat('event_combat'),
  boss('event_boss'),
  checkReward('event_check_reward'),
  checkRisk('event_check_risk'),
  random('event_random'),
  convert('event_convert'),
  shop('event_shop'),
  rest('event_rest'),
  treasure('event_treasure'),
  empty('event_empty');

  const EventType(this.id);
  final String id;

  static EventType fromId(String id) {
    return EventType.values.firstWhere(
      (e) => e.id == id,
      orElse: () => EventType.empty,
    );
  }
}
