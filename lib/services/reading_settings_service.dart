import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/mushaf_font.dart';

/// Clés SharedPreferences pour zoom, police et mode tajwid.
class _PrefsKeys {
  static const String mushafScale = 'mushaf_scale';
  static const String arabicFontId = 'arabic_font_id';
  static const String tajwidEnabled = 'tajwid_enabled';
}

/// Service de gestion des préférences de lecture (zoom, police, tajwid).
/// Persiste les réglages via SharedPreferences.
class ReadingSettingsService {
  ReadingSettingsService._();

  static final ReadingSettingsService instance = ReadingSettingsService._();

  static const double _defaultScale = 1.0;
  static const double _minScale = 0.7;
  static const double _maxScale = 2.5;
  static const double _scaleStep = 0.15;

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _preferences async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  /// Échelle de zoom du mushaf (1.0 = taille par défaut).
  Future<double> getMushafScale() async {
    final prefs = await _preferences;
    return prefs.getDouble(_PrefsKeys.mushafScale) ?? _defaultScale;
  }

  /// Sauvegarde l'échelle de zoom (bornée entre min et max).
  Future<void> setMushafScale(double scale) async {
    final clamped = scale.clamp(_minScale, _maxScale);
    final prefs = await _preferences;
    await prefs.setDouble(_PrefsKeys.mushafScale, clamped);
  }

  double get minScale => _minScale;
  double get maxScale => _maxScale;
  double get scaleStep => _scaleStep;

  /// Identifiant de la police arabe sélectionnée.
  Future<String> getArabicFontId() async {
    final prefs = await _preferences;
    final id = prefs.getString(_PrefsKeys.arabicFontId);
    if (id == null) return MushafFontId.amiriQuran.id;
    if (MushafFontId.fromId(id) != null) return id;
    return MushafFontId.amiriQuran.id;
  }

  /// Définit la police arabe (par son id).
  Future<void> setArabicFontId(String id) async {
    final prefs = await _preferences;
    await prefs.setString(_PrefsKeys.arabicFontId, id);
  }

  /// Mode tajwid activé (couleurs des règles).
  Future<bool> isTajwidEnabled() async {
    final prefs = await _preferences;
    return prefs.getBool(_PrefsKeys.tajwidEnabled) ?? true;
  }

  /// Active ou désactive le mode tajwid.
  Future<void> setTajwidEnabled(bool enabled) async {
    final prefs = await _preferences;
    await prefs.setBool(_PrefsKeys.tajwidEnabled, enabled);
  }
}
