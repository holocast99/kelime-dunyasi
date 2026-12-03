import 'dart:io';
import 'dart:convert';

import 'package:kelime_dunyasi/data/models/history_entry.dart';
import 'package:kelime_dunyasi/data/models/word.dart';
import 'package:kelime_dunyasi/data/store/dictionary_store.dart';

class MemoryDictionaryStore implements DictionaryStore {
  MemoryDictionaryStore(this._words);

  final List<Word> _words;
  final List<int> _favorites = [];
  final List<HistoryEntry> _history = [];
  int _historyId = 1;

  @override
  Future<void> initialize() async {}

  @override
  Future<List<Word>> loadWords() async => _words;

  @override
  Future<List<int>> loadFavoriteOrder() async => List.unmodifiable(_favorites);

  @override
  Future<List<HistoryEntry>> loadHistory({int limit = 30}) async =>
      _history.take(limit).toList(growable: false);

  @override
  Future<void> setFavorite(int wordId, bool favorite) async {
    if (favorite) {
      _favorites.remove(wordId);
      _favorites.insert(0, wordId);
    } else {
      _favorites.remove(wordId);
    }
  }

  @override
  Future<void> addHistory(String query, String normalizedQuery, int? wordId) async {
    _history.removeWhere((e) => e.query.toLowerCase() == query.toLowerCase());
    _history.insert(
      0,
      HistoryEntry(
        id: _historyId++,
        query: query,
        wordId: wordId,
        createdAt: DateTime.now(),
      ),
    );
    if (_history.length > 120) _history.removeRange(120, _history.length);
  }

  @override
  Future<void> clearHistory() async => _history.clear();

  @override
  Future<DictionaryStats> stats() async => DictionaryStats(
        wordCount: _words.length,
        meaningCount: _words.fold(0, (sum, w) => sum + w.meanings.length),
      );

  @override
  Future<void> dispose() async {}
}

List<Word> loadRealWords() {
  final file = File('assets/data/dictionary.json');
  final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  return (data['words'] as List)
      .whereType<Map>()
      .map((json) => Word.fromJson(Map<String, Object?>.from(json)))
      .toList(growable: false);
}

List<Word> loadSmallWords() {
  final all = loadRealWords();
  const wanted = {
    'apple',
    'car',
    'computer',
    'book',
    'cat',
    'dog',
    'house',
    'water',
    'happy',
    'school',
  };
  return all.where((w) => wanted.contains(w.english)).toList(growable: false);
}
