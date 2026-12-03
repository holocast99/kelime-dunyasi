import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsController extends ChangeNotifier {
  TtsController();

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  bool _available = false;
  String? _speakingKey;
  String? _lastError;
  List<String> _languages = const [];

  bool get initialized => _initialized;
  bool get available => _available;
  String? get speakingKey => _speakingKey;
  String? get lastError => _lastError;
  bool get isSpeaking => _speakingKey != null;
  List<String> get languages => _languages;

  Future<void> init() async {
    if (_initialized) return;
    try {
      _tts.setCompletionHandler(_onComplete);
      _tts.setCancelHandler(_onComplete);
      _tts.setErrorHandler((message) {
        _lastError = message?.toString();
        _speakingKey = null;
        notifyListeners();
      });
      final languages = await _tts.getLanguages;
      if (languages is List) {
        _languages = languages.map((e) => e.toString()).toList(growable: false);
      }
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      _available = true;
    } catch (error) {
      _lastError = error.toString();
      _available = false;
    }
    _initialized = true;
    notifyListeners();
  }

  void _onComplete() {
    if (_speakingKey == null) return;
    _speakingKey = null;
    notifyListeners();
  }

  Future<bool> speak({
    required String text,
    required String language,
    required String key,
    bool slow = false,
  }) async {
    final content = text.trim();
    if (content.isEmpty) return false;
    if (!_available) {
      _lastError = 'Cihazda seslendirme motoru bulunamadı.';
      notifyListeners();
      return false;
    }
    try {
      await _tts.stop();
      _speakingKey = key;
      _lastError = null;
      notifyListeners();
      await _tts.setLanguage(language);
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      await _tts.setSpeechRate(slow ? 0.30 : 0.48);
      final result = await _tts.speak(content);
      if (result == 0 && _speakingKey == key) {
        _speakingKey = null;
        _lastError = 'Seslendirme başlatılamadı.';
        notifyListeners();
        return false;
      }
      return true;
    } catch (error) {
      _speakingKey = null;
      _lastError = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Nothing to stop.
    }
    if (_speakingKey != null) {
      _speakingKey = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }
}
