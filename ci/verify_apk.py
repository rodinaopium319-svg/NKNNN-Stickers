import sys, zipfile, json
from PIL import Image
from io import BytesIO
apk = zipfile.ZipFile(sys.argv[1])
packs = json.loads(apk.read('assets/contents.json'))['sticker_packs']
total = 0
for p in packs:
    for s in p['stickers']:
        data = apk.read(f"assets/{p['identifier']}/{s['image_file']}")
        assert len(data) <= 500000, (p['identifier'], s['image_file'], len(data))
        im = Image.open(BytesIO(data))
        assert im.size == (512,512) and getattr(im,'n_frames',1) > 1, s['image_file']
        total += 1
print('APK verified:', total, 'animated 512x512 stickers across', len(packs), 'packs')
assert total == 75
