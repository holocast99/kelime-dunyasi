import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/history_entry.dart';
import '../models/word.dart';
import 'dictionary_store.dart';

class SqliteDictionaryStore implements DictionaryStore {
  Database? _db;

  Future<Database> get _database async {
    final db = _db;
    if (db == null) throw StateError('DictionaryStore henüz hazırlanmadı.');
    return db;
  }

  @override
  Future<void> initialize() async {
    if (_db != null) return;
    final base = await getDatabasesPath();
    final path = p.join(base, 'kelime_dunyasi.db');
    final file = File(path);
    if (!await file.exists() || await file.length() < 4096) {
      await _copySeed(path);
    }

    try {
      _db = await _open(path);
      final result = await _db!.rawQuery('SELECT COUNT(*) AS c FROM words');
      final count = (result.first['c'] as num?)?.toInt() ?? 0;
      if (count < 100) throw StateError('Boş sözlük veritabanı');
    } catch (_) {
      await _db?.close();
      _db = null;
      if (await file.exists()) await file.delete();
      await _copySeed(path);
      _db = await _open(path);
    }
  }

  Future<Database> _open(String path) {
    return openDatabase(
      path,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _copySeed(String target) async {
    final targetFile = File(target);
    await targetFile.parent.create(recursive: true);
    final data = await rootBundle.load('assets/db/dictionary.db');
    await targetFile.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
  }

  @override
  Future<List<Word>> loadWords() async {
    final db = await _database;
    final wordRows = await db.query('words', orderBy: 'rank ASC');
    final meaningRows = await db.query(
      'meanings',
      orderBy: 'word_id ASC, sort_order ASC',
    );

    final grouped = <int, List<Meaning>>{};
    for (final row in meaningRows) {
      final id = (row['word_id'] as num).toInt();
      grouped.putIfAbsent(id, () => []).add(Meaning.fromMap(row));
    }

    return wordRows
        .map((row) => Word.fromMap(
              row,
              meanings: grouped[(row['id'] as num).toInt()] ?? const [],
            ))
        .toList(growable: false);
  }

  @override
  Future<List<int>> loadFavoriteOrder() async {
    final db = await _database;
    final rows = await db.query('favorites', orderBy: 'created_at DESC');
    return rows.map((row) => (row['word_id'] as num).toInt()).toList(growable: false);
  }

  @override
  Future<List<HistoryEntry>> loadHistory({int limit = 30}) async {
    final db = await _database;
    final rows = await db.query(
      'history',
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(HistoryEntry.fromMap).toList(growable: false);
  }

  @override
  Future<void> setFavorite(int wordId, bool favorite) async {
    final db = await _database;
    if (favorite) {
      await db.insert(
        'favorites',
        {'word_id': wordId, 'created_at': DateTime.now().millisecondsSinceEpoch},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } else {
      await db.delete('favorites', where: 'word_id = ?', whereArgs: [wordId]);
    }
  }

  @override
  Future<void> addHistory(String query, String normalizedQuery, int? wordId) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete(
        'history',
        where: 'query_norm = ?',
        whereArgs: [normalizedQuery],
      );
      await txn.insert('history', {
        'query': query,
        'query_norm': normalizedQuery,
        'word_id': wordId,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      });
      await txn.rawDelete(
        'DELETE FROM history WHERE id NOT IN '
        '(SELECT id FROM history ORDER BY created_at DESC LIMIT 120)',
      );
    });
  }

  @override
  Future<void> clearHistory() async {
    final db = await _database;
    await db.delete('history');
  }

  @override
  Future<DictionaryStats> stats() async {
    final db = await _database;
    final word = await db.rawQuery('SELECT COUNT(*) AS c FROM words');
    final meaning = await db.rawQuery('SELECT COUNT(*) AS c FROM meanings');
    return DictionaryStats(
      wordCount: (word.first['c'] as num?)?.toInt() ?? 0,
      meaningCount: (meaning.first['c'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Future<void> dispose() async {
    await _db?.close();
    _db = null;
  }
}
