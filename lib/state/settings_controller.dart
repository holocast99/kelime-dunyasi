import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum KeyboardLanguage {
  turkish('TR', 'Türkçe Q'),
  english('EN', 'English QWERTY');

  const KeyboardLanguage(this.shortLabel, this.title);
  final String shortLabel;
  final String title;

  bool get isTurkish => this == KeyboardLanguage.turkish;

  KeyboardLanguage get other =>
      this == KeyboardLanguage.turkish ? KeyboardLanguage.english : KeyboardLanguage.turkish;

  String get speechLocale => this == KeyboardLanguage.turkish ? 'tr_TR' : 'en_US';
  String get speechLanguageTag => this == KeyboardLanguage.turkish ? 'tr-TR' : 'en-US';
}

enum EnglishAccent {
  american('Amerikan', 'en-US', 'US'),
  british('İngiliz', 'en-GB', 'UK');

  const EnglishAccent(this.label, this.ttsLanguage, this.shortLabel);
  final String label;
  final String ttsLanguage;
  final String shortLabel;
}

class SettingsController extends ChangeNotifier {
  SettingsController();

  static const _languageKey = 'keyboard_language';
  static const _accentKey = 'english_accent';
  static const _soundKey = 'key_sound';
  static const _hapticsKey = 'key_haptics';

  bool _ready = false;
  KeyboardLanguage _language = KeyboardLanguage.turkish;
  EnglishAccent _accent = EnglishAccent.american;
  bool _keySound = true;
  bool _haptics = true;

  bool get ready => _ready;
  KeyboardLanguage get language => _language;
  EnglishAccent get accent => _accent;
  bool get keySound => _keySound;
  bool get haptics => _haptics;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final language = prefs.getString(_languageKey);
      if (language == 'en') _language = KeyboardLanguage.english;
      if (language == 'tr') _language = KeyboardLanguage.turkish;
      final accent = prefs.getString(_accentKey);
      _accent = accent == 'uk' ? EnglishAccent.british : EnglishAccent.american;
      _keySound = prefs.getBool(_soundKey) ?? true;
      _haptics = prefs.getBool(_hapticsKey) ?? true;
    } catch (_) {
      // Preferences are a convenience; the app works with defaults.
    }
    _ready = true;
    notifyListeners();
  }

  Future<void> setLanguage(KeyboardLanguage value) async {
    if (_language == value) return;
    _language = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, value.isTurkish ? 'tr' : 'en');
  }

  Future<void> toggleLanguage() => setLanguage(_language.other);

  Future<void> setAccent(EnglishAccent value) async {
    if (_accent == value) return;
    _accent = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accentKey, value == EnglishAccent.british ? 'uk' : 'us');
  }

  Future<void> setKeySound(bool value) async {
    if (_keySound == value) return;
    _keySound = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundKey, value);
  }

  Future<void> setHaptics(bool value) async {
    if (_haptics == value) return;
    _haptics = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hapticsKey, value);
  }
}
