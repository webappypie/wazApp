// Branding, store cover art, website/SEO images, social templates and brand-guideline boards.
const I = ART.icon;

// ---------------------------------------------------------------------- helpers
function phonesRight(w, h, list) {
  // list: [{screen, s (fraction of h), x (fraction of w), y (fraction of h), rot}]
  return list.map(p => phone(p.screen, { x: w * p.x, y: h * p.y, scale: h * p.s / MK.PH, rotate: p.rot || 0, ios: p.ios })).join('');
}
function textBlock({ x, y, wMax, kicker, title, sub, size, dark = true, cta = '', align = 'left', disclaimer = '' }) {
  return `<div style="position:absolute;left:${x}px;top:${y}px;width:${wMax}px;text-align:${align};color:${dark ? '#fff' : '#0B2A1A'}">
    ${kicker ? `<div class="mk-kicker" style="font-size:${size * .24}px;color:${dark ? '#7CF0A6' : '#0E8540'};margin-bottom:${size * .25}px">${kicker}</div>` : ''}
    <div class="mk-h" style="font-size:${size}px">${dark ? title : title.replace(/#7CF0A6/g, '#0E8540')}</div>
    ${sub ? `<div class="mk-sub" style="font-size:${size * .34}px;margin-top:${size * .3}px;opacity:.9">${sub}</div>` : ''}
    ${cta ? `<div style="display:inline-flex;margin-top:${size * .45}px;height:${size * .9}px;padding:0 ${size * .5}px;border-radius:${size}px;align-items:center;gap:${size * .18}px;font:800 ${size * .32}px Jakarta;${dark ? 'background:#fff;color:#0B4D2C' : 'background:linear-gradient(135deg,#22B455,#0E8540);color:#fff'};box-shadow:0 14px 34px rgba(0,0,0,.2)">${cta}${I('chevR', size * .36, dark ? '#0B4D2C' : '#fff', 3)}</div>` : ''}
    ${disclaimer ? `<div class="disclaimer" style="font-size:${size * .18}px;margin-top:${size * .35}px">${disclaimer}</div>` : ''}
  </div>`;
}
const chips = (items, size, dark = true) => `<div style="display:flex;flex-wrap:wrap;gap:${size * .4}px">${items.map(([ic, t]) => `<div style="display:flex;align-items:center;gap:${size * .35}px;padding:${size * .38}px ${size * .7}px;border-radius:${size * 2}px;background:${dark ? 'rgba(255,255,255,.12)' : '#fff'};border:1px solid ${dark ? 'rgba(255,255,255,.18)' : '#D3DDD7'};font:700 ${size}px Jakarta;color:${dark ? '#fff' : '#14201A'}">${I(ic, size * 1.25, dark ? '#7CF0A6' : '#0E8540', 2.4)}${t}</div>`).join('')}</div>`;

// ---------------------------------------------------------------------- 1. Logo & icon assets
COMPS.logo_mark = () => ({ w: 1024, h: 1024, bg: 'transparent', html: `<div style="position:absolute;inset:64px">${ART.mark()}</div>` });
COMPS.logo_mark_white = () => ({ w: 1024, h: 1024, bg: 'transparent', html: `<div style="position:absolute;inset:64px">${ART.mark({ ring: '#fff', glyph: '#fff', spark: '#fff' })}</div>` });
COMPS.logo_mark_mono_dark = () => ({ w: 1024, h: 1024, bg: 'transparent', html: `<div style="position:absolute;inset:64px">${ART.mark({ ring: '#0B4D2C', glyph: '#0B4D2C', spark: '#0B4D2C' })}</div>` });
COMPS.logo_horizontal_light = () => ({ w: 1800, h: 520, bg: 'transparent', html: `<div style="position:absolute;inset:0;display:grid;place-items:center">${MK.lockup(220, false)}</div>` });
COMPS.logo_horizontal_dark = () => ({ w: 1800, h: 520, bg: 'transparent', html: `<div style="position:absolute;inset:0;display:grid;place-items:center">${MK.lockup(220, true)}</div>` });
COMPS.logo_horizontal_tagline_light = () => ({ w: 1800, h: 600, bg: 'transparent', html: `<div style="position:absolute;inset:0;display:grid;place-items:center">${MK.lockup(200, false, { tagline: true })}</div>` });
COMPS.logo_horizontal_tagline_dark = () => ({ w: 1800, h: 600, bg: 'transparent', html: `<div style="position:absolute;inset:0;display:grid;place-items:center">${MK.lockup(200, true, { tagline: true })}</div>` });
COMPS.logo_stacked_light = () => ({ w: 1200, h: 1200, bg: 'transparent', html: `<div style="position:absolute;inset:0;display:grid;place-items:center">${MK.lockup(190, false, { tagline: true, stacked: true })}</div>` });
COMPS.logo_stacked_dark = () => ({ w: 1200, h: 1200, bg: 'transparent', html: `<div style="position:absolute;inset:0;display:grid;place-items:center">${MK.lockup(190, true, { tagline: true, stacked: true })}</div>` });
COMPS.tagline_lockup = () => ({ w: 1800, h: 400, bg: 'transparent', html: `<div style="position:absolute;inset:0;display:flex;align-items:center;justify-content:center;gap:48px;font:800 120px Sora;letter-spacing:-.02em;color:#0B4D2C">Save.<span style="color:#0E8540">Style.</span><span style="color:#12A884">Share.</span></div>` });
COMPS.tagline_lockup_dark = () => ({ w: 1800, h: 400, bg: 'transparent', html: `<div style="position:absolute;inset:0;display:flex;align-items:center;justify-content:center;gap:48px;font:800 120px Sora;letter-spacing:-.02em;color:#fff">Save.<span style="color:#5BD98A">Style.</span><span style="color:#7CF0D0">Share.</span></div>` });

