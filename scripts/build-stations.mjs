import fs from 'node:fs';
import { createReadStream } from 'node:fs';
import { Writable } from 'node:stream';

import parseOSM from 'osm-pbf-parser';

const PBF = '.tmp/turkey.osm.pbf';
const DISTRICT_FILE = 'data/districts.json';
const OUT = 'data/stations.json';

function runPass(onItems) {
  return new Promise((resolve, reject) => {
    const parser = parseOSM();
    const sink = new Writable({
      objectMode: true,
      write(items, _encoding, callback) {
        try {
          onItems(items);
          callback();
        } catch (error) {
          callback(error);
        }
      },
    });

    createReadStream(PBF)
      .pipe(parser)
      .pipe(sink)
      .on('finish', resolve)
      .on('error', reject);
  });
}

function clean(value) {
  if (typeof value !== 'string') return '';
  return value.replace(/\s+/g, ' ').trim();
}

function addressOf(tags) {
  return [
    clean(tags['addr:street']),
    clean(tags['addr:district']),
    clean(tags['addr:city']),
  ]
    .filter(Boolean)
    .join(', ');
}

function normalize(value) {
  return value
    .toLocaleLowerCase('tr-TR')
    .replaceAll('ı', 'i')
    .replaceAll('ş', 's')
    .replaceAll('ğ', 'g')
    .replaceAll('ü', 'u')
    .replaceAll('ö', 'o')
    .replaceAll('ç', 'c')
    .replace(/[^a-z0-9]+/g, ' ')
    .trim();
}

async function main() {
  if (!fs.existsSync(PBF)) {
    throw new Error(`${PBF} bulunamadı. Önce Geofabrik PBF indir.`);
  }

  const districtData = JSON.parse(
    fs.readFileSync(DISTRICT_FILE, 'utf8'),
  );
  const districts = districtData.districts;
  const provinceByPlate = new Map(
    districtData.provinces.map((province) => [
      province.plate,
      province.name,
    ]),
  );

  const fuelNodes = [];
  const fuelWays = [];
  const refsNeeded = new Set();

  console.log('1. geçiş: benzinlik düğümleri ve yolları taranıyor...');
  await runPass((items) => {
    for (const item of items) {
      const tags = item.tags ?? {};
      if (tags.amenity !== 'fuel') continue;

      if (item.type === 'node') {
        fuelNodes.push(item);
      } else if (item.type === 'way') {
        fuelWays.push(item);
        for (const ref of item.refs ?? []) refsNeeded.add(ref);
      }
    }
  });

  console.log(
    `  düğüm: ${fuelNodes.length}, yol: ${fuelWays.length}, ` +
      `gerekli koordinat: ${refsNeeded.size}`,
  );

  const refCoords = new Map();
  console.log('2. geçiş: yol koordinatları toplanıyor...');
  await runPass((items) => {
    for (const item of items) {
      if (item.type !== 'node') continue;
      if (refsNeeded.has(item.id)) {
        refCoords.set(item.id, [item.lat, item.lon]);
      }
    }
  });

  const rawStations = [];

  for (const node of fuelNodes) {
    const tags = node.tags ?? {};
    rawStations.push({
      id: `node/${node.id}`,
      name:
        clean(tags.name) || clean(tags.brand) || clean(tags.operator) ||
        'Akaryakıt istasyonu',
      brand: clean(tags.brand) || clean(tags.operator),
      address: addressOf(tags),
      latitude: node.lat,
      longitude: node.lon,
    });
  }

  for (const way of fuelWays) {
    const points = (way.refs ?? [])
      .map((ref) => refCoords.get(ref))
      .filter(Boolean);
    if (points.length === 0) continue;

    const tags = way.tags ?? {};
    const latitude =
      points.reduce((sum, point) => sum + point[0], 0) / points.length;
    const longitude =
      points.reduce((sum, point) => sum + point[1], 0) / points.length;

    rawStations.push({
      id: `way/${way.id}`,
      name:
        clean(tags.name) || clean(tags.brand) || clean(tags.operator) ||
        'Akaryakıt istasyonu',
      brand: clean(tags.brand) || clean(tags.operator),
      address: addressOf(tags),
      latitude,
      longitude,
    });
  }

  const seen = new Set();
  const stations = [];

  for (const station of rawStations) {
    if (
      !Number.isFinite(station.latitude) ||
      !Number.isFinite(station.longitude)
    ) {
      continue;
    }

    const key =
      `${normalize(station.name)}|` +
      `${station.latitude.toFixed(4)}|${station.longitude.toFixed(4)}`;
    if (seen.has(key)) continue;
    seen.add(key);

    let bestDistrict = null;
    let bestDistance = Number.POSITIVE_INFINITY;
    for (const district of districts) {
      const dy = station.latitude - district.latitude;
      const dx =
        (station.longitude - district.longitude) *
        Math.cos((station.latitude * Math.PI) / 180);
      const distance = dx * dx + dy * dy;
      if (distance < bestDistance) {
        bestDistance = distance;
        bestDistrict = district;
      }
    }

    if (!bestDistrict) continue;

    stations.push({
      ...station,
      latitude: Number(station.latitude.toFixed(6)),
      longitude: Number(station.longitude.toFixed(6)),
      districtId: bestDistrict.id,
      regionId: bestDistrict.regionId,
      districtName: bestDistrict.name,
      provinceName: provinceByPlate.get(bestDistrict.plate) ?? '',
      plate: bestDistrict.plate,
    });
  }

  stations.sort(
    (a, b) =>
      a.plate - b.plate ||
      a.districtName.localeCompare(b.districtName, 'tr') ||
      a.name.localeCompare(b.name, 'tr'),
  );

  const output = {
    generatedAt: new Date().toISOString(),
    source:
      'OpenStreetMap contributors (ODbL), Geofabrik turkey-latest.osm.pbf',
    count: stations.length,
    districts: districts.map((district) => ({
      id: district.id,
      name: district.name,
      regionId: district.regionId,
      plate: district.plate,
    })),
    stations,
  };

  fs.writeFileSync(OUT, JSON.stringify(output));
  console.log(
    `${OUT} yazıldı: ${stations.length} istasyon, ` +
      `${districts.length} ilçe.`,
  );
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
