class AppConfig {
  const AppConfig._();

  /// GitHub Actions veya benzeri bir yerde yayımlanan güncel fiyat JSON'u.
  ///
  /// Örnek:
  /// `flutter run --dart-define=PRICES_URL=https://raw.githubusercontent.com/kullanici/yakitbul/main/data/prices.json`
  ///
  /// Boş bırakılırsa uygulama paket içindeki `data/prices.json` dosyasını kullanır.
  static const String pricesUrl = String.fromEnvironment('PRICES_URL');
}
