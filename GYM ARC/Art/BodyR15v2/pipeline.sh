set -e; BL=$(ls "/c/Program Files/Blender Foundation/" | tail -1); B="/c/Program Files/Blender Foundation/$BL/blender.exe"; W=$(cygpath -m "$PWD")
python parts.py | tail -1
"$B" -b --python dec_uv.py -- "$W/out/parts" 2>&1 | grep TOTAL
python stages.py | tail -1
"$B" -b --python bake.py -- "$W/out/parts" 2>&1 | grep -c BAKED
for g in 0 0.6 1.0 1.4; do nt=mid; [ $g = 0.6 ] && nt=lo; [ $g = 1.4 ] && nt=hi; NS=$([ $g = 0 ] && echo 0 || echo 1) NT=$nt "$B" -b --python render_stage.py -- "$W/out/parts" "$W/renders/st$g.png" $g "$W/out/s1_head.obj" >/dev/null 2>&1; done
python -c "
import sys; from PIL import Image
gs=['0','0.6','1.0','1.4']; ims=[Image.open('renders/st'+g+'_'+v+'.png') for v in ('front','back','q34') for g in gs]
w,h=ims[0].size; c=Image.new('RGB',(w*4,h*3))
for i,im in enumerate(ims): c.paste(im,((i%4)*w,(i//4)*h))
c.thumbnail((1600,1350)); c.save('renders/'+sys.argv[1]+'.jpg',quality=80)" $1
