import fs from 'node:fs/promises';
import path from 'node:path';
import * as cheerio from 'cheerio';

import {
  CITIES,
  ISTANBUL_EUROPEAN,
  normalizeName,
  regionId,
} from './lib/cities.mjs';

const OUT_FILE = path.resolve('data/prices.json');
const DISTRICTS_FILE = path.resolve('data/districts.json');

const UA =
  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 ' +
  '(KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36';

const BRANDS = [
  {
    id: 'opet',
    name: 'Opet',
    short: 'OP',
    color: '#0B5FA5',
    source: 'https://www.opet.com.tr/akaryakit-fiyatlari',
  },
  {
    id: 'petrol-ofisi',
    name: 'Petrol Ofisi',
    short: 'PO',
    color: '#D71920',
    source: 'https://www.petrolofisi.com.tr/akaryakit-fiyatlari',
  },
  {
    id: 'aytemiz',
    name: 'Aytemiz',
    short: 'AY',
    color: '#B30000',
    source: 'https://aytemiz.com.tr/akaryakit-fiyatlari/benzin-fiyatlari',
  },
  {
    id: 'shell',
    name: 'Shell',
    short: 'SH',
    color: '#C8102E',
    source: 'https://pompafiyat.turkiyeshell.com/prices',
  },
];

const FUELS = [
  { id: 'benzin95', name: 'Benzin (95 Oktan)', short: 'Benzin', unit: 'TL/L' },
  { id: 'motorin', name: 'Motorin (Dizel)', short: 'Motorin', unit: 'TL/L' },
  { id: 'lpg', name: 'LPG (Otogaz)', short: 'LPG', unit: 'TL/L' },
];

const REGIONS = CITIES.flatMap(([plate, name]) => {
  if (plate === 34) {
    return [
      {
        id: 'tr-34-avrupa',
        plate,
        name: 'İstanbul (Avrupa)',
        cityName: 'İstanbul',
        subName: 'Avrupa',
      },
      {
        id: 'tr-34-anadolu',
        plate,
        name: 'İstanbul (Anadolu)',
        cityName: 'İstanbul',
        subName: 'Anadolu',
      },
    ];
  }
  return [{ id: regionId(plate), plate, name, cityName: name, subName: null }];
});

const ascii = normalizeName;

const CITY_BY_KEY = new Map(CITIES.map(([plate, name]) => [ascii(name), regionId(plate)]));
CITY_BY_KEY.set('afyon', regionId(3));
CITY_BY_KEY.set('hakkari', regionId(30));
CITY_BY_KEY.set('kahramanmaras', regionId(46));
CITY_BY_KEY.set('sanliurfa', regionId(63));
CITY_BY_KEY.set('istanbul', regionId(34));

function resolveRegion(label) {
  const key = ascii(label);
  if (key.includes('istanbul') && key.includes('avrupa')) return 'tr-34-avrupa';
  if (key.includes('istanbul') && key.includes('anadolu')) return 'tr-34-anadolu';
  return CITY_BY_KEY.get(key) ?? null;
}

function numberFrom(value) {
  if (typeof value === 'number') return Number.isFinite(value) ? value : null;
  const match = String(value ?? '').replace(/\s+/g, ' ').match(/(\d+[.,]\d+)/);
  if (!match) return null;
  const n = Number(match[1].replace(',', '.'));
  return Number.isFinite(n) ? n : null;
}

function plausible(n) {
  return typeof n === 'number' && n >= 20 && n <= 150;
}

async function fetchText(url) {
  const response = await fetch(url, {
    headers: {
      'user-agent': UA,
      'accept-language': 'tr-TR,tr;q=0.9,en;q=0.7',
      accept: 'text/html,application/json;q=0.9,*/*;q=0.8',
    },
  });
  if (!response.ok) {
    throw new Error(`HTTP ${response.status} ${response.statusText}`);
  }
  return { text: await response.text(), contentType: response.headers.get('content-type') ?? '' };
}

