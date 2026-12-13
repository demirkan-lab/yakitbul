import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/vehicle.dart';
import '../services/notification_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

class VehicleFormScreen extends StatefulWidget {
  const VehicleFormScreen({super.key, this.vehicle});

  final Vehicle? vehicle;

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _plateController;
  late final TextEditingController _brandController;
  late final TextEditingController _modelController;
  DateTime? _inspectionDate;
  DateTime? _insuranceDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final vehicle = widget.vehicle;
    _plateController = TextEditingController(text: vehicle?.plate ?? '');
    _brandController = TextEditingController(text: vehicle?.brand ?? '');
    _modelController = TextEditingController(text: vehicle?.model ?? '');
    _inspectionDate = vehicle?.inspectionDate;
    _insuranceDate = vehicle?.insuranceDate;
  }

  @override
  void dispose() {
    _plateController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  String? _validatePlate(String? value) {
    final plate = (value ?? '').trim().toUpperCase();
    if (plate.isEmpty) return 'Plaka gerekli.';
    final cleaned = plate.replaceAll(' ', '');
    final regex = RegExp(
      r'^(0[1-9]|[1-7][0-9]|8[01])[A-ZÇĞİÖŞÜ]{1,3}[0-9]{2,4}$',
    );
    if (!regex.hasMatch(cleaned)) {
      return 'Geçerli bir plaka gir. Örnek: 34 ABC 123';
    }
    return null;
  }

  Future<void> _pickDate({
    required DateTime? current,
    required ValueChanged<DateTime?> onPicked,
  }) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Tarih seç',
      cancelText: 'Vazgeç',
      confirmText: 'Seç',
    );
    if (picked != null) onPicked(picked);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    final state = context.read<AppState>();
    final vehicle = Vehicle(
      plate: _plateController.text.trim().toUpperCase(),
      brand: _brandController.text.trim(),
      model: _modelController.text.trim(),
      inspectionDate: _inspectionDate,
      insuranceDate: _insuranceDate,
    );

    await state.saveVehicle(vehicle);
    await NotificationService.instance.enableReminders(vehicle);
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Aracı sil?'),
        content: const Text(
          'Araç bilgileri ve tarihler cihazdan silinecek. Emin misin?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB91C1C)),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await context.read<AppState>().deleteVehicle();
    await NotificationService.instance.cancelVehicleReminders();
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.vehicle != null;

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: Text(isEditing ? 'Aracı düzenle' : 'Araç ekle'),
        actions: [
          if (isEditing)
            IconButton(
              onPressed: _delete,
              tooltip: 'Aracı sil',
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            const InfoBanner(
              message:
                  'Araç bilgileri yalnızca bu cihazda saklanır. Kaydettiğinde '
                  'muayene/sigorta hatırlatıcıları için bildirim izni istenir.',
              icon: Icons.lock_outline_rounded,
              backgroundColor: Color(0xFFE8F4F8),
              foregroundColor: kTealDark,
            ),
            const SizedBox(height: 14),
            _Section(
              title: 'Araç',
              children: [
                TextFormField(
                  controller: _plateController,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'[A-Za-z0-9ÇĞİÖŞÜçğıöşü ]'),
                    ),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Plaka',
                    hintText: '34 ABC 123',
                    prefixIcon: Icon(Icons.directions_car_outlined),
                  ),
                  validator: _validatePlate,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _brandController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Marka',
                    hintText: 'Örn. Renault',
                    prefixIcon: Icon(Icons.factory_outlined),
                  ),
                  validator: (value) =>
                      (value ?? '').trim().isEmpty ? 'Marka gerekli.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _modelController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Model',
                    hintText: 'Örn. Clio 1.5 dCi',
                    prefixIcon: Icon(Icons.car_repair_outlined),
                  ),
                  validator: (value) =>
                      (value ?? '').trim().isEmpty ? 'Model gerekli.' : null,
                ),
              ],
            ),
            const SizedBox(height: 14),
            _Section(
              title: 'Tarihler',
              children: [
                _DateField(
                  label: 'Muayene tarihi',
                  value: _inspectionDate,
                  icon: Icons.fact_check_outlined,
                  onTap: () => _pickDate(
                    current: _inspectionDate,
                    onPicked: (date) => setState(() => _inspectionDate = date),
                  ),
                  onClear: _inspectionDate == null
                      ? null
                      : () => setState(() => _inspectionDate = null),
                ),
                const SizedBox(height: 12),
                _DateField(
                  label: 'Sigorta tarihi',
                  value: _insuranceDate,
                  icon: Icons.verified_user_outlined,
                  onTap: () => _pickDate(
                    current: _insuranceDate,
                    onPicked: (date) => setState(() => _insuranceDate = date),
                  ),
                  onClear: _insuranceDate == null
                      ? null
                      : () => setState(() => _insuranceDate = null),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: kTeal,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined, size: 20),
                label: Text(
                  _saving ? 'Kaydediliyor...' : 'Kaydet',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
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
            style: const TextStyle(
              fontSize: 11,
              color: kMuted,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5EDF3)),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final DateTime? value;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF7FAFC),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 20, color: kTeal),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(fontSize: 10.5, color: kMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatDateOrDash(value),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: kInk,
                      ),
                    ),
                  ],
                ),
              ),
              if (onClear != null)
                IconButton(
                  onPressed: onClear,
                  tooltip: 'Tarihi temizle',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  color: kMuted,
                )
              else
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: kMuted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
