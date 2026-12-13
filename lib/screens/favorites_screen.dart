import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_detail_sheet.dart';
import '../widgets/common.dart';
import '../widgets/price_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final data = state.data;
    final region = state.selectedRegion;
    final fuel = state.selectedFuel;

    if (state.isLoading || data == null || region == null || fuel == null) {
      return const Center(child: CircularProgressIndicator(color: kTeal));
    }

    final rows = state.favoriteRows;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            18,
            MediaQuery.paddingOf(context).top + 16,
            18,
            16,
          ),
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Favoriler',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${state.locationName} • ${fuel.short} • ${state.favorites.length} favori marka',
                style: const TextStyle(fontSize: 12, color: kMuted),
              ),
            ],
          ),
        ),
        Expanded(
          child: rows.isEmpty
              ? EmptyState(
                  icon: Icons.favorite_border_rounded,
                  title: state.favorites.isEmpty
                      ? 'Henüz favori yok'
                      : 'Bu yakıtta favori fiyatı yok',
                  message: state.favorites.isEmpty
                      ? 'Sık kullandığın markaları favorilere ekle; '
                          'fiyatlarını tek ekranda takip et.'
                      : 'Favori markalarının ${fuel.short} fiyatı bu bölgede '
                          'bulunmuyor. Farklı bir yakıt veya il seçebilirsin.',
                  action: FilledButton.icon(
                    onPressed: onBrowse,
                    icon: const Icon(Icons.local_gas_station_rounded, size: 18),
                    label: const Text('Fiyatlara göz at'),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  children: [
                    const InfoBanner(
                      message:
                          'Favori markaların fiyatları seçili il ve yakıta göre '
                          'gösterilir. Yakıt sekmesini Fiyatlar ekranından değiştirebilirsin.',
                      icon: Icons.tune_rounded,
                      backgroundColor: Color(0xFFE8F4F8),
                      foregroundColor: kTealDark,
                    ),
                    const SizedBox(height: 14),
                    ...rows.map(
                      (row) => PriceCard(
                        row: row,
                        fuel: fuel,
                        region: region,
                        district: state.selectedDistrict,
                        favorite: true,
                        onTap: () => showBrandDetail(context, row.brand.id),
                        onFavorite: () => state.toggleFavorite(row.brand.id),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
