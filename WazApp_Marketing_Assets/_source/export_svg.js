// Exports editable vector sources (SVG) for the logo mark, lockups and app icons.
// Wordmark SVGs embed Sora (OFL) so they render identically without the font installed.
const fs = require('fs'), path = require('path'), vm = require('vm');
const ctx = {}; vm.createContext(ctx);
vm.runInContext(fs.readFileSync(path.join(__dirname, 'lib/art.js'), 'utf8') + ';this.ART=ART;', ctx);
const ART = ctx.ART;
const ROOT = path.resolve(__dirname, '..');
const w = (p, s) => { const f = path.join(ROOT, p); fs.mkdirSync(path.dirname(f), { recursive: true }); fs.writeFileSync(f, s); console.log(p); };
const sora = fs.readFileSync(path.join(__dirname, 'fonts/Sora.ttf')).toString('base64');
const jak = fs.readFileSync(path.join(__dirname, 'fonts/PlusJakartaSans.ttf')).toString('base64');
const fontCss = `<style>@font-face{font-family:Sora;src:url(data:font/ttf;base64,${sora});font-weight:100 800}@font-face{font-family:Jakarta;src:url(data:font/ttf;base64,${jak});font-weight:200 800}</style>`;
const inner = (svg) => svg.replace(/^<svg[^>]*>/, '').replace(/<\/svg>\s*$/, '');

w('branding/logo/svg/wazapp_mark.svg', ART.mark().replace('<svg ', '<svg width="1024" height="1024" '));
w('branding/logo/svg/wazapp_mark_white.svg', ART.mark({ ring: '#FFFFFF', glyph: '#FFFFFF', spark: '#FFFFFF' }).replace('<svg ', '<svg width="1024" height="1024" '));
w('branding/logo/svg/wazapp_mark_mono_dark.svg', ART.mark({ ring: '#0B4D2C', glyph: '#0B4D2C', spark: '#0B4D2C' }).replace('<svg ', '<svg width="1024" height="1024" '));
for (const dark of [false, true]) {
  const m = ART.mark(dark ? { glyph: '#FFFFFF' } : {});
  const c1 = dark ? '#FFFFFF' : '#0B4D2C', c2 = dark ? '#5BD98A' : '#0E8540';
  const lock = (tag) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 ${tag ? 290 : 240}" width="2000" height="${tag ? 580 : 480}">${fontCss}
  <svg x="0" y="${tag ? 45 : 20}" width="200" height="200" viewBox="0 0 100 100">${inner(m)}</svg>
  <text x="235" y="${tag ? 170 : 165}" font-family="Sora" font-weight="800" font-size="160" letter-spacing="-4.8" fill="${c1}">Waz<tspan fill="${c2}">App</tspan></text>
  ${tag ? `<text x="240" y="245" font-family="Jakarta" font-weight="600" font-size="48" letter-spacing="2.9" fill="${dark ? '#E6F5EC' : '#3D5446'}">Save. Style. Share.</text>` : ''}</svg>`;
  w(`branding/logo/svg/wazapp_logo_horizontal_${dark ? 'dark' : 'light'}.svg`, lock(false));
  w(`branding/logo/svg/wazapp_logo_horizontal_tagline_${dark ? 'dark' : 'light'}.svg`, lock(true));
}
for (const v of ['primary', 'dark', 'light', 'teal', 'gold', 'mono']) {
  w(`app_icon/svg/wazapp_icon_${v}.svg`, ART.appIcon({ variant: v }));
  w(`app_icon/svg/wazapp_icon_${v}_rounded.svg`, ART.appIcon({ variant: v, rounded: true }));
}
w('website_assets/favicons/favicon.svg', ART.appIcon({ rounded: true, size: 32 }));
