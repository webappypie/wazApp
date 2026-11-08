"""Original, procedurally synthesised soundtrack + sound effects for the WazApp promo cuts.

Everything is generated from oscillators and noise in this script — no samples, loops or third-party
recordings — so the audio is the owner's to use without licence restrictions.
Usage: python -I music.py <cut>   -> ../_work/<cut>.wav (48 kHz stereo), timed to lib/video.js CUTS.
"""
import os, re, sys, wave
import numpy as np

SR = 48000
HERE = os.path.dirname(os.path.abspath(__file__))
rng = np.random.default_rng(7)

def cut_scenes(cut):
    src = open(os.path.join(HERE, 'lib', 'video.js'), encoding='utf8').read()
    body = re.search(cut + r":\s*\[(.*?)\]\s*,?\n", src).group(1)
    return [(k, float(d)) for k, d in re.findall(r"\['(\w+)',\s*([\d.]+)\]", body)]

def midi(n): return 440.0 * 2 ** ((n - 69) / 12)

def env(n, a, r, sustain=1.0):
    e = np.ones(n) * sustain
    ai = max(1, int(a * SR)); ri = max(1, int(r * SR))
    e[:ai] = np.linspace(0, sustain, ai)
    e[-ri:] *= np.linspace(1, 0, ri)
    return e

def lowpass(x, cutoff):
    # FFT brick-ish lowpass with a soft knee (fine for offline rendering)
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    X *= 1 / (1 + (f / cutoff) ** 4)
    return np.fft.irfft(X, len(x))

def bandpass(x, lo, hi):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    X *= (1 / (1 + (lo / np.maximum(f, 1)) ** 4)) * (1 / (1 + (f / hi) ** 4))
    return np.fft.irfft(X, len(x))

def add(buf, start, sig, pan=0.0):
    i = int(start * SR)
    if i >= buf.shape[0]: return
    sig = sig[: buf.shape[0] - i]
    l, r = np.cos((pan + 1) * np.pi / 4), np.sin((pan + 1) * np.pi / 4)
    buf[i:i + len(sig), 0] += sig * l * 1.414
    buf[i:i + len(sig), 1] += sig * r * 1.414

def tone(freq, dur, harmonics=(1, .5, .25, .12), detune=0.0):
    t = np.arange(int(dur * SR)) / SR
    s = sum(a * np.sin(2 * np.pi * freq * (k + 1) * t * (1 + detune)) for k, a in enumerate(harmonics))
    return s / sum(harmonics)

