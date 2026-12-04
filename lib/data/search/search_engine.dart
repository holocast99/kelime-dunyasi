import '../../core/utils/turkish_text.dart';
import '../models/word.dart';

/// A deterministic in-memory search index. The dictionary is scanned on each
/// keystroke, which is fine for 20k entries and avoids SQLite round-trips.
class SearchEngine {
  SearchEngine(List<Word> words)
      : _entries = words.map(_IndexedWord.new).toList(growable: false);

  final List<_IndexedWord> _entries;

  List<Word> search(String rawQuery, {int limit = 30}) {
    final query = TurkishText.normalize(rawQuery);
    if (query.isEmpty || limit <= 0) return const [];
    final englishVariants = _englishVariants(query);
    final turkishVariants = TurkishText.queryVariants(query);

    final direct = <_ScoredWord>[];
    for (final entry in _entries) {
      final score = entry.directScore(englishVariants, turkishVariants, query);
      if (score > 0) direct.add(_ScoredWord(entry, score));
    }

    if (direct.isNotEmpty) {
      direct.sort(_compare);

      // For complete words, exactly what the child typed wins. "take" shows
      // take, not every prefix/fuzzy neighbour. For two letters we keep
      // prefixes so "ta" can show table, take, talk...
      if (query.length >= 3) {
        final literal = direct
            .where((item) => item.entry.english == query)
            .toList(growable: false);
        if (literal.isNotEmpty) return _asWords(literal, limit);

        final exactEnglish = direct
            .where((item) => item.entry.matchesEnglishExact(englishVariants))
            .toList(growable: false);
        if (exactEnglish.isNotEmpty) return _asWords(exactEnglish, limit);

        final exactOther = direct
            .where((item) => item.entry.matchesOtherExact(turkishVariants, query))
            .toList(growable: false);
        if (exactOther.isNotEmpty) return _asWords(exactOther, limit);
      }

      // If a prefix match exists, do not mix in "contains" matches. That was
      // why unrelated words such as support could appear for "ta".
      if (direct.any((item) => item.score >= 990)) {
        direct.removeWhere((item) => item.score < 990);
      }
      return _asWords(direct, limit);
    }

    // Only when there is no spelling/meaning/reading hit do we use fuzzy and
    // phonetic matching: "kompitir" -> computer, "tabel" -> table.
    if (query.length < 3) return const [];
    final fallback = <_ScoredWord>[];
    for (final entry in _entries) {
      final score = entry.fallbackScore(query);
      if (score > 0) fallback.add(_ScoredWord(entry, score));
    }
    if (fallback.isEmpty) return const [];
    fallback.sort(_compare);
    final best = fallback.first.score;
    final floor = best - (best >= 1100 ? 100 : 120);
    fallback.removeWhere((item) => item.score < floor);
    return _asWords(fallback, limit);
  }

  List<Word> _asWords(List<_ScoredWord> items, int limit) =>
      items.take(limit).map((item) => item.entry.word).toList(growable: false);

  int _compare(_ScoredWord a, _ScoredWord b) {
    final byScore = b.score.compareTo(a.score);
    if (byScore != 0) return byScore;
    final byRank = a.entry.word.rank.compareTo(b.entry.word.rank);
    if (byRank != 0) return byRank;
    return a.entry.word.english.compareTo(b.entry.word.english);
  }

  /// Exposed for tests and for the "did you mean" experience.
  int? exactWordId(String rawQuery) {
    final q = TurkishText.normalize(rawQuery);
    for (final entry in _entries) {
      if (entry.english == q) return entry.word.id;
    }
    return null;
  }

  List<String> _englishVariants(String query) {
    final result = <String>{query};
    if (query.length > 4) {
      if (query.endsWith('ies')) result.add('${query.substring(0, query.length - 3)}y');
      if (query.endsWith('es')) result.add(query.substring(0, query.length - 2));
      if (query.endsWith('s')) result.add(query.substring(0, query.length - 1));
    }
    return result.toList(growable: false);
  }
}

class _ScoredWord {
  const _ScoredWord(this.entry, this.score);
  final _IndexedWord entry;
  final int score;
}

class _IndexedWord {
  _IndexedWord(this.word)
      : english = TurkishText.normalize(word.english),
        turkish = word.meanings
            .map((m) => TurkishText.normalize(m.turkish))
            .where((s) => s.isNotEmpty)
            .toList(growable: false),
        reading = TurkishText.normalize(word.reading),
        alternatives = word.altReadings
            .map(TurkishText.normalize)
            .where((s) => s.isNotEmpty)
            .toList(growable: false),
        phoneticReading = TurkishText.phoneticKey(word.reading),
        phoneticEnglish = TurkishText.phoneticKey(word.english);

