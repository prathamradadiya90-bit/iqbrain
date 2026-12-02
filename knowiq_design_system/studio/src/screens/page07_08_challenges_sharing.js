import { AGE_MODES, SHARE_TEMPLATES, SKILLS } from '../data/tokens.js';
import { phoneShell, renderIdentity, renderProgressRing, renderTopNav } from '../components/dsLibrary.js';
import { renderIcon, renderLogoSvg, renderMascotSvg } from '../components/svgBrand.js';

function renderSkillVisualWidget(ctx, activeSkill) {
  if (activeSkill.id === 'memory') {
    const picked = ctx.memoryTiles || [0, 4];
    return `<div class="m-card" style="padding:12px;">
      <span class="m-small" style="display:block;margin-bottom:8px;">Tap 3 firefly tiles in sequence (${picked.length}/3):</span>
      <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px;">
        ${Array.from({ length: 9 }, (_, i) => {
          const on = picked.includes(i);
          return `<button data-proto-memtile="${i}" style="height:44px;border-radius:10px;border:1.5px solid ${on ? 'var(--primary)' : 'var(--border-default)'};background:${on ? 'var(--primary)' : 'var(--bg-subtle)'};color:${on ? '#fff' : 'var(--text-muted)'};font-weight:800;cursor:pointer;">${on ? '✦' : i + 1}</button>`;
        }).join('')}
      </div>
    </div>`;
  }
  if (activeSkill.id === 'spatial') {
    return `<div class="m-card" style="display:flex;justify-content:space-around;align-items:center;padding:14px;">
      <div style="text-align:center;">
        <svg width="56" height="56" viewBox="0 0 56 56"><path d="M14 10H28V32H44V46H14Z" fill="#5B5CE6"/></svg>
        <div class="m-small">Target</div>
      </div>
      <span class="m-pill m-pill-violet">↻ 90° CW</span>
      <div style="text-align:center;">
        <svg width="56" height="56" viewBox="0 0 56 56"><path d="M10 14H46V28H24V44H10Z" fill="#C7F36B" stroke="#171725" stroke-width="2"/></svg>
        <div class="m-small">Match A</div>
      </div>
    </div>`;
  }
  if (activeSkill.id === 'pattern') {
    return `<div class="m-card" style="display:grid;grid-template-columns:1fr 1fr;gap:8px;padding:12px;">
      <div style="height:44px;border-radius:10px;background:#EFEAFF;display:flex;align-items:center;justify-content:center;"><span style="width:14px;height:14px;border-radius:99px;background:#7055E8;"></span></div>
      <div style="height:44px;border-radius:10px;background:#EFEAFF;display:flex;align-items:center;justify-content:center;gap:4px;"><span style="width:10px;height:10px;border-radius:99px;background:#7055E8;"></span><span style="width:10px;height:10px;border-radius:99px;background:#7055E8;"></span></div>
      <div style="height:44px;border-radius:10px;background:#D7F5E6;display:flex;align-items:center;justify-content:center;"><span style="width:14px;height:14px;background:#0E9B8A;"></span></div>
      <div style="height:44px;border-radius:10px;border:2px dashed var(--primary);display:flex;align-items:center;justify-content:center;font-weight:800;color:var(--primary);">?</div>
    </div>`;
  }
  if (activeSkill.id === 'auditory') {
    return `<div class="m-card" style="display:flex;align-items:center;justify-content:space-between;gap:10px;padding:12px;">
      <button class="m-pill m-pill-violet" style="border:none;cursor:pointer;" data-proto-audio-play="1">${renderIcon('volume', 15)} ${ctx.audioPlayed ? 'Replayed ✓' : 'Play 4-Tone'}</button>
      <div style="display:flex;align-items:center;gap:4px;height:36px;">
        ${[14, 30, 14, 30].map(h => `<span style="width:6px;height:${h}px;border-radius:99px;background:#0284C7;"></span>`).join('')}
      </div>
    </div>`;
  }
  return '';
}

