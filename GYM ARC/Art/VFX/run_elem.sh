B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"
for n in ${@:-corona_a corona_b fall_fire fall_ice pool}; do "$B" -b --factory-startup -P light3d.py -- elemental $n > elemental/light_$n.txt 2>&1 & done; wait; grep -h "DONE\|Error\|line " elemental/light_*.txt
python - <<'P'
from PIL import Image
W=Image.new('RGB',(2100,900),(18,18,20))
for k,d in enumerate(('elemental/py_light_v1','elemental')):
    for i,(n,w,h) in enumerate((('corona_a',430,430),('corona_b',430,430),('pool',430,430),('fall_fire',215,430),('fall_ice',215,430))):
        im=Image.open(f'{d}/{n}.png').convert('RGBA').resize((w,h)); W.paste(im,([0,440,880,1320,1560][i],k*450),im)
W.save('elemental/light_old_new.jpg',quality=88)
P
