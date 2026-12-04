import 'dart:convert';
import 'dart:io';

import 'package:kelime_dunyasi/core/utils/turkish_text.dart';
import 'package:kelime_dunyasi/data/models/word.dart';
import 'package:kelime_dunyasi/data/search/search_engine.dart';

void main() {
  final data = jsonDecode(File('assets/data/dictionary.json').readAsStringSync())
      as Map<String, dynamic>;
  final words = (data['words'] as List)
      .whereType<Map>()
      .map((json) => Word.fromJson(Map<String, Object?>.from(json)))
      .toList();
  final engine = SearchEngine(words);
  for (final q0 in ['apple', 'shop']) {
    print('variants $q0: ${TurkishText.queryVariants(q0)}');
  }
  for (final q in ['apple', 'apples', 'elma', 'epıl', 'kompitir', 'araba', 'arabayı', 'up', 'shop', 'car', 'a', 'ta', 'take', 'talk', 'table', 'support', 'tabel']) {
    final results = engine.search(q, limit: 50);
    print('$q -> ${results.length}: ${results.take(8).map((w) => w.english).join(', ')}');
  }
}
