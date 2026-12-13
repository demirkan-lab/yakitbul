import 'package:flutter/material.dart';

import '../models/price_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'common.dart';

IconData fuelIcon(String fuelId) {
  switch (fuelId) {
    case 'motorin':
      return Icons.local_shipping_rounded;
    case 'lpg':
      return Icons.local_fire_department_rounded;
    default:
      return Icons.local_gas_station_rounded;
  }
}

class PriceCard extends StatelessWidget {
  const PriceCard({
    super.key,
    required this.row,
    required this.fuel,
    required this.region,
    required this.district,
    required this.favorite,
    required this.onTap,
    required this.onFavorite,
  });

  final BrandPriceRow row;
  final Fuel fuel;
  final Region region;
  final District? district;
  final bool favorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: row.isCheapest
              ? const Color(0xFFBBF7D0)
              : const Color(0xFFE5EDF3),
        ),
        boxShadow: [
          BoxShadow(
            color: kNavy.withValues(alpha: 0.035),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BrandBadge(brand: row.brand),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              row.brand.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: kInk,
                              ),
                            ),
                          ),
                          if (row.isCheapest) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: kGreenLight,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'En Ucuz',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: kGreen,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(width: 2),
                          IconButton(
                            onPressed: onFavorite,
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(
                              minWidth: 30,
                              minHeight: 30,
                            ),
                            padding: EdgeInsets.zero,
                            tooltip: favorite
                                ? 'Favorilerden çıkar'
                                : 'Favorilere ekle',
                            icon: Icon(
                              favorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 18,
                              color: favorite ? const Color(0xFFE11D48) : kMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 13,
                            color: kMuted,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              row.isDistrictPrice
                                  ? '${district?.name ?? region.name} • İlçe fiyatı'
                                  : district != null
                                      ? '${region.name} • İl fiyatı'
                                      : '${region.name} • İl geneli',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: kMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (row.otherFuels.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          children: row.otherFuels.map((entry) {
                            final suffix = district != null &&
                                    !entry.isDistrictLevel
                                ? ' (İl)'
                                : '';
                            return Text(
                              '${_fuelLabel(entry.fuelId)}: ${formatPrice(entry.price)} TL$suffix',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF486581),
                                fontWeight: FontWeight.w500,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatPrice(row.entry.price),
                          style: const TextStyle(
                            fontSize: 22,
                            height: 1,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                            color: kInk,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text(
                            fuel.unit,
                            style: TextStyle(
                              fontSize: 10,
                              color: kMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      row.isCheapest
                          ? 'En düşük fiyat'
                          : row.difference == null
                              ? 'Favori'
                              : formatDifference(row.difference!),
                      style: TextStyle(
                        fontSize: 10.5,
                        color: row.isCheapest ? kGreen : kMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _fuelLabel(String fuelId) {
    switch (fuelId) {
      case 'motorin':
        return 'Motorin';
      case 'lpg':
        return 'LPG';
      default:
        return 'Benzin';
    }
  }
}
