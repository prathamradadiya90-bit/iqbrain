import { AGE_MODES, DEFAULT_USER, PAGES } from './data/tokens.js';
import { getAllScreensCount, getArtboardsForPage } from './app/screenRegistry.js';
import { FLOW_START_MAP, renderPrototypeModal } from './app/prototypeRunner.js';
import { buildFigmaEditableSvg, downloadSvgFile } from './app/svgExporter.js';
import { renderAppIconSvg } from './components/svgBrand.js';

const state = {
  activePageId: 'page-06',
  selectedArtboardId: '22-home-returning',
  layerFilter: '',
  zoom: 0.85,
  theme: 'light',
  ageBand: '18-35',
  deviceWidth: 390,
  identityMode: 'avatar',
  highContrast: false,
  reducedMotion: false,
  activeSkillId: 'logical',
  selectedAnswerIdx: 0,
  progressTimeframe: 'Week',
  shareTemplateId: 'streak7',
  memoryTiles: [0, 4],
  audioPlayed: false,
  protoOpen: false,
  protoFlowId: 'flow-b',
  protoScreenNum: '22',
  user: JSON.parse(JSON.stringify(DEFAULT_USER)),
  tokenOverrides: {
    primary: '#7055E8',
    secondary: '#C7F36B',
    accent: '#FF806B'
  }
};

function applyLiveTokenOverrides() {
  const root = document.documentElement;
  root.style.setProperty('--primary', state.tokenOverrides.primary);
  root.style.setProperty('--secondary', state.tokenOverrides.secondary);
  root.style.setProperty('--accent', state.tokenOverrides.accent);
}

