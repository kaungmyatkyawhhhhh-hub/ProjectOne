# bash run_stage.sh GLB STAGE K  -> out/s<STAGE>/ parts, low-poly + normal maps, out/s<STAGE>.jpg sheet
set -e; cd "$(dirname "$0")"; B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"; PY=/c/Users/kaung/ai3d/venv/Scripts/python; W=$(cygpath -m "$PWD")
$PY fit_ai.py "$1" out/s$2 $3 $4 | tail -1
"$B" -b -P lo_bake.py -- "$W/out/s$2" 2>&1 | grep TOTAL
"$B" -b -P look_parts.py -- "$W/out/s$2" "$W/out/s$2/view" _lo.obj >/dev/null 2>&1
$PY -c "
from PIL import Image
ims=[Image.open('out/s$2/view_'+n+'.png').convert('RGB') for n in ('front','q34','side','back')]
S=Image.new('RGB',(2000,640));[S.paste(im,(i*500,0)) for i,im in enumerate(ims)];S.resize((1400,448)).save('out/s$2.jpg',quality=85)"
