import {
  getPage01Artboards,
  getPage02Artboards,
  getPage03Artboards,
  getPage04Artboards
} from '../screens/page01_04_system.js';
import { getPage05Onboarding } from '../screens/page05_onboarding.js';
import { getPage06MainApp } from '../screens/page06_main_app.js';
import { getPage07Challenges, getPage08Sharing } from '../screens/page07_08_challenges_sharing.js';
import {
  getPage09SettingsFamily,
  getPage10PremiumCoach,
  getPage11SystemStates,
  getPage12PrototypeFlows
} from '../screens/page09_12_settings_flows.js';

export function getArtboardsForPage(pageId, ctx) {
  switch (pageId) {
    case 'page-01': return getPage01Artboards(ctx);
    case 'page-02': return getPage02Artboards(ctx);
    case 'page-03': return getPage03Artboards(ctx);
    case 'page-04': return getPage04Artboards(ctx);
    case 'page-05': return getPage05Onboarding(ctx);
    case 'page-06': return getPage06MainApp(ctx);
    case 'page-07': return getPage07Challenges(ctx);
    case 'page-08': return getPage08Sharing(ctx);
    case 'page-09': return getPage09SettingsFamily(ctx);
    case 'page-10': return getPage10PremiumCoach(ctx);
    case 'page-11': return getPage11SystemStates(ctx);
    case 'page-12': return getPage12PrototypeFlows(ctx);
    default: return getPage01Artboards(ctx);
  }
}

export function findScreenByNumber(screenNum, ctx) {
  const pageIds = ['page-05', 'page-06', 'page-07', 'page-08', 'page-09', 'page-10', 'page-11'];
  for (const pid of pageIds) {
    const list = getArtboardsForPage(pid, ctx);
    const match = list.find(item => item.screenNum === String(screenNum));
    if (match) return { ...match, pageId: pid };
  }
  return null;
}

export function getAllScreensCount(ctx) {
  const pageIds = ['page-01', 'page-02', 'page-03', 'page-04', 'page-05', 'page-06', 'page-07', 'page-08', 'page-09', 'page-10', 'page-11', 'page-12'];
  let total = 0;
  const counts = {};
  for (const pid of pageIds) {
    const c = getArtboardsForPage(pid, ctx).length;
    counts[pid] = c;
    total += c;
  }
  return { total, counts };
}