async function fetchOpet() {
  const { text } = await fetchText('https://api.opet.com.tr/api/fuelprices/allprices');
  const data = JSON.parse(text);
  const rows = [];

  for (const province of data) {
    const region =
      province.provinceName.includes('ANADOLU')
        ? 'tr-34-anadolu'
        : province.provinceName.includes('AVRUPA')
          ? 'tr-34-avrupa'
          : regionId(province.provinceCode);

    const byCode = new Map(province.prices.map((p) => [p.productCode, p.amount]));
    const benzin = byCode.get('A100');
    const motorin = byCode.get('A121') ?? byCode.get('A128');

    if (plausible(benzin)) rows.push({ brandId: 'opet', fuelId: 'benzin95', regionId: region, price: benzin });
    if (plausible(motorin)) rows.push({ brandId: 'opet', fuelId: 'motorin', regionId: region, price: motorin });
  }

  let sourceDate = null;
  try {
    const last = await fetchText('https://api.opet.com.tr/api/fuelprices/lastupdate');
    const parsed = JSON.parse(last.text);
    sourceDate = parsed.lastUpdateDate ?? null;
  } catch {
    // Tarih alınamazsa fiyatlar yine de kullanılabilir.
  }

  return { rows, sourceDate };
}

async function fetchPetrolOfisi() {
  const { text } = await fetchText('https://www.petrolofisi.com.tr/akaryakit-fiyatlari');
  const $ = cheerio.load(text);
  const rows = [];

  $('table.table-prices tbody tr').each((_, tr) => {
    const cells = $(tr).find('td');
    if (cells.length < 7) return;

    const label = $(cells[0]).text().trim() || $(tr).attr('data-disctrict-name') || '';
    const region = resolveRegion(label);
    if (!region) return;

    const benzin = numberFrom($(cells[1]).text());
    const motorin = numberFrom($(cells[2]).text());
    const lpg = numberFrom($(cells[6]).text());

    if (plausible(benzin)) rows.push({ brandId: 'petrol-ofisi', fuelId: 'benzin95', regionId: region, price: benzin });
    if (plausible(motorin)) rows.push({ brandId: 'petrol-ofisi', fuelId: 'motorin', regionId: region, price: motorin });
    if (plausible(lpg)) rows.push({ brandId: 'petrol-ofisi', fuelId: 'lpg', regionId: region, price: lpg });
  });

  return { rows, sourceDate: null };
}

async function fetchAytemiz() {
  const { text } = await fetchText('https://aytemiz.com.tr/akaryakit-fiyatlari/benzin-fiyatlari');
  const $ = cheerio.load(text);
  const rows = [];

  $('table#fuel-price-table tr').each((_, tr) => {
    const cells = $(tr).find('td');
    if (cells.length < 3) return;

    const label = $(cells[0]).text().trim();
    const region = resolveRegion(label);
    if (!region) return;

    const benzin = numberFrom($(cells[1]).text());
    const motorin = numberFrom($(cells[2]).text());

    if (plausible(benzin)) rows.push({ brandId: 'aytemiz', fuelId: 'benzin95', regionId: region, price: benzin });
    if (plausible(motorin)) rows.push({ brandId: 'aytemiz', fuelId: 'motorin', regionId: region, price: motorin });
  });

  return { rows, sourceDate: null };
}

async function loadDistricts() {
  const raw = await fs.readFile(DISTRICTS_FILE, 'utf8');
  const data = JSON.parse(raw);
  if (!Array.isArray(data.districts) || data.districts.length < 900) {
    throw new Error('data/districts.json geçersiz. Önce npm run districts:build çalıştır.');
  }
  return data;
}

const SHELL_PRODUCTS = {
  '37  ': 'benzin95',
  '34  ': 'motorin',
  '5   ': 'lpg',
};

const SHELL_ALIASES = {
  eyup: 'eyupsultan',
  'gazi osmanpasa': 'gaziosmanpasa',
  konyaeregli: 'eregli',
  'konya eregli': 'eregli',
  'karad eregli': 'eregli',
  'marmara ereglisi': 'marmaraereglisi',
  ondokuzmayis: '19 mayis',
  's kochisar': 'sereflikochisar',
  kazan: 'kahramankazan',
  'm kemalpasa': 'mustafakemalpasa',
};

function median(values) {
  if (values.length === 0) return null;
  const sorted = [...values].sort((a, b) => a - b);
  const mid = Math.floor(sorted.length / 2);
  return sorted.length % 2 === 0
    ? (sorted[mid - 1] + sorted[mid]) / 2
    : sorted[mid];
}

