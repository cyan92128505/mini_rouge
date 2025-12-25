import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/game_providers.dart';
import '../theme/app_theme.dart';

/// Displays player resources in a horizontal bar
class PlayerResourcesBar extends ConsumerWidget {
  const PlayerResourcesBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(currentPlayerProvider);

    if (player == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _ResourceItem(
            icon: Icons.favorite,
            value: player.hp,
            maxValue: player.maxHp,
            color: AppTheme.healthColor,
            label: 'HP',
          ),
          _ResourceItem(
            icon: Icons.shield,
            value: player.armor,
            color: AppTheme.armorColor,
            label: 'ARM',
          ),
          _ResourceItem(
            icon: Icons.star,
            value: player.xp,
            color: AppTheme.xpColor,
            label: 'XP',
            showLevel: true,
            level: player.level,
          ),
          _ResourceItem(
            icon: Icons.restaurant,
            value: player.supply,
            color: AppTheme.supplyColor,
            label: 'SUP',
          ),
          _ResourceItem(
            icon: Icons.monetization_on,
            value: player.currency,
            color: AppTheme.currencyColor,
            label: 'GOLD',
          ),
        ],
      ),
    );
  }
}

class _ResourceItem extends StatelessWidget {
  final IconData icon;
  final int value;
  final int? maxValue;
  final Color color;
  final String label;
  final bool showLevel;
  final int? level;

  const _ResourceItem({
    required this.icon,
    required this.value,
    this.maxValue,
    required this.color,
    required this.label,
    this.showLevel = false,
    this.level,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 4),
            if (maxValue != null)
              Text(
                '$value/$maxValue',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              )
            else if (showLevel && level != null)
              Text(
                '$value (Lv$level)',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              )
            else
              Text(
                '$value',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
          ],
        ),
        Text(
          label,
          style: TextStyle(
            color: AppTheme.textSecondary.withValues(alpha: 0.7),
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
