"""Mux rendered video + synthesized soundtrack, loudness-normalise to -14 LUFS (social/YouTube target),
and write SRT caption files from the on-screen text in lib/video.js.
Usage: python -I mux.py"""
import os, re, subprocess, imageio_ffmpeg

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
FF = imageio_ffmpeg.get_ffmpeg_exe()
SRC = open(os.path.join(HERE, 'lib', 'video.js'), encoding='utf8').read()

JOBS = [
    ('c15', 'v', 'reels/wazapp_reel_15s_1080x1920.mp4'),
    ('main', 'v', 'reels/wazapp_reel_main_44s_1080x1920.mp4'),
    ('long', 'v', 'reels/wazapp_reel_detailed_60s_1080x1920.mp4'),
    ('main', 'h', 'youtube/wazapp_promo_main_44s_1920x1080.mp4'),
    ('long', 'h', 'youtube/wazapp_promo_detailed_60s_1920x1080.mp4'),
]

def scenes(cut):
    body = re.search(cut + r":\s*\[(.*?)\]\s*,?\n", SRC).group(1)
    return [(k, float(d)) for k, d in re.findall(r"\['(\w+)',\s*([\d.]+)\]", body)]

def clean(s):
    s = re.sub(r"\$\{em\('([^']*)'\)\}", r"\1", s)
    return re.sub(r"\s+", " ", s.replace('<br>', ' ').replace('&amp;', '&')).strip()

CAPS = {k: f"{clean(t)} — {s}" for k, t, s in re.findall(r"(\w+): feature\(\{ kicker: '[^']*', title: `([^`]*)`, sub: '([^']*)'", SRC)}
CAPS['intro'] = 'WazApp — Save. Style. Share.'
CAPS['hook'] = 'Loved that status? Keep it. Style it. Share it.'
CAPS['outro'] = 'WazApp — Save. Style. Share. Discover WazApp. WazApp is an independent app and is not affiliated with WhatsApp or Meta.'

def ts(x):
    ms = int(round(x * 1000)); return f"{ms // 3600000:02}:{ms // 60000 % 60:02}:{ms // 1000 % 60:02},{ms % 1000:03}"

def srt(cut, path):
    t, out = 0.0, []
    for i, (k, d) in enumerate(scenes(cut), 1):
        out.append(f"{i}\n{ts(t + .15)} --> {ts(t + d - .1)}\n{CAPS[k]}\n")
        t += d
    open(path, 'w', encoding='utf8').write('\n'.join(out))

for cut, fmt, out in JOBS:
    v = os.path.join(ROOT, '_work', f'{cut}_{fmt}.mp4'); a = os.path.join(ROOT, '_work', f'{cut}.wav')
    if not os.path.exists(v): print('skip (not rendered yet):', v); continue
    dst = os.path.join(ROOT, out); os.makedirs(os.path.dirname(dst), exist_ok=True)
    subprocess.run([FF, '-y', '-loglevel', 'error', '-i', v, '-i', a, '-map', '0:v', '-map', '1:a', '-c:v', 'copy',
                    '-af', 'loudnorm=I=-14:TP=-1.5:LRA=11', '-c:a', 'aac', '-b:a', '192k', '-ar', '48000', '-shortest',
                    '-movflags', '+faststart', dst], check=True)
    srt(cut, dst[:-4] + '.en.srt')
    print('ok', out, round(os.path.getsize(dst) / 1e6, 1), 'MB')
