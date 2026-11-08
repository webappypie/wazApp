// WazApp app screens, recreated from the Flutter source (lib/features/**) at 366 x 786 logical px.
// Labels, sections and controls mirror the real app; content is clearly fictional sample data.
// Deliberate honesty rules (see README): statuses are grouped by DAY (the app has no contact data),
// weather is marked "Sample", events are the user's own event (no live listings), Premium is "coming soon".

const SCREENS = (() => {
  const I = ART.icon, S = ART.scene;
  const sbar = (light = false, time = '9:41') => `<div class="sbar ${light ? 'light' : 'dark'}"><span>${time}</span><span class="r">
    <svg width="16" height="11" viewBox="0 0 16 11"><path d="M1 10h2V7H1zM5 10h2V5H5zM9 10h2V3H9zM13 10h2V1h-2z" fill="currentColor"/></svg>
    <svg width="15" height="11" viewBox="0 0 15 11"><path d="M7.5 10.5 1 4a9.5 9.5 0 0 1 13 0z" fill="currentColor"/></svg>
    <svg width="24" height="12" viewBox="0 0 24 12"><rect x=".5" y=".5" width="20" height="11" rx="3" fill="none" stroke="currentColor" opacity=".6"/><rect x="2" y="2" width="15" height="8" rx="1.6" fill="currentColor"/><rect x="21.5" y="4" width="1.8" height="4" rx=".9" fill="currentColor" opacity=".6"/></svg></span></div>`;
  const nav = (on) => `<div class="navbar">${[['home', 'Home'], ['ring', 'Statuses'], ['bookmark', 'Saved'], ['grid', 'Tools'], ['gear', 'Settings']].map(([i, l]) => `<div class="${l === on ? 'on' : ''}">${I(i, 23, l === on ? '#0E8540' : '#55635B', l === on ? 2.4 : 2)}${l}</div>`).join('')}</div>`;
  const wrap = (inner, { bg = 'var(--surface)', light = false, navOn = null, gestureLight = false } = {}) =>
    `<div class="app" style="background:${bg}">${inner.includes('class="sbar') ? '' : sbar(light)}${inner}${navOn ? nav(navOn) : ''}</div><div class="gesture ${gestureLight ? 'light' : ''}"></div>`;
  const topbar = (title, { back = true, right = '', sub = '' } = {}) => `<div class="topbar">${back ? `<div class="iconbtn">${I('back', 22)}</div>` : ''}<div class="t">${title}${sub ? `<div style="font:600 11.5px Jakarta;color:var(--muted);margin-top:1px">${sub}</div>` : ''}</div>${right}</div>`;
  const thumb = (kind, { h = 150, r = 12, video = false, dur = '0:15', check = null, saved = false, filter = '' } = {}) =>
    `<div class="thumb" style="height:${h}px;border-radius:${r}px">${S(kind, '', filter)}${video ? `<div class="vbadge">${I('play', 9, '#fff')}${dur}</div>` : ''}${check !== null ? `<div class="check ${check ? 'on' : ''}">${check ? I('check', 13, '#fff', 3.2) : ''}</div>` : ''}${saved ? `<div style="position:absolute;right:6px;bottom:6px;width:20px;height:20px;border-radius:10px;background:#fff;display:grid;place-items:center">${I('download', 12, '#0E8540', 2.6)}</div>` : ''}</div>`;

  // ------------------------------------------------------------------ 1/2 Home
  function home({ single = false, toast = '', scrollY = 0, pressed = null, cardsIn = [1, 1] } = {}) {
    const card = (biz) => `<div class="card" style="flex:1;padding:16px 10px 14px;display:flex;flex-direction:column;align-items:center;gap:6px;opacity:${cardsIn[biz ? 1 : 0]};transform:scale(${.7 + .3 * cardsIn[biz ? 1 : 0]});${pressed === (biz ? 'biz' : 'wa') ? 'transform:scale(.96);box-shadow:0 0 0 3px #25D366' : ''}">
        ${ART.sourceBadge(biz, 52)}<div style="font:800 15px Sora;margin-top:4px">${biz ? 'WA Business' : 'WhatsApp'}</div><div style="font-size:12px;color:var(--muted);font-weight:600">${biz ? '7 Statuses' : '18 Statuses'}</div></div>`;
    const wide = `<div class="card" style="padding:16px;display:flex;align-items:center;gap:14px">${ART.sourceBadge(false, 52)}<div style="flex:1"><div style="font:800 16px Sora">WhatsApp</div><div style="font-size:12px;color:var(--muted);font-weight:600;margin-top:2px">18 Statuses</div></div>${I('chevR', 22, '#55635B')}</div>`;
    const tools = [['text', 'Status Maker', '#0E8540'], ['image', 'Photo Editor', '#12A884'], ['video', 'Video Editor', '#7E57C2'], ['lock', 'Private Folder', '#0B4D2C'], ['broom', 'Storage Cleaner', '#F57C00'], ['grid', 'More Tools', '#55635B']];
    return wrap(`
      <div style="position:absolute;left:0;right:0;top:0;height:${single ? 196 : 206}px;background:var(--grad-splash);border-radius:0 0 28px 28px"></div>
      ${sbar(true)}
      <div class="body" style="z-index:2"><div style="transform:translateY(${-scrollY}px)">
        <div style="display:flex;align-items:center;padding:10px 8px 18px 20px;color:#fff">
          <div style="flex:1"><div style="font:800 24px Sora;letter-spacing:-.3px">WazApp</div><div style="font-size:14px;opacity:.85">Save. Style. Share.</div></div>
          <div class="iconbtn" style="position:relative">${I('bell', 22, '#fff')}<span style="position:absolute;top:8px;right:9px;width:8px;height:8px;border-radius:4px;background:#FFD36B;border:1.5px solid #0E8540"></span></div><div class="iconbtn">${I('gear', 22, '#fff')}</div>
        </div>
        <div class="pad">${single ? wide : `<div style="display:flex;gap:12px">${card(false)}${card(true)}</div>`}
          <div class="sec-title">Create Something Today</div>
          <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:10px">${tools.map(([i, l, c]) => `<div class="card" style="padding:14px 6px 12px;display:flex;flex-direction:column;align-items:center;gap:8px;border-radius:16px"><div style="width:42px;height:42px;border-radius:13px;background:${c}17;display:grid;place-items:center">${I(i, 22, c)}</div><div style="font-size:11.5px;font-weight:700;text-align:center">${l}</div></div>`).join('')}</div>
          <div class="sec-title">Wish someone today <small>All festivals</small></div>
          <div style="display:flex;gap:10px">${[['diya', 'Happy Diwali', 'शुभ दीपावली'], ['lotus', 'Govardhan Puja', 'शुभकामनाएँ'], ['fireworks', 'Bhai Dooj', 'भाई दूज']].map(([k, t, h]) => `<div class="thumb" style="flex:0 0 112px;height:150px;border-radius:14px">${S(k)}<div style="position:absolute;left:0;right:0;bottom:0;padding:24px 8px 8px;background:linear-gradient(transparent,rgba(0,0,0,.6));color:#fff"><div style="font:800 12px Sora">${t}</div><div class="hind" style="font-size:11px;opacity:.9">${h}</div></div></div>`).join('')}</div>
          <div style="margin:16px 0 20px;border-radius:18px;padding:14px 16px;background:linear-gradient(135deg,#FFF4D6,#FFE7A6);display:flex;align-items:center;gap:12px"><div style="width:40px;height:40px;border-radius:12px;background:var(--grad-gold);display:grid;place-items:center">${I('crown', 22, '#fff')}</div><div style="flex:1"><div style="font:800 14px Sora;color:#5A3D00">Go Premium</div><div style="font-size:12px;color:#7A5A12;font-weight:600">Remove ads · coming soon</div></div>${I('chevR', 20, '#7A5A12')}</div>
        </div></div></div>
      ${toast ? `<div class="toast">${I('check', 18, '#5BD98A', 3)}${toast}</div>` : ''}`, { navOn: 'Home' });
  }

  // ------------------------------------------------------------------ 3 Statuses grouped by day
  function statuses({ app = 'wa', highlight = -1 } = {}) {
    const groups = [['Today', 5, '2m ago', 3, 'sunset'], ['Yesterday', 8, '9:42 PM', 5, 'mountains'], ['Sat, 7 Nov', 4, '6:10 PM', 0, 'coffee'], ['Fri, 6 Nov', 6, '8:05 AM', 2, 'flowers']];
    const recents = ['beach', 'city', 'kites', 'cake', 'forest'];
    return wrap(`
      ${topbar('Statuses', { back: false, right: `<div class="iconbtn">${I('refresh', 21)}</div>` })}
      <div class="pad"><div class="seg"><div class="${app === 'wa' ? 'on' : ''}">WhatsApp · 18</div><div class="${app === 'biz' ? 'on' : ''}">WA Business · 7</div></div></div>
      <div class="body"><div class="pad">
        <div class="sec-title" style="margin-top:14px">Latest</div>
        <div style="display:flex;gap:12px">${recents.map((k, i) => `<div style="text-align:center"><div style="position:relative;width:58px;height:58px;padding:4px">${ART.ringSvg(i + 1, i < 3 ? '#25D366' : '#C9D4CD', 3.5)}<div class="thumb" style="width:50px;height:50px;border-radius:25px">${S(k)}</div></div><div style="font-size:10.5px;font-weight:600;color:var(--muted);margin-top:3px">${['2m', '18m', '1h', '3h', '5h'][i]}</div></div>`).join('')}</div>
        <div class="sec-title">By day</div>
        <div class="card" style="overflow:hidden">${groups.map(([d, n, t, un, k], i) => `<div class="row" style="${i === highlight ? 'background:#E9F9EF' : ''}"><div style="position:relative;width:54px;height:54px;padding:4px;flex:none">${ART.ringSvg(n, un ? '#25D366' : '#C9D4CD', 3.5)}<div class="thumb" style="width:46px;height:46px;border-radius:23px">${S(k)}</div></div>
          <div class="tx"><b>${d}</b><span>${n} statuses · ${t}</span></div>${un ? `<span class="pill" style="background:#D7F5E2;color:#0E8540">${un} new</span>` : `<span class="pill" style="background:#EDF3EF;color:#55635B">${I('check', 11, '#55635B', 3)} All saved</span>`}${I('chevR', 18, '#8A988F')}</div>`).join('')}</div>
        <div style="display:flex;gap:8px;align-items:flex-start;margin-top:14px;font-size:11.5px;color:var(--muted);line-height:1.4">${I('info', 15, '#8A988F')}<span>Statuses are grouped by the day they appeared. View a status in WhatsApp first, then it shows up here.</span></div>
      </div></div>`, { navOn: 'Statuses' });
  }

  // ------------------------------------------------------------------ 4/7 Status gallery (one day)
  function gallery({ select = null, filter = 'All', saving = null, toast = '' } = {}) {
    const items = [['sunset'], ['city', 1, '0:24'], ['flowers'], ['beach', 1, '0:12'], ['coffee'], ['aurora', 1, '0:30'], ['mountains'], ['kites'], ['cake', 1, '0:09']];
    const savedIdx = [2, 6];
    const sel = select || [];
    const selecting = !!select;
    return wrap(`
      ${selecting ? `<div class="topbar"><div class="iconbtn">${I('x', 22)}</div><div class="t">${sel.length} selected</div><div style="font-weight:800;color:var(--emerald);font-size:13px;padding-right:6px">Select all</div></div>`
        : topbar('Today', { sub: 'WhatsApp · 9 statuses', right: `<div class="iconbtn">${I('check', 21)}</div>` })}
      <div class="pad" style="display:flex;gap:8px;margin-bottom:12px">${['All', 'Photos', 'Videos'].map(f => `<span class="chip ${f === filter ? 'on' : ''}">${f}${f === 'All' ? ' · 9' : f === 'Photos' ? ' · 5' : ' · 4'}</span>`).join('')}</div>
      <div class="body"><div class="pad" style="display:grid;grid-template-columns:repeat(3,1fr);gap:6px">
        ${items.map(([k, v, d], i) => thumb(k, { h: 148, r: 10, video: !!v, dur: d, check: selecting ? sel.includes(i) : null, saved: !selecting && savedIdx.includes(i) })).join('')}
      </div></div>
      ${selecting ? `<div style="padding:12px 16px 14px;background:#fff;border-top:1px solid #E3EAE5;display:flex;gap:10px"><div class="btn ghost" style="flex:0 0 110px">${I('share', 18, '#0E8540')}Share</div><div class="btn" style="flex:1">${I('download', 19, '#fff', 2.4)}Save (${sel.length})</div></div>` : ''}
      ${saving ? `<div style="position:absolute;inset:0;background:rgba(10,20,15,.45);display:grid;place-items:center;z-index:30"><div style="background:#fff;border-radius:24px;padding:22px;width:290px"><div style="font:700 17px Sora">Saving statuses</div><div style="font-size:13px;color:var(--muted);margin:8px 0 14px">Saving ${saving[0]} of ${saving[1]}…</div><div style="height:8px;border-radius:4px;background:#E6EEE9;overflow:hidden"><div style="height:100%;width:${saving[0] / saving[1] * 100}%;background:var(--grad-hero)"></div></div><div style="text-align:right;margin-top:14px;font-weight:800;color:var(--emerald);font-size:13px">Cancel</div></div></div>` : ''}
      ${toast ? `<div class="toast" style="bottom:20px">${I('check', 18, '#5BD98A', 3)}${toast}<b>View</b></div>` : ''}`);
  }

  // ------------------------------------------------------------------ 5 Photo viewer
  function photoViewer({ kind = 'sunset', saved = false } = {}) {
    return wrap(`<div style="position:absolute;inset:0">${S(kind)}</div><div style="position:absolute;inset:0;background:linear-gradient(rgba(0,0,0,.45),transparent 22%,transparent 70%,rgba(0,0,0,.7))"></div>
      ${sbar(true)}<div class="topbar" style="color:#fff;position:relative">${`<div class="iconbtn">${I('back', 22, '#fff')}</div>`}<div class="t" style="color:#fff">Today<div style="font:600 11.5px Jakarta;opacity:.8">WhatsApp · 2m ago</div></div><div class="iconbtn">${I('more', 22, '#fff')}</div></div>
      <div style="flex:1"></div>
      <div style="position:relative;display:flex;justify-content:space-around;padding:0 18px 34px;color:#fff">
        ${[['download', saved ? 'Saved' : 'Save', true], ['share', 'Share'], ['edit', 'Edit photo'], ['heart', 'Favourite']].map(([i, l, p]) => `<div style="display:flex;flex-direction:column;align-items:center;gap:7px;font-size:12px;font-weight:700"><div style="width:54px;height:54px;border-radius:27px;display:grid;place-items:center;${p ? 'background:var(--grad-hero);box-shadow:0 8px 20px rgba(37,211,102,.45)' : 'background:rgba(255,255,255,.18);backdrop-filter:blur(6px)'}">${I(p && saved ? 'check' : i, 24, '#fff', 2.3)}</div>${l}</div>`).join('')}
      </div>`, { bg: '#000', light: true, gestureLight: true });
  }

  // ------------------------------------------------------------------ 6 Video viewer
  function videoViewer({ t = 0.42, playing = true } = {}) {
    return wrap(`<div style="position:absolute;inset:0">${S('city')}</div><div style="position:absolute;inset:0;background:linear-gradient(rgba(0,0,0,.45),transparent 22%,transparent 62%,rgba(0,0,0,.75))"></div>
      ${sbar(true)}<div class="topbar" style="position:relative"><div class="iconbtn">${I('back', 22, '#fff')}</div><div class="t" style="color:#fff">Yesterday<div style="font:600 11.5px Jakarta;opacity:.8">WhatsApp Business · Video · 0:24</div></div><div class="iconbtn">${I('more', 22, '#fff')}</div></div>
      <div style="flex:1;display:grid;place-items:center;position:relative">${playing ? '' : `<div style="width:76px;height:76px;border-radius:38px;background:rgba(255,255,255,.25);backdrop-filter:blur(8px);display:grid;place-items:center">${I('play', 34, '#fff')}</div>`}</div>
      <div style="position:relative;padding:0 22px 10px;color:#fff"><div style="display:flex;align-items:center;gap:10px;font-size:12px;font-weight:700"><span>${fmt(t * 24)}</span><div style="flex:1;height:4px;border-radius:2px;background:rgba(255,255,255,.3);position:relative"><div style="width:${t * 100}%;height:100%;background:#25D366;border-radius:2px"></div><div style="position:absolute;left:${t * 100}%;top:-5px;width:14px;height:14px;margin-left:-7px;border-radius:7px;background:#fff"></div></div><span>0:24</span>${I('sound', 18, '#fff')}</div></div>
      <div style="position:relative;display:flex;justify-content:space-around;padding:10px 18px 34px;color:#fff">
        ${[['download', 'Save', true], ['share', 'Share'], ['scissors', 'Edit video'], ['heart', 'Favourite']].map(([i, l, p]) => `<div style="display:flex;flex-direction:column;align-items:center;gap:7px;font-size:12px;font-weight:700"><div style="width:54px;height:54px;border-radius:27px;display:grid;place-items:center;${p ? 'background:var(--grad-hero);box-shadow:0 8px 20px rgba(37,211,102,.45)' : 'background:rgba(255,255,255,.18)'}">${I(i, 24, '#fff', 2.3)}</div>${l}</div>`).join('')}
      </div>`, { bg: '#000', light: true, gestureLight: true });
  }
  const fmt = (s) => `0:${String(Math.floor(s)).padStart(2, '0')}`;

  // ------------------------------------------------------------------ 8 Saved library
  function saved({ filter = 'All' } = {}) {
    const items = [['beach', 0, 1], ['city', '0:24'], ['flowers', 0, 1], ['diya'], ['mountains', '0:18'], ['coffee', 0, 1], ['kites'], ['aurora', '0:30'], ['cake'], ['forest'], ['tea', '0:11'], ['lotus', 0, 1]];
    return wrap(`
      ${topbar('Saved', { back: false, right: `<div class="iconbtn">${I('search', 21)}</div><div class="iconbtn">${I('check', 21)}</div>` })}
      <div style="display:flex;gap:8px;padding:0 16px 12px;overflow:hidden">${['All', 'Photos', 'Videos', 'Favourites', 'Recent'].map(f => `<span class="chip ${f === filter ? 'on' : ''}">${f === 'Favourites' ? I('heart', 13, f === filter ? '#fff' : '#E91E63') : ''}${f}</span>`).join('')}</div>
      <div class="body"><div class="pad"><div style="font-size:12px;font-weight:700;color:var(--muted);margin:2px 0 8px">48 items · 312 MB</div><div style="display:grid;grid-template-columns:repeat(3,1fr);gap:6px">
        ${items.map(([k, v, fav]) => `<div style="position:relative">${thumb(k, { h: 112, r: 10, video: !!v, dur: v })}${fav ? `<div style="position:absolute;top:6px;right:6px">${I('heart', 16, '#fff', 2.4)}</div>` : ''}</div>`).join('')}
      </div></div>
      <div style="position:absolute;right:16px;bottom:16px;height:52px;padding:0 20px;border-radius:26px;background:var(--grad-hero);color:#fff;font-weight:800;display:flex;align-items:center;gap:8px;box-shadow:0 10px 24px rgba(14,133,64,.4)">${I('plus', 20, '#fff', 2.6)}Import</div></div>`, { navOn: 'Saved' });
  }

  // ------------------------------------------------------------------ 9 Photo editor
  const FILTERS = { Original: '', Vivid: 'saturate(1.6) contrast(1.1)', Warm: 'sepia(.25) saturate(1.3) hue-rotate(-10deg)', Cool: 'hue-rotate(18deg) saturate(1.1)', Fade: 'contrast(.8) brightness(1.1) saturate(.8)', Mono: 'grayscale(1)', Noir: 'grayscale(1) contrast(1.5)', Sepia: 'sepia(.9)', Vintage: 'sepia(.45) contrast(.9) saturate(1.2)' };
  function photoEditor({ filter = 'Vivid', tool = 'Filters', text = true, textScale = 1 } = {}) {
    const tools = [['crop', 'Crop'], ['sliders', 'Adjust'], ['sparkle', 'Filters'], ['text', 'Text'], ['smile', 'Stickers']];
    return wrap(`
      <div class="topbar"><div class="iconbtn">${I('x', 22)}</div><div class="t">Photo Editor</div><div class="iconbtn">${I('undo', 20)}</div><div class="iconbtn">${I('redo', 20, '#B3BFB8')}</div><div style="height:34px;padding:0 16px;border-radius:17px;background:var(--grad-hero);color:#fff;font-weight:800;font-size:13px;display:grid;place-items:center">Save</div></div>
      <div class="body" style="background:#E9EFEB;display:grid;place-items:center">
        <div style="position:relative;width:300px;height:400px;border-radius:6px;overflow:hidden;box-shadow:0 12px 30px rgba(0,0,0,.18)">${S('mountains', '', FILTERS[filter])}
          ${text ? `<div style="position:absolute;left:50%;top:22%;transform:translate(-50%,-50%) scale(${textScale}) rotate(-4deg);padding:6px 10px;border:1.5px dashed #fff;border-radius:6px;white-space:nowrap"><div style="font:400 30px Pacifico;color:#fff;text-shadow:0 2px 8px rgba(0,0,0,.35)">Weekend vibes</div></div>
          <div style="position:absolute;right:30px;bottom:70px;font-size:42px;transform:rotate(12deg)">✨</div>` : ''}
        </div></div>
      <div style="background:#fff;padding-top:12px">
        ${tool === 'Filters' ? `<div style="display:flex;gap:9px;padding:0 14px 12px;overflow:hidden">${Object.keys(FILTERS).slice(0, 6).map(f => `<div style="flex:0 0 58px;text-align:center"><div class="thumb" style="height:58px;border-radius:12px;${f === filter ? 'box-shadow:0 0 0 2.5px #0E8540' : ''}">${S('mountains', '', FILTERS[f])}</div><div style="font-size:11px;font-weight:${f === filter ? 800 : 600};color:${f === filter ? '#0E8540' : '#55635B'};margin-top:5px">${f}</div></div>`).join('')}</div>`
        : `<div style="padding:4px 18px 14px">${[['Brightness', .62], ['Contrast', .55], ['Saturation', .74]].map(([l, v]) => `<div style="display:flex;align-items:center;gap:12px;margin:8px 0"><span style="width:80px;font-size:12px;font-weight:700">${l}</span><div style="flex:1;height:4px;background:#D7EBDD;border-radius:2px;position:relative"><div style="width:${v * 100}%;height:100%;background:#0E8540;border-radius:2px"></div><div style="position:absolute;left:${v * 100}%;top:-7px;width:18px;height:18px;margin-left:-9px;border-radius:9px;background:#0E8540;border:3px solid #fff;box-shadow:0 1px 4px rgba(0,0,0,.3)"></div></div></div>`).join('')}</div>`}
        <div style="display:flex;border-top:1px solid #EDF2EE;padding:8px 0 22px">${tools.map(([i, l]) => `<div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px;font-size:11px;font-weight:${l === tool ? 800 : 600};color:${l === tool ? '#0E8540' : '#55635B'}"><div style="width:44px;height:30px;border-radius:15px;display:grid;place-items:center;${l === tool ? 'background:#D7F5E2' : ''}">${I(i, 21, l === tool ? '#0E8540' : '#55635B')}</div>${l}</div>`).join('')}</div>
      </div>`, { bg: '#fff' });
  }

  // ------------------------------------------------------------------ 10 Video editor
  function videoEditor({ start = .12, end = .78, head = .4, tool = 'Trim', muted = false } = {}) {
    const tools = [['scissors', 'Trim'], ['crop', 'Crop'], ['text', 'Text'], ['smile', 'Stickers'], ['box', 'Output']];
    const frames = ['beach', 'beach', 'sunset', 'sunset', 'sunset', 'mountains', 'mountains', 'forest'];
    const total = 24, s = start * total, e = end * total;
    return wrap(`
      <div class="topbar"><div class="iconbtn">${I('x', 22)}</div><div class="t">Video Editor</div><div class="iconbtn">${I('undo', 20)}</div><div style="height:34px;padding:0 16px;border-radius:17px;background:var(--grad-hero);color:#fff;font-weight:800;font-size:13px;display:grid;place-items:center">Save</div></div>
      <div class="body" style="background:#111915;display:grid;place-items:center">
        <div style="position:relative;width:270px;height:420px;border-radius:6px;overflow:hidden">${S('sunset')}
          <div style="position:absolute;left:0;right:0;top:56%;text-align:center"><span style="font:800 26px Sora;color:#fff;background:rgba(14,133,64,.85);padding:4px 12px;border-radius:8px">Golden hour 🌅</span></div>
          <div style="position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);width:58px;height:58px;border-radius:29px;background:rgba(255,255,255,.25);display:grid;place-items:center;opacity:.9">${I('play', 26, '#fff')}</div>
        </div></div>
      <div style="background:#fff;padding:14px 16px 0">
        <div style="display:flex;justify-content:space-between;font-size:11.5px;font-weight:700;color:var(--muted)"><span>Start ${fmt(s)}</span><span style="color:var(--ink);font-size:13px">Length ${fmt(e - s)}</span><span>End ${fmt(e)}</span></div>
        <div style="position:relative;height:56px;margin:10px 0 6px;border-radius:10px;overflow:hidden;display:flex">${frames.map(f => `<div class="thumb" style="flex:1;border-radius:0;height:56px">${S(f)}</div>`).join('')}
          <div style="position:absolute;top:0;bottom:0;left:0;width:${start * 100}%;background:rgba(255,255,255,.72)"></div><div style="position:absolute;top:0;bottom:0;right:0;width:${(1 - end) * 100}%;background:rgba(255,255,255,.72)"></div>
          <div style="position:absolute;top:0;bottom:0;left:${start * 100}%;right:${(1 - end) * 100}%;border:3px solid #25D366;border-left-width:12px;border-right-width:12px;border-radius:8px"></div>
          <div style="position:absolute;top:-2px;bottom:-2px;left:${head * 100}%;width:3px;background:#fff;box-shadow:0 0 0 1px rgba(0,0,0,.3)"></div></div>
        <div style="display:flex;align-items:center;justify-content:space-between;padding:6px 0 4px"><span style="display:flex;gap:8px;align-items:center;font-size:13px;font-weight:700">${I('mute', 18, '#55635B')}Mute audio</span><div class="switch ${muted ? 'on' : ''}"></div></div>
        <div style="display:flex;border-top:1px solid #EDF2EE;padding:8px 0 22px;margin:0 -16px">${tools.map(([i, l]) => `<div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px;font-size:11px;font-weight:${l === tool ? 800 : 600};color:${l === tool ? '#0E8540' : '#55635B'}"><div style="width:44px;height:30px;border-radius:15px;display:grid;place-items:center;${l === tool ? 'background:#D7F5E2' : ''}">${I(i, 21, l === tool ? '#0E8540' : '#55635B')}</div>${l}</div>`).join('')}</div>
      </div>`, { bg: '#fff' });
  }

  // ------------------------------------------------------------------ 11 Text Status Maker
  const TEMPLATES = [
    { bg: 'linear-gradient(160deg,#FF9A8B,#FF6A88 55%,#FF99AC)', c: '#fff' }, { bg: 'linear-gradient(160deg,#0E8540,#0B4D2C)', c: '#fff' },
    { bg: 'linear-gradient(160deg,#FDFCFB,#E2D1C3)', c: '#3E2723' }, { bg: 'linear-gradient(160deg,#4FACFE,#00F2FE)', c: '#fff' },
    { bg: 'linear-gradient(160deg,#F6D365,#FDA085)', c: '#4A2511' }, { bg: 'linear-gradient(160deg,#30CFD0,#330867)', c: '#fff' }];
  function statusMaker({ tpl = 4, lang = 'hi', color = 1 } = {}) {
    const t = TEMPLATES[tpl];
    const txt = lang === 'hi' ? `<div class="hind" style="font-size:40px;font-weight:700;line-height:1.25">सुप्रभात ☀️</div><div class="hind" style="font-size:19px;margin-top:12px;line-height:1.5">हर सुबह एक नया मौका है।<br>मुस्कुराइए, आगे बढ़िए!</div>`
      : `<div style="font:800 34px Sora;line-height:1.15">Good Morning ☀️</div><div style="font-size:18px;margin-top:12px;line-height:1.45;font-weight:600">Every new morning is a new chance. Smile and keep going!</div>`;
    return wrap(`
      <div class="topbar"><div class="iconbtn">${I('back', 22)}</div><div class="t">Status Maker</div><div style="height:34px;padding:0 16px;border-radius:17px;background:var(--grad-hero);color:#fff;font-weight:800;font-size:13px;display:grid;place-items:center">Save &amp; Share</div></div>
      <div class="body" style="display:flex;flex-direction:column;align-items:center">
        <div style="width:236px;height:420px;border-radius:14px;background:${t.bg};color:${t.c};display:flex;flex-direction:column;justify-content:center;padding:22px;text-align:center;box-shadow:0 14px 30px rgba(0,0,0,.18)">${txt}</div>
        <div style="display:flex;gap:8px;margin:14px 0 10px">${TEMPLATES.map((x, i) => `<div style="width:40px;height:56px;border-radius:8px;background:${x.bg};${i === tpl ? 'box-shadow:0 0 0 2.5px #fff,0 0 0 4.5px #0E8540' : ''}"></div>`).join('')}</div>
      </div>
      <div style="background:#fff;padding:12px 16px 24px;border-top:1px solid #EDF2EE">
        <div style="display:flex;gap:8px;align-items:center;margin-bottom:12px"><div class="seg" style="flex:0 0 150px"><div class="${lang === 'en' ? 'on' : ''}">English</div><div class="${lang === 'hi' ? 'on' : ''} hind">हिन्दी</div></div><span class="chip">Aa Font</span><span class="chip" style="font-weight:900">B</span><span class="chip">${I('layers', 14)}</span></div>
        <div style="display:flex;gap:10px;align-items:center">${['#FFFFFF', '#4A2511', '#0E8540', '#FFD54F', '#E91E63', '#1E88E5', '#14201A'].map((c, i) => `<div style="width:28px;height:28px;border-radius:14px;background:${c};border:1px solid #D3DDD7;${i === color ? 'box-shadow:0 0 0 2px #fff,0 0 0 4px #0E8540' : ''}"></div>`).join('')}</div>
      </div>`, { bg: 'var(--surface)' });
  }

  // ------------------------------------------------------------------ Festival design card (shared with Daily Discover)
  function design(kind, title, hindi, sub = '', h = 230) {
    return `<div class="thumb" style="height:${h}px;border-radius:14px">${S(kind)}<div style="position:absolute;inset:0;display:flex;flex-direction:column;justify-content:flex-end;padding:14px;background:linear-gradient(transparent 40%,rgba(0,0,0,.55));color:#fff;text-align:center">
      <div style="font:400 ${h > 200 ? 22 : 17}px Rozha;line-height:1.1;text-shadow:0 2px 8px rgba(0,0,0,.4)">${title}</div><div class="hind" style="font-weight:700;font-size:${h > 200 ? 15 : 12}px;margin-top:3px">${hindi}</div>${sub ? `<div style="font-size:10.5px;opacity:.85;margin-top:3px">${sub}</div>` : ''}</div></div>`;
  }

  // ------------------------------------------------------------------ 12 Festival Wishes
  function festival({ occasion = 'Diwali' } = {}) {
    const occ = ['Diwali', 'Govardhan Puja', 'Bhai Dooj', "Children's Day", 'Birthday'];
    return wrap(`
      ${topbar('Festival Wishes', { sub: 'Ready-to-share designs in Hindi & English', right: `<div class="iconbtn">${I('heart', 21)}</div>` })}
      <div style="display:flex;gap:8px;padding:0 16px 12px;overflow:hidden">${occ.map(o => `<span class="chip ${o === occasion ? 'on' : ''}">${o}</span>`).join('')}</div>
      <div class="body"><div class="pad">
        <div class="card" style="padding:12px 14px;display:flex;gap:12px;align-items:center;margin-bottom:12px"><div class="ico-tile" style="background:#FFF4D6;color:#B45309">${I('flame', 22, '#B45309')}</div><div style="flex:1"><div style="font:700 14px Sora">Diwali · 6 designs</div><div style="font-size:12px;color:var(--muted)">Edit the wish, then share as a status</div></div></div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">
          ${design('diya', 'Happy Diwali', 'शुभ दीपावली', 'May your home glow with joy')}${design('fireworks', 'Shubh Deepavali', 'दीपों का त्योहार मुबारक')}
          ${design('lotus', 'Light & Joy', 'सुख, समृद्धि, शांति', '', 200)}${design('aurora', 'Happy Diwali', 'रोशनी से भरा हो जीवन', '', 200)}
        </div>
      </div></div>`, { navOn: null });
  }

  // ------------------------------------------------------------------ 13 Daily Discover (Home feed sections)
  function discover() {
    return wrap(`
      ${topbar('Daily Discover', { back: true, sub: 'Mon, 9 Nov', right: `<div class="iconbtn">${I('calendar', 21)}</div>` })}
      <div class="body"><div class="pad">
        <div class="sec-title" style="margin-top:4px">Happening now</div>
        <div style="border-radius:18px;overflow:hidden;position:relative;height:150px">${S('diya')}<div style="position:absolute;inset:0;background:linear-gradient(90deg,rgba(43,11,63,.85),transparent);padding:18px;color:#fff;display:flex;flex-direction:column;justify-content:center"><div class="pill" style="background:#FFD36B;color:#5A3D00;align-self:flex-start">Festival</div><div style="font:800 22px Sora;margin-top:8px">Diwali wishes</div><div class="hind" style="font-size:14px;opacity:.9">शुभ दीपावली · 6 designs</div><div style="margin-top:10px;font-weight:800;font-size:12.5px">Create status →</div></div></div>
        <div class="sec-title">Your Daily Dose <small>More</small></div>
        <div style="display:flex;gap:10px">${[['linear-gradient(160deg,#F6D365,#FDA085)', 'Good Morning', 'Rise up and shine ✨', '#4A2511'], ['linear-gradient(160deg,#30CFD0,#330867)', 'Motivation', 'Small steps, every day.', '#fff'], ['linear-gradient(160deg,#FF9A8B,#FF6A88)', 'Friendship', 'दोस्ती अनमोल है', '#fff']].map(([g, c, q, col]) => `<div style="flex:0 0 112px;height:140px;border-radius:14px;background:${g};color:${col};padding:12px;display:flex;flex-direction:column;justify-content:space-between"><div style="font-size:10px;font-weight:800;opacity:.85;text-transform:uppercase;letter-spacing:.5px">${c}</div><div class="hind" style="font-weight:700;font-size:15px;line-height:1.25">${q}</div></div>`).join('')}</div>
        <div class="sec-title">Weather Today <small>Pune</small></div>
        <div class="card" style="padding:14px;display:flex;align-items:center;gap:14px;position:relative"><span class="sample-tag" style="right:10px;top:10px">Sample</span><div style="width:56px;height:56px;border-radius:16px;background:linear-gradient(135deg,#FFD36B,#F57C00);display:grid;place-items:center">${I('sun', 30, '#fff', 2.2)}</div><div style="flex:1"><div style="font:800 26px Sora">29°<span style="font:600 13px Jakarta;color:var(--muted);margin-left:6px">Sunny Day</span></div><div style="font-size:12px;color:var(--emerald);font-weight:800">Make a weather status →</div></div></div>
        <div class="sec-title">Nearby Events</div>
        <div class="card" style="padding:14px;display:flex;gap:12px;align-items:center"><div class="ico-tile">${I('calendar', 22)}</div><div style="flex:1"><div style="font:700 14px Sora">Event Status</div><div style="font-size:12px;color:var(--muted)">Birthday party, puja, match, meetup — make a status for it</div></div>${I('chevR', 18, '#8A988F')}</div>
        <div style="height:20px"></div>
      </div></div>`, {});
  }

  // ------------------------------------------------------------------ 14 Weather status
  function weather({ tpl = 0 } = {}) {
    return wrap(`
      ${topbar('Weather Status', { right: `<div class="iconbtn">${I('refresh', 21)}</div>` })}
      <div class="body"><div class="pad">
        <div style="display:flex;align-items:center;gap:8px;margin-bottom:12px"><span class="chip on">${I('pin', 13, '#fff')} Pune, Maharashtra</span><span class="chip">Change</span></div>
        <div style="position:relative;border-radius:20px;padding:18px;background:linear-gradient(140deg,#4FACFE,#0E8540);color:#fff;overflow:hidden">
          <span class="sample-tag" style="right:12px;top:12px">Sample data</span>
          <div style="font-size:12.5px;font-weight:700;opacity:.9">Weather for this place</div>
          <div style="display:flex;align-items:center;gap:12px;margin-top:6px"><div style="font:800 54px Sora;letter-spacing:-2px">29°</div><div><div style="font:700 16px Sora">Sunny Day</div><div style="font-size:12px;opacity:.85">Feels like 31° · Humidity 48%</div></div><div style="margin-left:auto">${I('sun', 54, '#FFE082', 1.8)}</div></div>
          <div style="display:flex;gap:8px;margin-top:12px">${[['Tue', 'sun', '30°'], ['Wed', 'cloud', '27°'], ['Thu', 'rain', '24°']].map(([d, i, tp]) => `<div style="flex:1;background:rgba(255,255,255,.18);border-radius:12px;padding:8px;text-align:center;font-size:12px;font-weight:700">${d}<div style="margin:4px 0">${I(i, 20, '#fff')}</div>${tp}</div>`).join('')}</div>
        </div>
        <div class="sec-title">Made from the data above</div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">
          ${[['beach', 'Sunny Day', 'धूप भरा दिन', '29° · Pune'], ['mountains', 'Good Morning', 'सुप्रभात', 'Sunny · 29°']].map(([k, a, b, c], i) => `<div style="${i === tpl ? 'box-shadow:0 0 0 3px #0E8540;border-radius:14px' : ''}">${design(k, a, b, c, 210)}</div>`).join('')}
        </div>
        <div style="text-align:center;font-size:11px;color:var(--muted);margin:12px 0 18px">Powered by WeatherAPI.com</div>
      </div></div>`);
  }

  // ------------------------------------------------------------------ 15 Nearby events → own event status
  function events() {
    const f = (l, v, i) => `<div style="display:flex;align-items:center;gap:12px;background:#fff;border:1px solid #DFE8E2;border-radius:14px;padding:11px 14px;margin-bottom:8px">${I(i, 19, '#0E8540')}<div><div style="font-size:10.5px;color:var(--muted);font-weight:700">${l}</div><div style="font-size:14px;font-weight:700">${v}</div></div></div>`;
    return wrap(`
      ${topbar('Nearby Events')}
      <div class="body"><div class="pad">
        <div style="display:flex;gap:10px;padding:12px;border-radius:14px;background:#EAF3EE;font-size:12px;color:var(--muted);line-height:1.4;margin-bottom:12px">${I('info', 18, '#0E8540')}<span><b style="color:var(--ink)">No verified event listings yet.</b> Make a status for your own event instead.</span></div>
        ${f('Event name', "Aarav's Birthday Party 🎉", 'gift')}${f('Date', 'Sat, 14 Nov', 'calendar')}${f('Time', '7:00 PM', 'bell')}${f('Place', 'Community Hall, Sector 12', 'pin')}
        <div class="sec-title">Preview</div>
        <div style="display:flex;gap:10px">
          <div class="thumb" style="flex:1;height:200px;border-radius:14px">${S('cake')}<div style="position:absolute;left:10px;right:10px;bottom:10px;background:rgba(255,255,255,.92);border-radius:12px;padding:10px;text-align:center"><div style="font:400 17px Rozha;color:#AD1457">Aarav's Birthday</div><div style="font-size:10.5px;font-weight:700;color:#55635B">Sat, 14 Nov · 7:00 PM</div><div style="font-size:10px;color:#55635B">Community Hall, Sector 12</div></div></div>
          <div class="thumb" style="flex:1;height:200px;border-radius:14px">${S('fireworks')}<div style="position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;color:#fff;text-align:center;padding:10px"><div style="font-size:10px;font-weight:800;letter-spacing:1px">YOU'RE INVITED</div><div style="font:400 20px Pacifico;margin:4px 0">Aarav turns 7!</div><div style="font-size:10.5px;font-weight:700">14 Nov · 7 PM</div></div></div>
        </div>
        <div class="btn" style="margin:14px 0 20px">${I('sparkle', 18, '#fff')}Create event status</div>
      </div></div>`);
  }

  // ------------------------------------------------------------------ 16 Private Folder
  function privateFolder({ locked = false, unlocking = 0 } = {}) {
    if (locked) return wrap(`
      ${topbar('Private Folder')}
      <div class="body" style="display:flex;flex-direction:column;align-items:center;justify-content:center;padding:0 34px;text-align:center">
        <div style="position:relative;width:120px;height:120px;display:grid;place-items:center">${ART.ringSvg(6, '#25D366', 3)}<div style="width:92px;height:92px;border-radius:46px;background:var(--grad-splash);display:grid;place-items:center">${I(unlocking > .5 ? 'unlock' : 'lock', 40, '#fff')}</div></div>
        <div style="font:800 21px Sora;margin-top:22px">Private Folder is locked</div>
        <div style="font-size:13.5px;color:var(--muted);margin-top:8px;line-height:1.45">Use your fingerprint, face, PIN, pattern or password to open it.</div>
        <div class="btn" style="width:200px;margin-top:22px">${I('fingerprint', 20, '#fff')}Unlock</div>
      </div>`);
    return wrap(`
      ${topbar('Private Folder', { right: `<div class="iconbtn">${I('lock', 21)}</div><div class="iconbtn">${I('more', 21)}</div>` })}
      <div class="pad"><div style="display:flex;gap:10px;align-items:center;padding:11px 14px;border-radius:14px;background:#D7F5E2;margin-bottom:12px">${I('shield', 20, '#0E8540')}<div style="flex:1;font-size:12.5px;font-weight:700;color:#00391A">Locked with your device authentication<div style="font-weight:600;color:#3D5446;font-size:11.5px">Hidden from Saved and search. Not encrypted.</div></div></div>
        <div class="seg"><div class="on">Photos · 14</div><div>Videos · 3</div></div></div>
      <div class="body"><div class="pad" style="display:grid;grid-template-columns:repeat(3,1fr);gap:6px;margin-top:12px">
        ${['kites', 'beach', 'cake', 'flowers', 'tea', 'sunset', 'forest', 'lotus', 'city'].map((k) => `<div class="thumb" style="height:112px;border-radius:10px">${S(k)}</div>`).join('')}
      </div>
      <div style="position:absolute;right:16px;bottom:16px;width:56px;height:56px;border-radius:28px;background:var(--grad-hero);display:grid;place-items:center;box-shadow:0 10px 24px rgba(14,133,64,.4)">${I('plus', 26, '#fff', 2.6)}</div></div>`);
  }

  // ------------------------------------------------------------------ 17 Storage Manager
  function storage({ progress = 1, cleaned = false } = {}) {
    const parts = [{ v: 41, c: '#0E8540', l: 'Photos', s: '128 MB' }, { v: 38, c: '#12A884', l: 'Videos', s: '184 MB' }, { v: 9, c: '#7E57C2', l: 'Private', s: '46 MB' }, { v: 12, c: '#F2A900', l: 'Thumbnails & other', s: cleaned ? '6 MB' : '54 MB' }];
    return wrap(`
      ${topbar('Storage Cleaner', { right: `<div class="iconbtn">${I('refresh', 21)}</div>` })}
      <div class="body"><div class="pad">
        <div class="card" style="padding:16px;display:flex;gap:16px;align-items:center">
          <div style="position:relative">${ART.donut(parts, 128, 16, progress)}<div style="position:absolute;inset:0;display:grid;place-items:center;text-align:center"><div><div style="font:800 20px Sora">${cleaned ? '364' : '412'}<span style="font-size:12px"> MB</span></div><div style="font-size:10.5px;color:var(--muted);font-weight:700">WazApp total</div></div></div></div>
          <div style="flex:1">${parts.map(p => `<div style="display:flex;align-items:center;gap:8px;margin:5px 0;font-size:12px;font-weight:600"><span style="width:10px;height:10px;border-radius:3px;background:${p.c}"></span><span style="flex:1">${p.l}</span><b>${p.s}</b></div>`).join('')}</div>
        </div>
        <div class="card" style="margin-top:12px;padding:14px;display:flex;gap:12px;align-items:center"><div class="ico-tile" style="background:#FFF4D6">${I('broom', 21, '#B45309')}</div><div style="flex:1"><div style="font:700 14px Sora">Clean up</div><div style="font-size:12px;color:var(--muted)">${cleaned ? 'Nothing to clean up. WazApp is tidy.' : 'Previews, export scratch and leftovers · 48 MB'}</div></div>${cleaned ? I('check', 22, '#0E8540', 3) : `<div style="height:34px;padding:0 16px;border-radius:17px;background:var(--grad-hero);color:#fff;font-weight:800;font-size:13px;display:grid;place-items:center">Clean</div>`}</div>
        <div class="card" style="margin-top:10px;padding:14px;display:flex;gap:12px;align-items:center"><div class="ico-tile">${I('copy', 21)}</div><div style="flex:1"><div style="font:700 14px Sora">Duplicate Files</div><div style="font-size:12px;color:var(--muted)">Find look-alikes in Saved; nothing is deleted for you</div></div>${I('chevR', 18, '#8A988F')}</div>
        <div class="sec-title">Largest files</div>
        <div class="card" style="overflow:hidden">${[['aurora', 'Video · 0:30', '38.4 MB'], ['city', 'Video · 0:24', '29.1 MB'], ['mountains', 'Video · 0:18', '21.7 MB']].map(([k, d, s]) => `<div class="row"><div class="thumb" style="width:44px;height:44px;border-radius:10px;flex:none">${S(k)}</div><div class="tx"><b>${s}</b><span>${d} · Saved 3 Nov</span></div>${I('trash', 19, '#8A988F')}</div>`).join('')}</div>
        <div style="height:16px"></div>
      </div></div>`);
  }

  // ------------------------------------------------------------------ 18 Notifications
  function notifications() {
    const item = (ic, bg, col, t, b, time, unread) => `<div class="row" style="align-items:flex-start;${unread ? 'background:#F2FBF5' : ''}"><div class="ico-tile" style="background:${bg}">${I(ic, 20, col)}</div><div class="tx"><b style="font-size:13.5px">${t}</b><span style="line-height:1.4">${b}</span><span style="margin-top:4px;font-size:11px;font-weight:700">${time}</span></div>${unread ? '<span style="width:9px;height:9px;border-radius:5px;background:#25D366;margin-top:6px"></span>' : ''}</div>`;
    return wrap(`
      ${topbar('Notifications', { right: `<div style="font-weight:800;color:var(--emerald);font-size:12.5px;padding-right:8px">Mark all as read</div>` })}
      <div class="pad" style="margin-bottom:10px"><div class="seg"><div class="on">All</div><div>Unread · 2</div><div>Updates</div><div>Offers</div></div></div>
      <div class="body"><div class="pad">
        <div style="font-size:12px;font-weight:800;color:var(--muted);margin:6px 2px 8px;text-transform:uppercase;letter-spacing:.6px">Today</div>
        <div class="card" style="overflow:hidden">${item('flame', '#FFF4D6', '#B45309', 'New Diwali designs are here', '6 ready-to-share festival wishes in Hindi & English.', '10:30 AM', 1)}${item('sparkle', '#D7F5E2', '#0E8540', 'Tip: save many at once', 'Tap ✓ in a day group, pick statuses, then Save.', '8:00 AM', 1)}</div>
        <div style="font-size:12px;font-weight:800;color:var(--muted);margin:16px 2px 8px;text-transform:uppercase;letter-spacing:.6px">This week</div>
        <div class="card" style="overflow:hidden">${item('refresh', '#E3F2FD', '#1E88E5', 'WazApp update', 'Faster status loading and a new Storage Cleaner.', 'Sat', 0)}${item('shield', '#EDE7F6', '#7E57C2', 'Private Folder tip', 'Turn on the lock in Settings to protect hidden items.', 'Thu', 0)}</div>
        <div style="text-align:center;font-size:11px;color:var(--muted);margin:14px 0">Sample notifications shown for illustration</div>
      </div></div>`);
  }

  // ------------------------------------------------------------------ 19 Premium
  function premium() {
    return wrap(`
      <div style="position:absolute;left:0;right:0;top:0;height:330px;background:linear-gradient(160deg,#0E8540,#0B4D2C);border-radius:0 0 32px 32px"></div>
      ${sbar(true)}<div class="topbar" style="position:relative"><div class="iconbtn">${I('back', 22, '#fff')}</div><div class="t"></div></div>
      <div class="body" style="z-index:2"><div class="pad" style="text-align:center;color:#fff">
        <div style="width:86px;height:86px;border-radius:26px;margin:4px auto 0;background:var(--grad-gold);display:grid;place-items:center;box-shadow:0 14px 30px rgba(242,169,0,.45)">${I('crown', 46, '#fff', 2)}</div>
        <div style="font:800 28px Sora;margin-top:16px">Go Premium</div>
        <div style="font-size:14px;opacity:.88;margin-top:6px">A one-time purchase that removes ads.</div>
        <span class="pill" style="background:#FFD36B;color:#5A3D00;margin-top:12px">Coming soon</span>
      </div>
      <div class="pad" style="margin-top:46px"><div class="card" style="padding:6px 0">${['Remove all ads (Home, Saved and Daily Discover)', 'No full-screen ads, ever', 'Support the development of WazApp'].map(b => `<div class="row"><div style="width:28px;height:28px;border-radius:14px;background:#D7F5E2;display:grid;place-items:center;flex:none">${I('check', 16, '#0E8540', 3)}</div><div class="tx"><b style="font-weight:700;font-size:13.5px">${b}</b></div></div>`).join('')}</div>
        <div style="font-size:12.5px;color:var(--muted);text-align:center;margin:16px 6px;line-height:1.45">Everything else in WazApp is free for everyone. Until Premium launches, nothing is charged.</div>
        <div class="btn disabled">Not available yet</div><div style="text-align:center;font-weight:800;color:var(--emerald);font-size:13px;margin-top:14px">Restore purchase</div>
      </div></div>`);
  }

  // ------------------------------------------------------------------ 20 Settings & permissions
  function settings() {
    const r = (ic, t, s, right, c = '#0E8540', bg = '#D7F5E2') => `<div class="row"><div class="ico-tile" style="width:36px;height:36px;flex-basis:36px;background:${bg}">${I(ic, 19, c)}</div><div class="tx"><b style="font-size:13.5px">${t}</b>${s ? `<span>${s}</span>` : ''}</div>${right}</div>`;
    const ok = `<span class="pill" style="background:#D7F5E2;color:#0E8540">${I('check', 11, '#0E8540', 3.2)} Allowed</span>`;
    const head = (t) => `<div style="font-size:11.5px;font-weight:800;color:var(--muted);margin:16px 4px 8px;text-transform:uppercase;letter-spacing:.6px">${t}</div>`;
    return wrap(`
      ${topbar('Settings', { back: false })}
      <div class="body"><div class="pad">
        ${head('Permissions & Access')}
        <div class="card" style="overflow:hidden">${r('chat', 'WhatsApp status folder', 'Read-only access you granted', ok)}${r('briefcase', 'WA Business status folder', 'Read-only access you granted', ok, '#0B6E52', '#D3F3EA')}${r('bell', 'Notifications', 'Choose what WazApp may send', '<div class="switch on"></div>')}${r('pin', 'Location', 'Optional · approximate, for weather', `<span class="pill" style="background:#EDF3EF;color:#55635B">Not used</span>`, '#55635B', '#EDF3EF')}</div>
        ${head('Privacy')}
        <div class="card" style="overflow:hidden">${r('fingerprint', 'App Lock', 'Fingerprint, face or screen lock', '<div class="switch on"></div>')}${r('lock', 'Private Folder', 'Hidden photos and videos', I('chevR', 18, '#8A988F'))}</div>
        ${head('General')}
        <div class="card" style="overflow:hidden">${r('palette', 'App theme', 'Light, dark, or match your phone', `<span style="font-size:12.5px;font-weight:700;color:var(--muted)">System</span>`)}${r('broom', 'Storage Manager', 'Large files and duplicates', I('chevR', 18, '#8A988F'), '#B45309', '#FFF4D6')}${r('help', 'Help & FAQs', 'How to use, missing statuses, troubleshooting', I('chevR', 18, '#8A988F'))}</div>
        <div style="height:16px"></div>
      </div></div>`, { navOn: 'Settings' });
  }

  // ------------------------------------------------------------------ Splash
  function splash({ p = 1 } = {}) {
    return `<div class="app" style="background:var(--grad-splash);align-items:center;justify-content:center;color:#fff">${sbar(true)}<div style="flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;margin-top:-40px">
      <div style="width:132px;height:132px">${ART.mark({ ring: '#fff', glyph: '#fff', spark: '#7CF0A6', progress: p })}</div>
      <div style="font:800 36px Sora;margin-top:20px;letter-spacing:-.5px">WazApp</div><div style="font-size:16px;opacity:.88;margin-top:6px;letter-spacing:.3px">Save. Style. Share.</div></div>
      <div style="font-size:11px;opacity:.6;padding-bottom:30px">Independent app · not affiliated with WhatsApp or Meta</div></div><div class="gesture light"></div>`;
  }

  return { home, statuses, gallery, photoViewer, videoViewer, saved, photoEditor, videoEditor, statusMaker, festival, discover, weather, events, privateFolder, storage, notifications, premium, settings, splash, FILTERS };
})();

// Phone mockup helper. x/y/scale in canvas px; returns HTML of a positioned phone with screen content.
function phone(screenHtml, { x = 0, y = 0, scale = 1, rotate = 0, extraStyle = '', ios = false } = {}) {
  return `<div class="phone${ios ? ' ios' : ''}" style="left:${x}px;top:${y}px;transform:scale(${scale}) rotate(${rotate}deg);${extraStyle}"><div class="screen">${screenHtml}<div class="punch"></div></div></div>`;
}
