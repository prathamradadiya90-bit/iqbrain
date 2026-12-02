// KnowIQ? Native Figma Builder Plugin
// Run via Figma Desktop -> Plugins -> Development -> Import plugin from manifest

figma.showUI(__html__, { width: 320, height: 220 });

function hexToRgb(hex) {
  const clean = hex.replace('#', '');
  const n = parseInt(clean, 16);
  return { r: ((n >> 16) & 255) / 255, g: ((n >> 8) & 255) / 255, b: (n & 255) / 255 };
}

const PAGES = [
  'PAGE 01 — Brand Identity',
  'PAGE 02 — Foundations',
  'PAGE 03 — Components',
  'PAGE 04 — Components and Variants',
  'PAGE 05 — Onboarding',
  'PAGE 06 — Main Application',
  'PAGE 07 — Challenge Experience',
  'PAGE 08 — Sharing',
  'PAGE 09 — Settings and Family',
  'PAGE 10 — Premium and AI Coach',
  'PAGE 11 — System States',
  'PAGE 12 — Prototype Flows'
];

const SCREENS_BY_PAGE = {
  4: ['04 Splash', '05 Welcome', '06 Product Intro', '07 Age Selection', '08 Interests', '09 Daily Goal', '10 Learning Preference', '11 Account Creation', '12 Login', '13 Password Recovery', '14 Avatar Creation', '15 Photo Selection', '16 Baseline Intro', '17 Baseline Question', '18 Baseline Results', '19 Notification Permission', '20 Onboarding Complete'],
  5: ['21 Home New User', '22 Home Returning', '23 Daily Mission', '24 Home Incomplete', '25 Home Goal Complete', '26 Skills Overview', '27 Logical Reasoning', '28 Numerical Reasoning', '29 Pattern Recognition', '30 Working Memory', '31 Spatial Reasoning', '32 Verbal Reasoning', '33 Processing Speed', '34 Abstract Reasoning', '35 Auditory Processing', '36 Long-Term Retrieval', '37 Skill History', '38 Recommended Challenge', '49 Progress Overview', '50 Weekly Progress', '51 Monthly Progress', '52 Skill Comparison', '53 Activity History', '54 Personal Milestones', '55 Rewards Overview', '56 Achievement Details', '57 XP Celebration', '58 Level-Up', '59 Streak Milestone', '60 Weekly Goal Complete', '61 Profile Overview', '62 Edit Profile', '63 Avatar Editor', '64 Photo Editor', '65 Personal Goals', '66 Learning Preferences'],
  6: ['39 Workout Intro', '40 Challenge Screen', '41 Answer Selected', '42 Correct Answer', '43 Incorrect Answer', '44 Hint', '45 Explanation', '46 Workout Complete', '47 Personal Best', '48 Pause & Exit'],
  7: ['67 Share Achievement', '68 Share Preview', '69 Story 9-16', '70 Square 1-1', '71 Portrait 4-5', '72 Weekly Report', '73 Monthly Report'],
  8: ['74 Settings Overview', '75 Appearance', '76 Dark Mode', '77 Language', '78 Notifications', '79 Accessibility', '80 Privacy', '81 Security', '82 Help & Support', '83 About KnowIQ?', '84 Parent Dashboard', '85 Child Profile', '86 Parent Consent', '87 Family Settings', '88 Child Progress Summary'],
  9: ['89 Free vs Premium', '90 Upgrade', '91 Subscription Confirmed', '92 Manage Subscription', '93 Coach Intro', '94 Coach Conversation', '95 Coach Explanation', '96 Recommended Practice'],
  10: ['97 Loading', '98 Empty State', '99 Error State', '100 Offline State', '101 Success State', '102 Confirmation Dialog', '103 Permission Denied', '104 Session Interrupted']
};

