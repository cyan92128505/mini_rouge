import 'package:shared_preferences/shared_preferences.dart';

/// Repository for managing user settings
class SettingsRepository {
  static const String _soundEnabledKey = 'sound_enabled';
  static const String _musicEnabledKey = 'music_enabled';
  static const String _animationSpeedKey = 'animation_speed';

  SharedPreferences? _prefs;

  /// Initialize the repository
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Check if repository is initialized
  bool get isInitialized => _prefs != null;

  // ============ Sound Settings ============

  /// Get sound enabled setting
  bool get soundEnabled {
    _ensureInitialized();
    return _prefs!.getBool(_soundEnabledKey) ?? true;
  }

  /// Set sound enabled setting
  Future<void> setSoundEnabled(bool value) async {
    _ensureInitialized();
    await _prefs!.setBool(_soundEnabledKey, value);
  }

  // ============ Music Settings ============

  /// Get music enabled setting
  bool get musicEnabled {
    _ensureInitialized();
    return _prefs!.getBool(_musicEnabledKey) ?? true;
  }

  /// Set music enabled setting
  Future<void> setMusicEnabled(bool value) async {
    _ensureInitialized();
    await _prefs!.setBool(_musicEnabledKey, value);
  }

  // ============ Animation Speed ============

  /// Get animation speed (0 = skip, 1 = fast, 2 = normal)
  AnimationSpeed get animationSpeed {
    _ensureInitialized();
    final value = _prefs!.getInt(_animationSpeedKey) ?? 2;
    return AnimationSpeed.values[value.clamp(0, 2)];
  }

  /// Set animation speed
  Future<void> setAnimationSpeed(AnimationSpeed speed) async {
    _ensureInitialized();
    await _prefs!.setInt(_animationSpeedKey, speed.index);
  }

  // ============ Utility ============

  /// Reset all settings to defaults
  Future<void> resetToDefaults() async {
    _ensureInitialized();
    await _prefs!.remove(_soundEnabledKey);
    await _prefs!.remove(_musicEnabledKey);
    await _prefs!.remove(_animationSpeedKey);
  }

  void _ensureInitialized() {
    if (!isInitialized) {
      throw StateError('SettingsRepository not initialized. Call init() first.');
    }
  }
}

/// Animation speed options
enum AnimationSpeed {
  /// Skip animations
  skip,

  /// Fast animations
  fast,

  /// Normal speed animations
  normal,
}
