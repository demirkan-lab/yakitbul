import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/notification_service.dart';
import '../services/price_alert_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _storeUrl =
      'https://play.google.com/store/apps/details?id=com.yakitbul.yakitbul';
  static const _privacyUrl =
      'https://demirkan-lab.github.io/yakitbul-privacy/privacy-policy.html';

  Future<void> _shareApp(BuildContext context) async {
    final isim = 'YakıtBul';
    await SharePlus.instance.share(
      ShareParams(
        text:
            '$isim – 81 il, 973 ilçe akaryakıt fiyatları, yakındaki istasyonlar '
            've araç takibi. Play Store: $_storeUrl',
        subject: isim,
      ),
    );
  }

  Future<void> _rateApp(BuildContext context) async {
    final uri = Uri.parse(_storeUrl);
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Play Store açılamadı.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Play Store açılamadı.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _openPrivacy(BuildContext context) async {
    final uri = Uri.parse(_privacyUrl);
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gizlilik politikası açılamadı.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gizlilik politikası açılamadı.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _enableReminders(BuildContext context, AppState state) async {
    final vehicle = state.vehicle;
    if (vehicle == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Önce Profil bölümünden araç ekle.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final ok = await NotificationService.instance.enableReminders(vehicle);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Muayene ve sigorta hatırlatıcıları açıldı.'
              : 'Bildirim izni verilmedi. Ayarlardan izin verebilirsin.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _togglePriceAlerts(
    BuildContext context,
    AppState state,
    bool value,
  ) async {
    if (value) {
      final status = await state.enablePriceAlerts();
      if (!context.mounted) return;
      final message = switch (status) {
        PriceAlertStatus.enabled =>
          'Fiyat değişim bildirimleri açıldı. Seçili bölgedeki zam ve '
              'indirimler yaklaşık 3 saatte bir denetlenir.',
        PriceAlertStatus.permissionDenied =>
          'Bildirim izni verilmedi. Telefon ayarlarından izin verebilirsin.',
        PriceAlertStatus.remoteMissing =>
          'Bu APK\'da canlı fiyat adresi tanımlı değil. GitHub Actions ile '
              'üretilen sürümde otomatik çalışır.',
        PriceAlertStatus.unsupported =>
          'Fiyat değişim bildirimleri bu cihazda desteklenmiyor.',
        _ => 'Fiyat değişim bildirimleri başlatılamadı. Tekrar dene.',
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    final status = await state.disablePriceAlerts();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          status == PriceAlertStatus.disabled
              ? 'Fiyat değişim bildirimleri kapatıldı.'
              : 'Bildirimler kapatılamadı. Tekrar dene.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final surface = theme.colorScheme.surface;
    final ink = theme.colorScheme.onSurface;
    final muted = dark ? const Color(0xFF9FB3C8) : kMuted;
    final border = dark ? const Color(0xFF22314A) : const Color(0xFFE5EDF3);
    final hasPriceSource = PriceAlertService.hasRemoteSource;

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          _Section(
            title: 'Görünüm',
            surface: surface,
            border: border,
            children: [
              Text(
                'Tema',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: muted,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('Sistem'),
                      icon: Icon(Icons.brightness_auto_outlined, size: 17),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Açık'),
                      icon: Icon(Icons.light_mode_outlined, size: 17),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Koyu'),
                      icon: Icon(Icons.dark_mode_outlined, size: 17),
                    ),
                  ],
                  selected: {state.themeMode},
                  onSelectionChanged: (values) =>
                      state.setThemeMode(values.first),
                  showSelectedIcon: false,
                  style: ButtonStyle(
                    foregroundColor: WidgetStateProperty.all(ink),
                    side: WidgetStateProperty.all(BorderSide(color: border)),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Tema rengi',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: muted,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: accentOptions.map((accent) {
                  final selected = state.accentId == accent.id;
                  return Tooltip(
                    message: accent.name,
                    child: InkWell(
                      onTap: () => state.setAccent(accent.id),
                      borderRadius: BorderRadius.circular(20),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: accent.color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? ink : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: accent.color.withValues(alpha: 0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: selected
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 21,
                              )
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _Section(
            title: 'Bildirimler',
            surface: surface,
            border: border,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      Icons.notifications_none_rounded,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Muayene ve sigorta hatırlatıcıları',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                        Text(
                          '30, 7 ve 0 gün kala bildirim',
                          style: TextStyle(fontSize: 10.5, color: muted),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => _enableReminders(context, state),
                    child: const Text('Aç'),
                  ),
                ],
              ),
              Divider(height: 22, color: border),
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      Icons.trending_up_rounded,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fiyat değişim bildirimleri',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                        Text(
                          state.priceAlertsEnabled
                              ? 'Açık • seçili bölge yaklaşık 3 saatte bir denetlenir'
                              : hasPriceSource
                              ? 'Seçili il/ilçedeki zam ve indirimler'
                              : 'Bu APK’da canlı fiyat adresi tanımlı değil',
                          style: TextStyle(fontSize: 10.5, color: muted),
                        ),
                      ],
                    ),
                  ),
                  Switch.adaptive(
                    value: state.priceAlertsEnabled,
                    activeTrackColor: theme.colorScheme.primary,
                    onChanged: hasPriceSource
                        ? (value) => _togglePriceAlerts(context, state, value)
                        : null,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          _Section(
            title: 'Uygulama',
            surface: surface,
            border: border,
            children: [
              _ActionTile(
                icon: Icons.share_outlined,
                title: 'Uygulamayı paylaş',
                subtitle: 'YakıtBul’u arkadaşlarınla paylaş',
                ink: ink,
                muted: muted,
                onTap: () => _shareApp(context),
              ),
              Divider(height: 20, color: border),
              _ActionTile(
                icon: Icons.star_outline_rounded,
                title: 'Bizi değerlendir',
                subtitle: 'Play Store’da puan ver',
                ink: ink,
                muted: muted,
                onTap: () => _rateApp(context),
              ),
              Divider(height: 20, color: border),
              _ActionTile(
                icon: Icons.privacy_tip_outlined,
                title: 'Gizlilik Politikası',
                subtitle: 'Verilerin nasıl işlendiğini oku',
                ink: ink,
                muted: muted,
                onTap: () => _openPrivacy(context),
              ),
              Divider(height: 20, color: border),
              _ActionTile(
                icon: Icons.info_outline_rounded,
                title: 'Hakkında',
                subtitle: 'Sürüm 1.0.4 • 4 marka • 973 ilçe',
                ink: ink,
                muted: muted,
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: 'YakıtBul',
                  applicationVersion: '1.0.5',
                  applicationLegalese:
                      'Fiyatlar bilgilendirme amaçlıdır. Harita ve istasyon '
                      'verisi © OpenStreetMap contributors.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          InfoBanner(
            message:
                'Tema ve renk seçimi cihazında saklanır. Koyu tema beta '
                'aşamasındadır; bazı ekranlarda açık renk kartlar görebilirsin.',
            icon: Icons.palette_outlined,
            backgroundColor: dark
                ? const Color(0xFF152238)
                : const Color(0xFFE8F4F8),
            foregroundColor: dark ? const Color(0xFFB8D9E5) : kTealDark,
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.surface,
    required this.border,
    required this.children,
  });

  final String title;
  final Color surface;
  final Color border;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 7),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF9FB3C8)
                  : kMuted,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.ink,
    required this.muted,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color ink;
  final Color muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 10.5, color: muted),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 19, color: muted),
          ],
        ),
      ),
    );
  }
}
