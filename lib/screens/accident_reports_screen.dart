import 'package:flutter/material.dart';

import '../models/accident_report.dart';
import '../services/accident_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

class AccidentReportsScreen extends StatefulWidget {
  const AccidentReportsScreen({super.key});

  @override
  State<AccidentReportsScreen> createState() => _AccidentReportsScreenState();
}

class _AccidentReportsScreenState extends State<AccidentReportsScreen> {
  final AccidentService _service = AccidentService();
  List<AccidentReport> _reports = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final reports = await _service.load();
    if (!mounted) return;
    setState(() {
      _reports = reports;
      _loading = false;
    });
  }

  Future<void> _add() async {
    final report = await Navigator.of(context).push<AccidentReport>(
      MaterialPageRoute(
        builder: (_) => const _AccidentFormScreen(),
      ),
    );
    if (report == null) return;
    await _service.save(report);
    await _load();
  }

  Future<void> _delete(AccidentReport report) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tutanağı sil?'),
        content: const Text('Bu kayıt cihazdan silinecek.'),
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
    if (confirmed != true) return;
    await _service.delete(report);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final surface = theme.colorScheme.surface;
    final ink = theme.colorScheme.onSurface;
    final muted = dark ? const Color(0xFF9FB3C8) : kMuted;
    final border = dark ? const Color(0xFF22314A) : const Color(0xFFE5EDF3);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kaza Tutanağı'),
        actions: [
          IconButton(
            onPressed: _add,
            tooltip: 'Yeni tutanak',
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _reports.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.09),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.car_crash_outlined,
                            color: theme.colorScheme.primary,
                            size: 34,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Henüz tutanak yok',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          'Kaza bilgilerini ve karşı tarafın bilgilerini '
                          'cihazında saklayabilirsin. Resmî tutanak yerine geçmez.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: _add,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Yeni tutanak'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                  itemCount: _reports.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4D6),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: Color(0xFF8A5B00),
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Bu kayıt resmî kaza tutanağı yerine geçmez. '
                                'Kaza sonrası sigorta şirketinizin prosedürünü uygula.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF8A5B00),
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final report = _reports[index - 1];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.car_crash_outlined,
                                color: theme.colorScheme.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  report.location.isEmpty
                                      ? 'Kaza kaydı'
                                      : report.location,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: ink,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => _delete(report),
                                tooltip: 'Sil',
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 19,
                                  color: Color(0xFFB91C1C),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            formatDateTime(report.createdAt),
                            style: TextStyle(fontSize: 10.5, color: muted),
                          ),
                          if (report.otherPartyPlate.isNotEmpty ||
                              report.otherPartyName.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              [
                                if (report.otherPartyName.isNotEmpty)
                                  report.otherPartyName,
                                if (report.otherPartyPlate.isNotEmpty)
                                  report.otherPartyPlate,
                              ].join(' • '),
                              style: TextStyle(
                                fontSize: 11.5,
                                color: muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          if (report.description.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              report.description,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: ink,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}

class _AccidentFormScreen extends StatefulWidget {
  const _AccidentFormScreen();

  @override
  State<_AccidentFormScreen> createState() => _AccidentFormScreenState();
}

class _AccidentFormScreenState extends State<_AccidentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _nameController = TextEditingController();
  final _plateController = TextEditingController();
  final _insuranceController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _locationController.dispose();
    _nameController.dispose();
    _plateController.dispose();
    _insuranceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Kaza tarihi',
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      AccidentReport(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        createdAt: _date,
        location: _locationController.text.trim(),
        description: _descriptionController.text.trim(),
        otherPartyName: _nameController.text.trim(),
        otherPartyPlate: _plateController.text.trim().toUpperCase(),
        otherPartyInsurance: _insuranceController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni Kaza Tutanağı')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            const InfoBanner(
              message:
                  'Bu kayıt yalnızca kendi bilgilendirmen içindir; resmî '
                  'tutanak veya sigorta bildirimi yerine geçmez.',
              icon: Icons.info_outline_rounded,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Kaza yeri',
                hintText: 'Örn. Erbaa, Tokat',
                prefixIcon: Icon(Icons.place_outlined),
              ),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Kaza yeri gerekli.' : null,
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(13),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Kaza tarihi',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(
                  formatDate(_date),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Karşı taraf adı',
                hintText: 'Ad Soyad',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _plateController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Karşı taraf plakası',
                hintText: '34 ABC 123',
                prefixIcon: Icon(Icons.directions_car_outlined),
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _insuranceController,
              decoration: const InputDecoration(
                labelText: 'Karşı taraf sigorta şirketi',
                hintText: 'Örn. Allianz',
                prefixIcon: Icon(Icons.verified_user_outlined),
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _descriptionController,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Kaza açıklaması',
                hintText: 'Olayı kısaca anlat...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined, size: 19),
                label: const Text('Tutanağı kaydet'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
