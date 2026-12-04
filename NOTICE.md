# Kaynaklar, Atıflar ve Veri Lisansları

Kelime Dünyası kaynak kodu MIT lisanslıdır. Uygulamayla birlikte dağıtılan
sözlük verisi aşağıdaki kaynaklardan türetilmiştir ve ilgili lisanslara tabidir.
Uygulama içindeki **Ayarlar → Gizlilik, kaynaklar ve hakkında** ekranında da
bu atıflar gösterilir.

## Sözlük verisi

### New General Service List 1.2

- Kullanım: Çocuklar için temel İngilizce kelime seçimi ve CEFR/NGSL seviye
  bilgisi.
- Lisans: Creative Commons Attribution-ShareAlike 4.0 (CC BY-SA 4.0).
- Kaynak: https://www.newgeneralservicelist.com/new-general-service-list

### English Wiktionary / EnglishPractice derlemesi

- Kullanım: Türkçe karşılıklar, kelime türleri ve büyük ölçüde IPA verisi.
- Kaynak depo: https://github.com/recepyagmur/EnglishPractice
  (depo kodu MIT; sözlük verisi CC BY-SA 4.0 olarak belirtilmiştir).
- İlgili veri kaynağı: English Wiktionary, https://en.wiktionary.org/
- Lisans: Creative Commons Attribution-ShareAlike 4.0 (CC BY-SA 4.0).
- Bu projede veri; çocuk dostu filtreleme, okunuş üretimi, anlam ayrıştırma ve
  örnek cümle eşleştirmesiyle yeniden işlenmiştir.

### azer/english-turkish-dictionary-db

- Kullanım: Genişletilmiş İngilizce–Türkçe kelime listesi (kullanıcı isteğiyle).
- Kaynak: https://github.com/azer/english-turkish-dictionary-db
  (200.307 İngilizce kelime / 535.911 Türkçe karşılık; 1.460.672 eşleşme).
- Depoda bir lisans dosyası bulunmamaktadır. Bu nedenle ticari dağıtımdan
  önce kaynak sahibinden/lisans bilgisinden doğrulama yapılmalıdır.
- Bu projede yalnızca yaygın/Common Usage ve genel İngilizce kelimeler
  filtrelenerek, çocuk dostu olmayan içerik ayıklanarak kullanılmıştır.
  IPA CMUdict’ten, Türkçe okunuşlar bu projeden gelir; örnek cümleler
  Tatoeba’dan güvenli eşleşme bulunduğunda eklenir.

### Carnegie Mellon University Pronouncing Dictionary (CMUdict)

- Kullanım: Eksik IPA kayıtlarının tamamlanması.
- Lisans: CMUdict’in BSD benzeri lisansı.
- Kaynak: https://github.com/cmusphinx/cmudict

### Tatoeba Projesi

- Kullanım: 12.335 kelime için İngilizce örnek cümle ve Türkçe çevirisi.
- Lisans: Creative Commons Attribution 2.0 France (CC BY 2.0 FR).
- Kaynak: https://tatoeba.org/ ve OPUS Tatoeba en-tr derlemesi
  (https://opus.nlpl.eu/).
- Atıf: Örnek cümleler Tatoeba Projesi’ne aittir. Uygulama içinde kelime
  kartlarında “Tatoeba” etiketi ve Hakkında ekranında atıf bulunur.
- 284 örnek cümle bu proje için özgün olarak yazılmıştır.
- 7.931 genişletilmiş kelimede güvenli örnek bulunmadığı için örnek
  gösterilmemektedir; uydurma örnek üretilmemiştir.

### Türkçe okunuşlar

Türkçe yaklaşık okunuşlar ve alternatif telaffuz arama anahtarları bu proje
için üretilmiştir. Bunlar gerçek fonetik transkripsiyon değil, çocukların
kelimeyi Türkçe harflerle yaklaşık olarak okuyabilmesi için hazırlanmış
yardımcı metinlerdir. IPA alanı ayrıca ve gerçek fonetik gösterim olarak
sunulur.

## Yazı tipleri

- **Baloo 2** — SIL Open Font License 1.1. Tam metin:
  `assets/licenses/Baloo2-OFL.txt`
- **Nunito** — SIL Open Font License 1.1. Tam metin:
  `assets/licenses/Nunito-OFL.txt`

## Üçüncü taraf yazılım

- Flutter ve Dart (BSD-3-Clause)
- sqflite (BSD-2-Clause)
- provider (MIT)
- shared_preferences (BSD-3-Clause)
- flutter_tts (MIT)
- speech_to_text (MIT)
- path (BSD-3-Clause)

Paketlerin tam lisans metinleri uygulama içindeki
`showLicensePage` ekranından görüntülenebilir.

## Veri lisansı özeti

Sözlük verisi (kelime listesi, Türkçe anlamlar, IPA, okunuşlar, örnek
cümleler ve türetilmiş arama anahtarları) **CC BY-SA 4.0** koşulları altında
paylaşılabilir. Kaynak kodu MIT lisanslıdır. Veriyi yeniden dağıtırken bu
NOTICE dosyasını ve ilgili lisansları koruyun.
