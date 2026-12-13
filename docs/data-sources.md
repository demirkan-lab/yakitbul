# Veri kaynakları ve lisans notları

Son kontrol: 13.12.2026

## Kullanılan kaynaklar

### 1. Opet

- Sayfa: <https://www.opet.com.tr/akaryakit-fiyatlari>
- JSON: <https://api.opet.com.tr/api/fuelprices/allprices>
- Güncelleme: Opet'in `lastupdate` ucu (ör. `11.12.2026`)
- Kapsam: 82 bölge (İstanbul Avrupa/Anadolu ayrı), benzin 95, motorin, gazyağı, kalorifer, fuel oil
- Uygulamada kullanılan: benzin 95, motorin
- Not: Opet LPG dağıtımı yapmıyor; LPG verisi yok.

### 2. Petrol Ofisi

- Sayfa: <https://www.petrolofisi.com.tr/akaryakit-fiyatlari>
- Yöntem: sunucu tarafında render edilen HTML tablosu
- Kapsam: 82 bölge, V/Max 95, V/Max Diesel, gazyağı, kalorifer, fuel oil, PO/gaz otogaz
- Uygulamada kullanılan: benzin 95, motorin, LPG
- Not: Tabloda KDV dahil ve hariç fiyat birlikte yer alıyor; uygulama KDV dahil ilk değeri alır.

### 3. Aytemiz

- Sayfa: <https://aytemiz.com.tr/akaryakit-fiyatlari/benzin-fiyatlari>
- Yöntem: sunucu tarafında render edilen HTML tablosu
- Kapsam: 82 bölge, benzin, iki motorin ürünü, kalorifer, fuel oil
- Uygulamada kullanılan: benzin, motorin (Aytemiz Dizel)
- Not: LPG sayfasındaki tablo boş geliyor; LPG bu kaynaktan alınmıyor.

### 4. Shell

- Sayfa: <https://pompafiyat.turkiyeshell.com/prices>
- JSON: <https://pompafiyat.turkiyeshell.com/api/Public/prices>
- Tarih: <https://pompafiyat.turkiyeshell.com/api/Public/sources>
- Kapsam: 81 il grubu, **451 ilçe**, benzin 95 V-Power, motorin V-Power Diesel, otogaz
- Uygulamada kullanılan: benzin 95, motorin, LPG
- İlçe eşleşmeyen kayıtlar il medyanına dahil edilir; il medyanı yalnızca “Tüm ilçeler”
  görünümünde “İl fiyatı” olarak kullanılır. Bir ilçe seçiliyken Shell’in o ilçede
  ilgili yakıt kaydı yoksa fiyat gösterilmez (Erbaa’da Shell LPG örneği).
- Not: Shell’in `ISTANBUL_AVR` ve `BOGAZKOY` gibi toplu kayıtları ilçe olarak kullanılmaz.

## İlçe verisi

