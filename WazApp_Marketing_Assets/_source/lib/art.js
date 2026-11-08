// WazApp original artwork: logo mark, icons and procedural sample illustrations.
// Everything here is drawn in code (no stock photos, no third-party artwork), so every
// creative built from it is free of image-licensing issues.

const ART = (() => {
  let UID = 0;
  const uniq = (svg) => { const u = 'u' + (++UID); return svg.replace(/id="([\w-]+)"/g, `id="$1_${u}"`).replace(/url\(#([\w-]+)\)/g, `url(#$1_${u})`); };
  const P = (cx, cy, r, deg) => {
    const a = (deg - 90) * Math.PI / 180;
    return [cx + r * Math.cos(a), cy + r * Math.sin(a)];
  };
  const arc = (cx, cy, r, a1, a2) => {
    const [x1, y1] = P(cx, cy, r, a1), [x2, y2] = P(cx, cy, r, a2);
    return `M${x1.toFixed(2)} ${y1.toFixed(2)} A${r} ${r} 0 ${a2 - a1 > 180 ? 1 : 0} 1 ${x2.toFixed(2)} ${y2.toFixed(2)}`;
  };

  // ---------------------------------------------------------------- Logo mark
  // Segmented status ring (5 arcs) with an open "spark" gap at the top-right,
  // a save arrow landing in a tray, and a four-point sparkle (Save. Style. Share.).
  // progress: 0..1 draws the ring for animation.
  function mark({ ring = 'url(#wzRing)', glyph = '#0B4D2C', spark = '#25D366', progress = 1, arrow = 1, sparkle = 1, id = 'wz' } = {}) {
    const segs = [[62, 118], [130, 186], [198, 254], [266, 322], [334, 386]]; // gap 26..62 holds the sparkle
    const total = 360 - 36 - 12 * 4;
    let left = progress * total, arcs = '';
    for (const [a, b] of segs) {
      if (left <= 0) break;
      const len = Math.min(b - a, left); left -= (b - a);
      arcs += `<path d="${arc(50, 50, 38, a, a + len)}" />`;
    }
    const ringFill = ring.startsWith('url') ? ring.replace('#wzRing', `#${id}Ring`) : ring;
    const s = sparkle;
    return uniq(`<svg viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg">
      <defs><linearGradient id="${id}Ring" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#3DDC6E"/><stop offset=".55" stop-color="#12A884"/><stop offset="1" stop-color="#0E8540"/></linearGradient></defs>
      <g fill="none" stroke="${ringFill}" stroke-width="7.5" stroke-linecap="round">${arcs}</g>
      <g fill="none" stroke="${glyph}" stroke-width="7.5" stroke-linecap="round" stroke-linejoin="round" opacity="${arrow}" transform="translate(0 ${(1 - arrow) * -10})">
        <path d="M50 28 V56"/><path d="M39 45.5 L50 56.5 L61 45.5"/>
        <path d="M33 61 V64 a5 5 0 0 0 5 5 H62 a5 5 0 0 0 5 -5 V61"/>
      </g>
      <g transform="translate(77.5 22.5) scale(${s}) rotate(${(1 - s) * 90})"><path fill="${spark}" d="M0 -11 C1.2 -3 3 -1.2 11 0 C3 1.2 1.2 3 0 11 C-1.2 3 -3 1.2 -11 0 C-3 -1.2 -1.2 -3 0 -11Z"/></g>
    </svg>`);
  }

  // Un-uniqued variant for embedding inside another SVG (the outer call uniquifies).
  function markRaw(o) { const save = uniq; return mark(o); }

  // App icon: full-bleed square (stores apply their own mask).
  function appIcon({ variant = 'primary', size = 1024, rounded = false } = {}) {
    const v = {
      primary: { bg: '<linearGradient id="ib" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#22B455"/><stop offset=".55" stop-color="#0E8540"/><stop offset="1" stop-color="#0B4D2C"/></linearGradient>', fill: 'url(#ib)', ring: '#FFFFFF', glyph: '#FFFFFF', spark: '#B8FFD0', glow: true },
      dark: { bg: '<linearGradient id="ib" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#16211B"/><stop offset="1" stop-color="#08100C"/></linearGradient>', fill: 'url(#ib)', ring: 'url(#wzRing)', glyph: '#FFFFFF', spark: '#25D366' },
      light: { bg: '<linearGradient id="ib" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="#EAF6EF"/></linearGradient>', fill: 'url(#ib)', ring: 'url(#wzRing)', glyph: '#0B4D2C', spark: '#25D366' },
      teal: { bg: '<linearGradient id="ib" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#1CC59A"/><stop offset="1" stop-color="#0B6E52"/></linearGradient>', fill: 'url(#ib)', ring: '#FFFFFF', glyph: '#FFFFFF', spark: '#D7FFF1', glow: true },
      gold: { bg: '<linearGradient id="ib" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#0E8540"/><stop offset="1" stop-color="#0B4D2C"/></linearGradient>', fill: 'url(#ib)', ring: '#FFD36B', glyph: '#FFFFFF', spark: '#FFE9A8' },
      mono: { bg: '', fill: '#0B4D2C', ring: '#FFFFFF', glyph: '#FFFFFF', spark: '#FFFFFF' },
    }[variant];
    const inner = markRaw({ ring: v.ring, glyph: v.glyph, spark: v.spark, id: 'ic' + variant }).replace(/<svg[^>]*>|<\/svg>/g, '');
    const r = rounded ? 230 : 0;
    return uniq(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="${size}" height="${size}">
      <defs>${v.bg}<radialGradient id="ig" cx=".3" cy=".2" r=".9"><stop offset="0" stop-color="#fff" stop-opacity=".22"/><stop offset=".6" stop-color="#fff" stop-opacity="0"/></radialGradient></defs>
      <rect width="1024" height="1024" rx="${r}" fill="${v.fill}"/>
      ${v.glow ? `<rect width="1024" height="1024" rx="${r}" fill="url(#ig)"/>` : ''}
      <g transform="translate(152 152) scale(7.2)">${inner}</g>
    </svg>`);
  }

  // ---------------------------------------------------------------- Icons (24px, stroke)
  const ICON_PATHS = {
    home: '<path d="M3 10.5 12 3l9 7.5"/><path d="M5 9.5V20h5v-6h4v6h5V9.5"/>',
    ring: '<circle cx="12" cy="12" r="8.5" stroke-dasharray="7 2.6"/><circle cx="12" cy="12" r="4" fill="currentColor" stroke="none"/>',
    bookmark: '<path d="M6 3h12v18l-6-4-6 4z"/>',
    grid: '<rect x="3.5" y="3.5" width="7" height="7" rx="2"/><rect x="13.5" y="3.5" width="7" height="7" rx="2"/><rect x="3.5" y="13.5" width="7" height="7" rx="2"/><rect x="13.5" y="13.5" width="7" height="7" rx="2"/>',
    gear: '<circle cx="12" cy="12" r="3.2"/><path d="M19.4 15a1.6 1.6 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.6 1.6 0 0 0-1.8-.3 1.6 1.6 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.6 1.6 0 0 0-1-1.5 1.6 1.6 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.6 1.6 0 0 0 .3-1.8 1.6 1.6 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.6 1.6 0 0 0 1.5-1 1.6 1.6 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.6 1.6 0 0 0 1.8.3H9a1.6 1.6 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.6 1.6 0 0 0 1 1.5 1.6 1.6 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.6 1.6 0 0 0-.3 1.8V9a1.6 1.6 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.6 1.6 0 0 0-1.5 1z"/>',
    bell: '<path d="M6 8a6 6 0 1 1 12 0c0 7 3 9 3 9H3s3-2 3-9"/><path d="M10.3 21a1.9 1.9 0 0 0 3.4 0"/>',
    chevR: '<path d="m9 6 6 6-6 6"/>', chevL: '<path d="m15 6-6 6 6 6"/>', back: '<path d="M19 12H5"/><path d="m11 18-6-6 6-6"/>',
    download: '<path d="M12 4v11"/><path d="m7 10.5 5 5 5-5"/><path d="M5 18.5V19a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-.5"/>',
    share: '<circle cx="18" cy="5" r="2.6"/><circle cx="6" cy="12" r="2.6"/><circle cx="18" cy="19" r="2.6"/><path d="m8.3 13.3 7.4 4.3M15.7 6.4l-7.4 4.3"/>',
    edit: '<path d="M4 20h4L19 9a2.8 2.8 0 0 0-4-4L4 16z"/><path d="m13.5 6.5 4 4"/>',
    heart: '<path d="M12 20s-7.5-4.6-9.2-9.3C1.6 7.3 4 4 7.3 4c2 0 3.6 1.1 4.7 2.7C13.1 5.1 14.7 4 16.7 4 20 4 22.4 7.3 21.2 10.7 19.5 15.4 12 20 12 20z"/>',
    play: '<path d="M7 4.5v15l12.5-7.5z" fill="currentColor"/>', pause: '<path d="M8 5v14M16 5v14"/>',
    lock: '<rect x="4.5" y="10.5" width="15" height="10.5" rx="2.5"/><path d="M8 10.5V7.5a4 4 0 0 1 8 0v3"/>',
    unlock: '<rect x="4.5" y="10.5" width="15" height="10.5" rx="2.5"/><path d="M8 10.5V7.5a4 4 0 0 1 7.7-1.5"/>',
    trash: '<path d="M4 7h16M9.5 7V4.5h5V7M6.5 7l1 13h9l1-13"/>',
    crop: '<path d="M6 2v14a2 2 0 0 0 2 2h14"/><path d="M2 6h14a2 2 0 0 1 2 2v14"/>',
    sliders: '<path d="M4 6h10M18 6h2M4 12h4M12 12h8M4 18h12M20 18h0"/><circle cx="16" cy="6" r="2"/><circle cx="10" cy="12" r="2"/><circle cx="18" cy="18" r="2"/>',
    sparkle: '<path d="M12 3c.8 4.6 2.4 6.2 7 7-4.6.8-6.2 2.4-7 7-.8-4.6-2.4-6.2-7-7 4.6-.8 6.2-2.4 7-7z"/><path d="M19 16c.3 1.6.9 2.2 2.5 2.5-1.6.3-2.2.9-2.5 2.5-.3-1.6-.9-2.2-2.5-2.5 1.6-.3 2.2-.9 2.5-2.5z"/>',
    text: '<path d="M5 6V4.5h14V6M12 4.5v15M9 19.5h6"/>',
    smile: '<circle cx="12" cy="12" r="9"/><path d="M8.5 14.5a4.5 4.5 0 0 0 7 0"/><path d="M9 9.5h.01M15 9.5h.01"/>',
    scissors: '<circle cx="6" cy="6" r="3"/><circle cx="6" cy="18" r="3"/><path d="M20 4 8.1 15.9M14.5 14.5 20 20M8.1 8.1 12 12"/>',
    mute: '<path d="M11 5 6 9H3v6h3l5 4z"/><path d="m22 9-6 6M16 9l6 6"/>',
    image: '<rect x="3" y="3.5" width="18" height="17" rx="3"/><circle cx="9" cy="9.5" r="2"/><path d="m21 16-5-5L5 20.5"/>',
    video: '<rect x="2.5" y="5.5" width="14" height="13" rx="3"/><path d="m16.5 10.5 5-3v9l-5-3"/>',
    check: '<path d="m5 12.5 4.5 4.5L19 7.5"/>', plus: '<path d="M12 5v14M5 12h14"/>', x: '<path d="M6 6l12 12M18 6 6 18"/>',
    search: '<circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/>',
    sun: '<circle cx="12" cy="12" r="4.2"/><path d="M12 2v2.2M12 19.8V22M4.9 4.9l1.6 1.6M17.5 17.5l1.6 1.6M2 12h2.2M19.8 12H22M4.9 19.1l1.6-1.6M17.5 6.5l1.6-1.6"/>',
    cloud: '<path d="M7 18.5a4.5 4.5 0 0 1-.6-9A6 6 0 0 1 18 10a4.3 4.3 0 0 1-.5 8.5z"/>',
    rain: '<path d="M7 15a4.5 4.5 0 0 1-.6-9A6 6 0 0 1 18 6.5 4.3 4.3 0 0 1 17.5 15z"/><path d="M8 18.5 7 21M12 18.5 11 21M16 18.5 15 21"/>',
    pin: '<path d="M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21z"/><circle cx="12" cy="9.5" r="2.5"/>',
    calendar: '<rect x="3.5" y="5" width="17" height="15.5" rx="3"/><path d="M3.5 10h17M8 3v4M16 3v4"/>',
    crown: '<path d="M3 8l4.5 4L12 5l4.5 7L21 8l-2 11H5z"/>',
    shield: '<path d="M12 3 4.5 6v5.5c0 4.6 3.2 8.3 7.5 9.5 4.3-1.2 7.5-4.9 7.5-9.5V6z"/><path d="m8.8 12 2.2 2.2 4.2-4.4"/>',
    folder: '<path d="M3 7.5A2.5 2.5 0 0 1 5.5 5h4l2 2.5h7A2.5 2.5 0 0 1 21 10v7.5a2.5 2.5 0 0 1-2.5 2.5h-13A2.5 2.5 0 0 1 3 17.5z"/>',
    broom: '<path d="M19 3 12.5 9.5"/><path d="M11 8.5 15.5 13l-1.5 1.5c-1.5 1.5-1 4.5-1 4.5s-5-.5-8-3.5-3.5-8-3.5-8 3 .5 4.5-1z"/><path d="M6.5 15.5 9 13"/>',
    star: '<path d="m12 3.5 2.6 5.3 5.9.9-4.3 4.1 1 5.8L12 16.8l-5.2 2.8 1-5.8-4.3-4.1 5.9-.9z"/>',
    more: '<circle cx="12" cy="5" r="1.4" fill="currentColor"/><circle cx="12" cy="12" r="1.4" fill="currentColor"/><circle cx="12" cy="19" r="1.4" fill="currentColor"/>',
    refresh: '<path d="M20 11a8 8 0 0 0-14.5-4.5L4 8"/><path d="M4 3.5V8h4.5"/><path d="M4 13a8 8 0 0 0 14.5 4.5L20 16"/><path d="M20 20.5V16h-4.5"/>',
    moon: '<path d="M20 14.5A8 8 0 0 1 9.5 4a8 8 0 1 0 10.5 10.5z"/>',
    gift: '<rect x="3.5" y="8" width="17" height="4" rx="1"/><path d="M5 12v8.5h14V12M12 8v12.5"/><path d="M12 8C10 4 6.5 4 6.5 6.3 6.5 8 9 8 12 8c3 0 5.5 0 5.5-1.7C17.5 4 14 4 12 8z"/>',
    flame: '<path d="M12 21c-4 0-6.5-2.7-6.5-6.3 0-4.2 4-6 4.5-11.2 3 2 6.5 5.5 6.5 10 1-.8 1.5-2 1.5-3.2 1.5 1.5 2 3 2 4.5 0 3.6-3 6.2-8 6.2z"/>',
    quote: '<path d="M9.5 7H6a2 2 0 0 0-2 2v3.5h5.5zM9.5 12.5c0 3-1.5 4.5-4 5.5M20 7h-3.5a2 2 0 0 0-2 2v3.5H20zM20 12.5c0 3-1.5 4.5-4 5.5"/>',
    globe: '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c2.6 2.8 3.8 5.8 3.8 9s-1.2 6.2-3.8 9c-2.6-2.8-3.8-5.8-3.8-9S9.4 5.8 12 3z"/>',
    info: '<circle cx="12" cy="12" r="9"/><path d="M12 11v5.5M12 7.5h.01"/>',
    help: '<circle cx="12" cy="12" r="9"/><path d="M9.5 9.3a2.6 2.6 0 0 1 5 .9c0 1.8-2.5 2.2-2.5 3.8M12 17h.01"/>',
    phone: '<rect x="6.5" y="2.5" width="11" height="19" rx="2.5"/><path d="M11 18.5h2"/>',
    chat: '<path d="M4 5.5A2.5 2.5 0 0 1 6.5 3h11A2.5 2.5 0 0 1 20 5.5v8a2.5 2.5 0 0 1-2.5 2.5H10l-4.5 4v-4h0A2.5 2.5 0 0 1 4 13.5z"/>',
    briefcase: '<rect x="3" y="7" width="18" height="13" rx="2.5"/><path d="M8.5 7V5a2 2 0 0 1 2-2h3a2 2 0 0 1 2 2v2M3 12.5h18"/>',
    fingerprint: '<path d="M6.5 18.5c1-1.7 1.5-3.8 1.5-6.5a4 4 0 0 1 8 0c0 1.6-.1 3.2-.5 4.7M12 12c0 3.4-.8 6.3-2.3 8.6M16 19.5c.3-.6.5-1.2.7-1.9"/><path d="M4.4 15.5C4.1 14.4 4 13.2 4 12a8 8 0 0 1 13.8-5.5M20 12c0 .8 0 1.6-.1 2.4"/>',
    copy: '<rect x="8" y="8" width="12.5" height="12.5" rx="2.5"/><path d="M16 8V5.5A2 2 0 0 0 14 3.5H5.5a2 2 0 0 0-2 2V14a2 2 0 0 0 2 2H8"/>',
    rotate: '<path d="M3 12a9 9 0 1 0 3-6.7L3 8"/><path d="M3 3v5h5"/>',
    flip: '<path d="M12 3v18M8 7 3.5 17H8zM16 7l4.5 10H16z"/>',
    undo: '<path d="M9 14 4 9l5-5"/><path d="M4 9h10.5a5.5 5.5 0 0 1 0 11H11"/>', redo: '<path d="m15 14 5-5-5-5"/><path d="M20 9H9.5a5.5 5.5 0 0 0 0 11H13"/>',
    palette: '<path d="M12 3a9 9 0 0 0 0 18c1.2 0 1.8-.8 1.8-1.7 0-1.3-1-1.6-1-2.8 0-1 .8-1.7 1.8-1.7H17a4 4 0 0 0 4-4C21 6.5 17 3 12 3z"/><circle cx="7.5" cy="11" r="1.2" fill="currentColor"/><circle cx="10" cy="7" r="1.2" fill="currentColor"/><circle cx="15" cy="7.2" r="1.2" fill="currentColor"/>',
    layers: '<path d="m12 3 9 5-9 5-9-5z"/><path d="m3 13 9 5 9-5"/>',
    wind: '<path d="M3 8h11a3 3 0 1 0-3-3M3 12h16a3 3 0 1 1-3 3M3 16h7"/>',
    drop: '<path d="M12 3s6.5 7 6.5 11.5a6.5 6.5 0 0 1-13 0C5.5 10 12 3 12 3z"/>',
    mapcity: '<path d="M3 21h18M5 21V9l5-3v15M10 21V4l8 4v13M13 10h2M13 13h2M13 16h2"/>',
    language: '<path d="M4 5h9M8.5 3v2c0 4-2 7-5 8.5M6 9c1 2 3 3.5 5.5 4.5"/><path d="m12.5 21 4-10 4 10M14 17.5h5"/>',
    sound: '<path d="M11 5 6 9H3v6h3l5 4z"/><path d="M15.5 8.5a5 5 0 0 1 0 7M18.5 5.5a9 9 0 0 1 0 13"/>',
    tray: '<path d="M4 13h4l1.5 2.5h5L16 13h4"/><path d="M5.5 5h13L21 13v5.5a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V13z"/>',
    box: '<path d="M21 8 12 3 3 8v8l9 5 9-5z"/><path d="m3 8 9 5 9-5M12 13v8"/>',
    ad: '<rect x="3" y="5" width="18" height="14" rx="3"/><path d="m7 15 2.2-6h.6L12 15M7.7 13.2h3.6M14.5 9v6h1.5a3 3 0 0 0 0-6z"/>',
  };
  function icon(name, size = 22, color = 'currentColor', sw = 2) {
    return `<svg width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="${color}" stroke-width="${sw}" stroke-linecap="round" stroke-linejoin="round" style="color:${color};flex:none">${ICON_PATHS[name] || ''}</svg>`;
  }

  // ---------------------------------------------------------------- Source badges (generic, not WhatsApp's logo)
  function sourceBadge(business, size = 52) {
    const bg = business ? 'linear-gradient(135deg,#1CC59A,#0B6E52)' : 'linear-gradient(135deg,#3DDC6E,#0E8540)';
    return `<div style="width:${size}px;height:${size}px;border-radius:${size * .3}px;background:${bg};display:grid;place-items:center;box-shadow:0 6px 14px rgba(14,133,64,.28);flex:none">
      ${icon(business ? 'briefcase' : 'chat', size * .5, '#fff', 2.2)}</div>`;
  }

  // ---------------------------------------------------------------- Status ring around content
  function ringSvg(n, color = '#25D366', sw = 3, track = null) {
    let arcs = '';
    if (n <= 1) arcs = `<circle cx="50" cy="50" r="46" />`;
    else {
      const slot = 360 / n, gap = Math.min(14, slot * .3);
      for (let i = 0; i < n; i++) arcs += `<path d="${arc(50, 50, 46, i * slot + gap / 2, (i + 1) * slot - gap / 2)}"/>`;
    }
    return `<svg viewBox="0 0 100 100" style="position:absolute;inset:0;width:100%;height:100%">${track ? `<circle cx="50" cy="50" r="46" fill="none" stroke="${track}" stroke-width="${sw}"/>` : ''}<g fill="none" stroke="${color}" stroke-width="${sw}" stroke-linecap="round">${arcs}</g></svg>`;
  }

  // ---------------------------------------------------------------- Sample illustrations
  // Flat, layered vector scenes used as sample status photos. viewBox 300x400.
  const SC = {
    sunset: () => `<defs><linearGradient id="a" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FF8A5B"/><stop offset=".55" stop-color="#FFC371"/><stop offset="1" stop-color="#FFE3A3"/></linearGradient></defs>
      <rect width="300" height="400" fill="url(#a)"/><circle cx="150" cy="215" r="58" fill="#FFF3C4"/>
      <path d="M0 240 Q75 205 150 238 T300 230 V400 H0z" fill="#F08A5D"/><path d="M0 285 Q90 245 190 280 T300 270 V400 H0z" fill="#B8505A"/>
      <path d="M0 330 Q120 300 300 330 V400 H0z" fill="#6A2C70"/><path d="M40 160 q8-6 16 0 q8-6 16 0" fill="none" stroke="#7a3b3b" stroke-width="3"/><path d="M200 130 q6-5 12 0 q6-5 12 0" fill="none" stroke="#7a3b3b" stroke-width="2.5"/>`,
    mountains: () => `<defs><linearGradient id="a" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7FD3F7"/><stop offset="1" stop-color="#DDF4FF"/></linearGradient></defs>
      <rect width="300" height="400" fill="url(#a)"/><circle cx="225" cy="90" r="26" fill="#FFF6D5"/>
      <path d="M-20 290 L90 130 L170 240 L230 170 L330 290z" fill="#5B7FA6"/><path d="M90 130 L112 162 L98 158 L86 172 L74 152z" fill="#fff"/><path d="M230 170 L248 196 L236 192 L226 202 L216 190z" fill="#fff"/>
      <path d="M0 300 Q80 250 160 290 T300 280 V400 H0z" fill="#3BA776"/><path d="M0 340 Q120 300 300 335 V400 H0z" fill="#21865A"/>
      ${[30, 60, 250, 275].map((x, i) => `<path d="M${x} ${330 + i % 2 * 8} l12 -40 l12 40z" fill="#145C3D"/>`).join('')}`,
    beach: () => `<defs><linearGradient id="a" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4FC3F7"/><stop offset="1" stop-color="#B3E5FC"/></linearGradient></defs>
      <rect width="300" height="400" fill="url(#a)"/><circle cx="80" cy="80" r="30" fill="#FFF59D"/>
      <rect y="200" width="300" height="90" fill="#0288D1"/><path d="M0 215 q25 -8 50 0 t50 0 t50 0 t50 0 t50 0 t50 0" fill="none" stroke="#B3E5FC" stroke-width="3"/>
      <path d="M0 280 Q150 250 300 285 V400 H0z" fill="#FFE0A3"/><path d="M215 330 C220 270 235 230 262 205" stroke="#8D5A3B" stroke-width="8" fill="none" stroke-linecap="round"/>
      <g fill="#2E9D5B"><path d="M262 205 q-40 -10 -60 15 q30 -12 60 -15z"/><path d="M262 205 q35 -25 60 -5 q-30 -5 -60 5z"/><path d="M262 205 q-5 -40 25 -55 q-20 25 -25 55z"/><path d="M262 205 q-45 15 -50 45 q15 -30 50 -45z"/></g>`,
    city: () => `<defs><linearGradient id="a" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#1A1F4B"/><stop offset=".7" stop-color="#5C3D8F"/><stop offset="1" stop-color="#F06292"/></linearGradient></defs>
      <rect width="300" height="400" fill="url(#a)"/><circle cx="220" cy="80" r="20" fill="#FFF8E1"/>${Array.from({ length: 22 }, (_, i) => `<circle cx="${(i * 67) % 300}" cy="${(i * 41) % 170}" r="1.3" fill="#fff" opacity=".8"/>`).join('')}
      ${[[0, 230, 50], [45, 190, 40], [80, 250, 55], [130, 170, 45], [170, 215, 50], [215, 180, 40], [250, 240, 60]].map(([x, y, w]) => `<rect x="${x}" y="${y}" width="${w}" height="${400 - y}" fill="#221A3D"/>` + Array.from({ length: 14 }, (_, k) => `<rect x="${x + 7 + (k % 3) * 13}" y="${y + 12 + Math.floor(k / 3) * 22}" width="7" height="10" fill="#FFD54F" opacity="${(k * 7 + x) % 3 ? .9 : .25}"/>`).join('')).join('')}`,
    flowers: () => `<rect width="300" height="400" fill="#FCE4EC"/><circle cx="60" cy="70" r="90" fill="#F8BBD0" opacity=".6"/>
      ${[[80, 190, '#EC407A'], [190, 150, '#FF7043'], [150, 260, '#AB47BC'], [235, 270, '#EC407A'], [60, 300, '#FFCA28']].map(([x, y, c]) => `<path d="M${x} ${y + 20} Q${x - 10} ${y + 120} ${x + 5} 400" stroke="#43A047" stroke-width="5" fill="none"/><g transform="translate(${x} ${y})">${[0, 60, 120, 180, 240, 300].map(a => `<ellipse rx="13" ry="24" cy="-20" fill="${c}" transform="rotate(${a})"/>`).join('')}<circle r="11" fill="#FFF176"/></g>`).join('')}`,
    coffee: () => `<rect width="300" height="400" fill="#EFE3D3"/><rect y="270" width="300" height="130" fill="#C69C6D"/>
      <ellipse cx="150" cy="275" rx="95" ry="20" fill="#fff"/><path d="M85 175 h130 l-12 95 a20 20 0 0 1 -20 17 h-66 a20 20 0 0 1 -20 -17z" fill="#fff"/>
      <path d="M215 195 a26 26 0 0 1 0 52" stroke="#fff" stroke-width="12" fill="none"/><ellipse cx="150" cy="178" rx="62" ry="12" fill="#6D4C41"/><path d="M135 178 q15 -8 30 0 q-15 8 -30 0" fill="#D7B899"/>
      <path d="M125 150 q-10 -20 5 -35 q10 -12 -2 -30 M155 150 q-10 -20 5 -35 q10 -12 -2 -30 M185 150 q-10 -20 5 -35" stroke="#fff" stroke-width="5" fill="none" opacity=".8" stroke-linecap="round"/>`,
    diya: () => `<defs><radialGradient id="g" cx=".5" cy=".55" r=".6"><stop offset="0" stop-color="#7A2E8E"/><stop offset="1" stop-color="#2B0B3F"/></radialGradient><radialGradient id="f" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#FFE082" stop-opacity=".9"/><stop offset="1" stop-color="#FFB300" stop-opacity="0"/></radialGradient></defs>
      <rect width="300" height="400" fill="url(#g)"/>${Array.from({ length: 30 }, (_, i) => `<circle cx="${(i * 53) % 300}" cy="${(i * 37) % 220}" r="${1 + i % 3 * .6}" fill="#FFD54F" opacity=".7"/>`).join('')}
      <circle cx="150" cy="235" r="90" fill="url(#f)"/><path d="M150 180 q22 30 0 58 q-22 -28 0 -58z" fill="#FFCA28"/><path d="M150 200 q10 16 0 34 q-10 -18 0 -34z" fill="#FFF8E1"/>
      <path d="M78 250 q72 70 144 0 q-10 -12 -144 0z" fill="#E65100"/><path d="M78 250 q72 14 144 0" fill="none" stroke="#FFB74D" stroke-width="4"/>
      <g fill="#FFB74D">${[100, 125, 150, 175, 200].map(x => `<circle cx="${x}" cy="272" r="4"/>`).join('')}</g>`,
    kites: () => `<defs><linearGradient id="a" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#29B6F6"/><stop offset="1" stop-color="#E1F5FE"/></linearGradient></defs>
      <rect width="300" height="400" fill="url(#a)"/><circle cx="240" cy="70" r="28" fill="#FFF59D"/>
      ${[[90, 110, '#E53935', 15], [200, 170, '#FDD835', -10], [130, 230, '#8E24AA', 5]].map(([x, y, c, r]) => `<g transform="translate(${x} ${y}) rotate(${r})"><path d="M0 -36 L28 0 L0 36 L-28 0z" fill="${c}"/><path d="M0 -36 V36 M-28 0 H28" stroke="#fff" stroke-width="2" opacity=".7"/><path d="M0 36 q-10 30 6 60 q14 30 -6 70" stroke="#455A64" stroke-width="1.5" fill="none"/></g>`).join('')}
      <path d="M0 360 Q150 330 300 360 V400 H0z" fill="#66BB6A"/>`,
    rain: () => `<defs><linearGradient id="a" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#546E7A"/><stop offset="1" stop-color="#B0BEC5"/></linearGradient></defs>
      <rect width="300" height="400" fill="url(#a)"/><g fill="#ECEFF1" opacity=".9"><ellipse cx="110" cy="90" rx="70" ry="32"/><ellipse cx="170" cy="78" rx="60" ry="36"/><ellipse cx="210" cy="100" rx="55" ry="26"/></g>
      ${Array.from({ length: 40 }, (_, i) => `<path d="M${(i * 37) % 300} ${130 + (i * 53) % 220} l-6 16" stroke="#E3F2FD" stroke-width="2" stroke-linecap="round" opacity=".8"/>`).join('')}
      <path d="M95 300 a55 55 0 0 1 110 0z" fill="#FFCA28"/><path d="M150 300 v60 q0 12 -12 12" stroke="#37474F" stroke-width="5" fill="none" stroke-linecap="round"/>`,
    cake: () => `<rect width="300" height="400" fill="#FFF3E0"/>${Array.from({ length: 24 }, (_, i) => `<rect x="${(i * 47) % 300}" y="${(i * 29) % 400}" width="6" height="12" rx="2" fill="${['#EC407A', '#42A5F5', '#FFCA28', '#66BB6A'][i % 4]}" transform="rotate(${i * 25} ${(i * 47) % 300} ${(i * 29) % 400})"/>`).join('')}
      <rect x="70" y="220" width="160" height="90" rx="12" fill="#F48FB1"/><rect x="85" y="170" width="130" height="58" rx="10" fill="#FFF"/><path d="M85 190 q16 14 32 0 t32 0 t33 0 t33 0" fill="#F8BBD0"/>
      <rect x="60" y="305" width="180" height="14" rx="7" fill="#8D6E63"/>${[115, 150, 185].map(x => `<rect x="${x - 4}" y="138" width="8" height="34" rx="3" fill="#7E57C2"/><path d="M${x} 118 q8 10 0 20 q-8 -10 0 -20z" fill="#FFA000"/>`).join('')}`,
    forest: () => `<rect width="300" height="400" fill="#E8F5E9"/><circle cx="150" cy="110" r="70" fill="#FFF9C4"/>
      ${[[20, 1.2, '#2E7D32'], [80, 1, '#388E3C'], [150, 1.4, '#1B5E20'], [220, 1.1, '#43A047'], [280, 1.3, '#2E7D32']].map(([x, s, c]) => `<g transform="translate(${x} 400) scale(${s})"><rect x="-5" y="-60" width="10" height="60" fill="#5D4037"/><path d="M0 -230 L45 -120 H25 L55 -50 H-55 L-25 -120 H-45z" fill="${c}"/></g>`).join('')}`,
    aurora: () => `<defs><linearGradient id="a" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#03122B"/><stop offset="1" stop-color="#0B3D4F"/></linearGradient><linearGradient id="b" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#25D366" stop-opacity="0"/><stop offset=".5" stop-color="#25D366" stop-opacity=".8"/><stop offset="1" stop-color="#12A884" stop-opacity="0"/></linearGradient></defs>
      <rect width="300" height="400" fill="url(#a)"/>${Array.from({ length: 35 }, (_, i) => `<circle cx="${(i * 71) % 300}" cy="${(i * 43) % 260}" r="1.2" fill="#fff" opacity=".8"/>`).join('')}
      <path d="M-20 160 C60 80 140 200 320 110 L320 170 C150 260 60 140 -20 230z" fill="url(#b)" opacity=".75"/><path d="M-20 120 C80 60 170 150 320 70 L320 100 C170 180 80 100 -20 160z" fill="url(#b)" opacity=".45"/>
      <path d="M0 330 L60 270 L110 320 L170 250 L240 320 L300 280 V400 H0z" fill="#06202B"/>`,
    lotus: () => `<rect width="300" height="400" fill="#E0F7FA"/><rect y="250" width="300" height="150" fill="#4DD0E1"/>
      <g transform="translate(150 260)">${[-60, -30, 0, 30, 60].map(a => `<ellipse rx="22" ry="62" cy="-48" fill="${a === 0 ? '#F48FB1' : '#F8BBD0'}" transform="rotate(${a})"/>`).join('')}<ellipse rx="70" ry="14" cy="8" fill="#26A69A"/></g>`,
    fireworks: () => `<rect width="300" height="400" fill="#120A2E"/>${[[80, 110, '#FFD54F'], [210, 150, '#F06292'], [140, 230, '#4FC3F7']].map(([x, y, c]) => Array.from({ length: 16 }, (_, k) => { const a = k * Math.PI / 8; return `<path d="M${x + Math.cos(a) * 12} ${y + Math.sin(a) * 12} L${x + Math.cos(a) * 46} ${y + Math.sin(a) * 46}" stroke="${c}" stroke-width="3" stroke-linecap="round"/><circle cx="${x + Math.cos(a) * 52}" cy="${y + Math.sin(a) * 52}" r="2.5" fill="${c}"/>`; }).join('')).join('')}
      <path d="M0 360 L40 330 L60 345 L100 310 L150 340 L200 300 L250 335 L300 320 V400 H0z" fill="#06030F"/>`,
    tea: () => `<rect width="300" height="400" fill="#FBE9E7"/><circle cx="230" cy="80" r="50" fill="#FFCCBC"/><rect y="290" width="300" height="110" fill="#A1887F"/>
      <path d="M95 200 h110 l-10 80 a14 14 0 0 1 -14 12 h-62 a14 14 0 0 1 -14 -12z" fill="#D84315"/><ellipse cx="150" cy="202" rx="55" ry="10" fill="#BF8A5A"/><path d="M205 215 a18 18 0 0 1 0 38" stroke="#D84315" stroke-width="9" fill="none"/>
      <path d="M135 180 q-8 -14 4 -26 M160 180 q-8 -14 4 -26" stroke="#8D6E63" stroke-width="4" fill="none" stroke-linecap="round" opacity=".6"/>`,
    desert: () => `<defs><linearGradient id="a" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFB74D"/><stop offset="1" stop-color="#FFE0B2"/></linearGradient></defs><rect width="300" height="400" fill="url(#a)"/><circle cx="90" cy="120" r="40" fill="#FFF3E0"/>
      <path d="M0 280 Q100 220 200 270 T300 260 V400 H0z" fill="#F4A261"/><path d="M0 330 Q150 280 300 330 V400 H0z" fill="#E76F51"/><path d="M220 300 v-60 M220 270 h-15 v-20 M220 260 h15 v-25" stroke="#2A9D8F" stroke-width="10" stroke-linecap="round" fill="none"/>`,
    portrait: (hue = 140) => `<rect width="300" height="400" fill="hsl(${hue} 55% 82%)"/><circle cx="230" cy="70" r="60" fill="hsl(${hue} 60% 90%)"/><circle cx="150" cy="165" r="56" fill="#C68B5E"/><path d="M92 160 q0-70 58-72 q60 2 60 66 q-14 -40 -60 -42 q-46 4 -58 48z" fill="#2B1B12"/><path d="M60 400 q0-130 90-130 q90 0 90 130z" fill="hsl(${(hue + 180) % 360} 55% 48%)"/>`,
  };
  const SCENES = Object.keys(SC).filter(k => k !== 'portrait');
  function scene(kind, extra = '', filter = '') {
    const body = typeof SC[kind] === 'function' ? SC[kind]() : SC.sunset();
    return uniq(`<svg class="art" viewBox="0 0 300 400" preserveAspectRatio="xMidYMid slice" xmlns="http://www.w3.org/2000/svg" style="${filter ? `filter:${filter}` : ''}">${body}${extra}</svg>`);
  }

  // Simple illustrated avatar (fictional) for notification/event cards.
  function avatar(seed = 0, size = 40) {
    const skins = ['#F1C27D', '#C68B5E', '#8D5524', '#E0AC69', '#FFDBAC'];
    const hair = ['#2B1B12', '#4E342E', '#111', '#6D4C41', '#3E2723'];
    const bgs = ['#C8E6C9', '#B2EBF2', '#FFE0B2', '#F8BBD0', '#D1C4E9'];
    const i = seed % 5;
    return `<svg width="${size}" height="${size}" viewBox="0 0 40 40"><circle cx="20" cy="20" r="20" fill="${bgs[i]}"/><circle cx="20" cy="17" r="8" fill="${skins[i]}"/><path d="M11.5 16 q0-10 8.5-10 q9 0 8.5 10 q-2-6-8.5-6 q-6.5 0-8.5 6z" fill="${hair[(i + 2) % 5]}"/><path d="M6 38 q2-11 14-11 q12 0 14 11z" fill="${['#0E8540', '#12A884', '#F57C00', '#7E57C2', '#E91E63'][i]}"/></svg>`;
  }

  // Donut chart
  function donut(parts, size = 150, sw = 18, progress = 1) {
    const r = 50 - sw / 2 / (size / 100), C = 2 * Math.PI * r;
    let off = 0, segs = '';
    const total = parts.reduce((s, p) => s + p.v, 0);
    for (const p of parts) {
      const len = p.v / total * C * progress;
      segs += `<circle cx="50" cy="50" r="${r}" fill="none" stroke="${p.c}" stroke-width="${sw / (size / 100)}" stroke-dasharray="${Math.max(0, len - 1)} ${C}" stroke-dashoffset="${-off}" transform="rotate(-90 50 50)" stroke-linecap="butt"/>`;
      off += p.v / total * C * progress;
    }
    return `<svg width="${size}" height="${size}" viewBox="0 0 100 100"><circle cx="50" cy="50" r="${r}" fill="none" stroke="#E6EEE9" stroke-width="${sw / (size / 100)}"/>${segs}</svg>`;
  }

  // Decorative background status ring (for marketing canvases)
  function bgRing(size, color = 'rgba(255,255,255,.12)', sw = 2, n = 7) {
    return `<svg width="${size}" height="${size}" viewBox="0 0 100 100" style="overflow:visible">${ringSvg(n, color, sw).replace(/<svg[^>]*>|<\/svg>/g, '')}</svg>`;
  }

  return { mark, appIcon, icon, sourceBadge, ringSvg, scene, SCENES, avatar, donut, bgRing, arc };
})();
