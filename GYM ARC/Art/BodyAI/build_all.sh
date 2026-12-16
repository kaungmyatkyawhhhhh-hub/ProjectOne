# bash build_all.sh : every stage -> parts, low-poly + normal maps, atlas, r15.glb (front glb, stage, K, optional back glb)
set -e; cd "$(dirname "$0")"; B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"; PY=/c/Users/kaung/ai3d/venv/Scripts/python; W=$(cygpath -m "$PWD"); A=C:/Users/kaung/ai3d/out

export LEG=1; for row in "refb1 0.2 1.01 back_b1" "refb2 0.4 1.03 back_b2" "ref1 0.6 1.06 back_1" "ref4 0.8 1.12" "ref_2_nopad 1.0 1.18" "refu1 1.2 1.24" "ref5 1.4 1.30"; do
  set -- $row; BK=""; [ -n "$4" ] && BK=$A/$4.glb; LEG=1; [ "$2" = 1.4 ] && LEG=1.25; export LEG
  bash run_stage.sh $A/$1.glb $2 $3 $BK | grep TOTAL
  $PY atlas.py out/s$2
  "$B" -b -P export_glb.py -- "$W/out/s$2" "$W/head.obj" 2>&1 | grep GLB
done
"$B" -b -P lineup.py -- "$W" "$W/out/lineup" >/dev/null 2>&1 || true
echo ALLDONE