  final Word word;
  final String english;
  final List<String> turkish;
  final String reading;
  final List<String> alternatives;
  final String phoneticReading;
  final String phoneticEnglish;

  int directScore(
    List<String> englishVariants,
    List<String> turkishVariants,
    String query,
  ) {
    var best = 0;
    for (final q in englishVariants) {
      final value = _field(english, q, 1200, 1060, 830);
      if (value > best) best = value;
    }
    for (final q in turkishVariants) {
      for (final tr in turkish) {
        final value = _field(tr, q, 1160, 1010, 800);
        if (value > best) best = value;
      }
    }
    final readingValue = _field(reading, query, 1130, 1030, 780);
    if (readingValue > best) best = readingValue;
    for (final alt in alternatives) {
      final value = _field(alt, query, 1100, 990, 760);
      if (value > best) best = value;
    }
    return best;
  }

  bool matchesEnglishExact(List<String> englishVariants) =>
      englishVariants.any((q) => english == q);

  bool matchesOtherExact(List<String> turkishVariants, String query) {
    for (final tr in turkish) {
      if (turkishVariants.contains(tr)) return true;
    }
    if (reading == query) return true;
    return alternatives.any((alt) => alt == query);
  }

  int fallbackScore(String query) {
    var best = 0;
    if (query.length >= 2) {
      final phonetic = _phoneticScore(query);
      if (phonetic > best) best = phonetic;
    }
    if (query.length >= 3) {
      final fuzzy = _fuzzyScore(query);
      if (fuzzy > best) best = fuzzy;
    }
    return best;
  }

  int _field(String value, String query, int exact, int prefix, int contains) {
    if (value.isEmpty) return 0;
    if (value == query) return exact;
    if (value.startsWith(query)) return prefix;
    if (query.length >= 3 && value.contains(query)) return contains;
    return 0;
  }

  int _phoneticScore(String q) {
    final qPhone = TurkishText.phoneticKey(q);
    if (qPhone.length < 2) return 0;
    if (qPhone == phoneticReading) return 1100;
    if (phoneticEnglish == qPhone) return 1020;
    for (final alt in alternatives) {
      if (TurkishText.phoneticKey(alt) == qPhone) return 980;
    }
    return 0;
  }

  int _fuzzyScore(String q) {
    var best = 0;

    void consider(String candidate, int weight) {
      if (candidate.isEmpty) return;
      final lengthGap = (candidate.length - q.length).abs();
      if (lengthGap > 4) return;
      final distance = _levenshtein(q, candidate, maxDistance: 3);
      if (distance > 2) return;
      final allow = q.length <= 4 ? 1 : 2;
      if (distance > allow) return;
      final common = TurkishText.commonPrefixLength(q, candidate);
      if (common == 0 && distance > 1) return;
      final score = weight - distance * 75 - lengthGap * 12;
      if (score > best) best = score;
    }

    consider(english, 720);
    for (final tr in turkish) {
      consider(tr, 690);
    }
    consider(reading, 760);
    for (final alt in alternatives) {
      consider(alt, 740);
    }

    final qPhone = TurkishText.phoneticKey(q);
    if (qPhone.length >= 3) {
      final dReading = _levenshtein(qPhone, phoneticReading, maxDistance: 3);
      if (dReading <= 2) {
        final value = 700 - dReading * 70;
        if (value > best) best = value;
      }
      if (phoneticEnglish.length >= 3) {
        final dEnglish = _levenshtein(qPhone, phoneticEnglish, maxDistance: 3);
        if (dEnglish <= 2) {
          final value = 650 - dEnglish * 60;
          if (value > best) best = value;
        }
      }
    }
    return best;
  }
}

int _levenshtein(String a, String b, {int maxDistance = 3}) {
  if (a == b) return 0;
  if ((a.length - b.length).abs() > maxDistance) return maxDistance + 1;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;

  var previous = List<int>.generate(b.length + 1, (i) => i);
  var current = List<int>.filled(b.length + 1, 0);
  for (var i = 1; i <= a.length; i++) {
    current[0] = i;
    var rowMin = current[0];
    for (var j = 1; j <= b.length; j++) {
      final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      final insertion = current[j - 1] + 1;
      final deletion = previous[j] + 1;
      final substitution = previous[j - 1] + cost;
      final value = insertion < deletion
          ? (insertion < substitution ? insertion : substitution)
          : (deletion < substitution ? deletion : substitution);
      current[j] = value;
      if (value < rowMin) rowMin = value;
    }
    if (rowMin > maxDistance) return maxDistance + 1;
    final swap = previous;
    previous = current;
    current = swap;
  }
  return previous[b.length];
}
