import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/config_providers.dart';
import '../providers/game_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/player_resources_bar.dart';

/// Shop screen for buying items
class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(currentPlayerProvider);
    final themePack = ref.watch(themePackProvider).valueOrNull;

    if (player == null || themePack == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final consumables = themePack.consumables;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SHOP'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            ref.read(gameNotifierProvider.notifier).resolveCurrentEvent();
            context.pop();
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const PlayerResourcesBar(),
            const SizedBox(height: 16),
            // Shop items
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: consumables.length,
                itemBuilder: (context, index) {
                  final item = consumables[index];
                  final canAfford = player.currency >= item.buyPrice;
                  final hasRoom = player.consumables.length < 2;

                  return _ShopItemCard(
                    name: item.name,
                    description: '${item.effect.type}: ${item.effect.value}',
                    cost: item.buyPrice,
                    canAfford: canAfford,
                    hasRoom: hasRoom,
                    onBuy: canAfford && hasRoom
                        ? () {
                            ref.read(gameNotifierProvider.notifier).spendCurrency(item.buyPrice);
                            ref.read(gameNotifierProvider.notifier).addConsumable(item.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Purchased ${item.name}!'),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          }
                        : null,
                  );
                },
              ),
            ),
            // Heal option
            Container(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.favorite, color: AppTheme.healthColor),
                  title: const Text('Heal 2 HP'),
                  subtitle: const Text('Cost: 3 Gold'),
                  trailing: ElevatedButton(
                    onPressed: player.currency >= 3 && player.hp < player.maxHp
                        ? () {
                            ref.read(gameNotifierProvider.notifier).spendCurrency(3);
                            ref.read(gameNotifierProvider.notifier).healPlayer(2);
                          }
                        : null,
                    child: const Text('BUY'),
                  ),
                ),
              ),
            ),
            // Leave button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    ref.read(gameNotifierProvider.notifier).resolveCurrentEvent();
                    context.pop();
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'LEAVE SHOP',
                    style: TextStyle(
                      fontSize: 16,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopItemCard extends StatelessWidget {
  final String name;
  final String description;
  final int cost;
  final bool canAfford;
  final bool hasRoom;
  final VoidCallback? onBuy;

  const _ShopItemCard({
    required this.name,
    required this.description,
    required this.cost,
    required this.canAfford,
    required this.hasRoom,
    this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Item icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.inventory_2,
                color: AppTheme.secondaryColor,
              ),
            ),
            const SizedBox(width: 16),
            // Item info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            // Price and buy button
            Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.monetization_on,
                      color: AppTheme.currencyColor,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$cost',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: canAfford ? AppTheme.currencyColor : AppTheme.textSecondary,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: onBuy,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: Text(hasRoom ? 'BUY' : 'FULL'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
