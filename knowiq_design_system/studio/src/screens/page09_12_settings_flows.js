import { PROTO_FLOWS } from '../data/tokens.js';
import { phoneShell, renderIdentity, renderTopNav } from '../components/dsLibrary.js';
import { renderIcon, renderMascotSvg } from '../components/svgBrand.js';

export function getPage09SettingsFamily(ctx) {
  const screens = [];

  // 74 Settings Overview
  screens.push({
    id: '74-settings-overview',
    screenNum: '74',
    title: '74 · Settings Overview',
    meta: 'Settings · Complete Architecture (A–K)',
    html: phoneShell(ctx, {
      id: '74',
      activeTab: 'profile',
      bodyHtml: `${renderTopNav('Settings', '61')}
        <div class="m-card" style="padding:6px 14px;">
          ${[
            ['Appearance & Theme', ctx.theme === 'dark' ? 'Dark Mode' : 'Light Mode', '75'],
            ['Language', 'English (UK/US)', '77'],
            ['Notifications & Reminders', 'Daily 08:30 AM', '78'],
            ['Accessibility', 'Text size, contrast, audio', '79'],
            ['Privacy Preferences', 'Local-first & child safe', '80'],
            ['Account Security', '2FA & sessions', '81'],
            ['Subscription & Plan', 'Free Plan · Compare', '89'],
            ['Family & Parental Controls', 'Manage child profiles', '84'],
            ['Help & Support', 'FAQ & contact', '82'],
            ['About KnowIQ?', 'v1.0 · Honest science note', '83']
          ].map(([t, s, nav], i) => `
            <button data-proto-nav="${nav}" style="width:100%;display:flex;justify-content:space-between;align-items:center;padding:10px 0;border:none;${i > 0 ? 'border-top:1px solid var(--border-default);' : ''}background:none;color:var(--text-primary);cursor:pointer;text-align:left;">
              <div><strong style="font-size:13px;">${t}</strong><div class="m-small">${s}</div></div>
              ${renderIcon('chevronRight', 16, 'var(--text-muted)')}
            </button>
          `).join('')}
        </div>`
    })
  });

  // 75 Appearance
  screens.push({
    id: '75-appearance',
    screenNum: '75',
    title: '75 · Appearance & Theme Switcher',
    meta: 'Settings · Light Warm Cream vs Dark Deep Ink',
    html: phoneShell(ctx, {
      id: '75',
      bodyHtml: `${renderTopNav('Appearance', '74')}
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;">
          <button class="m-option-card ${ctx.theme === 'light' ? 'selected' : ''}" style="flex-direction:column;align-items:flex-start;" data-proto-theme="light">
            ${renderIcon('sun', 20, '#B86B0A')}
            <strong>Light Mode</strong>
            <span class="m-small">Warm Cream #FAF9F5</span>
          </button>
          <button class="m-option-card ${ctx.theme === 'dark' ? 'selected' : ''}" style="flex-direction:column;align-items:flex-start;" data-proto-theme="dark" data-proto-nav="76">
            ${renderIcon('moon', 20, '#8D75FF')}
            <strong>Dark Mode</strong>
            <span class="m-small">Deep Ink #171725</span>
          </button>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="22">Return to Home</button>`
    })
  });

  // 76 Dark Mode Active
  screens.push({
    id: '76-dark-mode',
    screenNum: '76',
    title: '76 · Dark Mode Showcase',
    meta: 'Settings · Elevated #202033 Surfaces & Tuned Accents',
    html: phoneShell({ ...ctx, theme: 'dark' }, {
      id: '76',
      bodyHtml: `${renderTopNav('Dark Mode Active', '75')}
        <div class="m-card">
          <span class="m-pill m-pill-violet">Deep Ink #171725</span>
          <h2 class="m-h2" style="margin:8px 0 4px;">Low-Glare Night Surface</h2>
          <p class="m-body">Carefully elevated surfaces (#202033 / #2E2E48) avoid harsh pure white and excessive neon.</p>
        </div>
        <button class="m-btn m-btn-lime" style="margin-top:auto;" data-proto-nav="22">Apply & View Home</button>`
    })
  });

  // 77 Language
  screens.push({
    id: '77-language',
    screenNum: '77',
    title: '77 · Language Selection',
    meta: 'Settings · Multi-Language Support',
    html: phoneShell(ctx, {
      id: '77',
      bodyHtml: `${renderTopNav('Language', '74')}
        ${['English (International)', 'Español', 'Français', 'Deutsch', 'Português', '日本語'].map((l, i) => `
          <button class="m-option-card ${i === 0 ? 'selected' : ''}"><span>${l}</span>${i === 0 ? renderIcon('check', 16, 'var(--primary)') : ''}</button>
        `).join('')}`
    })
  });

  // 78 Notifications & Reminders
  const toggles = ctx.user.toggles || {};
  screens.push({
    id: '78-notifications',
    screenNum: '78',
    title: '78 · Notifications & Reminder Controls',
    meta: 'Notifications · Calm, Guilt-Free Scheduling',
    html: phoneShell(ctx, {
      id: '78',
      bodyHtml: `${renderTopNav('Notifications', '61')}
        <div class="m-card" style="display:flex;justify-content:space-between;align-items:center;">
          <div><strong>Daily Practice Reminder</strong><div class="m-small">Preferred time: 08:30 AM · Mon–Fri</div></div>
          <button class="m-toggle ${toggles.dailyReminder ? 'on' : ''}" data-proto-toggle="dailyReminder"></button>
        </div>
        <div class="m-card" style="display:flex;justify-content:space-between;align-items:center;">
          <div><strong>Quiet Hours</strong><div class="m-small">21:00 – 07:30 · Always silent</div></div>
          <button class="m-toggle ${toggles.quietHours ? 'on' : ''}" data-proto-toggle="quietHours"></button>
        </div>
        <div class="m-card-subtle" style="font-size:12px;">Sample message: "Your next 2-minute challenge is ready whenever you are." (Zero guilt-tripping.)</div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="61">Save Reminder Settings</button>`
    })
  });

  // 79 Accessibility
  screens.push({
    id: '79-accessibility',
    screenNum: '79',
    title: '79 · Accessibility Controls',
    meta: 'Accessibility · Text Size, Contrast, Reduced Motion & Untimed Mode',
    html: phoneShell(ctx, {
      id: '79',
      bodyHtml: `${renderTopNav('Accessibility', '74')}
        ${[
          ['High Contrast Borders', ctx.highContrast, 'highContrast'],
          ['Reduced Motion', ctx.reducedMotion, 'reducedMotion'],
          ['Audio Instructions', false, 'noop'],
          ['Large Touch Targets (60dp)', ctx.ageBand === '60+', 'noop'],
          ['Untimed Challenges Only', true, 'noop']
        ].map(([t, on, key]) => `
          <div class="m-card" style="display:flex;justify-content:space-between;align-items:center;">
            <strong style="font-size:13px;">${t}</strong>
            <button class="m-toggle ${on ? 'on' : ''}" data-proto-a11y="${key}"></button>
          </div>
        `).join('')}
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="74">Done</button>`
    })
  });

  // 80 Privacy, 81 Security, 82 Help, 83 About
  [
    ['80', 'Privacy & Data', 'Your data belongs to you. Child accounts stay private by default with zero third-party ad tracking.', 'Export My Data (JSON)'],
    ['81', 'Account Security', 'Password updated 14 days ago · Two-factor authentication enabled · 1 active mobile session.', 'Enable Passkey'],
    ['82', 'Help & Support', 'Browse guides on age modes, parental PIN math gates, and how adaptive pacing works.', 'Contact Support'],
    ['83', 'About KnowIQ?', 'Version 1.0 · KnowIQ? is a cognitive-practice habit app, not a clinical IQ test or medical diagnostic tool.', 'View Research Notes']
  ].forEach(([num, title, body, cta]) => {
    screens.push({
      id: `${num}-settings-sub`,
      screenNum: num,
      title: `${num} · ${title}`,
      meta: `Settings · ${title}`,
      html: phoneShell(ctx, {
        id: num,
        bodyHtml: `${renderTopNav(title, '74')}
          <div class="m-card"><p class="m-body">${body}</p></div>
          <button class="m-btn m-btn-secondary" style="margin-top:auto;" data-proto-nav="74">${cta}</button>`
      })
    });
  });

  // 84–88 Family & Parental Controls
  screens.push({
    id: '84-parent-dashboard',
    screenNum: '84',
    title: '84 · Parent Dashboard',
    meta: 'Family · Screen-Time-Conscious Parental Hub',
    html: phoneShell(ctx, {
      id: '84',
      bodyHtml: `${renderTopNav('Family Hub', '61')}
        <div class="m-card" style="display:flex;justify-content:space-between;align-items:center;">
          <div><strong>Parent Account · Maya Lin</strong><div class="m-small">Protected by Parent Math Gate</div></div>
          <span class="m-pill m-pill-violet">Verified</span>
        </div>
        <button class="m-card" style="text-align:left;display:flex;justify-content:space-between;align-items:center;cursor:pointer;" data-proto-nav="85">
          <div><strong style="font-size:15px;">Leo (Age 8 · Child Mode)</strong><div class="m-small">10 min/day cap · Sharing OFF · Untimed</div></div>
          ${renderIcon('chevronRight', 18)}
        </button>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;">
          <button class="m-btn m-btn-secondary" data-proto-nav="86">Parent Consent</button>
          <button class="m-btn m-btn-secondary" data-proto-nav="87">Family Settings</button>
        </div>`
    })
  });

  screens.push({
    id: '85-child-profile',
    screenNum: '85',
    title: '85 · Child Profile',
    meta: 'Family · Child Safeguards & Private-by-Default',
    html: phoneShell(ctx, {
      id: '85',
      bodyHtml: `${renderTopNav('Leo · Child Profile', '84')}
        <div class="m-card" style="display:flex;align-items:center;gap:12px;">
          ${renderIdentity(ctx, 50)}
          <div><strong>Leo Lin · Ages 8–12</strong><div class="m-small">No public profile · No messaging · No ads</div></div>
        </div>
        <button class="m-btn m-btn-primary" data-proto-nav="88">View Leo’s Progress Summary</button>
        <button class="m-btn m-btn-secondary" data-proto-nav="87">Adjust Safety Controls</button>`
    })
  });

  screens.push({
    id: '86-parent-consent',
    screenNum: '86',
    title: '86 · Parent Consent Gate',
    meta: 'Family · COPPA/GDPR-K Consent Verification',
    html: phoneShell(ctx, {
      id: '86',
      bodyHtml: `${renderTopNav('Parent Verification', '84')}
        <div class="m-card">
          <span class="m-label">Quick Grown-Up Check</span>
          <h2 class="m-h2" style="margin:6px 0;">What is 14 + 9?</h2>
          <input class="m-input" value="23" aria-label="Parent gate answer" />
          <p class="m-small" style="margin-top:8px;">Confirms an adult approves child profile & reminder preferences.</p>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="85">Verify & Approve</button>`
    })
  });

  screens.push({
    id: '87-family-settings',
    screenNum: '87',
    title: '87 · Family Safety Settings',
    meta: 'Family · Screen Time Cap & Social Lock',
    html: phoneShell(ctx, {
      id: '87',
      bodyHtml: `${renderTopNav('Family Settings', '85')}
        ${[
          ['Daily Screen-Time Cap (10 min)', 'familyCap'],
          ['Disable Public Social Sharing', 'familyNoShare'],
          ['Disable Open Messaging', 'familyNoMsg'],
          ['Audio Instructions Default', 'familyAudio']
        ].map(([t, key]) => `
          <div class="m-card" style="display:flex;justify-content:space-between;align-items:center;">
            <strong style="font-size:13px;">${t}</strong>
            <button class="m-toggle ${toggles[key] ? 'on' : ''}" data-proto-toggle="${key}"></button>
          </div>
        `).join('')}
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="88">View Child Summary</button>`
    })
  });

  screens.push({
    id: '88-child-summary',
    screenNum: '88',
    title: '88 · Child Progress Summary',
    meta: 'Family · Gentle Parent Overview',
    html: phoneShell(ctx, {
      id: '88',
      bodyHtml: `${renderTopNav('Leo’s Summary', '85')}
        <div class="m-card"><strong style="font-size:15px;">4 Days Practised This Week</strong><p class="m-small" style="margin-top:4px;">Favorite fields: Spatial Shapes & Pattern Matching. Average session: 2m 10s.</p></div>
        <button class="m-btn m-btn-secondary" data-proto-nav="84">Back to Family Hub</button>`
    })
  });

  return screens;
}

