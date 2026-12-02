import { SKILLS } from '../data/tokens.js';
import {
  phoneShell,
  renderAgeHintBanner,
  renderIdentity,
  renderProgressRing,
  renderSkillChip,
  renderSkillRadarSvg,
  renderSparkBars,
  renderTopNav
} from '../components/dsLibrary.js';
import { renderAvatar, renderIcon, renderMascotSvg, renderUserPhoto } from '../components/svgBrand.js';

export function getPage06MainApp(ctx) {
  const screens = [];
  const av = ctx.user.avatar;
  const toggles = ctx.user.toggles || {};

  // 21 New-User Dashboard
  screens.push({
    id: '21-home-new',
    screenNum: '21',
    title: '21 · Home — New User State',
    meta: 'Main App · First-Visit Guided Welcome',
    html: phoneShell(ctx, {
      id: '21',
      activeTab: 'home',
      bodyHtml: `<div style="display:flex;align-items:center;justify-content:space-between;">
          <div style="display:flex;align-items:center;gap:10px;">
            ${renderIdentity(ctx, 42)}
            <div><span class="m-small">Welcome, ${ctx.user.name.split(' ')[0]}</span><div class="m-h3">Ready for Day 1?</div></div>
          </div>
          <button class="m-icon-btn" data-proto-nav="78">${renderIcon('bell', 18)}</button>
        </div>
        ${renderAgeHintBanner(ctx)}
        <div class="m-card-hero">
          <div style="display:flex;justify-content:space-between;align-items:center;">
            <span class="m-pill m-pill-lime">First Daily Mission · 2 min</span>
            ${renderMascotSvg('welcome', 52)}
          </div>
          <h2 class="m-h1" style="color:#fff;margin:8px 0 4px;">Start your first 3 challenges</h2>
          <p style="margin:0 0 14px;font-size:13px;opacity:0.9;">Calibrated from your Starting Snapshot.</p>
          <button class="m-btn m-btn-lime" data-proto-nav="39">Start Workout</button>
        </div>
        <div class="m-card">
          <span class="m-label">Explore 10 Cognitive Fields</span>
          <div style="display:flex;flex-wrap:wrap;gap:6px;margin-top:10px;">
            ${SKILLS.slice(0, 6).map(s => renderSkillChip(s)).join('')}
          </div>
          <button class="m-btn m-btn-tertiary" style="margin-top:6px;" data-proto-nav="26">Browse All 10 Skills →</button>
        </div>`
    })
  });

  // 22 Returning-User Dashboard (Primary Home)
  screens.push({
    id: '22-home-returning',
    screenNum: '22',
    title: '22 · Home — Returning User Dashboard',
    meta: 'Main App · Primary 2-Second Hierarchy Hub',
    html: phoneShell(ctx, {
      id: '22',
      activeTab: 'home',
      bodyHtml: `<div style="display:flex;align-items:center;justify-content:space-between;">
          <div style="display:flex;align-items:center;gap:10px;">
            <button style="border:none;background:none;padding:0;cursor:pointer;" data-proto-nav="61">${renderIdentity(ctx, 42)}</button>
            <div>
              <span class="m-small">Good morning · Level ${ctx.user.level}</span>
              <div class="m-h3">Hi ${ctx.user.name.split(' ')[0]}</div>
            </div>
          </div>
          <div style="display:flex;align-items:center;gap:6px;">
            <span class="m-pill m-pill-coral">${renderIcon('flame', 14)} ${ctx.user.streak}d</span>
            <button class="m-icon-btn" data-proto-nav="78">${renderIcon('bell', 18)}</button>
          </div>
        </div>
        ${renderAgeHintBanner(ctx)}
        <div class="m-card-hero">
          <div style="display:flex;justify-content:space-between;align-items:flex-start;">
            <div>
              <span class="m-pill m-pill-lime">Daily Mission · ~2 min</span>
              <h2 class="m-h1" style="color:#fff;margin:10px 0 4px;">Today’s 3-Skill Mix</h2>
              <p style="margin:0;font-size:12px;opacity:0.9;">Logic · Patterns · Working Memory</p>
            </div>
            ${renderProgressRing(33, 56, '#C7F36B', '1/3')}
          </div>
          <button class="m-btn m-btn-lime" style="margin-top:14px;" data-proto-nav="39">Start Daily Workout</button>
        </div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;">
          <button class="m-card" style="text-align:left;cursor:pointer;" data-proto-nav="55">
            <span class="m-small">Experience</span>
            <div style="font-size:20px;font-weight:800;color:var(--primary);">${ctx.user.xp} XP</div>
            <span class="m-small">260 XP to Level 8</span>
          </button>
          <button class="m-card" style="text-align:left;cursor:pointer;" data-proto-nav="49">
            <span class="m-small">Weekly Goal</span>
            <div style="font-size:20px;font-weight:800;">5 / 7 days</div>
            <span class="m-small">82% avg accuracy</span>
          </button>
        </div>
        <div class="m-card">
          <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:10px;">
            <strong style="font-size:14px;">Recommended Practice</strong>
            <button class="m-pill m-pill-violet" style="border:none;cursor:pointer;" data-proto-nav="26">All 10</button>
          </div>
          ${SKILLS.slice(0, 3).map(s => `
            <button data-proto-nav="${27 + SKILLS.indexOf(s)}" style="width:100%;display:flex;align-items:center;justify-content:space-between;padding:8px 0;border:none;border-top:1px solid var(--border-default);background:none;color:var(--text-primary);cursor:pointer;text-align:left;">
              <div style="display:flex;align-items:center;gap:10px;">
                <div style="width:34px;height:34px;border-radius:10px;background:${s.soft};display:flex;align-items:center;justify-content:center;">${renderIcon(s.icon, 17, s.color)}</div>
                <div><strong style="font-size:13px;">${s.name}</strong><div class="m-small">${s.level}</div></div>
              </div>
              <span class="m-pill m-pill-neutral">${s.progress}%</span>
            </button>
          `).join('')}
        </div>`
    })
  });

  // 23 Daily Mission Detail
  screens.push({
    id: '23-daily-mission',
    screenNum: '23',
    title: '23 · Daily Mission Breakdown',
    meta: 'Main App · Today’s Curated Set',
    html: phoneShell(ctx, {
      id: '23',
      activeTab: 'home',
      bodyHtml: `${renderTopNav('Daily Mission', '22')}
        <div class="m-card">
          <span class="m-pill m-pill-violet">3 Activities · ~2 min</span>
          <h2 class="m-h2" style="margin:8px 0 4px;">Balanced Brain Warmup</h2>
          <p class="m-small">Adaptive difficulty keeps you in a rewarding ~75–85% practice zone.</p>
        </div>
        ${[SKILLS[0], SKILLS[2], SKILLS[3]].map((s, idx) => `
          <div class="m-card" style="display:flex;align-items:center;justify-content:space-between;">
            <div style="display:flex;align-items:center;gap:10px;">
              <div style="width:38px;height:38px;border-radius:11px;background:${s.soft};display:flex;align-items:center;justify-content:center;">${renderIcon(s.icon, 19, s.color)}</div>
              <div><strong style="font-size:13px;">Step ${idx + 1}: ${s.name}</strong><div class="m-small">${s.recommended}</div></div>
            </div>
            <span class="m-pill ${idx === 0 ? 'm-pill-lime' : 'm-pill-neutral'}">${idx === 0 ? 'Done' : 'Queued'}</span>
          </div>
        `).join('')}
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="39">Resume Mission</button>`
    })
  });

  // 24 Incomplete Workout State
  screens.push({
    id: '24-home-incomplete',
    screenNum: '24',
    title: '24 · Home — Unfinished Workout',
    meta: 'Main App · Gentle Resume Prompt',
    html: phoneShell(ctx, {
      id: '24',
      activeTab: 'home',
      bodyHtml: `<div style="display:flex;align-items:center;justify-content:space-between;">
          <div style="display:flex;align-items:center;gap:10px;">${renderIdentity(ctx, 40)}<div class="m-h3">Pick up where you left off</div></div>
          <span class="m-pill m-pill-coral">2/3 Left</span>
        </div>
        <div class="m-card" style="border:2px solid var(--primary);">
          <div style="display:flex;justify-content:space-between;align-items:center;">
            <span class="m-pill m-pill-violet">In Progress · 1 of 3 Done</span>
            ${renderMascotSvg('encouraging', 52)}
          </div>
          <h2 class="m-h2" style="margin:10px 0 4px;">Pattern & Memory Set</h2>
          <div class="m-progress-track" style="margin:8px 0;"><div class="m-progress-fill" style="width:35%;"></div></div>
          <p class="m-small">About 1 minute remaining—no progress was lost.</p>
          <button class="m-btn m-btn-primary" style="margin-top:12px;" data-proto-nav="40">Resume Challenge #2</button>
        </div>`
    })
  });

  // 25 Completed Daily Goal State
  screens.push({
    id: '25-home-completed',
    screenNum: '25',
    title: '25 · Home — Daily Goal Complete',
    meta: 'Main App · Calm Rest & Optional Bonus',
    html: phoneShell(ctx, {
      id: '25',
      activeTab: 'home',
      bodyHtml: `<div style="display:flex;align-items:center;justify-content:space-between;">
          <div style="display:flex;align-items:center;gap:10px;">${renderIdentity(ctx, 40)}<div class="m-h3">Today’s goal complete</div></div>
          <span class="m-pill m-pill-lime">${renderIcon('check', 14)} Done</span>
        </div>
        <div class="m-card-lime" style="display:flex;align-items:center;justify-content:space-between;gap:12px;">
          <div>
            <strong style="font-size:16px;">Nice consistency!</strong>
            <p style="margin:4px 0 0;font-size:12px;color:#283D04;">You finished your 2-minute goal. Rest now or try one bonus field.</p>
          </div>
          ${renderMascotSvg('happy', 64)}
        </div>
        <div class="m-card">
          <span class="m-label">This Week’s Rhythm</span>
          <div style="margin-top:10px;">${renderSparkBars([55, 80, 70, 90, 85, 100, 95], 5, 64)}</div>
        </div>
        <button class="m-btn m-btn-secondary" data-proto-nav="67">Share Today’s Milestone</button>`
    })
  });

  // 25b Home — No Recent Activity State (Section 09 #5)
  screens.push({
    id: '25b-home-returning-idle',
    screenNum: '25b',
    title: '25b · Home — No Recent Activity',
    meta: 'Main App · Zero-Guilt Welcome Back After a Break',
    html: phoneShell(ctx, {
      id: '25b',
      activeTab: 'home',
      bodyHtml: `<div style="display:flex;align-items:center;justify-content:space-between;">
          <div style="display:flex;align-items:center;gap:10px;">${renderIdentity(ctx, 40)}<div class="m-h3">Welcome back, ${ctx.user.name.split(' ')[0]}</div></div>
          <span class="m-pill m-pill-neutral">Fresh Start</span>
        </div>
        <div class="m-card" style="display:flex;align-items:center;gap:12px;">
          ${renderMascotSvg('welcome', 64)}
          <div>
            <strong style="font-size:15px;">Ready whenever you are</strong>
            <p class="m-small" style="margin-top:4px;">Your past progress is safe. Start with a light 60-second warmup—zero penalties.</p>
          </div>
        </div>
        <button class="m-btn m-btn-primary" data-proto-nav="39">Try a 1-Minute Warmup</button>
        <button class="m-btn m-btn-secondary" data-proto-nav="26">Explore Skills Instead</button>`
    })
  });

  // 26 Skills Overview
  screens.push({
    id: '26-skills-overview',
    screenNum: '26',
    title: '26 · Skills Overview (All 10 Fields)',
    meta: 'Skills · Unified 10-Field Practice Library',
    html: phoneShell(ctx, {
      id: '26',
      activeTab: 'skills',
      bodyHtml: `<div style="display:flex;align-items:center;justify-content:space-between;">
          <h1 class="m-h1">10 Thinking Skills</h1>
          <span class="m-pill m-pill-violet">1,350+ Items</span>
        </div>
        <p class="m-small">Ten distinct cognitive practice fields—designed for variety, not independent clinical subscales.</p>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;">
          ${SKILLS.map((s, idx) => `
            <button class="m-card" style="text-align:left;padding:12px;cursor:pointer;" data-proto-nav="${27 + idx}" data-proto-skill="${s.id}">
              <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;">
                <div style="width:32px;height:32px;border-radius:10px;background:${s.soft};display:flex;align-items:center;justify-content:center;">${renderIcon(s.icon, 16, s.color)}</div>
                <span style="font-size:11px;font-weight:800;color:${s.color};">${s.progress}%</span>
              </div>
              <strong style="font-size:12.5px;display:block;">${s.short}</strong>
              <div class="m-progress-track" style="height:5px;margin-top:6px;"><div class="m-progress-fill" style="width:${s.progress}%;background:${s.color};"></div></div>
            </button>
          `).join('')}
        </div>`
    })
  });

  // 27–36 Individual 10 Skill Screens
  SKILLS.forEach((s, idx) => {
    const sNum = String(27 + idx);
    screens.push({
      id: `${sNum}-skill-${s.id}`,
      screenNum: sNum,
      title: `${sNum} · ${s.name}`,
      meta: `Skills · Field ${s.num} · ${s.mechanic}`,
      html: phoneShell(ctx, {
        id: sNum,
        activeTab: 'skills',
        bodyHtml: `${renderTopNav(s.name, '26', `<button class="m-pill m-pill-neutral" data-proto-nav="36b" data-proto-skill="${s.id}">Guide</button>`)}
          <div class="m-card" style="background:${s.soft};color:#171725;border:none;">
            <div style="display:flex;align-items:center;gap:12px;">
              <div style="width:48px;height:48px;border-radius:14px;background:#FFFFFF;display:flex;align-items:center;justify-content:center;">${renderIcon(s.icon, 24, s.color)}</div>
              <div>
                <span style="font-size:11px;font-weight:800;color:${s.color};">${s.level}</span>
                <h2 class="m-h2" style="color:#171725;">${s.name}</h2>
              </div>
            </div>
            <p style="margin:10px 0 0;font-size:13px;color:#303048;">${s.desc}</p>
          </div>
          <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px;">
            <div class="m-card" style="padding:10px;text-align:center;"><span class="m-small">Accuracy</span><div style="font-weight:800;">${s.accuracy}</div></div>
            <div class="m-card" style="padding:10px;text-align:center;"><span class="m-small">Solved</span><div style="font-weight:800;">${s.completed}</div></div>
            <div class="m-card" style="padding:10px;text-align:center;"><span class="m-small">Bank</span><div style="font-weight:800;">135+</div></div>
          </div>
          <div class="m-card">
            <span class="m-label">Recommended Next Challenge</span>
            <strong style="font-size:14px;display:block;margin:6px 0 4px;">${s.recommended}</strong>
            <span class="m-small">Mechanic: ${s.mechanic}</span>
            <button class="m-btn m-btn-primary" style="margin-top:12px;background:${s.color};" data-proto-nav="40" data-proto-skill="${s.id}">Practise ${s.short} Now</button>
          </div>
          <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;">
            <button class="m-btn m-btn-secondary" data-proto-nav="36c" data-proto-skill="${s.id}">Pick Challenge</button>
            <button class="m-btn m-btn-secondary" data-proto-nav="37">Skill History</button>
          </div>`
      })
    });
  });

  // 36b Skill Introduction & 36c Challenge Selection (Section 10 C & D)
  const sk = SKILLS.find(s => s.id === ctx.activeSkillId) || SKILLS[0];
  screens.push({
    id: '36b-skill-intro',
    screenNum: '36b',
    title: `36b · Skill Intro (${sk.short})`,
    meta: 'Skills · Clear Non-Technical Concept Guide',
    html: phoneShell(ctx, {
      id: '36b',
      activeTab: 'skills',
      bodyHtml: `${renderTopNav(`About ${sk.short}`, '27')}
        <div style="text-align:center;">${renderMascotSvg('explaining', 88)}</div>
        <h1 class="m-h1">${sk.name}</h1>
        <p class="m-body">${sk.desc}</p>
        <div class="m-card-subtle" style="font-size:12px;">135+ reviewed base challenges with adaptive difficulty and 21-day repeat prevention.</div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="36c">Choose Challenge Set</button>`
    })
  });

  screens.push({
    id: '36c-skill-challenges',
    screenNum: '36c',
    title: '36c · Skill Challenge Selection',
    meta: 'Skills · Pick Difficulty & Format',
    html: phoneShell(ctx, {
      id: '36c',
      activeTab: 'skills',
      bodyHtml: `${renderTopNav(`${sk.short} Sets`, '27')}
        ${[
          ['Warmup Set · Easy', '3 items · ~90 sec · Untimed', '40'],
          [sk.recommended, 'Adaptive Level · Balanced effort', '40'],
          ['Deep Focus · Challenge', '5 items · Multi-step clues', '40']
        ].map(([t, s, nav]) => `
          <button class="m-card" style="text-align:left;display:flex;justify-content:space-between;align-items:center;cursor:pointer;" data-proto-nav="${nav}" data-proto-skill="${sk.id}">
            <div><strong style="font-size:14px;">${t}</strong><div class="m-small">${s}</div></div>
            ${renderIcon('chevronRight', 18)}
          </button>
        `).join('')}`
    })
  });

  // 37 Skill History & 38 Recommended Challenge & 38b Skill Improvement Summary
  screens.push({
    id: '37-skill-history',
    screenNum: '37',
    title: '37 · Skill History',
    meta: 'Skills · Recent Practice Log & Anti-Repeat Engine',
    html: phoneShell(ctx, {
      id: '37',
      activeTab: 'skills',
      bodyHtml: `${renderTopNav('Skill History', '27')}
        <div class="m-card">
          <span class="m-label">Exposure-Aware History</span>
          <p class="m-small" style="margin-top:4px;">Recently seen items are locked out for 21 days so every session feels fresh.</p>
        </div>
        ${[
          ['Syllogism Switch · Level 4', 'Today · 3/3 right · 1m 40s', '100%'],
          ['If-Then Deduction · Level 3', '2 days ago · 3/4 right', '75%'],
          ['Truth-Table Trio · Level 3', '5 days ago · 4/4 right', '100%']
        ].map(([t, s, acc]) => `
          <div class="m-card" style="display:flex;justify-content:space-between;align-items:center;">
            <div><strong style="font-size:13px;">${t}</strong><div class="m-small">${s}</div></div>
            <span class="m-pill m-pill-lime">${acc}</span>
          </div>
        `).join('')}
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="38b">Skill Improvement Summary</button>`
    })
  });

  screens.push({
    id: '38-recommended-challenge',
    screenNum: '38',
    title: '38 · Recommended Challenge',
    meta: 'Skills · Adaptive Difficulty Match',
    html: phoneShell(ctx, {
      id: '38',
      activeTab: 'skills',
      bodyHtml: `${renderTopNav('Recommended for You', '26')}
        <div style="text-align:center;">${renderMascotSvg('thinking', 88)}</div>
        <div class="m-card">
          <span class="m-pill m-pill-violet">Balanced Challenge Match</span>
          <h2 class="m-h2" style="margin:8px 0 4px;">Working Memory · Firefly 4×4</h2>
          <p class="m-body">You’ve rocked Pattern Recognition this week—a short memory set will round out your skill balance.</p>
          <button class="m-btn m-btn-primary" style="margin-top:14px;" data-proto-nav="40" data-proto-skill="memory">Start Firefly Grid</button>
        </div>`
    })
  });

  screens.push({
    id: '38b-skill-improvement',
    screenNum: '38b',
    title: '38b · Skill Improvement Summary',
    meta: 'Skills · Honest Self-Compared Trajectory',
    html: phoneShell(ctx, {
      id: '38b',
      activeTab: 'skills',
      bodyHtml: `${renderTopNav('Improvement Summary', '37')}
        <div class="m-card">
          <span class="m-label">Sample Practice Trend</span>
          <h2 class="m-h1" style="margin:6px 0;color:var(--primary);">+11% Practice Accuracy</h2>
          <p class="m-small">Compared against your first 5 Logical Reasoning sessions (71% → 82%).</p>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="38">Next Recommended Practice</button>`
    })
  });

  // 49–54 Progress
  const tf = ctx.progressTimeframe || 'Week';
  screens.push({
    id: '49-progress-overview',
    screenNum: '49',
    title: '49 · Progress Overview',
    meta: 'Progress · Honest Personal Metrics + Timeframe Switcher',
    html: phoneShell(ctx, {
      id: '49',
      activeTab: 'progress',
      bodyHtml: `<div style="display:flex;justify-content:space-between;align-items:center;">
          <h1 class="m-h1">Your Growth</h1>
          <span class="m-small">Sample Data</span>
        </div>
        <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:6px;">
          ${['Week', 'Month', '3M', 'All'].map(t => `
            <button class="m-pill ${tf === t ? 'm-pill-violet' : 'm-pill-neutral'}" style="justify-content:center;border:none;cursor:pointer;" data-proto-timeframe="${t}">${t}</button>
          `).join('')}
        </div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;">
          <div class="m-card"><span class="m-small">Practice Accuracy (${tf})</span><div style="font-size:22px;font-weight:800;color:var(--primary);">${tf === 'Week' ? '82%' : tf === 'Month' ? '80%' : '78%'}</div><span class="m-small">+4% vs prior ${tf.toLowerCase()}</span></div>
          <div class="m-card"><span class="m-small">Completed</span><div style="font-size:22px;font-weight:800;">${tf === 'Week' ? '18' : tf === 'Month' ? '74' : '246'}</div><span class="m-small">challenges logged</span></div>
        </div>
        <div class="m-card">
          <strong style="font-size:14px;">${tf} Practice Consistency</strong>
          <div style="margin-top:10px;">${renderSparkBars([50, 75, 65, 85, 90, 95, 80], 5, 76)}</div>
        </div>
        <div class="m-card-subtle" style="font-size:11px;">Metrics compare your recorded practice accuracy and consistency only with your own earlier sessions—never a clinical IQ score.</div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;">
          <button class="m-btn m-btn-secondary" data-proto-nav="52">Skill Radar</button>
          <button class="m-btn m-btn-primary" data-proto-nav="72">Weekly Report</button>
        </div>`
    })
  });

  screens.push({
    id: '50-weekly-progress',
    screenNum: '50',
    title: '50 · Weekly Progress',
    meta: 'Progress · 7-Day Activity & Accuracy Breakdown',
    html: phoneShell(ctx, {
      id: '50',
      activeTab: 'progress',
      bodyHtml: `${renderTopNav('Weekly Progress', '49')}
        <div class="m-card">
          <span class="m-label">Mon–Sun Practice</span>
          <div style="margin-top:10px;">${renderSparkBars([45, 70, 80, 60, 88, 92, 84], 5, 82)}</div>
        </div>
        <div class="m-card" style="display:flex;justify-content:space-between;align-items:center;">
          <div><strong>5 of 7 days active</strong><div class="m-small">14 minutes total · 18 challenges</div></div>
          ${renderProgressRing(71, 56, '#178A5B')}
        </div>
        <button class="m-btn m-btn-secondary" data-proto-nav="53">View Activity History</button>`
    })
  });

  screens.push({
    id: '51-monthly-progress',
    screenNum: '51',
    title: '51 · Monthly Progress',
    meta: 'Progress · 30-Day Consistency Calendar',
    html: phoneShell(ctx, {
      id: '51',
      activeTab: 'progress',
      bodyHtml: `${renderTopNav('Monthly Progress', '49')}
        <div class="m-card">
          <span class="m-label">November Consistency · 22/30 Days</span>
          <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:6px;margin-top:12px;">
            ${Array.from({ length: 28 }, (_, i) => `<div style="height:28px;border-radius:8px;background:${i % 5 === 0 ? 'var(--bg-subtle)' : i % 3 === 0 ? 'var(--secondary)' : 'var(--primary)'};opacity:${i % 5 === 0 ? 0.6 : 0.9};"></div>`).join('')}
          </div>
        </div>
        <div class="m-card"><strong style="font-size:14px;">Top Practised Field</strong><p class="m-small" style="margin-top:4px;">Pattern Recognition (34 sessions · 86% practice accuracy)</p></div>
        <button class="m-btn m-btn-primary" data-proto-nav="73">Open Monthly Share Report</button>`
    })
  });

  screens.push({
    id: '52-skill-comparison',
    screenNum: '52',
    title: '52 · 10-Skill Comparison Radar',
    meta: 'Progress · Balanced Cognitive Profile vs Own Baseline',
    html: phoneShell(ctx, {
      id: '52',
      activeTab: 'progress',
      bodyHtml: `${renderTopNav('Skill Balance', '49')}
        <div class="m-card" style="display:flex;flex-direction:column;align-items:center;">
          ${renderSkillRadarSvg(190)}
          <span class="m-small" style="margin-top:6px;">Practice coverage across all 10 thinking fields</span>
        </div>
        <div class="m-card">
          <strong style="font-size:13px;">Personal Insight</strong>
          <p class="m-small" style="margin-top:4px;">Your Pattern (81%) and Verbal (77%) fields are steady; Auditory Processing (54%) offers fresh variety.</p>
        </div>`
    })
  });

  screens.push({
    id: '53-activity-history',
    screenNum: '53',
    title: '53 · Activity History',
    meta: 'Progress · Chronological Session Log',
    html: phoneShell(ctx, {
      id: '53',
      activeTab: 'progress',
      bodyHtml: `${renderTopNav('Activity Log', '49')}
        ${[
          ['Daily 3-Skill Mix', 'Today · 2m 05s · +65 XP', '100%'],
          ['Spatial Rotation Set', 'Yesterday · 1m 50s · +45 XP', '75%'],
          ['Numerical Step-Jump', '2 days ago · 2m 20s · +55 XP', '100%'],
          ['Verbal Analogy Bridge', '3 days ago · 1m 45s · +40 XP', '75%']
        ].map(([t, s, r]) => `
          <div class="m-card" style="display:flex;justify-content:space-between;align-items:center;">
            <div><strong style="font-size:13px;">${t}</strong><div class="m-small">${s}</div></div>
            <span class="m-pill m-pill-violet">${r}</span>
          </div>
        `).join('')}`
    })
  });

  screens.push({
    id: '54-personal-milestones',
    screenNum: '54',
    title: '54 · Personal Milestones',
    meta: 'Progress · Personal Bests & Growth Markers',
    html: phoneShell(ctx, {
      id: '54',
      activeTab: 'progress',
      bodyHtml: `${renderTopNav('Milestones', '49')}
        ${[
          ['200+ Challenges Solved', 'Reached Nov 28 · Consistent habit', 'lime'],
          ['6-Day Gentle Streak', 'Active right now · Personal record', 'coral'],
          ['All 10 Fields Sampled', 'Unlocked Nov 22 · Explorer', 'violet']
        ].map(([t, s, tone]) => `
          <div class="m-card" style="display:flex;align-items:center;gap:12px;">
            <span class="m-pill m-pill-${tone}">${renderIcon('star', 16)}</span>
            <div><strong style="font-size:14px;">${t}</strong><div class="m-small">${s}</div></div>
          </div>
        `).join('')}`
    })
  });

  // 55–60 Rewards
  screens.push({
    id: '55-rewards-overview',
    screenNum: '55',
    title: '55 · Rewards Overview',
    meta: 'Rewards · XP, Level & Non-Manipulative Milestones',
    html: phoneShell(ctx, {
      id: '55',
      activeTab: 'rewards',
      bodyHtml: `<div style="display:flex;justify-content:space-between;align-items:center;">
          <h1 class="m-h1">Rewards</h1>
          <span class="m-pill m-pill-lime">Level ${ctx.user.level}</span>
        </div>
        <div class="m-card-hero">
          <div style="display:flex;justify-content:space-between;align-items:center;">
            <div><span class="m-small" style="color:#E7E2FF;">Total Earned</span><div style="font-size:26px;font-weight:800;">${ctx.user.xp} XP</div></div>
            ${renderMascotSvg('celebrating', 58)}
          </div>
          <div class="m-progress-track" style="margin:10px 0 6px;background:rgba(255,255,255,0.22);"><div class="m-progress-fill" style="width:82%;background:#C7F36B;"></div></div>
          <span style="font-size:11px;opacity:0.9;">260 XP to Level 8 · Curious Strategist</span>
        </div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;">
          ${[
            ['7-Day Habit', '1 day away', 'flame', '59'],
            ['Pattern Explorer', 'Unlocked', 'pattern', '56'],
            ['Logic Streak', 'Unlocked', 'logic', '57'],
            ['Weekly Goal', '5 / 7 days', 'star', '60']
          ].map(([t, s, ic, nav]) => `
            <button class="m-card" style="text-align:left;cursor:pointer;" data-proto-nav="${nav}">
              <div style="margin-bottom:6px;">${renderIcon(ic, 20, 'var(--primary)')}</div>
              <strong style="font-size:13px;display:block;">${t}</strong>
              <span class="m-small">${s}</span>
            </button>
          `).join('')}
        </div>`
    })
  });

  const rewardSpecs = [
    ['56', 'Achievement Details', 'Pattern Explorer Badge', 'Completed 30 Pattern Recognition challenges with steady calm focus.', 'happy', '68', 'Share Achievement'],
    ['57', 'XP Celebration', '+65 XP Earned!', 'Daily mission complete + bonus accuracy consistency spark.', 'celebrating', '55', 'Back to Rewards'],
    ['58', 'Level Up!', 'Reached Level 8', 'You unlocked the "Curious Strategist" badge & new avatar frame.', 'celebrating', '61', 'View on Profile'],
    ['59', 'Streak Milestone', '7-Day Calm Streak', 'One week of 2-minute thinking breaks. Ready whenever you are!', 'happy', '67', 'Create Streak Card'],
    ['60', 'Weekly Goal Complete', 'Weekly Target Met', '5/5 sessions logged this week with zero pressure.', 'encouraging', '72', 'View Weekly Report']
  ];
  rewardSpecs.forEach(([num, title, h, body, expr, nav, cta]) => {
    screens.push({
      id: `${num}-reward`,
      screenNum: num,
      title: `${num} · ${title}`,
      meta: `Rewards · ${title}`,
      html: phoneShell(ctx, {
        id: num,
        activeTab: 'rewards',
        bodyHtml: `${renderTopNav(title, '55')}
          <div style="flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;gap:14px;">
            ${renderMascotSvg(expr, 110)}
            <span class="m-pill m-pill-lime">${title}</span>
            <h1 class="m-display">${h}</h1>
            <p class="m-body">${body}</p>
            <button class="m-btn m-btn-primary" style="margin-top:8px;" data-proto-nav="${nav}">${cta}</button>
          </div>`
      })
    });
  });

  // 61–66 Profile
  screens.push({
    id: '61-profile-overview',
    screenNum: '61',
    title: '61 · Profile Overview',
    meta: 'Profile · Personal Identity, Stats & Quick Settings',
    html: phoneShell(ctx, {
      id: '61',
      activeTab: 'profile',
      bodyHtml: `<div style="display:flex;justify-content:space-between;align-items:center;">
          <h1 class="m-h1">Profile</h1>
          <button class="m-icon-btn" data-proto-nav="74">${renderIcon('sliders', 18)}</button>
        </div>
        <div class="m-card" style="display:flex;align-items:center;gap:14px;">
          ${renderIdentity(ctx, 64)}
          <div style="flex:1;">
            <strong style="font-size:17px;">${ctx.user.name}</strong>
            <div class="m-small">${ctx.user.handle} · ${ctx.ageBand}</div>
            <div style="display:flex;gap:6px;margin-top:6px;">
              <span class="m-pill m-pill-violet">Lvl ${ctx.user.level}</span>
              <span class="m-pill m-pill-coral">${ctx.user.streak}d Streak</span>
            </div>
          </div>
        </div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;">
          <button class="m-btn m-btn-secondary" data-proto-nav="62">Edit Profile</button>
          <button class="m-btn m-btn-secondary" data-proto-nav="${ctx.identityMode === 'photo' ? '64' : '63'}">Identity Style</button>
        </div>
        <div class="m-card" style="padding:6px 14px;">
          ${[
            ['Personal Goals', `${ctx.user.dailyGoalMins} min / day · 5 days/week`, '65'],
            ['Learning Preferences', 'Visual, Numbers, Memory', '66'],
            ['Reminders & Quiet Hours', 'Daily 08:30 AM', '78'],
            ['Family & Parental Controls', 'Manage child profiles', '84'],
            ['Settings & Accessibility', 'Theme, text size, audio', '74']
          ].map(([t, s, nav], i) => `
            <button data-proto-nav="${nav}" style="width:100%;display:flex;justify-content:space-between;align-items:center;padding:12px 0;border:none;${i > 0 ? 'border-top:1px solid var(--border-default);' : ''}background:none;color:var(--text-primary);cursor:pointer;text-align:left;">
              <div><strong style="font-size:13.5px;">${t}</strong><div class="m-small">${s}</div></div>
              ${renderIcon('chevronRight', 18, 'var(--text-muted)')}
            </button>
          `).join('')}
        </div>`
    })
  });

  screens.push({
    id: '62-edit-profile',
    screenNum: '62',
    title: '62 · Edit Profile',
    meta: 'Profile · Name, Handle & Identity Switch',
    html: phoneShell(ctx, {
      id: '62',
      activeTab: 'profile',
      bodyHtml: `${renderTopNav('Edit Profile', '61')}
        <div style="display:flex;flex-direction:column;align-items:center;gap:10px;">
          ${renderIdentity(ctx, 88)}
          <div style="display:flex;gap:8px;">
            <button class="m-pill m-pill-violet" style="border:none;cursor:pointer;" data-proto-nav="63">Edit Avatar</button>
            <button class="m-pill m-pill-neutral" style="border:none;cursor:pointer;" data-proto-nav="64">Edit Photo</button>
          </div>
        </div>
        <input class="m-input" value="${ctx.user.name}" aria-label="Full name" />
        <input class="m-input" value="${ctx.user.handle}" aria-label="Handle" />
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="61">Save Changes</button>`
    })
  });

  screens.push({
    id: '63-avatar-editor',
    screenNum: '63',
    title: '63 · Avatar Editor (All 9 Traits)',
    meta: 'Profile · Face, Skin, Hair, Color, Eyes, Brows, Accessory, Outfit, BG',
    html: phoneShell(ctx, {
      id: '63',
      activeTab: 'profile',
      bodyHtml: `${renderTopNav('Avatar Studio', '62', '<button class="m-pill m-pill-neutral" data-proto-nav="64">Use Photo</button>')}
        <div style="display:flex;justify-content:center;">${renderAvatar(av, 100)}</div>
        <div class="m-card" style="display:flex;flex-direction:column;gap:8px;padding:12px;">
          <span class="m-label">Face & Hair</span>
          <div style="display:flex;gap:5px;flex-wrap:wrap;">
            ${['oval', 'round', 'square'].map(f => `<button class="m-pill ${av.face === f ? 'm-pill-violet' : 'm-pill-neutral'}" data-proto-avatar="face:${f}">${f}</button>`).join('')}
            ${['wavy', 'curly', 'bun', 'fade'].map(h => `<button class="m-pill ${av.hairStyle === h ? 'm-pill-lime' : 'm-pill-neutral'}" data-proto-avatar="hairStyle:${h}">${h}</button>`).join('')}
          </div>
          <span class="m-label">Eyes, Accessory & Outfit</span>
          <div style="display:flex;gap:5px;flex-wrap:wrap;">
            ${['bright', 'relaxed', 'focused'].map(e => `<button class="m-pill ${av.eyes === e ? 'm-pill-violet' : 'm-pill-neutral'}" data-proto-avatar="eyes:${e}">${e}</button>`).join('')}
            ${['round-glasses', 'square-glasses', 'headband', 'none'].map(a => `<button class="m-pill ${av.accessory === a ? 'm-pill-lime' : 'm-pill-neutral'}" data-proto-avatar="accessory:${a}">${a}</button>`).join('')}
          </div>
          <div style="display:flex;gap:6px;align-items:center;">
            ${['crewneck', 'collar', 'hoodie'].map(cl => `<button class="m-pill ${av.clothing === cl ? 'm-pill-coral' : 'm-pill-neutral'}" data-proto-avatar="clothing:${cl}">${cl}</button>`).join('')}
          </div>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="61" data-proto-identity="avatar">Save Avatar</button>`
    })
  });

  screens.push({
    id: '64-photo-editor',
    screenNum: '64',
    title: '64 · Photo Profile Editor',
    meta: 'Profile · Crop Zoom, Replace, Remove & Privacy Controls',
    html: phoneShell(ctx, {
      id: '64',
      activeTab: 'profile',
      bodyHtml: `${renderTopNav('Photo Profile', '62', '<button class="m-pill m-pill-neutral" data-proto-nav="63">Use Avatar</button>')}
        <div style="display:flex;flex-direction:column;align-items:center;gap:10px;">
          <div style="padding:6px;border:2px solid var(--primary);border-radius:999px;">${renderUserPhoto(104, ctx.user.photo)}</div>
          <div style="display:flex;gap:8px;align-items:center;">
            <button class="m-pill m-pill-neutral" data-proto-photo-zoom="-0.1">Zoom −</button>
            <span class="m-small">${Math.round((ctx.user.photo.zoom || 1) * 100)}%</span>
            <button class="m-pill m-pill-neutral" data-proto-photo-zoom="0.1">Zoom +</button>
          </div>
        </div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;">
          <button class="m-btn m-btn-secondary" data-proto-photo-bg="#D7F5E6">Replace Photo</button>
          <button class="m-btn m-btn-danger" data-proto-nav="63" data-proto-identity="avatar">Remove Photo</button>
        </div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="61" data-proto-identity="photo">Save Photo Identity</button>`
    })
  });

  screens.push({
    id: '65-personal-goals',
    screenNum: '65',
    title: '65 · Personal Goals',
    meta: 'Profile · Daily Minutes & Weekly Rhythm',
    html: phoneShell(ctx, {
      id: '65',
      activeTab: 'profile',
      bodyHtml: `${renderTopNav('Personal Goals', '61')}
        <div class="m-card">
          <span class="m-label">Daily Practice Target</span>
          <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px;margin-top:10px;">
            ${[1, 2, 5].map(m => `<button class="m-option-card ${ctx.user.dailyGoalMins === m ? 'selected' : ''}" style="justify-content:center;" data-proto-goal="${m}">${m} min</button>`).join('')}
          </div>
        </div>
        <div class="m-card"><strong style="font-size:14px;">Weekly Target: 5 Active Days</strong><p class="m-small" style="margin-top:4px;">Two rest days per week keep streaks forgiving and sustainable.</p></div>
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="61">Save Goals</button>`
    })
  });

  screens.push({
    id: '66-learning-preferences',
    screenNum: '66',
    title: '66 · Learning Preferences',
    meta: 'Profile · Interactive Modalities, Pacing & Hints',
    html: phoneShell(ctx, {
      id: '66',
      activeTab: 'profile',
      bodyHtml: `${renderTopNav('Learning Preferences', '61')}
        ${[
          ['Gentle Untimed Pacing', 'gentlePacing'],
          ['Spoken Audio Prompts', 'spokenAudio'],
          ['Show Optional Hints', 'showHints'],
          ['Auto-Show Explanations', 'autoExplain']
        ].map(([t, key]) => `
          <div class="m-card" style="display:flex;justify-content:space-between;align-items:center;">
            <strong style="font-size:13.5px;">${t}</strong>
            <button class="m-toggle ${toggles[key] ? 'on' : ''}" data-proto-toggle="${key}"></button>
          </div>
        `).join('')}
        <button class="m-btn m-btn-primary" style="margin-top:auto;" data-proto-nav="61">Save Preferences</button>`
    })
  });

  return screens;
}
