# Release imzalama (Play Store)

Play Store'a yüklenen paket, sizin oluşturduğunuz bir **upload keystore** ile
imzalanmalıdır. Debug anahtarı yalnızca test içindir.

## 1. Keystore oluştur

Proje kökünde:

```bash
keytool -genkey -v \
  -keystore android/app/upload-keystore.jks \
  -storetype JKS \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias upload
```

`keytool` PATH'te yoksa Android Studio'nun JDK'sını kullanın:

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v `
  -keystore android/app/upload-keystore.jks `
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Sorulan şifreleri güvenli bir yerde saklayın. **Keystore ve şifreler kaybolursa
uygulamayı aynı paket adıyla güncelleyemezsiniz.**

## 2. `android/key.properties` oluştur

```properties
storePassword=BURAYA_STORE_SIFRESI
keyPassword=BURAYA_KEY_SIFRESI
keyAlias=upload
storeFile=upload-keystore.jks
```

`storeFile`, `android/app/` klasörüne göre çözülür. Dosya `android/key.properties`
konumundadır ve `.gitignore` sayesinde repoya girmez.

## 3. AAB üret

```bash
flutter build appbundle --release
```

Çıktı:

```
build/app/outputs/bundle/release/app-release.aab
```

Play Console'a bu AAB yüklenir. APK test için:

```bash
flutter build apk --release
```

## 4. Kontrol

```bash
jarsigner -verify -verbose -certs build/app/outputs/bundle/release/app-release.aab
```

## Güvenlik

- `android/key.properties`, `*.jks` ve `*.keystore` dosyalarını asla commit etmeyin.
- Keystore'u şifreli bir yedekle saklayın (bulut + harici disk).
- Play Console'da **Play App Signing** kullanın; upload key'i kaybetseniz bile
  Google üzerinden kurtarma süreci vardır.
- Şifreleri ekip arkadaşlarınızla güvenli bir parola yöneticisi üzerinden paylaşın.
