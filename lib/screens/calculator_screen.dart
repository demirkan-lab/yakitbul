import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/price_card.dart';
import '../widgets/region_picker.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late final TextEditingController _distanceController;
  late final TextEditingController _consumptionController;
  late final TextEditingController _tankController;
  late final TextEditingController _levelController;
  bool _roundTrip = false;

  @override
  void initState() {
    super.initState();
    _distanceController = TextEditingController(text: '100');
    _consumptionController = TextEditingController(text: '7.5');
    _tankController = TextEditingController(text: '50');
    _levelController = TextEditingController(text: '50');
    _distanceController.addListener(_refresh);
    _consumptionController.addListener(_refresh);
    _tankController.addListener(_refresh);
    _levelController.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _distanceController.dispose();
    _consumptionController.dispose();
    _tankController.dispose();
    _levelController.dispose();
    super.dispose();
  }

  double get _distance => double.tryParse(
        _distanceController.text.replaceAll(',', '.'),
      ) ??
      0;

  double get _consumption => double.tryParse(
        _consumptionController.text.replaceAll(',', '.'),
      ) ??
      0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final data = state.data;
    final region = state.selectedRegion;
    final fuel = state.selectedFuel;

    if (state.isLoading || data == null || region == null || fuel == null) {
      return const Center(child: CircularProgressIndicator(color: kTeal));
    }

    final average = data.averagePrice(
      region.id,
      fuel.id,
      districtId: state.selectedDistrict?.id,
    );
    final cheapest = data.minPrice(
      region.id,
      fuel.id,
      districtId: state.selectedDistrict?.id,
    );
    final effectiveDistance = _distance * (_roundTrip ? 2 : 1);
    final liters = (effectiveDistance / 100) * _consumption;
    final total = average == null ? null : liters * average;
    final cheapestTotal = cheapest == null ? null : liters * cheapest;
    final saving = total != null && cheapestTotal != null
        ? total - cheapestTotal
        : null;

    final tank = double.tryParse(
          _tankController.text.replaceAll(',', '.'),
        ) ??
        0;
    final level = double.tryParse(
          _levelController.text.replaceAll(',', '.'),
        ) ??
        0;
    final tankLiters = math.max(0.0, tank);
    final fillLiters = math.max(
      0.0,
      tankLiters - tankLiters * (level.clamp(0.0, 100.0) / 100),
    ).toDouble();
    final fillCost = average == null ? null : fillLiters * average;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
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
                Icons.calculate_outlined,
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
                    'Yakıt Hesapla',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: kInk,
                      letterSpacing: -0.4,
                    ),
                  ),
                  Text(
                    'Yolculuk maliyetini güncel fiyatla hesapla.',
                    style: TextStyle(fontSize: 12, color: kMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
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
              _FieldLabel(
                title: 'Konum',
                trailing: TextButton.icon(
                  onPressed: () async {
                    final choice = await showLocationPicker(
                      context,
                      data: data,
                      selectedRegion: region,
                      selectedDistrict: state.selectedDistrict,
                    );
                    if (choice != null) {
                      state.selectRegion(
                        choice.region,
                        district: choice.district,
                      );
                    }
                  },
                  icon: const Icon(Icons.edit_location_alt_outlined, size: 16),
                  label: const Text('Değiştir'),
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(Icons.place_outlined, size: 18, color: kTeal),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      state.locationName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: kInk,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const _FieldLabel(title: 'Yakıt türü'),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: data.fuels.map((item) {
                    final selected = item.id == fuel.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: ChoiceChip(
                        selected: selected,
                        showCheckmark: false,
                        onSelected: (_) => state.selectFuel(item.id),
                        avatar: Icon(
                          fuelIcon(item.id),
                          size: 16,
                          color: selected ? Colors.white : kMuted,
                        ),
                        label: Text(
                          item.short,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: selected ? Colors.white : kInk,
                          ),
                        ),
                        selectedColor: kTeal,
                        backgroundColor: const Color(0xFFF2F6F8),
                        side: BorderSide(
                          color: selected ? kTeal : const Color(0xFFDDE7ED),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _NumberField(
                      label: 'Mesafe',
                      suffix: 'km',
                      controller: _distanceController,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _NumberField(
                      label: 'Tüketim',
                      suffix: 'L/100 km',
                      controller: _consumptionController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 7,
                runSpacing: 6,
                children: [
                  _PresetChip(
                    label: 'Benzinli',
                    value: 8.0,
                    controller: _consumptionController,
                  ),
                  _PresetChip(
                    label: 'Dizel',
                    value: 6.5,
                    controller: _consumptionController,
                  ),
                  _PresetChip(
                    label: 'LPG',
                    value: 10.0,
                    controller: _consumptionController,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _NumberField(
                      label: 'Depo kapasitesi',
                      suffix: 'L',
                      controller: _tankController,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _NumberField(
                      label: 'Depo doluluk',
                      suffix: '%',
                      controller: _levelController,
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Gidiş-dönüş',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: kInk,
                  ),
                ),
                subtitle: const Text(
                  'Mesafeyi iki katına çıkarır',
                  style: TextStyle(fontSize: 10.5, color: kMuted),
                ),
                value: _roundTrip,
                onChanged: (value) => setState(() => _roundTrip = value),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0B2A4A), Color(0xFF0E7490)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: kTeal.withValues(alpha: 0.22),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TAHMİNİ YAKIT MALİYETİ',
                style: TextStyle(
                  color: Color(0xFF9FC8D6),
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    total == null ? '—' : formatPrice(total),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.2,
                      height: 1,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 5),
                    child: Text(
                      'TL',
                      style: TextStyle(
                        color: Color(0xFFB8D9E5),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _ResultStat(
                    label: 'Tüketim',
                    value: '${formatPrice(liters)} L',
                  ),
                  const SizedBox(width: 18),
                  _ResultStat(
                    label: 'Ortalama fiyat',
                    value: average == null
                        ? '—'
                        : '${formatPrice(average)} TL/L',
                  ),
                  const SizedBox(width: 18),
                  _ResultStat(
                    label: _roundTrip ? 'Gidiş-dönüş' : 'Mesafe',
                    value: '${formatPrice(effectiveDistance)} km',
                  ),
                ],
              ),
            ],
          ),
        ),
        if (fillCost != null && fillLiters > 0.01) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFE5EDF3)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.local_gas_station_rounded,
                  color: kTeal,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Depoyu doldurma: ${formatPrice(fillCost)} TL',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: kInk,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${formatPrice(fillLiters)} L • %${formatPrice(level.clamp(0.0, 100.0).toDouble())} dolu',
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: kMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        if (cheapestTotal != null && saving != null && saving > 0.01) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: kGreenLight,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFBBF7D0)),
            ),
            child: Row(
              children: [
                const Icon(Icons.savings_outlined, color: kGreen, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'En ucuz markayla aynı yol ${formatPrice(cheapestTotal)} TL. '
                    'Tahmini tasarruf: ${formatPrice(saving)} TL.',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF166534),
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        InfoBanner(
          message:
              'Hesaplama ortalama litre fiyatı ve girdiğin tüketim değerine göre '
              'tahminidir. Gerçek maliyet sürüş koşullarına göre değişebilir.',
          icon: Icons.info_outline_rounded,
          backgroundColor: const Color(0xFFE8F4F8),
          foregroundColor: kTealDark,
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: kMuted,
          ),
        ),
        const Spacer(),
        ?trailing,
      ],
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.suffix,
    required this.controller,
  });

  final String label;
  final String suffix;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: kMuted,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: kInk,
          ),
          decoration: InputDecoration(
            suffixText: suffix,
            suffixStyle: const TextStyle(
              fontSize: 10.5,
              color: kMuted,
              fontWeight: FontWeight.w600,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          ),
        ),
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.value,
    required this.controller,
  });

  final String label;
  final double value;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        '$label • ${value.toStringAsFixed(1)}',
        style: const TextStyle(
          fontSize: 10.5,
          color: kTealDark,
          fontWeight: FontWeight.w600,
        ),
      ),
      onPressed: () => controller.text = value.toStringAsFixed(1),
      backgroundColor: const Color(0xFFEAF4F7),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _ResultStat extends StatelessWidget {
  const _ResultStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF8FC2D4),
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
