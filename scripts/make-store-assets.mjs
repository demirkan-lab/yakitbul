import fs from 'node:fs/promises';
import path from 'node:path';
import sharp from 'sharp';

const feature = `
<svg width="1024" height="500" viewBox="0 0 1024 500" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#081E33"/>
      <stop offset="0.6" stop-color="#0B3F5C"/>
      <stop offset="1" stop-color="#0E7490"/>
    </linearGradient>
    <linearGradient id="body" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#FFFFFF"/>
      <stop offset="1" stop-color="#E8F4F8"/>
    </linearGradient>
  </defs>

  <rect width="1024" height="500" fill="url(#bg)"/>
  <circle cx="930" cy="60" r="240" fill="#22D3EE" opacity="0.10"/>
  <circle cx="80" cy="480" r="220" fill="#0EA5E9" opacity="0.08"/>

  <rect x="58" y="82" width="342" height="342" rx="74" fill="#FFFFFF" opacity="0.08"/>
  <rect x="58" y="82" width="342" height="342" rx="74" fill="none" stroke="#FFFFFF" stroke-opacity="0.12"/>

  <g transform="translate(92 108) scale(0.24)">
    <rect x="262" y="746" width="430" height="62" rx="31" fill="url(#body)"/>
    <rect x="296" y="250" width="342" height="520" rx="58" fill="url(#body)"/>
    <rect x="352" y="312" width="230" height="174" rx="30" fill="#0B2A4A"/>
    <path d="M392 438 L438 390 L484 414 L540 350" fill="none" stroke="#34D399" stroke-width="24" stroke-linecap="round" stroke-linejoin="round"/>
    <circle cx="540" cy="350" r="15" fill="#A7F3D0"/>
    <rect x="352" y="534" width="230" height="24" rx="12" fill="#CFE3EC"/>
    <rect x="352" y="590" width="166" height="24" rx="12" fill="#CFE3EC"/>
    <path d="M638 392 C724 392 762 438 762 510 L762 620" fill="none" stroke="#FFFFFF" stroke-width="38" stroke-linecap="round"/>
    <rect x="726" y="604" width="76" height="148" rx="30" fill="#FFFFFF"/>
    <rect x="742" y="636" width="44" height="58" rx="14" fill="#0E7490"/>
    <rect x="330" y="286" width="22" height="110" rx="11" fill="#FFFFFF" opacity="0.55"/>
  </g>

  <text x="448" y="196" font-family="Arial, Segoe UI, sans-serif" font-size="70" font-weight="800" fill="#FFFFFF" letter-spacing="-1">YakıtBul</text>
  <text x="450" y="242" font-family="Arial, Segoe UI, sans-serif" font-size="24" font-weight="400" fill="#B8D9E5">81 ilde güncel akaryakıt fiyatları</text>
  <text x="450" y="294" font-family="Arial, Segoe UI, sans-serif" font-size="18" font-weight="700" fill="#6EE7B7" letter-spacing="2.2">BENZİN  •  MOTORİN  •  LPG</text>

  <rect x="450" y="326" width="252" height="44" rx="22" fill="#FFFFFF" opacity="0.12"/>
  <text x="474" y="354" font-family="Arial, Segoe UI, sans-serif" font-size="17" font-weight="600" fill="#E8F4F8">Marka marka karşılaştır</text>

  <text x="450" y="414" font-family="Arial, Segoe UI, sans-serif" font-size="13" font-weight="400" fill="#9FC8D6">Fiyatlar bilgilendirme amaçlıdır; pompa fiyatı farklı olabilir.</text>
</svg>
`;

await fs.mkdir('assets', { recursive: true });

await sharp(Buffer.from(feature))
  .png({ compressionLevel: 9 })
  .toFile('assets/feature-graphic-1024x500.png');

await sharp('assets/icon-1024.png')
  .resize(512, 512)
  .png({ compressionLevel: 9 })
  .toFile('assets/icon-512.png');

console.log('✓ assets/feature-graphic-1024x500.png');
console.log('✓ assets/icon-512.png');
