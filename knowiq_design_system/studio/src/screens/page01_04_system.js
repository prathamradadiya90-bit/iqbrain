import { AGE_MODES, COLOR_SWATCHES, SKILLS } from '../data/tokens.js';
import { renderAppIconSvg, renderAvatar, renderIcon, renderLogoSvg, renderMascotSvg, renderUserPhoto } from '../components/svgBrand.js';
import { renderProgressRing } from '../components/dsLibrary.js';

export function getPage01Artboards(ctx) {
  return [
    {
      id: '01-primary-logo',
      title: '01 · Primary Logo & Wordmark Lockups',
      wide: true,
      meta: 'Brand Identity · Vector Wordmark + ?-Neural Symbol · Light / Dark / Compact / Mono',
      html: `<div class="ds-board" data-theme="${ctx.theme}">
        <div style="display:flex;justify-content:space-between;align-items:flex-end;margin-bottom:24px;">
          <div>
            <span class="m-label">PAGE 01 · BRAND IDENTITY</span>
            <h2 class="m-display" style="margin-top:4px;">KnowIQ? Logo System</h2>
            <p class="m-body" style="margin-top:6px;">The question mark anchors curiosity, discovery, and subtle neural connection—never clinical testing.</p>
          </div>
          <span class="m-pill m-pill-violet">Vector Lockups · Scalable 16px–1024px</span>
        </div>
        <div class="ds-grid-2">
          <div class="m-card" style="background:#FAF9F5;color:#171725;padding:24px;">
            <span class="m-label" style="color:#52526B;">Primary Light Lockup</span>
            <div style="margin-top:16px;">${renderLogoSvg('primary-light', 280)}</div>
          </div>
          <div class="m-card" style="background:#171725;color:#F7F6F2;padding:24px;border-color:#343452;">
            <span class="m-label" style="color:#B8B7CC;">Primary Dark Lockup</span>
            <div style="margin-top:16px;">${renderLogoSvg('primary-dark', 280)}</div>
          </div>
          <div class="m-card" style="padding:24px;">
            <span class="m-label">Compact Header Lockup</span>
            <div style="margin-top:14px;">${renderLogoSvg('compact', 260)}</div>
          </div>
          <div class="m-card" style="background:#FFFFFF;color:#171725;padding:24px;">
            <span class="m-label" style="color:#52526B;">Monochrome Print / Badge</span>
            <div style="margin-top:14px;">${renderLogoSvg('mono', 260)}</div>
          </div>
        </div>
      </div>`
    },
    {
      id: '02-app-icon',
      title: '02 · Adaptive App Icon System',
      wide: true,
      meta: 'Brand Identity · iOS & Android Adaptive Icons · Legibility Verified 16px to 1024px',
      html: `<div class="ds-board" data-theme="${ctx.theme}">
        <span class="m-label">02 · APP ICON ARCHITECTURE</span>
        <h2 class="m-h1" style="margin:6px 0 18px;">Adaptive Squircle & Optical Sizing</h2>
        <div class="ds-grid-4">
          <div class="m-card" style="display:flex;flex-direction:column;align-items:center;gap:12px;">
            ${renderAppIconSvg(96, 'light')}
            <strong style="font-size:13px;">Primary Store Icon</strong>
            <span class="m-small">1024 × 1024 px Master</span>
          </div>
          <div class="m-card" style="display:flex;flex-direction:column;align-items:center;gap:12px;">
            ${renderAppIconSvg(96, 'dark')}
            <strong style="font-size:13px;">Dark / Tinted Mode</strong>
            <span class="m-small">iOS 18 & Material You</span>
          </div>
          <div class="m-card" style="display:flex;flex-direction:column;align-items:center;gap:14px;">
            <div style="display:flex;align-items:center;gap:12px;margin-top:16px;">
              ${renderAppIconSvg(48, 'light')}
              ${renderAppIconSvg(32, 'light')}
              ${renderAppIconSvg(20, 'light')}
            </div>
            <strong style="font-size:13px;">Small-Size Clarity</strong>
            <span class="m-small">48px · 32px · 20px</span>
          </div>
          <div class="m-card-subtle">
            <strong style="font-size:13px;">Clear Space & Rules</strong>
            <ul style="margin:8px 0 0 16px;padding:0;font-size:12px;color:var(--text-secondary);line-height:1.6;">
              <li>Keep 24% safe inset inside adaptive masks.</li>
              <li>No tiny brain folds or glow clutter.</li>
              <li>Lime spark dot stays visible at 16px.</li>
            </ul>
          </div>
        </div>
      </div>`
    },
    {
      id: '03-mascot-expressions',
      title: '03 · Quo Mascot — 8 Expressive States',
      wide: true,
      meta: 'Brand Identity · Original Mascot "Quo" · 8 Emotional & Instructional States',
      html: `<div class="ds-board" data-theme="${ctx.theme}">
        <div style="display:flex;justify-content:space-between;align-items:flex-end;margin-bottom:20px;">
          <div>
            <span class="m-label">03 · ORIGINAL MASCOT SYSTEM</span>
            <h2 class="m-h1" style="margin-top:4px;">Meet Quo — Curiosity Companion</h2>
            <p class="m-body" style="margin-top:4px;">Supportive across ages 3 to 80+: encouraging, calm, never shaming or hyperactive.</p>
          </div>
          <span class="m-pill m-pill-lime">8 Reusable Vector Variants</span>
        </div>
        <div class="ds-grid-4">
          ${[
            ['welcome', 'Welcome', 'Onboarding & greetings'],
            ['thinking', 'Thinking', 'Pondering hints & clues'],
            ['happy', 'Happy', 'Goal progress & warm state'],
            ['celebrating', 'Celebrating', 'Workout & level milestones'],
            ['encouraging', 'Encouraging', 'Gentle try-again moments'],
            ['surprised', 'Surprised', 'New personal best unlocked'],
            ['explaining', 'Explaining', 'Coach & answer breakdowns'],
            ['resting', 'Sleeping / Resting', 'Empty, quiet hours & pause']
          ].map(([expr, name, usage]) => `
            <div class="m-card" style="display:flex;flex-direction:column;align-items:center;text-align:center;gap:8px;">
              ${renderMascotSvg(expr, 84)}
              <strong style="font-size:13px;">${name}</strong>
              <span class="m-small">${usage}</span>
            </div>
          `).join('')}
        </div>
      </div>`
    }
  ];
}

