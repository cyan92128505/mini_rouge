import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/game_providers.dart';
import '../routes/app_router.dart';
import '../theme/app_theme.dart';

/// Game over screen (victory or defeat)
class GameOverScreen extends ConsumerWidget {
  final bool isVictory;

  const GameOverScreen({
    super.key,
    required this.isVictory,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.read(gameNotifierProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isVictory
                ? [
                    AppTheme.successColor.withValues(alpha: 0.3),
                    AppTheme.backgroundDark,
                  ]
                : [
                    AppTheme.dangerColor.withValues(alpha: 0.3),
                    AppTheme.backgroundDark,
                  ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Result icon
                  Icon(
                    isVictory ? Icons.emoji_events : Icons.sentiment_very_dissatisfied,
                    size: 100,
                    color: isVictory ? AppTheme.currencyColor : AppTheme.dangerColor,
                  ),
                  const SizedBox(height: 24),
                  // Title
                  Text(
                    isVictory ? 'VICTORY!' : 'DEFEAT',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: isVictory ? AppTheme.successColor : AppTheme.dangerColor,
                          letterSpacing: 4,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isVictory
                        ? 'You conquered the dungeon!'
                        : 'Your adventure ends here...',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 48),
                  // Stats
                  if (game != null) _StatsSummary(game: game),
                  const SizedBox(height: 48),
                  // Actions
                  SizedBox(
                    width: 280,
                    child: Column(
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            ref.read(gameNotifierProvider.notifier).abandonGame();
                            context.go(AppRoutes.characterSelect);
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            minimumSize: const Size(double.infinity, 0),
                          ),
                          child: const Text(
                            'NEW GAME',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: () {
                            ref.read(gameNotifierProvider.notifier).abandonGame();
                            context.go(AppRoutes.title);
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            minimumSize: const Size(double.infinity, 0),
                          ),
                          child: const Text(
                            'MAIN MENU',
                            style: TextStyle(
                              fontSize: 16,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatsSummary extends StatelessWidget {
  final dynamic game;

  const _StatsSummary({required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            'RUN STATISTICS',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.textSecondary,
                  letterSpacing: 2,
                ),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          _StatRow(
            label: 'Floor Reached',
            value: '${game.currentFloor + 1}',
          ),
          _StatRow(
            label: 'Areas Cleared',
            value: '${game.currentArea}',
          ),
          _StatRow(
            label: 'Enemies Defeated',
            value: '${game.statistics.enemiesDefeated}',
          ),
          _StatRow(
            label: 'Gold Earned',
            value: '${game.statistics.totalCurrencyGained}',
          ),
          _StatRow(
            label: 'Damage Dealt',
            value: '${game.statistics.totalDamageDealt}',
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.secondaryColor,
                ),
          ),
        ],
      ),
    );
  }
}
