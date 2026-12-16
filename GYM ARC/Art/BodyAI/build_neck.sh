# bash build_neck.sh STAGES... : (17 Dec) neck-throat fix: neckfix.py on the hi torso, then the pipeline from lo_bake on
set -e; cd "$(dirname "$0")"; B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"; PY=/c/Users/kaung/ai3d/venv/Scripts/python; W=$(cygpath -m "$PWD")
for s in "$@"; do
  $PY neckfix.py out/s$s
  "$B" -b -P lo_bake.py -- "$W/out/s$s" 2>&1 | grep TOTAL
  $PY atlas.py out/s$s
  "$B" -b -P export_glb.py -- "$W/out/s$s" "$W/head.obj" 2>&1 | grep GLB
  $PY reuv.py out/s$s >/dev/null
  "$B" -b -P tpl_bake.py -- "$W/out/s$s" 2>&1 | grep -c GROUP
  TPL=1 "$B" -b -P export_glb.py -- "$W/out/s$s" "$W/head.obj" 2>&1 | grep GLB
  echo "STAGE $s DONE"
done; echo ALLDONE
