import { AGE_MODES, SKILLS } from '../data/tokens.js';
import { renderAvatar, renderIcon, renderUserPhoto } from './svgBrand.js';

export function renderIdentity(ctx, size = 40) {
  const user = ctx.user;
  if (ctx.identityMode === 'photo') {
    return `<div style="width:${size}px;height:${size}px;border-radius:999px;overflow:hidden;flex-shrink:0;position:relative;" title="Profile Photo Mode">${renderUserPhoto(size, user.photo)}</div>`;
  }
  return `<div style="width:${size}px;height:${size}px;border-radius:999px;overflow:hidden;flex-shrink:0;" title="Custom Avatar Mode">${renderAvatar(user.avatar, size)}</div>`;
}

export function renderBottomNav(activeTab = 'home') {
  const tabs = [
    { id: 'home', label: 'Home', icon: 'home', nav: '22' },
    { id: 'skills', label: 'Skills', icon: 'skills', nav: '26' },
    { id: 'progress', label: 'Progress', icon: 'progress', nav: '49' },
    { id: 'rewards', label: 'Rewards', icon: 'rewards', nav: '55' },
    { id: 'profile', label: 'Profile', icon: 'profile', nav: '61' }
  ];
  return `<nav class="m-bottom-nav" aria-label="Primary Navigation">
    ${tabs.map(t => `
      <button class="m-nav-item ${activeTab === t.id ? 'active' : ''}" data-proto-nav="${t.nav}">
        ${renderIcon(t.icon, 20, activeTab === t.id ? 'var(--primary)' : 'var(--text-muted)')}
        <span>${t.label}</span>
      </button>
    `).join('')}
  </nav>`;
}

export function renderTopNav(title, leftAction = null, rightHtml = '') {
  return `<div style="display:flex;align-items:center;justify-content:space-between;gap:10px;padding:4px 0 6px;">
    <div style="display:flex;align-items:center;gap:10px;">
      ${leftAction ? `<button class="m-icon-btn" data-proto-nav="${leftAction}" aria-label="Back">${renderIcon('arrowLeft', 18)}</button>` : ''}
      <span class="m-h3">${title}</span>
    </div>
    <div style="display:flex;align-items:center;gap:8px;">${rightHtml}</div>
  </div>`;
}

export function renderProgressRing(percent = 72, size = 64, color = '#7055E8', label = '') {
  const r = (size - 8) / 2;
  const circ = 2 * Math.PI * r;
  const offset = circ - (percent / 100) * circ;
  return `<div style="position:relative;width:${size}px;height:${size}px;display:inline-flex;align-items:center;justify-content:center;flex-shrink:0;">
    <svg width="${size}" height="${size}" viewBox="0 0 ${size} ${size}">
      <circle cx="${size / 2}" cy="${size / 2}" r="${r}" stroke="var(--border-default)" stroke-width="6" fill="none"/>
      <circle cx="${size / 2}" cy="${size / 2}" r="${r}" stroke="${color}" stroke-width="6" stroke-linecap="round"
        fill="none" stroke-dasharray="${circ.toFixed(1)}" stroke-dashoffset="${offset.toFixed(1)}"
        transform="rotate(-90 ${size / 2} ${size / 2})"/>
    </svg>
    <span style="position:absolute;font-size:${size > 60 ? 13 : 11}px;font-weight:800;">${label || percent + '%'}</span>
  </div>`;
}

export function renderSparkBars(values = [42, 68, 54, 82, 76, 90, 64], highlightIdx = 5, height = 74) {
  const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  return `<div style="display:grid;grid-template-columns:repeat(${values.length},1fr);gap:8px;align-items:end;height:${height + 22}px;">
    ${values.map((v, i) => `
      <div style="display:flex;flex-direction:column;align-items:center;gap:5px;height:100%;justify-content:flex-end;">
        <div style="width:100%;height:${Math.round((v / 100) * height)}px;border-radius:8px;background:${i === highlightIdx ? 'var(--primary)' : i === values.length - 1 ? 'var(--secondary)' : 'var(--bg-subtle)'};border:1px solid var(--border-default);"></div>
        <span class="m-small" style="font-size:10px;font-weight:700;">${days[i] || ''}</span>
      </div>
    `).join('')}
  </div>`;
}

