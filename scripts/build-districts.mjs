import fs from 'node:fs/promises';
import path from 'node:path';

import {
  CITIES,
  ISTANBUL_EUROPEAN,
  normalizeName,
  regionId,
  slugify,
} from './lib/cities.mjs';

const API_URL = 'https://turkiyeapi.dev/api/v1/provinces';
const ADMIN_DISTRICTS_URL =
  'https://raw.githubusercontent.com/open-admin-data/turkey-administrative-divisions/master/data/all-district.json';

const aliasName = {
  'gazi osmanpasa': 'gaziosmanpasa',
  'marmara ereglisi': 'marmaraereglisi',
};

async function fetchJson(url) {
  const response = await fetch(url, {
    headers: {
      'user-agent': 'YakitBul/1.0 (district data build)',
      accept: 'application/json',
    },
  });
  if (!response.ok) throw new Error(`HTTP ${response.status}: ${url}`);
  return response.json();
}

async function main() {
  const api = (await fetchJson(API_URL)).data;
  const admin = await fetchJson(ADMIN_DISTRICTS_URL);

  const adminByPlate = new Map();
  for (const district of admin) {
    const plate = Number(district.parent.id.slice(3));
    if (!adminByPlate.has(plate)) adminByPlate.set(plate, new Map());
    adminByPlate.get(plate).set(normalizeName(district.name.local), district);
  }

  const cityNames = new Map(CITIES);
  const provinces = [];
  const districts = [];
  let matchedCoordinates = 0;

  for (const province of api) {
    const plate = province.id;
    const provinceName = cityNames.get(plate) ?? province.name;
    const center = {
      lat: Number(province.coordinates.latitude),
      lon: Number(province.coordinates.longitude),
    };

    provinces.push({
      plate,
      name: provinceName,
      latitude: center.lat,
      longitude: center.lon,
    });

    const seenIds = new Set();

    for (const district of province.districts) {
      let key = normalizeName(district.name);
      key = aliasName[key] ?? key;
      const adminDistrict = adminByPlate.get(plate)?.get(key);

      let latitude = center.lat;
      let longitude = center.lon;
      let coordinateSource = 'province-center';

      if (adminDistrict) {
        latitude = Number(adminDistrict.geo.lat);
        longitude = Number(adminDistrict.geo.lon);
        coordinateSource = 'open-admin-data';
        matchedCoordinates++;
      }

      const region =
        plate === 34
          ? ISTANBUL_EUROPEAN.has(district.name)
            ? 'tr-34-avrupa'
            : 'tr-34-anadolu'
          : regionId(plate);

      let id = `${regionId(plate)}-${slugify(district.name)}`;
      if (seenIds.has(id)) {
        let suffix = 2;
        while (seenIds.has(`${id}-${suffix}`)) suffix++;
        id = `${id}-${suffix}`;
      }
      seenIds.add(id);

      districts.push({
        id,
        regionId: region,
        plate,
        name: district.name,
        latitude,
        longitude,
        coordinateSource,
      });
    }
  }

  districts.sort((a, b) => a.plate - b.plate || a.name.localeCompare(b.name, 'tr'));

  const output = {
    generatedAt: new Date().toISOString(),
    sources: [
      {
        name: 'TurkiyeAPI',
        url: 'https://turkiyeapi.dev',
        usage: 'İl/ilçe adları ve il merkez koordinatları',
      },
      {
        name: 'Open Admin Data',
        url: 'https://github.com/open-admin-data/turkey-administrative-divisions',
        license: 'CC BY 4.0',
        usage: 'İlçe merkez koordinatları',
      },
    ],
    provinces,
    districts,
  };

  await fs.mkdir(path.resolve('data'), { recursive: true });
  await fs.writeFile(
    path.resolve('data/districts.json'),
    `${JSON.stringify(output, null, 2)}\n`,
    'utf8',
  );

  console.log(
    `data/districts.json yazıldı: ${provinces.length} il, ` +
      `${districts.length} ilçe, ${matchedCoordinates} koordinat eşleşti.`,
  );
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
