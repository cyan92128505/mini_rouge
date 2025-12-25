import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/config/theme_pack.dart';

/// Repository for loading game configuration data
class ConfigRepository {
  ThemePack? _cachedThemePack;

  /// Load theme pack from assets
  Future<ThemePack> loadThemePack([String themeId = 'default']) async {
    // Return cached if available
    if (_cachedThemePack != null && _cachedThemePack!.id == themeId) {
      return _cachedThemePack!;
    }

    // Load from assets
    final jsonString = await rootBundle.loadString(
      'assets/data/themes/${themeId}_theme.json',
    );

    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    _cachedThemePack = ThemePack.fromJson(json);

    return _cachedThemePack!;
  }

  /// Clear cached theme pack
  void clearCache() {
    _cachedThemePack = null;
  }

  /// Get cached theme pack (throws if not loaded)
  ThemePack get themePack {
    if (_cachedThemePack == null) {
      throw StateError('Theme pack not loaded. Call loadThemePack first.');
    }
    return _cachedThemePack!;
  }

  /// Check if theme pack is loaded
  bool get isLoaded => _cachedThemePack != null;
}
