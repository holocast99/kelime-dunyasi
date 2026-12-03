import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/history_entry.dart';
import '../models/word.dart';
import 'dictionary_store.dart';

/// A small in-memory store used when running on desktop for design/testing.
/// Android always uses [SqliteDictionaryStore].
class AssetJsonDictionaryStore implements DictionaryStore {
  List<Word>? _words;
  final List<int> _favorites = [];
  final List<HistoryEntry> _history = [];
  int _nextHistoryId = 1;

  @override
  Future<void> initialize() async {
    await loadWords();
  }

  @override
  Future<List<Word>> loadWords() async {
    final cached = _words;
    if (cached != null) return cached;
    final raw = await rootBundle.loadString('assets/data/dictionary.json');
    final payload = jsonDecode(raw) as Map<String, dynamic>;
    final words = (payload['words'] as List)
        .whereType<Map>()
        .map((json) => Word.fromJson(Map<String, Object?>.from(json)))
        .toList(growable: false);
    _words = words;
    return words;
  }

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
        id: _nextHistoryId++,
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
  Future<DictionaryStats> stats() async {
    final words = await loadWords();
    return DictionaryStats(
      wordCount: words.length,
      meaningCount: words.fold(0, (sum, w) => sum + w.meanings.length),
    );
  }

  @override
  Future<void> dispose() async {}
}