for (const v of ['primary', 'dark', 'light', 'teal', 'gold', 'mono']) {
  COMPS[`icon_${v}`] = () => ({ w: 1024, h: 1024, bg: 'transparent', html: ART.appIcon({ variant: v, size: 1024 }) });
  COMPS[`icon_${v}_rounded`] = () => ({ w: 1024, h: 1024, bg: 'transparent', html: ART.appIcon({ variant: v, size: 1024, rounded: true }) });
}
// Android adaptive icon layers (108dp canvas -> 432px @4x; keep the mark in the 66dp safe zone).
COMPS.adaptive_foreground = () => ({ w: 432, h: 432, bg: 'transparent', html: `<div style="position:absolute;left:111px;top:111px;width:210px;height:210px">${ART.mark({ ring: '#fff', glyph: '#fff', spark: '#B8FFD0' })}</div>` });
COMPS.adaptive_background = () => ({ w: 432, h: 432, bg: 'linear-gradient(135deg,#22B455,#0E8540 55%,#0B4D2C)', html: '' });
COMPS.adaptive_monochrome = () => ({ w: 432, h: 432, bg: 'transparent', html: `<div style="position:absolute;left:111px;top:111px;width:210px;height:210px">${ART.mark({ ring: '#000', glyph: '#000', spark: '#000' })}</div>` });
COMPS.icon_preview_board = () => ({
  w: 1920, h: 1080, bg: '#F3F7F4', html: `<div style="position:absolute;left:120px;top:90px"><div class="mk-kicker" style="color:#0E8540;font-size:22px">App icon system</div><div class="mk-h" style="font-size:64px;margin-top:12px">One mark, every surface</div></div>
  <div style="position:absolute;left:120px;top:300px;display:flex;gap:56px;align-items:flex-end">${['primary', 'dark', 'light', 'teal', 'gold'].map(v => `<div style="text-align:center"><div style="width:220px;height:220px;border-radius:52px;overflow:hidden;box-shadow:0 20px 40px rgba(0,0,0,.15)">${ART.appIcon({ variant: v, size: 220 })}</div><div style="font:700 20px Jakarta;margin-top:18px;text-transform:capitalize">${v}${v === 'primary' ? ' (default)' : ''}</div></div>`).join('')}</div>
  <div style="position:absolute;left:120px;top:690px;display:flex;gap:40px;align-items:center">${[180, 120, 96, 72, 48, 32].map(s => `<div style="width:${s}px;height:${s}px;border-radius:${s * .23}px;overflow:hidden">${ART.appIcon({ size: s })}</div>`).join('')}
    <div style="width:180px;height:180px;border-radius:90px;overflow:hidden;margin-left:40px">${ART.appIcon({ size: 180 })}</div><div style="width:180px;height:180px;border-radius:40px;overflow:hidden;clip-path:path('M90 0C160 0 180 20 180 90S160 180 90 180 0 160 0 90 20 0 90 0Z')">${ART.appIcon({ size: 180 })}</div></div>
  <div style="position:absolute;left:120px;bottom:70px;font:500 20px Jakarta;color:#55635B">Square, rounded, circle and squircle masks · sizes from 180 px down to 32 px stay legible</div>`,
});

// Favicons / web app icons
for (const s of [16, 32, 48, 180, 192, 512]) COMPS[`favicon_${s}`] = () => ({ w: s, h: s, bg: 'transparent', html: ART.appIcon({ size: s, rounded: s < 180 ? true : false }) });

// Splash screens
COMPS.splash_android = () => ({ w: 366, h: 786, html: `<div class="screen" style="border-radius:0;width:366px;height:786px">${SCREENS.splash()}</div>` });
COMPS.splash_ios = () => ({ w: 440, h: 956, html: `<div class="screen" style="border-radius:0;width:440px;height:956px">${SCREENS.splash()}</div>` });

// ---------------------------------------------------------------------- 2. Google Play feature graphic (1024x500)
COMPS.play_feature_graphic = () => {
  const w = 1024, h = 500;
  return {
    w, h, html: `${MK.bg(w, h)}
    <div style="position:absolute;left:58px;top:92px">${MK.lockup(66, true)}</div>
    <div style="position:absolute;left:62px;top:205px;font:800 46px Sora;letter-spacing:-.02em;color:#fff;line-height:1.08">Save. Style.<br><span style="color:#7CF0A6">Share.</span></div>
    <div style="position:absolute;left:62px;top:330px;width:440px">${chips([['download', 'Status saver'], ['edit', 'Editors'], ['flame', 'Festival wishes'], ['lock', 'Private Folder']], 15)}</div>
    ${phonesRight(w, h, [{ screen: SCREENS.festival(), s: .98, x: .74, y: .1, rot: 8 }, { screen: SCREENS.home(), s: 1.0, x: .56, y: .14, rot: -4 }])}`,
  };
};

