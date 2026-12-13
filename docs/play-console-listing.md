# Google Play Console mağaza kaydı

Bu dosya, YakıtBul’un Play Console mağaza kaydı ve uygulama içeriği
formlarında kullanılacak hazır metinleri içerir.

## 1. Uygulama bilgileri

- **Uygulama adı (30 karakter):** `YakıtBul - Akaryakıt Fiyatları`
- **Paket adı:** `com.yakitbul.yakitbul`
- **Varsayılan dil:** Türkçe
- **Uygulama türü:** Uygulama
- **Kategori:** Araçlar
- **Etiketler:** yakıt, benzin, motorin, LPG, akaryakıt, fiyat, istasyon
- **Ücretsiz / ücretli:** Ücretsiz
- **Reklam içeriyor mu?:** Hayır
- **Uygulama içi satın alma:** Yok
- **Hesap gerekiyor mu?:** Hayır
- **Web sitesi:** https://demirkan-lab.github.io/yakitbul-privacy/
- **Destek:** https://github.com/demirkan-lab/yakitbul/issues
- **Gizlilik politikası:** https://demirkan-lab.github.io/yakitbul-privacy/privacy-policy.html
- **İletişim e-postası:** `demirkan-lab@users.noreply.github.com`

> Not: Play Console iletişim e-postası, mağaza kaydında herkese açık görünür.
> İstersen bunu kendi destek e-posta adresinle değiştir.

### Kısa açıklama (80 karakter)

`81 ilde benzin, motorin ve LPG fiyatlarını marka marka karşılaştır.`

### Tam açıklama

```text
YakıtBul, Türkiye’deki akaryakıt fiyatlarını hızlıca karşılaştırmanızı sağlar.

• 81 il ve 973 ilçe için benzin, motorin ve LPG fiyatları
• Opet, Petrol Ofisi, Aytemiz ve Shell fiyatlarını yan yana görme
• Seçili ilçedeki kayıtlı istasyonları haritada ve listede görme
• KM mesafesi ve Google Maps yol tarifi
• Favori markalar ve favori istasyonlar
• Fiyat değişim bildirimleri
• Depo dolum ve gidiş-dönüş yakıt maliyeti hesaplama
• Araç bilgileri, muayene ve sigorta hatırlatıcıları
• Yakıt fişi fotoğrafları ve kaza tutanağı (cihazda saklanır)
• Açık/koyu tema ve 5 tema rengi
• Reklamsız, hesap açmadan kullanım

Fiyatlar markaların kamuya açık tavsiye fiyatlarından derlenir. İstasyon pompa
fiyatı farklı olabilir. Harita ve istasyon verileri © OpenStreetMap
contributors (ODbL).

YakıtBul resmî bir kurum veya marka uygulaması değildir.
```

## 2. Grafik ve ekran görüntüleri

| Öğe | Dosya |
|---|---|
| Uygulama ikonu (512 × 512) | `assets/icon-512.png` |
| Öne çıkan grafik (1024 × 500) | `assets/feature-graphic-1024x500.png` |
| Telefon ekran görüntüleri (1080 × 2160) | `assets/play-screenshots/01-fiyatlar.png` … `04-profil.png` |

Ekran görüntüleri:

1. `01-fiyatlar.png` — Erbaa benzin fiyatları
2. `02-harita.png` — Erbaa istasyon haritası
3. `03-hesapla.png` — yakıt maliyeti hesaplama
4. `04-profil.png` — araç ve uygulama menüsü

> Play ekran görüntüsü kuralları: 320–3840 px, en fazla 2:1 en-boy oranı.
> Bu görseller 1080 × 2160 (2:1) ve 24-bit PNG’dir.

## 3. Uygulama erişimi

- Tüm özellikler hesap açmadan kullanılabilir.
- Test hesabı gerekmez.
- Oturum açma zorunluluğu yoktur.

## 4. Reklamlar ve uygulama içi satın alma