export function renderSkillRadarSvg(size = 180) {
  const cx = size / 2;
  const cy = size / 2;
  const maxR = size * 0.37;
  const pts = SKILLS.map((s, i) => {
    const ang = (Math.PI * 2 * i) / SKILLS.length - Math.PI / 2;
    const r = (s.progress / 100) * maxR;
    return [cx + Math.cos(ang) * r, cy + Math.sin(ang) * r];
  });
  const poly = pts.map(p => `${p[0].toFixed(1)},${p[1].toFixed(1)}`).join(' ');
  const rings = [0.35, 0.65, 1].map(k => {
    const rPts = SKILLS.map((_, i) => {
      const ang = (Math.PI * 2 * i) / SKILLS.length - Math.PI / 2;
      return `${(cx + Math.cos(ang) * maxR * k).toFixed(1)},${(cy + Math.sin(ang) * maxR * k).toFixed(1)}`;
    }).join(' ');
    return `<polygon points="${rPts}" fill="none" stroke="var(--border-default)" stroke-width="1"/>`;
  }).join('');

  return `<svg width="${size}" height="${size}" viewBox="0 0 ${size} ${size}">
    ${rings}
    <polygon points="${poly}" fill="rgba(112, 85, 232, 0.22)" stroke="#7055E8" stroke-width="2.2" stroke-linejoin="round"/>
    ${pts.map((p, i) => `<circle cx="${p[0].toFixed(1)}" cy="${p[1].toFixed(1)}" r="3.5" fill="${SKILLS[i].color}"/>`).join('')}
  </svg>`;
}

export function phoneShell(ctx, { id, title, activeTab = null, bodyHtml, footerHtml = '', bgOverride = '' }) {
  const ageCfg = AGE_MODES[ctx.ageBand] || AGE_MODES['18-35'];
  const devWidth = ctx.deviceWidth || 390;
  const devHeight = devWidth === 320 ? 690 : devWidth === 412 ? 880 : 844;
  return `<div class="phone-screen"
    data-screen-id="${id}"
    data-theme="${ctx.theme}"
    data-high-contrast="${ctx.highContrast ? 'true' : 'false'}"
    data-reduced-motion="${ctx.reducedMotion ? 'true' : 'false'}"
    style="--device-width:${devWidth}px;--device-height:${devHeight}px;--age-font-scale:${ageCfg.fontScale};--age-touch-min:${ageCfg.touchMin};--age-radius-scale:${ageCfg.radiusScale};${bgOverride ? `background:${bgOverride};` : ''}">
    <div class="status-bar">
      <span>9:41</span>
      <div class="status-island" aria-hidden="true"></div>
      <span style="display:inline-flex;align-items:center;gap:4px;">5G · 94%</span>
    </div>
    <div class="screen-scroll">
      ${bodyHtml}
    </div>
    ${footerHtml}
    ${activeTab ? renderBottomNav(activeTab) : ''}
  </div>`;
}

export function renderAgeHintBanner(ctx) {
  const ageCfg = AGE_MODES[ctx.ageBand] || AGE_MODES['18-35'];
  if (ctx.ageBand === '18-35') return '';
  return `<div style="display:flex;align-items:center;justify-content:space-between;gap:8px;padding:8px 12px;border-radius:12px;background:var(--primary-soft);font-size:11px;font-weight:700;color:var(--primary);">
    <span>${ageCfg.label}</span>
    <span>${ageCfg.badge}</span>
  </div>`;
}

export function renderSkillChip(skill) {
  return `<span style="display:inline-flex;align-items:center;gap:6px;padding:4px 10px;border-radius:999px;background:${skill.soft};color:#171725;font-size:11px;font-weight:700;">
    ${renderIcon(skill.icon, 13, skill.color)} ${skill.short}
  </span>`;
}
