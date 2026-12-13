import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/price_data.dart';
import '../models/station.dart';
import '../services/station_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/region_picker.dart';

class StationsScreen extends StatefulWidget {
  const StationsScreen({super.key});

  @override
  State<StationsScreen> createState() => _StationsScreenState();
}

class _StationsScreenState extends State<StationsScreen> {
  final StationService _service = StationService();
  final MapController _mapController = MapController();

  List<Station> _stations = const [];
  bool _loading = false;
  String? _error;
  LatLng? _origin;
  String _originLabel = '';
  bool _usingDevice = false;
  double _radiusKm = 0;
  Station? _selected;
  bool _onlyWithPrice = false;
  bool _onlyFavorites = false;
  String? _lastDistrictId;
  String? _lastRegionId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = context.read<AppState>();
    final districtId = state.selectedDistrict?.id;
    final regionId = state.selectedRegion?.id;
    if (_lastDistrictId == districtId && _lastRegionId == regionId) return;
    _lastDistrictId = districtId;
    _lastRegionId = regionId;

    if (_usingDevice) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncFromState(context.read<AppState>());
    });
  }

  @override
  void dispose() {
    _service.close();
    _mapController.dispose();
    super.dispose();
  }

  void _syncFromState(AppState state) {
    final region = state.selectedRegion;
    final district = state.selectedDistrict;

    LatLng? origin;
    String label = '';

    if (district != null) {
      origin = LatLng(district.latitude, district.longitude);
      label = '${district.name}, ${region?.name ?? 'İlçe merkezi'}';
    } else if (region != null && region.hasCoordinates) {
      origin = LatLng(region.latitude!, region.longitude!);
      label = '${region.name} merkezi';
    }

    if (origin == null) {
      setState(() {
        _origin = null;
        _originLabel = '';
        _stations = const [];
      });
      return;
    }

    _usingDevice = false;
    _origin = origin;
    _originLabel = label;
    _selected = null;
    _load();
    _moveMap(origin);
  }

  void _moveMap(LatLng point) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        _mapController.move(point, 13.5);
      } catch (_) {
        // Harita henüz hazır değilse ilk çizimde merkez kullanılır.
      }
    });
  }

  void _fitStations(List<Station> stations, LatLng origin) {
    if (stations.isEmpty) {
      _moveMap(origin);
      return;
    }

    final points = <LatLng>[
      origin,
      ...stations.map((station) => LatLng(station.latitude, station.longitude)),
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(points),
            padding: const EdgeInsets.all(34),
            maxZoom: 15,
          ),
        );
      } catch (_) {
        _moveMap(origin);
      }
    });
  }

  Future<void> _load() async {
    final origin = _origin;
    if (origin == null) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final state = context.read<AppState>();
      final stations = await _service.stationsForArea(
        originLat: origin.latitude,
        originLon: origin.longitude,
        districtId: state.selectedDistrict?.id,
        regionId: state.selectedRegion?.id,
        radiusKm: _radiusKm,
      );
      if (!mounted) return;
      setState(() {
        _stations = stations;
        _loading = false;
      });
      _fitStations(stations, origin);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'İstasyon verisi alınamadı. İnternet bağlantını kontrol et.';
        _stations = const [];
        _loading = false;
      });
    }
  }

  Future<void> _useDeviceLocation() async {
    setState(() => _loading = true);
    final position = await _service.currentPosition();
    if (!mounted) return;

    if (position == null) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Konum alınamadı. İzin verildiğinden emin ol veya ilçe merkezini kullan.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final origin = LatLng(position.latitude, position.longitude);
    setState(() {
      _origin = origin;
      _originLabel = 'Mevcut konumun';
      _usingDevice = true;
      _selected = null;
    });
    _moveMap(origin);
    await _load();
  }

  Future<void> _pickDistrict() async {
    final state = context.read<AppState>();
    final data = state.data;
    if (data == null) return;

    final choice = await showLocationPicker(
      context,
      data: data,
      selectedRegion: state.selectedRegion,
      selectedDistrict: state.selectedDistrict,
    );
    if (choice == null || !mounted) return;

    _usingDevice = false;
    state.selectRegion(choice.region, district: choice.district);
  }

  void _setRadius(double value) {
    if (_radiusKm == value) return;
    setState(() => _radiusKm = value);
    _load();
  }

  Brand? _brandForStation(Station station) {
    final data = context.read<AppState>().data;
    if (data == null) return null;
    final text = _normalize('${station.brand ?? ''} ${station.name}');

    for (final brand in data.brands) {
      final key = _normalize(brand.name);
      if (text.contains(key)) return brand;
    }
    if (text.contains('petrol ofisi') || text.contains('petrolofisi')) {
      return data.brandById('petrol-ofisi');
    }
    return null;
  }

  PriceEntry? _priceForStation(Station station, AppState state) {
    final data = state.data;
    final region = state.selectedRegion;
    final brand = _brandForStation(station);
    if (data == null || region == null || brand == null) return null;

    return data.priceFor(
      brandId: brand.id,
      fuelId: state.selectedFuelId,
      regionId: region.id,
      districtId: state.selectedDistrict?.id,
    );
  }

  String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('ı', 'i')
        .replaceAll('ş', 's')
        .replaceAll('ğ', 'g')
        .replaceAll('ü', 'u')
        .replaceAll('ö', 'o')
        .replaceAll('ç', 'c')
        .trim();
  }

  Future<void> _showStationSheet(Station station, AppState state) async {
    final brand = _brandForStation(station);
    final price = _priceForStation(station, state);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
        decoration: const BoxDecoration(
          color: kBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    if (brand != null)
                      BrandBadge(brand: brand, size: 48)
                    else
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: kTeal.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.local_gas_station_rounded,
                          color: kTeal,
                        ),
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            station.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: kInk,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${brand?.name ?? station.brand ?? 'Marka bilinmiyor'} • ${_formatKm(station.distanceKm)}',
                            style: const TextStyle(fontSize: 12, color: kMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (station.address != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.place_outlined, size: 18, color: kMuted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          station.address!,
                          style: const TextStyle(fontSize: 12, color: kMuted),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5EDF3)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.local_gas_station_rounded,
                        size: 20,
                        color: brand?.color ?? kTeal,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          price == null
                              ? 'Bu istasyon için fiyat verisi yok.'
                              : '${state.selectedFuel?.short ?? 'Yakıt'} • ${price.isDistrictLevel ? 'İlçe fiyatı' : 'İl fiyatı'}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: kMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (price != null)
                        Text(
                          '${formatPrice(price.price)} TL',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: kInk,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: () => _openDirections(station),
                    style: FilledButton.styleFrom(
                      backgroundColor: kTeal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.directions_rounded, size: 21),
                    label: const Text(
                      'Yol tarifi al',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Fiyatlar marka ve il/ilçe bazlıdır; istasyon pompa fiyatı farklı olabilir. '
                  'İstasyon verisi © OpenStreetMap contributors.',
                  style: TextStyle(fontSize: 10, color: kMuted, height: 1.35),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openDirections(Station station) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${station.latitude},${station.longitude}'
      '&travelmode=driving',
    );

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Harita uygulaması açılamadı.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harita uygulaması açılamadı.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _openAllStationsInGoogleMaps() async {
    final origin = _origin;
    if (origin == null) return;

    final uri = Uri.parse(
      'https://www.google.com/maps/search/benzin+istasyonu/'
      '@${origin.latitude},${origin.longitude},13z',
    );

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harita uygulaması açılamadı.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _formatKm(double km) =>
      '${km.toStringAsFixed(1).replaceAll('.', ',')} km';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final data = state.data;
    final fuel = state.selectedFuel;

    if (data == null || fuel == null) {
      return const Center(child: CircularProgressIndicator(color: kTeal));
    }

    var visibleStations = _stations;
    if (_onlyWithPrice) {
      visibleStations = visibleStations
          .where((station) => _priceForStation(station, state) != null)
          .toList();
    }
    if (_onlyFavorites) {
      visibleStations = visibleStations
          .where((station) => state.isStationFavorite(station.id))
          .toList();
    }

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
              child: const Icon(Icons.map_outlined, color: kTeal, size: 23),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Yakınımdaki istasyonlar',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    'Haritada ve listede; fiyatı olmayan markalar da görünür.',
                    style: TextStyle(fontSize: 11.5, color: kMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5EDF3)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    _usingDevice
                        ? Icons.my_location_rounded
                        : Icons.place_outlined,
                    color: kTeal,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _originLabel.isEmpty
                              ? 'Konum seçilmedi'
                              : _originLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: kInk,
                          ),
                        ),
                        Text(
                          _usingDevice ? 'Cihaz konumu' : 'İlçe/il merkezi',
                          style: const TextStyle(fontSize: 10.5, color: kMuted),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _pickDistrict,
                    child: const Text('İlçe seç'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _useDeviceLocation,
                      icon: const Icon(Icons.gps_fixed_rounded, size: 17),
                      label: const Text('Konumumu kullan'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kTealDark,
                        side: const BorderSide(color: Color(0xFFCFE0E8)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                    ),
                  ),
                  if (_usingDevice) ...[
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => _syncFromState(state),
                      child: const Text('İlçeye dön'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text(
                    'Yarıçap',
                    style: TextStyle(fontSize: 11, color: kMuted),
                  ),
                  const SizedBox(width: 8),
                  for (final radius in [0.0, 5.0, 10.0, 20.0]) ...[
                    ChoiceChip(
                      label: Text(
                        radius == 0
                            ? 'Tümü'
                            : '${radius.toStringAsFixed(0)} km',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: _radiusKm == radius ? Colors.white : kInk,
                        ),
                      ),
                      selected: _radiusKm == radius,
                      showCheckmark: false,
                      onSelected: (_) => _setRadius(radius),
                      selectedColor: kTeal,
                      backgroundColor: const Color(0xFFF2F6F8),
                      side: BorderSide(
                        color: _radiusKm == radius
                            ? kTeal
                            : const Color(0xFFDDE7ED),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                    const SizedBox(width: 5),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _openAllStationsInGoogleMaps,
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text("Google Maps'te tüm istasyonları gör"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kTealDark,
                    side: const BorderSide(color: Color(0xFFCFE0E8)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: 280,
            child: _origin == null
                ? Container(
                    color: const Color(0xFFE8EFF3),
                    child: const Center(
                      child: Text(
                        'Harita için ilçe seç veya konumunu kullan.',
                        style: TextStyle(fontSize: 12, color: kMuted),
                      ),
                    ),
                  )
                : Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _origin!,
                          initialZoom: 13.5,
                          minZoom: 7,
                          maxZoom: 18,
                          interactionOptions: const InteractionOptions(
                            flags:
                                InteractiveFlag.all & ~InteractiveFlag.rotate,
                          ),
                          onTap: (_, _) => setState(() => _selected = null),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.yakitbul.yakitbul',
                            maxZoom: 19,
                          ),
                          MarkerLayer(
                            markers: [
                              if (_origin != null)
                                Marker(
                                  point: _origin!,
                                  width: _usingDevice ? 28 : 22,
                                  height: _usingDevice ? 28 : 22,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2563EB),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: _usingDevice ? 3 : 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.2,
                                          ),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ..._stations.map((station) {
                                final brand = _brandForStation(station);
                                final selected = _selected?.id == station.id;
                                return Marker(
                                  point: LatLng(
                                    station.latitude,
                                    station.longitude,
                                  ),
                                  width: selected ? 46 : 38,
                                  height: selected ? 46 : 38,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() => _selected = station);
                                      _showStationSheet(station, state);
                                    },
                                    child: _StationMarker(
                                      color: brand?.color ?? kTeal,
                                      selected: selected,
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ],
                      ),
                      if (_loading)
                        Positioned.fill(
                          child: Container(
                            color: Colors.white.withValues(alpha: 0.55),
                            child: const Center(
                              child: CircularProgressIndicator(color: kTeal),
                            ),
                          ),
                        ),
                      Positioned(
                        right: 8,
                        bottom: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text(
                            '© OpenStreetMap contributors',
                            style: TextStyle(fontSize: 8.5, color: kMuted),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        InfoBanner(
          message:
              'İstasyonlar seçili ilçenin yerel OpenStreetMap verisinden gelir. '
              'Fiyat verisi olmayan markalar da listede gösterilir.',
          icon: Icons.info_outline_rounded,
          backgroundColor: const Color(0xFFE8F4F8),
          foregroundColor: kTealDark,
        ),
        const SizedBox(height: 14),
        SectionTitle(
          title: 'Yakındaki istasyonlar',
          subtitle:
              '${visibleStations.length} istasyon • '
              '${_radiusKm == 0 ? 'seçili bölgedeki tüm istasyonlar' : '${_formatKm(_radiusKm)} çevresi'}',
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            FilterChip(
              label: const Text('Fiyatı olanlar'),
              selected: _onlyWithPrice,
              onSelected: (value) => setState(() => _onlyWithPrice = value),
              showCheckmark: false,
              selectedColor: kTeal.withValues(alpha: 0.12),
              backgroundColor: Colors.white,
              side: BorderSide(
                color: _onlyWithPrice ? kTeal : const Color(0xFFDDE7ED),
              ),
              labelStyle: TextStyle(
                fontSize: 10,
                color: _onlyWithPrice ? kTealDark : kMuted,
                fontWeight: FontWeight.w600,
              ),
              visualDensity: VisualDensity.compact,
            ),
            FilterChip(
              label: const Text('Favori istasyonlar'),
              selected: _onlyFavorites,
              onSelected: (value) => setState(() => _onlyFavorites = value),
              showCheckmark: false,
              selectedColor: kTeal.withValues(alpha: 0.12),
              backgroundColor: Colors.white,
              side: BorderSide(
                color: _onlyFavorites ? kTeal : const Color(0xFFDDE7ED),
              ),
              labelStyle: TextStyle(
                fontSize: 10,
                color: _onlyFavorites ? kTealDark : kMuted,
                fontWeight: FontWeight.w600,
              ),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (_error != null)
          _ErrorCard(message: _error!, onRetry: _load)
        else if (_loading && _stations.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 30),
            child: Center(child: CircularProgressIndicator(color: kTeal)),
          )
        else if (visibleStations.isEmpty)
          const EmptyState(
            icon: Icons.local_gas_station_outlined,
            title: 'İstasyon bulunamadı',
            message:
                'Bu bölgede kayıtlı istasyon bulunamadı. Farklı bir ilçe seç '
                'veya Google Maps bağlantısını kullan.',
          )
        else
          ...visibleStations.map(
            (station) => _StationCard(
              station: station,
              brand: _brandForStation(station),
              price: _priceForStation(station, state),
              fuel: fuel,
              favorite: state.isStationFavorite(station.id),
              onFavorite: () => state.toggleFavoriteStation(station.id),
              onTap: () => _showStationSheet(station, state),
              onDirections: () => _openDirections(station),
            ),
          ),
        const SizedBox(height: 10),
        const Text(
          'Liste OpenStreetMap’te kayıtlı istasyonları gösterir; eksik olabilir. '
          'Daha fazlası için Google Maps bağlantısını kullan. '
          'Harita verisi © OpenStreetMap contributors (ODbL).',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 10, color: Color(0xFF829AB1), height: 1.4),
        ),
      ],
    );
  }
}

class _StationMarker extends StatelessWidget {
  const _StationMarker({required this.color, required this.selected});

  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: selected ? 3 : 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: selected ? 12 : 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(
        Icons.local_gas_station_rounded,
        color: Colors.white,
        size: selected ? 23 : 18,
      ),
    );
  }
}

class _StationCard extends StatelessWidget {
  const _StationCard({
    required this.station,
    required this.brand,
    required this.price,
    required this.fuel,
    required this.favorite,
    required this.onFavorite,
    required this.onTap,
    required this.onDirections,
  });

  final Station station;
  final Brand? brand;
  final PriceEntry? price;
  final Fuel fuel;
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onTap;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EDF3)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (brand != null)
                  BrandBadge(brand: brand!, size: 42)
                else
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: kTeal.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.local_gas_station_rounded,
                      color: kTeal,
                      size: 20,
                    ),
                  ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        station.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: kInk,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        station.address ??
                            brand?.name ??
                            station.brand ??
                            'Akaryakıt istasyonu',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10.5, color: kMuted),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.near_me_outlined,
                            size: 13,
                            color: kTeal,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${station.distanceKm.toStringAsFixed(1).replaceAll('.', ',')} km',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: kTealDark,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (price != null)
                            Text(
                              '${formatPrice(price!.price)} TL/L',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: kInk,
                                fontWeight: FontWeight.w800,
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF2F6F8),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Fiyat yok',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: kMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: onDirections,
                          style: TextButton.styleFrom(
                            foregroundColor: Theme.of(context)
                                .colorScheme
                                .primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 0,
                            ),
                            minimumSize: const Size(0, 28),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: const Icon(Icons.directions_rounded, size: 16),
                          label: const Text(
                            'Yol tarifi al',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onFavorite,
                  tooltip: favorite ? 'Favorilerden çıkar' : 'Favorilere ekle',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    favorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 19,
                    color: favorite ? const Color(0xFFE11D48) : kMuted,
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

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, color: Color(0xFFB91C1C)),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Color(0xFF7F1D1D)),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 17),
            label: const Text('Tekrar dene'),
          ),
        ],
      ),
    );
  }
}