- Reklam yok.
- Uygulama içi satın alma yok.
- Abonelik yok.
- Dış ödeme bağlantısı yok.

## 5. İçerik derecelendirmesi

- Şiddet, cinsellik, küfür, kumar, uyuşturucu: **Yok**
- Kullanıcılar arası etkileşim / kullanıcı içeriği: **Yok**
- Konum paylaşımı: **Yok** (yalnızca cihazda işlenir)
- Reklam: **Yok**
- Satın alma: **Yok**
- Hedef kitle: **13 yaş ve üstü**
- Uygulama türü: Yardımcı araç / Araçlar

## 6. Veri güvenliği formu

Play Console’da “Uygulamanız gerekli kullanıcı verilerini topluyor veya
paylaşıyor mu?” sorusuna **Hayır** cevabı verilir. Gerekçe:

- Araç bilgileri, favoriler, fiş fotoğrafları ve kaza tutanakları yalnızca
  cihazda saklanır; sunucuya aktarılmaz.
- Konum, yalnızca kullanıcı “Konumumu kullan” dediğinde cihazda işlenir.
  Koordinatlar geliştiriciye veya bir API’ye gönderilmez.
- Fiyat verisi isteği kamuya açık bir JSON adresine yapılır; seçili il/ilçe
  bilgisi istekte gönderilmez.
- Reklam kimliği, analitik veya çökme raporlama SDK’sı yoktur.
- Kullanıcı verileri üçüncü taraflarla paylaşılmaz.

Ayrıca:

- **Aktarım sırasında şifreleme:** Evet (HTTPS)
- **Kullanıcı verilerini silme yolu:** Uygulama kaldırıldığında cihazdaki tüm
  veriler silinir; sunucuda hesap veya kullanıcı verisi tutulmaz.
- **Veri toplama beyanı:** Toplanan veri yok.

## 7. Play App Signing

- Upload anahtarı: `upload` alias, `android/app/upload-keystore.jks`
- AAB: `YakitBul-1.0.4.aab`
- Play Console’da **Play App Signing** etkinleştirilmeli.
- Gelecekteki sürümler aynı upload anahtarıyla imzalanmalı.
- Keystore ve şifreler `Desktop/YakitBul-Play-Yedek` klasöründe; off-site
  yedek kullanıcı tarafından alınmalı.

## 8. Kapalı test

Kişisel geliştirici hesabı 13 Kasım 2023 sonrasında açıldıysa:

- En az **12 test kullanıcısı**
- **14 gün kesintisiz kapalı test**
- Ardından üretim erişimi başvurusu

Test kullanıcılarına iletilecek mesaj:

```text
YakıtBul kapalı testine davetlisiniz. Uygulama 81 ilde benzin, motorin ve LPG
fiyatlarını karşılaştırır; yakındaki istasyonları gösterir ve araç masraflarını
hesaplar. Test sürecinde karşılaştığınız hataları GitHub Issues üzerinden
bildirebilirsiniz.
```

## 9. Sürüm notları

```text
İlk test sürümü:
• 81 il ve 973 ilçe için akaryakıt fiyatları
• Harita ve istasyon listesi, yol tarifi
• Favori istasyonlar ve fiyat değişim bildirimleri
• Depo dolum ve yolculuk maliyeti hesaplama
• Araç profili, yakıt fişleri ve kaza tutanağı
• Açık/koyu tema ve tema renkleri
```

## 10. Yükleme sırası

1. Play Console’da uygulamayı oluştur.
2. Play App Signing’i etkinleştir.
3. Mağaza kaydı metinlerini ve grafikleri yükle.
4. Veri güvenliği ve içerik derecelendirmesi formlarını doldur.
5. Gizlilik politikası URL’sini ekle.
6. **Test ve yayınlama → Kapalı test → Yeni sürüm** ile
   `YakitBul-1.0.4.aab` dosyasını yükle.
7. Kapalı testi başlat ve test kullanıcılarını ekle.
