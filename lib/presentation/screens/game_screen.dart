import 'package:app/data/models/state/area_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/enums/event_type.dart';
import '../../data/models/enums/game_status.dart';
import '../../data/models/state/node_state.dart';
import '../providers/game_providers.dart';
import '../routes/app_router.dart';
import '../theme/app_theme.dart';
import '../widgets/event_dialog.dart';
import '../widgets/pause_menu.dart';
import '../widgets/player_resources_bar.dart';

/// Main game screen with 3x3 dungeon grid
class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameNotifierProvider);
    final isGameOver = ref.watch(isGameOverProvider);
    final gameStatus = ref.watch(gameStatusProvider);

    // Handle game over
    if (isGameOver) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final isVictory = gameStatus == GameStatus.victory;
        context.go(AppRoutes.gameOver, extra: {'isVictory': isVictory});
      });
    }

    if (game == null) {
      return const Scaffold(body: Center(child: Text('No active game')));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Floor ${game.currentFloor + 1} - Area ${game.currentArea + 1}',
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _showPauseMenu(context, ref),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.backpack),
            onPressed: () => _showInventory(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Player resources
            const PlayerResourcesBar(),
            const SizedBox(height: 16),
            // Dungeon grid
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _DungeonGrid(
                  area: game.areaState,
                  currentNode: game.currentNode,
                  onNodeTap: (nodeIndex) =>
                      _handleNodeTap(context, ref, nodeIndex),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Action area
            _ActionBar(
              onLeaveArea: game.currentNode == 8
                  ? () => _handleLeaveArea(context, ref)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  void _handleNodeTap(BuildContext context, WidgetRef ref, int nodeIndex) {
    final availableMoves = ref.read(availableMovesProvider);
    if (!availableMoves.contains(nodeIndex)) return;

    final gameNotifier = ref.read(gameNotifierProvider.notifier);
    gameNotifier.moveToNode(nodeIndex);

    // Position 8 is the exit - no event to handle
    if (nodeIndex == 8) return;

    // Check if we need to show event
    final game = ref.read(gameNotifierProvider);
    if (game != null && !game.areaState.nodes[nodeIndex].isResolved) {
      final node = game.areaState.nodes[nodeIndex];
      _handleEvent(context, ref, node);
    }
  }

  void _handleEvent(BuildContext context, WidgetRef ref, NodeState node) {
    if (node.eventType == EventType.combat ||
        node.eventType == EventType.boss) {
      // Go to combat screen
      context.push(AppRoutes.combat);
    } else if (node.eventType == EventType.shop) {
      // Go to shop screen
      context.push(AppRoutes.shop);
    } else {
      // Show event dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) =>
            EventDialog(eventType: node.eventType, eventId: node.eventId),
      );
    }
  }

  void _handleLeaveArea(BuildContext context, WidgetRef ref) {
    final gameNotifier = ref.read(gameNotifierProvider.notifier);
    gameNotifier.leaveArea();
  }

  void _showPauseMenu(BuildContext context, WidgetRef ref) {
    showPauseMenu(context);
  }

  void _showInventory(BuildContext context, WidgetRef ref) {
    final game = ref.read(gameNotifierProvider);
    if (game == null) return;

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('INVENTORY', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            if (game.playerState.consumables.isEmpty)
              const Text('No items')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: game.playerState.consumables.map((id) {
                  return Chip(
                    label: Text(id),
                    backgroundColor: AppTheme.cardDark,
                  );
                }).toList(),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _DungeonGrid extends StatelessWidget {
  final AreaState area;
  final int currentNode;
  final void Function(int) onNodeTap;

  const _DungeonGrid({
    required this.area,
    required this.currentNode,
    required this.onNodeTap,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.cardDark.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.primaryColor.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Consumer(
          builder: (context, ref, _) {
            final availableMoves = ref.watch(availableMovesProvider);

            return GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: 9,
              itemBuilder: (context, index) {
                final isCurrent = index == currentNode;
                final isAvailable = availableMoves.contains(index);

                // Position 8 is the exit (not in nodes array)
                if (index == 8) {
                  return _ExitTile(
                    isCurrent: isCurrent,
                    isAvailable: isAvailable,
                    onTap: () => onNodeTap(index),
                  );
                }

                final node = area.nodes[index];
                return _NodeTile(
                  node: node,
                  index: index,
                  isCurrent: isCurrent,
                  isAvailable: isAvailable,
                  onTap: () => onNodeTap(index),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _NodeTile extends StatelessWidget {
  final NodeState node;
  final int index;
  final bool isCurrent;
  final bool isAvailable;
  final VoidCallback onTap;

  const _NodeTile({
    required this.node,
    required this.index,
    required this.isCurrent,
    required this.isAvailable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color borderColor;

    if (isCurrent) {
      bgColor = AppTheme.primaryColor;
      borderColor = AppTheme.secondaryColor;
    } else if (node.isResolved) {
      bgColor = AppTheme.backgroundDark;
      borderColor = AppTheme.textSecondary.withValues(alpha: 0.3);
    } else if (node.isRevealed) {
      bgColor = AppTheme.cardDark;
      borderColor = _getEventColor(node.eventType);
    } else {
      bgColor = AppTheme.surfaceDark;
      borderColor = AppTheme.textSecondary.withValues(alpha: 0.2);
    }

    return GestureDetector(
      onTap: isAvailable ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: isCurrent ? 3 : 2),
          boxShadow: isAvailable
              ? [
                  BoxShadow(
                    color: AppTheme.successColor.withValues(alpha: 0.4),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Center(child: _getNodeContent(context)),
      ),
    );
  }

  Widget _getNodeContent(BuildContext context) {
    if (isCurrent) {
      return const Icon(
        Icons.person_pin,
        color: AppTheme.textPrimary,
        size: 32,
      );
    }

    if (!node.isRevealed) {
      return const Icon(
        Icons.help_outline,
        color: AppTheme.textSecondary,
        size: 28,
      );
    }

    if (node.isResolved) {
      return Icon(
        Icons.check_circle_outline,
        color: AppTheme.textSecondary.withValues(alpha: 0.5),
        size: 28,
      );
    }

    // Show event icon
    return Icon(
      _getEventIcon(node.eventType),
      color: _getEventColor(node.eventType),
      size: 28,
    );
  }

  IconData _getEventIcon(EventType type) {
    switch (type) {
      case EventType.combat:
        return Icons.sports_martial_arts;
      case EventType.boss:
        return Icons.whatshot;
      case EventType.shop:
        return Icons.store;
      case EventType.rest:
        return Icons.local_fire_department;
      case EventType.checkReward:
        return Icons.casino;
      case EventType.checkRisk:
        return Icons.warning;
      case EventType.random:
        return Icons.shuffle;
      case EventType.convert:
        return Icons.swap_horiz;
      case EventType.treasure:
        return Icons.diamond;
      case EventType.empty:
        return Icons.crop_square;
    }
  }

  Color _getEventColor(EventType type) {
    switch (type) {
      case EventType.combat:
        return AppTheme.dangerColor;
      case EventType.boss:
        return AppTheme.dangerColor;
      case EventType.shop:
        return AppTheme.currencyColor;
      case EventType.rest:
        return AppTheme.healthColor;
      case EventType.checkReward:
        return AppTheme.successColor;
      case EventType.checkRisk:
        return AppTheme.warningColor;
      case EventType.random:
        return AppTheme.armorColor;
      case EventType.convert:
        return AppTheme.xpColor;
      case EventType.treasure:
        return AppTheme.currencyColor;
      case EventType.empty:
        return AppTheme.textSecondary;
    }
  }
}

class _ExitTile extends StatelessWidget {
  final bool isCurrent;
  final bool isAvailable;
  final VoidCallback onTap;

  const _ExitTile({
    required this.isCurrent,
    required this.isAvailable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color borderColor;

    if (isCurrent) {
      bgColor = AppTheme.successColor;
      borderColor = AppTheme.secondaryColor;
    } else if (isAvailable) {
      bgColor = AppTheme.successColor.withValues(alpha: 0.3);
      borderColor = AppTheme.successColor;
    } else {
      bgColor = AppTheme.surfaceDark;
      borderColor = AppTheme.textSecondary.withValues(alpha: 0.3);
    }

    return GestureDetector(
      onTap: isAvailable ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: isCurrent ? 3 : 2),
          boxShadow: isAvailable
              ? [
                  BoxShadow(
                    color: AppTheme.successColor.withValues(alpha: 0.4),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Icon(
            Icons.exit_to_app,
            color: isCurrent || isAvailable
                ? AppTheme.textPrimary
                : AppTheme.textSecondary,
            size: 32,
          ),
        ),
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  final VoidCallback? onLeaveArea;

  const _ActionBar({this.onLeaveArea});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onLeaveArea,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: onLeaveArea != null ? AppTheme.successColor : null,
          ),
          child: Text(
            onLeaveArea != null ? 'LEAVE AREA' : 'EXPLORE DUNGEON',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    );
  }
}
