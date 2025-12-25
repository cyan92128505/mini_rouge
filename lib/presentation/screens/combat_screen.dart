import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/enums/combat_phase.dart';
import '../../data/models/enums/feat_cost_type.dart';
import '../../data/models/state/dice_result.dart';
import '../providers/combat_providers.dart';
import '../providers/config_providers.dart';
import '../providers/game_providers.dart';
import '../routes/app_router.dart';
import '../theme/app_theme.dart';
import '../widgets/player_resources_bar.dart';

/// Combat screen with dice rolling
class CombatScreen extends ConsumerStatefulWidget {
  const CombatScreen({super.key});

  @override
  ConsumerState<CombatScreen> createState() => _CombatScreenState();
}

class _CombatScreenState extends ConsumerState<CombatScreen> {
  @override
  void initState() {
    super.initState();
    // Start combat with current event's enemy
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final event = ref.read(currentEventProvider);
      if (event != null) {
        ref.read(combatNotifierProvider.notifier).startCombat(event.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final combat = ref.watch(combatNotifierProvider);
    final isEnemyDefeated = ref.watch(isEnemyDefeatedProvider);
    final isGameOver = ref.watch(isGameOverProvider);

    // Handle game over
    if (isGameOver) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go(AppRoutes.gameOver, extra: {'isVictory': false});
      });
    }