export function getPage10PremiumCoach(ctx) {
  const screens = [];

  // 89–92 Subscription & Premium
  screens.push({
    id: '89-free-vs-premium',
    screenNum: '89',
    title: '89 · Free vs Premium Comparison',
    meta: 'Premium · Transparent, Zero-Pressure Plan Table',
    html: phoneShell(ctx, {
      id: '89',
      bodyHtml: `${renderTopNav('Plans', '22')}
        <h1 class="m-h1">Transparent plans</h1>
        <p class="m-small">Start free forever. Upgrade only if you want unlimited field practice and family profiles.</p>
        <div class="m-card">
          <span class="m-pill m-pill-neutral">Free Plan · \$0</span>
          <ul style="margin:8px 0 0 16px;padding:0;font-size:12.5px;color:var(--text-secondary);">
            <li>Daily 3-skill mission every day</li>
            <li>Starting Snapshot & core progress</li>
            <li>Zero ads for under-13 profiles</li>
          </ul>
        </div>
        <div class="m-card" style="border:2px solid var(--primary);">
          <span class="m-pill m-pill-violet">KnowIQ? Plus · \$6.99/mo</span>
          <ul style="margin:8px 0 0 16px;padding:0;font-size:12.5px;color:var(--text-secondary);">
            <li>Unlimited access to all 10 skill banks</li>
            <li>Up to 4 family profiles & AI Brain Coach</li>
            <li>Cancel anytime in 1 tap · No fake countdowns</li>
          </ul>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="90">Review Plus Plan</button>`
    })
  });

  screens.push({
    id: '90-upgrade',
    screenNum: '90',
    title: '90 · Upgrade Checkout',
    meta: 'Premium · Clear Billing & Cancellation Terms',
    html: phoneShell(ctx, {
      id: '90',
      bodyHtml: `${renderTopNav('KnowIQ? Plus', '89')}
        <div class="m-card">
          <span class="m-label">Selected Plan</span>
          <h2 class="m-h2" style="margin:6px 0;">Annual Plus · \$49.99 / year</h2>
          <p class="m-small">Equivalent to \$4.16/month. Renews annually; cancel anytime in App Store / Play Store or Settings.</p>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="91">Confirm Subscription</button>`
    })
  });

  screens.push({
    id: '91-subscription-confirm',
    screenNum: '91',
    title: '91 · Subscription Confirmation',
    meta: 'Premium · Honest Welcome & Receipt',
    html: phoneShell(ctx, {
      id: '91',
      bodyHtml: `<div style="flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;gap:14px;">
          ${renderMascotSvg('celebrating', 100)}
          <span class="m-pill m-pill-lime">KnowIQ? Plus Active</span>
          <h1 class="m-display">Thank you, Maya!</h1>
          <p class="m-body">All 10 cognitive banks, family seats, and AI Brain Coach are now unlocked.</p>
          <button class="m-btn m-btn-primary" data-proto-nav="92">Manage Subscription</button>
          <button class="m-btn m-btn-secondary" data-proto-nav="22">Back to Home</button>
        </div>`
    })
  });

  screens.push({
    id: '92-manage-subscription',
    screenNum: '92',
    title: '92 · Manage Subscription',
    meta: 'Premium · 1-Tap Cancel & Billing Clarity',
    html: phoneShell(ctx, {
      id: '92',
      bodyHtml: `${renderTopNav('Manage Plan', '74')}
        <div class="m-card"><strong>KnowIQ? Plus · Annual</strong><div class="m-small">Next renewal: Dec 2, 2027 · \$49.99</div></div>
        <button class="m-btn m-btn-secondary">Switch to Monthly</button>
        <button class="m-btn m-btn-danger">Cancel Renewal</button>`
    })
  });

  // 93–96 AI Brain Coach
  screens.push({
    id: '93-coach-intro',
    screenNum: '93',
    title: '93 · AI Brain Coach Intro',
    meta: 'AI Coach · Non-Medical Learning Companion',
    html: phoneShell(ctx, {
      id: '93',
      bodyHtml: `${renderTopNav('AI Brain Coach', '43')}
        <div style="text-align:center;">${renderMascotSvg('explaining', 96)}</div>
        <h1 class="m-h1">Your thinking walkthrough guide</h1>
        <p class="m-body">Ask for simpler examples, step-by-step explanations, or fresh practice ideas.</p>
        <div class="m-card-subtle" style="font-size:11.5px;">Coach is an educational tutor—it does not diagnose ADHD, dementia, learning disabilities, or measure clinical IQ.</div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="94">Start Conversation</button>`
    })
  });

  screens.push({
    id: '94-coach-chat',
    screenNum: '94',
    title: '94 · Coach Conversation',
    meta: 'AI Coach · Interactive Q&A Dialogue',
    html: phoneShell(ctx, {
      id: '94',
      bodyHtml: `${renderTopNav('Brain Coach', '93')}
        <div class="m-card-subtle" style="align-self:flex-end;max-width:82%;background:var(--primary);color:#fff;">Why wasn’t "All doors are green" correct?</div>
        <div class="m-card" style="max-width:88%;">
          <strong>Quo Coach</strong>
          <p class="m-small" style="margin-top:4px;color:var(--text-primary);">Saying "every brass key opens a green door" tells us what brass keys unlock—other doors could still be blue or red!</p>
        </div>
        <div style="display:flex;gap:6px;flex-wrap:wrap;margin-top:auto;">
          <button class="m-pill m-pill-violet" style="border:none;cursor:pointer;" data-proto-nav="95">Show Simpler Example</button>
          <button class="m-pill m-pill-lime" style="border:none;cursor:pointer;" data-proto-nav="96">Practise Similar</button>
        </div>`
    })
  });

  screens.push({
    id: '95-coach-explanation',
    screenNum: '95',
    title: '95 · Coach Explanation Card',
    meta: 'AI Coach · Visual Analogy Breakdown',
    html: phoneShell(ctx, {
      id: '95',
      bodyHtml: `${renderTopNav('Simpler Example', '94')}
        <div class="m-card">
          <span class="m-pill m-pill-violet">Everyday Analogy</span>
          <p class="m-body" style="margin-top:8px;">"Every bus ticket lets you ride a blue bus" does not mean all buses in the city are blue—only that your ticket works on blue ones.</p>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="96">Try a Practice Item</button>`
    })
  });

  screens.push({
    id: '96-coach-practice',
    screenNum: '96',
    title: '96 · Coach Recommended Practice',
    meta: 'AI Coach · Targeted Next Step',
    html: phoneShell(ctx, {
      id: '96',
      bodyHtml: `${renderTopNav('Suggested Practice', '94')}
        <div class="m-card">
          <span class="m-label">Tailored Follow-Up</span>
          <h2 class="m-h2" style="margin:6px 0;">If-Then Warmup · 2 Items</h2>
          <p class="m-small">Gentle untimed logic items focused on rule direction.</p>
          <button class="m-btn m-btn-primary" style="margin-top:12px;" data-proto-nav="40">Launch 2-Item Set</button>
        </div>`
    })
  });

  return screens;
}

