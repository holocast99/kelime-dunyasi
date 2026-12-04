# Veri Üretim Yardımcıları

Bu klasör, `assets/data/dictionary.json` ve `assets/db/dictionary.db` dosyalarını
üretmek için kullanılan araçları içerir.

## Gerekli dış girdiler

- `%TEMP%\vocab\A1.json ... C1.json` — `recepyagmur/EnglishPractice` seviye sözlükleri
- `%TEMP%\top3000.json` — NGSL frekans listesi
- `%TEMP%\opus\Tatoeba.en-tr.en` / `.tr` — OPUS Tatoeba cümle çiftleri
- `%TEMP%\cmudict.dict` — CMU Pronouncing Dictionary
- `%TEMP%\en20k.txt` — Google 20.000 İngilizce kelime frekans listesi
- `%TEMP%\azerjson\dictionary.json` — `azer/english-turkish-dictionary-db` JSON çıktısı
- `%TEMP%\base_2147.json` — 1.0.0 sürümünün çekirdek 2.147 kelimelik verisi
  (`git show v1.0.0:assets/data/dictionary.json` ile alınabilir)

## Çekirdek sözlük

1. `build_final_candidates.py`
2. `build_examples_final.py`
3. `build_dictionary.py` (özgün cümleleri ve veri tabanını üretir)
4. `make_icons.py` (Android launcher ikonları)

## Genişletme (2.000 → 20.000+)

1. `expand_azer.py` — azer kaynağını 20k frekans listesi ve CMU ile birleştirir,
   çocuk dostu filtre uygular, `%TEMP%\azer_new.json` üretir.
2. `expand_examples.py` — Tatoeba’dan güvenli örnek cümlesi bulunan kelimeleri
   seçer, `%TEMP%\azer_examples.json` üretir.
3. `merge_dictionary.py` — çekirdek 2.147 kelimeyi korur, genişletmeyi ekler,
   IPA/okunuş üretir, SQLite ve JSON çıktılarını yazar.

`check_search.dart`, üretilen JSON üzerinde hızlı arama duman testi yapar.

## Notlar

- Çekirdek kelimelerin ID’leri korunur; favoriler güncelleme sonrası yaşar.
- Genişletme kelimelerinde güvenli örnek yoksa `example_en` boş kalır; Flutter
  detay ekranı bu kelimelerde örnek kartını gizler.
- azer deposunda açık lisans dosyası yoktur; ticari dağıtım öncesi lisans
  doğrulaması gerekir. Ayrıntılar `../NOTICE.md`.
- Tatoeba CC BY 2.0 FR, Wiktionary/NGSL CC BY-SA 4.0, CMUdict BSD benzeri.