- İl/ilçe adları: [TurkiyeAPI](https://turkiyeapi.dev) (81 il, 973 ilçe).
- İlçe koordinatları: [Open Admin Data](https://github.com/open-admin-data/turkey-administrative-divisions) — CC BY 4.0.
- 54 ilçede koordinat eşleşmediği için il merkezi koordinatı kullanılıyor.
- Üretim: `npm run districts:build` → `data/districts.json`.
- İstanbul, Avrupa (25 ilçe) ve Anadolu (14 ilçe) olarak iki bölgeye ayrılır.

## İstasyon ve harita verisi

- Kaynak: OpenStreetMap/Geofabrik `turkey-latest.osm.pbf`.
- Üretim: `npm run stations:build` → `data/stations.json` (~12.228 istasyon).
- Her istasyon, en yakın ilçe merkezine göre bir ilçeye atanır. Böylece ilçe
  seçildiğinde o ilçedeki tüm kayıtlı istasyonlar listede ve haritada görünür.
- Uygulama çalışırken Overpass/HTTP sorgusu yapılmaz; veri paket içinden okunur.
- Lisans: ODbL — “© OpenStreetMap contributors”.
- Harita karoları: `tile.openstreetmap.org` (OSM tile usage policy).
- Uygulama yalnızca kullanıcı “Konumumu kullan” derse cihaz konumunu sorgular;
  aksi halde seçili ilçe merkezini kullanır.
- İstasyonun markası fiyat veri setinde yoksa istasyon yine listede/haritada görünür,
  fiyat alanında “Fiyat yok” yazar.
- Eksik görülen bölgelerde “Google Maps'te tüm istasyonları gör” bağlantısı vardır.

## Neden EPDK değil?

EPDK il bazlı bayi/tavan fiyatlarını yayımlıyor. Ancak:

- Herkese açık, istasyon/ilçe kırılımlı bir JSON API yok.
- Veri seti gecikmeli ve marka bazlı karşılaştırma için sınırlı.
- Uygulama için markaların kendi yayımladığı tavsiye fiyatları daha kullanışlı.

Ticari bir üründe EPDK verisi veya lisanslı bir sağlayıcı (ApiBir, VeriApi.Pro,
CollectAPI vb.) değerlendirilebilir. Sağlayıcı sözleşmesindeki atıf ve yeniden
dağıtım şartları mutlaka okunmalı.

## Yasal riskler

1. **Telif / marka:** Marka adlarını "Opet fiyatları" gibi karşılaştırma amacıyla
   kullanmak genellikle nominatif kullanım kapsamında değerlendirilir. Ancak marka
   logolarını izinsiz kullanmak risklidir. Bu projede logo yerine renkli baş harf
   rozetleri kullanılmıştır.
2. **Kullanım koşulları:** Kaynak sitelerin robots.txt ve kullanım koşulları
   kontrol edilmelidir. Otomatik çekim sıklığı düşük tutulmalı (günde birkaç kez).
3. **Yanıltıcılık:** "Resmî", "kesin", "canlı istasyon fiyatı" gibi ifadeler
   kullanılmamalıdır. Uygulama, fiyatların tavsiye niteliğinde olduğunu ve pompa
   fiyatının farklı olabileceğini belirtir.
4. **KVKK:** Uygulama hesap açmıyor. Favoriler, araç bilgileri, fiş fotoğrafları,
   kaza tutanakları ve son seçim yalnızca cihazda saklanır. Konum izni isteğe
   bağlıdır; verilirse istasyonlar cihazdaki veriyle eşleştirilir, koordinatlar
   bir sunucuya gönderilmez. Gizlilik politikası yayımlanmalıdır.

## Veri modeli

`data/prices.json`:

```json
{
  "schemaVersion": 2,
  "generatedAt": "2026-12-13T11:08:00.000Z",
  "brands": [{ "id": "shell", "name": "Shell", "short": "SH", "color": "#C8102E" }],
  "fuels": [{ "id": "benzin95", "name": "Benzin (95 Oktan)", "unit": "TL/L" }],
  "regions": [
    {
      "id": "tr-34-avrupa",
      "plate": 34,
      "name": "İstanbul (Avrupa)",
      "latitude": 41.1,
      "longitude": 28.9
    }
  ],
  "districts": [
    {
      "id": "tr-34-besiktas",
      "regionId": "tr-34-avrupa",
      "plate": 34,
      "name": "Beşiktaş",
      "latitude": 41.072,
      "longitude": 29.031
    }
  ],
  "prices": [
    {
      "brandId": "shell",
      "fuelId": "benzin95",
      "regionId": "tr-34-avrupa",
      "districtId": "tr-34-besiktas",
      "price": 74.9,
      "updatedAt": "2026-12-13T11:08:00.000Z"
    }
  ],
  "sources": [{ "brandId": "shell", "ok": true, "count": 1482 }],
  "previousGeneratedAt": "2026-12-12T08:00:00.000Z",
  "changes": [
    {
      "brandId": "shell",
      "fuelId": "benzin95",
      "regionId": "tr-34-avrupa",
      "districtId": "tr-34-besiktas",
      "oldPrice": 74.6,
      "newPrice": 74.9,
      "change": 0.3,
      "changePercent": 0.4,
      "changedAt": "2026-12-13T08:00:00.000Z"
    }
  ],
  "attribution": ["© OpenStreetMap contributors (ODbL)"]
}
```

`changes` alanı, son başarılı veri çekimiyle bir önceki `data/prices.json`
arasındaki fiyat farklarını taşır. Uygulama bu alanı "son değişim" banner'ında
ve arka plan fiyat bildirimlerinde kullanır; ilk çalıştırmada veya fiyat
değişmediyse boş olur. `generatedAt` her başarılı çekimde ilerlediği için
bildirimler bu zaman damgasına göre tekrar gönderilmez.

## Güncelleme sıklığı

Fiyatlar genellikle gece yarısı yürürlüğe girer; gün içinde zam/indirim
duyurulabilir. MVP için günde 2-3 kez senkron yeterlidir. GitHub Actions cron:

```yaml
on:
  schedule:
    - cron: '15 4,10,16 * * *' # UTC; Türkiye saatiyle 07:15, 13:15, 19:15
  workflow_dispatch:
```

Cron çalıştıktan sonra `data/prices.json` commit edilir veya bir sunucuya yüklenir.

## Uygulama tarafı

Uygulama, derleme sırasında verilen `PRICES_URL` adresinden güncel JSON'u çeker:

```bash
flutter build apk --release \
  --dart-define=PRICES_URL=https://raw.githubusercontent.com/demirkan-lab/yakitbul/main/data/prices.json
```

- Uzak istek 5 saniye içinde yanıt vermezse cihazdaki son önbellek kullanılır.
- Önbellek yoksa paket içindeki `data/prices.json` kullanılır.
- GitHub raw CORS desteklediği için ek sunucu gerekmez.
- Uygulama yeni sürüm yayınlanmadan fiyatlar güncellenebilir.

GitHub Actions `build-android.yml` bu adresi repo bilgisinden otomatik üretir.

### Arka plan fiyat kontrolü

Ayarlar’daki fiyat bildirimleri açıksa Android WorkManager görevi yaklaşık
3 saatte bir `PRICES_URL` adresini indirir:

- Seçili il/ilçe tercihi cihazdaki `SharedPreferences` üzerinden okunur ve
  sunucuya gönderilmez.
- Uzak `generatedAt` değeri en son görülen değerden yeniyse `changes` listesi
  seçili bölgeye göre filtrelenir; Shell gibi ilçe bazlı markalarda il fiyatına
  düşülmez.
- Değişiklik varsa tek bir özet bildirim gösterilir ve yeni JSON uygulamanın
  önbelleğine yazılır.
- Uygulamanın en son gördüğü `generatedAt` başlangıç noktasıdır; ondan önceki
  değişimler toplu bildirim olarak gönderilmez.
- WorkManager zamanlaması kesin değildir; pil optimizasyonu, cihaz uyku modu ve
  üretici kısıtlamaları görevi geciktirebilir.

> Bu özellik yalnızca `PRICES_URL` tanımlı APK’larda etkindir. Parametresiz
> `flutter build apk` çevrimdışı paket verisiyle çalışır ve ayar kapalı görünür.
