class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.query,
    this.wordId,
    required this.createdAt,
  });

  final int id;
  final String query;
  final int? wordId;
  final DateTime createdAt;

  factory HistoryEntry.fromMap(Map<String, Object?> map) {
    return HistoryEntry(
      id: (map['id'] as num).toInt(),
      query: (map['query'] as String?) ?? '',
      wordId: (map['word_id'] as num?)?.toInt(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['created_at'] as num?)?.toInt() ?? 0,
      ),
    );
  }
}
