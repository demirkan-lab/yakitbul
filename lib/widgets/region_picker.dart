import 'package:flutter/material.dart';

import '../models/price_data.dart';
import '../theme/app_theme.dart';

class LocationChoice {
  const LocationChoice({required this.region, this.district});

  final Region region;
  final District? district;
}

Future<LocationChoice?> showLocationPicker(
  BuildContext context, {
  required PriceDataSet data,
  required Region? selectedRegion,
  District? selectedDistrict,
}) {
  return showModalBottomSheet<LocationChoice>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (context) => _LocationPickerSheet(
      data: data,
      selectedRegion: selectedRegion,
      selectedDistrict: selectedDistrict,
    ),
  );
}

class _LocationPickerSheet extends StatefulWidget {
  const _LocationPickerSheet({
    required this.data,
    required this.selectedRegion,
    required this.selectedDistrict,
  });

  final PriceDataSet data;
  final Region? selectedRegion;
  final District? selectedDistrict;

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  static const _allDistricts = '__all__';

  late final TextEditingController _searchController;
  Region? _region;
  String _districtId = _allDistricts;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _region = widget.selectedRegion ??
        (widget.data.regions.isNotEmpty ? widget.data.regions.first : null);

    final selectedDistrict = widget.selectedDistrict;
    if (selectedDistrict != null &&
        selectedDistrict.regionId == _region?.id) {
      _districtId = selectedDistrict.id;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Region> get _regions {
    final list = widget.data.regions.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    if (_query.trim().isEmpty) return list;
    return list
        .where(
          (region) =>
              region.name.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();
  }

  void _onQueryChanged(String value) {
    setState(() {
      _query = value;
      final filtered = _regions;
      if (_region != null && !filtered.contains(_region)) {
        _region = filtered.length == 1 ? filtered.first : null;
        _districtId = _allDistricts;
      } else if (_region == null && filtered.length == 1) {
        _region = filtered.first;
        _districtId = _allDistricts;
      }
    });
  }

  void _onRegionChanged(Region? region) {
    setState(() {
      _region = region;
      _districtId = _allDistricts;
    });
  }

  void _submit() {
    final region = _region;
    if (region == null) return;

    final district = _districtId == _allDistricts
        ? null
        : widget.data.districtById(_districtId);

    Navigator.pop(
      context,
      LocationChoice(region: region, district: district),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final surface = theme.colorScheme.surface;
    final ink = theme.colorScheme.onSurface;
    final muted = dark ? const Color(0xFF9FB3C8) : kMuted;
    final border = dark ? const Color(0xFF22314A) : const Color(0xFFDDE7ED);
    final regions = _regions;
    final districts = _region == null
        ? const <District>[]
        : widget.data.districtsForRegion(_region!.id);

    final regionValue =
        _region != null && regions.contains(_region) ? _region : null;
    final districtValue = districts.any(
      (district) => district.id == _districtId,
    )
        ? _districtId
        : _allDistricts;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: dark
                          ? const Color(0xFF334155)
                          : const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'İl ve İlçe Seçin (81 il)',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: ink,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      style: IconButton.styleFrom(
                        backgroundColor: dark
                            ? const Color(0xFF1B2A40)
                            : const Color(0xFFF2F6F8),
                        foregroundColor: ink,
                      ),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: _onQueryChanged,
                  decoration: InputDecoration(
                    hintText: 'İl ara (örn: Tokat, İstanbul, Ankara...)',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              _onQueryChanged('');
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                  ),
                ),
                const SizedBox(height: 18),
                _FieldLabel(text: 'İl (81 il)', color: muted),
                const SizedBox(height: 6),
                _DropdownBox(
                  border: border,
                  surface: dark ? const Color(0xFF152238) : Colors.white,
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<Region>(
                      value: regionValue,
                      isExpanded: true,
                      hint: Text(
                        'İl seç',
                        style: TextStyle(fontSize: 14, color: muted),
                      ),
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: muted,
                      ),
                      dropdownColor: surface,
                      borderRadius: BorderRadius.circular(14),
                      menuMaxHeight: 380,
                      items: regions
                          .map(
                            (region) => DropdownMenuItem<Region>(
                              value: region,
                              child: Text(
                                region.name,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _onRegionChanged,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _FieldLabel(text: 'İlçe', color: muted),
                const SizedBox(height: 6),
                _DropdownBox(
                  border: border,
                  surface: dark ? const Color(0xFF152238) : Colors.white,
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: districts.isEmpty ? _allDistricts : districtValue,
                      isExpanded: true,
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: muted,
                      ),
                      dropdownColor: surface,
                      borderRadius: BorderRadius.circular(14),
                      menuMaxHeight: 380,
                      items: [
                        DropdownMenuItem<String>(
                          value: _allDistricts,
                          child: Text(
                            _region == null
                                ? 'Önce il seç'
                                : 'Tüm ilçeler (${_region!.name})',
                            style: TextStyle(
                              fontSize: 14,
                              color: ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        ...districts.map(
                          (district) => DropdownMenuItem<String>(
                            value: district.id,
                            child: Text(
                              district.name,
                              style: TextStyle(
                                fontSize: 14,
                                color: ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                      onChanged: districts.isEmpty
                          ? null
                          : (value) {
                              if (value == null) return;
                              setState(() => _districtId = value);
                            },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _region == null ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: kNavy,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text(
                      'Seçili Bölge Fiyatlarını Göster',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
  }
}

class _DropdownBox extends StatelessWidget {
  const _DropdownBox({
    required this.border,
    required this.surface,
    required this.child,
  });

  final Color border;
  final Color surface;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: border),
      ),
      child: SizedBox(height: 50, child: child),
    );
  }
}