    // Handle victory
    if (isEnemyDefeated && combat != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(combatNotifierProvider.notifier).endCombat();
        context.pop();
      });
    }

    if (combat == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('COMBAT - Round ${combat.currentRound}'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const PlayerResourcesBar(),
            const SizedBox(height: 16),
            // Enemy display
            _EnemyDisplay(
              enemyId: combat.enemyId,
              hp: combat.enemyHp,
              maxHp: combat.enemyMaxHp,
            ),
            const Spacer(),
            // Dice tray
            _DiceTray(
              diceResults: combat.lastRoll,
              phase: combat.phase,
              totalDamage: combat.lastRollDamage + combat.criticalBonusDamage,
            ),
            const SizedBox(height: 16),
            // Action buttons
            _CombatActions(
              phase: combat.phase,
              onRoll: () => ref.read(combatNotifierProvider.notifier).rollDice(),
              onAttack: () => ref.read(combatNotifierProvider.notifier).executeAttack(),
              onNextRound: () => ref.read(combatNotifierProvider.notifier).nextRound(),
              onEnemyAttack: () => ref.read(combatNotifierProvider.notifier).executeEnemyAttack(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _EnemyDisplay extends ConsumerWidget {
  final String enemyId;
  final int hp;
  final int maxHp;

  const _EnemyDisplay({
    required this.enemyId,
    required this.hp,
    required this.maxHp,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.dangerColor.withValues(alpha: 0.5),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          // Enemy icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.dangerColor.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.pest_control,
              size: 48,
              color: AppTheme.dangerColor,
            ),
          ),
          const SizedBox(height: 12),
          // Enemy name
          Text(
            enemyId.toUpperCase(),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.dangerColor,
                ),
          ),
          const SizedBox(height: 12),
          // HP bar
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.favorite, color: AppTheme.dangerColor, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    '$hp / $maxHp',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.dangerColor,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: maxHp > 0 ? hp / maxHp : 0,
                  backgroundColor: AppTheme.backgroundDark,
                  color: AppTheme.dangerColor,
                  minHeight: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DiceTray extends ConsumerWidget {
  final List<DiceResult>? diceResults;
  final CombatPhase phase;
  final int totalDamage;

  const _DiceTray({
    this.diceResults,
    required this.phase,
    required this.totalDamage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            'DICE TRAY',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.textSecondary,
                  letterSpacing: 2,
                ),
          ),
          const SizedBox(height: 16),
          if (diceResults == null || diceResults!.isEmpty)
            Container(
              height: 80,
              alignment: Alignment.center,
              child: Text(
                phase == CombatPhase.playerRoll
                    ? 'Tap ROLL to attack!'
                    : 'Waiting...',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
            )
          else
            Column(
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: diceResults!.asMap().entries.map((entry) {
                    final index = entry.key;
                    final die = entry.value;
                    return _DieWidget(
                      result: die,
                      onTap: phase == CombatPhase.playerAction && !die.wasRerolled
                          ? () => _showRerollOptions(context, ref, index)
                          : null,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'DAMAGE: $totalDamage',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _showRerollOptions(BuildContext context, WidgetRef ref, int dieIndex) {
    final canAffordXp = ref.read(canAffordXpRerollProvider);
    final canAffordHp = ref.read(canAffordHpRerollProvider);
    final balance = ref.read(gameBalanceProvider);

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'REROLL DIE',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Icon(
                Icons.star,
                color: canAffordXp ? AppTheme.xpColor : AppTheme.textSecondary,
              ),
              title: Text('Pay ${balance.featXpCost} XP'),
              enabled: canAffordXp,
              onTap: canAffordXp
                  ? () {
                      ref.read(combatNotifierProvider.notifier).rerollDie(dieIndex, FeatCostType.xp);
                      Navigator.pop(context);
                    }
                  : null,
            ),
            ListTile(
              leading: Icon(
                Icons.favorite,
                color: canAffordHp ? AppTheme.healthColor : AppTheme.textSecondary,
              ),
              title: Text('Pay ${balance.featHpCost} HP'),
              enabled: canAffordHp,
              onTap: canAffordHp
                  ? () {
                      ref.read(combatNotifierProvider.notifier).rerollDie(dieIndex, FeatCostType.hp);
                      Navigator.pop(context);
                    }
                  : null,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DieWidget extends StatelessWidget {
  final DiceResult result;
  final VoidCallback? onTap;

  const _DieWidget({
    required this.result,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color dieColor;
    Color textColor;

    if (result.isMiss) {
      dieColor = AppTheme.dangerColor;
      textColor = Colors.white;
    } else if (result.isCritical) {
      dieColor = AppTheme.currencyColor;
      textColor = Colors.black;
    } else if (result.isSuccess) {
      dieColor = AppTheme.successColor;
      textColor = Colors.white;
    } else {
      dieColor = AppTheme.cardDark;
      textColor = AppTheme.textPrimary;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: dieColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: result.wasRerolled
                ? AppTheme.textSecondary
                : (onTap != null ? AppTheme.secondaryColor : Colors.transparent),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: dieColor.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            result.isMiss ? 'X' : result.faceValue.toString(),
            style: TextStyle(
              color: textColor,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class _CombatActions extends StatelessWidget {
  final CombatPhase phase;
  final VoidCallback onRoll;
  final VoidCallback onAttack;
  final VoidCallback onNextRound;
  final VoidCallback onEnemyAttack;

  const _CombatActions({
    required this.phase,
    required this.onRoll,
    required this.onAttack,
    required this.onNextRound,
    required this.onEnemyAttack,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        child: _buildActionButton(context),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context) {
    switch (phase) {
      case CombatPhase.playerRoll:
        return ElevatedButton(
          onPressed: onRoll,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: AppTheme.primaryColor,
          ),
          child: const Text(
            'ROLL DICE',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        );

      case CombatPhase.playerAction:
        return ElevatedButton(
          onPressed: onAttack,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: AppTheme.dangerColor,
          ),
          child: const Text(
            'ATTACK!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        );

      case CombatPhase.enemyAttack:
        return ElevatedButton(
          onPressed: onEnemyAttack,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: AppTheme.warningColor,
          ),
          child: const Text(
            'ENEMY ATTACKS',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        );

      case CombatPhase.resolution:
        return ElevatedButton(
          onPressed: onNextRound,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: const Text(
            'NEXT ROUND',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        );
    }
  }
}