export function getPage11SystemStates(ctx) {
  const states = [
    ['97', 'Loading State', 'resting', 'Preparing fresh challenges…', 'Selecting unseen items from your 1,350+ question bank.', 'Cancel'],
    ['98', 'Empty State', 'welcome', 'No sessions logged yet', 'Complete one 2-minute workout to see your personal trend line here.', 'Start First Workout'],
    ['99', 'Error State', 'surprised', 'Something didn’t load', 'We couldn’t refresh your summary right now. Your saved progress is intact.', 'Try Again'],
    ['100', 'Offline State', 'resting', 'You’re offline', 'Today’s cached 3-skill workout is still available offline.', 'Play Offline Pack'],
    ['101', 'Success State', 'celebrating', 'Saved & Shared!', 'Your achievement card has been exported cleanly.', 'Done'],
    ['102', 'Confirmation Dialog', 'thinking', 'Delete local practice data?', 'This permanently removes local history on this device and cannot be undone.', 'Keep Data'],
    ['103', 'Permission Denied', 'encouraging', 'Microphone access off', 'Auditory challenges can run in visual-wave mode instead, or enable mic in Settings.', 'Use Visual Mode'],
    ['104', 'Session Interrupted', 'encouraging', 'Welcome back—paused safely', 'Your last challenge stayed saved on Question 2 of 3.', 'Resume Session']
  ];

  return states.map(([num, title, expr, h, p, cta]) => ({
    id: `${num}-state`,
    screenNum: num,
    title: `${num} · ${title}`,
    meta: `System States · ${title}`,
    html: phoneShell(ctx, {
      id: num,
      bodyHtml: `${renderTopNav(title, '22')}
        <div style="flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;gap:14px;">
          ${renderMascotSvg(expr, 92)}
          <h2 class="m-h1">${h}</h2>
          <p class="m-body">${p}</p>
          <button class="m-btn m-btn-primary" data-proto-nav="22">${cta}</button>
        </div>`
    })
  }));
}

