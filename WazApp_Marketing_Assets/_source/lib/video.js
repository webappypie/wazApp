// WazApp promo video timeline. Deterministic: VIDEO.frame(t) renders the exact frame for time t (s).
// Cuts: c15 (15 s), main (~44 s), long (~60 s). Formats: v = 1080x1920 (Reels/Shorts), h = 1920x1080 (YouTube).
const VIDEO = (() => {
  const I = ART.icon;
  const clamp = (x, a = 0, b = 1) => Math.max(a, Math.min(b, x));
  const ease = (x) => 1 - Math.pow(1 - clamp(x), 3);              // easeOutCubic
  const easeIO = (x) => { x = clamp(x); return x < .5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2; };
  const back = (x) => { x = clamp(x); const c1 = 1.70158, c3 = c1 + 1; return 1 + c3 * Math.pow(x - 1, 3) + c1 * Math.pow(x - 1, 2); };
  const seg = (t, a, d) => clamp((t - a) / d);
  const em = (s) => `<span style="color:#7CF0A6">${s}</span>`;

  let FMT = 'v', W = 1080, H = 1920;
  const V = () => FMT === 'v';

  // ---------------------------------------------------------------- background (continuous across scenes)
  function background(T) {
    const m = Math.max(W, H);
    const r1 = T * 6, r2 = -T * 4;
    return `<div style="position:absolute;inset:0;background:linear-gradient(160deg,#0E8540 0%,#0B4D2C 55%,#062E1A 100%)"></div>
      <div style="position:absolute;left:${W * .55 + Math.sin(T * .4) * 40}px;top:${-m * .2}px;width:${m * .9}px;height:${m * .9}px;border-radius:50%;background:radial-gradient(circle,rgba(37,211,102,.32),transparent 62%)"></div>
      <div style="position:absolute;left:${-m * .35 + Math.cos(T * .3) * 40}px;top:${H * .5}px;width:${m * .9}px;height:${m * .9}px;border-radius:50%;background:radial-gradient(circle,rgba(18,168,132,.32),transparent 62%)"></div>
      <div style="position:absolute;left:${W * .58}px;top:${-m * .1}px;transform:rotate(${r1}deg)">${ART.bgRing(m * .62, 'rgba(255,255,255,.10)', 1, 7)}</div>
      <div style="position:absolute;left:${-m * .22}px;top:${H * .6}px;transform:rotate(${r2}deg)">${ART.bgRing(m * .5, 'rgba(255,255,255,.08)', 1, 5)}</div>`;
  }

  // ---------------------------------------------------------------- kinetic text
  function words(html, t, start, { stagger = .07, dur = .45, dy = 40 } = {}) {
    // Splits on spaces outside tags; each word slides up + fades.
    const parts = [];
    for (const m of html.matchAll(/<span style="([^"]*)">(.*?)<\/span>|<br>|[^\s<]+/g)) {
      if (m[1] !== undefined) m[2].split(/\s+/).filter(Boolean).forEach(w => parts.push(`<span style="${m[1]}">${w}</span>`));
      else parts.push(m[0]);
    }
    let i = 0;
    return parts.map(p => {
      if (p === '<br>') return '<br>';
      const k = ease(seg(t, start + i++ * stagger, dur));
      return `<span style="display:inline-block;opacity:${k};transform:translateY(${(1 - k) * dy}px);margin-right:.24em">${p}</span>`;
    }).join('');
  }
  function caption(t, cap, out) {
    const { kicker, title, sub } = cap;
    const v = V();
    const fs = (v ? 96 : 92) * (cap.fs || 1);
    const kk = ease(seg(t, .05, .35)), sk = ease(seg(t, .55, .5));
    const box = v ? `left:70px;right:70px;top:${230}px;text-align:center` : `left:150px;width:820px;top:${300}px;text-align:left`;
    return `<div style="position:absolute;${box};color:#fff;opacity:${1 - out}">
      <div class="mk-kicker" style="font-size:${v ? 30 : 28}px;color:#7CF0A6;opacity:${kk};transform:translateY(${(1 - kk) * 20}px)">${kicker}</div>
      <div class="mk-h" style="font-size:${fs}px;margin-top:22px">${words(title, t, .15)}</div>
      ${sub ? `<div class="mk-sub" style="font-size:${v ? 40 : 38}px;margin-top:26px;opacity:${sk * .9};transform:translateY(${(1 - sk) * 16}px)">${sub}</div>` : ''}
    </div>`;
  }
  function chip(t, at, x, y, html, { dark = false, s = 1.6 } = {}) {
    const k = back(seg(t, at, .45)); if (k <= 0) return '';
    return `<div style="position:absolute;left:${x}px;top:${y}px;transform:scale(${s * clamp(k, 0, 2)});transform-origin:center;opacity:${clamp(seg(t, at, .2))};background:${dark ? '#0B2A1A' : '#fff'};color:${dark ? '#fff' : '#14201A'};border-radius:22px;padding:14px 20px;display:flex;align-items:center;gap:12px;font:800 20px Jakarta;box-shadow:0 20px 50px rgba(0,30,15,.3);white-space:nowrap">${html}</div>`;
  }
  const ic = (name, color = '#0E8540') => `<div style="width:42px;height:42px;border-radius:13px;background:${color}1A;display:grid;place-items:center">${I(name, 24, color, 2.4)}</div>`;

  // ---------------------------------------------------------------- phone placement
  function phoneAt(t, dur, screen, { enter = true } = {}) {
    const v = V();
    const s = v ? 1.48 : 1.13;
    const x = v ? (W - 392 * s) / 2 : 1160, y = v ? 640 : 70;
    const k = enter ? ease(seg(t, 0, .6)) : 1;
    const out = easeIO(seg(t, dur - .35, .35));
    const float = Math.sin(t * 1.6) * 6;
    return `<div style="position:absolute;left:0;top:0;opacity:${k * (1 - out)};transform:translateY(${(1 - k) * 160 + float - out * 60}px)">${phone(screen, { x, y, scale: s, rotate: v ? 0 : -2 })}</div>`;
  }
  // canvas coords of a point on the phone screen (for callouts)
  function onPhone(px, py) {
    const v = V(); const s = v ? 1.48 : 1.13;
    const x = v ? (W - 392 * s) / 2 : 1160, y = v ? 640 : 70;
    return [x + (13 + px) * s, y + (13 + py) * s];
  }

  // ---------------------------------------------------------------- scenes
  // Each: (t, dur) => html. Text + phone + callouts.
  const feature = (cap, screenFn, extras = () => '') => (t, dur) => {
    const out = easeIO(seg(t, dur - .35, .35));
    return caption(t, cap, out) + phoneAt(t, dur, screenFn(t)) + `<div style="opacity:${1 - out}">${extras(t)}</div>`;
  };
  const side = (vx, hx) => V() ? vx : hx;

  const S = {
    intro: (t, dur) => {
      const v = V();
      const ms = v ? 380 : 300;
      const ring = easeIO(seg(t, .1, 1.1)), arrow = ease(seg(t, .9, .5)), spark = back(seg(t, 1.25, .45));
      const wk = ease(seg(t, 1.35, .6));
      const out = easeIO(seg(t, dur - .35, .35));
      const tag = ['Save.', 'Style.', 'Share.'].map((w, i) => { const k = back(seg(t, 1.8 + i * .28, .4)); return `<span style="display:inline-block;opacity:${clamp(k)};transform:scale(${.6 + .4 * clamp(k, 0, 1.2)});margin:0 .18em;color:${['#fff', '#7CF0A6', '#7CF0D0'][i]}">${w}</span>`; }).join('');
      const scale = 1 + seg(t, 0, dur) * .04;
      return `<div style="position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;opacity:${1 - out};transform:scale(${scale})">
        <div style="width:${ms}px;height:${ms}px;filter:drop-shadow(0 20px 50px rgba(0,0,0,.25))">${ART.mark({ ring: '#fff', glyph: '#fff', spark: '#7CF0A6', progress: ring, arrow, sparkle: clamp(spark, 0, 1.3) })}</div>
        <div style="font:800 ${v ? 150 : 140}px Sora;letter-spacing:-.03em;color:#fff;margin-top:${v ? 40 : 20}px;opacity:${wk};transform:translateY(${(1 - wk) * 40}px)">Waz<span style="color:#5BD98A">App</span></div>
        <div style="font:800 ${v ? 64 : 58}px Sora;margin-top:${v ? 26 : 14}px">${tag}</div></div>`;
    },
    hook: (t, dur) => {
      const v = V(); const out = easeIO(seg(t, dur - .3, .3));
      return `<div style="position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;color:#fff;opacity:${1 - out};padding:0 80px">
        <div class="mk-h" style="font-size:${v ? 120 : 120}px">${words('Loved that status?', t, .05, { stagger: .1, dy: 60 })}</div>
        <div class="mk-h" style="font-size:${v ? 96 : 96}px;margin-top:40px">${words(`${em('Keep it.')} ${em('Style it.')} ${em('Share it.')}`, t, .7, { stagger: .13, dy: 50 })}</div></div>`;
    },
    sources: feature({ kicker: 'Works with both', title: `WhatsApp &<br>${em('WhatsApp Business')}`, sub: 'Detected automatically, each on its own card', fs: V() ? .78 : 1 },
      (t) => SCREENS.home({ cardsIn: [back(seg(t, .7, .5)), back(seg(t, 1.0, .5))].map(x => clamp(x, 0, 1.08)), pressed: t > 2.2 ? 'wa' : null }),
      (t) => { const [x1, y1] = onPhone(10, 115); const [x2, y2] = onPhone(200, 115); return chip(t, 1.2, side(x1 - 60, x1 - 260), side(y1 + 200, y1 - 120), ic('check') + 'WhatsApp') + chip(t, 1.5, side(x2 - 60, x2 + 40), side(y2 + 200, y2 - 120), ic('check', '#0B6E52') + 'WA Business'); }),
    detect: feature({ kicker: 'Automatic detection', title: `Finds your<br>${em('installed apps')}`, sub: 'Only one installed? You see just that one.' },
      (t) => SCREENS.home({ single: true }), (t) => { const [x, y] = onPhone(150, 120); return chip(t, 1.0, x, y - 110, ic('sparkle') + 'Detected'); }),
    browse: feature({ kicker: 'Browse', title: `Statuses,<br>${em('sorted by day')}`, sub: 'Today, yesterday and earlier — new ones stand out' },
      (t) => SCREENS.statuses({ highlight: t < 1.1 ? -1 : t < 2 ? 0 : 1 }),
      (t) => { const [x, y] = onPhone(230, 300); return chip(t, 1.2, side(x - 60, x + 40), y, ic('sparkle') + '3 new today'); }),
    save: feature({ kicker: 'One-tap saving', title: `Pick many.<br>${em('Save at once.')}`, sub: 'Photos and videos, saved to your library' },
      (t) => {
        const order = [0, 1, 3, 5]; const n = order.filter((_, i) => t > .6 + i * .35).length;
        if (t < 2.3) return SCREENS.gallery({ select: order.slice(0, n) });
        if (t < 3.0) return SCREENS.gallery({ select: order, saving: [Math.min(4, 1 + Math.floor((t - 2.3) / .18)), 4] });
        return SCREENS.gallery({ toast: '4 statuses saved' });
      },
      (t) => { const [x, y] = onPhone(70, 700); return t > 3.0 ? chip(t, 3.0, side(x - 40, x - 330), side(y - 330, y - 200), ic('download') + 'Saved!', { dark: true }) : ''; }),
    photo: feature({ kicker: 'Photo editor', title: `Filters, text<br>${em('& stickers')}`, sub: 'Crop, adjust and 8 filters — originals stay untouched' },
      (t) => { const seq = ['Original', 'Vivid', 'Warm', 'Mono', 'Vivid']; const f = seq[Math.min(seq.length - 1, Math.floor(t / .65))]; return SCREENS.photoEditor({ filter: f, text: t > 1.9, textScale: clamp(back(seg(t, 1.9, .5)), 0, 1.2) }); },
      (t) => { const [x, y] = onPhone(250, 470); return chip(t, .7, side(x - 20, x + 60), y, ic('sparkle') + 'Filters') + chip(t, 2.0, side(onPhone(0, 0)[0] - 60, onPhone(0, 0)[0] - 260), onPhone(0, 160)[1], ic('text') + 'Add text'); }),
    video: feature({ kicker: 'Video editor · Android', title: `Trim, crop<br>& ${em('add captions')}`, sub: 'Mute audio, add text and stickers, save as MP4' },
      (t) => SCREENS.videoEditor({ start: .12 * ease(seg(t, .5, .9)), end: 1 - .22 * ease(seg(t, .7, .9)), head: .12 + (t / 3.6) * .66, muted: t > 2.4 }),
      (t) => { const [x, y] = onPhone(230, 560); return chip(t, 1.4, side(x - 40, x + 60), y - 40, ic('scissors') + 'Trimmed to 0:15'); }),
    festival: feature({ kicker: 'Festival wishes', title: `Wishes for every<br>${em('festival')}`, sub: 'Ready-to-share designs in Hindi & English' },
      (t) => SCREENS.festival({ occasion: t < 1.6 ? 'Diwali' : 'Diwali' }),
      (t) => { const [x, y] = onPhone(230, 190); return chip(t, 1.0, side(x - 40, x + 60), y, ic('flame', '#B45309') + '47 occasions'); }),
    maker: feature({ kicker: 'Text status maker', title: `Write it in<br>${em('English or हिन्दी')}`, sub: 'Templates, fonts and colours. Export in 9:16.' },
      (t) => SCREENS.statusMaker({ lang: t < 1.3 ? 'en' : 'hi', tpl: t < 1.3 ? 1 : 4, color: t < 1.3 ? 0 : 1 }), () => ''),
    discover: feature({ kicker: 'Daily Discover', title: `Fresh status ideas<br>${em('every day')}`, sub: 'Festivals, daily quotes, weather and events' },
      (t) => SCREENS.discover(), (t) => { const [x, y] = onPhone(40, 520); return chip(t, 1.2, side(x - 90, x - 300), y, ic('quote') + 'Daily quotes'); }),
    weather: feature({ kicker: 'Weather status', title: `Turn the weather<br>into a ${em('status')}`, sub: 'Choose your city · sample data shown' },
      (t) => SCREENS.weather({ tpl: t < 1.5 ? 0 : 1 }), () => ''),
    events: feature({ kicker: 'Event status', title: `Invite friends<br>${em('in style')}`, sub: 'Make a status for your own party, puja or meetup' },
      (t) => SCREENS.events(), () => ''),
    priv: feature({ kicker: 'Private Folder', title: `Keep private media<br>${em('hidden')}`, sub: 'Opens with your fingerprint, face or screen lock', fs: V() ? .8 : 1 },
      (t) => t < 1.6 ? SCREENS.privateFolder({ locked: true, unlocking: seg(t, 1.0, .5) }) : SCREENS.privateFolder(),
      (t) => { const [x, y] = onPhone(240, 330); return chip(t, .9, side(x - 60, x + 60), y, ic('fingerprint') + 'Device lock'); }),
    storage: feature({ kicker: 'Storage cleaner', title: `Free up space,<br>${em('safely')}`, sub: 'Large files and duplicates — you decide what goes' },
      (t) => SCREENS.storage({ progress: ease(seg(t, .4, 1.2)), cleaned: t > 2.1 }),
      (t) => { const [x, y] = onPhone(220, 260); return t > 2.1 ? chip(t, 2.1, side(x - 40, x + 60), y, ic('check') + '48 MB freed') : ''; }),
    saved: feature({ kicker: 'Your library', title: `All your saves,<br>${em('organised')}`, sub: 'Favourites, filters, search and import' },
      (t) => SCREENS.saved({ filter: t < 1.3 ? 'All' : 'Favourites' }), () => ''),
    viewer: feature({ kicker: 'Preview first', title: `Watch, then<br>${em('save or share')}`, sub: 'Full-screen photo and video viewer' },
      (t) => SCREENS.videoViewer({ t: .1 + t / 3 * .6 }), () => ''),
    notify: feature({ kicker: 'Stay in the loop', title: `Tips and<br>${em('new designs')}`, sub: 'An inbox for news from the WazApp team' },
      (t) => SCREENS.notifications(), () => ''),
    settings: feature({ kicker: 'Privacy first', title: `You stay<br>${em('in control')}`, sub: 'Clear permissions, app lock and themes' },
      (t) => SCREENS.settings(), () => ''),
    premium: feature({ kicker: 'Premium · coming soon', title: `Go ${em('ad-free')}`, sub: 'A one-time upgrade that removes all ads' },
      (t) => SCREENS.premium(), (t) => { const [x, y] = onPhone(110, 230); return chip(t, .9, side(x - 30, x - 330), side(y - 40, y), ic('crown', '#B45309') + 'Coming soon'); }),
    outro: (t, dur) => {
      const v = V();
      const ring = easeIO(seg(t, 0, 1)), arrow = ease(seg(t, .7, .4)), spark = back(seg(t, 1.0, .4));
      const wk = ease(seg(t, .9, .5)), tk = ease(seg(t, 1.3, .5)), ck = back(seg(t, 1.7, .5)), dk = ease(seg(t, 2.1, .5));
      const pulse = 1 + Math.max(0, Math.sin((t - 2.2) * 4)) * .03 * (t > 2.2 ? 1 : 0);
      return `<div style="position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;color:#fff">
        <div style="width:${v ? 300 : 230}px;height:${v ? 300 : 230}px">${ART.mark({ ring: '#fff', glyph: '#fff', spark: '#7CF0A6', progress: ring, arrow, sparkle: clamp(spark, 0, 1.3) })}</div>
        <div style="font:800 ${v ? 140 : 120}px Sora;letter-spacing:-.03em;margin-top:24px;opacity:${wk};transform:translateY(${(1 - wk) * 30}px)">Waz<span style="color:#5BD98A">App</span></div>
        <div style="font:800 ${v ? 58 : 52}px Sora;margin-top:14px;opacity:${tk}">Save. <span style="color:#7CF0A6">Style.</span> <span style="color:#7CF0D0">Share.</span></div>
        <div style="margin-top:${v ? 70 : 46}px;height:${v ? 110 : 96}px;padding:0 ${v ? 60 : 54}px;border-radius:60px;background:#fff;color:#0B4D2C;font:800 ${v ? 44 : 38}px Jakarta;display:flex;align-items:center;gap:14px;opacity:${clamp(ck)};transform:scale(${clamp(ck, 0, 1.1) * pulse});box-shadow:0 20px 50px rgba(0,0,0,.25)">Discover WazApp ${I('chevR', v ? 40 : 34, '#0B4D2C', 3)}</div>
        <div class="disclaimer" style="margin-top:${v ? 70 : 40}px;font-size:${v ? 24 : 20}px;opacity:${dk * .75};padding:0 60px">${MK.DISC}<br>Sample content shown for illustration. Features vary by device and OS.</div></div>`;
    },
  };

  const CUTS = {
    c15: [['intro', 2.3], ['sources', 2.6], ['save', 3.4], ['photo', 2.3], ['festival', 2.0], ['outro', 2.4]],
    main: [['intro', 3.0], ['hook', 2.0], ['sources', 3.2], ['browse', 2.8], ['save', 3.8], ['photo', 3.6], ['video', 3.4], ['festival', 3.0], ['maker', 2.6], ['discover', 2.6], ['weather', 2.4], ['priv', 2.8], ['storage', 2.8], ['premium', 2.2], ['outro', 3.5]],
    long: [['intro', 3.0], ['hook', 2.2], ['sources', 3.2], ['detect', 2.6], ['browse', 3.0], ['viewer', 2.8], ['save', 3.8], ['saved', 2.8], ['photo', 3.6], ['video', 3.6], ['maker', 3.0], ['festival', 3.2], ['discover', 3.0], ['weather', 2.8], ['events', 2.8], ['priv', 3.0], ['storage', 3.0], ['notify', 2.6], ['premium', 2.4], ['outro', 3.6]],
  };

  function timeline(cut) { let t0 = 0; return CUTS[cut].map(([k, d]) => { const r = { k, d, t0 }; t0 += d; return r; }); }
  function duration(cut) { return CUTS[cut].reduce((s, [, d]) => s + d, 0); }

  // Progress bar of the tour at the bottom (vertical: above Reels UI safe zone; hidden in intro/outro)
  function progress(T, tl, cur) {
    if (cur.k === 'intro' || cur.k === 'outro' || cur.k === 'hook') return '';
    const feats = tl.filter(s => !['intro', 'outro', 'hook'].includes(s.k));
    const idx = feats.indexOf(cur);
    const v = V();
    return `<div style="position:absolute;left:${v ? 140 : 150}px;right:${v ? 140 : 150}px;${v ? 'top:120px' : 'bottom:56px'};display:flex;gap:8px">${feats.map((s, i) => `<div style="flex:1;height:6px;border-radius:3px;background:rgba(255,255,255,.2);overflow:hidden"><div style="height:100%;width:${i < idx ? 100 : i > idx ? 0 : clamp((T - s.t0) / s.d) * 100}%;background:#7CF0A6"></div></div>`).join('')}</div>`;
  }

  function frame(cut, fmt, T) {
    FMT = fmt; W = fmt === 'v' ? 1080 : 1920; H = fmt === 'v' ? 1920 : 1080;
    const tl = timeline(cut);
    const cur = tl.find(s => T >= s.t0 && T < s.t0 + s.d) || tl[tl.length - 1];
    const t = T - cur.t0;
    // brand watermark during features
    const wm = ['intro', 'outro'].includes(cur.k) ? '' : `<div style="position:absolute;${V() ? 'left:0;right:0;top:56px;display:flex;justify-content:center' : 'left:150px;top:90px'};opacity:.95">${MK.lockup(V() ? 34 : 34, true)}</div>`;
    return { w: W, h: H, html: background(T) + S[cur.k](t, cur.d) + progress(T, tl, cur) + wm };
  }
  return { frame, duration, timeline, CUTS };
})();