export function getPage07Challenges(ctx) {
  const activeSkill = SKILLS.find(s => s.id === ctx.activeSkillId) || SKILLS[0];
  const screens = [];

  // 39 Workout Introduction
  screens.push({
    id: '39-workout-intro',
    screenNum: '39',
    title: '39 · Workout Introduction',
    meta: 'Challenges · 1–3 Min Session Overview',
    html: phoneShell(ctx, {
      id: '39',
      bodyHtml: `${renderTopNav('Daily Workout', '22')}
        <div style="text-align:center;margin:6px 0;">${renderMascotSvg('welcome', 96)}</div>
        <span class="m-pill m-pill-violet" style="align-self:center;">3 Activities · ~2 Minutes</span>
        <h1 class="m-display" style="text-align:center;">Balanced Brain Mix</h1>
        <p class="m-body" style="text-align:center;">No rush—take your time and look for the cleanest clue.</p>
        <div class="m-card" style="display:flex;flex-direction:column;gap:10px;">
          ${[SKILLS[0], SKILLS[2], SKILLS[3]].map((s, i) => `
            <button style="display:flex;align-items:center;gap:10px;border:none;background:none;padding:0;text-align:left;cursor:pointer;color:var(--text-primary);" data-proto-nav="40" data-proto-skill="${s.id}">
              <div style="width:32px;height:32px;border-radius:10px;background:${s.soft};display:flex;align-items:center;justify-content:center;">${renderIcon(s.icon, 16, s.color)}</div>
              <div><strong style="font-size:13px;">${i + 1}. ${s.name}</strong><div class="m-small">${s.mechanic}</div></div>
            </button>
          `).join('')}
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="40">Begin Challenge #1</button>`
    })
  });

  // 40 Active Challenge Screen (Multi-modal!)
  screens.push({
    id: '40-challenge-screen',
    screenNum: '40',
    title: `40 · Challenge Screen (${activeSkill.short})`,
    meta: 'Challenges · Multi-Modal Question Canvas & Supportive Controls',
    html: phoneShell(ctx, {
      id: '40',
      bodyHtml: `<div style="display:flex;align-items:center;justify-content:space-between;">
          <button class="m-icon-btn" data-proto-nav="48" aria-label="Pause">${renderIcon('close', 18)}</button>
          <span class="m-pill m-pill-violet">Question 2 of 3</span>
          <button class="m-icon-btn" data-proto-nav="44" aria-label="Hint">${renderIcon('help', 18)}</button>
        </div>
        <div class="m-progress-track"><div class="m-progress-fill" style="width:66%;background:${activeSkill.color};"></div></div>
        <div style="display:flex;align-items:center;justify-content:space-between;">
          <span class="m-pill" style="background:${activeSkill.soft};color:#171725;">${renderIcon(activeSkill.icon, 14, activeSkill.color)} ${activeSkill.name}</span>
          ${AGE_MODES[ctx.ageBand]?.timedAllowed ? '<span class="m-small">Gentle Pace · 0:24</span>' : '<span class="m-small">Untimed</span>'}
        </div>
        <h2 class="m-h3">${activeSkill.samplePrompt}</h2>
        ${renderSkillVisualWidget(ctx, activeSkill)}
        <div style="display:flex;flex-direction:column;gap:8px;margin-top:2px;">
          ${activeSkill.sampleOptions.map((opt, idx) => `
            <button class="m-option-card" data-proto-answer="${idx}" data-proto-nav="41">
              <span><strong>${String.fromCharCode(65 + idx)}.</strong> ${opt}</span>
              <span style="width:18px;height:18px;border-radius:99px;border:2px solid var(--border-strong);"></span>
            </button>
          `).join('')}
        </div>
        <button class="m-btn m-btn-tertiary" style="margin-top:auto;" data-proto-nav="44">Need a gentle hint?</button>`
    })
  });

  // 41 Answer Selected
  screens.push({
    id: '41-answer-selected',
    screenNum: '41',
    title: '41 · Answer Selected State',
    meta: 'Challenges · Pre-Check Confirmation',
    html: phoneShell(ctx, {
      id: '41',
      bodyHtml: `<div style="display:flex;align-items:center;justify-content:space-between;">
          <button class="m-icon-btn" data-proto-nav="48">${renderIcon('close', 18)}</button>
          <span class="m-pill m-pill-violet">Question 2 of 3</span>
          <button class="m-icon-btn" data-proto-nav="44">${renderIcon('help', 18)}</button>
        </div>
        <div class="m-progress-track"><div class="m-progress-fill" style="width:66%;"></div></div>
        <h2 class="m-h2">${activeSkill.samplePrompt}</h2>
        <div style="display:flex;flex-direction:column;gap:9px;">
          ${activeSkill.sampleOptions.map((opt, idx) => {
            const sel = idx === (ctx.selectedAnswerIdx ?? 0);
            return `<button class="m-option-card ${sel ? 'selected' : ''}" data-proto-answer="${idx}">
              <span><strong>${String.fromCharCode(65 + idx)}.</strong> ${opt}</span>
              <span style="width:18px;height:18px;border-radius:99px;border:2px solid ${sel ? 'var(--primary)' : 'var(--border-strong)'};background:${sel ? 'var(--primary)' : 'transparent'};"></span>
            </button>`;
          }).join('')}
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="${(ctx.selectedAnswerIdx ?? 0) === activeSkill.correctIdx ? '42' : '43'}">Check Answer</button>`
    })
  });

  // 42 Correct Answer
  screens.push({
    id: '42-correct-answer',
    screenNum: '42',
    title: '42 · Correct Answer Feedback',
    meta: 'Challenges · Supportive Positive Feedback',
    html: phoneShell(ctx, {
      id: '42',
      bodyHtml: `<div style="display:flex;align-items:center;justify-content:space-between;">
          <span class="m-pill m-pill-lime">${renderIcon('check', 14)} Nice thinking!</span>
          <span class="m-pill m-pill-violet">+20 XP</span>
        </div>
        <div class="m-card" style="border:2px solid var(--success);background:var(--success-bg);">
          <div style="display:flex;align-items:center;gap:12px;">
            ${renderMascotSvg('happy', 64)}
            <div>
              <strong style="font-size:16px;color:var(--success);">Exactly right!</strong>
              <p class="m-small" style="margin-top:4px;color:var(--text-primary);">${activeSkill.explanation}</p>
            </div>
          </div>
        </div>
        <div class="m-option-card correct">
          <span><strong>${String.fromCharCode(65 + activeSkill.correctIdx)}.</strong> ${activeSkill.sampleOptions[activeSkill.correctIdx]}</span>
          ${renderIcon('check', 18, 'var(--success)')}
        </div>
        <button class="m-btn m-btn-secondary" data-proto-nav="45">Read Full Breakdown</button>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="46">Next Question → Finish</button>`
    })
  });

  // 43 Incorrect Answer
  screens.push({
    id: '43-incorrect-answer',
    screenNum: '43',
    title: '43 · Incorrect Answer (Non-Shaming)',
    meta: 'Challenges · Encouraging Learning Moment + Coach Link',
    html: phoneShell(ctx, {
      id: '43',
      bodyHtml: `<div style="display:flex;align-items:center;justify-content:space-between;">
          <span class="m-pill m-pill-coral">Good try!</span>
          <span class="m-small">You’re learning something new</span>
        </div>
        <div class="m-card" style="border:1.5px solid var(--warning);background:var(--warning-bg);">
          <div style="display:flex;align-items:center;gap:12px;">
            ${renderMascotSvg('encouraging', 64)}
            <div>
              <strong style="font-size:15px;">Good try. Here’s another way to look at it.</strong>
              <p class="m-small" style="margin-top:4px;color:var(--text-primary);">${activeSkill.explanation}</p>
            </div>
          </div>
        </div>
        <div class="m-option-card incorrect"><span>Selected option</span>${renderIcon('close', 18, 'var(--error)')}</div>
        <div class="m-option-card correct"><span>Correct: ${activeSkill.sampleOptions[activeSkill.correctIdx]}</span>${renderIcon('check', 18, 'var(--success)')}</div>
        <button class="m-btn m-btn-secondary" data-proto-nav="93">${renderIcon('coach', 18)} Ask AI Brain Coach Why</button>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="46">Continue</button>`
    })
  });

  // 44 Hint
  screens.push({
    id: '44-hint',
    screenNum: '44',
    title: '44 · Supportive Hint Sheet',
    meta: 'Challenges · Guided Clue Without Giving Away Answer',
    html: phoneShell(ctx, {
      id: '44',
      bodyHtml: `${renderTopNav('Helpful Clue', '40')}
        <div class="m-card" style="display:flex;gap:12px;align-items:center;">
          ${renderMascotSvg('thinking', 64)}
          <div>
            <strong style="font-size:14px;">Quo’s Hint</strong>
            <p class="m-body" style="margin-top:4px;">Focus on the core rule in "${activeSkill.name}"—eliminate options that over-claim beyond what is shown.</p>
          </div>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="40">Back to Question</button>`
    })
  });

  // 45 Explanation
  screens.push({
    id: '45-explanation',
    screenNum: '45',
    title: '45 · Step-by-Step Explanation',
    meta: 'Challenges · Transparent Reasoning Walkthrough',
    html: phoneShell(ctx, {
      id: '45',
      bodyHtml: `${renderTopNav('Solution Breakdown', '42')}
        <div class="m-card">
          <span class="m-label">Step 1 · Identify Pattern / Premise</span>
          <p class="m-body" style="margin-top:4px;">${activeSkill.samplePrompt}</p>
          <span class="m-label" style="display:block;margin-top:10px;">Step 2 · Apply Rule</span>
          <p class="m-body" style="margin-top:4px;">${activeSkill.explanation}</p>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="46">Continue to Summary</button>`
    })
  });

  // 46 Workout Completion
  screens.push({
    id: '46-workout-complete',
    screenNum: '46',
    title: '46 · Workout Completion',
    meta: 'Challenges · Celebration, Accuracy & XP Summary',
    html: phoneShell(ctx, {
      id: '46',
      bodyHtml: `<div style="text-align:center;padding-top:8px;">
          ${renderMascotSvg('celebrating', 102)}
          <span class="m-pill m-pill-lime" style="margin-top:6px;">Daily Mission Complete!</span>
          <h1 class="m-display" style="margin-top:8px;">Great session, ${ctx.user.name.split(' ')[0]}</h1>
        </div>
        <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px;">
          <div class="m-card" style="text-align:center;padding:12px 6px;"><span class="m-small">Accuracy</span><div style="font-size:18px;font-weight:800;color:var(--success);">100%</div></div>
          <div class="m-card" style="text-align:center;padding:12px 6px;"><span class="m-small">Solved</span><div style="font-size:18px;font-weight:800;">3 / 3</div></div>
          <div class="m-card" style="text-align:center;padding:12px 6px;"><span class="m-small">Earned</span><div style="font-size:18px;font-weight:800;color:var(--primary);">+65 XP</div></div>
        </div>
        <div class="m-card" style="display:flex;justify-content:space-between;align-items:center;">
          <div><strong style="font-size:13px;">Personal Best Speed!</strong><div class="m-small">Calmly solved in 1m 48s</div></div>
          <button class="m-pill m-pill-violet" style="border:none;cursor:pointer;" data-proto-nav="47">View</button>
        </div>
        <div style="display:flex;flex-direction:column;gap:8px;margin-top:auto;">
          <button class="m-btn m-btn-primary" data-proto-nav="49">See Progress Update</button>
          <button class="m-btn m-btn-secondary" data-proto-nav="25">Back to Home</button>
        </div>`
    })
  });

  // 47 Personal Best & 48 Pause / Exit
  screens.push({
    id: '47-personal-best',
    screenNum: '47',
    title: '47 · Personal Best Milestone',
    meta: 'Challenges · Self-Compared Improvement',
    html: phoneShell(ctx, {
      id: '47',
      bodyHtml: `${renderTopNav('Personal Best', '46')}
        <div style="flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;gap:14px;">
          ${renderMascotSvg('surprised', 108)}
          <span class="m-pill m-pill-coral">New Personal Record</span>
          <h1 class="m-display">100% on Level 4 Logic</h1>
          <p class="m-body">Up from your 78% four-session average in Logical Reasoning.</p>
          <button class="m-btn m-btn-primary" data-proto-nav="68">Share Personal Best</button>
        </div>`
    })
  });

  screens.push({
    id: '48-pause-exit',
    screenNum: '48',
    title: '48 · Challenge Pause & Exit',
    meta: 'Challenges · Non-Punitive Save & Exit',
    html: phoneShell(ctx, {
      id: '48',
      bodyHtml: `${renderTopNav('Paused', '40')}
        <div style="flex:1;display:flex;flex-direction:column;justify-content:center;gap:14px;text-align:center;">
          ${renderMascotSvg('resting', 96)}
          <h2 class="m-h1">Take a breather anytime</h2>
          <p class="m-body">Your progress on Question 1 is safely saved. Resume whenever you’re ready.</p>
          <button class="m-btn m-btn-primary" data-proto-nav="40">Resume Challenge</button>
          <button class="m-btn m-btn-secondary" data-proto-nav="24">Save & Exit to Home</button>
        </div>`
    })
  });

  // Challenge Design Library Templates across all 10 fields
  screens.push({
    id: 'tpl-spatial-memory-audio',
    screenNum: 'TPL',
    title: 'Library · Interactive Mechanics Across All 10 Fields',
    wide: true,
    meta: 'Challenge Design Library · Tap, Sequence, Drag/Drop, Matrix, Memory, Rotation, Audio & Text',
    html: `<div class="ds-board" data-theme="${ctx.theme}">
      <span class="m-label">CHALLENGE DESIGN LIBRARY · DIVERSE INTERACTION MECHANICS</span>
      <h2 class="m-h1" style="margin:6px 0 16px;">One Template Language, Ten Tailored Interactions</h2>
      <div class="ds-grid-5">
        ${SKILLS.map(s => `
          <div class="m-card" style="padding:12px;">
            <span class="m-pill" style="background:${s.soft};color:#171725;font-size:10px;">${s.num} · ${s.short}</span>
            <strong style="font-size:12px;display:block;margin:8px 0 4px;">${s.mechanic}</strong>
            <span class="m-small">${s.recommended}</span>
          </div>
        `).join('')}
      </div>
    </div>`
  });

  return screens;
}

