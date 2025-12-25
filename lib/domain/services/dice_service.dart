import 'dart:math';

import '../../data/models/enums/dice_type.dart';
import '../../data/models/state/dice_result.dart';

/// Service for handling all dice rolling mechanics
class DiceService {
  final Random _random;

  DiceService([Random? random]) : _random = random ?? Random();

  /// Roll a single D6 (1-6)
  int rollD6() => _random.nextInt(6) + 1;

  /// Roll multiple character dice
  ///
  /// [count] - Number of dice to roll
  /// [hasReduceDebuff] - Whether reduce debuff is active (dice -1)
  List<DiceResult> rollCharacterDice({
    required int count,
    bool hasReduceDebuff = false,
  }) {
    return List.generate(count, (_) {
      final value = rollD6();
      return DiceResult.fromRoll(
        value,
        hasReduceDebuff: hasReduceDebuff,
        type: DiceType.character,
      );
    });
  }

  /// Roll a single event die
  DiceResult rollEventDie() {
    return DiceResult.fromRoll(
      rollD6(),
      type: DiceType.event,
    );
  }

  /// Roll debuff dice (if player has DOT, etc.)
  DiceResult rollDebuffDie() {
    return DiceResult.fromRoll(
      rollD6(),
      type: DiceType.debuff,
    );
  }

  /// Process critical rolls (6s can be rerolled and added)
  ///
  /// Returns total bonus damage from critical chains
  int processCriticalChain() {
    int total = 0;
    int roll = rollD6();

    while (roll == 6) {
      total += 6;
      roll = rollD6();
    }

    // Add final non-6 roll if we had at least one 6
    if (total > 0) {
      total += roll;
    }

    return total;
  }

  /// Calculate total damage from dice results
  ///
  /// Excludes misses (effective value <= 1) and event dice
  int calculateTotalDamage(List<DiceResult> results) {
    return results
        .where((d) => !d.isMiss && d.type == DiceType.character)
        .fold(0, (sum, d) => sum + d.effectiveValue);
  }

  /// Check if skill check passed
  ///
  /// Success requires at least one character die showing 5 or 6
  bool isCheckSuccessful(List<DiceResult> results) {
    return results.any((d) => d.isSuccess && d.type == DiceType.character);
  }

  /// Count number of successful dice (5 or 6)
  int countSuccesses(List<DiceResult> results) {
    return results
        .where((d) => d.isSuccess && d.type == DiceType.character)
        .length;
  }

  /// Count number of critical dice (6)
  int countCriticals(List<DiceResult> results) {
    return results
        .where((d) => d.isCritical && d.type == DiceType.character)
        .length;
  }

  /// Count number of misses (effective value <= 1)
  int countMisses(List<DiceResult> results) {
    return results.where((d) => d.isMiss).length;
  }

  /// Reroll a specific die in the results
  ///
  /// Returns new list with the die at [index] rerolled
  List<DiceResult> rerollDie(
    List<DiceResult> results,
    int index, {
    bool hasReduceDebuff = false,
  }) {
    if (index < 0 || index >= results.length) {
      throw ArgumentError('Invalid die index: $index');
    }

    if (results[index].wasRerolled) {
      throw StateError('Die at index $index has already been rerolled');
    }

    final newResults = List<DiceResult>.from(results);
    final newValue = rollD6();
    newResults[index] = results[index].reroll(
      newValue,
      hasReduceDebuff: hasReduceDebuff,
    );

    return newResults;
  }

  /// Roll all dice for a combat turn
  ///
  /// Returns character dice + event die
  CombatRollResult rollCombatDice({
    required int diceCount,
    bool hasReduceDebuff = false,
    bool hasDotDebuff = false,
  }) {
    final characterDice = rollCharacterDice(
      count: diceCount,
      hasReduceDebuff: hasReduceDebuff,
    );

    final eventDie = rollEventDie();

    // Process criticals
    int criticalBonus = 0;
    for (final die in characterDice) {
      if (die.isCritical) {
        criticalBonus += processCriticalChain();
      }
    }

    return CombatRollResult(
      characterDice: characterDice,
      eventDie: eventDie,
      criticalBonus: criticalBonus,
    );
  }

  /// Roll dice for a skill check
  SkillCheckResult rollSkillCheck({
    required int diceCount,
    bool hasReduceDebuff = false,
  }) {
    final characterDice = rollCharacterDice(
      count: diceCount,
      hasReduceDebuff: hasReduceDebuff,
    );

    final eventDie = rollEventDie();
    final success = isCheckSuccessful(characterDice);

    return SkillCheckResult(
      characterDice: characterDice,
      eventDie: eventDie,
      success: success,
    );
  }
}

/// Result of rolling combat dice
class CombatRollResult {
  final List<DiceResult> characterDice;
  final DiceResult eventDie;
  final int criticalBonus;

  CombatRollResult({
    required this.characterDice,
    required this.eventDie,
    required this.criticalBonus,
  });

  /// Total damage from character dice (excluding misses) + critical bonus
  int get totalDamage {
    final baseDamage = characterDice
        .where((d) => !d.isMiss)
        .fold(0, (sum, d) => sum + d.effectiveValue);
    return baseDamage + criticalBonus;
  }

  /// All dice combined (for display)
  List<DiceResult> get allDice => [...characterDice, eventDie];
}

/// Result of a skill check roll
class SkillCheckResult {
  final List<DiceResult> characterDice;
  final DiceResult eventDie;
  final bool success;

  SkillCheckResult({
    required this.characterDice,
    required this.eventDie,
    required this.success,
  });

  /// Event die value (1-6) for looking up rewards/penalties
  int get eventValue => eventDie.faceValue;

  /// All dice combined (for display)
  List<DiceResult> get allDice => [...characterDice, eventDie];
}
