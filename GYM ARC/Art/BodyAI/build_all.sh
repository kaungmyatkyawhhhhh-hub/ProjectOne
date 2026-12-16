# bash build_all.sh : every stage -> parts, low-poly + normal maps, atlas, r15.glb
set -e; cd "$(dirname "$0")"; B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"; PY=/c/Users/kaung/ai3d/venv/Scripts/python; W=$(cygpath -m "$PWD")
for row in "refb1 0.2 1.01" "refb2 0.4 1.03" "ref1 0.6 1.06" "ref4 0.8 1.12" "ref2 1.0 1.18" "refu1 1.2 1.24" "ref5 1.4 1.30"; do
  set -- $row
  bash run_stage.sh C:/Users/kaung/ai3d/out/$1.glb $2 $3 >/dev/null
  $PY atlas.py out/s$2
  "$B" -b -P export_glb.py -- "$W/out/s$2" "$W/head.obj" 2>&1 | grep GLB
done
