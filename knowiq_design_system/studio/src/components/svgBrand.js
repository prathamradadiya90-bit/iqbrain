// Pure Editable Vector SVG Generators: Logo, App Icon, Quo Mascot (8 expressions), 40+ Icons, Customisable Avatar & Photo Portrait

export function renderLogoSvg(variant = 'primary-light', width = 200) {
  const height = Math.round(width * 0.25);
  const isDark = variant === 'primary-dark';
  const isMono = variant === 'mono';
  const isCompact = variant === 'compact';

  const bgSquircle = isMono ? '#171725' : isDark ? '#8D75FF' : '#7055E8';
  const arcStroke = isDark ? '#171725' : '#FAF9F5';
  const dotFill = isMono ? '#FAF9F5' : '#C7F36B';
  const textFill = isDark ? '#F7F6F2' : '#171725';
  const qFill = isMono ? '#171725' : isDark ? '#C7F36B' : '#7055E8';

  if (isCompact) {
    return `<svg xmlns="http://www.w3.org/2000/svg" width="${Math.round(width * 0.72)}" height="${height}" viewBox="0 0 210 60" fill="none">
      <rect x="4" y="6" width="48" height="48" rx="14" fill="${bgSquircle}"/>
      <path d="M16 23C16 17 21 13 27.5 13C34 13 38.5 17 38.5 22.5C38.5 27 35 29.5 30.5 31.8C27.5 33.4 27 35 27 37.5" stroke="${arcStroke}" stroke-width="4.2" stroke-linecap="round"/>
      <circle cx="16" cy="23" r="2.6" fill="${dotFill}"/>
      <circle cx="27" cy="44.5" r="3.4" fill="${dotFill}"/>
      <text x="64" y="40" font-family="'Plus Jakarta Sans','Inter',sans-serif" font-size="28" font-weight="800" letter-spacing="-0.8" fill="${textFill}">KnowIQ</text>
      <text x="169" y="40" font-family="'Plus Jakarta Sans','Inter',sans-serif" font-size="28" font-weight="800" fill="${qFill}">?</text>
    </svg>`;
  }

  return `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 280 70" fill="none">
    <rect x="4" y="5" width="60" height="60" rx="17" fill="${bgSquircle}"/>
    <path d="M19 26C19 18 25.5 13 34 13C43 13 49 18.2 49 25.5C49 31.5 44.5 35 39 37.8C35 39.8 34 41.8 34 45.2" stroke="${arcStroke}" stroke-width="5" stroke-linecap="round"/>
    <circle cx="19" cy="26" r="3.2" fill="${dotFill}"/>
    <circle cx="34.5" cy="13" r="2.8" fill="${isMono ? '#FAF9F5' : '#FFFFFF'}"/>
    <circle cx="34" cy="54" r="4.2" fill="${dotFill}"/>
    <text x="78" y="45" font-family="'Plus Jakarta Sans','Inter',sans-serif" font-size="34" font-weight="800" letter-spacing="-1" fill="${textFill}">KnowIQ</text>
    <text x="208" y="45" font-family="'Plus Jakarta Sans','Inter',sans-serif" font-size="34" font-weight="800" fill="${qFill}">?</text>
    <text x="79" y="61" font-family="'Inter',sans-serif" font-size="9.5" font-weight="600" letter-spacing="0.6" fill="${isDark ? '#B8B7CC' : '#52526B'}">SMALL CHALLENGES · VISIBLE PROGRESS</text>
  </svg>`;
}

