import 'package:flutter_test/flutter_test.dart';
import 'package:yakitbul/models/price_data.dart';

void main() {
  test('PriceDataSet fiyat ve ortalama sorgularını doğru yapar', () {
    final data = PriceDataSet.fromJson({
      'generatedAt': '2026-12-13T09:15:00.000Z',
      'brands': [
        {
          'id': 'opet',
          'name': 'Opet',
          'short': 'OP',
          'color': '#0B5FA5',
          'source': 'https://www.opet.com.tr/akaryakit-fiyatlari',
        },
        {
          'id': 'petrol-ofisi',
          'name': 'Petrol Ofisi',
          'short': 'PO',
          'color': '#D71920',
          'source': 'https://www.petrolofisi.com.tr/akaryakit-fiyatlari',
        },
      ],
      'fuels': [
        {'id': 'benzin95', 'name': 'Benzin', 'short': 'Benzin', 'unit': 'TL/L'},
        {'id': 'motorin', 'name': 'Motorin', 'short': 'Motorin', 'unit': 'TL/L'},
      ],
      'regions': [
        {
          'id': 'tr-34-avrupa',
          'plate': 34,
          'name': 'İstanbul (Avrupa)',
          'cityName': 'İstanbul',
          'subName': 'Avrupa',
        },
        {
          'id': 'tr-06',
          'plate': 6,
          'name': 'Ankara',
          'cityName': 'Ankara',
          'subName': null,
        },
      ],
      'prices': [
        {
          'brandId': 'opet',
          'fuelId': 'benzin95',
          'regionId': 'tr-34-avrupa',
          'price': 74.90,
          'updatedAt': '2026-12-13T09:15:00.000Z',
        },
        {
          'brandId': 'petrol-ofisi',
          'fuelId': 'benzin95',
          'regionId': 'tr-34-avrupa',
          'price': 75.10,
          'updatedAt': '2026-12-13T09:15:00.000Z',
        },
        {
          'brandId': 'opet',
          'fuelId': 'motorin',
          'regionId': 'tr-34-avrupa',
          'price': 85.90,
          'updatedAt': '2026-12-13T09:15:00.000Z',
        },
      ],
      'sources': [
        {'brandId': 'opet', 'ok': true, 'count': 2},
        {'brandId': 'petrol-ofisi', 'ok': true, 'count': 1},
      ],
      'disclaimer': 'Test',
    });

    expect(data.brands.length, 2);
    expect(data.regions.length, 2);
    expect(
      data
          .priceFor(
            brandId: 'opet',
            fuelId: 'benzin95',
            regionId: 'tr-34-avrupa',
          )
          ?.price,
      74.90,
    );
    expect(data.minPrice('tr-34-avrupa', 'benzin95'), 74.90);
    expect(data.averagePrice('tr-34-avrupa', 'benzin95'), closeTo(75.0, 0.001));
    expect(data.brandsWithFuel('tr-34-avrupa', 'benzin95'), 2);
    expect(data.failedSources, isEmpty);
  });

  test('ilçe fiyatı il fiyatına göre önceliklidir', () {
    final data = PriceDataSet.fromJson({
      'generatedAt': '2026-12-13T09:15:00.000Z',
      'brands': [
        {
          'id': 'shell',
          'name': 'Shell',
          'short': 'SH',
          'color': '#C8102E',
          'source': 'https://pompafiyat.turkiyeshell.com/prices',
        },
        {
          'id': 'opet',
          'name': 'Opet',
          'short': 'OP',
          'color': '#0B5FA5',
          'source': 'https://www.opet.com.tr/akaryakit-fiyatlari',
        },
      ],
      'fuels': [
        {'id': 'benzin95', 'name': 'Benzin', 'short': 'Benzin', 'unit': 'TL/L'},
      ],
      'regions': [
        {
          'id': 'tr-01',
          'plate': 1,
          'name': 'Adana',
          'cityName': 'Adana',
          'subName': null,
          'latitude': 37.0,
          'longitude': 35.3,
        },
      ],
      'districts': [
        {
          'id': 'tr-01-seyhan',
          'regionId': 'tr-01',
          'plate': 1,
          'name': 'Seyhan',
          'latitude': 36.99,
          'longitude': 35.3,
        },
        {
          'id': 'tr-01-ceyhan',
          'regionId': 'tr-01',
          'plate': 1,
          'name': 'Ceyhan',
          'latitude': 37.02,
          'longitude': 35.81,
        },
      ],
      'prices': [
        {
          'brandId': 'shell',
          'fuelId': 'benzin95',
          'regionId': 'tr-01',
          'districtId': 'tr-01-seyhan',
          'price': 76.10,
          'updatedAt': '2026-12-13T09:15:00.000Z',
        },
        {
          'brandId': 'shell',
          'fuelId': 'benzin95',
          'regionId': 'tr-01',
          'districtId': null,
          'price': 76.50,
          'updatedAt': '2026-12-13T09:15:00.000Z',
        },
        {
          'brandId': 'opet',
          'fuelId': 'benzin95',
          'regionId': 'tr-01',
          'districtId': null,
          'price': 75.00,
          'updatedAt': '2026-12-13T09:15:00.000Z',
        },
      ],
      'sources': [
        {'brandId': 'shell', 'ok': true, 'count': 2},
        {'brandId': 'opet', 'ok': true, 'count': 1},
      ],
      'disclaimer': 'Test',
    });

    expect(data.districts.length, 2);
    expect(data.districtsForRegion('tr-01').length, 2);
    expect(
      data
          .priceFor(
            brandId: 'shell',
            fuelId: 'benzin95',
            regionId: 'tr-01',
            districtId: 'tr-01-seyhan',
          )
          ?.price,
      76.10,
    );
    // Shell ilçe bazlı yayınlıyor; Ceyhan'da Shell kaydı yoksa il fiyatına düşmez.
    expect(
      data.priceFor(
        brandId: 'shell',
        fuelId: 'benzin95',
        regionId: 'tr-01',
        districtId: 'tr-01-ceyhan',
      ),
      isNull,
    );
    // Opet il bazlı; ilçe seçiliyken il fiyatına düşebilir.
    expect(
      data
          .priceFor(
            brandId: 'opet',
            fuelId: 'benzin95',
            regionId: 'tr-01',
            districtId: 'tr-01-ceyhan',
          )
          ?.price,
      75.00,
    );
    expect(
      data.pricesForRegionFuel(
        'tr-01',
        'benzin95',
        districtId: 'tr-01-ceyhan',
      ).length,
      1,
    );
    expect(
      data.pricesForRegionFuel(
        'tr-01',
        'benzin95',
        districtId: 'tr-01-ceyhan',
      ).first.brandId,
      'opet',
    );
    expect(
      data.pricesForRegionFuel(
        'tr-01',
        'benzin95',
        districtId: 'tr-01-seyhan',
      ).length,
      2,
    );
    expect(
      data.pricesForRegionFuel(
        'tr-01',
        'benzin95',
        districtId: 'tr-01-seyhan',
      ).first.price,
      75.00,
    );
  });

  test('fiyat değişimleri ilçe ve marka kapsamına göre filtrelenir', () {
    final data = PriceDataSet.fromJson({
      'generatedAt': '2026-12-13T12:00:00.000Z',
      'brands': [
        {
          'id': 'shell',
          'name': 'Shell',
          'short': 'SH',
          'color': '#C8102E',
          'source': 'https://pompafiyat.turkiyeshell.com/prices',
        },
        {
          'id': 'opet',
          'name': 'Opet',
          'short': 'OP',
          'color': '#0B5FA5',
          'source': 'https://www.opet.com.tr/akaryakit-fiyatlari',
        },
      ],
      'fuels': [
        {'id': 'benzin95', 'name': 'Benzin', 'short': 'Benzin', 'unit': 'TL/L'},
      ],
      'regions': [
        {
          'id': 'tr-01',
          'plate': 1,
          'name': 'Adana',
          'cityName': 'Adana',
          'subName': null,
        },
      ],
      'districts': [
        {
          'id': 'tr-01-seyhan',
          'regionId': 'tr-01',
          'plate': 1,
          'name': 'Seyhan',
          'latitude': 36.99,
          'longitude': 35.3,
        },
        {
          'id': 'tr-01-ceyhan',
          'regionId': 'tr-01',
          'plate': 1,
          'name': 'Ceyhan',
          'latitude': 37.02,
          'longitude': 35.81,
        },
      ],
      'prices': [
        {
          'brandId': 'shell',
          'fuelId': 'benzin95',
          'regionId': 'tr-01',
          'districtId': 'tr-01-seyhan',
          'price': 76.10,
          'updatedAt': '2026-12-13T12:00:00.000Z',
        },
        {
          'brandId': 'opet',
          'fuelId': 'benzin95',
          'regionId': 'tr-01',
          'price': 75.00,
          'updatedAt': '2026-12-13T12:00:00.000Z',
        },
      ],
      'changes': [
        {
          'brandId': 'shell',
          'fuelId': 'benzin95',
          'regionId': 'tr-01',
          'districtId': 'tr-01-seyhan',
          'oldPrice': 76.10,
          'newPrice': 77.10,
          'change': 1.0,
          'changePercent': 1.31,
          'changedAt': '2026-12-13T12:00:00.000Z',
        },
        {
          'brandId': 'shell',
          'fuelId': 'benzin95',
          'regionId': 'tr-01',
          'districtId': 'tr-01-ceyhan',
          'oldPrice': 76.10,
          'newPrice': 78.10,
          'change': 2.0,
          'changePercent': 2.63,
          'changedAt': '2026-12-13T12:00:00.000Z',
        },
        {
          'brandId': 'shell',
          'fuelId': 'benzin95',
          'regionId': 'tr-01',
          'oldPrice': 76.50,
          'newPrice': 79.50,
          'change': 3.0,
          'changePercent': 3.92,
          'changedAt': '2026-12-13T12:00:00.000Z',
        },
        {
          'brandId': 'opet',
          'fuelId': 'benzin95',
          'regionId': 'tr-01',
          'oldPrice': 75.50,
          'newPrice': 75.00,
          'change': -0.5,
          'changePercent': -0.66,
          'changedAt': '2026-12-13T12:00:00.000Z',
        },
      ],
      'sources': [
        {'brandId': 'shell', 'ok': true, 'count': 1},
        {'brandId': 'opet', 'ok': true, 'count': 1},
      ],
      'disclaimer': 'Test',
    });

    final seyhan = data.changesForRegion(
      'tr-01',
      districtId: 'tr-01-seyhan',
    );
    expect(seyhan.length, 2);
    expect(seyhan.first.brandId, 'shell');
    expect(seyhan.first.districtId, 'tr-01-seyhan');
    expect(seyhan.last.brandId, 'opet');
    expect(seyhan.last.districtId, isNull);

    final province = data.changesForRegion('tr-01');
    expect(province.map((change) => change.brandId), ['shell', 'opet']);
    expect(
      province.every((change) => change.districtId == null),
      isTrue,
    );

    expect(
      data
          .changesFor(
            'tr-01',
            'benzin95',
            districtId: 'tr-01-seyhan',
          )
          .length,
      2,
    );
  });
}
