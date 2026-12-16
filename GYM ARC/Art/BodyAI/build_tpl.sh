# bash build_tpl.sh : classic-clothing version of every stage (after build_all.sh): reuv + normal bake + r15_tpl.glb
set -e; cd "$(dirname "$0")"; B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"; PY=/c/Users/kaung/ai3d/venv/Scripts/python; W=$(cygpath -m "$PWD")
for s in 0.2 0.4 0.6 0.8 1.0 1.2 1.4; do
  $PY reuv.py out/s$s >/dev/null
  "$B" -b -P tpl_bake.py -- "$W/out/s$s" 2>&1 | grep -c GROUP
  TPL=1 "$B" -b -P export_glb.py -- "$W/out/s$s" "$W/head.obj" 2>&1 | grep GLB
done; echo ALLDONE