export function renderAppIconSvg(size = 76, variant = 'light') {
  const isDark = variant === 'dark';
  const c1 = isDark ? '#272447' : '#7B61F2';
  const c2 = isDark ? '#171725' : '#563BD1';
  const stroke = isDark ? '#8D75FF' : '#FAF9F5';
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}" viewBox="0 0 128 128" fill="none">
    <defs>
      <linearGradient id="appBg_${variant}_${size}" x1="10" y1="6" x2="118" y2="122" gradientUnits="userSpaceOnUse">
        <stop offset="0%" stop-color="${c1}"/>
        <stop offset="100%" stop-color="${c2}"/>
      </linearGradient>
    </defs>
    <rect width="128" height="128" rx="30" fill="url(#appBg_${variant}_${size})"/>
    <circle cx="64" cy="64" r="46" stroke="#FFFFFF" stroke-opacity="${isDark ? '0.09' : '0.16'}" stroke-width="2" stroke-dasharray="6 6"/>
    <path d="M40 50C40 34.5 51.5 25 65.5 25C80.5 25 90 34 90 46.5C90 57 82.5 62.8 73 67.4C66 70.8 64 74 64 81" stroke="${stroke}" stroke-width="11" stroke-linecap="round"/>
    <circle cx="40" cy="50" r="6" fill="#C7F36B"/>
    <circle cx="65.5" cy="25" r="5" fill="#FF806B"/>
    <circle cx="64" cy="99" r="8.5" fill="#C7F36B"/>
  </svg>`;
}

export function renderMascotSvg(expression = 'welcome', size = 96) {
  const expressions = {
    welcome: `
      <circle cx="42" cy="56" r="4.5" fill="#FAF9F5"/><circle cx="58" cy="56" r="4.5" fill="#FAF9F5"/>
      <circle cx="43.5" cy="54.5" r="1.6" fill="#C7F36B"/><circle cx="59.5" cy="54.5" r="1.6" fill="#C7F36B"/>
      <circle cx="34" cy="64" r="3.5" fill="#FF806B" fill-opacity="0.75"/><circle cx="66" cy="64" r="3.5" fill="#FF806B" fill-opacity="0.75"/>
      <path d="M44 65C47 68.5 53 68.5 56 65" stroke="#C7F36B" stroke-width="2.6" stroke-linecap="round"/>
      <path d="M80 56C88 49 92 42 88 37" stroke="#7055E8" stroke-width="6" stroke-linecap="round"/>
      <circle cx="88" cy="36" r="4.8" fill="#C7F36B"/>`,
    thinking: `
      <circle cx="42" cy="54" r="4" fill="#FAF9F5"/><path d="M54 54H62" stroke="#FAF9F5" stroke-width="3" stroke-linecap="round"/>
      <path d="M45 65H55" stroke="#FFD15C" stroke-width="2.5" stroke-linecap="round"/>
      <path d="M22 72C28 78 36 78 40 72" stroke="#5E43D6" stroke-width="6" stroke-linecap="round"/>
      <circle cx="41" cy="71" r="4.8" fill="#FAF9F5"/>`,
    happy: `
      <path d="M37 56C39 51 45 51 47 56" stroke="#FAF9F5" stroke-width="3" stroke-linecap="round"/>
      <path d="M53 56C55 51 61 51 63 56" stroke="#FAF9F5" stroke-width="3" stroke-linecap="round"/>
      <circle cx="34" cy="63" r="3.8" fill="#FF806B" fill-opacity="0.85"/><circle cx="66" cy="63" r="3.8" fill="#FF806B" fill-opacity="0.85"/>
      <path d="M43 63C46.5 68 53.5 68 57 63" stroke="#C7F36B" stroke-width="2.8" stroke-linecap="round"/>`,
    celebrating: `
      <circle cx="14" cy="26" r="3.5" fill="#C7F36B"/><circle cx="88" cy="24" r="3.5" fill="#FF806B"/>
      <circle cx="42" cy="54" r="4.5" fill="#C7F36B"/><circle cx="58" cy="54" r="4.5" fill="#C7F36B"/>
      <path d="M42 62C46 69 54 69 58 62Z" fill="#FF806B"/>
      <path d="M20 55C12 47 10 38 14 33" stroke="#7055E8" stroke-width="6" stroke-linecap="round"/>
      <path d="M80 55C88 47 90 38 86 33" stroke="#7055E8" stroke-width="6" stroke-linecap="round"/>`,
    encouraging: `
      <circle cx="42" cy="55" r="4" fill="#FAF9F5"/><circle cx="58" cy="55" r="4" fill="#FAF9F5"/>
      <path d="M44 65C48 67 53 67 56 64" stroke="#FAF9F5" stroke-width="2.5" stroke-linecap="round"/>
      <circle cx="84" cy="60" r="9" fill="#C7F36B"/>
      <path d="M80 60L83 63L89 56" stroke="#171725" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>`,
    surprised: `
      <circle cx="42" cy="54" r="5.5" fill="#FAF9F5"/><circle cx="58" cy="54" r="5.5" fill="#FAF9F5"/>
      <circle cx="42" cy="54" r="2.2" fill="#171725"/><circle cx="58" cy="54" r="2.2" fill="#171725"/>
      <circle cx="50" cy="66" r="3.6" fill="#FF806B"/>`,
    explaining: `
      <circle cx="42" cy="55" r="5.2" stroke="#C7F36B" stroke-width="2" fill="none"/>
      <circle cx="58" cy="55" r="5.2" stroke="#C7F36B" stroke-width="2" fill="none"/>
      <line x1="47.2" y1="55" x2="52.8" y2="55" stroke="#C7F36B" stroke-width="2"/>
      <circle cx="42" cy="55" r="2" fill="#FAF9F5"/><circle cx="58" cy="55" r="2" fill="#FAF9F5"/>
      <path d="M45 65C48 67 52 67 55 65" stroke="#FAF9F5" stroke-width="2.2" stroke-linecap="round"/>
      <rect x="76" y="42" width="18" height="22" rx="4" fill="#EFEAFF" stroke="#7055E8" stroke-width="2"/>
      <line x1="80" y1="49" x2="90" y2="49" stroke="#7055E8" stroke-width="2" stroke-linecap="round"/>
      <line x1="80" y1="55" x2="87" y2="55" stroke="#FF806B" stroke-width="2" stroke-linecap="round"/>`,
    resting: `
      <path d="M37 56C39 59 44 59 46 56" stroke="#B8B7CC" stroke-width="2.6" stroke-linecap="round"/>
      <path d="M54 56C56 59 61 59 63 56" stroke="#B8B7CC" stroke-width="2.6" stroke-linecap="round"/>
      <path d="M47 65C49 67 51 67 53 65" stroke="#B8B7CC" stroke-width="2.2" stroke-linecap="round"/>
      <text x="80" y="34" font-family="'Plus Jakarta Sans',sans-serif" font-size="11" font-weight="800" fill="#7055E8">z</text>
      <text x="88" y="24" font-family="'Plus Jakarta Sans',sans-serif" font-size="13" font-weight="800" fill="#8D75FF">Z</text>`
  };

  return `<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}" viewBox="0 0 100 100" fill="none">
    <path d="M50 18C50 10 56 6 62 6C68 6 72 10 72 15C72 20 67 22 62 24C59 25.5 58 27 58 30" stroke="#7055E8" stroke-width="4.5" stroke-linecap="round"/>
    <circle cx="58" cy="4" r="4" fill="#C7F36B" stroke="#7055E8" stroke-width="2"/>
    <rect x="20" y="30" width="60" height="64" rx="28" fill="#7055E8"/>
    <rect x="28" y="42" width="44" height="30" rx="14" fill="#171725"/>
    ${expressions[expression] || expressions.welcome}
  </svg>`;
}

// Unified 2px-stroke rounded-cap Icon System (40+ icons)
const ICON_PATHS = {
  home: '<path d="M4 10.5L12 4L20 10.5V19A1.5 1.5 0 0 1 18.5 20.5H5.5A1.5 1.5 0 0 1 4 19Z"/><path d="M9.5 20.5V14H14.5V20.5"/>',
  skills: '<rect x="3.5" y="3.5" width="7" height="7" rx="2"/><rect x="13.5" y="3.5" width="7" height="7" rx="2"/><rect x="3.5" y="13.5" width="7" height="7" rx="2"/><circle cx="17" cy="17" r="3.5"/>',
  progress: '<path d="M4 19.5H20"/><path d="M6.5 15.5V11.5"/><path d="M12 15.5V7.5"/><path d="M17.5 15.5V5"/>',
  rewards: '<path d="M8 5H16V10A4 4 0 0 1 8 10V5Z"/><path d="M8 6.5H5A1.5 1.5 0 0 0 3.5 8V9A2.5 2.5 0 0 0 6 11.5H8"/><path d="M16 6.5H19A1.5 1.5 0 0 1 20.5 8V9A2.5 2.5 0 0 1 18 11.5H16"/><path d="M12 14V18.5"/><path d="M8.5 19.5H15.5"/>',
  profile: '<circle cx="12" cy="8.5" r="3.5"/><path d="M5 19.5C5.8 15.8 8.5 14 12 14C15.5 14 18.2 15.8 19 19.5"/>',
  bell: '<path d="M6.5 10A5.5 5.5 0 0 1 17.5 10C17.5 14.5 19 16 19.5 17H4.5C5 16 6.5 14.5 6.5 10Z"/><path d="M10 19.5A2 2 0 0 0 14 19.5"/>',
  flame: '<path d="M12.5 3.5C13 7 17 8.5 17 13.2A5 5 0 1 1 7 13.2C7 10.6 8.3 8.8 9.8 7.5C10 9.2 11 10 11.8 10C11.2 7.8 11.5 5.4 12.5 3.5Z"/>',
  spark: '<path d="M12 3L14.2 9.2L20.5 11.5L14.2 13.8L12 20L9.8 13.8L3.5 11.5L9.8 9.2Z"/>',
  bolt: '<path d="M13 3L5.5 13H11.5L10.5 21L18.5 11H12.5Z"/>',
  check: '<path d="M5 12.5L9.5 17L19 7.5"/>',
  close: '<path d="M6 6L18 18"/><path d="M18 6L6 18"/>',
  arrowRight: '<path d="M5 12H19"/><path d="M13 6L19 12L13 18"/>',
  arrowLeft: '<path d="M19 12H5"/><path d="M11 6L5 12L11 18"/>',
  chevronRight: '<path d="M9 6L15 12L9 18"/>',
  search: '<circle cx="11" cy="11" r="6.5"/><path d="M16 16L20 20"/>',
  lock: '<rect x="5" y="11" width="14" height="9" rx="2.5"/><path d="M8 11V7.5A4 4 0 0 1 16 7.5V11"/>',
  shield: '<path d="M12 3.5L19 6.5V11.8C19 16.2 15.9 19.5 12 20.8C8.1 19.5 5 16.2 5 11.8V6.5Z"/>',
  sliders: '<path d="M4 7H20"/><circle cx="9" cy="7" r="2"/><path d="M4 17H20"/><circle cx="15" cy="17" r="2"/>',
  share: '<circle cx="18" cy="5.5" r="2.2"/><circle cx="6" cy="12" r="2.2"/><circle cx="18" cy="18.5" r="2.2"/><path d="M8 11L16 6.5"/><path d="M8 13L16 17.5"/>',
  volume: '<path d="M4.5 9.5H8L13 5.5V18.5L8 14.5H4.5Z"/><path d="M16.5 9C17.8 10.2 17.8 13.8 16.5 15"/>',
  mic: '<rect x="9" y="3.5" width="6" height="10" rx="3"/><path d="M6 11.5A6 6 0 0 0 18 11.5"/><path d="M12 17.5V20.5"/>',
  eye: '<path d="M2.5 12C4.8 7.8 8.2 6 12 6C15.8 6 19.2 7.8 21.5 12C19.2 16.2 15.8 18 12 18C8.2 18 4.8 16.2 2.5 12Z"/><circle cx="12" cy="12" r="2.8"/>',
  sun: '<circle cx="12" cy="12" r="4"/><path d="M12 3V5M12 19V21M3 12H5M19 12H21M5.6 5.6L7 7M17 17L18.4 18.4M18.4 5.6L17 7M7 17L5.6 18.4"/>',
  moon: '<path d="M19.5 14.2A7.5 7.5 0 0 1 9.8 4.5A7.5 7.5 0 1 0 19.5 14.2Z"/>',
  users: '<circle cx="9" cy="8.5" r="3"/><path d="M3.5 19C4.2 16 6.4 14.5 9 14.5C11.6 14.5 13.8 16 14.5 19"/><circle cx="16.5" cy="9.5" r="2.3"/><path d="M16.5 14.5C18.5 14.8 20 16.2 20.5 18.5"/>',
  camera: '<path d="M4 8.5A2 2 0 0 1 6 6.5H8.5L10 4.5H14L15.5 6.5H18A2 2 0 0 1 20 8.5V17.5A2 2 0 0 1 18 19.5H6A2 2 0 0 1 4 17.5Z"/><circle cx="12" cy="13" r="3.2"/>',
  image: '<rect x="3.5" y="5" width="17" height="14" rx="2.5"/><circle cx="8.5" cy="9.5" r="1.5"/><path d="M5 17L10 12L14 15.5L16.5 13L19.5 17"/>',
  help: '<circle cx="12" cy="12" r="8.5"/><path d="M9.5 9.5A2.5 2.5 0 0 1 14.5 9.5C14.5 11.2 12 11.5 12 13.5"/><circle cx="12" cy="16.5" r="0.8"/>',
  refresh: '<path d="M19 8A7.5 7.5 0 0 0 6.5 6.5L4.5 8.5"/><path d="M4.5 4.5V8.5H8.5"/><path d="M5 16A7.5 7.5 0 0 0 17.5 17.5L19.5 15.5"/><path d="M19.5 19.5V15.5H15.5"/>',
  clock: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12L15 14"/>',
  star: '<path d="M12 3.8L14.5 8.8L20 9.6L16 13.5L16.9 19L12 16.4L7.1 19L8 13.5L4 9.6L9.5 8.8Z"/>',
  coach: '<rect x="4" y="6" width="16" height="13" rx="5"/><circle cx="9.5" cy="12" r="1.3"/><circle cx="14.5" cy="12" r="1.3"/><path d="M12 3V6"/>',
  // 10 Cognitive Field Icons
  logic: '<circle cx="7" cy="7" r="2.5"/><circle cx="17" cy="7" r="2.5"/><circle cx="12" cy="17" r="2.5"/><path d="M9.2 8.5L11 14.5"/><path d="M14.8 8.5L13 14.5"/><path d="M9.5 7H14.5"/>',
  number: '<path d="M7 5V19"/><path d="M17 5V19"/><path d="M4 9.5H20"/><path d="M4 14.5H20"/>',
  pattern: '<rect x="4" y="4" width="6.5" height="6.5" rx="1.5"/><circle cx="16.8" cy="7.2" r="3.2"/><path d="M7.2 13.5L10.5 20H4Z"/><rect x="13.5" y="13.5" width="6.5" height="6.5" rx="3.2"/>',
  memory: '<rect x="4" y="5" width="16" height="14" rx="3"/><path d="M9 9.5H15"/><path d="M9 14H13"/><circle cx="15.5" cy="14" r="1"/>',
  spatial: '<path d="M12 3.5L19.5 7.8V16.2L12 20.5L4.5 16.2V7.8Z"/><path d="M12 12L19.5 7.8"/><path d="M12 12V20.5"/><path d="M12 12L4.5 7.8"/>',
  verbal: '<path d="M4.5 6.5A2.5 2.5 0 0 1 7 4H17A2.5 2.5 0 0 1 19.5 6.5V14A2.5 2.5 0 0 1 17 16.5H10L5.5 20V16.5A2.5 2.5 0 0 1 4.5 14Z"/><path d="M8.5 9.5H15.5"/><path d="M8.5 12.8H13"/>',
  speed: '<path d="M13.5 3.5L6.5 13H12L10.5 20.5L17.5 11H12Z"/>',
  abstract: '<circle cx="10" cy="10" r="5.5"/><rect x="10.5" y="10.5" width="9" height="9" rx="2"/>',
  auditory: '<path d="M4 12V12"/><path d="M7 9V15"/><path d="M10.5 6V18"/><path d="M14 8V16"/><path d="M17.5 10V14"/><path d="M20.5 11.5V12.5"/>',
  retrieval: '<path d="M12 4.5A7.5 7.5 0 1 1 5.2 9"/><path d="M4.5 4.5V9.5H9.5"/><path d="M12 8.5V12.5L14.8 14"/>'
};

export function renderIcon(name, size = 20, color = 'currentColor') {
  const paths = ICON_PATHS[name] || ICON_PATHS.spark;
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="${color}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${paths}</svg>`;
}

