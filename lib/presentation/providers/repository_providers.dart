import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/repositories/repositories.dart';

part 'repository_providers.g.dart';

/// Provider for ConfigRepository
@Riverpod(keepAlive: true)
ConfigRepository configRepository(ConfigRepositoryRef ref) {
  return ConfigRepository();
}

/// Provider for SaveRepository
@Riverpod(keepAlive: true)
SaveRepository saveRepository(SaveRepositoryRef ref) {
  return SaveRepository();
}

/// Provider for RecordsRepository
@Riverpod(keepAlive: true)
RecordsRepository recordsRepository(RecordsRepositoryRef ref) {
  return RecordsRepository();
}

/// Provider for SettingsRepository
@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(SettingsRepositoryRef ref) {
  return SettingsRepository();
}
