import '../models/history_entry.dart';
import '../models/word.dart';

class DictionaryStats {
  const DictionaryStats({required this.wordCount, required this.meaningCount});

  final int wordCount;
  final int meaningCount;
}

abstract class DictionaryStore {
  Future<void> initialize();

  Future<List<Word>> loadWords();

  Future<List<int>> loadFavoriteOrder();

  Future<List<HistoryEntry>> loadHistory({int limit = 30});

  Future<void> setFavorite(int wordId, bool favorite);

  Future<void> addHistory(String query, String normalizedQuery, int? wordId);

  Future<void> clearHistory();

  Future<DictionaryStats> stats();

  Future<void> dispose();
}