async function fetchShell(officialDistricts) {
  const [pricesResponse, sourcesResponse] = await Promise.all([
    fetchText('https://pompafiyat.turkiyeshell.com/api/Public/prices'),
    fetchText('https://pompafiyat.turkiyeshell.com/api/Public/sources'),
  ]);

  const shell = JSON.parse(pricesResponse.text);
  let sourceDate = null;
  try {
    sourceDate = JSON.parse(sourcesResponse.text)?.EFFECTIVE_DATE?.content ?? null;
  } catch {
    // Tarih alınamazsa fiyatlar yine de kullanılabilir.
  }

  const byPlate = new Map();
  for (const district of officialDistricts) {
    if (!byPlate.has(district.plate)) byPlate.set(district.plate, new Map());
    byPlate.get(district.plate).set(normalizeName(district.name), district);
  }

  const districtRows = new Map();
  const fallbackPrices = new Map();
  const unmatched = [];

  for (const group of shell.groups ?? []) {
    const plate = Number(group.cityCode);
    const provinceRegion = regionId(plate);
    const counties = group.counties ?? [];

    for (const county of counties) {
      let key = normalizeName(county.countyName);
      key = SHELL_ALIASES[key] ?? key;
      const district = byPlate.get(plate)?.get(key);

      // İstanbul'daki "ISTANBUL_AVR" gibi toplu kayıtlar ilçe değildir.
      const isAggregate =
        key === 'istanbul avr' || key === 'bogazkoy' || key === 'merkez';

      let region = district?.regionId ?? provinceRegion;
      if (plate === 34 && !district) {
        region = key === 'istanbul avr' ? 'tr-34-avrupa' : 'tr-34-anadolu';
      }

      for (const [productCode, fuelId] of Object.entries(SHELL_PRODUCTS)) {
        const price = county.prices?.[productCode];
        if (!plausible(price)) continue;

        if (!fallbackPrices.has(region)) fallbackPrices.set(region, new Map());
        const byFuel = fallbackPrices.get(region);
        if (!byFuel.has(fuelId)) byFuel.set(fuelId, []);
        byFuel.get(fuelId).push(price);

        if (!district) {
          if (!isAggregate) unmatched.push(`${plate} ${county.countyName}`);
          continue;
        }

        const rowKey = `${district.id}|${fuelId}`;
        districtRows.set(rowKey, {
          brandId: 'shell',
          fuelId,
          regionId: district.regionId,
          districtId: district.id,
          price,
        });
      }
    }
  }

  const rows = [...districtRows.values()];

  for (const [region, byFuel] of fallbackPrices) {
    for (const [fuelId, values] of byFuel) {
      const value = median(values);
      if (value == null) continue;
      rows.push({
        brandId: 'shell',
        fuelId,
        regionId: region,
        districtId: null,
        price: Math.round(value * 100) / 100,
      });
    }
  }

  return {
    rows,
    sourceDate,
    meta: {
      shellCounties: rows.filter((row) => row.districtId).length,
      unmatchedCounties: unmatched.length,
    },
  };
}

function coverage(rows) {
  const regions = new Set(rows.map((row) => row.regionId));
  const fuels = new Set(rows.map((row) => row.fuelId));
  return { count: rows.length, regions: regions.size, fuels: [...fuels] };
}

async function loadPrevious() {
  try {
    return JSON.parse(await fs.readFile(OUT_FILE, 'utf8'));
  } catch {
    return null;
  }
}

function regionCenters(districts) {
  const sums = new Map();
  for (const district of districts) {
    if (!sums.has(district.regionId)) {
      sums.set(district.regionId, { lat: 0, lon: 0, count: 0 });
    }
    const item = sums.get(district.regionId);
    item.lat += district.latitude;
    item.lon += district.longitude;
    item.count++;
  }

  const centers = new Map();
  for (const [regionId, item] of sums) {
    centers.set(regionId, {
      latitude: item.lat / item.count,
      longitude: item.lon / item.count,
    });
  }
  return centers;
}

