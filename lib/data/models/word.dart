import 'dart:convert';

import '../../core/utils/turkish_text.dart';

class Meaning {
  const Meaning({required this.turkish, required this.pos});

  final String turkish;
  final String pos;

  factory Meaning.fromMap(Map<String, Object?> map) {
    return Meaning(
      turkish: (map['turkish'] as String?) ?? '',
      pos: (map['pos'] as String?) ?? 'noun',
    );
  }

  Map<String, Object?> toJson() => {'turkish': turkish, 'pos': pos};
}

class Word {
  const Word({
    required this.id,
    required this.english,
    required this.ipa,
    required this.reading,
    required this.altReadings,
    required this.pos,
    required this.posAll,
    required this.meanings,
    required this.exampleEn,
    required this.exampleTr,
    required this.exampleSource,
    required this.rank,
    required this.popular,
  });

  final int id;
  final String english;
  final String ipa;
  final String reading;
  final List<String> altReadings;
  final String pos;
  final List<String> posAll;
  final List<Meaning> meanings;
  final String exampleEn;
  final String exampleTr;
  final String exampleSource;
  final int rank;
  final bool popular;

  String get displayEnglish => english.toUpperCase();

  String get primaryTurkish =>
      meanings.isNotEmpty ? meanings.first.turkish : '';

  String get shortTurkish =>
      TurkishText.shorten(primaryTurkish, max: 56);

  String get posLabelEn => partOfSpeechLabelEn(pos);

  String get posLabelTr => partOfSpeechLabelTr(pos);

  factory Word.fromMap(
    Map<String, Object?> map, {
    List<Meaning> meanings = const [],
  }) {
    List<String> decodeList(Object? value) {
      if (value is String && value.isNotEmpty) {
        try {
          final decoded = jsonDecode(value);
          if (decoded is List) {
            return decoded.map((e) => e.toString()).toList(growable: false);
          }
        } catch (_) {
          // Fall through to the comma-separated fallback.
        }
        return value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      }
      return const [];
    }

    return Word(
      id: (map['id'] as num).toInt(),
      english: (map['english'] as String?) ?? '',
      ipa: (map['ipa'] as String?) ?? '',
      reading: (map['reading'] as String?) ?? '',
      altReadings: decodeList(map['alt_readings']),
      pos: (map['pos'] as String?) ?? 'noun',
      posAll: decodeList(map['pos_all']),
      meanings: meanings,
      exampleEn: (map['example_en'] as String?) ?? '',
      exampleTr: (map['example_tr'] as String?) ?? '',
      exampleSource: (map['example_source'] as String?) ?? '',
      rank: (map['rank'] as num?)?.toInt() ?? 9999,
      popular: ((map['popular'] as num?)?.toInt() ?? 0) == 1,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'english': english,
        'ipa': ipa,
        'reading': reading,
        'alt_readings': altReadings,
        'pos': pos,
        'pos_all': posAll,
        'meanings': meanings.map((m) => m.toJson()).toList(growable: false),
        'example_en': exampleEn,
        'example_tr': exampleTr,
        'example_source': exampleSource,
        'rank': rank,
        'popular': popular,
      };

  static Word fromJson(Map<String, Object?> json) {
    final meaningsJson = (json['meanings'] as List?) ?? const [];
    return Word(
      id: (json['id'] as num).toInt(),
      english: (json['english'] as String?) ?? '',
      ipa: (json['ipa'] as String?) ?? '',
      reading: (json['reading'] as String?) ?? '',
      altReadings: ((json['alt_readings'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(growable: false),
      pos: (json['pos'] as String?) ?? 'noun',
      posAll: ((json['pos_all'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(growable: false),
      meanings: meaningsJson
          .whereType<Map>()
          .map((m) => Meaning.fromMap(Map<String, Object?>.from(m)))
          .toList(growable: false),
      exampleEn: (json['example_en'] as String?) ?? '',
      exampleTr: (json['example_tr'] as String?) ?? '',
      exampleSource: (json['example_source'] as String?) ?? '',
      rank: (json['rank'] as num?)?.toInt() ?? 9999,
      popular: json['popular'] == true || json['popular'] == 1,
    );
  }
}

String partOfSpeechLabelEn(String pos) {
  switch (pos) {
    case 'noun':
      return 'NOUN';
    case 'verb':
      return 'VERB';
    case 'adjective':
      return 'ADJECTIVE';
    case 'adverb':
      return 'ADVERB';
    case 'pronoun':
      return 'PRONOUN';
    case 'preposition':
      return 'PREPOSITION';
    case 'conjunction':
      return 'CONJUNCTION';
    case 'determiner':
      return 'DETERMINER';
    case 'number':
      return 'NUMBER';
    case 'interjection':
      return 'INTERJECTION';
    default:
      return pos.toUpperCase();
  }
}

String partOfSpeechLabelTr(String pos) {
  switch (pos) {
    case 'noun':
      return 'İSİM';
    case 'verb':
      return 'FİİL';
    case 'adjective':
      return 'SIFAT';
    case 'adverb':
      return 'ZARF';
    case 'pronoun':
      return 'ZAMİR';
    case 'preposition':
      return 'EDAT';
    case 'conjunction':
      return 'BAĞLAÇ';
    case 'determiner':
      return 'BELİRTEÇ';
    case 'number':
      return 'SAYI';
    case 'interjection':
      return 'ÜNLEM';
    default:
      return TurkishText.upper(pos);
  }
}
