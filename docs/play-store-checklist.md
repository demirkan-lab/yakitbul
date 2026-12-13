# Google Play yayın kontrol listesi

Bu liste, YakıtBul'u Google Play'de yayınlamadan önce yapılacakları özetler.
Kurallar değişebileceği için yayın öncesi Play Console'daki güncel metinleri
kontrol edin.

## 1. Hesap ve ön koşullar

- [ ] Google Play Console geliştirici hesabı (tek seferlik 25 USD)
- [ ] Kimlik ve adres doğrulaması tamamlandı
- [ ] 13 Kasım 2023 sonrası açılan **kişisel** hesap ise:
  - [ ] En az **12 test kullanıcısı**
  - [ ] **14 gün kesintisiz** kapalı test
  - [ ] Ardından üretim erişimi başvurusu
- [ ] Kuruluş hesabı veya eski kişisel hesap ise bu şart aranmaz

## 2. Uygulama paketi

- [ ] Uygulama adı: **YakıtBul** (Play'de ve TürkPatent'te çakışma kontrolü)
- [ ] Paket adı: `com.yakitbul.yakitbul`
- [ ] Sürüm: `1.0.4+5`
- [x] `flutter build appbundle --release` ile AAB üretildi
- [x] İmzalama anahtarı (keystore) oluşturuldu; yerel yedek hazır
- [ ] Keystore ve şifreler off-site / şifreli yedeğe taşındı
- [x] `key.properties` repoya eklenmedi
- [x] Target SDK 36 (Play Console uyarısına göre kontrol edilmeli)
- [x] Compile SDK 37 (`flutter_local_notifications` gereksinimi)
- [x] Min SDK 24 (Android 7.0+)
- [x] 64-bit desteği var (Flutter varsayılan)
- [x] Yerel test APK'sı üretildi: `build/app/outputs/flutter-apk/app-release.apk`
- [x] Release keystore oluşturuldu (`docs/release-signing.md`)
- [x] AAB üretildi ve imzası doğrulandı
- [x] AAB `bundletool validate` ile doğrulandı
- [x] Release APK upload anahtarıyla imzalandı ve doğrulandı

## 3. Mağaza kaydı

- [ ] Uygulama adı (30 karakter): `YakıtBul – Akaryakıt Fiyatları`
- [ ] Kısa açıklama (80 karakter):
  `81 ilde benzin, motorin ve LPG fiyatlarını marka marka karşılaştır.`
- [ ] Tam açıklama (aşağıdaki taslak)
- [x] Uygulama ikonu: `assets/icon-512.png` (512 × 512 PNG)
- [x] Öne çıkan grafik: `assets/feature-graphic-1024x500.png`
- [x] Telefon ekran görüntüleri: 4 adet, 1080 × 2160 (en fazla 2:1)
- [x] Mağaza görselleri web önizlemede kontrol edildi
- [x] Kategori: **Araçlar** (alternatif: Haritalar ve Navigasyon)
- [ ] Etiketler: yakıt, benzin, motorin, LPG, akaryakıt, fiyat
- [x] İletişim e-postası: `dmkndemirkan@gmail.com`
- [x] Gizlilik politikası URL'si:
  <https://demirkan-lab.github.io/yakitbul-privacy/privacy-policy.html>

## 4. Uygulama içeriği beyanları

- [x] Gizlilik politikası: `docs/privacy-policy.md` güncel ve yayımlandı
- [x] Gizlilik politikası uygulama içinden erişilebilir (Ayarlar)
- [ ] Veri güvenliği formu:
  - [ ] **Konum (yaklaşık/kesin):** isteğe bağlı, yalnızca cihazda kullanılıyor;
    toplanmıyor, paylaşılmıyor
  - [ ] **Araç bilgileri:** yalnızca cihazda; toplanmıyor/paylaşılmıyor
  - [ ] **Yakıt fişi fotoğrafları:** yalnızca cihazda; toplanmıyor/paylaşılmıyor
  - [ ] **Kaza tutanağı:** yalnızca cihazda; toplanmıyor/paylaşılmıyor
  - [ ] **Favoriler/tema/konum tercihi:** yalnızca cihazda; toplanmıyor
- [ ] `ACCESS_COARSE_LOCATION` ve `ACCESS_FINE_LOCATION` izinleri beyan edildi
- [ ] Kamera/galeri erişimi yalnızca fiş eklerken ve kullanıcı eylemiyle
- [ ] Konum izni verilmezse ilçe merkeziyle çalıştığı test edildi
- [ ] `POST_NOTIFICATIONS` izni ve bildirim izni akışı test edildi
- [ ] Muayene/sigorta hatırlatıcıları 30/7/0 gün için planlanıyor
- [ ] Fiyat değişim bildirimleri seçili il/ilçe için çalışıyor
- [x] `PRICES_URL` public ve HTTPS; APK bu adresle derlendi
- [x] GitHub Actions Android SDK 37.0 ile APK üretimi doğrulandı
- [ ] WorkManager görevi uygulama kapalıyken test edildi
- [ ] Bildirim izni verilmezse uygulama çökmeden çalışıyor
- [ ] Reklam beyanı: **Reklam yok** (AdMob eklenirse güncellenmeli)
- [ ] İçerik derecelendirmesi: Herkes (şiddet, kumar, cinsellik yok)
- [ ] Hedef kitle: 18 yaş ve üstü veya 13+ (uygulama içeriğine göre)
- [ ] Devlet uygulaması değil
- [ ] Haber uygulaması değil
- [ ] Finansal özellik yok
- [ ] Hesap oluşturma yok; hesap silme şartı doğmuyor
- [ ] OpenStreetMap / ODbL atıfları uygulama içinde ve mağaza açıklamasında var