export function getPage02Artboards(ctx) {
  return [
    {
      id: 'fnd-colors',
      title: 'Foundations · Colour Palette & Semantic Tokens',
      wide: true,
      meta: 'Page 02 · Brand, Supporting & Accessible Semantic Colours (Light & Dark)',
      html: `<div class="ds-board" data-theme="${ctx.theme}">
        <span class="m-label">FOUNDATIONS · COLOUR TOKENS</span>
        <h2 class="m-h1" style="margin:6px 0 18px;">Refined Brand & Semantic Palette</h2>
        <div class="ds-grid-4">
          ${COLOR_SWATCHES.map(c => `
            <div class="m-card" style="padding:12px;">
              <div style="height:56px;border-radius:12px;background:${c.hex};border:1px solid var(--border-default);margin-bottom:10px;"></div>
              <strong style="font-size:13px;display:block;">${c.name}</strong>
              <span style="font-family:monospace;font-size:11px;color:var(--primary);font-weight:700;">${c.hex}</span>
              <p class="m-small" style="margin-top:4px;">${c.role}</p>
            </div>
          `).join('')}
        </div>
      </div>`
    },
    {
      id: 'fnd-typography',
      title: 'Foundations · Typography Hierarchy & 4pt Spacing',
      wide: true,
      meta: 'Page 02 · 12 Type Roles + 4px Grid Scale + Radii + Elevation',
      html: `<div class="ds-board" data-theme="${ctx.theme}">
        <div class="ds-grid-2">
          <div class="m-card">
            <span class="m-label">TYPE HIERARCHY · PLUS JAKARTA SANS & INTER</span>
            <div style="display:flex;flex-direction:column;gap:10px;margin-top:14px;">
              <div><span class="m-small">Display · 32/38 · 800</span><div style="font-size:28px;font-weight:800;line-height:1.15;">Small challenges.</div></div>
              <div><span class="m-small">Heading 1 · 26/32 · 800</span><div style="font-size:22px;font-weight:800;">Visible progress every day</div></div>
              <div><span class="m-small">Heading 2 · 22/28 · 700</span><div style="font-size:18px;font-weight:700;">Ten cognitive practice fields</div></div>
              <div><span class="m-small">Heading 3 · 18/24 · 700</span><div style="font-size:16px;font-weight:700;">Logical Reasoning · Level 4</div></div>
              <div><span class="m-small">Body Regular · 15/22 · 400</span><div style="font-size:14px;color:var(--text-secondary);">Honest tracking compared only with your own past sessions.</div></div>
              <div><span class="m-small">Numeric Display · 28/32 · 800</span><div style="font-size:26px;font-weight:800;color:var(--primary);">1,240 XP · 84%</div></div>
            </div>
          </div>
          <div style="display:flex;flex-direction:column;gap:16px;">
            <div class="m-card">
              <span class="m-label">4-POINT SPACING SCALE</span>
              <div style="display:flex;flex-direction:column;gap:8px;margin-top:12px;">
                ${[4, 8, 12, 16, 20, 24, 32, 48].map(sp => `
                  <div style="display:flex;align-items:center;gap:12px;">
                    <span style="width:46px;font-family:monospace;font-size:11px;font-weight:700;">${sp}px</span>
                    <div style="height:10px;width:${sp * 4}px;background:var(--primary);border-radius:4px;"></div>
                  </div>
                `).join('')}
              </div>
            </div>
            <div class="m-card">
              <span class="m-label">RADII & ACCESSIBILITY TOKENS</span>
              <div style="display:flex;gap:10px;flex-wrap:wrap;margin-top:10px;">
                ${[['XS', '6px'], ['SM', '10px'], ['MD', '16px'], ['LG', '22px'], ['XL', '28px'], ['Pill', '999px']].map(([n, r]) => `
                  <div style="padding:8px 12px;border-radius:${r};background:var(--bg-subtle);border:1px solid var(--border-default);font-size:11px;font-weight:700;">${n} · ${r}</div>
                `).join('')}
              </div>
              <p class="m-small" style="margin-top:10px;">Min Touch Target: 48dp default · 56dp children · 60dp Comfort 60+ · 64dp Preschool. Motion honors reduced-motion automatically.</p>
            </div>
          </div>
        </div>
      </div>`
    },
    {
      id: 'fnd-icons',
      title: 'Foundations · Unified Iconography System',
      wide: true,
      meta: 'Page 02 · 2px Stroke, Rounded Cap & Join · 10 Skill Icons + Core App Icons',
      html: `<div class="ds-board" data-theme="${ctx.theme}">
        <span class="m-label">ICONOGRAPHY · 24×24 GRID · 2PX STROKE</span>
        <h2 class="m-h1" style="margin:6px 0 18px;">Coherent Skill & System Icons</h2>
        <div class="ds-grid-5">
          ${SKILLS.map(s => `
            <div class="m-card" style="display:flex;align-items:center;gap:10px;padding:12px;">
              <div style="width:38px;height:38px;border-radius:11px;background:${s.soft};display:flex;align-items:center;justify-content:center;flex-shrink:0;">
                ${renderIcon(s.icon, 20, s.color)}
              </div>
              <div>
                <strong style="font-size:12px;display:block;">${s.short}</strong>
                <span class="m-small" style="font-size:10px;">${s.num} · ${s.color}</span>
              </div>
            </div>
          `).join('')}
        </div>
        <div class="m-card" style="margin-top:16px;display:flex;flex-wrap:wrap;gap:14px;align-items:center;">
          ${['home', 'skills', 'progress', 'rewards', 'profile', 'bell', 'flame', 'spark', 'bolt', 'check', 'close', 'search', 'lock', 'shield', 'sliders', 'share', 'volume', 'mic', 'eye', 'sun', 'moon', 'users', 'camera', 'image', 'help', 'refresh', 'clock', 'star', 'coach'].map(ic => `
            <div style="display:flex;flex-direction:column;align-items:center;gap:4px;width:58px;">
              <div class="m-icon-btn" style="width:38px;height:38px;">${renderIcon(ic, 18)}</div>
              <span class="m-small" style="font-size:10px;">${ic}</span>
            </div>
          `).join('')}
        </div>
      </div>`
    }
  ];
}

