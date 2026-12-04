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

  static const _expandedWordThreshold = 15000;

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
      var count = await _wordCount(_db!);
      if (count < 100) throw StateError('Boş sözlük veritabanı');
      // The previous release had 2.147 curated words. This release carries
      // the requested expanded dictionary. Replace an old seed without losing
      // the child's favorites or search history.
      if (count < _expandedWordThreshold) {
        final backup = await _readUserBackup(_db!);
        await _db!.close();
        _db = null;
        if (await file.exists()) await file.delete();
        await _copySeed(path);
        _db = await _open(path);
        await _restoreUserBackup(_db!, backup);
        count = await _wordCount(_db!);
      }
      if (count < 100) throw StateError('Boş sözlük veritabanı');
    } catch (_) {
      await _db?.close();
      _db = null;
      if (await file.exists()) await file.delete();
      await _copySeed(path);
      _db = await _open(path);
    }
  }

  Future<int> _wordCount(Database db) async {
    final result = await db.rawQuery('SELECT COUNT(*) AS c FROM words');
    return (result.first['c'] as num?)?.toInt() ?? 0;
  }

  Future<_UserBackup> _readUserBackup(Database db) async {
    final favorites = <_FavoriteBackup>[];
    final history = <_HistoryBackup>[];
    try {
      final rows = await db.rawQuery(
        'SELECT w.english AS english, f.created_at AS created_at '
        'FROM favorites f JOIN words w ON w.id = f.word_id',
      );
      for (final row in rows) {
        favorites.add(_FavoriteBackup(
          (row['english'] as String?) ?? '',
          (row['created_at'] as num?)?.toInt() ?? 0,
        ));
      }
    } catch (_) {
      // Old/incomplete seed: there is nothing to preserve.
    }
    try {
      final rows = await db.query('history', orderBy: 'created_at ASC');
      for (final row in rows) {
        history.add(_HistoryBackup(
          (row['query'] as String?) ?? '',
          (row['query_norm'] as String?) ?? '',
          (row['created_at'] as num?)?.toInt() ?? 0,
        ));
      }
    } catch (_) {
      // Ignore.
    }
    return _UserBackup(favorites, history);
  }

  Future<void> _restoreUserBackup(Database db, _UserBackup backup) async {
    for (final favorite in backup.favorites) {
      if (favorite.english.isEmpty) continue;
      final rows = await db.query(
        'words',
        columns: ['id'],
        where: 'english = ?',
        whereArgs: [favorite.english],
        limit: 1,
      );
      if (rows.isEmpty) continue;
      await db.insert(
        'favorites',
        {
          'word_id': (rows.first['id'] as num).toInt(),
          'created_at': favorite.createdAt == 0
              ? DateTime.now().millisecondsSinceEpoch
              : favorite.createdAt,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    for (final entry in backup.history) {
      if (entry.query.isEmpty) continue;
      await db.insert('history', {
        'query': entry.query,
        'query_norm': entry.queryNorm,
        'word_id': null,
        'created_at': entry.createdAt,
      });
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

class _FavoriteBackup {
  const _FavoriteBackup(this.english, this.createdAt);
  final String english;
  final int createdAt;
}

class _HistoryBackup {
  const _HistoryBackup(this.query, this.queryNorm, this.createdAt);
  final String query;
  final String queryNorm;
  final int createdAt;
}

class _UserBackup {
  const _UserBackup(this.favorites, this.history);
  final List<_FavoriteBackup> favorites;
  final List<_HistoryBackup> history;
}