## 5. Yasal ve marka kontrolü

- [ ] Marka logoları kullanılmadı (renkli baş harf rozetleri kullanıldı)
- [ ] "Resmî", "kesin", "canlı istasyon fiyatı" gibi ifadeler yok
- [ ] Her ekranda "tavsiye fiyatı, pompa fiyatı farklı olabilir" uyarısı var
- [ ] Kaynak sitelerin kullanım koşulları ve robots.txt kontrol edildi
- [ ] Fiyat verisi sağlayıcısıyla ticari kullanım/lisans şartları netleştirildi
- [x] KVKK aydınlatma metni ve gizlilik politikası yayımlandı
- [ ] Gerekirse hukuk danışmanından görüş alındı

## 6. Test

- [ ] Farklı ekran boyutlarında taşma yok (390×844, 360×800, 412×915)
- [ ] İnternet yokken uygulama açılıyor (asset veri)
- [ ] İl/ilçe seçici, yakıt sekmeleri, sıralama ve arama çalışıyor
- [ ] Shell ilçe fiyatı ve “İl fiyatı” etiketleri doğru
- [ ] Erbaa’da Shell LPG olmadığı için Shell LPG satırı gösterilmiyor
- [ ] Erbaa’da ilçedeki 15 istasyonun tamamı listede/haritada
- [ ] Her istasyonda km mesafesi ve “Yol tarifi” butonu var
- [ ] Favori istasyon ekleme ve “Favori istasyonlar” filtresi çalışıyor
- [ ] Fiyat değişim banner’ı son iki veri çekimini doğru karşılaştırıyor
- [ ] Depo dolum ve gidiş-dönüş hesabı doğru
- [ ] Tema açık/koyu ve 5 renk seçimi kalıcı
- [ ] Yakıt fişi kamera/galeri ile eklenip silinebiliyor
- [ ] Kaza tutanağı eklenip silinebiliyor
- [ ] Paylaş ve Play Store değerlendirme bağlantıları çalışıyor
- [ ] Favori ekleme/çıkarma kalıcı
- [ ] Hesaplama ekranı doğru sonuç veriyor
- [ ] Araç ekleme/düzenleme/silme ve tarih kalıcılığı çalışıyor
- [ ] Haritada istasyonlar görünüyor; km mesafesi doğru
- [ ] İstasyona tıklayınca “Yol tarifi al” açılıyor
- [ ] Konum izni verilmediğinde ilçe merkeziyle çalışıyor
- [ ] Fiyat verisi olmayan markalar listede/haritada görünüyor
- [ ] Geri tuşu ve alt menü davranışı doğru
- [ ] Karanlık modda okunabilirlik (opsiyonel)
- [ ] Kapalı test geri bildirimleri giderildi

## 7. Yayın

- [ ] Üretim erişimi onaylandı
- [ ] AAB yüklendi, hata yok
- [ ] Ülke: Türkiye (gerekirse KKTC)
- [ ] Fiyat: Ücretsiz
- [ ] Kademeli yayın: %20 → %50 → %100
- [ ] Yayın sonrası Play Console vitals ve yorumlar takip ediliyor

## Mağaza açıklaması taslağı

**Kısa açıklama**

81 il, 973 ilçe: benzin, motorin ve LPG fiyatları; yakındaki istasyonlar.

**Tam açıklama**

YakıtBul, Türkiye'deki güncel akaryakıt fiyatlarını tek ekranda görmenizi ve
çevrenizdeki istasyonları bulmanızı sağlar.

- 81 il ve İstanbul Avrupa/Anadolu için fiyatlar
- 973 ilçe ve ilçe bazlı Shell fiyatları
- Opet, Petrol Ofisi, Aytemiz ve Shell karşılaştırması
- Benzin, motorin ve LPG sekmeleri
- En düşük fiyat ve tüm firmalar sıralaması
- Harita ve listede yakındaki istasyonlar, km mesafesi
- Tek dokunuşla yol tarifi
- Fiyat verisi olmayan markaların istasyonları da görünür
- Araç bilgileri: plaka, marka/model, muayene ve sigorta tarihleri
- Favori markalarınızı kaydetme
- Yolculuk yakıt maliyeti hesaplama
- Sade, hızlı ve reklamsız arayüz

Fiyatlar markaların tavsiye edilen fiyatlarıdır. İstasyon pompa fiyatı
farklılık gösterebilir; alım öncesinde istasyonu kontrol etmeniz önerilir.
Harita ve istasyon verileri © OpenStreetMap contributors (ODbL).

YakıtBul bağımsız bir bilgilendirme uygulamasıdır; herhangi bir akaryakıt
dağıtım şirketinin veya kamu kurumunun resmî uygulaması değildir.
