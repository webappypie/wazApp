// Renders compositions to PNG/JPG with the locally installed Chrome (puppeteer-core).
// Usage: node render.js <manifest.json | id> [outFile] [scale]
//   manifest.json: [{ "id": "...", "out": "relative/path.png", "scale": 1, "format": "png|jpg", "alpha": false }]
const path = require('path');
const fs = require('fs');
const puppeteer = require('./tools/node_modules/puppeteer-core');

const CHROME = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const ROOT = path.resolve(__dirname, '..');

(async () => {
  const arg = process.argv[2];
  let jobs;
  if (arg.endsWith('.json')) jobs = JSON.parse(fs.readFileSync(arg, 'utf8'));
  else jobs = [{ id: arg, out: process.argv[3] || `_preview/${arg}.png`, scale: +(process.argv[4] || 1) }];
  const only = process.env.ONLY ? new RegExp(process.env.ONLY) : null;
  if (only) jobs = jobs.filter(j => only.test(j.id) || only.test(j.out));

  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--allow-file-access-from-files', '--font-render-hinting=none', '--force-color-profile=srgb'] });
  const page = await browser.newPage();
  for (const j of jobs) {
    const url = 'file:///' + path.join(__dirname, 'render.html').replace(/\\/g, '/') + '?id=' + encodeURIComponent(j.id);
    await page.setViewport({ width: 100, height: 100, deviceScaleFactor: j.scale || 1 });
    await page.goto(url, { waitUntil: 'load' });
    await page.waitForFunction('window.__ready === true', { timeout: 20000 });
    const { w, h } = await page.evaluate(() => { const s = document.getElementById('stage'); return { w: s.offsetWidth, h: s.offsetHeight }; });
    await page.setViewport({ width: w, height: h, deviceScaleFactor: j.scale || 1 });
    await new Promise(r => setTimeout(r, 60));
    const out = path.join(ROOT, j.out);
    fs.mkdirSync(path.dirname(out), { recursive: true });
    const jpg = (j.format || path.extname(out).slice(1)) === 'jpg';
    await page.screenshot({ path: out, type: jpg ? 'jpeg' : 'png', quality: jpg ? 92 : undefined, omitBackground: !!j.alpha, clip: { x: 0, y: 0, width: w, height: h } });
    console.log(`${j.out}  ${w * (j.scale || 1)}x${h * (j.scale || 1)}`);
  }
  await browser.close();
})().catch(e => { console.error(e); process.exit(1); });