export function getPage03Artboards(ctx) {
  return [
    {
      id: 'cmp-library-1',
      title: 'Components · Buttons, Inputs, Controls & Indicators',
      wide: true,
      meta: 'Page 03 · Reusable Figma Components · Auto Layout Ready',
      html: `<div class="ds-board" data-theme="${ctx.theme}">
        <span class="m-label">PAGE 03 · REUSABLE COMPONENT LIBRARY</span>
        <h2 class="m-h1" style="margin:6px 0 18px;">Core Interactive Primitives</h2>
        <div class="ds-grid-3">
          <div class="m-card" style="display:flex;flex-direction:column;gap:10px;">
            <span class="m-label">Buttons & FAB</span>
            <button class="m-btn m-btn-primary">Primary Action</button>
            <button class="m-btn m-btn-lime">Fresh Lime CTA</button>
            <button class="m-btn m-btn-secondary">Secondary Surface</button>
            <button class="m-btn m-btn-tertiary">Tertiary Text Link</button>
            <button class="m-btn m-btn-danger">Destructive Action</button>
            <div style="display:flex;gap:10px;align-items:center;">
              <button class="m-icon-btn">${renderIcon('bell', 18)}</button>
              <button class="m-icon-btn" style="background:var(--primary);color:#fff;border-radius:999px;">${renderIcon('spark', 18, '#C7F36B')}</button>
              <span class="m-small">Icon Button + FAB</span>
            </div>
          </div>
          <div class="m-card" style="display:flex;flex-direction:column;gap:10px;">
            <span class="m-label">Inputs & Form Controls</span>
            <input class="m-input" value="Maya Lin" aria-label="Text input" />
            <input class="m-input" type="password" value="••••••••••" aria-label="Password input" />
            <div style="position:relative;">
              <input class="m-input" style="padding-left:36px;" placeholder="Search 10 thinking skills…" />
              <span style="position:absolute;left:12px;top:14px;opacity:0.6;">${renderIcon('search', 16)}</span>
            </div>
            <div style="display:flex;align-items:center;justify-content:space-between;padding:4px 0;">
              <span style="font-size:13px;font-weight:600;">Audio Guidance</span>
              <button class="m-toggle on" aria-label="Toggle"></button>
            </div>
            <div style="display:flex;align-items:center;gap:12px;">
              <span class="m-pill m-pill-violet">${renderIcon('check', 13)} Checked</span>
              <span class="m-pill m-pill-neutral">○ Radio On</span>
            </div>
            <input type="range" min="1" max="5" value="3" style="accent-color:#7055E8;" />
          </div>
          <div class="m-card" style="display:flex;flex-direction:column;gap:12px;">
            <span class="m-label">Progress, Badges & Identity</span>
            <div style="display:flex;align-items:center;gap:14px;">
              ${renderProgressRing(78, 62, '#7055E8')}
              ${renderProgressRing(92, 62, '#178A5B', '2:10')}
              <div>
                <div class="m-pill m-pill-coral">${renderIcon('flame', 14)} 6-Day Streak</div>
                <div class="m-pill m-pill-lime" style="margin-top:6px;">${renderIcon('bolt', 14)} 1,240 XP · Lvl 7</div>
              </div>
            </div>
            <div class="m-progress-track"><div class="m-progress-fill" style="width:74%;"></div></div>
            <div style="display:flex;align-items:center;gap:12px;">
              ${renderAvatar(ctx.user.avatar, 44)}
              ${renderUserPhoto(44, ctx.user.photo)}
              <div>
                <strong style="font-size:13px;display:block;">Dual Identity</strong>
                <span class="m-small">Avatar & User Photo</span>
              </div>
            </div>
          </div>
        </div>
      </div>`
    },
    {
      id: 'cmp-library-2',
      title: 'Components · Cards, Navigation, Modals & Feedback',
      wide: true,
      meta: 'Page 03 · Skill Card, Mission Card, Bottom Nav, Toast, Tooltip & Dialog',
      html: `<div class="ds-board" data-theme="${ctx.theme}">
        <span class="m-label">COMPONENTS · CARDS, NAVIGATION & OVERLAYS</span>
        <div class="ds-grid-3" style="margin-top:14px;">
          <div class="m-card-hero">
            <span class="m-pill m-pill-lime">Daily Mission · 2 min</span>
            <h3 class="m-h2" style="margin:10px 0 4px;color:#fff;">3-Skill Quick Workout</h3>
            <p style="margin:0 0 12px;font-size:12px;opacity:0.9;">Logic, Patterns & Working Memory</p>
            <button class="m-btn m-btn-lime">Start Workout</button>
          </div>
          <div class="m-card">
            <div style="display:flex;align-items:center;justify-content:space-between;">
              <div style="display:flex;align-items:center;gap:10px;">
                <div style="width:40px;height:40px;border-radius:12px;background:#EFEAFF;display:flex;align-items:center;justify-content:center;">${renderIcon('logic', 20, '#7055E8')}</div>
                <div><strong style="font-size:14px;">Logical Reasoning</strong><div class="m-small">Level 4 · 82% accuracy</div></div>
              </div>
              <span class="m-pill m-pill-violet">74%</span>
            </div>
            <div class="m-progress-track" style="margin-top:12px;"><div class="m-progress-fill" style="width:74%;"></div></div>
          </div>
          <div class="m-card" style="display:flex;flex-direction:column;gap:10px;">
            <div style="padding:10px 12px;border-radius:12px;background:var(--success-bg);color:var(--success);font-size:12px;font-weight:700;display:flex;align-items:center;gap:8px;">
              ${renderIcon('check', 16)} Toast: Saved your reminder preferences.
            </div>
            <div style="padding:12px;border-radius:14px;background:var(--bg-subtle);border:1px solid var(--border-default);">
              <strong style="font-size:12px;">Confirmation Dialog</strong>
              <p class="m-small" style="margin:4px 0 8px;">Pause this workout? Your current progress will be saved.</p>
              <div style="display:flex;gap:8px;">
                <button class="m-btn m-btn-secondary" style="min-height:34px;font-size:12px;">Keep Going</button>
                <button class="m-btn m-btn-primary" style="min-height:34px;font-size:12px;">Save & Exit</button>
              </div>
            </div>
          </div>
        </div>
      </div>`
    }
  ];
}