export function renderAvatar(cfg, size = 48) {
  const c = cfg || {};
  const bg = c.bgColor || '#EFEAFF';
  const skin = c.skin || '#F3C6A5';
  const hair = c.hairColor || '#2B2438';
  const clothes = c.clothesColor || '#7055E8';
  const faceRx = c.face === 'round' ? 20 : c.face === 'square' ? 9 : 16;

  let hairBack = '';
  let hairFront = '';
  if (c.hairStyle === 'wavy') {
    hairBack = `<path d="M22 46C22 24 34 15 50 15C66 15 78 24 78 46V64C74 62 70 55 70 46H30C30 55 26 62 22 64Z" fill="${hair}"/>`;
    hairFront = `<path d="M28 36C33 24 47 21 61 24C69 26 73 32 73 38C65 32 54 31 45 34C37 36 31 38 28 36Z" fill="${hair}"/>`;
  } else if (c.hairStyle === 'curly') {
    hairBack = `<circle cx="32" cy="28" r="13" fill="${hair}"/><circle cx="50" cy="22" r="14" fill="${hair}"/><circle cx="68" cy="28" r="13" fill="${hair}"/><circle cx="26" cy="42" r="10" fill="${hair}"/><circle cx="74" cy="42" r="10" fill="${hair}"/>`;
    hairFront = `<path d="M31 33C38 26 62 26 69 33C61 30 39 30 31 33Z" fill="${hair}"/>`;
  } else if (c.hairStyle === 'bun') {
    hairBack = `<circle cx="50" cy="14" r="11" fill="${hair}"/><path d="M26 42C26 24 36 17 50 17C64 17 74 24 74 42Z" fill="${hair}"/>`;
    hairFront = `<path d="M28 35C36 27 64 27 72 35C63 31 37 31 28 35Z" fill="${hair}"/>`;
  } else if (c.hairStyle === 'fade') {
    hairBack = `<path d="M28 38C28 22 37 16 50 16C63 16 72 22 72 38H28Z" fill="${hair}"/>`;
    hairFront = `<path d="M30 30C38 22 62 22 70 30H30Z" fill="${hair}"/>`;
  } else {
    hairBack = `<path d="M26 42C26 23 36 16 50 16C64 16 74 23 74 42H26Z" fill="${hair}"/>`;
    hairFront = `<path d="M29 33C38 22 62 22 71 33C64 28 38 28 29 33Z" fill="${hair}"/>`;
  }

  let acc = '';
  if (c.accessory === 'round-glasses') {
    acc = `<circle cx="40" cy="48" r="7" stroke="#171725" stroke-width="2.2" fill="none"/><circle cx="60" cy="48" r="7" stroke="#171725" stroke-width="2.2" fill="none"/><line x1="47" y1="48" x2="53" y2="48" stroke="#171725" stroke-width="2.2"/>`;
  } else if (c.accessory === 'square-glasses') {
    acc = `<rect x="33" y="42" width="14" height="11" rx="3" stroke="#171725" stroke-width="2.2" fill="none"/><rect x="53" y="42" width="14" height="11" rx="3" stroke="#171725" stroke-width="2.2" fill="none"/><line x1="47" y1="47" x2="53" y2="47" stroke="#171725" stroke-width="2.2"/>`;
  } else if (c.accessory === 'headband') {
    acc = `<path d="M27 36C35 23 65 23 73 36" stroke="#C7F36B" stroke-width="4.5" stroke-linecap="round" fill="none"/>`;
  } else if (c.accessory === 'earring') {
    acc = `<circle cx="27" cy="56" r="2.8" fill="#F6C445"/>`;
  }

  const eyesSvg = c.eyes === 'relaxed'
    ? `<path d="M36 48C38 45 42 45 44 48" stroke="#171725" stroke-width="2.3" stroke-linecap="round"/><path d="M56 48C58 45 62 45 64 48" stroke="#171725" stroke-width="2.3" stroke-linecap="round"/>`
    : c.eyes === 'focused'
      ? `<circle cx="40" cy="48" r="3" fill="#171725"/><circle cx="60" cy="48" r="3" fill="#171725"/><circle cx="41" cy="47" r="1" fill="#FFFFFF"/><circle cx="61" cy="47" r="1" fill="#FFFFFF"/>`
      : `<circle cx="40" cy="48" r="2.6" fill="#171725"/><circle cx="60" cy="48" r="2.6" fill="#171725"/>`;

  const browsSvg = c.brows === 'straight'
    ? `<line x1="35" y1="41" x2="44" y2="41" stroke="${hair}" stroke-width="2" stroke-linecap="round"/><line x1="56" y1="41" x2="65" y2="41" stroke="${hair}" stroke-width="2" stroke-linecap="round"/>`
    : `<path d="M35 42C38 40 42 40 44 42" stroke="${hair}" stroke-width="2" stroke-linecap="round"/><path d="M56 42C58 40 62 40 65 42" stroke="${hair}" stroke-width="2" stroke-linecap="round"/>`;

  const clothingDetail = c.clothing === 'collar'
    ? `<path d="M40 72L50 82L60 72" fill="#FAF9F5"/>`
    : c.clothing === 'hoodie'
      ? `<path d="M35 72C40 79 60 79 65 72" stroke="#FAF9F5" stroke-width="2.6" fill="none"/><line x1="44" y1="78" x2="44" y2="90" stroke="#FAF9F5" stroke-width="2" stroke-linecap="round"/><line x1="56" y1="78" x2="56" y2="90" stroke="#FAF9F5" stroke-width="2" stroke-linecap="round"/>`
      : `<path d="M42 72C44 77 56 77 58 72" stroke="#FAF9F5" stroke-width="2.5" stroke-linecap="round"/>`;

  const smile = c.expression === 'curious'
    ? `<path d="M46 61H54" stroke="#171725" stroke-width="2.4" stroke-linecap="round"/>`
    : c.expression === 'proud'
      ? `<path d="M42 58C46 64 54 64 58 58Z" fill="#FF806B"/>`
      : `<path d="M43 59C46 63.5 54 63.5 57 59" stroke="#171725" stroke-width="2.4" stroke-linecap="round"/>`;

  return `<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}" viewBox="0 0 100 100" fill="none">
    <rect width="100" height="100" rx="50" fill="${bg}"/>
    ${hairBack}
    <path d="M20 98C22 78 34 72 50 72C66 72 78 78 80 98Z" fill="${clothes}"/>
    ${clothingDetail}
    <rect x="44" y="64" width="12" height="12" rx="6" fill="${skin}"/>
    <rect x="29" y="28" width="42" height="42" rx="${faceRx}" fill="${skin}"/>
    ${eyesSvg}
    ${browsSvg}
    <circle cx="34" cy="55" r="3" fill="#FF806B" fill-opacity="0.35"/>
    <circle cx="66" cy="55" r="3" fill="#FF806B" fill-opacity="0.35"/>
    ${smile}
    ${hairFront}
    ${acc}
  </svg>`;
}

