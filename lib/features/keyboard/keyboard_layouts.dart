import '../../core/utils/turkish_text.dart';
import '../../state/settings_controller.dart';

class KeyCap {
  const KeyCap({required this.label, required this.value, required this.isVowel});

  final String label;
  final String value;
  final bool isVowel;
}

class KeyboardLayouts {
  const KeyboardLayouts._();

  static const _turkishVowels = {'a', 'e', 'ı', 'i', 'o', 'ö', 'u', 'ü'};
  static const _englishVowels = {'a', 'e', 'i', 'o', 'u'};

  static const _turkishRows = [
    ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P', 'Ğ', 'Ü'],
    ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', 'Ş', 'İ'],
    ['Z', 'X', 'C', 'V', 'B', 'N', 'M', 'Ö', 'Ç'],
  ];

  static const _englishRows = [
    ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
    ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
    ['Z', 'X', 'C', 'V', 'B', 'N', 'M'],
  ];

  static List<List<KeyCap>> rows(KeyboardLanguage language) {
    final source = language.isTurkish ? _turkishRows : _englishRows;
    final vowels = language.isTurkish ? _turkishVowels : _englishVowels;
    return source
        .map((row) => row
            .map((label) {
              final value = TurkishText.lower(label);
              return KeyCap(
                label: label,
                value: value,
                isVowel: vowels.contains(value),
              );
            })
            .toList(growable: false))
        .toList(growable: false);
  }
}
