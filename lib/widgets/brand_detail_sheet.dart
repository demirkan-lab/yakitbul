import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/price_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'common.dart';
import 'price_card.dart';

Future<void> showBrandDetail(BuildContext context, String brandId) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (context) => _BrandDetailSheet(brandId: brandId),
  );
}

class _BrandDetailSheet extends StatelessWidget {
  const _BrandDetailSheet({required this.brandId});

  final String brandId;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final data = state.data;
        final region = state.selectedRegion;
        final district = state.selectedDistrict;
        final brand = data?.brandById(brandId);
        if (data == null || region == null || brand == null) {
          return const SizedBox.shrink();
        }

        final prices = data.brandPricesForRegion(
          brand.id,
          region.id,
          districtId: district?.id,
        );
        final favorite = state.isFavorite(brand.id);
        final sourceDate = data.sourceFor(brand.id)?.sourceDate;

        return FractionallySizedBox(
          heightFactor: 0.62,
          child: Container(
            decoration: const BoxDecoration(
              color: kBackground,
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
                    child: Row(
                      children: [
                        BrandBadge(brand: brand, size: 54),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                brand.name,
                                style: const TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  color: kInk,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${region.name} • ${district?.name ?? 'Tüm ilçeler'}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: kMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close_rounded),
                          color: kMuted,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFE5EDF3)),
                          ),
                          child: Column(
                            children: [
                              for (var i = 0; i < prices.length; i++) ...[
                                _FuelPriceRow(
                                  fuel: data.fuelById(prices[i].fuelId),
                                  price: prices[i].price,
                                  minPrice: data.minPrice(
                                    region.id,
                                    prices[i].fuelId,
                                    districtId: district?.id,
                                  ),
                                  isDistrictPrice: prices[i].isDistrictLevel,
                                ),
                                if (i < prices.length - 1)
                                  const Divider(
                                    height: 22,
                                    color: Color(0xFFEDF2F6),
                                  ),
                              ],
                              if (prices.isEmpty)
                                const Text(
                                  'Bu bölge için fiyat bulunamadı.',
                                  style: TextStyle(color: kMuted),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        InfoBanner(
                          message:
                              '${brand.name} fiyatları ${brand.domain} adresinden derlenmiştir. '
                              'Tavsiye niteliğindeki fiyatlar istasyonda farklılık gösterebilir. '
                              'Son veri: ${sourceDate ?? formatDateTime(data.generatedAt)}',
                          icon: Icons.info_outline_rounded,
                          backgroundColor: const Color(0xFFE8F4F8),
                          foregroundColor: kTealDark,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border:
                                Border.all(color: const Color(0xFFE5EDF3)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: kTeal.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.show_chart_rounded,
                                  color: kTeal,
                                  size: 19,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'Fiyat geçmişi ve grafikler yakında.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: kMuted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8EFF3),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'YAKINDA',
                                  style: TextStyle(
                                    fontSize: 8,
                                    color: kMuted,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton.icon(
                        onPressed: () => state.toggleFavorite(brand.id),
                        style: FilledButton.styleFrom(
                          backgroundColor:
                              favorite ? const Color(0xFFE11D48) : kTeal,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: Icon(
                          favorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 20,
                        ),
                        label: Text(
                          favorite ? 'Favorilerden çıkar' : 'Favorilere ekle',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FuelPriceRow extends StatelessWidget {
  const _FuelPriceRow({
    required this.fuel,
    required this.price,
    required this.minPrice,
    required this.isDistrictPrice,
  });

  final Fuel? fuel;
  final double price;
  final double? minPrice;
  final bool isDistrictPrice;

  @override
  Widget build(BuildContext context) {
    final difference = minPrice == null ? null : price - minPrice!;
    final isCheapest = difference != null && difference.abs() < 0.001;

    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: kTeal.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            fuelIcon(fuel?.id ?? ''),
            size: 19,
            color: kTeal,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fuel?.name ?? 'Yakıt',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: kInk,
                ),
              ),
              Text(
                isDistrictPrice ? 'İlçe fiyatı' : 'İl fiyatı',
                style: TextStyle(
                  fontSize: 9.5,
                  color: isDistrictPrice ? kTeal : kMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (isCheapest)
                const Text(
                  'Bu bölgede en düşük',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: kGreen,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else if (difference != null && difference > 0)
                Text(
                  'En düşükten ${formatDifference(difference)} fazla',
                  style: const TextStyle(fontSize: 10.5, color: kMuted),
                ),
            ],
          ),
        ),
        Text(
          formatPrice(price),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: kInk,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(width: 3),
        Text(
          fuel?.unit ?? 'TL/L',
          style: const TextStyle(
            fontSize: 10,
            color: kMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
