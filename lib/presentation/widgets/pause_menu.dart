import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/game_providers.dart';
import '../providers/settings_providers.dart';
import '../routes/app_router.dart';
import '../theme/app_theme.dart';

/// Enhanced pause menu with settings access
class PauseMenu extends ConsumerWidget {
  const PauseMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsNotifierProvider);

    return Dialog(
      backgroundColor: AppTheme.surfaceDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: AppTheme.primaryColor.withValues(alpha: 0.5),
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            Text(
              'PAUSED',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.secondaryColor,
                    letterSpacing: 4,
                  ),
            ),
            const SizedBox(height: 24),
            // Quick settings
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.backgroundDark,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _QuickSettingRow(
                    icon: settings.soundEnabled
                        ? Icons.volume_up
                        : Icons.volume_off,
                    label: 'Sound',
                    value: settings.soundEnabled,
                    onChanged: (_) {
                      ref.read(settingsNotifierProvider.notifier).toggleSound();
                    },
                  ),
                  const SizedBox(height: 8),
                  _QuickSettingRow(
                    icon:
                        settings.musicEnabled ? Icons.music_note : Icons.music_off,
                    label: 'Music',
                    value: settings.musicEnabled,
                    onChanged: (_) {
                      ref.read(settingsNotifierProvider.notifier).toggleMusic();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Menu options
            _MenuButton(
              icon: Icons.play_arrow,
              label: 'Resume',
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 12),
            _MenuButton(
              icon: Icons.save,
              label: 'Save & Quit',
              onTap: () async {
                await ref.read(gameNotifierProvider.notifier).saveGame();
                if (context.mounted) {
                  Navigator.pop(context);
                  context.go(AppRoutes.title);
                }
              },
            ),
            const SizedBox(height: 12),
            _MenuButton(
              icon: Icons.settings,
              label: 'Settings',
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.settings);
              },
            ),
            const SizedBox(height: 12),
            _MenuButton(
              icon: Icons.flag,
              label: 'Abandon Run',
              isDestructive: true,
              onTap: () {
                Navigator.pop(context);
                _confirmAbandon(context, ref);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmAbandon(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        title: const Text('Abandon Run?'),
        content: const Text(
          'Your progress will be lost forever. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              ref.read(gameNotifierProvider.notifier).abandonGame();
              Navigator.pop(context);
              context.go(AppRoutes.title);
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.dangerColor,
            ),
            child: const Text('ABANDON'),
          ),
        ],
      ),
    );
  }
}

class _QuickSettingRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _QuickSettingRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: value ? AppTheme.secondaryColor : AppTheme.textSecondary,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppTheme.secondaryColor,
        ),
      ],
    );
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _MenuButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppTheme.dangerColor : AppTheme.textPrimary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(
              color: isDestructive
                  ? AppTheme.dangerColor.withValues(alpha: 0.5)
                  : AppTheme.textSecondary.withValues(alpha: 0.3),
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: color.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Show pause menu dialog
void showPauseMenu(BuildContext context) {
  showDialog(
    context: context,
    barrierColor: Colors.black54,
    builder: (context) => const PauseMenu(),
  );
}