// ---------------------------------------------------------------------- 3. Website & SEO images
const landscape = (w, h, { kicker, title, sub, cta, screens, theme = 'deep', disclaimer = '', size = null, chipsList = null }) => {
  const s = size || h * .085;
  const dark = theme === 'deep';
  return {
    w, h, html: `${MK.bg(w, h, theme)}
    ${textBlock({ x: w * .07, y: h * (chipsList ? .2 : .26), wMax: w * .47, kicker, title, sub, size: s, dark, cta, disclaimer })}
    ${chipsList ? `<div style="position:absolute;left:${w * .07}px;top:${h * .74}px;width:${w * .45}px">${chips(chipsList, s * .26, dark)}</div>` : ''}
    ${phonesRight(w, h, screens)}`,
  };
};
const twoPhones = (a, b) => [{ screen: b, s: .86, x: .76, y: .2, rot: 6 }, { screen: a, s: .92, x: .56, y: .12, rot: -3 }];

COMPS.web_hero_1920x1080 = () => landscape(1920, 1080, { kicker: 'WazApp for Android', title: `Save. Style.<br>${MK.em('Share.')}`, sub: 'Save statuses from WhatsApp and WhatsApp Business, edit photos and videos, and create festival wishes in Hindi & English.', cta: 'Discover WazApp', screens: twoPhones(SCREENS.home(), SCREENS.festival()), disclaimer: MK.DISC, size: 104 });
COMPS.web_cover_1600x900 = () => landscape(1600, 900, { kicker: 'Status saver · Editor · Wishes', title: `Your statuses,<br>${MK.em('saved & styled')}`, sub: 'One app to save, edit and share.', screens: twoPhones(SCREENS.gallery({ select: [0, 1, 3] }), SCREENS.photoEditor()), size: 84, chipsList: [['download', 'Save statuses'], ['edit', 'Photo & video editor'], ['text', 'Text statuses'], ['lock', 'Private Folder']] });
COMPS.og_image_1200x630 = () => {
  const w = 1200, h = 630;
  return { w, h, html: `${MK.bg(w, h)}<div style="position:absolute;left:80px;top:96px">${MK.lockup(74, true)}</div>
    <div style="position:absolute;left:84px;top:245px;font:800 62px Sora;color:#fff;letter-spacing:-.025em;line-height:1.05">Save. Style.<br><span style="color:#7CF0A6">Share.</span></div>
    <div style="position:absolute;left:86px;top:415px;width:560px;font:500 24px Jakarta;color:rgba(255,255,255,.88);line-height:1.35">Status saver, photo & video editor, festival wishes and more.</div>
    <div class="disclaimer" style="position:absolute;left:86px;bottom:40px;font-size:14px;color:#fff">${MK.DISC}</div>
    ${phonesRight(w, h, [{ screen: SCREENS.home(), s: 1.05, x: .64, y: .1, rot: -5 }])}` };
};
COMPS.web_app_promo_banner_1200x400 = () => {
  const w = 1200, h = 400;
  return { w, h, html: `${MK.bg(w, h)}<div style="position:absolute;left:70px;top:70px">${MK.lockup(54, true)}</div>
    <div style="position:absolute;left:72px;top:170px;font:800 48px Sora;color:#fff;letter-spacing:-.02em;line-height:1.08">Save statuses. Make<br>them <span style="color:#7CF0A6">beautiful.</span></div>
    <div style="position:absolute;left:72px;top:300px;display:inline-flex;height:52px;padding:0 26px;border-radius:26px;background:#fff;color:#0B4D2C;font:800 18px Jakarta;align-items:center;gap:8px">Discover WazApp ${I('chevR', 18, '#0B4D2C', 3)}</div>
    ${phonesRight(w, h, [{ screen: SCREENS.statusMaker(), s: 1.1, x: .78, y: .14, rot: 6 }, { screen: SCREENS.home(), s: 1.15, x: .6, y: .1, rot: -4 }])}` };
};
COMPS.web_banner_728x90 = () => ({ w: 728, h: 90, html: `${MK.bg(728, 90)}<div style="position:absolute;left:22px;top:21px">${MK.lockup(36, true)}</div><div style="position:absolute;left:250px;top:27px;font:800 26px Sora;color:#fff">Save. Style. <span style="color:#7CF0A6">Share.</span></div><div style="position:absolute;right:22px;top:22px;height:46px;padding:0 20px;border-radius:23px;background:#fff;color:#0B4D2C;font:800 15px Jakarta;display:flex;align-items:center">Discover WazApp</div>` });
COMPS.web_banner_300x250 = () => ({ w: 300, h: 250, html: `${MK.bg(300, 250)}<div style="position:absolute;left:20px;top:20px">${MK.lockup(28, true)}</div><div style="position:absolute;left:20px;top:78px;font:800 23px Sora;color:#fff;line-height:1.12">Save, edit<br>&amp; share<br><span style="color:#7CF0A6">statuses</span></div><div style="position:absolute;left:20px;top:188px;height:40px;padding:0 18px;border-radius:20px;background:#fff;color:#0B4D2C;font:800 13px Jakarta;display:flex;align-items:center">Discover WazApp</div>${phonesRight(300, 250, [{ screen: SCREENS.home(), s: .95, x: .7, y: .22, rot: -6 }])}` });

