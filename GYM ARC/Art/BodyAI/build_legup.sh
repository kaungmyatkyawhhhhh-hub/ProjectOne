# bash build_legup.sh : (16 Dec) rebuild stages 0.4-1.4 with the legs starting LEGUP above the crotch, then their classic-clothing versions
set -e; cd "$(dirname "$0")"; B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"; PY=/c/Users/kaung/ai3d/venv/Scripts/python; W=$(cygpath -m "$PWD"); A=C:/Users/kaung/ai3d/out
for row in "refb2 0.4 1.03 back_b2" "ref1 0.6 1.06 back_1" "ref4 0.8 1.12" "ref_2_nopad 1.0 1.18" "refu1 1.2 1.24" "ref5 1.4 1.30"; do
  set -- $row; LEG=1.2; [ "$2" = 1.4 ] && LEG=1.5; export LEG   # (16 Dec, owner: legs 1.2x longer)
  # (16 Dec) lower-torso stretch only where the AI thighs climb beside the abs (1.2, 1.4); others keep the v4280 leg line
  DLEG=0; LEGUP=0.55; [ "$2" = 1.2 ] && DLEG=0.03; [ "$2" = 1.4 ] && DLEG=0.115; export DLEG LEGUP
  if [ "$1" != SKIP ]; then BK=""; [ -n "$4" ] && BK=$A/$4.glb; bash run_stage.sh $A/$1.glb $2 $3 $BK | grep TOTAL; fi
  $PY atlas.py out/s$2
  "$B" -b -P export_glb.py -- "$W/out/s$2" "$W/head.obj" 2>&1 | grep GLB
  $PY reuv.py out/s$2 >/dev/null
  "$B" -b -P tpl_bake.py -- "$W/out/s$2" 2>&1 | grep -c GROUP
  TPL=1 "$B" -b -P export_glb.py -- "$W/out/s$2" "$W/head.obj" 2>&1 | grep GLB
  echo "STAGE $2 DONE"
done; echo ALLDONE
