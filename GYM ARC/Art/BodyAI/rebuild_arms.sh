# (18 Dec) after armclean.py: rebake + atlas + bare glb + template glb + 1k normal atlas for the given stages
set -e; cd "$(dirname "$0")"; B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"; PY=/c/Users/kaung/ai3d/venv/Scripts/python; W=$(cygpath -m "$PWD")
for s in "$@"; do
  "$B" -b -P lo_bake.py -- "$W/out/s$s" 2>&1 | grep TOTAL
  $PY atlas.py out/s$s
  "$B" -b -P export_glb.py -- "$W/out/s$s" "$W/head.obj" 2>&1 | grep GLB
  bash build_tpl_only.sh $s
  $PY -c "from PIL import Image; Image.open('out/s$s/normal_atlas.png').resize((1024,1024),Image.LANCZOS).save('out/s$s/normal_atlas_1k.png')"
  echo DONE $s
done