// SEO feature images (1200x800) — one per topic page.
const SEO = {
  seo_status_saver: { kicker: 'WhatsApp Status Saver', title: `Save photo & video<br>${MK.em('statuses')}`, sub: 'Browse statuses by day and save one or many in a tap.', screens: twoPhones(SCREENS.statuses(), SCREENS.gallery({ select: [0, 1, 3, 5] })), disc: MK.DISC },
  seo_business_support: { kicker: 'WhatsApp Business support', title: `Business statuses,<br>${MK.em('kept separate')}`, sub: 'WazApp detects WhatsApp and WhatsApp Business and shows each one on its own card.', screens: twoPhones(SCREENS.home(), SCREENS.statuses({ app: 'biz' })), disc: MK.DISC },
  seo_photo_video_editor: { kicker: 'Photo & Video Editor', title: `Edit photos and<br>${MK.em('trim videos')}`, sub: 'Crop, filters, adjust, text and stickers. Video trim, crop, mute and captions (Android).', screens: twoPhones(SCREENS.photoEditor(), SCREENS.videoEditor()) },
  seo_festival_wishes: { kicker: 'Festival Wishes', title: `Wishes for every<br>${MK.em('occasion')}`, sub: '47 festivals and occasions with ready-to-share designs in Hindi & English.', screens: twoPhones(SCREENS.festival(), SCREENS.statusMaker()) },
  seo_daily_discover: { kicker: 'Daily Discover', title: `New status ideas<br>${MK.em('every day')}`, sub: 'Festival wishes, daily quotes, weather statuses and event statuses.', screens: twoPhones(SCREENS.discover(), SCREENS.weather()), disc: 'Weather shown is sample data for illustration.' },
  seo_private_folder: { kicker: 'Private Folder', title: `Hide what's<br>${MK.em('personal')}`, sub: 'Move media into a hidden folder that opens with your device lock. Hidden, not encrypted.', screens: twoPhones(SCREENS.privateFolder({ locked: true }), SCREENS.privateFolder()) },
  seo_storage_manager: { kicker: 'Storage Cleaner', title: `Find duplicates,<br>${MK.em('free up space')}`, sub: 'See exactly what WazApp stores and clean up safely.', screens: twoPhones(SCREENS.storage(), SCREENS.saved()) },
  seo_text_status_maker: { kicker: 'Text Status Maker', title: `Create text statuses<br>in ${MK.em('हिन्दी & English')}`, sub: '26 templates with fonts, colours and shadows. Export in 9:16.', screens: twoPhones(SCREENS.statusMaker(), SCREENS.statusMaker({ tpl: 1, lang: 'en', color: 0 })) },
};
for (const [id, o] of Object.entries(SEO)) COMPS[id] = () => landscape(1200, 800, { kicker: o.kicker, title: o.title, sub: o.sub, screens: o.screens, size: 64, disclaimer: o.disc || '' });

