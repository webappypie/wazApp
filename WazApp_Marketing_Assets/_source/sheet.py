import sys, glob
from PIL import Image
out, H, cols = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
files = [f for g in sys.argv[4:] for f in sorted(glob.glob(g))]
ims = []
for f in files:
    im = Image.open(f).convert('RGBA'); w = int(im.width * H / im.height)
    bg = Image.new('RGBA', (w, H), (200, 200, 200, 255)); bg.alpha_composite(im.resize((w, H), Image.LANCZOS)); ims.append(bg)
rows = [ims[i:i+cols] for i in range(0, len(ims), cols)]
W = max(sum(i.width for i in r) + 10 * len(r) for r in rows)
c = Image.new('RGB', (W, len(rows) * (H + 10)), 'white')
y = 0
for r in rows:
    x = 0
    for i in r: c.paste(i, (x, y)); x += i.width + 10
    y += H + 10
c.save(out); print(len(files), c.size)
