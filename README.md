# Kelime Dünyası

Çocuklar için tasarlanmış, **özel 3D klavyeli**, sesli ve tamamen çevrimdışı çalışan İngilizce–Türkçe sözlük.

- Android tablet öncelikli; yatay ve dikey ekranı destekler.
- Android’in sistem klavyesi kullanılmaz. Tüm yazı girişi uygulamanın kendi 3D oyuncak klavyesiyle yapılır.
- Sözlük verisi yerel SQLite veritabanında tutulur; arama, favoriler ve geçmiş cihazda çalışır.
- Reklam, hesap, kişisel veri toplama ve gereksiz internet bağlantısı yoktur.

## APK

Hazır APK:

```
dist/KelimeDunyasi-1.1.0.apk
SHA256: 2A14EB140F461B9819E8CA36BE65523002EDE49406692D1DC5D4E60B5224571D
```

- GitHub deposu: https://github.com/holocast99/kelime-dunyasi
- Sürüm sayfası: https://github.com/holocast99/kelime-dunyasi/releases/tag/v1.1.0
- Doğrudan APK: https://github.com/holocast99/kelime-dunyasi/releases/download/v1.1.0/KelimeDunyasi-1.1.0.apk

> APK, son release derlemesinden sonra değişirse `dist/SHA256.txt` dosyasını
> yeniden üretin.

Kurulum (USB hata ayıklama açık bir Android tablet):

```bash
adb install -r dist/KelimeDunyasi-1.1.0.apk
```

APK doğrudan dosya yöneticisiyle de kurulabilir. İlk açılışta sözlük veritabanı cihazın uygulama alanına kopyalanır. Mikrofon izni yalnızca ilk sesli aramada istenir.

> Not: APK, bu projede debug anahtarı ile imzalanmış release derlemesidir. Tablete kurulabilir; Google Play’e yüklemek için kendi release keystore’unuzla imzalamalısınız.

## Özellikler

### 3D klavye

- Türkçe Q (29 harf + Q, W, X; `Ğ Ü Ş İ Ö Ç` dahil) ve English QWERTY.
- Her tuş için ayrı 3D yüz, daha koyu taban, yumuşak gölge, parlak üst yüzey.
- Tuşa basınca aşağı hareket eden yay animasyonu.
- Büyük harf/karakter etiketleri, geniş dokunma alanları.
- TR/EN dil anahtarı, mikrofon, büyük boşluk, geri silme, Enter ve Ara tuşları.
- İsteğe bağlı tuş sesi ve dokunsal geri bildirim (Ayarlar’dan kapatılabilir).
- Dikey/yatay tablette otomatik yeniden ölçeklenen tuşlar.

### Sözlük

- **20.550 kelime**, **67.770 Türkçe anlam**.
- İngilizce → Türkçe ve Türkçe → İngilizce çift yönlü arama.
- Çekirdek 2.147 kelimede tüm alanlar tamdır. Genişletilmiş 18.403 kelimede Türkçe karşılık, IPA ve okunuş bulunur; güvenli Tatoeba eşleşmesi bulunan 10.472 kelimede örnek cümle gösterilir. Örneği olmayan kelimelerde örnek kartı gizlenir; uydurma cümle üretilmez.

Her kelimede:
  - İngilizce yazım ve kelime türü (noun/verb/adjective/…)
  - Türkçe anlam(lar)
  - IPA fonetik gösterimi
  - Türkçe harflerle yaklaşık okunuş
  - Alternatif telaffuz arama anahtarları
  - Özgün veya Tatoeba kaynaklı İngilizce örnek cümle + Türkçe çeviri
- Türkçe ekleri ve İngilizce çoğulları normalize eden arama; yazım/okunuş için Levenshtein ve fonetik eşleştirme.
- “Epıl” → APPLE, “Kompitır” → COMPUTER, “Araba” → CAR gibi aramalar desteklenir.

### Ses

- Android Text-to-Speech ile İngilizce (US/UK) ve Türkçe seslendirme.
- Normal ve yavaş İngilizce telaffuz.
- Örnek cümle seslendirme.
- Seslendirme sırasında animasyonlu dalga çubuğu.
- Sesli arama: cihazın konuşma tanıma servisi üzerinden Türkçe/İngilizce; mikrofon yalnızca kullanıcı dokunduğunda açılır, kayıt saklanmaz.
- Cihazda ses paketi yoksa uygulama açıklayıcı bir mesaj gösterir.

### Favoriler ve geçmiş

- Kelime kartındaki kalp ile favorilere ekleme.
- Favoriler ekranı, hızlı kaldırma ve detaydan çıkarma.
- Son aramalar SQLite’ta saklanır; ana ekranda küçük çipler olarak ve ayrı geçmiş ekranında görünür.
- Geçmişi tek dokunuşla temizleme.

### Gizlilik

- İnternet izni (`INTERNET`) istenmez.
- Reklam SDK’sı, analitik ve hesap sistemi yoktur.
- Mikrofon yalnızca sesli arama ekranı açıkken kullanılır.
- Ses kaydı oluşturulmaz/saklanmaz.
- Favoriler ve geçmiş yalnızca cihazdaki SQLite veritabanında tutulur.

## Mimari

