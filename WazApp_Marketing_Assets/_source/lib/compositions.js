// Every exported still is a "composition": an id -> { w, h, bg, html }.
// render.js loads render.html?id=<id> in headless Chrome and screenshots it at exactly w x h.

const SCREEN_LIST = [
  ['01_home_dashboard', 'Home Dashboard — WhatsApp & WA Business', () => SCREENS.home()],
  ['02_home_single_source', 'Home — single WhatsApp installation', () => SCREENS.home({ single: true })],
  ['03_statuses_by_day', 'Statuses grouped by day', () => SCREENS.statuses()],
  ['04_status_gallery', 'Status gallery (one day)', () => SCREENS.gallery()],
  ['05_photo_status_viewer', 'Photo status viewer', () => SCREENS.photoViewer()],
  ['06_video_status_viewer', 'Video status viewer', () => SCREENS.videoViewer({ playing: false })],
  ['07_save_multiple', 'Save multiple statuses', () => SCREENS.gallery({ select: [0, 1, 3, 5] })],
  ['08_saved_library', 'Saved media library', () => SCREENS.saved()],
  ['09_photo_editor', 'Photo editor', () => SCREENS.photoEditor()],
  ['10_video_editor', 'Video editor', () => SCREENS.videoEditor()],
  ['11_text_status_maker', 'Text Status Maker', () => SCREENS.statusMaker()],
  ['12_festival_wishes', 'Festival Wishes', () => SCREENS.festival()],
  ['13_daily_discover', 'Daily Discover', () => SCREENS.discover()],
  ['14_weather_status', 'Weather Status creator', () => SCREENS.weather()],
  ['15_nearby_events', 'Nearby Events (own event status)', () => SCREENS.events()],
  ['16_private_folder', 'Private Folder', () => SCREENS.privateFolder()],
  ['17_storage_manager', 'Storage Manager', () => SCREENS.storage()],
  ['18_notifications', 'Notifications', () => SCREENS.notifications()],
  ['19_premium', 'Premium / Remove Ads', () => SCREENS.premium()],
  ['20_settings_permissions', 'Settings & Permissions', () => SCREENS.settings()],
];

const COMPS = {};

// Raw app screens (screen only, 366x786 logical, exported @3x = 1098x2358).
for (const [id, , fn] of SCREEN_LIST) {
  COMPS['screen_' + id] = () => ({ w: 366, h: 786, bg: '#F3F7F4', html: `<div class="screen" style="border-radius:0">${fn()}</div>` });
}
COMPS.screen_00_splash = () => ({ w: 366, h: 786, html: `<div class="screen" style="border-radius:0">${SCREENS.splash()}</div>` });

// Contact sheet for review.
COMPS.contact_sheet = () => {
  const cols = 7, cw = 420, ch = 900;
  const all = [['00_splash', 'Splash', () => SCREENS.splash()], ...SCREEN_LIST];
  return {
    w: cols * cw, h: Math.ceil(all.length / cols) * ch, bg: '#E9EFEB',
    html: all.map(([id, t, fn], i) => `${phone(fn(), { x: (i % cols) * cw + 14, y: Math.floor(i / cols) * ch + 20 })}<div style="position:absolute;left:${(i % cols) * cw}px;top:${Math.floor(i / cols) * ch + 846}px;width:${cw}px;text-align:center;font:700 15px Jakarta">${id} · ${t}</div>`).join(''),
  };
};

