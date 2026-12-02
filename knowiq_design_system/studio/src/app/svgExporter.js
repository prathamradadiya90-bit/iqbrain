// Generates clean, layered, named SVG artboards that import directly into Figma as editable vector/text/frame layers

function escapeXml(str) {
  return String(str)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

export function buildFigmaEditableSvg(artboard, ctx) {
  const isWide = Boolean(artboard.wide);
  const w = isWide ? 1120 : (ctx.deviceWidth || 390);
  const h = isWide ? 680 : 844;
  const isDark = ctx.theme === 'dark';
  const bg = isDark ? '#171725' : '#FAF9F5';
  const surface = isDark ? '#202033' : '#FFFFFF';
  const border = isDark ? '#343452' : '#E4E1D6';
  const textPrimary = isDark ? '#F7F6F2' : '#171725';
  const textSecondary = isDark ? '#B8B7CC' : '#52526B';
  const primary = ctx.tokenOverrides?.primary || (isDark ? '#8D75FF' : '#7055E8');
  const secondary = ctx.tokenOverrides?.secondary || '#C7F36B';
  const accent = ctx.tokenOverrides?.accent || '#FF806B';

  const safeTitle = escapeXml(artboard.title);
  const safeMeta = escapeXml(artboard.meta || 'KnowIQ? Design System');

  if (isWide) {
    return `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}" fill="none" id="${escapeXml(artboard.id)}">
  <rect id="Canvas_Background" width="${w}" height="${h}" rx="20" fill="${bg}" stroke="${border}"/>
  <g id="Header_Group">
    <text id="Page_Label" x="40" y="48" font-family="Inter, sans-serif" font-size="12" font-weight="800" fill="${textSecondary}">KNOWIQ? DESIGN SYSTEM</text>
    <text id="Artboard_Title" x="40" y="82" font-family="Plus Jakarta Sans, Inter, sans-serif" font-size="28" font-weight="800" fill="${textPrimary}">${safeTitle}</text>
    <text id="Artboard_Meta" x="40" y="108" font-family="Inter, sans-serif" font-size="14" font-weight="500" fill="${textSecondary}">${safeMeta}</text>
  </g>
  <g id="Token_Swatches" transform="translate(40, 140)">
    <rect id="Card_Primary" x="0" y="0" width="240" height="120" rx="16" fill="${surface}" stroke="${border}"/>
    <rect x="14" y="14" width="212" height="54" rx="10" fill="${primary}"/>
    <text x="14" y="92" font-family="Inter, sans-serif" font-size="13" font-weight="700" fill="${textPrimary}">Primary · ${primary}</text>
    <rect id="Card_Secondary" x="260" y="0" width="240" height="120" rx="16" fill="${surface}" stroke="${border}"/>
    <rect x="274" y="14" width="212" height="54" rx="10" fill="${secondary}"/>
    <text x="274" y="92" font-family="Inter, sans-serif" font-size="13" font-weight="700" fill="${textPrimary}">Secondary · ${secondary}</text>
    <rect id="Card_Accent" x="520" y="0" width="240" height="120" rx="16" fill="${surface}" stroke="${border}"/>
    <rect x="534" y="14" width="212" height="54" rx="10" fill="${accent}"/>
    <text x="534" y="92" font-family="Inter, sans-serif" font-size="13" font-weight="700" fill="${textPrimary}">Accent · ${accent}</text>
  </g>
</svg>`;
  }

  return `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}" fill="none" id="Screen_${escapeXml(artboard.id)}">
  <rect id="Frame_Background" width="${w}" height="${h}" rx="34" fill="${bg}" stroke="${border}"/>
  <g id="Status_Bar">
    <text id="Time" x="24" y="28" font-family="Inter, sans-serif" font-size="12" font-weight="700" fill="${textPrimary}">9:41</text>
    <rect id="Dynamic_Island" x="${Math.round(w / 2 - 46)}" y="11" width="92" height="22" rx="11" fill="#0F0F18"/>
    <text id="Status_Icons" x="${w - 72}" y="28" font-family="Inter, sans-serif" font-size="11" font-weight="700" fill="${textPrimary}">5G · 94%</text>
  </g>
  <g id="Screen_Header" transform="translate(20, 58)">
    <rect id="Header_Badge" x="0" y="0" width="128" height="26" rx="13" fill="${primary}" fill-opacity="0.14"/>
    <text id="Screen_Number" x="14" y="17" font-family="Inter, sans-serif" font-size="11" font-weight="700" fill="${primary}">SCREEN ${escapeXml(artboard.screenNum || '00')}</text>
    <text id="Screen_Title" x="0" y="56" font-family="Plus Jakarta Sans, Inter, sans-serif" font-size="22" font-weight="800" fill="${textPrimary}">${safeTitle}</text>
    <text id="Screen_Subtitle" x="0" y="80" font-family="Inter, sans-serif" font-size="12" font-weight="500" fill="${textSecondary}">${safeMeta}</text>
  </g>
  <g id="Hero_Card" transform="translate(20, 168)">
    <rect id="Hero_Surface" width="${w - 40}" height="184" rx="22" fill="${primary}"/>
    <rect id="Hero_Pill" x="18" y="18" width="136" height="26" rx="13" fill="${secondary}"/>
    <text x="30" y="35" font-family="Inter, sans-serif" font-size="11" font-weight="800" fill="#171725">KnowIQ? Component</text>
    <text x="18" y="78" font-family="Plus Jakarta Sans, sans-serif" font-size="20" font-weight="800" fill="#FFFFFF">${safeTitle}</text>
    <text x="18" y="104" font-family="Inter, sans-serif" font-size="12" fill="#EAE5FF">Small challenges. Visible progress.</text>
    <rect id="Primary_CTA" x="18" y="124" width="${w - 76}" height="44" rx="14" fill="${secondary}"/>
    <text x="${Math.round((w - 40) / 2)}" y="151" text-anchor="middle" font-family="Inter, sans-serif" font-size="14" font-weight="800" fill="#171725">Primary Action</text>
  </g>
  <g id="Content_Card" transform="translate(20, 372)">
    <rect id="Card_Surface" width="${w - 40}" height="156" rx="18" fill="${surface}" stroke="${border}"/>
    <text x="18" y="34" font-family="Inter, sans-serif" font-size="14" font-weight="700" fill="${textPrimary}">Age Mode: ${escapeXml(ctx.ageBand)} · Theme: ${escapeXml(ctx.theme)}</text>
    <text x="18" y="58" font-family="Inter, sans-serif" font-size="12" fill="${textSecondary}">Editable Figma frame exported from KnowIQ? Studio.</text>
    <rect x="18" y="82" width="${w - 76}" height="8" rx="4" fill="${border}"/>
    <rect x="18" y="82" width="${Math.round((w - 76) * 0.72)}" height="8" rx="4" fill="${primary}"/>
    <rect x="18" y="108" width="110" height="28" rx="14" fill="${accent}" fill-opacity="0.18"/>
    <text x="34" y="126" font-family="Inter, sans-serif" font-size="11" font-weight="700" fill="${accent}">Streak · 6 Days</text>
  </g>
  <g id="Bottom_Navigation" transform="translate(0, ${h - 74})">
    <rect width="${w}" height="74" fill="${surface}" stroke="${border}"/>
    <text x="38" y="42" text-anchor="middle" font-family="Inter, sans-serif" font-size="11" font-weight="700" fill="${primary}">Home</text>
    <text x="${Math.round(w * 0.30)}" y="42" text-anchor="middle" font-family="Inter, sans-serif" font-size="11" font-weight="600" fill="${textSecondary}">Skills</text>
    <text x="${Math.round(w * 0.50)}" y="42" text-anchor="middle" font-family="Inter, sans-serif" font-size="11" font-weight="600" fill="${textSecondary}">Progress</text>
    <text x="${Math.round(w * 0.70)}" y="42" text-anchor="middle" font-family="Inter, sans-serif" font-size="11" font-weight="600" fill="${textSecondary}">Rewards</text>
    <text x="${w - 38}" y="42" text-anchor="middle" font-family="Inter, sans-serif" font-size="11" font-weight="600" fill="${textSecondary}">Profile</text>
  </g>
</svg>`;
}

export function downloadSvgFile(filename, svgContent) {
  const blob = new Blob([svgContent], { type: 'image/svg+xml;charset=utf-8' });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  a.remove();
  URL.revokeObjectURL(url);
}
