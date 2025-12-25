import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/enums/game_result.dart';
import '../providers/repository_providers.dart';
import '../routes/app_router.dart';
import '../theme/app_theme.dart';

/// Records and statistics screen
class RecordsScreen extends ConsumerWidget {
  const RecordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordsRepo = ref.watch(recordsRepositoryProvider);
    final stats = recordsRepo.getStatistics();
    final records = recordsRepo.getRecentRecords(10);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('RECORDS'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go(AppRoutes.title),
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'STATISTICS'),
              Tab(text: 'HISTORY'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Statistics tab
            _StatisticsTab(stats: stats),
            // History tab
            _HistoryTab(records: records),
          ],
        ),
      ),
    );
  }
}

class _StatisticsTab extends StatelessWidget {
  final dynamic stats;

  const _StatisticsTab({required this.stats});

  @override
  Widget build(BuildContext context) {
    final winRate = stats.totalGames > 0
        ? (stats.totalWins / stats.totalGames * 100).toStringAsFixed(1)
        : '0.0';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overview card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'OVERVIEW',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.textSecondary,
                          letterSpacing: 2,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatColumn(
                        label: 'Games',
                        value: '${stats.totalGames}',
                      ),
                      _StatColumn(
                        label: 'Wins',
                        value: '${stats.totalWins}',
                        color: AppTheme.successColor,
                      ),
                      _StatColumn(
                        label: 'Win Rate',
                        value: '$winRate%',
                        color: AppTheme.xpColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Totals card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'ALL TIME TOTALS',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.textSecondary,
                          letterSpacing: 2,
                        ),
                  ),
                  const SizedBox(height: 16),
                  _StatRow(
                    icon: Icons.pest_control,
                    label: 'Enemies Defeated',
                    value: '${stats.totalEnemiesDefeated}',
                    color: AppTheme.dangerColor,
                  ),
                  _StatRow(
                    icon: Icons.star,
                    label: 'XP Earned',
                    value: '${stats.totalXpEarned}',
                    color: AppTheme.xpColor,
                  ),
                  _StatRow(
                    icon: Icons.monetization_on,
                    label: 'Gold Collected',
                    value: '${stats.totalCurrencyEarned}',
                    color: AppTheme.currencyColor,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Records card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'BEST RECORDS',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.textSecondary,
                          letterSpacing: 2,
                        ),
                  ),
                  const SizedBox(height: 16),
                  _StatRow(
                    icon: Icons.emoji_events,
                    label: 'Most Enemies in Run',
                    value: '${stats.mostEnemiesDefeated}',
                    color: AppTheme.currencyColor,
                  ),
                  if (stats.fastestWin != null)
                    _StatRow(
                      icon: Icons.timer,
                      label: 'Fastest Victory',
                      value: _formatDuration(stats.fastestWin),
                      color: AppTheme.successColor,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes}m ${seconds}s';
  }
}

class _HistoryTab extends StatelessWidget {
  final List<dynamic> records;

  const _HistoryTab({required this.records});

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: AppTheme.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No games played yet',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: records.length,
      itemBuilder: (context, index) {
        final record = records[index];
        return _RecordCard(record: record);
      },
    );
  }
}

class _RecordCard extends StatelessWidget {
  final dynamic record;

  const _RecordCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final isVictory = record.result == GameResult.victory;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          isVictory ? Icons.emoji_events : Icons.close,
          color: isVictory ? AppTheme.currencyColor : AppTheme.dangerColor,
          size: 32,
        ),
        title: Text(
          record.characterId,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(
          'Floor ${record.floorReached + 1} - ${record.enemiesDefeated} enemies',
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              isVictory ? 'Victory' : 'Defeat',
              style: TextStyle(
                color: isVictory ? AppTheme.successColor : AppTheme.dangerColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              _formatDate(record.timestamp),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _StatColumn({
    required this.label,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: color ?? AppTheme.textPrimary,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
