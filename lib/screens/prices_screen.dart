import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/price_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/brand_detail_sheet.dart';
import '../widgets/common.dart';
import '../widgets/price_card.dart';
import '../widgets/region_picker.dart';
import 'settings_screen.dart';

class PricesScreen extends StatefulWidget {
  const PricesScreen({super.key});

  @override
  State<PricesScreen> createState() => _PricesScreenState();
}

class _PricesScreenState extends State<PricesScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final text = _searchController.text;
    final state = context.read<AppState>();
    if (state.query != text) {
      state.setQuery(text);
      setState(() {});
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _showChanges(
    BuildContext context,
    List<PriceChange> changes,
    List<Brand> brands,
    Fuel fuel,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (context) {
        final theme = Theme.of(context);
        final dark = theme.brightness == Brightness.dark;
        final ink = theme.colorScheme.onSurface;
        final muted = dark ? const Color(0xFF9FB3C8) : kMuted;

        return Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
          decoration: BoxDecoration(
            color: kBackground,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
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
                const SizedBox(height: 16),
                Text(
                  '${fuel.short} fiyat değişimleri',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: kInk,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Son veri çekiminde değişen fiyatlar',
                  style: TextStyle(fontSize: 11.5, color: muted),
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: changes.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 18,
                      color: dark
                          ? const Color(0xFF22314A)
                          : const Color(0xFFE5EDF3),
                    ),
                    itemBuilder: (context, index) {
                      final change = changes[index];
                      Brand? brand;
                      for (final item in brands) {
                        if (item.id == change.brandId) {
                          brand = item;
                          break;
                        }
                      }
                      final isUp = change.isIncrease;
                      return Row(
                        children: [
                          Icon(
                            isUp
                                ? Icons.trending_up_rounded
                                : Icons.trending_down_rounded,
                            color: isUp
                                ? const Color(0xFFB91C1C)
                                : kGreen,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  brand?.name ?? change.brandId,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${formatPrice(change.oldPrice)} → '
                                  '${formatPrice(change.newPrice)} TL/L',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isUp
                                  ? const Color(0xFFFEE2E2)
                                  : kGreenLight,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${isUp ? '+' : ''}${formatPrice(change.change)} '
                              '(%${formatPrice(change.changePercent.abs())})',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: isUp
                                    ? const Color(0xFFB91C1C)
                                    : kGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (state.isLoading) {
      return const _LoadingView();
    }

    if (state.error != null || state.data == null) {
      return _ErrorView(
        message: state.error ?? 'Veri bulunamadı.',
        onRetry: state.load,
      );
    }

    final data = state.data!;
    final region = state.selectedRegion;
    final fuel = state.selectedFuel;

    if (region == null || fuel == null) {
      return const _LoadingView();
    }

    final rows = state.visibleRows;
    final changes = data.changesFor(
      region.id,
      fuel.id,
      districtId: state.selectedDistrict?.id,
    );

    return Column(
      children: [
        _Header(
          data: data,
          region: region,
          district: state.selectedDistrict,
          onRegionTap: () async {
            final choice = await showLocationPicker(
              context,
              data: data,
              selectedRegion: region,
              selectedDistrict: state.selectedDistrict,
            );
            if (choice != null) {
              state.selectRegion(choice.region, district: choice.district);
            }
          },
          onRefresh: () async {
            final ok = await state.refresh();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  ok
                      ? 'Fiyatlar yenilendi.'
                      : 'Bağlantı kurulamadı; mevcut veriler gösteriliyor.',
                ),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          onSettings: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const SettingsScreen(),
              ),
            );
          },
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              await state.refresh();
            },
            color: kTeal,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              children: [
                InfoBanner(
                  message: state.selectedDistrict == null
                      ? 'Fiyatlar markaların il bazlı tavsiye fiyatlarıdır; '
                          'istasyon pompa fiyatı farklı olabilir.'
                      : '${state.selectedDistrict!.name} seçili: Shell ilçe fiyatı, '
                          'diğer markalar il fiyatı gösterir. Pompa fiyatı farklı olabilir.',
                ),
                if (data.failedSources.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  InfoBanner(
                    message:
                        'Bazı kaynaklar güncellenemedi. Eski veriler gösteriliyor olabilir.',
                    icon: Icons.cloud_off_rounded,
                    backgroundColor: const Color(0xFFFEE2E2),
                    foregroundColor: const Color(0xFF991B1B),
                  ),
                ],
                const SizedBox(height: 14),
                _FuelTabs(
                  fuels: data.fuels,
                  selectedId: fuel.id,
                  onSelected: state.selectFuel,
                ),
                if (changes.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _ChangeBanner(
                    changes: changes,
                    brands: data.brands,
                    fuel: fuel,
                    onTap: () => _showChanges(context, changes, data.brands, fuel),
                  ),
                ],
                const SizedBox(height: 12),
                _SortBar(
                  value: state.sort,
                  onChanged: state.setSort,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Marka ara...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              state.setQuery('');
                            },
                            icon: const Icon(Icons.close_rounded, size: 19),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                SectionTitle(
                  title: '${fuel.short} fiyatları',
                  subtitle:
                      '${rows.length} marka • ${state.locationName} • ${formatTime(data.generatedAt)} itibarıyla',
                  trailing: _AverageBadge(
                    value: data.averagePrice(
                      region.id,
                      fuel.id,
                      districtId: state.selectedDistrict?.id,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (rows.isEmpty)
                  _EmptyPrices(
                    isSearch: state.query.trim().isNotEmpty,
                    fuel: fuel,
                    onShowBenzin: () => state.selectFuel('benzin95'),
                  )
                else
                  ...rows.map(
                    (row) => PriceCard(
                      key: ValueKey(
                        '${row.brand.id}-${region.id}-${fuel.id}',
                      ),
                      row: row,
                      fuel: fuel,
                      region: region,
                      district: state.selectedDistrict,
                      favorite: state.isFavorite(row.brand.id),
                      onTap: () => showBrandDetail(context, row.brand.id),
                      onFavorite: () => state.toggleFavorite(row.brand.id),
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  'Veri çekme: ${formatDateTime(data.generatedAt)} • '
                  'Kaynak tarihleri markaya göre değişebilir.\n'
                  'Kaynak: ${data.brands.map((brand) => brand.name).join(', ')}. '
                  '${data.disclaimer}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF829AB1),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ChangeBanner extends StatelessWidget {
  const _ChangeBanner({
    required this.changes,
    required this.brands,
    required this.fuel,
    required this.onTap,
  });

  final List<PriceChange> changes;
  final List<Brand> brands;
  final Fuel fuel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final first = changes.first;
    Brand? brand;
    for (final item in brands) {
      if (item.id == first.brandId) {
        brand = item;
        break;
      }
    }

    final isUp = first.isIncrease;
    final background =
        isUp ? const Color(0xFFFFF1F2) : const Color(0xFFF0FDF4);
    final foreground =
        isUp ? const Color(0xFF9F1239) : const Color(0xFF166534);
    final icon = isUp
        ? Icons.trending_up_rounded
        : Icons.trending_down_rounded;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: foreground, size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${brand?.name ?? first.brandId}: '
                  '${formatPrice(first.oldPrice)} → ${formatPrice(first.newPrice)} TL '
                  '(${isUp ? '+' : ''}${formatPrice(first.change)})'
                  '${changes.length > 1 ? ' • ${changes.length - 1} değişim daha' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 19,
                color: Color(0xFF9AAEBF),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.data,
    required this.region,
    required this.district,
    required this.onRegionTap,
    required this.onRefresh,
    required this.onSettings,
  });

  final PriceDataSet data;
  final Region region;
  final District? district;
  final VoidCallback onRegionTap;
  final Future<void> Function() onRefresh;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final primary = Theme.of(context).colorScheme.primary;
    final middle = Color.lerp(kNavy, primary, 0.55)!;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(26)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [kNavy, middle, primary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -50,
              top: -70,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.055),
                ),
              ),
            ),
            Positioned(
              left: -40,
              bottom: -90,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.035),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(18, topPadding + 12, 14, 18),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: const Icon(
                          Icons.local_gas_station_rounded,
                          color: Colors.white,
                          size: 23,
                        ),
                      ),
                      const SizedBox(width: 11),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'YakıtBul',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 25,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.6,
                                height: 1.05,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Türkiye Güncel Akaryakıt Fiyatları',
                              style: TextStyle(
                                color: Color(0xFFB8D9E5),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: onSettings,
                        tooltip: 'Ayarlar',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.10),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.settings_outlined, size: 20),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: onRefresh,
                        tooltip: 'Yenile',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.10),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Material(
                          color: Colors.white.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(13),
                          child: InkWell(
                            onTap: onRegionTap,
                            borderRadius: BorderRadius.circular(13),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.17),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    color: Color(0xFFB8D9E5),
                                    size: 19,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'KONUM',
                                          style: TextStyle(
                                            color: Color(0xFF8FC2D4),
                                            fontSize: 8.5,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.7,
                                          ),
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          district?.name ?? region.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        if (district != null)
                                          Text(
                                            region.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Color(0xFFB8D9E5),
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          )
                                        else
                                          const Text(
                                            'Tüm ilçeler',
                                            style: TextStyle(
                                              color: Color(0xFFB8D9E5),
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: Colors.white70,
                                    size: 21,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F766E),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.13),
                          ),
                        ),
                        child: Row(
                          children: [
                            const StatusDot(
                              color: Color(0xFF6EE7B7),
                              size: 7,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Güncel • ${formatTime(data.generatedAt)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Text(
                        '${data.brands.length} marka • ${data.regions.length} bölge',
                        style: const TextStyle(
                          color: Color(0xFF9FC8D6),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        'İl bazlı tavsiye fiyatları',
                        style: TextStyle(
                          color: Color(0xFF9FC8D6),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FuelTabs extends StatelessWidget {
  const _FuelTabs({
    required this.fuels,
    required this.selectedId,
    required this.onSelected,
  });

  final List<Fuel> fuels;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < fuels.length; i++) ...[
          if (i > 0) const SizedBox(width: 7),
          Expanded(child: _fuelTab(fuels[i])),
        ],
      ],
    );
  }

  Widget _fuelTab(Fuel fuel) {
    final selected = fuel.id == selectedId;
    return Material(
      color: selected ? kTeal : Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: () => onSelected(fuel.id),
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected ? kTeal : const Color(0xFFDDE7ED),
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: kTeal.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                fuelIcon(fuel.id),
                size: 16,
                color: selected ? Colors.white : kMuted,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  fuel.id == 'benzin95'
                      ? 'Benzin'
                      : fuel.id == 'motorin'
                          ? 'Motorin'
                          : 'LPG',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color:
                        selected ? Colors.white : const Color(0xFF486581),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SortBar extends StatelessWidget {
  const _SortBar({required this.value, required this.onChanged});

  final PriceSort value;
  final ValueChanged<PriceSort> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE8EFF3),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          _SortButton(
            label: 'En Düşük Fiyat',
            selected: value == PriceSort.cheapest,
            onTap: () => onChanged(PriceSort.cheapest),
          ),
          _SortButton(
            label: 'Tüm Firmalar',
            selected: value == PriceSort.all,
            onTap: () => onChanged(PriceSort.all),
          ),
        ],
      ),
    );
  }
}

class _SortButton extends StatelessWidget {
  const _SortButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: kNavy.withValues(alpha: 0.07),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? kInk : kMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AverageBadge extends StatelessWidget {
  const _AverageBadge({required this.value});

  final double? value;

  @override
  Widget build(BuildContext context) {
    if (value == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: kTeal.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Text(
            'ORTALAMA',
            style: TextStyle(
              fontSize: 8,
              color: kTealDark,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
          Text(
            '${formatPrice(value)} TL',
            style: const TextStyle(
              fontSize: 12,
              color: kTealDark,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPrices extends StatelessWidget {
  const _EmptyPrices({
    required this.isSearch,
    required this.fuel,
    required this.onShowBenzin,
  });

  final bool isSearch;
  final Fuel fuel;
  final VoidCallback onShowBenzin;

  @override
  Widget build(BuildContext context) {
    if (isSearch) {
      return const EmptyState(
        icon: Icons.search_off_rounded,
        title: 'Marka bulunamadı',
        message: 'Arama metnini değiştirip tekrar dene.',
      );
    }

    return EmptyState(
      icon: Icons.local_fire_department_rounded,
      title: '${fuel.short} için veri yok',
      message: fuel.id == 'lpg'
          ? 'LPG fiyatı şu an yalnızca Petrol Ofisi için yayınlanıyor. '
              'Diğer markaların LPG verisi eklendiğinde burada görünecek.'
          : 'Bu bölge için seçili yakıtta fiyat bulunamadı.',
      action: fuel.id == 'lpg'
          ? TextButton(
              onPressed: onShowBenzin,
              child: const Text('Benzin fiyatlarına dön'),
            )
          : null,
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: kTeal),
          SizedBox(height: 14),
          Text(
            'Fiyatlar yükleniyor...',
            style: TextStyle(color: kMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 48, color: kMuted),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Tekrar dene'),
            ),
          ],
        ),
      ),
    );
  }
}
