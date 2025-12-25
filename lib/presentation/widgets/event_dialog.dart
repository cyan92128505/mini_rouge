import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/enums/event_type.dart';
import '../providers/config_providers.dart';
import '../providers/game_providers.dart';
import '../theme/app_theme.dart';

/// Dialog for handling non-combat events
class EventDialog extends ConsumerStatefulWidget {
  final EventType eventType;
  final String? eventId;

  const EventDialog({
    super.key,
    required this.eventType,
    this.eventId,
  });

  @override
  ConsumerState<EventDialog> createState() => _EventDialogState();
}

class _EventDialogState extends ConsumerState<EventDialog> {
  bool _isResolved = false;
  String? _resultMessage;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            _getEventIcon(),
            color: _getEventColor(),
          ),
          const SizedBox(width: 12),
          Text(_getEventTitle()),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _getEventDescription(),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (_resultMessage != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.backgroundDark,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _resultMessage!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.successColor,
                    ),
              ),
            ),
          ],
        ],
      ),
      actions: _isResolved
          ? [
              TextButton(
                onPressed: () {
                  ref.read(gameNotifierProvider.notifier).resolveCurrentEvent();
                  Navigator.pop(context);
                },
                child: const Text('CONTINUE'),
              ),
            ]
          : _getEventActions(),
    );
  }

  List<Widget> _getEventActions() {
    switch (widget.eventType) {
      case EventType.rest:
        return [
          TextButton(
            onPressed: () => _resolveRest(heal: true),
            child: const Text('REST (+HP)'),
          ),
          TextButton(
            onPressed: () => _resolveRest(heal: false),
            child: const Text('SEARCH (+GOLD)'),
          ),
        ];

      case EventType.checkReward:
        return [
          TextButton(
            onPressed: () => _resolveCheck(attempt: true),
            child: const Text('ATTEMPT CHECK'),
          ),
          TextButton(
            onPressed: () => _resolveCheck(attempt: false),
            child: const Text('SKIP'),
          ),
        ];

      case EventType.checkRisk:
        return [
          TextButton(
            onPressed: () => _resolveCheck(attempt: true),
            child: const Text('ATTEMPT CHECK'),
          ),
          TextButton(
            onPressed: () => _resolveCheck(attempt: false),
            child: const Text('SKIP'),
          ),
        ];

      case EventType.convert:
        return [
          TextButton(
            onPressed: () => _resolveConvert(accept: true),
            child: const Text('CONVERT'),
          ),
          TextButton(
            onPressed: () => _resolveConvert(accept: false),
            child: const Text('DECLINE'),
          ),
        ];

      case EventType.random:
        return [
          TextButton(
            onPressed: _resolveRandom,
            child: const Text('ROLL DICE'),
          ),
        ];

      case EventType.treasure:
        return [
          TextButton(
            onPressed: _resolveTreasure,
            child: const Text('COLLECT'),
          ),
        ];

      default:
        return [
          TextButton(
            onPressed: () {
              ref.read(gameNotifierProvider.notifier).resolveCurrentEvent();
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ];
    }
  }

  void _resolveRest({required bool heal}) {
    final balance = ref.read(gameBalanceProvider);
    final gameNotifier = ref.read(gameNotifierProvider.notifier);

    if (heal) {
      gameNotifier.healPlayer(balance.restHealAmount);
      setState(() {
        _resultMessage = 'Healed ${balance.restHealAmount} HP';
        _isResolved = true;
      });
    } else {
      gameNotifier.addCurrency(balance.restSearchGold);
      setState(() {
        _resultMessage = 'Found ${balance.restSearchGold} gold';
        _isResolved = true;
      });
    }
  }

  void _resolveCheck({required bool attempt}) {
    if (!attempt) {
      setState(() {
        _resultMessage = 'Skipped the check';
        _isResolved = true;
      });
      return;
    }

    // Roll dice for check
    final manager = ref.read(gameManagerProvider);
    final player = ref.read(currentPlayerProvider);
    if (player == null) return;

    final diceCount = player.level;
    final roll = manager.diceService.rollCharacterDice(count: diceCount);
    final total = roll.fold<int>(0, (sum, r) => sum + r.effectiveValue);

    // Simple check: need 5+ total for success
    final success = total >= 5;

    if (widget.eventType == EventType.checkReward) {
      if (success) {
        final balance = ref.read(gameBalanceProvider);
        ref.read(gameNotifierProvider.notifier).addCurrency(balance.checkRewardGold);
        setState(() {
          _resultMessage = 'Success! Rolled $total. Found ${balance.checkRewardGold} gold!';
          _isResolved = true;
        });
      } else {
        setState(() {
          _resultMessage = 'Failed. Rolled $total. Nothing found.';
          _isResolved = true;
        });
      }
    } else {
      // Check Risk
      if (success) {
        setState(() {
          _resultMessage = 'Success! Rolled $total. Avoided the trap!';
          _isResolved = true;
        });
      } else {
        final balance = ref.read(gameBalanceProvider);
        ref.read(gameNotifierProvider.notifier).damagePlayer(balance.checkRiskDamage);
        setState(() {
          _resultMessage = 'Failed! Rolled $total. Took ${balance.checkRiskDamage} damage!';
          _isResolved = true;
        });
      }
    }
  }

  void _resolveConvert({required bool accept}) {
    if (!accept) {
      setState(() {
        _resultMessage = 'Declined the offering';
        _isResolved = true;
      });
      return;
    }

    // Simple conversion: pay gold for HP
    final balance = ref.read(gameBalanceProvider);
    final gameNotifier = ref.read(gameNotifierProvider.notifier);
    final player = ref.read(currentPlayerProvider);

    if (player != null && player.currency >= balance.convertCost) {
      gameNotifier.spendCurrency(balance.convertCost);
      gameNotifier.healPlayer(balance.convertHeal);
      setState(() {
        _resultMessage = 'Paid ${balance.convertCost} gold, healed ${balance.convertHeal} HP';
        _isResolved = true;
      });
    } else {
      setState(() {
        _resultMessage = 'Not enough gold!';
        _isResolved = true;
      });
    }
  }

  void _resolveRandom() {
    final manager = ref.read(gameManagerProvider);
    final roll = manager.diceService.rollEventDie();

    String result;
    if (roll.faceValue >= 5) {
      final balance = ref.read(gameBalanceProvider);
      ref.read(gameNotifierProvider.notifier).addCurrency(balance.randomEventGold);
      result = 'Rolled ${roll.faceValue}! Found ${balance.randomEventGold} gold!';
    } else if (roll.faceValue <= 2) {
      ref.read(gameNotifierProvider.notifier).damagePlayer(2);
      result = 'Rolled ${roll.faceValue}! Took 2 damage!';
    } else {
      result = 'Rolled ${roll.faceValue}. Nothing happens.';
    }

    setState(() {
      _resultMessage = result;
      _isResolved = true;
    });
  }

  void _resolveTreasure() {
    final balance = ref.read(gameBalanceProvider);
    ref.read(gameNotifierProvider.notifier).addCurrency(balance.treasureGold);
    setState(() {
      _resultMessage = 'Found ${balance.treasureGold} gold!';
      _isResolved = true;
    });
  }

  IconData _getEventIcon() {
    switch (widget.eventType) {
      case EventType.rest:
        return Icons.local_fire_department;
      case EventType.checkReward:
        return Icons.casino;
      case EventType.checkRisk:
        return Icons.warning;
      case EventType.convert:
        return Icons.swap_horiz;
      case EventType.random:
        return Icons.shuffle;
      case EventType.treasure:
        return Icons.diamond;
      default:
        return Icons.help;
    }
  }

  Color _getEventColor() {
    switch (widget.eventType) {
      case EventType.rest:
        return AppTheme.healthColor;
      case EventType.checkReward:
        return AppTheme.successColor;
      case EventType.checkRisk:
        return AppTheme.warningColor;
      case EventType.convert:
        return AppTheme.xpColor;
      case EventType.random:
        return AppTheme.armorColor;
      case EventType.treasure:
        return AppTheme.currencyColor;
      default:
        return AppTheme.textSecondary;
    }
  }

  String _getEventTitle() {
    switch (widget.eventType) {
      case EventType.rest:
        return 'Campfire';
      case EventType.checkReward:
        return 'Opportunity';
      case EventType.checkRisk:
        return 'Danger!';
      case EventType.convert:
        return 'Shrine';
      case EventType.random:
        return 'Mystery';
      case EventType.treasure:
        return 'Treasure!';
      default:
        return 'Event';
    }
  }

  String _getEventDescription() {
    switch (widget.eventType) {
      case EventType.rest:
        return 'A warm campfire. You can rest to recover health, or search the area for gold.';
      case EventType.checkReward:
        return 'A promising opportunity! Attempt a skill check to gain a reward.';
      case EventType.checkRisk:
        return 'A dangerous trap! Attempt a skill check to avoid damage.';
      case EventType.convert:
        return 'An ancient shrine offers a trade: gold for healing.';
      case EventType.random:
        return 'Something mysterious... Roll the dice to see what happens.';
      case EventType.treasure:
        return 'You found a treasure chest!';
      default:
        return 'An event occurs.';
    }
  }
}