export function getPage12PrototypeFlows(ctx) {
  return [
    {
      id: '12-sitemap',
      title: 'Application Sitemap (Modules A–P)',
      wide: true,
      meta: 'Page 12 · Complete Information Architecture & Module Map',
      html: `<div class="ds-board" data-theme="${ctx.theme}">
        <span class="m-label">PAGE 12 · INFORMATION ARCHITECTURE</span>
        <h2 class="m-h1" style="margin:6px 0 16px;">KnowIQ? Complete Application Sitemap</h2>
        <div class="ds-grid-4">
          ${[
            ['A · Onboarding', '04–15 · Age, Interests, Goal, Auth, Identity'],
            ['B · Initial Snapshot', '16–20 · Honest Check-in & Results'],
            ['C · Home Dashboard', '21–25 · 5 States & Daily Mission'],
            ['D · Daily Workout', '39–48 · 1–3 Min Guided Practice'],
            ['E · 10 Skill Fields', '26–38 · All 10 Cognitive Categories'],
            ['F · Challenge Library', '15 Formats · Tap, Drag, Matrix, Audio'],
            ['G · Results & Feedback', '42–47 · Non-Shaming Explanations'],
            ['H · Progress Analytics', '49–54 · Week/Month/3M/All + Radar'],
            ['I · Rewards & Badges', '55–60 · XP, Levels, Calm Streaks'],
            ['J · Profile & Identity', '61–66 · Cartoon Avatar & User Photo'],
            ['K · Social Sharing', '67–73 · 9:16, 1:1, 4:5 + Child Lock'],
            ['L · Notifications', '78 · Reminders & Quiet Hours'],
            ['M · Settings & A11y', '74–83 · Contrast, Scale, Motion'],
            ['N · Premium Plans', '89–92 · Transparent, No Dark Patterns'],
            ['O · Family & Parents', '84–88 · Math Gate & Child Controls'],
            ['P · AI Brain Coach', '93–96 · Non-Diagnostic Tutor']
          ].map(([m, d]) => `
            <div class="m-card" style="padding:12px;">
              <strong style="font-size:13px;color:var(--primary);">${m}</strong>
              <p class="m-small" style="margin-top:4px;">${d}</p>
            </div>
          `).join('')}
        </div>
      </div>`
    },
    {
      id: '12-flows-map',
      title: 'Connected Prototype Flows (A through J)',
      wide: true,
      meta: 'Page 12 · Click Any Flow to Launch Interactive Prototype Player',
      html: `<div class="ds-board" data-theme="${ctx.theme}">
        <span class="m-label">PROTOTYPE JOURNEYS · CLICK TO TEST LIVE</span>
        <h2 class="m-h1" style="margin:6px 0 16px;">All 10 Connected User Flows (A–J)</h2>
        <div class="ds-grid-2">
          ${PROTO_FLOWS.map(f => `
            <div class="m-card" style="display:flex;flex-direction:column;gap:8px;">
              <div style="display:flex;justify-content:space-between;align-items:center;">
                <span class="m-pill m-pill-violet">${f.code}</span>
                <button class="m-pill m-pill-lime" style="border:none;cursor:pointer;" data-launch-flow="${f.id}">▶ Run Flow</button>
              </div>
              <strong style="font-size:14px;">${f.title}</strong>
              <div style="display:flex;flex-wrap:wrap;gap:5px;align-items:center;">
                ${f.steps.map((s, idx) => `<span class="m-small" style="background:var(--bg-subtle);padding:3px 7px;border-radius:6px;">${s}</span>${idx < f.steps.length - 1 ? '<span class="m-small">→</span>' : ''}`).join('')}
              </div>
            </div>
          `).join('')}
        </div>
      </div>`
    }
  ];
}
