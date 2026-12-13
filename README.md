# YakıtBul

Türkiye'de il/ilçe bazlı güncel akaryakıt fiyatlarını marka marka karşılaştıran,
yakındaki istasyonları haritada gösteren ve araç bilgilerini kaydeden mobil uygulama.

> Durum: **Çalışan MVP**. 4 marka, 82 bölge, 973 ilçe ve 2.000'den fazla gerçek
> fiyat kaydı ile geliyor. Shell ilçe bazlı, diğer markalar il bazlı fiyat yayınlıyor.
>
> GitHub: <https://github.com/demirkan-lab/yakitbul>  
> Test APK: <https://github.com/demirkan-lab/yakitbul/releases/tag/test-1.0.4>  
> Web: <https://demirkan-lab.github.io/yakitbul-privacy/>  
> Gizlilik: <https://demirkan-lab.github.io/yakitbul-privacy/privacy-policy.html>

> **Önemli:** Android/Gradle, proje yolunda Türkçe karakter kabul etmez.
> Bu yüzden proje `yakitbul` (ASCII) klasöründe tutulmalıdır. Eski `yakıtbul`
> klasörünü kullanmayın; yeni klasöre geçtikten sonra silinebilir.

## Neler var?

- 81 il + İstanbul Avrupa/Anadolu olmak üzere 82 bölge
- **973 ilçe** ve ilçe seçici
- Opet, Petrol Ofisi, Aytemiz ve **Shell** için benzin, motorin ve LPG fiyatları
- Shell'de ilçe bazlı fiyat; diğer markalarda il fiyatı ve bunun kartlarda açıkça belirtilmesi
- En düşük fiyat / tüm firmalar sıralaması
- İl/ilçe seçici ve marka arama
- Favori markalar (cihazda saklanır)
- Yakıt maliyeti hesaplama
- **Yakındaki istasyonlar:** harita + liste, km mesafesi ve yol tarifi
- Fiyat verisi olmayan markaların istasyonları da listede/haritada
- **Favori istasyonlar** ve “Favori istasyonlar” filtresi
- **Fiyat değişim takibi:** son zam/indirimleri ana ekranda gösterir
- **Fiyat değişim bildirimleri:** seçili bölge için arka planda 3 saatte bir kontrol
- **Depo dolum ve gidiş-dönüş** maliyeti hesaplama
- **Araç profili:** plaka, marka/model, muayene ve sigorta tarihleri
- **Muayene/sigorta hatırlatıcıları:** 30, 7 ve 0 gün kala yerel bildirim
- **Yakıt fişleri:** kameradan/galeriden fotoğraf, not ve yerel arşiv
- **Kaza tutanağı:** kaza, karşı taraf ve sigorta bilgilerini yerel kayıt
- **Ayarlar:** açık/koyu tema, 5 tema rengi
- **Paylaş ve değerlendir:** uygulamayı paylaşma ve Play Store puanlama
- Fiyat detay ekranı ve kaynak bilgisi
- Çevrimdışı çalışan JSON veri paketi

## Ekran görüntüsü

`npm run preview:web` çalışırken `preview/mobile.html` dosyasını tarayıcıda
açarak 390 × 844 mobil önizlemeyi görebilirsiniz.

## Hızlı başlangıç

Gereksinimler: Flutter 3.47+, Node.js 20+.

```bash
flutter pub get
npm install
npm run districts:build     # data/districts.json (gerekirse)
npm run stations:build      # data/stations.json (PBF varsa)
npm run fetch:prices        # data/prices.json
flutter run -d chrome
```

Android APK:

```bash
flutter build apk --release
```

GitHub'a push ettikten sonra **Actions → Android APK → Run workflow** ile de
APK üretebilirsiniz. Fiyatlar GitHub Actions zamanlayıcısıyla günde 3 kez
güncellenir (`refresh-prices.yml`).

> Not: Şu anki APK geliştirme (debug) anahtarıyla imzalıdır; test için uygundur,
> Play'e yüklemek için kendi release keystore'unuzu oluşturmanız gerekir.

Web önizleme:

```bash
flutter build web --release
npm run preview:web
# http://127.0.0.1:8080
```

## Veri toplama

`npm run fetch:prices`, aşağıdaki kaynaklardan veriyi çekip `data/prices.json` dosyasını üretir:

