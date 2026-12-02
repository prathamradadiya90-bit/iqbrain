import { AGE_MODES, PROTO_FLOWS } from '../data/tokens.js';
import { findScreenByNumber } from './screenRegistry.js';

export const FLOW_START_MAP = {
  'flow-a': '04',
  'flow-b': '22',
  'flow-c': '26',
  'flow-d': '49',
  'flow-e': '61',
  'flow-f': '74',
  'flow-g': '61',
  'flow-h': '84',
  'flow-i': '89',
  'flow-j': '43'
};

export function renderPrototypeModal(state) {
  if (!state.protoOpen) return '';
  const screen = findScreenByNumber(state.protoScreenNum, state) || findScreenByNumber('22', state);
  const activeFlow = PROTO_FLOWS.find(f => f.id === state.protoFlowId) || PROTO_FLOWS[0];
  const ageCfg = AGE_MODES[state.ageBand] || AGE_MODES['18-35'];

  return `<div class="proto-overlay" id="proto-overlay">
    <div class="proto-modal">
      <div class="proto-sidebar">
        <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:12px;">
          <strong style="font-size:14px;">Interactive Prototype</strong>
          <button class="tb-btn" id="proto-close-btn">Close ✕</button>
        </div>
        <div style="font-size:11px;color:#9A9AB2;margin-bottom:10px;">Select a connected journey (Flows A–J) or tap inside the phone to navigate freely:</div>
        ${PROTO_FLOWS.map(f => `
          <button class="proto-flow-btn ${state.protoFlowId === f.id ? 'active' : ''}" data-select-flow="${f.id}">
            <div style="font-weight:800;font-size:10px;color:#C7F36B;">${f.code}</div>
            <div style="font-weight:600;margin-top:2px;">${f.title}</div>
          </button>
        `).join('')}
      </div>

      <div class="proto-device-shell">
        <div class="proto-device-screen" id="proto-device-screen">
          ${screen ? screen.html : ''}
        </div>
      </div>

      <div class="proto-sidebar proto-notes">
        <span style="font-size:10px;font-weight:800;color:#C7F36B;letter-spacing:0.06em;">LIVE PROTOTYPE INSPECTOR</span>
        <h3 style="margin:6px 0 4px;font-size:15px;">${screen?.title || 'Screen'}</h3>
        <p style="margin:0 0 12px;font-size:12px;color:#B8B7CC;">${screen?.meta || ''}</p>
        <div style="background:#171720;border:1px solid #303042;border-radius:10px;padding:10px;font-size:12px;margin-bottom:12px;">
          <div><strong>Active Flow:</strong> ${activeFlow.code}</div>
          <div style="margin-top:6px;display:flex;flex-wrap:wrap;gap:4px;">
            ${activeFlow.steps.map(st => {
              const num = st.split(' ')[0];
              return `<button class="tb-btn ${state.protoScreenNum === num ? 'active' : ''}" style="height:24px;font-size:10px;padding:0 7px;" data-proto-nav="${num}">${st}</button>`;
            }).join('')}
          </div>
        </div>
        <div style="background:#171720;border:1px solid #303042;border-radius:10px;padding:10px;font-size:12px;margin-bottom:12px;">
          <div><strong>Theme:</strong> ${state.theme === 'dark' ? 'Dark (Deep Ink)' : 'Light (Warm Cream)'}</div>
          <div><strong>Age Mode:</strong> ${ageCfg.label}</div>
          <div><strong>Touch Min:</strong> ${ageCfg.touchMin}dp · Scale ${Math.round(ageCfg.fontScale * 100)}%</div>
          <div><strong>Identity:</strong> ${state.identityMode === 'photo' ? 'Profile Photo' : 'Custom Avatar'}</div>
        </div>
        <div style="font-size:11px;font-weight:700;color:#9A9AB2;margin-bottom:6px;">Test System States</div>
        <div style="display:flex;flex-wrap:wrap;gap:6px;">
          ${[['97', 'Loading'], ['98', 'Empty'], ['99', 'Error'], ['100', 'Offline'], ['101', 'Success'], ['104', 'Interrupted']].map(([n, l]) => `
            <button class="tb-btn" style="height:26px;font-size:11px;" data-proto-nav="${n}">${l}</button>
          `).join('')}
        </div>
      </div>
    </div>
  </div>`;
}
