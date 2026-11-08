// Renders the promo timeline frame by frame with headless Chrome and encodes H.264 with ffmpeg.
//   node make_video.js preview <cut> <fmt> <t1,t2,...>    -> _preview/vid_<cut>_<fmt>_<t>.jpg
//   node make_video.js render  <cut> <fmt> <out.mp4> [fps]  (video only; audio is muxed by mux.py)
const path = require('path');
const fs = require('fs');
const { spawn, execFileSync } = require('child_process');
const puppeteer = require('./tools/node_modules/puppeteer-core');
const CHROME = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const FFMPEG = execFileSync('python', ['-c', 'import imageio_ffmpeg;print(imageio_ffmpeg.get_ffmpeg_exe())']).toString().trim();
const ROOT = path.resolve(__dirname, '..');

(async () => {
  const [mode, cut, fmt, arg, fpsArg] = process.argv.slice(2);
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--allow-file-access-from-files', '--font-render-hinting=none', '--force-color-profile=srgb'] });
  const page = await browser.newPage();
  const [w, h] = fmt === 'v' ? [1080, 1920] : [1920, 1080];
  await page.setViewport({ width: w, height: h, deviceScaleFactor: 1 });
  await page.goto('file:///' + path.join(__dirname, 'video.html').replace(/\\/g, '/') + `?cut=${cut}&fmt=${fmt}`, { waitUntil: 'load' });
  await page.waitForFunction('window.__ready === true');
  const dur = await page.evaluate(() => window.DURATION);

  if (mode === 'preview') {
    for (const t of arg.split(',').map(Number)) {
      await page.evaluate(t => window.setT(t), t);
      await page.screenshot({ path: path.join(ROOT, `_preview/vid_${cut}_${fmt}_${t}.jpg`), type: 'jpeg', quality: 80 });
    }
    console.log('duration', dur.toFixed(2));
  } else {
    const fps = +(fpsArg || 30);
    const out = path.join(ROOT, arg);
    fs.mkdirSync(path.dirname(out), { recursive: true });
    const ff = spawn(FFMPEG, ['-y', '-f', 'image2pipe', '-framerate', String(fps), '-c:v', 'mjpeg', '-i', '-', '-c:v', 'libx264', '-preset', 'slow', '-crf', '17', '-pix_fmt', 'yuv420p', '-r', String(fps), '-movflags', '+faststart', out], { stdio: ['pipe', 'ignore', 'pipe'] });
    let err = ''; ff.stderr.on('data', d => { err += d; if (err.length > 20000) err = err.slice(-5000); });
    const n = Math.round(dur * fps);
    const t0 = Date.now();
    for (let i = 0; i < n; i++) {
      await page.evaluate(t => window.setT(t), i / fps);
      const buf = await page.screenshot({ type: 'jpeg', quality: 95 });
      if (!ff.stdin.write(buf)) await new Promise(r => ff.stdin.once('drain', r));
      if (i % 150 === 0) console.log(`${cut}/${fmt} frame ${i}/${n}  ${((Date.now() - t0) / 1000).toFixed(0)}s`);
    }
    ff.stdin.end();
    await new Promise((res, rej) => ff.on('close', c => c === 0 ? res() : rej(new Error('ffmpeg failed\n' + err))));
    console.log('wrote', arg, n, 'frames,', dur.toFixed(2), 's');
  }
  await browser.close();
})().catch(e => { console.error(e); process.exit(1); });