// =====================================================================================
// Shared marketing building blocks
// =====================================================================================
const MK = (() => {
  const I = ART.icon;
  const PW = 392, PH = 812; // phone natural size

  function bg(w, h, theme = 'deep') {
    const m = Math.max(w, h);
    if (theme === 'light') return `<div style="position:absolute;inset:0;background:linear-gradient(170deg,#FFFFFF 0%,#EEF8F2 55%,#DDF3E6 100%)"></div>
      <div class="bg-ring" style="left:${w * .62}px;top:${-m * .12}px;opacity:1">${ART.bgRing(m * .7, 'rgba(14,133,64,.10)', 1.2, 7)}</div>
      <div class="bg-ring" style="left:${-m * .25}px;top:${h * .55}px">${ART.bgRing(m * .55, 'rgba(18,168,132,.10)', 1.2, 5)}</div>
      <div style="position:absolute;left:${w * .5 - m * .4}px;top:${h * .45}px;width:${m * .8}px;height:${m * .8}px;border-radius:50%;background:radial-gradient(circle,rgba(37,211,102,.18),transparent 65%)"></div>`;
    return `<div style="position:absolute;inset:0;background:linear-gradient(160deg,#0E8540 0%,#0B4D2C 55%,#062E1A 100%)"></div>
      <div style="position:absolute;left:${w * .55}px;top:${-m * .2}px;width:${m * .9}px;height:${m * .9}px;border-radius:50%;background:radial-gradient(circle,rgba(37,211,102,.35),transparent 62%)"></div>
      <div style="position:absolute;left:${-m * .35}px;top:${h * .5}px;width:${m * .9}px;height:${m * .9}px;border-radius:50%;background:radial-gradient(circle,rgba(18,168,132,.35),transparent 62%)"></div>
      <div class="bg-ring" style="left:${w * .58}px;top:${-m * .1}px">${ART.bgRing(m * .62, 'rgba(255,255,255,.10)', 1, 7)}</div>
      <div class="bg-ring" style="left:${-m * .22}px;top:${h * .6}px">${ART.bgRing(m * .5, 'rgba(255,255,255,.08)', 1, 5)}</div>`;
  }

  // Mark + wordmark lockup. size = wordmark font size.
  function lockup(size = 64, dark = false, { tagline = false, stacked = false, markStyle = null } = {}) {
    const ms = markStyle || (dark ? { ring: 'url(#wzRing)', glyph: '#FFFFFF', spark: '#25D366' } : { ring: 'url(#wzRing)', glyph: '#0B4D2C', spark: '#25D366' });
    const word = `<div style="font:800 ${size}px Sora;letter-spacing:-.03em;line-height:1;color:${dark ? '#fff' : '#0B4D2C'}">Waz<span style="color:${dark ? '#5BD98A' : '#0E8540'}">App</span></div>`;
    const tag = tagline ? `<div style="font:600 ${size * .3}px Jakarta;letter-spacing:.06em;color:${dark ? 'rgba(255,255,255,.85)' : '#3D5446'};margin-top:${size * .18}px">Save. Style. Share.</div>` : '';
    const ms2 = stacked ? 2 : 1.25; const mk = `<div style="width:${size * ms2}px;height:${size * ms2}px;flex:none">${ART.mark(ms)}</div>`;
    return stacked
      ? `<div style="display:flex;flex-direction:column;align-items:center;gap:${size * .3}px">${mk}<div style="text-align:center">${word}${tag}</div></div>`
      : `<div style="display:flex;align-items:center;gap:${size * .32}px">${mk}<div>${word}${tag}</div></div>`;
  }

  // Store-style screenshot: headline block on top, phone below.
  function storeShot({ w = 1080, h = 1920, theme = 'deep', kicker = '', title = '', sub = '', screen = '', floats = '', disclaimer = '', ios = false, phoneScale = null, tilt = 0 }) {
    const dark = theme === 'deep';
    const fs = w * .074;
    const py = Math.max(h * .265, w * .41);
    const scale = phoneScale || Math.min(h * .72, h - py) / PH;
    const pw = PW * scale, ph = PH * scale;
    const px = (w - pw) / 2;
    return {
      w, h, html: `${bg(w, h, theme)}
      <div style="position:absolute;left:${w * .06}px;right:${w * .06}px;top:${h * .05}px;text-align:center;color:${dark ? '#fff' : '#0B2A1A'}">
        ${kicker ? `<div class="mk-kicker" style="font-size:${w * .024}px;color:${dark ? '#7CF0A6' : '#0E8540'};margin-bottom:${w * .022}px">${kicker}</div>` : ''}
        <div class="mk-h" style="font-size:${fs}px">${title}</div>
        ${sub ? `<div class="mk-sub" style="font-size:${w * .032}px;margin-top:${w * .022}px;opacity:.88">${sub}</div>` : ''}
        ${disclaimer ? `<div class="disclaimer" style="font-size:${w * .0165}px;margin-top:${w * .016}px">${disclaimer}</div>` : ''}
      </div>
      ${phone(screen, { x: px, y: py, scale, rotate: tilt, ios, extraStyle: 'transform-origin:top left' })}
      ${floats}
      `,
    };
  }

  // Floating callout bubble (absolute, canvas px)
  function callout(x, y, html, { s = 1, dark = false, rot = 0 } = {}) {
    return `<div style="position:absolute;left:${x}px;top:${y}px;transform:scale(${s}) rotate(${rot}deg);transform-origin:top left;background:${dark ? '#0B2A1A' : '#fff'};color:${dark ? '#fff' : '#14201A'};border-radius:22px;padding:14px 20px;display:flex;align-items:center;gap:12px;font:800 20px Jakarta;box-shadow:0 20px 50px rgba(0,30,15,.28);white-space:nowrap">${html}</div>`;
  }
  const em = (t) => `<span style="color:#7CF0A6">${t}</span>`;
  const emL = (t) => `<span style="color:#0E8540">${t}</span>`;
  const DISC = 'WazApp is an independent app and is not affiliated with WhatsApp or Meta.';
  return { bg, lockup, storeShot, callout, em, emL, DISC, PW, PH, I };
})();