```
lib/
  main.dart / app.dart          Uygulama açılışı, servis kontrolü, tema
  core/
    theme/                      Renkler, tipografi, tema
    utils/turkish_text.dart      Türkçe büyük/küçük harf, normalizasyon, fonetik anahtar
    widgets/                    ToyButton, SoftCard, konuşma dalgası
    services/                   TTS ve konuşma tanıma sarmalayıcıları
  data/
    models/                     Word, Meaning, HistoryEntry
    store/                      SQLite ve masaüstü önizleme store’ları
    search/search_engine.dart   Skor tabanlı arama, fuzzy/phonetic eşleştirme
  features/
    home/                       Ana ekran, arama alanı, sonuçlar, karşılama
    keyboard/                   Tamamen özel 3D klavye ve düzenleri
    detail/                     Kelime detayı ve seslendirme butonları
    favorites/                  Favoriler ekranı
    history/                    Arama geçmişi
    settings/                   Ayarlar, gizlilik ve kaynaklar
    voice/                      Sesli arama diyaloğu
    startup/                    Animasyonlu açılış ekranı
  state/                        SettingsController, DictionaryController
assets/
  db/dictionary.db              Hazır SQLite sözlük (20.550 kelime)
  data/dictionary.json          Veri kaynağı/denetim kopyası
  fonts/                        Baloo 2 + Nunito (SIL OFL 1.1)
  licenses/                     Font lisansları
test/                           18 otomatik test
tool/                           Veri üretim yardımcıları
```

### Veritabanı

`assets/db/dictionary.db` ilk açılışta cihazın veritabanı dizinine kopyalanır. Tablolar:

- `words`: İngilizce, IPA, okunuş, kelime türleri, örnekler, arama sıralaması.
- `meanings`: Türkçe anlamlar ve türleri.
- `favorites`: cihazda favoriler.
- `history`: normalize edilmiş arama geçmişi.
- `app_meta`: sözlük sürümü ve kelime sayısı.

Şema yeni kelimeler eklenebilecek şekilde tasarlandı; uygulama katmanındaki `DictionaryStore` arayüzü ileride içe aktarma/ekleme için genişletilebilir.

## Derleme

```bash
flutter pub get
flutter test
flutter build apk --release
```

**Windows uyarısı:** Proje klasörü Türkçe karakter içeren bir yolda (`C:\X\sözlük`) ise Android Gradle release AOT adımı bu yolu okuyamaz. Debug derlemesi çalışabilir; release APK için projeyi ASCII bir yola (ör. `C:\X\sozluk_build`) kopyalayıp orada derleyin. Bu depodaki APK böyle üretildi. Android Studio’da proje yolunu ASCII tutmak en sağlıklısıdır.

## Paketler

- `sqflite` — yerel SQLite
- `path` — veritabanı yolu
- `shared_preferences` — ayarlar
- `flutter_tts` — Android TTS
- `speech_to_text` — sesli arama
- `provider` — durum yönetimi
- `flutter_lints` — kod kalitesi (dev)

## Veri kaynakları ve lisanslar

Ayrıntılı metin: [`NOTICE.md`](NOTICE.md)

Genişletme kaynağı kullanıcı isteğiyle `azer/english-turkish-dictionary-db` deposundan alınmıştır; depoda açık bir lisans dosyası bulunmamaktadır. Ticari dağıtımdan önce bu kaynağın lisansını doğrulayın.

- Kelime seçimi: New General Service List 1.2 (CC BY-SA 4.0)
- Türkçe karşılıklar ve IPA: English Wiktionary / `recepyagmur/EnglishPractice` derlemesi (depo MIT; veri CC BY-SA 4.0)
- Genişletilmiş kelime listesi: `azer/english-turkish-dictionary-db` (kullanıcı isteğiyle; depoda açık lisans yok, ticari dağıtım öncesi doğrulanmalı)
- IPA tamamlama: Carnegie Mellon University Pronouncing Dictionary (BSD benzeri)
- Örnek cümleler: Tatoeba Projesi (CC BY 2.0 FR) + bu proje için yazılmış özgün cümleler
- Yazı tipleri: Baloo 2 ve Nunito (SIL OFL 1.1)

Sözlük verisi CC BY-SA 4.0 kapsamındadır; kaynak kodu MIT lisanslıdır. Ayrıntılar `LICENSE` ve `NOTICE.md` dosyalarındadır.

## Testler

- `flutter test`: **21/21 geçti**
- Ayrıntılı otomatik + manuel test raporu: [`TEST_RAPORU.md`](TEST_RAPORU.md)
- Veri kalite raporu: [`docs/VERI_RAPORU.md`](docs/VERI_RAPORU.md)

## Bilinen sınırlamalar

- Genişletilmiş sözlükte 7.931 kelimenin güvenli örnek cümlesi henüz yoktur; bu kelimelerde örnek cümle kartı gösterilmez.
- Fiziksel Android tablette değil, Android 36 tablet emülatöründe test edildi (2560×1600, 320 dpi; yatay ve dikey).
- TTS sesleri cihazdaki yüklü ses paketlerine bağlıdır. Ses paketi yoksa uygulama bilgi mesajı gösterir.
- Konuşma tanıma, cihazın servisine göre çevrimdışı veya internetli çalışabilir. Uygulamada `INTERNET` izni yoktur; tanıma sistem servisinin kendi davranışı geçerlidir.
- APK debug anahtarıyla imzalanmıştır; mağaza dağıtımı için kendi keystore’unuzu kullanın.

## Ekran tasarımı notu

Sözlük ekranlarında fotoğraf, kelime resmi veya dekoratif illüstrasyon yoktur. Görsel dil; özel 3D klavye, tipografi, pastel renkler, yumuşak gölgeler ve animasyonlarla oluşturulmuştur.