export function renderUserPhoto(size = 48, photoCfg = {}) {
  const bg = photoCfg.bg || '#EAE5FF';
  const tone = photoCfg.tone || '#D99B78';
  const zoom = photoCfg.zoom || 1.0;
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}" viewBox="0 0 100 100" fill="none">
    <defs>
      <linearGradient id="photoBg_${size}" x1="0" y1="0" x2="100" y2="100" gradientUnits="userSpaceOnUse">
        <stop offset="0%" stop-color="${bg}"/>
        <stop offset="100%" stop-color="#D7E4FF"/>
      </linearGradient>
      <clipPath id="photoClip_${size}"><circle cx="50" cy="50" r="47"/></clipPath>
    </defs>
    <rect width="100" height="100" rx="50" fill="url(#photoBg_${size})"/>
    <g clip-path="url(#photoClip_${size})" transform="translate(50 50) scale(${zoom}) translate(-50 -50)">
      <path d="M16 100C18 76 34 69 50 69C66 69 82 76 84 100Z" fill="#2A2A42"/>
      <path d="M39 70L50 82L61 70" fill="#FAF9F5"/>
      <rect x="44" y="59" width="12" height="14" rx="5" fill="${tone}"/>
      <path d="M30 42C30 22 40 16 50 16C60 16 70 22 70 42V55C68 58 64 62 50 62C36 62 32 58 30 55Z" fill="#251F30"/>
      <ellipse cx="50" cy="44" rx="16.5" ry="20" fill="${tone}"/>
      <path d="M33 36C37 23 63 23 67 36C59 29 41 29 33 36Z" fill="#251F30"/>
      <circle cx="43.5" cy="44" r="2.1" fill="#171725"/>
      <circle cx="56.5" cy="44" r="2.1" fill="#171725"/>
      <path d="M44 53C47 56.5 53 56.5 56 53" stroke="#7A3E36" stroke-width="2.1" stroke-linecap="round"/>
    </g>
    <circle cx="50" cy="50" r="47" stroke="#7055E8" stroke-width="3"/>
  </svg>`;
}
