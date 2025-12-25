import '../../data/models/config/game_balance_config.dart';
import '../../data/models/enums/debuff_type.dart';
import '../../data/models/enums/feat_cost_type.dart';
import '../../data/models/state/player_state.dart';

/// Service for managing player resources (HP, XP, Supply, etc.)
class ResourceService {
  final GameBalanceConfig _balance;

  ResourceService(this._balance);

  /// Apply damage to player
  ///
  /// [ignoreArmor] - If true, armor is not subtracted from damage
  PlayerState applyDamage(
    PlayerState player,
    int damage, {
    bool ignoreArmor = false,
  }) {
    if (damage <= 0) return player;

    final effectiveDamage = ignoreArmor
        ? damage
        : (damage - player.armor).clamp(0, damage);

    final newHp = (player.hp - effectiveDamage).clamp(0, player.maxHp);
    return player.copyWith(hp: newHp);
  }

  /// Heal player HP
  PlayerState heal(PlayerState player, int amount) {
    if (amount <= 0) return player;

    final newHp = (player.hp + amount).clamp(0, player.maxHp);
    return player.copyWith(hp: newHp);
  }

  /// Heal player HP (alias for heal)
  PlayerState healPlayer(PlayerState player, int amount) => heal(player, amount);

  /// Apply damage to player with armor absorption
  ///
  /// Armor absorbs damage first and is consumed, remaining damage goes to HP
  /// [ignoreArmor] - If true, armor is not used
  PlayerState damagePlayer(
    PlayerState player,
    int damage, {
    bool ignoreArmor = false,
  }) {
    if (damage <= 0) return player;

    if (ignoreArmor) {
      final newHp = (player.hp - damage).clamp(0, player.maxHp);
      return player.copyWith(hp: newHp);
    }

    // Armor absorbs damage first
    final armorAbsorbed = damage.clamp(0, player.armor);
    final remainingDamage = damage - armorAbsorbed;
    final newArmor = player.armor - armorAbsorbed;
    final newHp = (player.hp - remainingDamage).clamp(0, player.maxHp);

    return player.copyWith(hp: newHp, armor: newArmor);
  }

  /// Add XP and check for level up
  ///
  /// Returns updated player state with new XP and potentially new level
  /// At max level, excess XP converts to HP
  PlayerState addXp(PlayerState player, int amount) {
    if (amount <= 0) return player;

    var newXp = player.xp + amount;
    var newLevel = player.level;
    var newHp = player.hp;

    // Check for level ups
    while (newLevel < _balance.maxLevel) {
      final nextThreshold = _balance.getXpThreshold(newLevel + 1);
      if (newXp >= nextThreshold) {
        newLevel++;
      } else {
        break;
      }
    }

    // At max level, convert excess XP to HP
    if (newLevel >= _balance.maxLevel) {
      final maxThreshold = _balance.getXpThreshold(_balance.maxLevel);
      if (newXp > maxThreshold) {
        final excessXp = newXp - maxThreshold;
        final hpGain = (excessXp * _balance.xpToHpRatio).floor();
        newHp = (player.hp + hpGain).clamp(0, player.maxHp);
        newXp = maxThreshold;
      }
    }

    return player.copyWith(
      xp: newXp,
      level: newLevel,
      hp: newHp,
    );
  }

  /// Remove XP (e.g., from weaken ability)
  PlayerState removeXp(PlayerState player, int amount) {
    if (amount <= 0) return player;

    final newXp = player.xp - amount;

    // If XP drops below current level threshold, reduce level
    var newLevel = player.level;
    while (newLevel > 1 && newXp < _balance.getXpThreshold(newLevel)) {
      newLevel--;
    }

    return player.copyWith(
      xp: newXp.clamp(0, 999),
      level: newLevel,
    );
  }

  /// Add currency
  PlayerState addCurrency(PlayerState player, int amount) {
    if (amount <= 0) return player;
    return player.copyWith(currency: player.currency + amount);
  }

  /// Remove currency
  ///
  /// Returns null if player doesn't have enough currency
  PlayerState? removeCurrency(PlayerState player, int amount) {
    if (amount <= 0) return player;
    if (player.currency < amount) return null;
    return player.copyWith(currency: player.currency - amount);
  }

  /// Spend currency (clamped to 0)
  PlayerState spendCurrency(PlayerState player, int amount) {
    if (amount <= 0) return player;
    final newCurrency = (player.currency - amount).clamp(0, player.currency);
    return player.copyWith(currency: newCurrency);
  }

  /// Check if player can afford a purchase
  bool canAfford(PlayerState player, int amount) {
    return player.currency >= amount;
  }

  /// Check if player is dead
  bool isDead(PlayerState player) => player.hp <= 0;

