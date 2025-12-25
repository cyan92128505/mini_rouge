import '../../data/models/config/config.dart';
import '../../data/models/enums/debuff_type.dart';
import '../../data/models/enums/event_type.dart';
import '../../data/models/state/player_state.dart';
import 'dice_service.dart';
import 'resource_service.dart';

/// Service for handling event resolution
class EventService {
  final DiceService _diceService;
  final ResourceService _resourceService;

  EventService(this._diceService, this._resourceService);

  /// Resolve a check event (reward or risk)
  CheckEventResult resolveCheckEvent({
    required EventConfig event,
    required PlayerState player,
    required int diceCount,
  }) {
    final rollResult = _diceService.rollSkillCheck(
      diceCount: diceCount,
      hasReduceDebuff: player.hasReduceDebuff,
    );

    final typeConfig = event.typeConfig;
    if (typeConfig is! CheckEventConfig) {
      throw StateError('Event is not a check event');
    }

    final eventValue = rollResult.eventValue.toString();
    RewardConfig? reward;
    PenaltyConfig? penalty;

    if (rollResult.success) {
      reward = typeConfig.rewardsByDie[eventValue];
    } else if (event.type == EventType.checkRisk) {
      penalty = typeConfig.penaltiesByDie?[eventValue];
    }

    return CheckEventResult(
      diceResults: rollResult.characterDice,
      eventDieResult: rollResult.eventValue,
      success: rollResult.success,
      reward: reward,
      penalty: penalty,
    );
  }

  /// Resolve a random event
  RandomEventResult resolveRandomEvent({
    required EventConfig event,
    required PlayerState player,
  }) {
    final eventDie = _diceService.rollD6();

    final typeConfig = event.typeConfig;
    if (typeConfig is! RandomEventConfig) {
      throw StateError('Event is not a random event');
    }

    final outcome = typeConfig.outcomesByDie[eventDie.toString()];

    return RandomEventResult(
      eventDieResult: eventDie,
      outcome: outcome,
    );
  }

  /// Apply a reward to player
  PlayerState applyReward(PlayerState player, RewardConfig reward) {
    switch (reward.type) {
      case 'hp':
        return _resourceService.heal(player, reward.amount);
      case 'xp':
        return _resourceService.addXp(player, reward.amount);
      case 'currency':
        return _resourceService.addCurrency(player, reward.amount);
      case 'armor':
        return _resourceService.addArmor(player, reward.amount);
      case 'supply':
        return _resourceService.addSupply(player, reward.amount);
      case 'consumable':
        if (reward.itemId != null) {
          return _resourceService.addConsumable(player, reward.itemId!) ?? player;
        }
        return player;
      default:
        return player;
    }
  }

  /// Apply a penalty to player
  PlayerState applyPenalty(PlayerState player, PenaltyConfig penalty) {
    switch (penalty.type) {
      case 'damage':
        return _resourceService.applyDamage(player, penalty.amount);
      case 'debuff':
        if (penalty.debuffType != null) {
          final debuff = DebuffType.fromId(penalty.debuffType!);
          return _resourceService.addDebuff(player, debuff);
        }
        return player;
      case 'lose_currency':
        return _resourceService.removeCurrency(player, penalty.amount) ?? player;
      case 'lose_xp':
        return _resourceService.removeXp(player, penalty.amount);
      default:
        return player;
    }
  }

  /// Apply a random event outcome
  PlayerState applyRandomOutcome(
    PlayerState player,
    RandomOutcomeConfig outcome,
  ) {
    if (outcome.isPositive && outcome.reward != null) {
      return applyReward(player, outcome.reward!);
    } else if (!outcome.isPositive && outcome.penalty != null) {
      return applyPenalty(player, outcome.penalty!);
    }
    return player;
  }

  /// Get rest event options
  RestEventOptions getRestOptions(EventConfig event) {
    final typeConfig = event.typeConfig;
    if (typeConfig is! RestEventConfig) {
      throw StateError('Event is not a rest event');
    }

    return RestEventOptions(
      healAmount: typeConfig.healAmount,
      supplyAmount: typeConfig.supplyAmount,
      trainAmount: typeConfig.trainAmount,
    );
  }

  /// Apply rest choice
  PlayerState applyRestChoice(PlayerState player, RestChoice choice, RestEventConfig config) {
    var newPlayer = player;

    switch (choice) {
      case RestChoice.heal:
        newPlayer = _resourceService.heal(newPlayer, config.healAmount);
        break;
      case RestChoice.resupply:
        newPlayer = _resourceService.addSupply(newPlayer, config.supplyAmount);
        break;
      case RestChoice.train:
        newPlayer = _resourceService.addXp(newPlayer, config.trainAmount);
        break;
    }

    // Rest always refreshes skills
    newPlayer = _resourceService.refreshSkills(newPlayer);

    return newPlayer;
  }

  /// Get convert event info
  ConvertEventInfo getConvertInfo(EventConfig event) {
    final typeConfig = event.typeConfig;
    if (typeConfig is! ConvertEventConfig) {
      throw StateError('Event is not a convert event');
    }

    return ConvertEventInfo(
      consumeType: typeConfig.consumeType,
      consumeAmount: typeConfig.consumeAmount,
      receiveType: typeConfig.receiveType,
      receiveAmount: typeConfig.receiveAmount,
    );
  }

