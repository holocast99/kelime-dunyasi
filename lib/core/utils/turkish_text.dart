import 'dart:math' as math;

/// Turkish-aware case handling and accent-insensitive search normalisation.
class TurkishText {
  const TurkishText._();

  static const _uppercaseMap = {
    'i': 'İ',
    'ı': 'I',
  };

  static const _lowercaseMap = {
    'I': 'ı',
    'İ': 'i',
  };

  static String lower(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      buffer.write(_lowercaseMap[ch] ?? ch.toLowerCase());
    }
    return buffer.toString().replaceAll('\u0307', '');
  }

  static String upper(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      buffer.write(_uppercaseMap[ch] ?? ch.toUpperCase());
    }
    return buffer.toString();
  }

  static String capitalize(String input) {
    final text = input.trim();
    if (text.isEmpty) return text;
    return upper(text.substring(0, 1)) + text.substring(1);
  }

  static const _asciiMap = {
    'ç': 'c',
    'Ç': 'c',
    'ğ': 'g',
    'Ğ': 'g',
    'ı': 'i',
    'İ': 'i',
    'I': 'i',
    'ö': 'o',
    'Ö': 'o',
    'ş': 's',
    'Ş': 's',
    'ü': 'u',
    'Ü': 'u',
    'â': 'a',
    'î': 'i',
    'û': 'u',
  };

  /// Lowercase, remove Turkish diacritics, keep letters and digits.
  static String normalize(String input) {
    final lower = input.toLowerCase();
    final buffer = StringBuffer();
    for (final rune in lower.runes) {
      final ch = String.fromCharCode(rune);
      final mapped = _asciiMap[ch] ?? ch;
      if (RegExp(r'[a-z0-9]').hasMatch(mapped)) {
        buffer.write(mapped);
      } else if (mapped == ' ' || mapped == '-' || mapped == "'" || mapped == '’') {
        buffer.write(' ');
      }
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Consonant skeleton + folded vowels. Used for pronunciation matching.
  static String phoneticKey(String input) {
    var s = normalize(input).replaceAll(' ', '');
    s = s
        .replaceAll('ph', 'f')
        .replaceAll('th', 't')
        .replaceAll('sh', 's')
        .replaceAll('ch', 'c')
        .replaceAll('ck', 'k')
        .replaceAll('q', 'k')
        .replaceAll('x', 'ks')
        .replaceAll('w', 'v');
    final buffer = StringBuffer();
    for (final ch in s.split('')) {
      if ('aeiou'.contains(ch)) {
        if ('ei'.contains(ch)) {
          buffer.write('e');
        } else if ('ou'.contains(ch)) {
          buffer.write('o');
        } else {
          buffer.write('a');
        }
      } else if (ch == 'j') {
        buffer.write('c');
      } else {
        buffer.write(ch);
      }
    }
    var out = buffer.toString();
    out = out.replaceAllMapped(RegExp(r'(.)\1+'), (match) => match.group(1)!);
    return out;
  }

  /// Production of plausible query variants for Turkish suffixes and English
  /// plurals. This lets "arabayı" find "araba" and "apples" find "apple".
  static List<String> queryVariants(String normalizedQuery) {
    final q = normalizedQuery.trim();
    if (q.isEmpty) return const [];
    final result = <String>{q};
    final words = q.split(' ');

    // English plural / third person.
    if (q.length > 4) {
      if (q.endsWith('ies')) result.add(q.substring(0, q.length - 3) + 'y');
      if (q.endsWith('es')) result.add(q.substring(0, q.length - 2));
      if (q.endsWith('s')) result.add(q.substring(0, q.length - 1));
    }

    const suffixes = <String>[
      'ları', 'leri', 'lar', 'ler',
      'ndan', 'nden', 'ndan', 'nden',
      'dan', 'den', 'tan', 'ten',
      'nda', 'nde', 'nın', 'nin', 'nun', 'nün',
      'yla', 'yle', 'ya', 'ye', 'yı', 'yi', 'yu', 'yü',
      'da', 'de', 'ta', 'te', 'la', 'le',
      'sı', 'si', 'su', 'sü', 'na', 'ne', 'nı', 'ni', 'nu', 'nü',
      'ın', 'in', 'un', 'ün', 'ı', 'i', 'u', 'ü', 'a', 'e',
    ];

    void addStem(String value) {
      for (final suffix in suffixes) {
        if (value.length > suffix.length + 2 && value.endsWith(suffix)) {
          final stem = value.substring(0, value.length - suffix.length);
          if (stem.length >= 3) result.add(stem);
        }
      }
    }

    addStem(q);
    if (words.length > 1) addStem(words.last);
    return result.toList(growable: false);
  }

  static String formatNumber(int value) {
    final text = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      if (i > 0 && (text.length - i) % 3 == 0) buffer.write('.');
      buffer.write(text[i]);
    }
    return buffer.toString();
  }

  static String shorten(String text, {int max = 52}) {
    final clean = text.trim();
    if (clean.length <= max) return clean;
    final cut = clean.substring(0, max - 1);
    final space = cut.lastIndexOf(' ');
    final end = space > max * 0.55 ? space : cut.length;
    return '${clean.substring(0, end).trimRight()}…';
  }

  static String relativeTime(DateTime time, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final diff = current.difference(time);
    if (diff.inMinutes < 1) return 'Az önce';
    if (diff.inMinutes < 60) return '${diff.inMinutes} dk önce';
    if (diff.inHours < 24 && current.day == time.day) {
      return 'Bugün ${_two(time.hour)}:${_two(time.minute)}';
    }
    if (diff.inHours < 48) {
      return 'Dün ${_two(time.hour)}:${_two(time.minute)}';
    }
    return '${_two(time.day)}.${_two(time.month)}.${time.year}';
  }

  static String _two(int v) => v.toString().padLeft(2, '0');

  static int commonPrefixLength(String a, String b) {
    final n = math.min(a.length, b.length);
    for (var i = 0; i < n; i++) {
      if (a[i] != b[i]) return i;
    }
    return n;
  }
}
