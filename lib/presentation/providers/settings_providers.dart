import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/repositories/settings_repository.dart';
import 'repository_providers.dart';

part 'settings_providers.g.dart';

/// Settings state notifier
@Riverpod(keepAlive: true)
class SettingsNotifier extends _$SettingsNotifier {
  @override
  SettingsState build() {
    final settingsRepo = ref.read(settingsRepositoryProvider);

    // Load initial settings
    return SettingsState(
      soundEnabled: settingsRepo.isInitialized ? settingsRepo.soundEnabled : true,
      musicEnabled: settingsRepo.isInitialized ? settingsRepo.musicEnabled : true,
      animationSpeed: settingsRepo.isInitialized
          ? settingsRepo.animationSpeed
          : AnimationSpeed.normal,
    );
  }

  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);

  /// Toggle sound
  Future<void> toggleSound() async {
    final newValue = !state.soundEnabled;
    await _repo.setSoundEnabled(newValue);
    state = state.copyWith(soundEnabled: newValue);
  }

  /// Toggle music
  Future<void> toggleMusic() async {
    final newValue = !state.musicEnabled;
    await _repo.setMusicEnabled(newValue);
    state = state.copyWith(musicEnabled: newValue);
  }

  /// Set animation speed
  Future<void> setAnimationSpeed(AnimationSpeed speed) async {
    await _repo.setAnimationSpeed(speed);
    state = state.copyWith(animationSpeed: speed);
  }

  /// Reset all settings to defaults
  Future<void> resetToDefaults() async {
    await _repo.resetToDefaults();
    state = const SettingsState(
      soundEnabled: true,
      musicEnabled: true,
      animationSpeed: AnimationSpeed.normal,
    );
  }
}

/// Settings state
class SettingsState {
  final bool soundEnabled;
  final bool musicEnabled;
  final AnimationSpeed animationSpeed;

  const SettingsState({
    required this.soundEnabled,
    required this.musicEnabled,
    required this.animationSpeed,
  });

  SettingsState copyWith({
    bool? soundEnabled,
    bool? musicEnabled,
    AnimationSpeed? animationSpeed,
  }) {
    return SettingsState(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      animationSpeed: animationSpeed ?? this.animationSpeed,
    );
  }

  /// Get animation duration multiplier
  double get animationDurationMultiplier {
    switch (animationSpeed) {
      case AnimationSpeed.skip:
        return 0;
      case AnimationSpeed.fast:
        return 0.5;
      case AnimationSpeed.normal:
        return 1.0;
    }
  }
}

// ============ Derived Providers ============

/// Sound enabled
@riverpod
bool soundEnabled(SoundEnabledRef ref) {
  return ref.watch(settingsNotifierProvider).soundEnabled;
}

/// Music enabled
@riverpod
bool musicEnabled(MusicEnabledRef ref) {
  return ref.watch(settingsNotifierProvider).musicEnabled;
}

/// Animation speed
@riverpod
AnimationSpeed animationSpeed(AnimationSpeedRef ref) {
  return ref.watch(settingsNotifierProvider).animationSpeed;
}

/// Animation duration multiplier
@riverpod
double animationDurationMultiplier(AnimationDurationMultiplierRef ref) {
  return ref.watch(settingsNotifierProvider).animationDurationMultiplier;
}

/// Whether to skip animations
@riverpod
bool skipAnimations(SkipAnimationsRef ref) {
  return ref.watch(animationSpeedProvider) == AnimationSpeed.skip;
}