| Marka | Kaynak | Kapsam |
|---|---|---|
| Opet | `api.opet.com.tr/api/fuelprices/allprices` | 82 bölge, benzin + motorin |
| Petrol Ofisi | `petrolofisi.com.tr/akaryakit-fiyatlari` | 82 bölge, benzin + motorin + LPG |
| Aytemiz | `aytemiz.com.tr/akaryakit-fiyatlari/benzin-fiyatlari` | 82 bölge, benzin + motorin |
| Shell | `pompafiyat.turkiyeshell.com/api/Public/prices` | 451 ilçe, benzin + motorin + LPG; il medyanı fallback |

İlçe adları/koordinatları için TurkiyeAPI ve Open Admin Data (CC BY 4.0),
istasyonlar için OpenStreetMap/Geofabrik (ODbL) kullanılır. 12.228 istasyon
`data/stations.json` içinde yerel olarak gelir; uygulama çalışırken Overpass’e
bağımlı değildir. Ayrıntılar `docs/data-sources.md`.

Fiyatlar markaların **tavsiye edilen** fiyatlarıdır. İstasyon pompa fiyatı
farklı olabilir; uygulama bunu her ekranda belirtir.

Veri kaynağı başarısız olursa betik önceki kaydı korur ve `sources` alanında
`stale: true` olarak işaretler.

### Uygulama güncel veriyi nereden alır?

Uygulama sırasıyla şunları dener:

1. `PRICES_URL` ile verilen uzak JSON (GitHub raw / kendi sunucunuz)
2. Cihazda önbelleğe alınmış son başarılı JSON
3. Paket içindeki `data/prices.json`

Böylece GitHub Actions fiyatları güncellediğinde, uygulama yeni sürüm
yayınlanmadan güncel veriyi çeker. Uzak adres tanımlanmazsa paket verisi kullanılır.

Yerel çalıştırmada uzak veriyi test etmek için:

```bash
flutter run -d chrome \
  --dart-define=PRICES_URL=https://raw.githubusercontent.com/demirkan-lab/yakitbul/main/data/prices.json
```

GitHub Actions APK iş akışı bu adresi otomatik olarak repo bilgisinden üretir.
Kendi alan adınız varsa aynı değişkenle özel bir URL de verebilirsiniz.

### Arka plan fiyat bildirimleri

Ayarlar’daki **Fiyat değişim bildirimleri** açıldığında uygulama, Android
WorkManager ile yaklaşık 3 saatte bir `PRICES_URL` adresini denetler. Yalnızca
seçili il/ilçedeki değişimler bildirilir. Uygulamanın en son gördüğü veri
başlangıç noktası kabul edilir; ondan önceki değişimler toplu bildirilmez. Pil
optimizasyonu yapan üreticiler bu görevi geciktirebilir; Android ayarlarından
YakıtBul’a “sınırsız” pil izni verilebilir.

> Bildirimlerin çalışması için APK’nın `PRICES_URL` ile derlenmiş olması gerekir.
> `flutter build apk` komutunu parametresiz çalıştırırsanız uygulama çevrimdışı
> paket verisiyle çalışır ve bu ayar “canlı fiyat adresi tanımlı değil” diyerek
> kapalı kalır.

> `raw.githubusercontent.com` adresi yalnızca **public** repo'larda herkese açıktır.
> Repo private ise JSON'u public bir endpoint'e (GitHub Pages, Supabase Storage,
> Cloudflare R2 vb.) taşıyın.

### Önemli sınırlar

- Türkiye'de istasyon bazlı, resmî ve ücretsiz bir canlı fiyat API'si yok.
- Shell 451 ilçe için fiyat yayınlıyor; diğer markalar il bazlı. İlçe seçiliyken
  Shell’in o ilçede ilgili yakıt kaydı yoksa fiyat gösterilmez. İl medyanı yalnızca
  “Tüm ilçeler” görünümünde kullanılır (ör. Erbaa Shell LPG).
- Opet ve Aytemiz LPG fiyatı yayınlamıyor; LPG'de Petrol Ofisi ve Shell verisi var.
- İstasyonlar OpenStreetMap/Geofabrik verisinden yerel olarak gelir; bazı
  bölgelerde eksik veya eski olabilir. Seçili ilçedeki tüm kayıtlı istasyonlar
  gösterilir; arama yarıçapı isteğe bağlı daraltılabilir. Eksik gördüğün
  bölgelerde “Google Maps'te tüm istasyonları gör” bağlantısı kullanılabilir.
