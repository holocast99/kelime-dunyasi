import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_dunyasi/features/keyboard/keyboard_layouts.dart';
import 'package:kelime_dunyasi/state/settings_controller.dart';

void main() {
  test('Türkçe Q klavye 29 harfi ve Türkçe karakterleri içerir', () {
    final rows = KeyboardLayouts.rows(KeyboardLanguage.turkish);
    expect(rows.map((r) => r.length).toList(), [12, 11, 9]);
    final labels = rows.expand((r) => r.map((k) => k.label)).toList();
    expect(labels.length, 32); // 29 letters + Q, W, X
    for (final letter in ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P', 'Ğ', 'Ü', 'A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', 'Ş', 'İ', 'Z', 'X', 'C', 'V', 'B', 'N', 'M', 'Ö', 'Ç']) {
      expect(labels, contains(letter));
    }
    final values = rows.expand((r) => r.map((k) => k.value)).toList();
    expect(values, contains('ı'));
    expect(values, contains('i'));
  });

  test('İngilizce Q klavye Türkçe karakter içermez', () {
    final rows = KeyboardLayouts.rows(KeyboardLanguage.english);
    expect(rows.map((r) => r.length).toList(), [10, 9, 7]);
    final labels = rows.expand((r) => r.map((k) => k.label)).toList();
    for (final letter in ['Ğ', 'Ü', 'Ş', 'İ', 'Ö', 'Ç']) {
      expect(labels, isNot(contains(letter)));
    }
    expect(labels.toSet().length, 26);
  });
}
