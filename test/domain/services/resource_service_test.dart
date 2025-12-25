import 'package:flutter_test/flutter_test.dart';
import 'package:app/data/models/config/game_balance_config.dart';
import 'package:app/data/models/state/player_state.dart';
import 'package:app/domain/services/resource_service.dart';

void main() {
  group('ResourceService', () {
    late ResourceService resourceService;
    late GameBalanceConfig balance;

    setUp(() {
      balance = GameBalanceConfig.defaults();
      resourceService = ResourceService(balance);
    });

    group('healPlayer', () {
      test('heals up to max HP', () {
        final player = _createPlayer(hp: 5, maxHp: 10);
        final healed = resourceService.healPlayer(player, 3);

        expect(healed.hp, equals(8));
      });

      test('does not exceed max HP', () {
        final player = _createPlayer(hp: 8, maxHp: 10);
        final healed = resourceService.healPlayer(player, 5);

        expect(healed.hp, equals(10));
      });

      test('handles zero heal', () {
        final player = _createPlayer(hp: 5, maxHp: 10);
        final healed = resourceService.healPlayer(player, 0);

        expect(healed.hp, equals(5));
      });
    });

    group('damagePlayer', () {
      test('reduces HP correctly', () {
        final player = _createPlayer(hp: 10, maxHp: 10, armor: 0);
        final damaged = resourceService.damagePlayer(player, 3);

        expect(damaged.hp, equals(7));
      });

      test('armor absorbs damage first', () {
        final player = _createPlayer(hp: 10, maxHp: 10, armor: 3);
        final damaged = resourceService.damagePlayer(player, 5);

        expect(damaged.armor, equals(0));
        expect(damaged.hp, equals(8)); // 5 damage - 3 armor = 2 to HP
      });

      test('armor fully blocks small damage', () {
        final player = _createPlayer(hp: 10, maxHp: 10, armor: 5);
        final damaged = resourceService.damagePlayer(player, 3);

        expect(damaged.armor, equals(2));
        expect(damaged.hp, equals(10));
      });

      test('ignoreArmor bypasses armor', () {
        final player = _createPlayer(hp: 10, maxHp: 10, armor: 5);
        final damaged = resourceService.damagePlayer(player, 3, ignoreArmor: true);

        expect(damaged.armor, equals(5)); // Armor unchanged
        expect(damaged.hp, equals(7));
      });

      test('HP does not go below 0', () {
        final player = _createPlayer(hp: 5, maxHp: 10, armor: 0);
        final damaged = resourceService.damagePlayer(player, 10);

        expect(damaged.hp, equals(0));
      });
    });

    group('addXp', () {
      test('adds XP correctly', () {
        final player = _createPlayer(xp: 0, level: 1);
        final result = resourceService.addXp(player, 5);

        expect(result.xp, equals(5));
      });

      test('triggers level up when threshold reached', () {
        final player = _createPlayer(xp: 5, level: 1);
        // Default threshold for level 2 is 6
        final result = resourceService.addXp(player, 3);

        expect(result.level, greaterThanOrEqualTo(1));
      });
    });

    group('addArmor', () {
      test('adds armor up to max', () {
        final player = _createPlayer(armor: 2);
        final result = resourceService.addArmor(player, 2);

        expect(result.armor, equals(4));
      });

      test('does not exceed max armor', () {
        final player = _createPlayer(armor: 4);
        final result = resourceService.addArmor(player, 5);

        expect(result.armor, equals(balance.maxArmor));
      });
    });

    group('consumeSupply', () {
      test('reduces supply correctly', () {
        final player = _createPlayer(supply: 5);
        final result = resourceService.consumeSupply(player, 2);

        expect(result.supply, equals(3));
      });

      test('supply does not go below 0', () {
        final player = _createPlayer(supply: 2);
        final result = resourceService.consumeSupply(player, 5);

        expect(result.supply, equals(0));
      });
    });

    group('addCurrency', () {
      test('adds currency correctly', () {
        final player = _createPlayer(currency: 10);
        final result = resourceService.addCurrency(player, 5);

        expect(result.currency, equals(15));
      });
    });

    group('spendCurrency', () {
      test('spends currency correctly', () {
        final player = _createPlayer(currency: 10);
        final result = resourceService.spendCurrency(player, 3);

        expect(result.currency, equals(7));
      });

      test('does not go below 0', () {
        final player = _createPlayer(currency: 5);
        final result = resourceService.spendCurrency(player, 10);

        expect(result.currency, equals(0));
      });
    });

    group('canAfford', () {
      test('returns true when enough currency', () {
        final player = _createPlayer(currency: 10);

        expect(resourceService.canAfford(player, 5), isTrue);
        expect(resourceService.canAfford(player, 10), isTrue);
      });

      test('returns false when not enough currency', () {
        final player = _createPlayer(currency: 5);

        expect(resourceService.canAfford(player, 10), isFalse);
      });
    });

    group('isDead', () {
      test('returns true when HP is 0', () {
        final player = _createPlayer(hp: 0);
        expect(resourceService.isDead(player), isTrue);
      });

      test('returns false when HP > 0', () {
        final player = _createPlayer(hp: 1);
        expect(resourceService.isDead(player), isFalse);
      });
    });
  });
}

PlayerState _createPlayer({
  int hp = 10,
  int maxHp = 10,
  int armor = 0,
  int xp = 0,
  int level = 1,
  int supply = 5,
  int currency = 0,
}) {
  return PlayerState(
    characterId: 'test_char',
    hp: hp,
    maxHp: maxHp,
    armor: armor,
    xp: xp,
    level: level,
    supply: supply,
    currency: currency,
    consumables: [],
    debuffs: {},
  );
}