async function main() {
  const previous = await loadPrevious();
  const districtData = await loadDistricts();
  const now = new Date().toISOString();
  const sources = [];
  const brandRows = new Map();
  const centers = regionCenters(districtData.districts);

  const jobs = [
    ['opet', fetchOpet],
    ['petrol-ofisi', fetchPetrolOfisi],
    ['aytemiz', fetchAytemiz],
    ['shell', () => fetchShell(districtData.districts)],
  ];

  for (const [brandId, fn] of jobs) {
    try {
      const result = await fn();
      const cov = coverage(result.rows);
      if (cov.regions < 60) {
        throw new Error(`Kapsam düşük: ${cov.regions} il`);
      }
      brandRows.set(brandId, result.rows);
      sources.push({
        brandId,
        ok: true,
        count: cov.count,
        regions: cov.regions,
        fuels: cov.fuels,
        sourceDate: result.sourceDate,
        checkedAt: now,
      });
      console.log(`✓ ${brandId}: ${cov.count} fiyat, ${cov.regions} bölge`);
    } catch (error) {
      const oldRows = previous?.prices?.filter((row) => row.brandId === brandId) ?? [];
      if (oldRows.length) {
        brandRows.set(brandId, oldRows);
      }
      sources.push({
        brandId,
        ok: false,
        error: error instanceof Error ? error.message : String(error),
        count: oldRows.length,
        stale: oldRows.length > 0,
        checkedAt: now,
      });
      console.warn(`! ${brandId}: ${error instanceof Error ? error.message : error}`);
    }
  }

  const prices = [];
  for (const [brandId, rows] of brandRows) {
    for (const row of rows) {
      prices.push({
        brandId,
        fuelId: row.fuelId,
        regionId: row.regionId,
        districtId: row.districtId ?? null,
        price: Math.round(row.price * 100) / 100,
        updatedAt: row.updatedAt ?? now,
      });
    }
  }

  prices.sort(
    (a, b) =>
      a.regionId.localeCompare(b.regionId) ||
      (a.districtId ?? '').localeCompare(b.districtId ?? '') ||
      a.fuelId.localeCompare(b.fuelId) ||
      a.brandId.localeCompare(b.brandId),
  );

  const keyOf = (row) =>
    `${row.brandId}|${row.fuelId}|${row.regionId}|${row.districtId ?? ''}`;
  const previousPrices = new Map(
    (previous?.prices ?? []).map((row) => [keyOf(row), row.price]),
  );

  const changes = [];
  for (const row of prices) {
    const oldPrice = previousPrices.get(keyOf(row));
    if (oldPrice == null) continue;
    const difference = row.price - oldPrice;
    if (Math.abs(difference) < 0.005) continue;

    changes.push({
      brandId: row.brandId,
      fuelId: row.fuelId,
      regionId: row.regionId,
      districtId: row.districtId,
      oldPrice: Math.round(oldPrice * 100) / 100,
      newPrice: row.price,
      change: Math.round(difference * 100) / 100,
      changePercent: Math.round((difference / oldPrice) * 10000) / 100,
      changedAt: now,
    });
  }

  changes.sort(
    (a, b) =>
      a.regionId.localeCompare(b.regionId) ||
      a.fuelId.localeCompare(b.fuelId) ||
      b.change - a.change,
  );

  const output = {
    schemaVersion: 2,
    generatedAt: now,
    currency: 'TRY',
    unit: 'TL/L',
    brands: BRANDS,
    fuels: FUELS,
    regions: REGIONS.map((region) => ({
      ...region,
      latitude: centers.get(region.id)?.latitude ?? null,
      longitude: centers.get(region.id)?.longitude ?? null,
    })),
    districts: districtData.districts,
    prices,
    previousGeneratedAt: previous?.generatedAt ?? null,
    changes,
    sources,
    attribution: [
      'Fiyat verileri: Opet, Petrol Ofisi, Aytemiz ve Shell kamuya açık fiyat sayfaları.',
      'İl/ilçe adları: TurkiyeAPI (turkiyeapi.dev).',
      'İlçe koordinatları: Open Admin Data (CC BY 4.0).',
      'Harita ve istasyon verileri: © OpenStreetMap contributors (ODbL).',
    ],
    disclaimer:
      'Fiyatlar bilgilendirme amaçlıdır. Markaların il ve bazı markalarda ilçe bazlı ' +
      'tavsiye edilen fiyatlarıdır; istasyon pompa fiyatı farklı olabilir.',
  };

  await fs.mkdir(path.dirname(OUT_FILE), { recursive: true });
  await fs.writeFile(OUT_FILE, `${JSON.stringify(output, null, 2)}\n`, 'utf8');
  console.log(
    `\n${OUT_FILE} yazıldı: ${prices.length} fiyat, ${REGIONS.length} bölge, ` +
      `${districtData.districts.length} ilçe.`,
  );
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
