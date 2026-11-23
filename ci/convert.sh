#!/bin/bash
# Converts the public Telegram pack ZIP into WhatsApp-ready animated WebP assets.
# Usage: ci/convert.sh <pack_zip_url> <project_dir>
set -euo pipefail
URL="$1"; PROJ="$2"
WORK=$(mktemp -d)
curl -sL -o "$WORK/pack.zip" "$URL"
mkdir -p "$WORK/pack" && cd "$WORK/pack" && unzip -q -o "$WORK/pack.zip"
SRC=$(find "$WORK/pack" -mindepth 1 -maxdepth 1 -type d | head -1)
[ -d "$SRC" ] || SRC="$WORK/pack"
COUNT=$(ls "$SRC"/*.webm | wc -l)
echo "source webm count: $COUNT"
ASSETS="$PROJ/app/src/main/assets"
rm -rf "$ASSETS/1" "$ASSETS/2" "$ASSETS/3"
mkdir -p "$ASSETS/1" "$ASSETS/2" "$ASSETS/3"
i=0
for f in "$SRC"/*.webm; do
  i=$((i+1)); n=$(printf "%03d" $i)
  if [ $i -le 30 ]; then p=1; elif [ $i -le 60 ]; then p=2; else p=3; fi
  out="$ASSETS/$p/$n.webp"
  for params in "20 45" "20 35" "15 35" "15 25" "12 20"; do
    fps=${params% *}; q=${params#* }
    ffmpeg -y -v error -i "$f" -vf "fps=${fps},scale=512:512:flags=lanczos" -c:v libwebp -loop 0 -q:v ${q} -compression_level 6 -an "$out"
    sz=$(stat -c%s "$out")
    [ "$sz" -le 500000 ] && { echo "$n -> pack$p fps=$fps q=$q size=$sz"; break; }
  done
  [ "$sz" -gt 500000 ] && { echo "$n FAILED size=$sz"; exit 1; }
done
for p in 1 2 3; do
  first=$(ls "$ASSETS/$p"/*.webp | head -1)
  ffmpeg -y -v error -i "$first" -vframes 1 -vf "scale=96:96" "$ASSETS/$p/tray.png"
done
python3 ci/gen_contents.py "$ASSETS"
echo "converted total: $(ls $ASSETS/1/*.webp $ASSETS/2/*.webp $ASSETS/3/*.webp | wc -l)"
