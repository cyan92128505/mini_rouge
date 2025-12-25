import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/models/config/config.dart';
import '../../domain/managers/game_manager.dart';
import 'repository_providers.dart';

part 'config_providers.g.dart';

/// Provider for loading the theme pack
@Riverpod(keepAlive: true)
Future<ThemePack> themePack(ThemePackRef ref) async {
  final configRepo = ref.watch(configRepositoryProvider);
  return configRepo.loadThemePack();
}

/// Provider for GameManager (requires theme pack to be loaded)
@Riverpod(keepAlive: true)
GameManager gameManager(GameManagerRef ref) {
  final themePackAsync = ref.watch(themePackProvider);

  return themePackAsync.when(
    data: (themePack) => GameManager(themePack: themePack),
    loading: () => throw StateError('Theme pack is still loading'),
    error: (e, _) => throw StateError('Failed to load theme pack: $e'),
  );
}

/// Provider for game balance config
@riverpod
GameBalanceConfig gameBalance(GameBalanceRef ref) {
  final themePackAsync = ref.watch(themePackProvider);

  return themePackAsync.when(
    data: (themePack) => themePack.balance,
    loading: () => GameBalanceConfig.defaults(),
    error: (_, __) => GameBalanceConfig.defaults(),
  );
}

/// Provider for character list
@riverpod
List<CharacterConfig> characters(CharactersRef ref) {
  final themePackAsync = ref.watch(themePackProvider);

  return themePackAsync.when(
    data: (themePack) => themePack.characters,
    loading: () => [],
    error: (_, __) => [],
  );
}

/// Provider for floor list
@riverpod
List<FloorConfig> floors(FloorsRef ref) {
  final themePackAsync = ref.watch(themePackProvider);

  return themePackAsync.when(
    data: (themePack) => themePack.floors,
    loading: () => [],
    error: (_, __) => [],
  );
}
