import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/vehicle.dart';
import '../services/notification_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'accident_reports_screen.dart';
import 'receipts_screen.dart';
import 'settings_screen.dart';
import 'vehicle_form_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _openForm(BuildContext context, {Vehicle? vehicle}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VehicleFormScreen(vehicle: vehicle),
      ),
    );
  }

  Future<void> _enableReminders(
    BuildContext context,
    Vehicle vehicle,
  ) async {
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

  void _openReceipts(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ReceiptsScreen()),
    );
  }

  void _openAccident(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AccidentReportsScreen()),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final data = state.data;
    final vehicle = state.vehicle;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 18,
        16,
        28,
      ),
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: kTeal.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.person_outline_rounded,
                color: kTeal,
                size: 23,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profil',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    'Araç bilgilerin ve uygulama ayarların.',
                    style: TextStyle(fontSize: 12, color: kMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (vehicle == null)
          _EmptyVehicleCard(onAdd: () => _openForm(context))
        else
          _VehicleCard(
            vehicle: vehicle,
            onEdit: () => _openForm(context, vehicle: vehicle),
            onDelete: () => _confirmDelete(context, state),
          ),
        if (vehicle != null) ...[
          const SizedBox(height: 12),
          _ReminderCard(
            onTap: () => _enableReminders(context, vehicle),
          ),
        ],
        const SizedBox(height: 12),
        _ProfileMenu(
          onReceipts: () => _openReceipts(context),
          onAccident: () => _openAccident(context),
          onSettings: () => _openSettings(context),
        ),
        const SizedBox(height: 14),
        const InfoBanner(
          message:
              'Muayene ve sigorta tarihleri yalnızca cihazında saklanır. '
              'Hatırlatıcı bildirimleri cihazında planlanır, sunucuya gönderilmez.',
          icon: Icons.lock_outline_rounded,
          backgroundColor: Color(0xFFE8F4F8),
          foregroundColor: kTealDark,
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5EDF3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Uygulama bilgisi',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 10),
              _InfoRow(label: 'Sürüm', value: '1.0.4'),
              _InfoRow(
                label: 'Marka sayısı',
                value: '${data?.brands.length ?? 0}',
              ),
              _InfoRow(
                label: 'Bölge',
                value: '${data?.regions.length ?? 0} il/bölge',
              ),
              _InfoRow(
                label: 'İlçe sayısı',
                value: '${data?.districts.length ?? 0}',
              ),
              _InfoRow(
                label: 'Son veri',
                value: data == null ? '—' : formatDateTime(data.generatedAt),
              ),
              if (data != null && data.attribution.isNotEmpty) ...[
                const Divider(height: 24, color: Color(0xFFEDF2F6)),
                const Text(
                  'Veri kaynakları',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: kMuted,
                  ),
                ),
                const SizedBox(height: 6),
                for (final line in data.attribution)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      line,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: kMuted,
                        height: 1.4,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, AppState state) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Aracı sil?'),
        content: const Text('Kayıtlı araç ve tarih bilgileri silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB91C1C),
            ),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await state.deleteVehicle();
      await NotificationService.instance.cancelVehicleReminders();
    }
  }
}

class _ProfileMenu extends StatelessWidget {
  const _ProfileMenu({
    required this.onReceipts,
    required this.onAccident,
    required this.onSettings,
  });