  /// Add supply
  PlayerState addSupply(PlayerState player, int amount) {
    if (amount <= 0) return player;
    return player.copyWith(supply: player.supply + amount);
  }

  /// Consume supply by a specific amount (clamped to 0)
  PlayerState consumeSupply(PlayerState player, [int amount = 1]) {
    if (amount <= 0) return player;

    // If amount specified, just reduce supply (clamped)
    final newSupply = (player.supply - amount).clamp(0, player.supply);
    return player.copyWith(supply: newSupply);
  }

  /// Consume supply when advancing to next area
  ///
  /// If no supply, damages player instead
  PlayerState consumeSupplyOrDamage(PlayerState player) {
    if (player.supply > 0) {
      return player.copyWith(supply: player.supply - 1);
    }

    // No supply: lose HP instead
    return applyDamage(
      player,
      _balance.supplyDepletionHpLoss,
      ignoreArmor: true,
    );
  }

  /// Add armor
  PlayerState addArmor(PlayerState player, int amount) {
    if (amount <= 0) return player;
    final newArmor = (player.armor + amount).clamp(0, _balance.maxArmor);
    return player.copyWith(armor: newArmor);
  }

  /// Pay cost for feat (reroll)
  ///
  /// Returns null if player can't afford the cost
  PlayerState? payFeatCost(PlayerState player, FeatCostType costType) {
    switch (costType) {
      case FeatCostType.xp:
        if (player.xp < _balance.featXpCost) return null;
        return removeXp(player, _balance.featXpCost);
      case FeatCostType.hp:
        if (player.hp <= _balance.featHpCost) return null;
        return applyDamage(player, _balance.featHpCost, ignoreArmor: true);
    }
  }

  /// Check if player can afford feat cost
  bool canAffordFeat(PlayerState player, FeatCostType costType) {
    switch (costType) {
      case FeatCostType.xp:
        return player.xp >= _balance.featXpCost;
      case FeatCostType.hp:
        return player.hp > _balance.featHpCost;
    }
  }

  /// Add a debuff to player
  PlayerState addDebuff(PlayerState player, DebuffType debuff) {
    if (player.debuffs.contains(debuff)) return player;
    return player.copyWith(debuffs: {...player.debuffs, debuff});
  }

  /// Remove a debuff from player
  PlayerState removeDebuff(PlayerState player, DebuffType debuff) {
    if (!player.debuffs.contains(debuff)) return player;
    final newDebuffs = Set<DebuffType>.from(player.debuffs)..remove(debuff);
    return player.copyWith(debuffs: newDebuffs);
  }

  /// Remove all debuffs from player
  PlayerState removeAllDebuffs(PlayerState player) {
    if (player.debuffs.isEmpty) return player;
    return player.copyWith(debuffs: {});
  }

  /// Apply DOT damage (called on each dice roll if player has DOT debuff)
  PlayerState applyDotDamage(PlayerState player) {
    if (!player.hasDotDebuff) return player;
    return applyDamage(player, _balance.dotDamage, ignoreArmor: true);
  }

  /// Add a consumable to player inventory
  ///
  /// Returns null if inventory is full or already has this consumable
  PlayerState? addConsumable(PlayerState player, String consumableId) {
    if (!player.canAddConsumable(_balance.maxConsumables)) return null;
    if (player.consumables.contains(consumableId)) return null;
    return player.copyWith(
      consumables: [...player.consumables, consumableId],
    );
  }

  /// Remove a consumable from player inventory
  PlayerState removeConsumable(PlayerState player, String consumableId) {
    if (!player.consumables.contains(consumableId)) return player;
    return player.copyWith(
      consumables: player.consumables.where((c) => c != consumableId).toList(),
    );
  }

  /// Use combat skill (marks it as unavailable)
  PlayerState useCombatSkill(PlayerState player) {
    if (!player.combatSkillAvailable) return player;
    return player.copyWith(combatSkillAvailable: false);
  }

  /// Use explore skill (marks it as unavailable)
  PlayerState useExploreSkill(PlayerState player) {
    if (!player.exploreSkillAvailable) return player;
    return player.copyWith(exploreSkillAvailable: false);
  }

  /// Refresh all skills (called at rest events)
  PlayerState refreshSkills(PlayerState player) {
    return player.copyWith(
      combatSkillAvailable: true,
      exploreSkillAvailable: true,
    );
  }

  /// Get number of dice player can roll (based on level)
  int getDiceCount(PlayerState player) {
    return _balance.getDiceCount(player.level);
  }

  /// Get XP needed for next level (or 0 if at max)
  int getXpToNextLevel(PlayerState player) {
    if (player.level >= _balance.maxLevel) return 0;
    final nextThreshold = _balance.getXpThreshold(player.level + 1);
    return nextThreshold - player.xp;
  }
}
