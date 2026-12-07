#!/bin/sh
# move finished ChatGPT downloads into raw/ and rebuild their badges
cd "$(dirname "$0")"
for f in /c/Users/kaung/Downloads/v2_*_raw.png; do [ -e "$f" ] || continue; k=$(basename "$f" | sed 's/^v2_//; s/_raw.png$//'); mv "$f" "raw/$k.png"; [ "$k" = gift_box ] && continue; python icons.py "$k"; python cutout.py "$k" >/dev/null; done