  final VoidCallback onReceipts;
  final VoidCallback onAccident;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final surface = theme.colorScheme.surface;
    final ink = theme.colorScheme.onSurface;
    final muted = dark ? const Color(0xFF9FB3C8) : kMuted;
    final border = dark ? const Color(0xFF22314A) : const Color(0xFFE5EDF3);

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          _MenuRow(
            icon: Icons.receipt_long_outlined,
            title: 'Yakıt Fişlerim',
            subtitle: 'Fiş fotoğraflarını sakla',
            ink: ink,
            muted: muted,
            onTap: onReceipts,
          ),
          Divider(height: 1, color: border),
          _MenuRow(
            icon: Icons.car_crash_outlined,
            title: 'Kaza Tutanağı',
            subtitle: 'Kaza bilgilerini kaydet',
            ink: ink,
            muted: muted,
            onTap: onAccident,
          ),
          Divider(height: 1, color: border),
          _MenuRow(
            icon: Icons.settings_outlined,
            title: 'Ayarlar',
            subtitle: 'Tema, bildirimler, paylaş ve değerlendir',
            ink: ink,
            muted: muted,
            onTap: onSettings,
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                  size: 19,
                ),
              ),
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
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EDF3)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: kTeal.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: kTeal,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Muayene ve sigorta hatırlatıcıları',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: kInk,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  '30, 7 ve 0 gün kala telefonuna bildirim gönderilir.',
                  style: TextStyle(fontSize: 10.5, color: kMuted),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onTap,
            child: const Text('Aç'),
          ),
        ],
      ),
    );
  }
}

class _EmptyVehicleCard extends StatelessWidget {
  const _EmptyVehicleCard({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EDF3)),
      ),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: kTeal.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.directions_car_outlined,
              color: kTeal,
              size: 32,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Aracını kaydet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: kInk,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Plaka, marka/model, muayene ve sigorta tarihlerini ekle; '
            'yaklaşan tarihleri tek ekranda gör.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: kMuted, height: 1.4),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              onPressed: onAdd,
              style: FilledButton.styleFrom(
                backgroundColor: kTeal,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text(
                'Araç ekle',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({
    required this.vehicle,
    required this.onEdit,
    required this.onDelete,
  });

  final Vehicle vehicle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EDF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Plate(plate: vehicle.plate),
              const Spacer(),
              IconButton(
                onPressed: onEdit,
                tooltip: 'Aracı düzenle',
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFF2F6F8),
                  foregroundColor: kTealDark,
                ),
                icon: const Icon(Icons.edit_outlined, size: 19),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${vehicle.brand} ${vehicle.model}'.trim(),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: kInk,
            ),
          ),
          const SizedBox(height: 14),
          _DateStatusRow(
            label: 'Muayene',
            icon: Icons.fact_check_outlined,
            date: vehicle.inspectionDate,
          ),
          const SizedBox(height: 8),
          _DateStatusRow(
            label: 'Sigorta',
            icon: Icons.verified_user_outlined,
            date: vehicle.insuranceDate,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Düzenle'),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onDelete,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFB91C1C),
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                label: const Text('Sil'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Plate extends StatelessWidget {
  const _Plate({required this.plate});

  final String plate;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF1F2937), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: kNavy.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFF1D4ED8),
              borderRadius: BorderRadius.horizontal(left: Radius.circular(6)),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star, color: Colors.white, size: 8),
                SizedBox(height: 2),
                Text(
                  'TR',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Text(
              plate,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
                color: Color(0xFF111827),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateStatusRow extends StatelessWidget {
  const _DateStatusRow({
    required this.label,
    required this.icon,
    required this.date,
  });

  final String label;
  final IconData icon;
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final days = date == null ? null : daysUntil(date!);
    final color = days == null
        ? kMuted
        : days < 0
            ? const Color(0xFFB91C1C)
            : days <= 30
                ? const Color(0xFFB45309)
                : kGreen;
    final background = days == null
        ? const Color(0xFFF2F6F8)
        : days < 0
            ? const Color(0xFFFEE2E2)
            : days <= 30
                ? const Color(0xFFFEF3C7)
                : kGreenLight;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: kTeal),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: kMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  formatDateOrDash(date),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: kInk,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _statusText(days),
              style: TextStyle(
                fontSize: 9.5,
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _statusText(int? days) {
    if (days == null) return 'Tarih yok';
    if (days < 0) return '${days.abs()} gün geçti';
    if (days == 0) return 'Bugün';
    return '$days gün kaldı';
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11.5, color: kMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 11.5,
                color: kInk,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
