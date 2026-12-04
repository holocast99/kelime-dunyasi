# Test Raporu

Tarih: 4 Aralık 2026

## 1. Otomatik testler

Komut:

```bash
flutter test
```

Sonuç: **21/21 test geçti.**

| Test dosyası | Kapsam | Sonuç |
|---|---|---|
| `test/search_engine_test.dart` | Çift yönlü arama, Türkçe okunuş, fuzzy eşleştirme, ek/çoğul toleransı, veri bütünlüğü | Geçti |
| `test/keyboard_layout_test.dart` | TR Q 32 tuş/İ-I ayrımı, EN QWERTY 26 tuş | Geçti |
| `test/home_widget_test.dart` | 1280×800 yatay, 800×1280 dikey, 480×900 dar ekran; yazma, silme, dil değiştirme, arama, detay açma, taşma kontrolü | Geçti |
| `test/history_widget_test.dart` | Geçmiş ekranı ve kayıt gösterimi | Geçti |
| `test/screen_widget_test.dart` | Favoriler, Ayarlar, Hakkında/Kaynaklar ekranları | Geçti |

Kod analizi:

```bash
dart analyze lib
```

Sonuç: **0 hata, 0 uyarı** (yalnızca `withOpacity` deprecation gibi bilgi
seviyesinde öneriler).

### Öne çıkan arama doğrulamaları

- `apple` → APPLE / elma
- `elma` → APPLE / elma
- `Epıl` → APPLE / elma
- `Kompitır` → COMPUTER / bilgisayar
- `Votır` → WATER / su
- `araba` → CAR / araba
- `arabayı` → CAR / araba
- `apples` → APPLES (tam kayıt; yoksa APPLE kökü)
- `kitaplar` → BOOK
- Geçersiz `zzzzzzzz` → sonuç yok

## 2. Veri doğrulaması

- Kelime sayısı: **20.526**
- Anlam sayısı: **67.690**
- Özgün örnek cümle: 284
- Tatoeba örnek cümlesi: 12.324
- Geçersiz Türkçe okunuş: **0**
- Geçersiz IPA biçimi: **0**
- Her kelimede en az bir Türkçe anlam, IPA ve okunuş var.
- Ayrıntılı rapor: `docs/VERI_RAPORU.md`

## 3. Android emülatör testleri

Cihaz: Android 36 (Google APIs) tablet emülatörü

- 2.147 kelimelik eski veritabanından 20.526 kelimelik yeni veritabanına yükseltme; favori ve geçmiş koruma testi.
- “ta” önek araması: TAKE, TABLE, TAX, TALK; SUPPORT sonucu yok.
- “take” tam kelime araması: yalnızca TAKE.

- Fiziksel çözünürlük: 2560×1600, 320 dpi (1280×800 mantıksal)
- Yatay test: 2560×1600
- Dikey test: `wm size 1600x2560`

### Doğrulanan akışlar

- Release APK kurulumu ve açılışı.
- Özel 3D klavyenin görünmesi, harf girişi, geri silme, boşluk ve dil değiştirme.
- TR Q ve English QWERTY düzenleri; Türkçe karakterler.
- “APPLE” yazımı → tek sonuç → detay ekranı.
- Detayda büyük İngilizce kelime, Türkçe anlam, IPA, Türkçe okunuş, örnek cümle.
- Favorilere ekleme; uygulama yeniden başlatıldıktan sonra favorinin korunması.
- Arama geçmişinin SQLite’ta saklanması ve geçmiş ekranında görünmesi.
- Ayarlar paneli; TR/EN, US/UK, tuş sesi, dokunsal geri bildirim.
- Gizlilik/kaynaklar ekranı.
- Android TTS ile İngilizce seslendirme: Google TTS `en-US` sentez isteği ve
  tamamlanma logları doğrulandı.
- Mikrofon izni diyaloğu; TR konuşma tanıma servisinin `tr-TR` ile başlaması;
  konuşma olmadığında hata durumunun işlenmesi.
- Status bar’ın immersive moda geri dönmesi.
- Yatay ve dikey yönlerde taşma/çökme yok.

### Fiziksel cihazda ayrıca test edilmesi önerilenler

- Cihazın kendi TTS ses paketleriyle US/UK ve TR telaffuz kalitesi.
- Cihazın konuşma tanıma servisine göre çevrimdışı/online sesli arama.
- Farklı tablet üreticilerinin ekran kesimleri ve yeniden boyutlandırma
  davranışları.
- Mağaza dağıtımı öncesi kendi release keystore’u ile imzalama.

## 4. Sınırlamalar

- Emülatörde gerçek mikrofon sesi beslenemediği için “konuşulan kelimenin
  doğru metne çevrilmesi” uçtan uca fiziksel sesle test edilemedi. Konuşma
  tanıma servisi başlatma/izin/hata yolları test edildi.
- Örnek cümlelerin 12.324 tanesi Tatoeba’dan alınmıştır; bazı cümlelerin
  Türkçe çevirileri topluluk katkısı olduğu için cihaz üzerinde son bir dil
  kontrolü yapılması önerilir.
- APK debug anahtarıyla imzalanmış release derlemesidir.
