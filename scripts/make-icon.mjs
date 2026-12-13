import fs from 'node:fs/promises';
import path from 'node:path';
import sharp from 'sharp';

const svg = `
<svg width="1024" height="1024" viewBox="0 0 1024 1024" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#081E33"/>
      <stop offset="0.55" stop-color="#0B3F5C"/>
      <stop offset="1" stop-color="#0E7490"/>
    </linearGradient>
    <linearGradient id="body" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#FFFFFF"/>
      <stop offset="1" stop-color="#E8F4F8"/>
    </linearGradient>
  </defs>

  <rect width="1024" height="1024" fill="url(#bg)"/>
  <circle cx="512" cy="500" r="390" fill="#FFFFFF" opacity="0.055"/>
  <circle cx="870" cy="160" r="220" fill="#22D3EE" opacity="0.10"/>
  <circle cx="130" cy="900" r="260" fill="#0EA5E9" opacity="0.08"/>

  <!-- taban -->
  <rect x="262" y="746" width="430" height="62" rx="31" fill="url(#body)"/>

  <!-- pompa gövdesi -->
  <rect x="296" y="250" width="342" height="520" rx="58" fill="url(#body)"/>

  <!-- ekran -->
  <rect x="352" y="312" width="230" height="174" rx="30" fill="#0B2A4A"/>
  <path d="M392 438 L438 390 L484 414 L540 350"
        fill="none" stroke="#34D399" stroke-width="24"
        stroke-linecap="round" stroke-linejoin="round"/>
  <circle cx="540" cy="350" r="15" fill="#A7F3D0"/>

  <!-- fiyat çizgileri -->
  <rect x="352" y="534" width="230" height="24" rx="12" fill="#CFE3EC"/>
  <rect x="352" y="590" width="166" height="24" rx="12" fill="#CFE3EC"/>

  <!-- hortum -->
  <path d="M638 392 C724 392 762 438 762 510 L762 620"
        fill="none" stroke="#FFFFFF" stroke-width="38" stroke-linecap="round"/>

  <!-- tabanca -->
  <rect x="726" y="604" width="76" height="148" rx="30" fill="#FFFFFF"/>
  <rect x="742" y="636" width="44" height="58" rx="14" fill="#0E7490"/>

  <!-- küçük parlama -->
  <rect x="330" y="286" width="22" height="110" rx="11" fill="#FFFFFF" opacity="0.55"/>
</svg>
`;

const targets = [
  ['assets/icon-1024.png', 1024],
  ['web/icons/Icon-192.png', 192],
  ['web/icons/Icon-512.png', 512],
  ['web/icons/Icon-maskable-192.png', 192],
  ['web/icons/Icon-maskable-512.png', 512],
  ['web/favicon.png', 64],
  ['android/app/src/main/res/mipmap-mdpi/ic_launcher.png', 48],
  ['android/app/src/main/res/mipmap-hdpi/ic_launcher.png', 72],
  ['android/app/src/main/res/mipmap-xhdpi/ic_launcher.png', 96],
  ['android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png', 144],
  ['android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png', 192],
];

const buffer = Buffer.from(svg);

for (const [file, size] of targets) {
  await fs.mkdir(path.dirname(file), { recursive: true });
  await sharp(buffer)
    .resize(size, size, { fit: 'cover' })
    .png({ compressionLevel: 9 })
    .toFile(file);
  console.log(`✓ ${file} (${size}x${size})`);
}

console.log('App ikonu üretildi.');
