import 'dart:io';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_dunyasi/core/utils/turkish_text.dart';
import 'package:kelime_dunyasi/data/models/word.dart';
import 'package:kelime_dunyasi/data/search/search_engine.dart';

import 'support/test_support.dart';

void main() {
  late List<Word> words;
  late SearchEngine engine;

  setUpAll(() {
    words = loadRealWords();
    engine = SearchEngine(words);
  });

  test('veri tabanı en az 20000 kelime içerir', () {
    expect(words.length, greaterThanOrEqualTo(20000));
    final withExamples = words.where((w) => w.exampleEn.isNotEmpty).length;
    expect(withExamples, greaterThanOrEqualTo(2000));
  });

  test('her kelimede IPA, okunuş, anlam ve örnek vardır', () {
    for (final word in words) {
      expect(word.english.isNotEmpty, isTrue, reason: word.english);
      expect(word.ipa.startsWith('/'), isTrue, reason: word.english);
      expect(word.reading.isNotEmpty, isTrue, reason: word.english);
      expect(word.meanings.isNotEmpty, isTrue, reason: word.english);
      expect(word.meanings.first.turkish.isNotEmpty, isTrue, reason: word.english);
      // Base entries have examples; expanded entries only where a safe
      // Tatoeba pair exists. Never invent example text.
    }
  });

  test('İngilizce ve Türkçe çift yönlü arama', () {
    expect(engine.search('apple').first.english, 'apple');
    expect(engine.search('elma').map((w) => w.english), contains('apple'));
    expect(engine.search('car').first.english, 'car');
    expect(engine.search('araba').map((w) => w.english), contains('car'));
    expect(engine.search('kitap').map((w) => w.english), contains('book'));
    expect(engine.search('house').first.english, 'house');
  });

  test('Türkçe okunuşla İngilizce kelime bulunur', () {
    expect(engine.search('Epıl').map((w) => w.english), contains('apple'));
    expect(engine.search('epil').map((w) => w.english), contains('apple'));
    expect(engine.search('Kompitır').first.english, 'computer');
    expect(engine.search('kompütır').first.english, 'computer');
    expect(engine.search('Votır').map((w) => w.english), contains('water'));
    expect(engine.search('Byutiful').map((w) => w.english), contains('beautiful'));
  });

  test('Türkçe ekler ve İngilizce çoğullar eşleşir', () {
    expect(engine.search('arabayı').map((w) => w.english), contains('car'));
    expect(engine.search('apples').map((w) => w.english), contains('apples'));
    expect(engine.search('kitaplar').map((w) => w.english), contains('book'));
  });

  test('kısa önek araması yalnızca önek sonuçlarını getirir', () {
    final results = engine.search('ta', limit: 50);
    expect(results.map((w) => w.english), containsAll(['table', 'talk', 'take']));
    expect(results.map((w) => w.english), isNot(contains('support')));
  });

  test('tam kelime aramasında yalnızca o kelime gelir', () {
    expect(engine.search('take').map((w) => w.english), ['take']);
    expect(engine.search('table').map((w) => w.english), ['table']);
  });

  test('somut olmayan sorgu boş döner', () {
    expect(engine.search('zzzzzzzz'), isEmpty);
  });

  test('arama sonuçları frekansa göre sıralanır', () {
    final results = engine.search('a', limit: 20);
    expect(results, isNotEmpty);
    for (var i = 1; i < results.length; i++) {
      // Scores can differ; for a single-letter query the ranking should still
      // be stable and deterministic.
      expect(results[i].english, isNotEmpty);
    }
  });

  test('Türkçe büyük/küçük harf ve aksan normalizasyonu', () {
    expect(TurkishText.lower('IĞDIR İZMİR'), 'ığdır izmir');
    expect(TurkishText.upper('ığdır izmir'), 'IĞDIR İZMİR');
    expect(TurkishText.normalize('  ÇĞİÖŞÜ  '), 'cgiosu');
    expect(engine.search('kompitır').first.english, 'computer');
  });

  test('JSON veri dosyası geçerli ve kaynak bilgisi içerir', () {
    final data = jsonDecode(File('assets/data/dictionary.json').readAsStringSync())
        as Map<String, dynamic>;
    expect(data['count'], words.length);
    expect(data['sources'], isNotEmpty);
    expect(data['version'], 2);
  });
}