figma.ui.onmessage = async (msg) => {
  if (msg.type === 'cancel') {
    figma.closePlugin();
    return;
  }

  if (msg.type === 'build-all') {
    await figma.loadFontAsync({ family: 'Inter', style: 'Regular' });
    await figma.loadFontAsync({ family: 'Inter', style: 'Bold' });

    // Create Variables Collection (Light & Dark)
    const collection = figma.variables.createVariableCollection('KnowIQ Semantic Colors');
    const lightModeId = collection.modes[0].modeId;
    collection.renameMode(lightModeId, 'Light');
    const darkModeId = collection.addMode('Dark');

    const tokenMap = [
      ['brand/primary', '#7055E8', '#8D75FF'],
      ['brand/secondary', '#C7F36B', '#BBE95A'],
      ['brand/accent', '#FF806B', '#FF9482'],
      ['surface/canvas', '#FAF9F5', '#171725'],
      ['surface/card', '#FFFFFF', '#202033'],
      ['text/primary', '#171725', '#F7F6F2']
    ];
    for (const [name, lightHex, darkHex] of tokenMap) {
      const v = figma.variables.createVariable(name, collection, 'COLOR');
      v.setValueForMode(lightModeId, hexToRgb(lightHex));
      v.setValueForMode(darkModeId, hexToRgb(darkHex));
    }

    // Create Reusable Primary Button Component with Variants on Page 03
    const pages = [];
    for (let i = 0; i < PAGES.length; i++) {
      const p = i === 0 ? figma.currentPage : figma.createPage();
      p.name = PAGES[i];
      pages.push(p);
    }

    // Build Primary Button Variants on Page 04
    const compPage = pages[2];
    const btnVariants = [];
    for (const [stateName, hex] of [['Default', '#7055E8'], ['Hover', '#5E43D6'], ['Lime', '#C7F36B']]) {
      const c = figma.createComponent();
      c.name = `Variant=${stateName}`;
      c.layoutMode = 'HORIZONTAL';
      c.primaryAxisAlignItems = 'CENTER';
      c.counterAxisAlignItems = 'CENTER';
      c.paddingLeft = 20;
      c.paddingRight = 20;
      c.resize(320, 48);
      c.cornerRadius = 14;
      c.fills = [{ type: 'SOLID', color: hexToRgb(hex) }];
      const lbl = figma.createText();
      lbl.characters = `KnowIQ? Button (${stateName})`;
      lbl.fontName = { family: 'Inter', style: 'Bold' };
      lbl.fontSize = 15;
      lbl.fills = [{ type: 'SOLID', color: hexToRgb(stateName === 'Lime' ? '#171725' : '#FFFFFF') }];
      c.appendChild(lbl);
      compPage.appendChild(c);
      btnVariants.push(c);
    }
    const btnSet = figma.combineAsVariants(btnVariants, compPage);
    btnSet.name = 'KnowIQ/Button';

    // Generate all Auto-Layout Mobile Screen Frames across Pages 05-11
    const createdFrames = {};
    for (const [pageIdxStr, list] of Object.entries(SCREENS_BY_PAGE)) {
      const page = pages[Number(pageIdxStr)];
      list.forEach((screenTitle, idx) => {
        const frame = figma.createFrame();
        frame.name = screenTitle;
        frame.resize(390, 844);
        frame.cornerRadius = 32;
        frame.layoutMode = 'VERTICAL';
        frame.itemSpacing = 16;
        frame.paddingTop = 52;
        frame.paddingBottom = 24;
        frame.paddingLeft = 20;
        frame.paddingRight = 20;
        frame.fills = [{ type: 'SOLID', color: hexToRgb('#FAF9F5') }];
        frame.x = (idx % 6) * 440;
        frame.y = Math.floor(idx / 6) * 900;

        const heading = figma.createText();
        heading.characters = screenTitle;
        heading.fontName = { family: 'Inter', style: 'Bold' };
        heading.fontSize = 22;
        heading.fills = [{ type: 'SOLID', color: hexToRgb('#171725') }];
        frame.appendChild(heading);

        const card = figma.createFrame();
        card.name = 'Primary_Surface_Card';
        card.resize(350, 160);
        card.cornerRadius = 18;
        card.fills = [{ type: 'SOLID', color: hexToRgb('#7055E8') }];
        frame.appendChild(card);

        const btnInst = btnVariants[0].createInstance();
        frame.appendChild(btnInst);

        page.appendChild(frame);
        createdFrames[screenTitle.split(' ')[0]] = frame;
      });
    }

    // Wire ALL 10 Prototype Flows (Flow A through Flow J)
    const flows = [
      ['04', '05', '06', '07', '08', '09', '10', '11', '14', '16', '17', '18', '19', '20', '22'], // Flow A
      ['22', '39', '40', '42', '46', '49'], // Flow B
      ['22', '26', '27', '40', '46'], // Flow C
      ['22', '49', '72', '56', '68'], // Flow D
      ['61', '62', '63', '64', '61'], // Flow E
      ['74', '75', '76', '22'], // Flow F
      ['61', '78', '61'], // Flow G
      ['84', '85', '87', '88'], // Flow H
      ['22', '89', '90', '91'], // Flow I
      ['43', '93', '94', '95', '96'] // Flow J
    ];
    for (const seq of flows) {
      for (let i = 0; i < seq.length - 1; i++) {
        const src = createdFrames[seq[i]];
        const dst = createdFrames[seq[i + 1]];
        if (src && dst) {
          const existing = src.reactions || [];
          if (!existing.some(r => r.action && r.action.destinationId === dst.id)) {
            src.reactions = [
              ...existing,
              {
                action: { type: 'NODE', destinationId: dst.id, navigation: 'NAVIGATE', transition: { type: 'SMART_ANIMATE', easing: { type: 'EASE_OUT' }, duration: 0.25 } },
                trigger: { type: 'ON_CLICK' }
              }
            ];
          }
        }
      }
    }

    figma.notify('KnowIQ? Design System, 12 Pages, Variables & Screens generated!');
    figma.closePlugin();
  }
};