  /// Check if player can afford convert event
  bool canAffordConvert(PlayerState player, ConvertEventConfig config) {
    switch (config.consumeType) {
      case 'currency':
        return player.currency >= config.consumeAmount;
      case 'hp':
        return player.hp > config.consumeAmount;
      case 'xp':
        return player.xp >= config.consumeAmount;
      case 'supply':
        return player.supply >= config.consumeAmount;
      default:
        return false;
    }
  }

  /// Execute convert event
  PlayerState executeConvert(PlayerState player, ConvertEventConfig config) {
    if (!canAffordConvert(player, config)) {
      throw StateError('Cannot afford convert event');
    }

    var newPlayer = player;

    // Consume resource
    switch (config.consumeType) {
      case 'currency':
        newPlayer = _resourceService.removeCurrency(newPlayer, config.consumeAmount)!;
        break;
      case 'hp':
        newPlayer = _resourceService.applyDamage(newPlayer, config.consumeAmount, ignoreArmor: true);
        break;
      case 'xp':
        newPlayer = _resourceService.removeXp(newPlayer, config.consumeAmount);
        break;
      case 'supply':
        newPlayer = newPlayer.copyWith(supply: newPlayer.supply - config.consumeAmount);
        break;
    }

    // Receive resource
    switch (config.receiveType) {
      case 'hp':
        newPlayer = _resourceService.heal(newPlayer, config.receiveAmount);
        break;
      case 'xp':
        newPlayer = _resourceService.addXp(newPlayer, config.receiveAmount);
        break;
      case 'currency':
        newPlayer = _resourceService.addCurrency(newPlayer, config.receiveAmount);
        break;
      case 'supply':
        newPlayer = _resourceService.addSupply(newPlayer, config.receiveAmount);
        break;
      case 'armor':
        newPlayer = _resourceService.addArmor(newPlayer, config.receiveAmount);
        break;
    }

    return newPlayer;
  }

  /// Get shop items
  List<ShopItem> getShopItems(
    EventConfig event,
    List<ConsumableConfig> allConsumables,
  ) {
    final typeConfig = event.typeConfig;
    if (typeConfig is! ShopEventConfig) {
      throw StateError('Event is not a shop event');
    }

    final items = <ShopItem>[];
    for (final itemId in typeConfig.itemPool) {
      final consumable = allConsumables.where((c) => c.id == itemId).firstOrNull;
      if (consumable != null) {
        items.add(ShopItem(
          consumable: consumable,
          buyPrice: consumable.buyPrice,
          sellPrice: consumable.sellPrice,
        ));
      }
    }

    return items;
  }

  /// Buy item from shop
  PlayerState? buyItem(PlayerState player, ConsumableConfig item) {
    // Check if can afford
    if (player.currency < item.buyPrice) return null;

    // Check if can carry
    final newPlayer = _resourceService.addConsumable(player, item.id);
    if (newPlayer == null) return null;

    // Deduct cost
    return _resourceService.removeCurrency(newPlayer, item.buyPrice);
  }

  /// Sell item to shop
  PlayerState sellItem(PlayerState player, ConsumableConfig item) {
    final sellPrice = item.sellPrice ?? 0;
    if (sellPrice == 0) return player;

    // Remove item
    var newPlayer = _resourceService.removeConsumable(player, item.id);

    // Add currency
    newPlayer = _resourceService.addCurrency(newPlayer, sellPrice);

    return newPlayer;
  }
}

/// Result of a check event
class CheckEventResult {
  final List diceResults;
  final int eventDieResult;
  final bool success;
  final RewardConfig? reward;
  final PenaltyConfig? penalty;

  CheckEventResult({
    required this.diceResults,
    required this.eventDieResult,
    required this.success,
    this.reward,
    this.penalty,
  });
}

/// Result of a random event
class RandomEventResult {
  final int eventDieResult;
  final RandomOutcomeConfig? outcome;

  RandomEventResult({
    required this.eventDieResult,
    this.outcome,
  });
}

/// Options for rest event
class RestEventOptions {
  final int healAmount;
  final int supplyAmount;
  final int trainAmount;

  RestEventOptions({
    required this.healAmount,
    required this.supplyAmount,
    required this.trainAmount,
  });
}

/// Rest choice options
enum RestChoice {
  heal,
  resupply,
  train,
}

/// Info about convert event
class ConvertEventInfo {
  final String consumeType;
  final int consumeAmount;
  final String receiveType;
  final int receiveAmount;

  ConvertEventInfo({
    required this.consumeType,
    required this.consumeAmount,
    required this.receiveType,
    required this.receiveAmount,
  });
}

/// Shop item info
class ShopItem {
  final ConsumableConfig consumable;
  final int buyPrice;
  final int? sellPrice;

  ShopItem({
    required this.consumable,
    required this.buyPrice,
    this.sellPrice,
  });

  bool get canSell => sellPrice != null && sellPrice! > 0;
}
