# cmpdraw.sh <picture folder> <out folder>: the screens where the 12 are seen, PC + phone, drawn with that folder
# (runs in the drawing folder "la", which holds the harness)
cd "$(dirname "$0")"; export ME=$PWD/../chrx/me.png LOOKA=1; I="GYM ARC/Art/UIKit/icons_24dec"; rm -rf jc_$2; mkdir -p jc_$2 $2; cp sA/glow.json jc_$2/
for s in walk items shop more daily xmas items_ranks; do for z in pc phone; do cp sA/${s}_$z.json jc_$2/ 2>/dev/null; done; done
SHAPES="$I/own" timeout 100 python test/look.py jc_$2 $2 $1 aupics "$I/own" "$I/pack" newicons nsart 2>&1 | tail -2
