import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/character_select_screen.dart';
import '../screens/combat_screen.dart';
import '../screens/game_over_screen.dart';
import '../screens/game_screen.dart';
import '../screens/records_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/shop_screen.dart';
import '../screens/title_screen.dart';

/// App route paths
class AppRoutes {
  static const String title = '/';
  static const String characterSelect = '/character-select';
  static const String game = '/game';
  static const String combat = '/combat';
  static const String shop = '/shop';
  static const String gameOver = '/game-over';
  static const String records = '/records';
  static const String settings = '/settings';
}

/// App router configuration
final appRouter = GoRouter(
  initialLocation: AppRoutes.title,
  routes: [
    GoRoute(
      path: AppRoutes.title,
      builder: (context, state) => const TitleScreen(),
    ),
    GoRoute(
      path: AppRoutes.characterSelect,
      builder: (context, state) => const CharacterSelectScreen(),
    ),
    GoRoute(
      path: AppRoutes.game,
      builder: (context, state) => const GameScreen(),
    ),
    GoRoute(
      path: AppRoutes.combat,
      builder: (context, state) => const CombatScreen(),
    ),
    GoRoute(
      path: AppRoutes.shop,
      builder: (context, state) => const ShopScreen(),
    ),
    GoRoute(
      path: AppRoutes.gameOver,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return GameOverScreen(
          isVictory: extra?['isVictory'] ?? false,
        );
      },
    ),
    GoRoute(
      path: AppRoutes.records,
      builder: (context, state) => const RecordsScreen(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text('Route not found: ${state.uri}'),
    ),
  ),
);