// ---------------------------------------------------------------------- 4. Social media templates
const post = (w, h, o) => {
  const r = MK.storeShot({ w, h, theme: o.theme || 'deep', kicker: o.kicker, title: o.title, sub: o.sub, screen: o.screen, floats: o.floats || '', disclaimer: o.disc || '', phoneScale: o.ps });
  r.html += `<div style="position:absolute;left:${w * .05}px;top:${w * .045}px;opacity:.95">${MK.lockup(w * .03, (o.theme || 'deep') === 'deep')}</div>`;
  return r;
};
const SOCIAL_POSTS = {
  ig_post_01_launch: { kicker: 'Meet WazApp', title: `Save. Style.<br>${MK.em('Share.')}`, sub: 'Statuses, editors and wishes in one app', screen: SCREENS.home(), disc: MK.DISC },
  ig_post_02_save: { theme: 'light', kicker: 'Status saver', title: `Loved that status?<br>${MK.em('Keep it.')}`, sub: 'Save one or many in a single tap', screen: SCREENS.gallery({ select: [0, 1, 3, 5] }), disc: MK.DISC },
  ig_post_03_editor: { kicker: 'Photo editor', title: `Filters, text<br>& ${MK.em('stickers')}`, sub: 'Make every photo status-ready', screen: SCREENS.photoEditor() },
  ig_post_04_festival: { theme: 'light', kicker: 'Festival wishes', title: `Wish them in<br>${MK.em('हिन्दी or English')}`, sub: 'Ready-to-share designs for 47 occasions', screen: SCREENS.festival() },
  ig_post_05_discover: { kicker: 'Daily Discover', title: `A fresh status<br>${MK.em('every day')}`, sub: 'Quotes, festivals, weather and events', screen: SCREENS.discover(), disc: 'Weather shown is sample data.' },
  ig_post_06_private: { theme: 'light', kicker: 'Private Folder', title: `Your private media,<br>${MK.em('out of sight')}`, sub: 'Opens with your fingerprint, face or screen lock', screen: SCREENS.privateFolder() },
};
for (const [id, o] of Object.entries(SOCIAL_POSTS)) COMPS[id + '_1080x1350'] = () => post(1080, 1350, { ...o, title: o.theme === 'light' ? o.title.replace(/#7CF0A6/g, '#0E8540') : o.title });
COMPS.ig_square_01_tagline_1080x1080 = () => {
  const w = 1080;
  return { w, h: w, html: `${MK.bg(w, w)}<div style="position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:40px">${MK.lockup(120, true, { stacked: true })}
    <div style="font:800 64px Sora;color:#fff;letter-spacing:-.02em">Save. <span style="color:#7CF0A6">Style.</span> <span style="color:#7CF0D0">Share.</span></div><div style="font:600 28px Jakarta;color:rgba(255,255,255,.85)">Discover WazApp</div></div>` };
};
COMPS.ig_square_02_features_1080x1080 = () => {
  const w = 1080;
  const feats = [['download', 'Save statuses', 'WhatsApp & Business'], ['image', 'Photo editor', 'Filters, text, stickers'], ['scissors', 'Video editor', 'Trim, crop, captions'], ['text', 'Status maker', 'Hindi & English'], ['flame', 'Festival wishes', '47 occasions'], ['lock', 'Private Folder', 'Device-lock protected']];
  return { w, h: w, html: `${MK.bg(w, w, 'light')}<div style="position:absolute;left:80px;top:80px">${MK.lockup(54, false)}</div><div class="mk-h" style="position:absolute;left:80px;top:190px;font-size:66px;color:#0B2A1A">Everything for your<br><span style="color:#0E8540">statuses</span></div>
    <div style="position:absolute;left:80px;right:80px;top:420px;display:grid;grid-template-columns:1fr 1fr;gap:24px">${feats.map(([i, t, s]) => `<div style="background:#fff;border-radius:28px;padding:26px;display:flex;gap:20px;align-items:center;box-shadow:0 14px 30px rgba(14,133,64,.1)"><div style="width:72px;height:72px;border-radius:22px;background:#D7F5E2;display:grid;place-items:center">${I(i, 36, '#0E8540', 2.2)}</div><div><div style="font:800 26px Sora">${t}</div><div style="font:600 19px Jakarta;color:#55635B;margin-top:4px">${s}</div></div></div>`).join('')}</div>
    <div class="disclaimer" style="position:absolute;left:0;right:0;bottom:44px;text-align:center;font-size:17px;color:#3D5446">${MK.DISC}</div>` };
};
COMPS.story_01_save_1080x1920 = () => post(1080, 1920, { kicker: 'Status saver', title: `Never lose a<br>${MK.em('status')} again`, sub: 'Swipe up to discover WazApp', screen: SCREENS.home(), disc: MK.DISC });
COMPS.story_02_festival_1080x1920 = () => post(1080, 1920, { theme: 'light', kicker: 'Festival wishes', title: `Wishes ready<br><span style="color:#0E8540">in one tap</span>`, sub: 'Hindi & English designs for every festival', screen: SCREENS.festival() });

// Reel / Shorts covers (1080x1920; key text inside the central 1080x1350 grid crop)
const cover = (title, sub, screen, badge) => () => {
  const w = 1080, h = 1920;
  return { w, h, html: `${MK.bg(w, h)}
    ${phone(screen, { x: 250, y: 760, scale: 1.48, rotate: -6 })}
    <div style="position:absolute;left:0;right:0;top:300px;text-align:center;color:#fff">
      <div style="display:inline-block;padding:12px 26px;border-radius:30px;background:#25D366;color:#06241A;font:800 30px Jakarta;letter-spacing:.06em">${badge}</div>
      <div class="mk-h" style="font-size:104px;margin-top:30px">${title}</div><div class="mk-sub" style="font-size:38px;margin-top:20px;opacity:.9">${sub}</div></div>
    <div style="position:absolute;left:0;right:0;top:110px;display:flex;justify-content:center">${MK.lockup(54, true)}</div>` };
};
COMPS.reel_cover_15s = cover(`Save. Style.<br><span style="color:#7CF0A6">Share.</span>`, 'WazApp in 15 seconds', SCREENS.home(), 'NEW APP');
COMPS.reel_cover_main = cover(`11 things<br><span style="color:#7CF0A6">WazApp</span> can do`, 'Statuses, editors, wishes & more', SCREENS.gallery({ select: [0, 1, 3, 5] }), 'FULL TOUR');
COMPS.reel_cover_festival = cover(`Festival wishes<br><span style="color:#7CF0A6">in one tap</span>`, 'Hindi & English designs', SCREENS.festival(), 'FESTIVE');

// YouTube thumbnails (1280x720) and channel banner (2560x1440, safe area 1546x423 centred)
const thumb = (title, badge, screens) => () => {
  const w = 1280, h = 720;
  return { w, h, html: `${MK.bg(w, h)}<div style="position:absolute;left:64px;top:60px">${MK.lockup(50, true)}</div>
    <div style="position:absolute;left:64px;top:170px;padding:10px 22px;border-radius:24px;background:#25D366;color:#06241A;font:800 26px Jakarta">${badge}</div>
    <div class="mk-h" style="position:absolute;left:64px;top:250px;width:600px;font-size:80px;color:#fff">${title}</div>
    ${phonesRight(w, h, screens)}` };
};
COMPS.yt_thumbnail_main_1280x720 = thumb(`Save. Style.<br><span style="color:#7CF0A6">Share.</span>`, 'APP TOUR', twoPhones(SCREENS.home(), SCREENS.festival()));
COMPS.yt_thumbnail_60s_1280x720 = thumb(`Everything<br><span style="color:#7CF0A6">WazApp</span> does`, '60-SECOND TOUR', twoPhones(SCREENS.photoEditor(), SCREENS.discover()));
COMPS.yt_channel_banner_2560x1440 = () => {
  const w = 2560, h = 1440;
  return { w, h, html: `${MK.bg(w, h)}<div style="position:absolute;left:507px;top:508px;width:1546px;height:423px;display:flex;align-items:center;justify-content:space-between">
    ${MK.lockup(120, true, { tagline: true })}<div style="font:700 40px Jakarta;color:#fff;text-align:right;line-height:1.4">Status saver · Photo & video editor<br><span style="color:#7CF0A6">Festival wishes · Daily Discover</span></div></div>` };
};
COMPS.fb_cover_1640x624 = () => {
  const w = 1640, h = 624;
  return { w, h, html: `${MK.bg(w, h)}<div style="position:absolute;left:120px;top:150px">${MK.lockup(96, true, { tagline: true })}</div>${phonesRight(w, h, [{ screen: SCREENS.festival(), s: .92, x: .79, y: .18, rot: 6 }, { screen: SCREENS.home(), s: .98, x: .64, y: .1, rot: -4 }])}` };
};

// ---------------------------------------------------------------------- 5. Brand guideline boards (1920x1080 pages -> PDF)
const page = (n, kicker, title, body, theme = 'light') => ({
  w: 1920, h: 1080, html: `${theme === 'deep' ? MK.bg(1920, 1080) : '<div style="position:absolute;inset:0;background:#F7FAF8"></div>'}
  <div style="position:absolute;left:110px;top:90px;color:${theme === 'deep' ? '#fff' : '#0B2A1A'}"><div class="mk-kicker" style="font-size:20px;color:${theme === 'deep' ? '#7CF0A6' : '#0E8540'}">${String(n).padStart(2, '0')} · ${kicker}</div><div class="mk-h" style="font-size:60px;margin-top:14px">${title}</div></div>
  ${body}
  <div style="position:absolute;right:110px;bottom:56px;opacity:.6">${MK.lockup(26, theme === 'deep')}</div>`,
});
const SW = [['Deep Forest', '#0B4D2C', 'Hero backgrounds, splash, headlines'], ['Emerald', '#0E8540', 'Primary — buttons, selected states (AA on white)'], ['Fresh Green', '#22B455', 'Gradient light end'], ['Status Accent', '#25D366', 'Rings, checks, highlights — never for body text'], ['Teal', '#12A884', 'Secondary accent, Business source'], ['Mint', '#D7F5E2', 'Containers, chips, icon tiles'], ['Surface', '#F3F7F4', 'App background'], ['Ink', '#14201A', 'Body text'], ['Muted', '#55635B', 'Secondary text'], ['Premium Gold', '#F2A900', 'Premium surfaces only']];

COMPS.guide_01_cover = () => ({ w: 1920, h: 1080, html: `${MK.bg(1920, 1080)}<div style="position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:40px">${MK.lockup(150, true, { stacked: true, tagline: true })}<div class="mk-kicker" style="color:#7CF0A6;font-size:24px;margin-top:30px">Brand guidelines · v1.0 · November 2026</div></div>` });
COMPS.guide_02_story = () => page(2, 'Brand story', 'Save. Style. Share.', `
  <div style="position:absolute;left:110px;top:300px;width:820px;font:500 27px/1.55 Jakarta;color:#2C3A33">WazApp helps people keep the statuses they love, make them their own and share them again — quickly, privately and beautifully.<br><br><b>Personality:</b> friendly, fresh, fast, trustworthy.<br><b>Voice:</b> short, warm, plain English (and हिन्दी where it helps). Never hype features that don't exist.</div>
  <div style="position:absolute;left:1030px;top:290px;display:flex;flex-direction:column;gap:26px">${[['download', 'Save', 'Keep statuses from WhatsApp and WhatsApp Business.'], ['sparkle', 'Style', 'Edit photos and videos, make text statuses and festival wishes.'], ['share', 'Share', 'Post your creation back as a status in a tap.']].map(([i, t, d]) => `<div style="display:flex;gap:26px;align-items:center;background:#fff;border-radius:28px;padding:28px 34px;width:780px;box-shadow:0 14px 30px rgba(14,133,64,.08)"><div style="width:84px;height:84px;border-radius:26px;background:var(--grad-hero);display:grid;place-items:center">${I(i, 40, '#fff', 2.2)}</div><div><div style="font:800 34px Sora">${t}.</div><div style="font:500 21px Jakarta;color:#55635B;margin-top:4px">${d}</div></div></div>`).join('')}</div>`);
COMPS.guide_03_logo = () => page(3, 'Logo', 'The status-ring mark', `
  <div style="position:absolute;left:110px;top:270px;width:520px;height:520px;background:#fff;border-radius:40px;display:grid;place-items:center;box-shadow:0 14px 30px rgba(0,0,0,.06)"><div style="width:380px;height:380px">${ART.mark()}</div></div>
  <div style="position:absolute;left:700px;top:280px;width:1100px;font:500 24px/1.55 Jakarta;color:#2C3A33">
  <b>Status ring</b> — five segments, like a story ring, drawn in the emerald-to-teal gradient.<br>
  <b>Save arrow + tray</b> — the core promise: keep what you love.<br>
  <b>Sparkle</b> — sits in the open segment: style and creativity.<br><br>
  The mark is original artwork. It deliberately avoids chat bubbles, phone handsets and the green-bubble shape of any messaging brand.</div>
  <div style="position:absolute;left:700px;top:640px;display:flex;gap:28px">
    <div style="width:520px;height:200px;background:#fff;border-radius:28px;display:grid;place-items:center">${MK.lockup(70, false)}</div>
    <div style="width:520px;height:200px;background:#0B4D2C;border-radius:28px;display:grid;place-items:center">${MK.lockup(70, true)}</div></div>`);
COMPS.guide_04_clearspace = () => page(4, 'Logo usage', 'Clear space & minimum size', `
  <div style="position:absolute;left:110px;top:280px;width:900px;height:460px;background:#fff;border-radius:32px">
    <div style="position:absolute;left:150px;top:130px;border:2px dashed #25D366;padding:60px">${MK.lockup(90, false)}</div>
    <div style="position:absolute;left:150px;top:130px;width:60px;height:60px;background:rgba(37,211,102,.15);display:grid;place-items:center;font:800 22px Sora;color:#0E8540">x</div>
    <div style="position:absolute;left:40px;bottom:30px;font:600 18px Jakarta;color:#55635B">x = height of the ring stroke gap ≈ ½ of the mark height. Keep this space free on all sides.</div></div>
  <div style="position:absolute;left:1080px;top:290px;font:500 23px/1.6 Jakarta;color:#2C3A33;width:720px">
  <b>Minimum sizes</b><br>Mark alone: 24 px / 6 mm<br>Horizontal lockup: 96 px wide / 25 mm<br>App icon: 32 px (favicon) and up<br><br>
  <b>Backgrounds</b><br>Light logo on white, mint or light photos.<br>Dark (white) logo on Deep Forest, Emerald or dark photos.<br>Use the single-colour mark when printing in one colour.</div>
  <div style="position:absolute;left:1080px;top:780px;display:flex;gap:30px;align-items:flex-end">${[96, 64, 40, 24].map(s => `<div style="width:${s}px;height:${s}px">${ART.mark()}</div>`).join('')}</div>`);
COMPS.guide_05_dont = () => {
  const box = (inner, label, ok) => `<div style="width:380px"><div style="height:220px;border-radius:24px;background:#fff;display:grid;place-items:center;position:relative;overflow:hidden">${inner}<div style="position:absolute;top:14px;right:14px;width:40px;height:40px;border-radius:20px;background:${ok ? '#0E8540' : '#DC2626'};display:grid;place-items:center">${I(ok ? 'check' : 'x', 22, '#fff', 3)}</div></div><div style="font:600 19px Jakarta;margin-top:12px;color:#2C3A33">${label}</div></div>`;
  return page(5, "Do's & don'ts", 'Keep the mark intact', `<div style="position:absolute;left:110px;top:270px;display:grid;grid-template-columns:repeat(4,380px);gap:36px 40px">
    ${box(MK.lockup(54, false), 'Use the supplied artwork', true)}
    ${box(`<div style="background:#0B4D2C;position:absolute;inset:0;display:grid;place-items:center">${MK.lockup(54, true)}</div>`, 'White version on dark green', true)}
    ${box(`<div style="transform:scaleX(1.5)">${MK.lockup(44, false)}</div>`, "Don't stretch or squash", false)}
    ${box(`<div style="filter:hue-rotate(160deg)">${MK.lockup(54, false)}</div>`, "Don't recolour outside the palette", false)}
    ${box(`<div style="transform:rotate(-14deg)">${MK.lockup(54, false)}</div>`, "Don't rotate", false)}
    ${box(`<div style="width:120px;height:120px;border-radius:30px 30px 30px 6px;background:#25D366;display:grid;place-items:center"><div style="width:76px;height:76px">${ART.mark({ ring: '#fff', glyph: '#fff', spark: '#fff' })}</div></div>`, "Don't place it in a chat bubble", false)}
    ${box(`<div style="position:absolute;inset:0">${ART.scene('flowers')}</div>${MK.lockup(54, false)}`, "Don't use on busy images", false)}
    ${box(`<div style="font:800 40px Sora;color:#0E8540">WazApp</div><div style="font:700 15px Jakarta;color:#55635B;position:absolute;bottom:30px">by WhatsApp ✕</div>`, "Never imply WhatsApp/Meta affiliation", false)}
  </div>`);
};
COMPS.guide_06_colour = () => page(6, 'Colour', 'Emerald, teal and fresh light', `<div style="position:absolute;left:110px;top:270px;display:grid;grid-template-columns:repeat(5,320px);gap:30px">${SW.map(([n, c, u]) => `<div style="background:#fff;border-radius:26px;overflow:hidden;box-shadow:0 10px 24px rgba(0,0,0,.05)"><div style="height:170px;background:${c};${c === '#F3F7F4' ? 'border-bottom:1px solid #D3DDD7' : ''}"></div><div style="padding:18px 20px"><div style="font:800 21px Sora">${n}</div><div style="font:700 17px Jakarta;color:#0E8540;margin-top:2px">${c}</div><div style="font:500 14px/1.4 Jakarta;color:#55635B;margin-top:6px;height:40px">${u}</div></div></div>`).join('')}</div>
  <div style="position:absolute;left:110px;top:910px;display:flex;gap:24px">${[['Brand gradient', 'linear-gradient(135deg,#3DDC6E,#0E8540)'], ['Hero gradient', 'linear-gradient(135deg,#22B455,#0E8540)'], ['Splash gradient', 'linear-gradient(160deg,#0E8540,#0B4D2C 70%,#073821)'], ['Teal gradient', 'linear-gradient(135deg,#14A37A,#0B6E52)'], ['Premium gradient', 'linear-gradient(135deg,#FFD36B,#F2A900)']].map(([n, g]) => `<div style="width:316px;height:80px;border-radius:20px;background:${g};display:flex;align-items:center;padding-left:22px;font:800 17px Jakarta;color:${n.startsWith('Premium') ? '#5A3D00' : '#fff'}">${n}</div>`).join('')}</div>`);
COMPS.guide_07_type = () => page(7, 'Typography', 'Sora + Plus Jakarta Sans', `
  <div style="position:absolute;left:110px;top:270px;width:820px;background:#fff;border-radius:32px;padding:44px">
    <div style="font:700 18px Jakarta;color:#0E8540">DISPLAY · Sora ExtraBold 800</div><div style="font:800 120px Sora;letter-spacing:-.03em;line-height:1.05;margin-top:10px">Aa Gg 29°</div>
    <div style="font:800 46px Sora;letter-spacing:-.02em;margin-top:14px">Save. Style. Share.</div>
    <div style="font:500 18px/1.5 Jakarta;color:#55635B;margin-top:16px">Headlines, titles, big numbers. Tracking −2% to −3%. Line height 1.05–1.15.</div></div>
  <div style="position:absolute;left:990px;top:270px;width:820px;background:#fff;border-radius:32px;padding:44px">
    <div style="font:700 18px Jakarta;color:#0E8540">TEXT · Plus Jakarta Sans 500 / 700 / 800</div><div style="font:600 64px Jakarta;line-height:1.1;margin-top:10px">Aa Bb Cc 123</div>
    <div style="font:500 22px/1.55 Jakarta;margin-top:16px">Body copy, captions and UI labels. Clean and readable at small sizes, friendly at large ones.</div>
    <div style="font:700 18px Jakarta;color:#0E8540;margin-top:26px">DEVANAGARI · Hind 400 / 700</div><div class="hind" style="font-size:44px;font-weight:700;margin-top:6px">सुप्रभात · शुभ दीपावली</div></div>
  <div style="position:absolute;left:110px;top:840px;font:500 20px Jakarta;color:#55635B">All fonts are SIL Open Font License (OFL) and already bundled with the app. Festival accents: Rozha One, Pacifico, Kalam.</div>`);
COMPS.guide_08_ui = () => page(8, 'Visual language', 'Rings, rounded cards, real product', `
  <div style="position:absolute;left:110px;top:270px;width:560px;font:500 22px/1.6 Jakarta;color:#2C3A33">
  • The <b>segmented status ring</b> is our signature: use it around avatars, thumbnails and as large background arcs at 8–12% opacity.<br>
  • Cards: 16–24 px radius, white on mint surface, soft green shadow.<br>
  • Show <b>real WazApp screens</b> in phone frames — no fake features.<br>
  • Sample photos are original flat illustrations; never use people's real photos or chats.<br>
  • Sample weather and notifications must be labelled “Sample”.</div>
  ${phone(SCREENS.statuses(), { x: 760, y: 250, scale: .95 })}${phone(SCREENS.home(), { x: 1180, y: 250, scale: .95 })}
  <div style="position:absolute;left:1590px;top:300px;display:flex;flex-direction:column;gap:30px">${[3, 5, 8].map(n => `<div style="position:relative;width:150px;height:150px;padding:10px">${ART.ringSvg(n, '#25D366', 4)}<div class="thumb" style="width:130px;height:130px;border-radius:65px">${ART.scene(['sunset', 'mountains', 'flowers'][n % 3])}</div></div>`).join('')}</div>`);
COMPS.guide_09_icon = () => { const b = COMPS.icon_preview_board(); return page(9, 'App icon', 'Icon variations', b.html.replace(/<div style="position:absolute;left:120px;top:90px">[\s\S]*?<\/div><\/div>/, '').replace('top:300px', 'top:280px')); };
COMPS.guide_10_voice = () => page(10, 'Copy & compliance', 'Honest, short, friendly', `
  <div style="position:absolute;left:110px;top:270px;display:grid;grid-template-columns:1fr 1fr;gap:40px;width:1700px">
  <div style="background:#fff;border-radius:28px;padding:36px;font:500 22px/1.6 Jakarta;color:#2C3A33"><div style="font:800 26px Sora;color:#0E8540;margin-bottom:12px">✓ Say</div>“Save statuses from WhatsApp and WhatsApp Business.”<br>“Statuses are grouped by day.”<br>“Private Folder hides your media and opens with your device lock.”<br>“Premium (coming soon) removes ads.”<br>“Sample weather shown.”</div>
  <div style="background:#fff;border-radius:28px;padding:36px;font:500 22px/1.6 Jakarta;color:#2C3A33"><div style="font:800 26px Sora;color:#DC2626;margin-bottom:12px">✕ Don't say</div>“Official WhatsApp app” / any Meta endorsement<br>“See statuses by contact” (not supported)<br>“Encrypted vault” (the folder is hidden, not encrypted)<br>“Video editor on iPhone” (Android only today)<br>“Live events near you” (no verified source yet)</div></div>
  <div style="position:absolute;left:110px;top:860px;width:1700px;font:600 20px/1.5 Jakarta;color:#55635B">Required line wherever WhatsApp is named: <span style="color:#0B2A1A">“${MK.DISC}”</span> Weather credit inside the app: “Powered by WeatherAPI.com”.</div>`);