- Harita karoları OpenStreetMap'in public tile servisinden gelir. Yüksek trafikte
  kendi tile sağlayıcınıza geçin (OSM tile usage policy).
- Yakındaki istasyonlar için konum izni isteğe bağlıdır; verilmezse ilçe merkezi
  kullanılır.
- Kaynak sitelerin yapısı değişirse betiğin güncellenmesi gerekir.
- Ticari kullanımdan önce kaynakların kullanım koşullarını ve marka haklarını kontrol et.

## Proje yapısı

```
lib/
  main.dart                  # Uygulama girişi
  app.dart                   # MaterialApp + tema
  models/price_data.dart     # Fiyat/il/ilçe modelleri
  models/station.dart        # İstasyon modeli
  models/vehicle.dart        # Araç modeli
  models/fuel_receipt.dart   # Yakıt fişi modeli
  models/accident_report.dart# Kaza tutanağı modeli
  data/price_repository.dart # JSON yükleyici + cache
  services/station_service.dart # Yerel istasyon verisi + konum
  services/notification_service.dart # Muayene/sigorta ve fiyat bildirimleri
  services/price_alert_service.dart  # WorkManager arka plan fiyat kontrolü
  services/receipt_service_io.dart   # Fiş fotoğrafı saklama
  services/accident_service.dart     # Kaza kayıtları
  state/app_state.dart       # Seçimler, favoriler, araç, tema
  screens/                   # Fiyatlar, istasyonlar, hesaplama, profil, ayarlar, fişler, tutanak
  widgets/                   # Kartlar, il/ilçe seçici, detaylar
  theme/                     # Renkler, tema ve renk seçenekleri
  utils/format.dart          # TR fiyat/tarih biçimlendirme
scripts/
  build-districts.mjs        # 973 ilçe + koordinat üretimi
  build-stations.mjs         # OSM PBF -> 12.228 istasyon
  fetch-prices.mjs           # Fiyat toplama + normalizasyon
  serve-web.mjs              # build/web önizleme sunucusu
  make-icon.mjs              # Uygulama ikonu üretimi
  make-store-assets.mjs      # Play mağaza görselleri
data/prices.json             # Üretilen fiyat/il/ilçe verisi (asset)
data/districts.json          # İlçe adları + koordinatlar
data/stations.json           # Yerel istasyon verisi (asset)
assets/                      # İkon ve mağaza grafiği
test/price_data_test.dart    # Model testleri
docs/
  privacy-policy.md          # Play Store gizlilik politikası taslağı
  play-store-checklist.md    # Yayın kontrol listesi
  data-sources.md            # Kaynak ve lisans notları
  release-signing.md         # Keystore / AAB talimatları
```

## Yol haritası

1. Fiyat geçmişi ve grafikler
2. Kullanıcı doğrulamalı istasyon fiyatı bildirimi
3. Kendi tile sunucusu / daha yüksek trafik için harita altyapısı
4. Play release keystore ve AAB

## GitHub'a yükleme

Repo ve ilk commit hazır bekliyor (dosyalar stage'de). Kendi kimliğinle commit edip
GitHub'a gönderebilirsin:

```bash
git config user.name "Adın Soyadın"
git config user.email "github-epostan@example.com"
git commit -m "YakıtBul 1.0.4"
git remote add origin https://github.com/demirkan-lab/yakitbul.git
git push -u origin main
```

> APK dosyaları `.gitignore` ile repo dışında tutulur; dağıtım için **GitHub
> Releases** veya Actions artifact’ı kullanılmalıdır.

Push sonrası:

- **Actions → Android APK → Run workflow** ile test APK'sı üretilir. Bu APK
  `PRICES_URL` ile derlendiği için fiyat değişim bildirimleri etkin olur.
- **Actions → Fiyatları Güncelle** elle çalıştırılabilir; zamanlayıcı günde 3 kez
  çalışır.
- Play yayını için önce `docs/release-signing.md` adımlarını uygula.

## Yasal not

Bu proje bir bilgilendirme uygulamasıdır; resmî bir kurum uygulaması değildir.
Marka adları yalnızca fiyat karşılaştırması amacıyla kullanılmaktadır. Marka
logoları, izin alınmadan kullanılmamalıdır. Ayrıntılar için `docs/` klasörüne bakın.
