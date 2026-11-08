"""Writes ../README.md: overview, honesty notes and a full inventory of every deliverable
(dimensions, format, platform, source/editability). Run after rendering."""
import os, re, subprocess
from PIL import Image
import imageio_ffmpeg

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
FF = imageio_ffmpeg.get_ffmpeg_exe()
SKIP = {'_source', '_preview', '_work'}

PLATFORM = [
    ('app_icon/store/google_play', 'Google Play icon (32-bit PNG, ≤1 MB)'), ('app_icon/store/app_store', 'App Store icon (no alpha)'),
    ('app_icon/android_adaptive', 'Android adaptive icon layer'), ('app_icon/svg', 'Vector source'), ('app_icon/variations', 'Alternative icon'),
    ('app_icon/wazapp_icon_system', 'Brand board'), ('branding/logo/svg', 'Vector source (editable)'), ('branding/logo', 'Logo (transparent PNG)'),
    ('branding/tagline', 'Tagline lockup'), ('branding/splash', 'Splash screen'),
    ('store_screenshots/google_play', 'Google Play phone screenshot'), ('store_screenshots/app_store', 'App Store 6.9" screenshot (concept)'),
    ('store_screenshots/feature_showcase', 'Website / social / deck feature image'), ('store_screenshots/raw_app_screens', 'Raw app screen (mockup source)'),
    ('cover_graphics/google_play_feature', 'Google Play feature graphic'), ('cover_graphics/facebook', 'Facebook page cover'), ('cover_graphics', 'Main cover image'),
    ('seo_images', 'Website SEO feature image'), ('website_assets/favicons', 'Favicon / web app icon'), ('website_assets/wazapp_open_graph', 'Open Graph / Twitter card'),
    ('website_assets', 'Website'), ('social_media/instagram_facebook_feed', 'Instagram & Facebook feed (4:5)'), ('social_media/square', 'Instagram & Facebook feed (1:1)'),
    ('social_media/stories', 'Instagram / Facebook Stories'), ('reels/covers', 'Reel / Shorts cover'), ('reels/', 'Instagram Reels · Facebook Reels · YouTube Shorts'),
    ('youtube/thumbnails', 'YouTube thumbnail'), ('youtube/channel_art', 'YouTube channel banner'), ('youtube/', 'YouTube (16:9)'),
    ('brand_guidelines', 'Brand guidelines'), ('captions_and_hashtags', 'Publishing copy'), ('canva_designs', 'Canva notes'),
]
def platform(p):
    for pre, name in PLATFORM:
        if p.startswith(pre): return name
    return ''

def video_info(p):
    out = subprocess.run([FF, '-i', p], capture_output=True, text=True).stderr
    d = re.search(r'Duration: (\d+):(\d+):([\d.]+)', out); s = re.search(r', (\d{3,4})x(\d{3,4})', out); fps = re.search(r'([\d.]+) fps', out)
    secs = int(d.group(1)) * 3600 + int(d.group(2)) * 60 + float(d.group(3))
    return f"{s.group(1)}×{s.group(2)}", f"MP4 H.264 {fps.group(1)} fps + AAC 48 kHz, {secs:.1f} s"

rows = []
for dp, dns, fns in os.walk(ROOT):
    dns[:] = sorted(d for d in dns if d not in SKIP)
    rel = os.path.relpath(dp, ROOT).replace('\\', '/')
    if rel == '.': continue
    for f in sorted(fns):
        p = os.path.join(dp, f); r = f'{rel}/{f}'; ext = f.rsplit('.', 1)[-1].lower()
        if ext in ('png', 'jpg'):
            im = Image.open(p); dim = f'{im.width}×{im.height}'; fmt = f"{ext.upper()} {'RGBA (transparent)' if im.mode == 'RGBA' else 'RGB'}"
            src = 'Re-export from `_source` (HTML/SVG template)'
        elif ext == 'mp4':
            dim, fmt = video_info(p); src = 'Re-render: `_source/make_video.js` + `music.py` + `mux.py`'
        elif ext == 'svg': dim, fmt, src = 'vector', 'SVG', 'Editable vector (Illustrator, Figma, Inkscape, Canva upload)'
        elif ext == 'pdf': dim, fmt, src = '1920×1080 pages', 'PDF', 'Pages: `brand_guidelines/pages/*.png`; source `_source/lib/marketing.js`'
        elif ext in ('srt',): dim, fmt, src = '—', 'SubRip captions (English)', 'Generated from on-screen text'
        elif ext == 'md': dim, fmt, src = '—', 'Markdown', 'Editable text'
        else: continue
        rows.append(f"| `{r}` | {dim} | {fmt} | {platform(r)} | {src} |")

HEAD = open(os.path.join(HERE, 'README_HEAD.md'), encoding='utf8').read()
open(os.path.join(ROOT, 'README.md'), 'w', encoding='utf8').write(
    HEAD + f"\n## Asset inventory ({len(rows)} files)\n\n| File | Dimensions | Format | Platform / use | Source & editability |\n|---|---|---|---|---|\n" + '\n'.join(rows) + '\n')
print(len(rows), 'rows')
