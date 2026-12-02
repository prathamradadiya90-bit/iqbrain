import { AGE_MODES } from '../data/tokens.js';
import { phoneShell, renderTopNav } from '../components/dsLibrary.js';
import { renderAvatar, renderIcon, renderLogoSvg, renderMascotSvg, renderUserPhoto } from '../components/svgBrand.js';

export function getPage05Onboarding(ctx) {
  const screens = [];
  const av = ctx.user.avatar;
  const toggles = ctx.user.toggles || {};
  const interests = ctx.user.interests || [];

  // 04 Splash
  screens.push({
    id: '04-splash',
    screenNum: '04',
    title: '04 · Splash Screen',
    meta: 'Onboarding · Brand First Impression',
    html: phoneShell(ctx, {
      id: '04',
      bgOverride: ctx.theme === 'dark' ? '#171725' : '#FAF9F5',
      bodyHtml: `<div style="flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;padding:24px 0;gap:20px;">
        ${renderMascotSvg('welcome', 132)}
        ${renderLogoSvg(ctx.theme === 'dark' ? 'primary-dark' : 'primary-light', 236)}
        <p class="m-body" style="max-width:250px;">Train your thinking. Track your personal growth in 2 minutes a day.</p>
        <div style="width:140px;margin-top:8px;" class="m-progress-track"><div class="m-progress-fill" style="width:65%;"></div></div>
        <button class="m-btn m-btn-primary" style="margin-top:16px;" data-proto-nav="05">Begin Journey</button>
      </div>`
    })
  });

  // 05 Welcome
  screens.push({
    id: '05-welcome',
    screenNum: '05',
    title: '05 · Welcome',
    meta: 'Onboarding · Core Value Proposition',
    html: phoneShell(ctx, {
      id: '05',
      bodyHtml: `<div style="flex:1;display:flex;flex-direction:column;justify-content:space-between;padding-top:12px;">
        <div>
          ${renderLogoSvg('compact', 175)}
          <div style="margin:24px auto;text-align:center;">${renderMascotSvg('happy', 120)}</div>
          <h1 class="m-display">Your mind has more to explore.</h1>
          <p class="m-body" style="margin-top:12px;">Enjoyable 1–3 minute challenges across 10 thinking skills—built for curiosity, honest progress, and every age.</p>
        </div>
        <div style="display:flex;flex-direction:column;gap:10px;padding-bottom:8px;">
          <button class="m-btn m-btn-primary" data-proto-nav="06">Get Started</button>
          <button class="m-btn m-btn-secondary" data-proto-nav="12">I Already Have an Account</button>
        </div>
      </div>`
    })
  });

  // 06 Product Introduction
  screens.push({
    id: '06-product-intro',
    screenNum: '06',
    title: '06 · Product Introduction',
    meta: 'Onboarding · 3 Core Pillars',
    html: phoneShell(ctx, {
      id: '06',
      bodyHtml: `${renderTopNav('How KnowIQ? Works', '05', '<span class="m-pill m-pill-violet">1 / 6</span>')}
        <h1 class="m-h1">Small challenges.<br/>Visible progress.</h1>
        <div style="display:flex;flex-direction:column;gap:12px;">
          ${[
            ['bolt', '#7055E8', '#EFEAFF', '1–3 Minute Daily Practice', 'Bite-sized sessions calibrated to feel rewarding, never overwhelming.'],
            ['skills', '#0E9B8A', '#DDF6F2', '10 Thinking Skill Fields', 'Explore logic, numbers, patterns, memory, spatial, verbal & more.'],
            ['progress', '#E05A47', '#FFEBE7', 'Honest Personal Growth', 'Track your own accuracy and consistency—no exaggerated IQ claims.']
          ].map(([ic, col, bg, t, d]) => `
            <div class="m-card" style="display:flex;gap:12px;align-items:flex-start;">
              <div style="width:42px;height:42px;border-radius:12px;background:${bg};display:flex;align-items:center;justify-content:center;flex-shrink:0;">${renderIcon(ic, 20, col)}</div>
              <div><strong style="font-size:14px;">${t}</strong><p class="m-small" style="margin-top:3px;">${d}</p></div>
            </div>
          `).join('')}
        </div>
        <div style="margin-top:auto;padding-top:10px;">
          <button class="m-btn m-btn-primary" data-proto-nav="07">Personalise My Experience</button>
        </div>`
    })
  });

  // 07 Age Selection
  screens.push({
    id: '07-age-selection',
    screenNum: '07',
    title: '07 · Age Selection',
    meta: 'Onboarding · 7 Age-Adaptive Bands + Parent Notice',
    html: phoneShell(ctx, {
      id: '07',
      bodyHtml: `${renderTopNav('Who is practising?', '06', '<span class="m-pill m-pill-violet">2 / 6</span>')}
        <p class="m-body">KnowIQ? adapts text size, timing, voice support, and privacy safeguards for every stage of life.</p>
        <div style="display:flex;flex-direction:column;gap:8px;">
          ${Object.values(AGE_MODES).map(m => `
            <button class="m-option-card ${ctx.ageBand === m.id ? 'selected' : ''}" data-proto-age="${m.id}">
              <div>
                <div style="font-weight:700;font-size:14px;">${m.label}</div>
                <div class="m-small">${m.copyStyle}</div>
              </div>
              <span class="m-pill ${m.parentManaged ? 'm-pill-coral' : 'm-pill-violet'}" style="font-size:10px;">${m.badge}</span>
            </button>
          `).join('')}
        </div>
        <button class="m-btn m-btn-primary" data-proto-nav="08">Continue</button>`
    })
  });

  // 08 Interests (Interactive Toggle)
  screens.push({
    id: '08-interests',
    screenNum: '08',
    title: '08 · Interest Selection',
    meta: 'Onboarding · Interactive Curiosity Cards',
    html: phoneShell(ctx, {
      id: '08',
      bodyHtml: `${renderTopNav('What sparks your curiosity?', '07', '<span class="m-pill m-pill-violet">3 / 6</span>')}
        <p class="m-body">Tap 2 or more areas to personalise your starting mix.</p>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;">
          ${[
            ['logic', '#7055E8', 'Logic Puzzles'],
            ['number', '#3B74E8', 'Mental Math'],
            ['memory', '#D97706', 'Memory Recall'],
            ['verbal', '#E05A47', 'Word Links'],
            ['spatial', '#5B5CE6', 'Visual Shapes'],
            ['auditory', '#0284C7', 'Sound Patterns']
          ].map(([id, col, lbl]) => {
            const sel = interests.includes(id);
            return `<button class="m-card" data-proto-interest="${id}" style="text-align:left;cursor:pointer;border:${sel ? '2px solid var(--primary)' : '1px solid var(--border-default)'};background:${sel ? 'var(--primary-soft)' : 'var(--bg-surface)'};">
              <div style="margin-bottom:8px;">${renderIcon(id, 22, col)}</div>
              <strong style="font-size:13px;display:block;color:var(--text-primary);">${lbl}</strong>
              <span class="m-small">${sel ? 'Selected ✓' : 'Tap to add'}</span>
            </button>`;
          }).join('')}
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="09">Continue (${interests.length} selected)</button>`
    })
  });

  // 09 Daily Goal
  screens.push({
    id: '09-daily-goal',
    screenNum: '09',
    title: '09 · Daily Goal',
    meta: 'Onboarding · Healthy 1–3 Minute Default',
    html: phoneShell(ctx, {
      id: '09',
      bodyHtml: `${renderTopNav('Set a gentle daily goal', '08', '<span class="m-pill m-pill-violet">4 / 6</span>')}
        <div style="text-align:center;">${renderMascotSvg('encouraging', 84)}</div>
        <h2 class="m-h2">Short, steady sessions build lasting habits.</h2>
        <div style="display:flex;flex-direction:column;gap:10px;">
          ${[
            [1, '1 min / day · Light Spark', '1 quick challenge · Great for busy mornings', false],
            [2, '2 min / day · Recommended', '3 balanced challenges · Ideal daily habit', true],
            [3, '3–5 min / day · Deep Focus', '5 varied challenges across skills', false]
          ].map(([mins, title, sub, rec]) => `
            <button class="m-option-card ${ctx.user.dailyGoalMins === mins ? 'selected' : ''}" data-proto-goal="${mins}">
              <div>
                <div style="font-weight:700;">${title}</div>
                <div class="m-small">${sub}</div>
              </div>
              ${rec ? '<span class="m-pill m-pill-lime">Default</span>' : ''}
            </button>
          `).join('')}
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="10">Lock In Goal</button>`
    })
  });

  // 10 Learning Preference (Interactive Toggles)
  screens.push({
    id: '10-learning-preference',
    screenNum: '10',
    title: '10 · Learning Preference',
    meta: 'Onboarding · Modality & Accessibility Preferences',
    html: phoneShell(ctx, {
      id: '10',
      bodyHtml: `${renderTopNav('How do you like to learn?', '09', '<span class="m-pill m-pill-violet">5 / 6</span>')}
        <p class="m-body">You can change your mix anytime in Profile → Preferences.</p>
        <div style="display:flex;flex-direction:column;gap:9px;">
          ${[
            ['Visual & Spatial Patterns', 'prefVisual'],
            ['Number-Based Challenges', 'prefNumber'],
            ['Word & Analogy Prompts', 'prefWord'],
            ['Memory Recall Games', 'prefMemory'],
            ['Mixed Balanced Rotation', 'prefMixed']
          ].map(([lbl, key]) => `
            <div class="m-card" style="display:flex;align-items:center;justify-content:space-between;padding:12px 14px;">
              <strong style="font-size:13px;">${lbl}</strong>
              <button class="m-toggle ${toggles[key] ? 'on' : ''}" data-proto-toggle="${key}" aria-label="${lbl}"></button>
            </div>
          `).join('')}
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="11">Continue</button>`
    })
  });

  // 11 Account Creation
  screens.push({
    id: '11-account-creation',
    screenNum: '11',
    title: '11 · Account Creation',
    meta: 'Onboarding · Email, Google, Apple, Guest + Age Consent',
    html: phoneShell(ctx, {
      id: '11',
      bodyHtml: `${renderTopNav('Save your progress', '10', '<span class="m-pill m-pill-violet">6 / 6</span>')}
        <h2 class="m-h1">Create your profile</h2>
        <div class="m-card-subtle" style="font-size:12px;display:flex;gap:8px;align-items:center;">
          ${renderIcon('shield', 18, 'var(--primary)')}
          <span>${AGE_MODES[ctx.ageBand]?.parentManaged ? 'Under-13 safeguard active: parent email consent required.' : 'Your practice history stays private to you.'}</span>
        </div>
        <input class="m-input" placeholder="First name or nickname" value="${ctx.user.name}" />
        <input class="m-input" placeholder="Email address" value="maya.lin@example.com" />
        <input class="m-input" type="password" placeholder="Create password (8+ chars)" value="••••••••••" />
        <button class="m-btn m-btn-primary" data-proto-nav="14">Create Account</button>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;">
          <button class="m-btn m-btn-secondary" data-proto-nav="14">Apple</button>
          <button class="m-btn m-btn-secondary" data-proto-nav="14">Google</button>
        </div>
        <button class="m-btn m-btn-tertiary" data-proto-nav="14">Explore as Guest first</button>`
    })
  });

  // 12 Login & 13 Password Recovery
  screens.push({
    id: '12-login',
    screenNum: '12',
    title: '12 · Sign In',
    meta: 'Onboarding · Returning Account Login',
    html: phoneShell(ctx, {
      id: '12',
      bodyHtml: `${renderTopNav('Welcome back', '05')}
        <div style="text-align:center;margin:8px 0;">${renderMascotSvg('welcome', 78)}</div>
        <h2 class="m-h1">Sign in to KnowIQ?</h2>
        <input class="m-input" placeholder="Email address" value="maya.lin@example.com" />
        <input class="m-input" type="password" placeholder="Password" value="••••••••••" />
        <button class="m-btn m-btn-tertiary" style="justify-content:flex-end;" data-proto-nav="13">Forgot password?</button>
        <button class="m-btn m-btn-primary" data-proto-nav="22">Sign In</button>
        <button class="m-btn m-btn-secondary" data-proto-nav="11">New here? Create Account</button>`
    })
  });

  screens.push({
    id: '13-password-recovery',
    screenNum: '13',
    title: '13 · Password Recovery',
    meta: 'Onboarding · Calm Reset Flow',
    html: phoneShell(ctx, {
      id: '13',
      bodyHtml: `${renderTopNav('Reset Password', '12')}
        <h2 class="m-h1">We’ll send a one-tap reset link</h2>
        <p class="m-body">Enter the email linked to your KnowIQ? account or parent profile.</p>
        <input class="m-input" placeholder="Email address" value="maya.lin@example.com" />
        <div class="m-card-subtle" style="font-size:12px;">Check your inbox (and spam folder). The link expires in 15 minutes for safety.</div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="12">Send Reset Link</button>`
    })
  });

  // 14 Avatar Creation (All 9 customizable traits)
  screens.push({
    id: '14-avatar-creation',
    screenNum: '14',
    title: '14 · Avatar Creation (Full Customiser)',
    meta: 'Onboarding · Face, Hair, Color, Eyes, Brows, Accessory, Outfit, BG & Expression',
    html: phoneShell(ctx, {
      id: '14',
      bodyHtml: `${renderTopNav('Your Identity', '11', '<button class="m-pill m-pill-violet" data-proto-nav="15">Use Photo</button>')}
        <div style="display:flex;flex-direction:column;align-items:center;gap:6px;">
          ${renderAvatar(av, 96)}
          <span class="m-small">Custom Avatar · Switch to Photo anytime</span>
        </div>
        <div class="m-card" style="display:flex;flex-direction:column;gap:8px;padding:12px;">
          <span class="m-label">Face · Hair · Eyes</span>
          <div style="display:flex;gap:5px;flex-wrap:wrap;">
            ${['oval', 'round', 'square'].map(f => `<button class="m-pill ${av.face === f ? 'm-pill-violet' : 'm-pill-neutral'}" data-proto-avatar="face:${f}">${f}</button>`).join('')}
            ${['wavy', 'curly', 'bun', 'fade'].map(h => `<button class="m-pill ${av.hairStyle === h ? 'm-pill-lime' : 'm-pill-neutral'}" data-proto-avatar="hairStyle:${h}">${h}</button>`).join('')}
          </div>
          <span class="m-label">Brows · Eyes · Expression</span>
          <div style="display:flex;gap:5px;flex-wrap:wrap;">
            ${['bright', 'relaxed', 'focused'].map(e => `<button class="m-pill ${av.eyes === e ? 'm-pill-violet' : 'm-pill-neutral'}" data-proto-avatar="eyes:${e}">${e}</button>`).join('')}
            ${['arched', 'straight'].map(b => `<button class="m-pill ${av.brows === b ? 'm-pill-neutral' : 'm-pill-neutral'}" style="${av.brows === b ? 'border:1.5px solid var(--primary);' : ''}" data-proto-avatar="brows:${b}">${b}</button>`).join('')}
            ${['smile', 'curious', 'proud'].map(ex => `<button class="m-pill ${av.expression === ex ? 'm-pill-coral' : 'm-pill-neutral'}" data-proto-avatar="expression:${ex}">${ex}</button>`).join('')}
          </div>
          <span class="m-label">Clothing · Accessory · Swatches</span>
          <div style="display:flex;gap:5px;flex-wrap:wrap;align-items:center;">
            ${['crewneck', 'collar', 'hoodie'].map(cl => `<button class="m-pill ${av.clothing === cl ? 'm-pill-violet' : 'm-pill-neutral'}" data-proto-avatar="clothing:${cl}">${cl}</button>`).join('')}
            ${['round-glasses', 'headband', 'none'].map(a => `<button class="m-pill ${av.accessory === a ? 'm-pill-lime' : 'm-pill-neutral'}" data-proto-avatar="accessory:${a}">${a}</button>`).join('')}
          </div>
          <div style="display:flex;gap:6px;align-items:center;">
            ${['#F3C6A5', '#D99B78', '#8D5524', '#FDE1CC'].map(sk => `<button style="width:22px;height:22px;border-radius:99px;background:${sk};border:2px solid ${av.skin === sk ? 'var(--primary)' : 'var(--border-default)'};cursor:pointer;" data-proto-avatar="skin:${sk}" aria-label="Skin ${sk}"></button>`).join('')}
            <span style="width:1px;height:16px;background:var(--border-default);"></span>
            ${['#2B2438', '#6B3E26', '#D4A017', '#7055E8'].map(hc => `<button style="width:22px;height:22px;border-radius:99px;background:${hc};border:2px solid ${av.hairColor === hc ? 'var(--secondary)' : 'var(--border-default)'};cursor:pointer;" data-proto-avatar="hairColor:${hc}" aria-label="Hair ${hc}"></button>`).join('')}
            <span style="width:1px;height:16px;background:var(--border-default);"></span>
            ${['#EFEAFF', '#D7F5E6', '#FFEBE7'].map(bg => `<button style="width:22px;height:22px;border-radius:99px;background:${bg};border:2px solid ${av.bgColor === bg ? 'var(--primary)' : 'var(--border-default)'};cursor:pointer;" data-proto-avatar="bgColor:${bg}" aria-label="BG ${bg}"></button>`).join('')}
          </div>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="16" data-proto-identity="avatar">Save Avatar & Continue</button>`
    })
  });

  // 15 Photo Selection
  screens.push({
    id: '15-photo-selection',
    screenNum: '15',
    title: '15 · Photo Profile Selection',
    meta: 'Onboarding · Camera/Gallery, Crop Zoom, Replace/Remove & Privacy',
    html: phoneShell(ctx, {
      id: '15',
      bodyHtml: `${renderTopNav('Profile Photo', '14', '<button class="m-pill m-pill-violet" data-proto-nav="14">Use Avatar</button>')}
        <div style="display:flex;flex-direction:column;align-items:center;gap:10px;">
          <div style="padding:8px;border:2px dashed var(--primary);border-radius:999px;">
            ${renderUserPhoto(112, ctx.user.photo)}
          </div>
          <div style="display:flex;align-items:center;gap:10px;">
            <button class="m-pill m-pill-neutral" data-proto-photo-zoom="-0.1">Zoom −</button>
            <span class="m-small">Crop ${Math.round((ctx.user.photo.zoom || 1) * 100)}%</span>
            <button class="m-pill m-pill-neutral" data-proto-photo-zoom="0.1">Zoom +</button>
          </div>
        </div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;">
          <button class="m-btn m-btn-secondary" data-proto-photo-bg="#EAE5FF">${renderIcon('camera', 17)} Camera</button>
          <button class="m-btn m-btn-secondary" data-proto-photo-bg="#D7F5E6">${renderIcon('image', 17)} Gallery</button>
        </div>
        <div class="m-card" style="display:flex;align-items:center;justify-content:space-between;">
          <div><strong style="font-size:13px;">Photo Visibility</strong><div class="m-small">${ctx.user.photo.privacy}</div></div>
          <button class="m-pill m-pill-lime" data-proto-photo-privacy="toggle">Switch</button>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="16" data-proto-identity="photo">Use This Photo</button>`
    })
  });

  // 16 Baseline Introduction
  screens.push({
    id: '16-baseline-intro',
    screenNum: '16',
    title: '16 · Starting Snapshot Intro',
    meta: 'Onboarding · Honest Non-Clinical Check-In',
    html: phoneShell(ctx, {
      id: '16',
      bodyHtml: `${renderTopNav('Starting Snapshot', '14')}
        <div style="text-align:center;">${renderMascotSvg('explaining', 96)}</div>
        <h1 class="m-h1">Let’s discover your thinking strengths.</h1>
        <p class="m-body">Try 5 short activities so KnowIQ? can tailor your starting difficulty.</p>
        <div class="m-card-subtle" style="font-size:12px;line-height:1.5;">
          <strong>Honest Note:</strong> This is a friendly initial practice snapshot—not a clinically validated IQ test or medical assessment.
        </div>
        <div class="m-card" style="display:flex;justify-content:space-between;">
          <div><span class="m-small">Activities</span><div style="font-weight:800;">5 short items</div></div>
          <div><span class="m-small">Duration</span><div style="font-weight:800;">~90 seconds</div></div>
          <div><span class="m-small">Pacing</span><div style="font-weight:800;">Untimed</div></div>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="17">Start Snapshot</button>`
    })
  });

  // 17 Baseline Question
  screens.push({
    id: '17-baseline-question',
    screenNum: '17',
    title: '17 · Baseline Visual Question',
    meta: 'Onboarding · Pattern Check-In Sample',
    html: phoneShell(ctx, {
      id: '17',
      bodyHtml: `<div style="display:flex;align-items:center;justify-content:space-between;">
          <span class="m-pill m-pill-violet">Snapshot · 2 of 5</span>
          <span class="m-small">Pattern Recognition</span>
        </div>
        <div class="m-progress-track"><div class="m-progress-fill" style="width:40%;"></div></div>
        <h2 class="m-h2">Which shape completes the sequence?</h2>
        <div class="m-card" style="display:flex;justify-content:space-around;align-items:center;padding:20px 10px;">
          <div style="width:42px;height:42px;border-radius:10px;background:#7055E8;"></div>
          <div style="width:42px;height:42px;border-radius:99px;background:#C7F36B;border:2px solid #171725;"></div>
          <div style="width:42px;height:42px;border-radius:10px;background:#7055E8;"></div>
          <div style="width:44px;height:44px;border-radius:12px;border:2px dashed var(--primary);display:flex;align-items:center;justify-content:center;font-weight:800;color:var(--primary);">?</div>
        </div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;">
          <button class="m-option-card selected" data-proto-nav="18"><span>Lime Circle</span><span style="width:20px;height:20px;border-radius:99px;background:#C7F36B;border:1.5px solid #171725;"></span></button>
          <button class="m-option-card" data-proto-nav="18"><span>Violet Square</span><span style="width:20px;height:20px;border-radius:5px;background:#7055E8;"></span></button>
          <button class="m-option-card" data-proto-nav="18"><span>Coral Triangle</span><span style="width:18px;height:18px;background:#FF806B;border-radius:3px;"></span></button>
          <button class="m-option-card" data-proto-nav="18"><span>Blue Diamond</span><span style="width:18px;height:18px;background:#4F7BE8;transform:rotate(45deg);"></span></button>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="18">Submit & See Results</button>`
    })
  });

  // 18 Baseline Results
  screens.push({
    id: '18-baseline-results',
    screenNum: '18',
    title: '18 · Baseline Results',
    meta: 'Onboarding · Practice Strengths & Honest Framing',
    html: phoneShell(ctx, {
      id: '18',
      bodyHtml: `<div style="display:flex;align-items:center;justify-content:space-between;">
          <span class="m-pill m-pill-lime">Snapshot Complete</span>
          <span class="m-small">Sample Data</span>
        </div>
        <h1 class="m-h1">Your Starting Snapshot</h1>
        <div class="m-card" style="display:flex;align-items:center;gap:14px;">
          <div style="font-size:22px;font-weight:800;color:var(--primary);background:var(--primary-soft);padding:14px;border-radius:16px;">4/5</div>
          <div>
            <strong style="font-size:15px;">Great opening check-in!</strong>
            <p class="m-small" style="margin-top:3px;">4 of 5 practice activities solved · Baseline calibrated.</p>
          </div>
        </div>
        <div class="m-card">
          <span class="m-label">Practice Strengths</span>
          <div style="display:flex;gap:8px;flex-wrap:wrap;margin-top:8px;">
            <span class="m-pill m-pill-violet">Pattern Recognition</span>
            <span class="m-pill m-pill-lime">Verbal Reasoning</span>
          </div>
          <span class="m-label" style="display:block;margin-top:12px;">Fun Areas to Explore Next</span>
          <div style="display:flex;gap:8px;flex-wrap:wrap;margin-top:8px;">
            <span class="m-pill m-pill-coral">Working Memory</span>
            <span class="m-pill m-pill-neutral">Auditory Processing</span>
          </div>
        </div>
        <p class="m-small">Note: Reflects today’s 5 practice items only—not a formal IQ score.</p>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="19">Continue</button>`
    })
  });

  // 19 Notification Permission
  screens.push({
    id: '19-notification-permission',
    screenNum: '19',
    title: '19 · Notification Permission',
    meta: 'Onboarding · Value-First, Non-Guilt Reminder Opt-In',
    html: phoneShell(ctx, {
      id: '19',
      bodyHtml: `<div style="flex:1;display:flex;flex-direction:column;justify-content:space-between;padding-top:16px;">
        <div style="text-align:center;">
          ${renderMascotSvg('welcome', 102)}
          <h1 class="m-h1" style="margin-top:14px;">A gentle nudge at your pace</h1>
          <p class="m-body" style="margin-top:8px;">Choose a calm daily reminder so a 2-minute session fits effortlessly into your routine.</p>
        </div>
        <div class="m-card">
          <div style="display:flex;justify-content:space-between;align-items:center;">
            <div><strong>Morning Spark</strong><div class="m-small">Daily at 08:30 AM · Quiet hours respected</div></div>
            <span class="m-pill m-pill-violet">Edit</span>
          </div>
        </div>
        <div style="display:flex;flex-direction:column;gap:8px;">
          <button class="m-btn m-btn-primary" data-proto-nav="19b">Enable Gentle Reminders</button>
          <button class="m-btn m-btn-tertiary" data-proto-nav="19b">Not Now — I’ll Practice on My Own</button>
        </div>
      </div>`
    })
  });

  // 19b Personal Dashboard Introduction (Section 08 Screen 14)
  screens.push({
    id: '19b-dashboard-intro',
    screenNum: '19b',
    title: '19b · Personal Dashboard Intro',
    meta: 'Onboarding · Guided Tour of Home, 10 Skills & Honest Progress',
    html: phoneShell(ctx, {
      id: '19b',
      bodyHtml: `${renderTopNav('Your Studio Tour', '19')}
        <div style="text-align:center;">${renderMascotSvg('explaining', 92)}</div>
        <h1 class="m-h1">Here’s your daily home</h1>
        <div class="m-card" style="display:flex;flex-direction:column;gap:10px;">
          <div><strong>1. Daily Mission Card</strong><div class="m-small">One clear primary CTA—your 2-minute mix.</div></div>
          <div><strong>2. Ten Cognitive Fields</strong><div class="m-small">Explore any field freely in the Skills tab.</div></div>
          <div><strong>3. Honest Progress Tab</strong><div class="m-small">Compare accuracy only with your own past.</div></div>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="20">Finish Setup</button>`
    })
  });

  // 20 Onboarding Completion
  screens.push({
    id: '20-onboarding-complete',
    screenNum: '20',
    title: '20 · Onboarding Completion',
    meta: 'Onboarding · Warm Celebration & First Daily Workout Launch',
    html: phoneShell(ctx, {
      id: '20',
      bodyHtml: `<div style="flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;gap:16px;">
        ${renderMascotSvg('celebrating', 118)}
        <span class="m-pill m-pill-lime">All Set · +50 Welcome XP</span>
        <h1 class="m-display">Your brain studio is ready, ${ctx.user.name.split(' ')[0]}.</h1>
        <p class="m-body">Your first 2-minute Daily Mission is queued up with Logic, Patterns, and Memory.</p>
        <div style="width:100%;margin-top:12px;display:flex;flex-direction:column;gap:8px;">
          <button class="m-btn m-btn-primary" data-proto-nav="22">Go to Home Dashboard</button>
          <button class="m-btn m-btn-lime" data-proto-nav="39">Start First Workout Now</button>
        </div>
      </div>`
    })
  });

  return screens;
}
