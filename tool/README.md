# Veri Üretim Yardımcıları

Bu klasör, `assets/data/dictionary.json` ve `assets/db/dictionary.db` dosyalarını
yeniden üretmek için kullanılan Python/Dart araçlarını içerir.

## Gerekli dış girdiler

Veri üretiminin tamamı bu depoya sığmadığı için bazı ara dosyalar `%TEMP%`
altında beklenir:

- `%TEMP%\vocab\A1.json`, `A2.json`, `B1.json`, `B2.json`, `C1.json`
  — `recepyagmur/EnglishPractice` deposundan alınan seviye sözlükleri.
- `%TEMP%\top3000.json` — aynı depodaki NGSL frekans listesi.
- `%TEMP%\opus\Tatoeba.en-tr.en` ve `.tr` — OPUS Tatoeba en-tr cümle çiftleri.
- `%TEMP%\cmudict.dict` — CMU Pronouncing Dictionary.
- `google10k.txt` — örnek cümle seçiminde kullanılan frekans listesi.

## Sıra

1. `build_final_candidates.py`
   Seviye dosyalarından çocuk dostu filtreyle kelime adaylarını üretir,
   `final_candidates.json` yazar.
2. `build_examples_final.py`
   Tatoeba cümleleri arasından her kelimeye uygun örneği seçer,
   `final_examples.json` yazar.
3. `build_dictionary.py`
   `custom_examples.py` içindeki özgün cümleleri uygular; anlamları, IPA’yı,
   Türkçe okunuşları ve alternatifleri üretir; JSON ve SQLite çıktılarını yazar.
4. `make_icons.py`
   Android adaptive/legacy launcher ikonlarını üretir.

`check_search.dart`, üretilen JSON üzerinde hızlı arama duman testi yapar.

## Not

Tatoeba cümleleri CC BY 2.0 FR, Wiktionary/NGSL verisi CC BY-SA 4.0,
CMUdict BSD benzeri lisanslıdır. Ayrıntılar `../NOTICE.md` dosyasındadır.