function render() {
  applyLiveTokenOverrides();
  const root = document.getElementById('studio-root');
  const activePage = PAGES.find(p => p.id === state.activePageId) || PAGES[0];
  const artboards = getArtboardsForPage(state.activePageId, state);
  const { total, counts } = getAllScreensCount(state);

  const filteredArtboards = artboards.filter(a =>
    a.title.toLowerCase().includes(state.layerFilter.toLowerCase()) ||
    a.id.toLowerCase().includes(state.layerFilter.toLowerCase())
  );

  const selectedArtboard = artboards.find(a => a.id === state.selectedArtboardId) || artboards[0];
  if (selectedArtboard && selectedArtboard.id !== state.selectedArtboardId) {
    state.selectedArtboardId = selectedArtboard.id;
  }

  const ageCfg = AGE_MODES[state.ageBand] || AGE_MODES['18-35'];

  root.innerHTML = `<div class="studio-shell">
    <header class="studio-topbar">
      <div class="topbar-left">
        <div class="studio-brand-pill">
          ${renderAppIconSvg(24, 'light')}
          <span>KnowIQ? Studio</span>
          <span class="studio-badge">${total} ARTBOARDS</span>
        </div>
        <select class="tb-select" id="sel-device" aria-label="Device Width">
          <option value="320" ${state.deviceWidth === 320 ? 'selected' : ''}>320px · Compact</option>
          <option value="390" ${state.deviceWidth === 390 ? 'selected' : ''}>390px · iPhone</option>
          <option value="412" ${state.deviceWidth === 412 ? 'selected' : ''}>412px · Android</option>
        </select>
        <select class="tb-select" id="sel-age" aria-label="Age Adaptive Mode">
          ${Object.values(AGE_MODES).map(m => `<option value="${m.id}" ${state.ageBand === m.id ? 'selected' : ''}>${m.label}</option>`).join('')}
        </select>
      </div>

      <div class="topbar-center">
        <button class="tb-btn ${state.theme === 'light' ? 'active' : ''}" id="btn-theme-light">☀ Light</button>
        <button class="tb-btn ${state.theme === 'dark' ? 'active' : ''}" id="btn-theme-dark">☾ Dark</button>
        <div class="tb-divider"></div>
        <button class="tb-btn ${state.identityMode === 'avatar' ? 'active' : ''}" id="btn-id-avatar">Avatar</button>
        <button class="tb-btn ${state.identityMode === 'photo' ? 'active' : ''}" id="btn-id-photo">Photo</button>
      </div>

      <div class="topbar-right">
        <select class="tb-select" id="sel-zoom" aria-label="Canvas Zoom">
          ${[0.5, 0.7, 0.85, 1.0, 1.2].map(z => `<option value="${z}" ${state.zoom === z ? 'selected' : ''}>${Math.round(z * 100)}%</option>`).join('')}
        </select>
        <button class="tb-btn" id="btn-export-svg">Export Figma SVG</button>
        <button class="tb-btn play-proto" id="btn-play-proto">▶ Play Prototype</button>
      </div>
    </header>

    <aside class="studio-left">
      <div class="panel-header"><span>Pages (12)</span><span>Figma Structure</span></div>
      <div class="pages-list">
        ${PAGES.map(p => `
          <button class="page-item ${state.activePageId === p.id ? 'active' : ''}" data-page-id="${p.id}">
            <span>${p.num} · ${p.name}</span>
            <span class="page-count">${counts[p.id] || 0}</span>
          </button>
        `).join('')}
      </div>
      <div class="panel-header"><span>Layers & Frames</span><span>${filteredArtboards.length}</span></div>
      <div class="layer-search-wrap">
        <input class="layer-search" id="layer-search" placeholder="Filter artboards…" value="${state.layerFilter}" />
      </div>
      <div class="layers-list">
        ${filteredArtboards.map(a => `
          <button class="layer-item ${selectedArtboard?.id === a.id ? 'active' : ''}" data-select-artboard="${a.id}">
            <span class="layer-icon">${a.wide ? '⊞' : '📱'}</span>
            <span style="overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">${a.title}</span>
          </button>
        `).join('')}
      </div>
    </aside>

    <main class="studio-canvas-wrap">
      <div class="canvas-zoom-stage" style="transform:scale(${state.zoom});width:${Math.round(100 / state.zoom)}%;">
        <div class="canvas-page-banner">
          <div>
            <h2>PAGE ${activePage.num} — ${activePage.name}</h2>
            <p>${activePage.desc}</p>
          </div>
          <span class="studio-badge">${artboards.length} Frames · ${state.theme.toUpperCase()} · ${ageCfg.shortLabel}</span>
        </div>
        <div class="artboards-grid">
          ${artboards.map(a => `
            <div class="artboard-wrapper ${selectedArtboard?.id === a.id ? 'selected' : ''}" id="art-${a.id}" data-select-artboard="${a.id}">
              <div class="artboard-label">
                <span>${a.title}</span>
                <span>${a.wide ? '1120px' : `${state.deviceWidth}px`}</span>
              </div>
              <div class="${a.wide ? 'artboard-wide-frame' : 'artboard-frame'}">
                ${a.html}
              </div>
            </div>
          `).join('')}
        </div>
      </div>
    </main>

    <aside class="studio-right">
      <div class="panel-header"><span>Design Inspector</span><span>Editable</span></div>
      <div class="inspector-section">
        <h4>Selected Frame</h4>
        <div class="insp-meta-box">
          <strong>${selectedArtboard?.title || 'None'}</strong>
          <div style="color:#9A9AB2;margin-top:4px;">${selectedArtboard?.meta || ''}</div>
          ${selectedArtboard?.screenNum ? `<button class="insp-action-btn primary" id="btn-test-selected">▶ Test Frame in Prototype</button>` : ''}
          <button class="insp-action-btn" id="btn-export-selected">Download Editable .SVG</button>
        </div>
      </div>

      <div class="inspector-section">
        <h4>Live Token Overrides</h4>
        <div class="insp-row"><label>Primary (Violet)</label><input type="color" class="insp-color" id="tok-primary" value="${state.tokenOverrides.primary}" /></div>
        <div class="insp-row"><label>Secondary (Lime)</label><input type="color" class="insp-color" id="tok-secondary" value="${state.tokenOverrides.secondary}" /></div>
        <div class="insp-row"><label>Accent (Coral)</label><input type="color" class="insp-color" id="tok-accent" value="${state.tokenOverrides.accent}" /></div>
        <button class="insp-action-btn" id="btn-reset-tokens">Reset Brand Tokens</button>
      </div>

      <div class="inspector-section">
        <h4>Age-Adaptive & A11y Audit</h4>
        <div class="insp-meta-box">
          <div>Band: <strong>${ageCfg.label}</strong></div>
          <div>Min Touch Target: <strong>${ageCfg.touchMin}dp</strong></div>
          <div>Type Scale: <strong>${Math.round(ageCfg.fontScale * 100)}%</strong></div>
          <div>Timers: <strong>${ageCfg.timedAllowed ? 'Optional Gentle' : 'Untimed Only'}</strong></div>
          <div>Child Safety: <strong>${ageCfg.parentManaged ? 'Private + Parent Gate' : 'Standard Adult'}</strong></div>
        </div>
        <div class="insp-row" style="margin-top:10px;">
          <label>High Contrast Borders</label>
          <button class="m-toggle ${state.highContrast ? 'on' : ''}" id="insp-hc-toggle"></button>
        </div>
        <div class="insp-row">
          <label>Reduced Motion</label>
          <button class="m-toggle ${state.reducedMotion ? 'on' : ''}" id="insp-rm-toggle"></button>
        </div>
      </div>
    </aside>
  </div>
  ${renderPrototypeModal(state)}`;

  bindEvents();
}

