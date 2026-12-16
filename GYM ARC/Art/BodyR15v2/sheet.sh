# sheet.sh NAME G1 G2 ... -> renders/NAME.jpg (rows = G, cols = front/back/3-4)
N=$1; shift; BL=$(ls "/c/Program Files/Blender Foundation/" | tail -1); W=$(cygpath -m "$PWD")
for g in "$@"; do python gen.py $g out/s$g >/dev/null && "/c/Program Files/Blender Foundation/$BL/blender.exe" -b --python render_obj.py -- "$W/renders/s$g.png" "$W/out/s$g.obj,$W/out/s${g}_head.obj" >/dev/null 2>&1; done
python -c "
import sys; from PIL import Image
gs=sys.argv[2:]; ims=[Image.open('renders/s'+g+'_'+v+'.png') for g in gs for v in ('front','back','q34')]
w,h=ims[0].size; c=Image.new('RGB',(w*3,h*len(gs)))
for i,im in enumerate(ims): c.paste(im,((i%3)*w,(i//3)*h))
c.thumbnail((1500,1100*len(gs)//2)); c.save('renders/'+sys.argv[1]+'.jpg',quality=80)" $N "$@"
