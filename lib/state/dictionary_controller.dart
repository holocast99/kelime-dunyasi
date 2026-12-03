import 'package:flutter/foundation.dart';

import '../core/utils/turkish_text.dart';
import '../data/models/history_entry.dart';
import '../data/models/word.dart';
import '../data/search/search_engine.dart';
import '../data/store/dictionary_store.dart';

class DictionaryController extends ChangeNotifier {
  DictionaryController({required DictionaryStore store}) : _store = store;

  final DictionaryStore _store;
  SearchEngine? _engine;

  bool _ready = false;
  bool _loading = false;
  String? _error;

  List<Word> _words = const [];
  List<Word> _results = const [];
  List<Word> _popular = const [];
  List<HistoryEntry> _history = const [];
  final List<int> _favoriteOrder = [];
  final Set<int> _favorites = {};

  String _query = '';
  bool _submitted = false;
  int _wordCount = 0;
  int _meaningCount = 0;

  bool get ready => _ready;
  bool get loading => _loading;
  String? get error => _error;
  String get query => _query;
  bool get submitted => _submitted;
  List<Word> get words => _words;
  List<Word> get results => _results;
  List<Word> get popularWords => _popular;
  List<HistoryEntry> get history => _history;
  List<Word> get favoriteWords {
    final byId = {for (final word in _words) word.id: word};
    return _favoriteOrder
        .map((id) => byId[id])
        .whereType<Word>()
        .toList(growable: false);
  }

  int get wordCount => _wordCount;
  int get meaningCount => _meaningCount;
  int get favoriteCount => _favorites.length;
  bool get hasQuery => _query.trim().isNotEmpty;
  SearchEngine? get engine => _engine;

  bool isFavorite(int id) => _favorites.contains(id);

  Future<void> initialize() async {
    if (_ready) return;
    _loading = true;
    notifyListeners();
    try {
      await _store.initialize();
      final loaded = await Future.wait([
        _store.loadWords(),
        _store.loadFavoriteOrder(),
        _store.loadHistory(limit: 60),
        _store.stats(),
      ]);
      _words = loaded[0] as List<Word>;
      final favoriteOrder = loaded[1] as List<int>;
      _history = loaded[2] as List<HistoryEntry>;
      final stats = loaded[3] as DictionaryStats;
      _wordCount = stats.wordCount;
      _meaningCount = stats.meaningCount;
      _engine = SearchEngine(_words);

      _favorites
        ..clear()
        ..addAll(favoriteOrder);
      _favoriteOrder
        ..clear()
        ..addAll(favoriteOrder.where((id) => _words.any((w) => w.id == id)));
      _popular = _buildPopular();
      _ready = true;
      _error = null;
    } catch (error) {
      _error = error.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  List<Word> _buildPopular() {
    final marked = _words.where((w) => w.popular).toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));
    if (marked.length >= 14) return marked.take(14).toList(growable: false);
    final fallback = [..._words]..sort((a, b) => a.rank.compareTo(b.rank));
    final merged = <Word>[];
    final seen = <int>{};
    for (final word in [...marked, ...fallback]) {
      if (seen.add(word.id)) merged.add(word);
      if (merged.length >= 14) break;
    }
    return List.unmodifiable(merged);
  }

  void setQuery(String value) {
    final text = value.length > 30 ? value.substring(0, 30) : value;
    if (text == _query) return;
    _query = text;
    _submitted = false;
    _updateResults(live: true);
    notifyListeners();
  }

  void typeCharacter(String character) {
    if (character.isEmpty) return;
    if (_query.length >= 30) return;
    setQuery(_query + character);
  }

  void backspace() {
    if (_query.isEmpty) return;
    setQuery(_query.substring(0, _query.length - 1));
  }

  void clearQuery() {
    if (_query.isEmpty && !_submitted) return;
    _query = '';
    _submitted = false;
    _results = const [];
    notifyListeners();
  }

  void _updateResults({required bool live}) {
    final engine = _engine;
    if (engine == null || _query.trim().isEmpty) {
      _results = const [];
      return;
    }
    _results = engine.search(_query, limit: live ? 10 : 50);
  }

  Future<bool> submit() async {
    if (_query.trim().isEmpty) return false;
    _submitted = true;
    _updateResults(live: false);
    final normalized = TurkishText.normalize(_query);
    final exactId = _engine?.exactWordId(_query);
    try {
      await _store.addHistory(_query.trim(), normalized, exactId);
      _history = await _store.loadHistory(limit: 60);
    } catch (_) {
      // Search results are still useful even if history persistence fails.
    }
    notifyListeners();
    return _results.isNotEmpty;
  }

  Future<void> rememberWord(Word word) async {
    final normalized = TurkishText.normalize(word.english);
    try {
      await _store.addHistory(word.english, normalized, word.id);
      _history = await _store.loadHistory(limit: 60);
      notifyListeners();
    } catch (_) {
      // Non-fatal.
    }
  }

  Future<bool> toggleFavorite(Word word) async {
    final wasFavorite = _favorites.contains(word.id);
    if (wasFavorite) {
      _favorites.remove(word.id);
      _favoriteOrder.remove(word.id);
    } else {
      _favorites.add(word.id);
      _favoriteOrder.remove(word.id);
      _favoriteOrder.insert(0, word.id);
    }
    notifyListeners();
    try {
      await _store.setFavorite(word.id, !wasFavorite);
      return !wasFavorite;
    } catch (_) {
      if (wasFavorite) {
        _favorites.add(word.id);
        if (!_favoriteOrder.contains(word.id)) _favoriteOrder.insert(0, word.id);
      } else {
        _favorites.remove(word.id);
        _favoriteOrder.remove(word.id);
      }
      notifyListeners();
      return wasFavorite;
    }
  }

  Future<void> clearHistory() async {
    try {
      await _store.clearHistory();
    } catch (_) {
      // Keep UI responsive even if the platform store fails.
    }
    _history = const [];
    notifyListeners();
  }

  Future<void> refreshHistory() async {
    try {
      _history = await _store.loadHistory(limit: 60);
      notifyListeners();
    } catch (_) {
      // Ignore.
    }
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }
}