def render(cut):
    scenes = cut_scenes(cut)
    total = sum(d for _, d in scenes) + 0.4
    N = int(total * SR)
    mus = np.zeros((N, 2)); sfx = np.zeros((N, 2))
    bpm = 104; beat = 60 / bpm; bar = beat * 4
    # C - G - Am - F (bright, uplifting); voicings in MIDI
    prog = [([60, 64, 67, 72], 48), ([59, 62, 67, 71], 43), ([60, 64, 69, 72], 45), ([60, 65, 69, 72], 41)]
    intro_len = scenes[0][1]
    outro_start = total - 0.4 - scenes[-1][1]
    nbars = int(np.ceil(total / bar)) + 1

    for b in range(nbars):
        t0 = b * bar
        if t0 > total: break
        chord, root = prog[b % 4]
        # Pad: detuned soft saw-ish, slow attack
        pad = sum(tone(midi(n), bar + .6, (1, .35, .18, .08), d) for n in chord for d in (-.003, .003)) / (len(chord) * 2)
        pad = lowpass(pad, 2200) * env(len(pad), .5, .7) * .22
        add(mus, t0, pad, -.2); add(mus, t0 + .012, pad, .2)
        if t0 + bar < intro_len * .6: continue
        # Pluck arpeggio, 8th notes
        pattern = [0, 2, 1, 3, 2, 1, 3, 2]
        for i, p in enumerate(pattern):
            n = chord[p] + 12
            s = tone(midi(n), .5, (1, .3, .12)) * np.exp(-np.arange(int(.5 * SR)) / SR * 9) * .13
            add(mus, t0 + i * beat / 2, s, .35 if i % 2 else -.35)
        # Bass
        for off in (0, 1.5, 2, 3.5):
            s = tone(midi(root - 12), beat * .9, (1, .4, .1)) * env(int(beat * .9 * SR), .01, .2) * .3
            add(mus, t0 + off * beat, s)
        if t0 >= outro_start: continue
        # Drums
        for k in range(4):
            tt = np.arange(int(.35 * SR)) / SR
            kick = np.sin(2 * np.pi * (50 + 90 * np.exp(-tt * 30)) * tt) * np.exp(-tt * 9) * .55
            add(mus, t0 + k * beat, kick)
            if k in (1, 3):
                nz = rng.standard_normal(int(.25 * SR))
                clap = bandpass(nz, 900, 5000) * np.exp(-np.arange(len(nz)) / SR * 22) * .22
                add(mus, t0 + k * beat, clap, .1)
            for h in (0, .5):
                nz = rng.standard_normal(int(.08 * SR))
                hat = bandpass(nz, 7000, 15000) * np.exp(-np.arange(len(nz)) / SR * 60) * (.08 if h else .05)
                add(mus, t0 + (k + h) * beat, hat, .4)

    # Final chord ring-out
    chord, root = prog[0]
    ring = sum(tone(midi(n), 3.0, (1, .3, .1)) for n in chord + [root]) / 5
    add(mus, max(0, total - 3.2), lowpass(ring, 3000) * env(len(ring), .05, 2.5) * .3)

    # ---- SFX
    t = 0.0
    for idx, (k, d) in enumerate(scenes):
        if idx > 0:  # whoosh into each scene
            n = int(.5 * SR); nz = rng.standard_normal(n)
            sweep = np.concatenate([bandpass(nz[i:i + 2400], 300 + 6000 * (i / n), 900 + 9000 * (i / n)) for i in range(0, n, 2400)])[:n]
            w = sweep * np.sin(np.linspace(0, np.pi, n)) ** 2 * .35
            add(sfx, t - .25, w, -.3 if idx % 2 else .3)
        if k == 'intro' or k == 'outro':  # shimmer on the sparkle
            base = 1.25 if k == 'intro' else 1.0
            for j, n in enumerate([84, 88, 91, 96]):
                s = tone(midi(n), .9, (1, .2)) * np.exp(-np.arange(int(.9 * SR)) / SR * 5) * .12
                add(sfx, t + base + j * .06, s, (j - 1.5) / 2)
        if k == 'save':  # taps + success chime
            for j in range(4):
                tt = np.arange(int(.06 * SR)) / SR
                add(sfx, t + .6 + j * .35, np.sin(2 * np.pi * 1800 * tt) * np.exp(-tt * 80) * .3)
            for j, n in enumerate([76, 83]):
                s = tone(midi(n), .6, (1, .25)) * np.exp(-np.arange(int(.6 * SR)) / SR * 6) * .2
                add(sfx, t + 3.0 + j * .09, s)
        if k in ('photo', 'video', 'priv', 'storage', 'sources'):  # soft UI tick at callout
            tt = np.arange(int(.05 * SR)) / SR
            add(sfx, t + (1.0 if k != 'storage' else 2.1), np.sin(2 * np.pi * 1400 * tt) * np.exp(-tt * 90) * .25)
        t += d

    mix = mus * .8 + sfx
    fade = int(1.2 * SR); mix[-fade:] *= np.linspace(1, 0, fade)[:, None]
    mix[:int(.05 * SR)] *= np.linspace(0, 1, int(.05 * SR))[:, None]
    mix /= np.max(np.abs(mix)) * 1.12
    out = os.path.join(HERE, '..', '_work', f'{cut}.wav')
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with wave.open(out, 'wb') as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((mix * 32767).astype('<i2').tobytes())
    print(out, f'{total:.2f}s')

if __name__ == '__main__':
    for c in sys.argv[1:]: render(c)