export function getPage08Sharing(ctx) {
  const screens = [];
  const childLocked = ['3-4', '5-7', '8-12'].includes(ctx.ageBand);
  const activeTpl = SHARE_TEMPLATES.find(t => t.id === (ctx.shareTemplateId || 'streak7')) || SHARE_TEMPLATES[2];
  const hideHandle = ctx.user.toggles?.hideHandleShare;

  // 67 Share Achievement Hub (All 10 Shareable Templates!)
  screens.push({
    id: '67-share-achievement',
    screenNum: '67',
    title: '67 · Share Achievement Hub (10 Templates)',
    meta: 'Sharing · All 10 Templates + Native Platforms + Child Privacy Lock',
    html: phoneShell(ctx, {
      id: '67',
      bodyHtml: `${renderTopNav('Share Milestone', '55')}
        ${childLocked ? `<div class="m-card" style="border:2px solid var(--warning);background:var(--warning-bg);">
          <strong>Child Privacy Active</strong>
          <p class="m-small" style="margin-top:4px;">Social sharing is turned off for ages under 13 unless a parent approves in Family Controls.</p>
        </div>` : ''}
        <span class="m-label">Select Achievement Template (10)</span>
        <div style="display:flex;gap:6px;flex-wrap:wrap;">
          ${SHARE_TEMPLATES.map(t => `<button class="m-pill ${activeTpl.id === t.id ? 'm-pill-violet' : 'm-pill-neutral'}" style="border:none;cursor:pointer;font-size:11px;" data-proto-share-tpl="${t.id}">${t.title}</button>`).join('')}
        </div>
        <span class="m-label">Independent Aspect Format</span>
        <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px;">
          <button class="m-option-card selected" style="justify-content:center;" data-proto-nav="69">9:16 Story</button>
          <button class="m-option-card" style="justify-content:center;" data-proto-nav="70">1:1 Square</button>
          <button class="m-option-card" style="justify-content:center;" data-proto-nav="71">4:5 Post</button>
        </div>
        <span class="m-label">Share To</span>
        <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px;">
          ${['WhatsApp', 'Instagram', 'LinkedIn', 'Facebook', 'X', 'Native'].map(p => `<button class="m-btn m-btn-secondary" style="font-size:12px;min-height:40px;" ${childLocked ? 'disabled' : ''} data-proto-nav="68">${p}</button>`).join('')}
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="68">Preview "${activeTpl.metric}" Card</button>`
    })
  });

  // 68 Share Preview
  screens.push({
    id: '68-share-preview',
    screenNum: '68',
    title: '68 · Share Card Preview',
    meta: 'Sharing · Privacy-Safe Verified Card Preview',
    html: phoneShell(ctx, {
      id: '68',
      bodyHtml: `${renderTopNav('Share Preview', '67')}
        <div style="background:linear-gradient(155deg,#7055E8 0%,#171725 100%);border-radius:22px;padding:20px;color:#fff;display:flex;flex-direction:column;gap:14px;">
          <div style="display:flex;justify-content:space-between;align-items:center;">
            <span style="font-weight:800;font-size:16px;">KnowIQ<span style="color:#C7F36B;">?</span></span>
            <span class="m-pill m-pill-lime">Nov 2026</span>
          </div>
          <div style="display:flex;align-items:center;gap:12px;">
            ${renderIdentity(ctx, 50)}
            <div><strong style="font-size:15px;">${ctx.user.name}</strong><div style="font-size:12px;opacity:0.8;">${hideHandle ? `Level ${ctx.user.level} Explorer` : ctx.user.handle}</div></div>
          </div>
          <div>
            <div style="font-size:26px;font-weight:800;color:#C7F36B;">${activeTpl.metric}</div>
            <div style="font-size:13px;opacity:0.9;">${activeTpl.title} · ${activeTpl.sub}</div>
          </div>
          <div style="font-size:11px;opacity:0.7;">Small challenges. Visible progress. · Sample Milestone</div>
        </div>
        <div class="m-card" style="display:flex;justify-content:space-between;align-items:center;">
          <span style="font-size:13px;font-weight:600;">Hide username handle</span>
          <button class="m-toggle ${hideHandle ? 'on' : ''}" data-proto-toggle="hideHandleShare"></button>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="101">Export & Share Now</button>`
    })
  });

  // 69, 70, 71 Independent Aspect Templates
  screens.push({
    id: '69-story-9-16',
    screenNum: '69',
    title: '69 · 9:16 Vertical Story Template',
    meta: 'Sharing · Independent Story Composition (1080×1920)',
    html: phoneShell(ctx, {
      id: '69',
      bodyHtml: `${renderTopNav('9:16 Story Format', '67')}
        <div style="aspect-ratio:9/14;background:linear-gradient(170deg,#171725 0%,#4835A8 100%);border-radius:22px;padding:22px;color:#fff;display:flex;flex-direction:column;justify-content:space-between;">
          <div style="display:flex;justify-content:space-between;align-items:center;">
            <strong style="font-size:17px;">KnowIQ<span style="color:#C7F36B;">?</span></strong>
            <span class="m-pill m-pill-lime">9:16 Story</span>
          </div>
          <div style="text-align:center;">
            <div style="display:inline-block;">${renderMascotSvg('celebrating', 96)}</div>
            <h2 style="margin:10px 0 4px;font-size:22px;font-weight:800;">${activeTpl.title}</h2>
            <p style="margin:0;font-size:13px;opacity:0.85;">${activeTpl.sub}</p>
          </div>
          <div style="display:flex;align-items:center;gap:10px;background:rgba(255,255,255,0.12);padding:10px 12px;border-radius:14px;">
            ${renderIdentity(ctx, 36)}
            <div><strong style="font-size:13px;">${ctx.user.name}</strong><div style="font-size:11px;opacity:0.8;">Small challenges. Visible progress.</div></div>
          </div>
        </div>`
    })
  });

  screens.push({
    id: '70-square-1-1',
    screenNum: '70',
    title: '70 · 1:1 Square Template',
    meta: 'Sharing · Independent Square Composition (1080×1080)',
    html: phoneShell(ctx, {
      id: '70',
      bodyHtml: `${renderTopNav('1:1 Square Format', '67')}
        <div style="aspect-ratio:1/1;background:#FAF9F5;border:2px solid #E4E1D6;border-radius:20px;padding:20px;color:#171725;display:flex;flex-direction:column;justify-content:space-between;">
          <div style="display:flex;justify-content:space-between;align-items:center;">
            ${renderLogoSvg('compact', 135)}
            <span class="m-pill m-pill-lime">1:1 Feed</span>
          </div>
          <div style="display:flex;align-items:center;gap:14px;">
            ${renderProgressRing(86, 72, '#7055E8')}
            <div>
              <strong style="font-size:18px;display:block;">${activeTpl.metric}</strong>
              <span style="font-size:12px;color:#52526B;">${activeTpl.title}</span>
            </div>
          </div>
          <div style="display:flex;justify-content:space-between;align-items:center;border-top:1px solid #E4E1D6;padding-top:10px;">
            <div style="display:flex;align-items:center;gap:8px;">${renderIdentity(ctx, 30)}<strong style="font-size:12px;">${ctx.user.name}</strong></div>
            <span style="font-size:11px;color:#74748C;">Sample Milestone</span>
          </div>
        </div>`
    })
  });

  screens.push({
    id: '71-portrait-4-5',
    screenNum: '71',
    title: '71 · 4:5 Portrait Feed Template',
    meta: 'Sharing · Independent Portrait Composition (1080×1350)',
    html: phoneShell(ctx, {
      id: '71',
      bodyHtml: `${renderTopNav('4:5 Portrait Format', '67')}
        <div style="aspect-ratio:4/5;background:#7055E8;border-radius:20px;padding:20px;color:#fff;display:flex;flex-direction:column;justify-content:space-between;">
          <span class="m-pill m-pill-lime" style="align-self:flex-start;">4:5 Portrait · ${activeTpl.metric}</span>
          <div>
            <h2 style="font-size:23px;font-weight:800;margin:0 0 6px;">${activeTpl.title}</h2>
            <p style="margin:0;font-size:13px;opacity:0.9;">${activeTpl.sub}</p>
          </div>
          <div style="display:flex;justify-content:space-between;align-items:center;">
            <div style="display:flex;align-items:center;gap:8px;">${renderIdentity(ctx, 38)}<strong style="font-size:13px;">${ctx.user.name}</strong></div>
            <strong style="font-size:14px;">KnowIQ<span style="color:#C7F36B;">?</span></strong>
          </div>
        </div>`
    })
  });

  screens.push({
    id: '72-weekly-report',
    screenNum: '72',
    title: '72 · Weekly Report Card',
    meta: 'Sharing · Weekly Personal Summary',
    html: phoneShell(ctx, {
      id: '72',
      bodyHtml: `${renderTopNav('Weekly Report', '49')}
        <div class="m-card-hero">
          <span class="m-pill m-pill-lime">Week of Nov 24–30</span>
          <h2 class="m-h1" style="color:#fff;margin:8px 0;">5 Active Days · 82% Accuracy</h2>
          <p style="margin:0;font-size:12px;opacity:0.9;">18 challenges solved across Logic, Patterns & Verbal.</p>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="68" data-proto-share-tpl="weekly">Share Weekly Report</button>`
    })
  });

  screens.push({
    id: '73-monthly-report',
    screenNum: '73',
    title: '73 · Monthly Report Card',
    meta: 'Sharing · Monthly Growth Recap',
    html: phoneShell(ctx, {
      id: '73',
      bodyHtml: `${renderTopNav('Monthly Report', '51')}
        <div class="m-card">
          <span class="m-label">November 2026 Summary (Sample)</span>
          <h2 class="m-h1" style="margin:6px 0;">22 Days Active · 74 Challenges</h2>
          <p class="m-body">Strongest growth in Pattern Recognition (+9% accuracy vs October).</p>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="68" data-proto-share-tpl="monthly">Share Monthly Report</button>`
    })
  });

  return screens;
}
