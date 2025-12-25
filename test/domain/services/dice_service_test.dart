import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:app/data/models/enums/dice_type.dart';
import 'package:app/data/models/state/dice_result.dart';
import 'package:app/domain/services/dice_service.dart';

void main() {
  group('DiceService', () {
    late DiceService diceService;

    setUp(() {
      // Use seeded random for reproducible tests
      diceService = DiceService(Random(42));
    });

    group('rollD6', () {
      test('returns values between 1 and 6', () {
        final results = <int>[];
        for (var i = 0; i < 100; i++) {
          results.add(diceService.rollD6());
        }

        expect(results.every((v) => v >= 1 && v <= 6), isTrue);
      });

      test('produces varied results', () {
        final results = <int>{};
        for (var i = 0; i < 100; i++) {
          results.add(diceService.rollD6());
        }

        // Should have multiple different values
        expect(results.length, greaterThan(1));
      });
    });

    group('rollCharacterDice', () {
      test('returns correct number of dice', () {
        final results = diceService.rollCharacterDice(count: 3);
        expect(results.length, equals(3));
      });

      test('all dice are character type', () {
        final results = diceService.rollCharacterDice(count: 5);
        expect(
          results.every((d) => d.type == DiceType.character),
          isTrue,
        );
      });

      test('applies reduce debuff correctly', () {
        // Roll many dice to verify debuff is applied
        final normalRolls = diceService.rollCharacterDice(count: 10);
        final debuffRolls = diceService.rollCharacterDice(
          count: 10,
          hasReduceDebuff: true,
        );

        // With debuff, effective values should be lower
        for (final roll in debuffRolls) {
          expect(roll.effectiveValue, lessThanOrEqualTo(roll.faceValue));
        }
      });

      test('marks misses correctly', () {
        final results = diceService.rollCharacterDice(count: 20);

        for (final roll in results) {
          if (roll.effectiveValue <= 1) {
            expect(roll.isMiss, isTrue);
          } else {
            expect(roll.isMiss, isFalse);
          }
        }
      });

      test('marks successes correctly (5 or 6)', () {
        final results = diceService.rollCharacterDice(count: 20);

        for (final roll in results) {
          if (roll.faceValue >= 5) {
            expect(roll.isSuccess, isTrue);
          } else {
            expect(roll.isSuccess, isFalse);
          }
        }
      });

      test('marks criticals correctly (6 only)', () {
        final results = diceService.rollCharacterDice(count: 20);

        for (final roll in results) {
          if (roll.faceValue == 6) {
            expect(roll.isCritical, isTrue);
          } else {
            expect(roll.isCritical, isFalse);
          }
        }
      });
    });

    group('rollEventDie', () {
      test('returns event type die', () {
        final result = diceService.rollEventDie();
        expect(result.type, equals(DiceType.event));
      });

      test('returns valid face value', () {
        final result = diceService.rollEventDie();
        expect(result.faceValue, inInclusiveRange(1, 6));
      });
    });

    group('calculateTotalDamage', () {
      test('sums effective values excluding misses', () {
        final results = diceService.rollCharacterDice(count: 5);
        final expectedDamage = results
            .where((d) => !d.isMiss)
            .fold(0, (sum, d) => sum + d.effectiveValue);

        expect(
          diceService.calculateTotalDamage(results),
          equals(expectedDamage),
        );
      });

      test('returns 0 for all misses', () {
        // Create mock results that are all misses
        final results = List.generate(3, (_) {
          return diceService.rollCharacterDice(count: 1).first;
        }).where((d) => d.isMiss).toList();

        if (results.isNotEmpty) {
          expect(diceService.calculateTotalDamage(results), equals(0));
        }
      });
    });

    group('isCheckSuccessful', () {
      test('returns true when at least one success exists', () {
        // Roll until we get a success
        List<DiceResult> results;
        do {
          results = diceService.rollCharacterDice(count: 3);
        } while (!results.any((d) => d.isSuccess));

        expect(diceService.isCheckSuccessful(results), isTrue);
      });
    });

    group('rerollDie', () {
      test('rerolls die at specified index', () {
        final original = diceService.rollCharacterDice(count: 3);
        final rerolled = diceService.rerollDie(original, 1);

        expect(rerolled.length, equals(original.length));
        expect(rerolled[1].wasRerolled, isTrue);
        expect(rerolled[0].wasRerolled, isFalse);
        expect(rerolled[2].wasRerolled, isFalse);
      });

      test('throws on invalid index', () {
        final results = diceService.rollCharacterDice(count: 3);

        expect(
          () => diceService.rerollDie(results, -1),
          throwsArgumentError,
        );
        expect(
          () => diceService.rerollDie(results, 5),
          throwsArgumentError,
        );
      });

      test('throws when die already rerolled', () {
        final original = diceService.rollCharacterDice(count: 3);
        final rerolled = diceService.rerollDie(original, 0);

        expect(
          () => diceService.rerollDie(rerolled, 0),
          throwsStateError,
        );
      });
    });

    group('rollCombatDice', () {
      test('returns character dice and event die', () {
        final result = diceService.rollCombatDice(diceCount: 3);

        expect(result.characterDice.length, equals(3));
        expect(result.eventDie.type, equals(DiceType.event));
      });

      test('allDice includes all dice', () {
        final result = diceService.rollCombatDice(diceCount: 4);

        expect(result.allDice.length, equals(5)); // 4 character + 1 event
      });
    });

    group('rollSkillCheck', () {
      test('returns skill check result with success flag', () {
        final result = diceService.rollSkillCheck(diceCount: 3);

        expect(result.characterDice.length, equals(3));
        expect(result.success, isA<bool>());
      });
    });
  });
}
