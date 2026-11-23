import json, sys, glob, os
assets = sys.argv[1]
packs = []
for ident, name in [("1","NKNNN 1"),("2","NKNNN 2"),("3","NKNNN 3")]:
    files = sorted(os.path.basename(f) for f in glob.glob(f"{assets}/{ident}/*.webp"))
    packs.append({"identifier": ident, "name": name, "publisher": "Sticker channel @NKNNN",
        "tray_image_file": "tray.png", "image_data_version": "1", "avoid_cache": False,
        "animated_sticker_pack": True, "publisher_email": "", "publisher_website": "",
        "privacy_policy_website": "", "license_agreement_website": "",
        "stickers": [{"image_file": fn, "emojis": ["\U0001F3B1"]} for fn in files]})
json.dump({"android_play_store_link": "", "ios_app_store_link": "", "sticker_packs": packs},
          open(f"{assets}/contents.json","w"), ensure_ascii=False, indent=2)
print("contents.json packs:", [ (p['identifier'], len(p['stickers'])) for p in packs ])