export function getPage04Artboards(ctx) {
  return [
    {
      id: 'var-states',
      title: 'Variants · Interactive Component States',
      wide: true,
      meta: 'Page 04 · Default, Hover, Pressed, Focus, Disabled, Selected, Error & Loading',
      html: `<div class="ds-board" data-theme="${ctx.theme}">
        <span class="m-label">PAGE 04 · COMPONENT STATES MATRIX</span>
        <h2 class="m-h1" style="margin:6px 0 18px;">Every Interactive State Defined</h2>
        <div class="ds-grid-4">
          ${[
            ['Default', 'background:var(--primary);color:#fff;', 'Tap to continue'],
            ['Hover', 'background:#5E43D6;color:#fff;', 'Pointer highlight'],
            ['Pressed', 'background:#4F36BF;color:#fff;transform:scale(0.97);', '97% spring scale'],
            ['Focus Ring', 'background:var(--primary);color:#fff;box-shadow:0 0 0 3px rgba(112,85,232,0.38);', '3px WCAG outline'],
            ['Selected', 'background:var(--primary-soft);color:var(--primary);border:2px solid var(--primary);', 'Active option card'],
            ['Disabled', 'background:var(--bg-subtle);color:var(--text-muted);opacity:0.6;', 'Non-interactive'],
            ['Error State', 'background:var(--error-bg);color:var(--error);border:1.5px solid var(--error);', 'Clear fix hint'],
            ['Loading', 'background:var(--primary);color:#fff;opacity:0.85;', 'Preparing items…']
          ].map(([label, style, sub]) => `
            <div class="m-card">
              <span class="m-label">${label}</span>
              <div style="margin:12px 0 8px;padding:12px;border-radius:14px;text-align:center;font-size:13px;font-weight:700;${style}">${label}</div>
              <span class="m-small">${sub}</span>
            </div>
          `).join('')}
        </div>
      </div>`
    },
    {
      id: 'var-age-matrix',
      title: 'Variants · 7 Age-Adaptive Design Rules',
      wide: true,
      meta: 'Page 04 · Adaptive Typography, Touch Targets, Density, Timers & Child Safety',
      html: `<div class="ds-board" data-theme="${ctx.theme}">
        <span class="m-label">AGE-ADAPTIVE DESIGN SYSTEM · ALL 7 BANDS</span>
        <h2 class="m-h1" style="margin:6px 0 16px;">One Brand, Seven Thoughtfully Adapted Experiences</h2>
        <div class="ds-grid-4">
          ${Object.values(AGE_MODES).map(m => `
            <div class="m-card" style="border-color:${ctx.ageBand === m.id ? 'var(--primary)' : 'var(--border-default)'};border-width:${ctx.ageBand === m.id ? '2px' : '1px'};">
              <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;">
                <strong style="font-size:13px;">${m.shortLabel}</strong>
                <span class="m-pill m-pill-violet" style="font-size:10px;">${m.badge}</span>
              </div>
              <div class="m-small" style="line-height:1.6;">
                <div>Font Scale: <strong>${Math.round(m.fontScale * 100)}%</strong></div>
                <div>Touch Target: <strong>${m.touchMin}dp</strong></div>
                <div>Timers: <strong>${m.timedAllowed ? 'Optional' : 'Untimed'}</strong></div>
                <div>Audio: <strong>${m.audioFirst ? 'Audio-first' : 'Optional'}</strong></div>
                <div>Social: <strong>${m.socialSharing ? 'Allowed' : 'Private/Locked'}</strong></div>
              </div>
            </div>
          `).join('')}
        </div>
      </div>`
    }
  ];
}
