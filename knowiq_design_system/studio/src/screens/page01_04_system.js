import { AGE_MODES, COLOR_SWATCHES, SKILLS } from '../data/tokens.js';
import { renderAppIconSvg, renderAvatar, renderIcon, renderLogoSvg, renderMascotSvg, renderUserPhoto } from '../components/svgBrand.js';
import { renderBottomNav, renderProgressRing, renderTopNav } from '../components/dsLibrary.js';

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
      title: '03 · Quo Mascot — 8 Expressive States & Brand Voice',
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
              <div style="height:52px;border-radius:12px;background:${c.hex};border:1px solid var(--border-default);margin-bottom:8px;"></div>
              <strong style="font-size:13px;display:block;">${c.name}</strong>
              <span style="font-family:monospace;font-size:11px;color:var(--primary);font-weight:700;">${c.hex}</span>
              <p class="m-small" style="margin-top:3px;">${c.role}</p>
            </div>
          `).join('')}
        </div>
      </div>`
    },
    {
      id: 'fnd-typography',
      title: 'Foundations · All 12 Type Roles, 4pt Spacing, Grid, Motion & Illustration',
      wide: true,
      meta: 'Page 02 · Complete 12-Step Type Hierarchy + 4px Grid + Responsive Safe Areas + Motion Rules',
      html: `<div class="ds-board" data-theme="${ctx.theme}">
        <div class="ds-grid-2">
          <div class="m-card">
            <span class="m-label">ALL 12 TYPOGRAPHY ROLES</span>
            <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-top:12px;">
              <div><span class="m-small">1. Display · 32/38 · 800</span><div style="font-size:24px;font-weight:800;">Explore</div></div>
              <div><span class="m-small">2. Heading 1 · 26/32 · 800</span><div style="font-size:20px;font-weight:800;">Daily Focus</div></div>
              <div><span class="m-small">3. Heading 2 · 22/28 · 700</span><div style="font-size:17px;font-weight:700;">10 Skill Fields</div></div>
              <div><span class="m-small">4. Heading 3 · 18/24 · 700</span><div style="font-size:15px;font-weight:700;">Logic Level 4</div></div>
              <div><span class="m-small">5. Section Title · 15/20 · 700</span><div style="font-size:14px;font-weight:700;">Recommended</div></div>
              <div><span class="m-small">6. Body Large · 17/25 · 500</span><div style="font-size:15px;font-weight:500;">Calm pacing</div></div>
              <div><span class="m-small">7. Body Regular · 15/22 · 400</span><div style="font-size:13px;">Honest personal growth.</div></div>
              <div><span class="m-small">8. Body Small · 13/18 · 400</span><div style="font-size:12px;color:var(--text-secondary);">2m avg session</div></div>
              <div><span class="m-small">9. Caption · 12/16 · 500</span><div style="font-size:11px;color:var(--text-muted);">Sample data</div></div>
              <div><span class="m-small">10. Label · 11/14 · 700</span><div style="font-size:10px;font-weight:800;letter-spacing:0.06em;">DAILY MISSION</div></div>
              <div><span class="m-small">11. Button Text · 15/20 · 700</span><div style="font-size:13px;font-weight:700;color:var(--primary);">Start Workout</div></div>
              <div><span class="m-small">12. Numeric · 28/32 · 800</span><div style="font-size:22px;font-weight:800;color:var(--primary);">1,240 XP</div></div>
            </div>
          </div>
          <div style="display:flex;flex-direction:column;gap:12px;">
            <div class="m-card">
              <span class="m-label">4PT SPACING & RESPONSIVE GRIDS</span>
              <div style="display:flex;flex-wrap:wrap;gap:6px;margin-top:8px;">
                ${[4, 8, 12, 16, 20, 24, 32, 40, 48, 64].map(sp => `<span class="m-pill m-pill-neutral">${sp}px</span>`).join('')}
              </div>
              <p class="m-small" style="margin-top:8px;">4-column mobile grid · 20px side margins · 12px gutter · Safe-area top 38px / bottom 34px across 320px, 390px, and 412px widths.</p>
            </div>
            <div class="m-card">
              <span class="m-label">ELEVATION, ILLUSTRATION & MOTION</span>
              <p class="m-small" style="margin-top:6px;"><strong>Elevation:</strong> Hairline 1px borders + soft 2px/12px shadows (zero heavy glassmorphism).</p>
              <p class="m-small" style="margin-top:4px;"><strong>Illustration:</strong> Clean geometric primitives with 2px ink accents + restrained palette.</p>
              <p class="m-small" style="margin-top:4px;"><strong>Motion:</strong> 180–240ms ease-out transitions; auto-disabled when Reduced Motion or Comfort 60+ is active.</p>
            </div>
          </div>
        </div>
      </div>`
    },
    {
      id: 'fnd-icons',
      title: 'Foundations · Unified Iconography System (40+ Icons)',
      wide: true,
      meta: 'Page 02 · 24×24 Grid · 2px Stroke · 10 Skill Icons + Navigation & Utility Icons',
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
          ${['home', 'skills', 'progress', 'rewards', 'profile', 'bell', 'flame', 'spark', 'bolt', 'check', 'close', 'arrowRight', 'arrowLeft', 'chevronRight', 'search', 'lock', 'shield', 'sliders', 'share', 'volume', 'mic', 'eye', 'sun', 'moon', 'users', 'camera', 'image', 'help', 'refresh', 'clock', 'star', 'coach'].map(ic => `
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
      title: 'Components · Buttons, Inputs, Selection Controls & Progress',
      wide: true,
      meta: 'Page 03 · All 6 Buttons, Text/Password/Search/Dropdown, Checkbox/Radio/Toggle/Slider, Bars & Rings',
      html: `<div class="ds-board" data-theme="${ctx.theme}">
        <span class="m-label">PAGE 03 · REUSABLE COMPONENT LIBRARY (PART 1)</span>
        <h2 class="m-h1" style="margin:6px 0 18px;">Buttons, Inputs, Controls & Progress Indicators</h2>
        <div class="ds-grid-3">
          <div class="m-card" style="display:flex;flex-direction:column;gap:9px;">
            <span class="m-label">All 6 Button Types</span>
            <button class="m-btn m-btn-primary">Primary Button</button>
            <button class="m-btn m-btn-lime">Fresh Lime CTA</button>
            <button class="m-btn m-btn-secondary">Secondary Button</button>
            <button class="m-btn m-btn-tertiary">Tertiary Button</button>
            <button class="m-btn m-btn-danger">Destructive Button</button>
            <div style="display:flex;gap:10px;align-items:center;">
              <button class="m-icon-btn">${renderIcon('bell', 18)}</button>
              <button class="m-icon-btn" style="background:var(--primary);color:#fff;border-radius:999px;">${renderIcon('spark', 18, '#C7F36B')}</button>
              <span class="m-small">Icon Button & Floating Action Button</span>
            </div>
          </div>
          <div class="m-card" style="display:flex;flex-direction:column;gap:9px;">
            <span class="m-label">Inputs & Form Controls</span>
            <input class="m-input" value="Maya Lin" aria-label="Text input" />
            <input class="m-input" type="password" value="••••••••••" aria-label="Password input" />
            <div style="position:relative;">
              <input class="m-input" style="padding-left:36px;" placeholder="Search 10 thinking skills…" />
              <span style="position:absolute;left:12px;top:14px;opacity:0.6;">${renderIcon('search', 16)}</span>
            </div>
            <select class="m-input" aria-label="Dropdown"><option>Dropdown · Daily Goal: 2 min</option></select>
            <div style="display:flex;align-items:center;justify-content:space-between;">
              <span class="m-pill m-pill-violet">${renderIcon('check', 13)} Checkbox</span>
              <span class="m-pill m-pill-neutral">◉ Radio</span>
              <button class="m-toggle on" aria-label="Toggle"></button>
            </div>
            <input type="range" min="1" max="5" value="3" style="accent-color:#7055E8;" aria-label="Slider" />
          </div>
          <div class="m-card" style="display:flex;flex-direction:column;gap:11px;">
            <span class="m-label">Progress, Indicators & Dual Identity</span>
            <div style="display:flex;align-items:center;gap:12px;">
              ${renderProgressRing(78, 58, '#7055E8')}
              ${renderProgressRing(92, 58, '#178A5B', '8/10')}
              <div>
                <div class="m-pill m-pill-coral">${renderIcon('flame', 13)} 6-Day Streak</div>
                <div class="m-pill m-pill-lime" style="margin-top:5px;">${renderIcon('bolt', 13)} 1,240 XP · Lvl 7</div>
              </div>
            </div>
            <div class="m-progress-track"><div class="m-progress-fill" style="width:74%;"></div></div>
            <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;">
              <span class="m-pill m-pill-neutral">${renderIcon('clock', 12)} 0:24 Timer</span>
              <span class="m-pill m-pill-violet">Q 2 / 5 Counter</span>
            </div>
            <div style="display:flex;align-items:center;gap:12px;">
              ${renderAvatar(ctx.user.avatar, 42)}
              ${renderUserPhoto(42, ctx.user.photo)}
              <div>
                <strong style="font-size:13px;display:block;">Avatar & User Photo</strong>
                <span class="m-small">Consistent Identity Pair</span>
              </div>
            </div>
          </div>
        </div>
      </div>`
    },
    {
      id: 'cmp-library-2',
      title: 'Components · All 6 Card Types, Nav, Tabs, Overlays & States',
      wide: true,
      meta: 'Page 03 · Skill, Challenge, Daily Mission, Achievement, Reward & Profile Cards + Nav/Modal/Sheet/Tooltip/Toast/Celebration',
      html: `<div class="ds-board" data-theme="${ctx.theme}">
        <span class="m-label">COMPONENTS · CARDS, NAVIGATION, OVERLAYS & FEEDBACK (PART 2)</span>
        <div class="ds-grid-3" style="margin-top:14px;">
          <div style="display:flex;flex-direction:column;gap:10px;">
            <div class="m-card-hero">
              <span class="m-pill m-pill-lime">Daily Mission Card · 2m</span>
              <h3 class="m-h3" style="margin:8px 0 4px;color:#fff;">3-Skill Quick Mix</h3>
              <button class="m-btn m-btn-lime" style="min-height:38px;">Start Workout</button>
            </div>
            <div class="m-card" style="padding:12px;">
              <strong style="font-size:13px;">Skill Card · Pattern Recognition</strong>
              <div class="m-progress-track" style="margin-top:8px;"><div class="m-progress-fill" style="width:81%;background:#0E9B8A;"></div></div>
            </div>
            <div class="m-card" style="padding:12px;">
              <strong style="font-size:13px;">Challenge Card · Q 2 of 3</strong>
              <p class="m-small" style="margin-top:3px;">4, 9, 19, 39, [ ? ]</p>
            </div>
          </div>
          <div style="display:flex;flex-direction:column;gap:10px;">
            <div class="m-card" style="display:flex;align-items:center;gap:10px;padding:12px;">
              <span class="m-pill m-pill-lime">${renderIcon('star', 15)}</span>
              <div><strong style="font-size:13px;">Achievement Card</strong><div class="m-small">Pattern Explorer · Unlocked</div></div>
            </div>
            <div class="m-card-lime" style="padding:12px;display:flex;justify-content:space-between;align-items:center;">
              <div><strong style="font-size:13px;">Reward Card · +65 XP</strong><div style="font-size:11px;color:#283D04;">Celebration Banner</div></div>
              ${renderMascotSvg('celebrating', 42)}
            </div>
            <div class="m-card" style="display:flex;align-items:center;gap:10px;padding:12px;">
              ${renderAvatar(ctx.user.avatar, 38)}
              <div><strong style="font-size:13px;">Profile Card · Maya Lin</strong><div class="m-small">Level 7 · 6d Streak</div></div>
            </div>
            <div class="m-card" style="padding:0;overflow:hidden;">
              ${renderTopNav('Top Navigation', '22', '<span class="m-pill m-pill-violet">Tab</span>')}
              ${renderBottomNav('home')}
            </div>
          </div>
          <div style="display:flex;flex-direction:column;gap:10px;">
            <div class="m-card" style="padding:10px 12px;">
              <div style="display:flex;gap:6px;margin-bottom:8px;">
                <span class="m-pill m-pill-violet">Tabs: Week</span>
                <span class="m-pill m-pill-neutral">Month</span>
                <span class="m-pill m-pill-neutral">All</span>
              </div>
              <div style="padding:8px 10px;border-radius:10px;background:#171725;color:#fff;font-size:11px;">Tooltip: Untimed mode stays gentle.</div>
            </div>
            <div style="padding:10px 12px;border-radius:12px;background:var(--success-bg);color:var(--success);font-size:12px;font-weight:700;">Toast: Saved reminder preferences.</div>
            <div class="m-card" style="padding:12px;">
              <strong style="font-size:12px;">Notification · Modal · Bottom Sheet</strong>
              <p class="m-small" style="margin:4px 0 8px;">Your next 2-minute challenge is ready whenever you are.</p>
              <div style="display:flex;gap:6px;">
                <span class="m-pill m-pill-neutral">Loading</span>
                <span class="m-pill m-pill-coral">Error</span>
                <span class="m-pill m-pill-lime">Success</span>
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
      title: 'Variants · Interactive States & Light/Dark Theme Parity',
      wide: true,
      meta: 'Page 04 · Default, Hover, Pressed, Focus, Disabled, Selected, Error, Loading + Theme Parity',
      html: `<div class="ds-board" data-theme="${ctx.theme}">
        <span class="m-label">PAGE 04 · COMPONENT STATES MATRIX</span>
        <h2 class="m-h1" style="margin:6px 0 18px;">Interactive States & Theme Variants</h2>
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
        <div class="ds-grid-2" style="margin-top:16px;">
          <div class="m-card" style="background:#FAF9F5;color:#171725;border-color:#E4E1D6;">
            <span class="m-label" style="color:#52526B;">Light Mode Card Variant</span>
            <h3 style="margin:6px 0;">Warm Cream #FAF9F5 + Pure Surface</h3>
            <span style="font-size:12px;color:#52526B;">High contrast 16.5:1 primary ink</span>
          </div>
          <div class="m-card" style="background:#171725;color:#F7F6F2;border-color:#343452;">
            <span class="m-label" style="color:#B8B7CC;">Dark Mode Card Variant</span>
            <h3 style="margin:6px 0;">Deep Ink #171725 + Elevated #202033</h3>
            <span style="font-size:12px;color:#B8B7CC;">Tuned #8D75FF accent · zero neon glare</span>
          </div>
        </div>
      </div>`
    },
    {
      id: 'var-age-matrix',
      title: 'Variants · 7 Age-Adaptive Modes & Live Layout Comparison',
      wide: true,
      meta: 'Page 04 · Adapted Typography, Touch Targets, Audio Support, Pacing & Child Safety',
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
        <div class="ds-grid-3" style="margin-top:16px;">
          <div class="m-card" style="border:2px solid #FF806B;">
            <span class="m-pill m-pill-coral">Preschool (3–4) Adaptation</span>
            <h3 style="font-size:18px;margin:8px 0;">Tap the green circle!</h3>
            <button class="m-btn m-btn-lime" style="min-height:64px;font-size:17px;">${renderIcon('volume', 20)} Listen & Tap</button>
          </div>
          <div class="m-card" style="border:2px solid #7055E8;">
            <span class="m-pill m-pill-violet">Young Adult (18–35) Adaptation</span>
            <h3 style="font-size:16px;margin:8px 0;">Balanced 3-Skill Daily Mix</h3>
            <button class="m-btn m-btn-primary" style="min-height:48px;font-size:15px;">Start 2m Session</button>
          </div>
          <div class="m-card" style="border:2px solid #178A5B;">
            <span class="m-pill m-pill-lime">Comfort 60+ Adaptation</span>
            <h3 style="font-size:19px;margin:8px 0;">Unhurried Daily Practice</h3>
            <button class="m-btn m-btn-primary" style="min-height:60px;font-size:17px;">Begin Calm Session</button>
          </div>
        </div>
      </div>`
    }
  ];
}
