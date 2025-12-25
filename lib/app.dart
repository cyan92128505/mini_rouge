import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'presentation/providers/config_providers.dart';
import 'presentation/routes/app_router.dart';
import 'presentation/theme/app_theme.dart';

/// Main application widget
class MiniRogueApp extends ConsumerWidget {
  const MiniRogueApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch theme pack loading
    final themePackAsync = ref.watch(themePackProvider);

    return themePackAsync.when(
      data: (_) => MaterialApp.router(
        title: 'Mini Rogue',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        routerConfig: appRouter,
      ),
      loading: () => MaterialApp(
        title: 'Mini Rogue',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const _LoadingScreen(),
      ),
      error: (error, _) => MaterialApp(
        title: 'Mini Rogue',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: _ErrorScreen(error: error),
      ),
    );
  }
}

/// Loading screen while theme pack loads
class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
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
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: AppTheme.secondaryColor,
              ),
              SizedBox(height: 24),
              Text(
                'Loading...',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Error screen
class _ErrorScreen extends StatelessWidget {
  final Object error;

  const _ErrorScreen({required this.error});

  @override
  Widget build(BuildContext context) {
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
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: AppTheme.dangerColor,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Failed to load game',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
