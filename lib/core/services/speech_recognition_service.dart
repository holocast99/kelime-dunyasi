import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../state/settings_controller.dart';

class SpeechRecognitionService {
  final SpeechToText _speech = SpeechToText();
  bool _initialized = false;
  bool _available = false;
  bool _listening = false;
  String? _lastError;
  void Function(String? message)? onError;
  void Function(bool listening)? onListeningChanged;

  bool get available => _available;
  bool get listening => _listening;
  String? get lastError => _lastError;

  Future<bool> initialize() async {
    if (_initialized) return _available;
    try {
      _available = await _speech.initialize(
        onError: _handleError,
        onStatus: _handleStatus,
        options: [SpeechToText.androidNoBluetooth],
      );
    } catch (error) {
      _lastError = error.toString();
      _available = false;
    }
    _initialized = true;
    return _available;
  }

  void _handleError(SpeechRecognitionError error) {
    _listening = false;
    _lastError = error.errorMsg;
    onListeningChanged?.call(false);
    onError?.call(error.errorMsg);
  }

  void _handleStatus(String status) {
    if (status == SpeechToText.listeningStatus) {
      _listening = true;
      onListeningChanged?.call(true);
    } else if (status == SpeechToText.notListeningStatus ||
        status == SpeechToText.doneStatus) {
      _listening = false;
      onListeningChanged?.call(false);
    }
  }

  Future<String?> localeFor(KeyboardLanguage language) async {
    try {
      final locales = await _speech.locales();
      final desired = language.speechLocale.toLowerCase().replaceAll('-', '_');
      for (final locale in locales) {
        final id = locale.localeId.toLowerCase().replaceAll('-', '_');
        if (id == desired) return locale.localeId;
      }
      final prefix = language.isTurkish ? 'tr' : 'en';
      for (final locale in locales) {
        if (locale.localeId.toLowerCase().startsWith(prefix)) {
          return locale.localeId;
        }
      }
    } catch (_) {
      // Fall through to the platform default.
    }
    return null;
  }

  Future<void> listen({
    required String? localeId,
    required void Function(String text, bool isFinal) onResult,
  }) async {
    if (!_available) return;
    final options = SpeechListenOptions(
      listenFor: const Duration(seconds: 12),
      pauseFor: const Duration(seconds: 3),
      localeId: localeId,
      partialResults: true,
      cancelOnError: true,
      listenMode: ListenMode.confirmation,
    );
    try {
      _lastError = null;
      _listening = true;
      await _speech.listen(
        onResult: (SpeechRecognitionResult result) {
          final text = result.recognizedWords.trim();
          if (text.isNotEmpty) onResult(text, result.finalResult);
        },
        listenOptions: options,
      );
    } catch (error) {
      _listening = false;
      _lastError = error.toString();
      rethrow;
    }
  }

  Future<void> stop() async {
    try {
      await _speech.stop();
    } catch (_) {
      // Ignore.
    }
    _listening = false;
  }

  Future<void> cancel() async {
    try {
      await _speech.cancel();
    } catch (_) {
      // Ignore.
    }
    _listening = false;
  }
}