function bindEvents() {
  document.querySelectorAll('[data-page-id]').forEach(btn => {
    btn.addEventListener('click', () => {
      state.activePageId = btn.dataset.pageId;
      const first = getArtboardsForPage(state.activePageId, state)[0];
      state.selectedArtboardId = first?.id || '';
      render();
    });
  });

  document.querySelectorAll('[data-select-artboard]').forEach(el => {
    el.addEventListener('click', (e) => {
      if (e.target.closest('[data-launch-flow]')) return;
      state.selectedArtboardId = el.dataset.selectArtboard;
      const target = document.getElementById(`art-${state.selectedArtboardId}`);
      if (target && e.currentTarget.classList.contains('layer-item')) {
        target.scrollIntoView({ behavior: 'smooth', block: 'center', inline: 'center' });
      }
      render();
    });
  });

  const ls = document.getElementById('layer-search');
  if (ls) {
    ls.addEventListener('input', (e) => {
      state.layerFilter = e.target.value;
      render();
      const nf = document.getElementById('layer-search');
      if (nf) { nf.focus(); nf.setSelectionRange(nf.value.length, nf.value.length); }
    });
  }

  document.getElementById('sel-device')?.addEventListener('change', e => { state.deviceWidth = Number(e.target.value); render(); });
  document.getElementById('sel-age')?.addEventListener('change', e => { state.ageBand = e.target.value; render(); });
  document.getElementById('sel-zoom')?.addEventListener('change', e => { state.zoom = Number(e.target.value); render(); });
  document.getElementById('btn-theme-light')?.addEventListener('click', () => { state.theme = 'light'; render(); });
  document.getElementById('btn-theme-dark')?.addEventListener('click', () => { state.theme = 'dark'; render(); });
  document.getElementById('btn-id-avatar')?.addEventListener('click', () => { state.identityMode = 'avatar'; render(); });
  document.getElementById('btn-id-photo')?.addEventListener('click', () => { state.identityMode = 'photo'; render(); });

  document.getElementById('tok-primary')?.addEventListener('input', e => { state.tokenOverrides.primary = e.target.value; applyLiveTokenOverrides(); });
  document.getElementById('tok-secondary')?.addEventListener('input', e => { state.tokenOverrides.secondary = e.target.value; applyLiveTokenOverrides(); });
  document.getElementById('tok-accent')?.addEventListener('input', e => { state.tokenOverrides.accent = e.target.value; applyLiveTokenOverrides(); });
  document.getElementById('btn-reset-tokens')?.addEventListener('click', () => {
    state.tokenOverrides = { primary: '#7055E8', secondary: '#C7F36B', accent: '#FF806B' };
    render();
  });

  document.getElementById('insp-hc-toggle')?.addEventListener('click', () => { state.highContrast = !state.highContrast; render(); });
  document.getElementById('insp-rm-toggle')?.addEventListener('click', () => { state.reducedMotion = !state.reducedMotion; render(); });

  const exportCurrent = () => {
    const artboards = getArtboardsForPage(state.activePageId, state);
    const sel = artboards.find(a => a.id === state.selectedArtboardId) || artboards[0];
    if (sel) downloadSvgFile(`knowiq-${sel.id}.svg`, buildFigmaEditableSvg(sel, state));
  };
  document.getElementById('btn-export-svg')?.addEventListener('click', exportCurrent);
  document.getElementById('btn-export-selected')?.addEventListener('click', exportCurrent);

  document.getElementById('btn-play-proto')?.addEventListener('click', () => {
    state.protoOpen = true;
    render();
  });

  document.getElementById('btn-test-selected')?.addEventListener('click', () => {
    const artboards = getArtboardsForPage(state.activePageId, state);
    const sel = artboards.find(a => a.id === state.selectedArtboardId);
    if (sel?.screenNum && sel.screenNum !== 'TPL') {
      state.protoScreenNum = sel.screenNum;
    }
    state.protoOpen = true;
    render();
  });

  document.querySelectorAll('[data-launch-flow]').forEach(btn => {
    btn.addEventListener('click', () => {
      state.protoFlowId = btn.dataset.launchFlow;
      state.protoScreenNum = FLOW_START_MAP[state.protoFlowId] || '22';
      state.protoOpen = true;
      render();
    });
  });

  document.getElementById('proto-close-btn')?.addEventListener('click', () => {
    state.protoOpen = false;
    render();
  });

  document.querySelectorAll('[data-select-flow]').forEach(btn => {
    btn.addEventListener('click', () => {
      state.protoFlowId = btn.dataset.selectFlow;
      state.protoScreenNum = FLOW_START_MAP[state.protoFlowId] || '22';
      render();
    });
  });

  // Live Interactive Prototype Phone Bindings
  document.querySelectorAll('[data-proto-nav]').forEach(el => {
    el.addEventListener('click', (e) => {
      e.stopPropagation();
      if (el.dataset.protoSkill) state.activeSkillId = el.dataset.protoSkill;
      if (el.dataset.protoAnswer !== undefined) state.selectedAnswerIdx = Number(el.dataset.protoAnswer);
      if (el.dataset.protoIdentity) state.identityMode = el.dataset.protoIdentity;
      if (el.dataset.protoTheme) state.theme = el.dataset.protoTheme;
      if (el.dataset.protoShareTpl) state.shareTemplateId = el.dataset.protoShareTpl;
      state.protoScreenNum = el.dataset.protoNav;
      if (!state.protoOpen) {
        state.protoOpen = true;
      }
      render();
    });
  });

  document.querySelectorAll('[data-proto-age]').forEach(el => {
    el.addEventListener('click', () => { state.ageBand = el.dataset.protoAge; render(); });
  });

  document.querySelectorAll('[data-proto-goal]').forEach(el => {
    el.addEventListener('click', () => { state.user.dailyGoalMins = Number(el.dataset.protoGoal); render(); });
  });

  document.querySelectorAll('[data-proto-interest]').forEach(el => {
    el.addEventListener('click', () => {
      const id = el.dataset.protoInterest;
      const list = state.user.interests;
      if (list.includes(id)) {
        state.user.interests = list.filter(x => x !== id);
      } else {
        state.user.interests = [...list, id];
      }
      render();
    });
  });

  document.querySelectorAll('[data-proto-toggle]').forEach(el => {
    el.addEventListener('click', () => {
      const k = el.dataset.protoToggle;
      state.user.toggles[k] = !state.user.toggles[k];
      render();
    });
  });

  document.querySelectorAll('[data-proto-avatar]').forEach(el => {
    el.addEventListener('click', () => {
      const [key, val] = el.dataset.protoAvatar.split(':');
      state.user.avatar[key] = val;
      state.identityMode = 'avatar';
      render();
    });
  });

  document.querySelectorAll('[data-proto-photo-zoom]').forEach(el => {
    el.addEventListener('click', () => {
      const delta = Number(el.dataset.protoPhotoZoom);
      state.user.photo.zoom = Math.max(0.8, Math.min(1.5, Number(((state.user.photo.zoom || 1) + delta).toFixed(1))));
      render();
    });
  });

  document.querySelectorAll('[data-proto-photo-bg]').forEach(el => {
    el.addEventListener('click', () => { state.user.photo.bg = el.dataset.protoPhotoBg; render(); });
  });

  document.querySelectorAll('[data-proto-photo-privacy]').forEach(el => {
    el.addEventListener('click', () => {
      state.user.photo.privacy = state.user.photo.privacy === 'Private (Device Only)' ? 'Family Circle' : 'Private (Device Only)';
      render();
    });
  });

  document.querySelectorAll('[data-proto-timeframe]').forEach(el => {
    el.addEventListener('click', () => { state.progressTimeframe = el.dataset.protoTimeframe; render(); });
  });

  document.querySelectorAll('[data-proto-share-tpl]').forEach(el => {
    el.addEventListener('click', () => { state.shareTemplateId = el.dataset.protoShareTpl; render(); });
  });

  document.querySelectorAll('[data-proto-memtile]').forEach(el => {
    el.addEventListener('click', () => {
      const idx = Number(el.dataset.protoMemtile);
      const cur = state.memoryTiles || [];
      if (cur.includes(idx)) state.memoryTiles = cur.filter(x => x !== idx);
      else if (cur.length < 3) state.memoryTiles = [...cur, idx];
      render();
    });
  });

  document.querySelectorAll('[data-proto-audio-play]').forEach(el => {
    el.addEventListener('click', () => { state.audioPlayed = !state.audioPlayed; render(); });
  });

  document.querySelectorAll('[data-proto-theme]').forEach(el => {
    el.addEventListener('click', () => { state.theme = el.dataset.protoTheme; render(); });
  });

  document.querySelectorAll('[data-proto-a11y]').forEach(el => {
    el.addEventListener('click', () => {
      const k = el.dataset.protoA11y;
      if (k === 'highContrast') state.highContrast = !state.highContrast;
      if (k === 'reducedMotion') state.reducedMotion = !state.reducedMotion;
      render();
    });
  });
}

render();
