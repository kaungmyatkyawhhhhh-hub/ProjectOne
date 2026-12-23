# tight.sh : sculpt, check the dense body is closed (a hole there can never be fixed by a triangle count), then per part try triangle counts until it is closed; then both stages + checks
P=/c/Users/kaung/ai3d/venv/Scripts/python.exe; BL="C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"; C="$P -I r54/cap.py"; $P -I r54/blocks.py
L=$(date +%s); [ "$NOSC" = 1 ] || { $C 1000 $P -I r54/sculpt54.py > r54/_sculpt.log 2>&1; [ $(stat -c %Y r54/dense.npz) -ge $L ] || { echo SCULPT FAILED; tail -4 r54/_sculpt.log; exit 1; }; }
$P -I -c "
import numpy as np, trimesh, sys
d = np.load('r54/dense.npz'); bad = [n for n in ('UpperTorso', 'UpperArm', 'LowerArm', 'UpperLeg', 'LowerLeg') if not trimesh.Trimesh(d[n + '_v'], d[n + '_f'], process=True, merge_tex=True).is_watertight]; print('dense open:', bad or 'none'); sys.exit(1 if bad else 0)" || exit 1
O=""; for i in 0 1 2 3 4 5; do
  J=$($P -I r54/counts.py $i "$O"); CNT="$J" ONLY="$O" $C 700 "$BL" -b --factory-startup -P r54/dec54.py > r54/_dec.log 2>&1; ONLY="$O" $C 700 $P -I r54/build54.py base > r54/_base.log 2>&1
  O=$($P -I r54/openparts.py | tr -d '\r'); echo "try $i $J open: ${O:-none}"; [ -z "$O" ] && break; done
bash r54/go54.sh stage ${ST:-25 8} < /dev/null | tee r54/_go.log; grep -q "CHAIN OK" r54/_go.log && echo READY || echo FAILED
