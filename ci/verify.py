import sys, glob
from PIL import Image
bad=[]; total=0
for f in sorted(glob.glob(sys.argv[1]+"/[123]/*.webp")):
    total+=1
    im=Image.open(f)
    if im.size!=(512,512) or getattr(im,'n_frames',1)<=1: bad.append(f)
print("verified", total, "animated 512x512 webp; bad:", bad)
sys.exit(1 if (bad or total!=75) else 0)
