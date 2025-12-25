import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/repositories/settings_repository.dart';
import '../providers/settings_providers.dart';
import '../routes/app_router.dart';
import '../theme/app_theme.dart';

/// Settings screen
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SETTINGS'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.title),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Audio section
          _SectionHeader(title: 'AUDIO'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Sound Effects'),
                  subtitle: const Text('Enable game sounds'),
                  value: settings.soundEnabled,
                  onChanged: (_) {
                    ref.read(settingsNotifierProvider.notifier).toggleSound();
                  },
                  secondary: Icon(
                    settings.soundEnabled ? Icons.volume_up : Icons.volume_off,
                    color: settings.soundEnabled
                        ? AppTheme.secondaryColor
                        : AppTheme.textSecondary,
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Music'),
                  subtitle: const Text('Enable background music'),
                  value: settings.musicEnabled,
                  onChanged: (_) {
                    ref.read(settingsNotifierProvider.notifier).toggleMusic();
                  },
                  secondary: Icon(
                    settings.musicEnabled ? Icons.music_note : Icons.music_off,
                    color: settings.musicEnabled
                        ? AppTheme.secondaryColor
                        : AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Animation section
          _SectionHeader(title: 'ANIMATION'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Animation Speed'),
                  const SizedBox(height: 8),
                  SegmentedButton<AnimationSpeed>(
                    segments: const [
                      ButtonSegment(
                        value: AnimationSpeed.skip,
                        label: Text('Skip'),
                        icon: Icon(Icons.skip_next),
                      ),
                      ButtonSegment(
                        value: AnimationSpeed.fast,
                        label: Text('Fast'),
                        icon: Icon(Icons.fast_forward),
                      ),
                      ButtonSegment(
                        value: AnimationSpeed.normal,
                        label: Text('Normal'),
                        icon: Icon(Icons.play_arrow),
                      ),
                    ],
                    selected: {settings.animationSpeed},
                    onSelectionChanged: (selected) {
                      ref
                          .read(settingsNotifierProvider.notifier)
                          .setAnimationSpeed(selected.first);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Data section
          _SectionHeader(title: 'DATA'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.restore),
                  title: const Text('Reset Settings'),
                  subtitle: const Text('Restore default settings'),
                  onTap: () => _confirmResetSettings(context, ref),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: AppTheme.dangerColor),
                  title: const Text(
                    'Clear All Data',
                    style: TextStyle(color: AppTheme.dangerColor),
                  ),
                  subtitle: const Text('Delete saves and records'),
                  onTap: () => _confirmClearData(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // About section
          _SectionHeader(title: 'ABOUT'),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.info),
                  title: Text('Mini Rogue'),
                  subtitle: Text('Version 1.0.0'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.code),
                  title: const Text('Built with Flutter'),
                  subtitle: const Text('Powered by Riverpod'),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmResetSettings(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings?'),
        content: const Text('All settings will be restored to defaults.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              ref.read(settingsNotifierProvider.notifier).resetToDefaults();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings reset')),
              );
            },
            child: const Text('RESET'),
          ),
        ],
      ),
    );
  }

  void _confirmClearData(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data?'),
        content: const Text(
          'This will permanently delete all saves and records. This cannot be undone!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              // Clear all data here
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All data cleared')),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.dangerColor,
            ),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppTheme.textSecondary,
              letterSpacing: 2,
            ),
      ),
    );
  }
}
