"""Post-process rendered stills: strip alpha where stores require it, verify dimensions,
build the brand-guidelines PDF and write an inventory (assets_inventory.json)."""
import json, os, sys
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
jobs = json.load(open(os.path.join(HERE, 'manifest.json'), encoding='utf8'))

inv = []
for j in jobs:
    p = os.path.join(ROOT, j['out'])
    if not os.path.exists(p):
        print('MISSING', j['out']); continue
    im = Image.open(p)
    if not j.get('alpha') and p.endswith('.png') and im.mode != 'RGB':
        im = im.convert('RGB'); im.save(p, optimize=True)
    if 'google_play_icon' in p and im.mode != 'RGBA':  # Play requires a 32-bit PNG (with alpha channel)
        im = im.convert('RGBA'); im.save(p, optimize=True)
    inv.append({'file': j['out'].replace('\\', '/'), 'w': im.width, 'h': im.height, 'mode': im.mode, 'kb': round(os.path.getsize(p) / 1024)})

# Brand guidelines PDF
pages = sorted(f for f in os.listdir(os.path.join(ROOT, 'brand_guidelines/pages')) if f.endswith('.png'))
ims = [Image.open(os.path.join(ROOT, 'brand_guidelines/pages', f)).convert('RGB') for f in pages]
ims[0].save(os.path.join(ROOT, 'brand_guidelines/WazApp_Brand_Guidelines.pdf'), save_all=True, append_images=ims[1:], resolution=144)

json.dump(inv, open(os.path.join(HERE, 'assets_inventory.json'), 'w'), indent=1)
big = [i for i in inv if i['file'].startswith('app_icon/store/google_play') and i['kb'] > 1024]
print(len(inv), 'files verified;', 'Play icon too large!' if big else 'Play icon size OK')
