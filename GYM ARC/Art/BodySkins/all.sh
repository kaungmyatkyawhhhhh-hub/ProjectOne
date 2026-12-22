# bash all.sh [size] [layout.npz] [normal folder] : paint the 3 skins, then the pictures (stage 25 front + back, close-ups, stage 0)
set -e
B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"; b(){ rm -f "$1"; "$B" -b --factory-startup -P scene.py -- "$@" 2>&1 | grep -E "Error|line [0-9]" || true; [ -f "$1" ] || { echo "FAILED $1"; exit 1; }; }
P=(); for k in Inferno Frostbite BlackMarble; do python paint.py $k ${1:-1024} "${@:2}" & P+=($!); done; for p in ${P[@]}; do wait $p; done
b line.png line; b stage0.png line 0; [ -n "$QUICK" ] && exit 0
b back.png back; for k in Inferno Frostbite BlackMarble; do b close_$k.png close:$k; done; echo ALLDONE
