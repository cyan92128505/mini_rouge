import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/game_providers.dart';
import '../routes/app_router.dart';
import '../theme/app_theme.dart';

/// Title screen - main menu
class TitleScreen extends ConsumerWidget {
  const TitleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasActiveSave = ref.watch(isGameInProgressProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.backgroundDark,
              AppTheme.surfaceDark,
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
                  const Spacer(),
                  // Title
                  Text(
                    'MINI ROGUE',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 4,
                          color: AppTheme.secondaryColor,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'A Roguelike Card Game',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.textSecondary,
                          letterSpacing: 2,
                        ),
                  ),
                  const Spacer(),
                  // Menu buttons
                  SizedBox(
                    width: 280,
                    child: Column(
                      children: [
                        _MenuButton(
                          label: 'NEW GAME',
                          onPressed: () => context.go(AppRoutes.characterSelect),
                          isPrimary: true,
                        ),
                        const SizedBox(height: 16),
                        if (hasActiveSave) ...[
                          _MenuButton(
                            label: 'CONTINUE',
                            onPressed: () => context.go(AppRoutes.game),
                          ),
                          const SizedBox(height: 16),
                        ],
                        _MenuButton(
                          label: 'RECORDS',
                          onPressed: () => context.go(AppRoutes.records),
                        ),
                        const SizedBox(height: 16),
                        _MenuButton(
                          label: 'SETTINGS',
                          onPressed: () => context.go(AppRoutes.settings),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Version
                  Text(
                    'v1.0.0',
                    style: Theme.of(context).textTheme.bodySmall,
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

class _MenuButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;

  const _MenuButton({
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isPrimary) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}
