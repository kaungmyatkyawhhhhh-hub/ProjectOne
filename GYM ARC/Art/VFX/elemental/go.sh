"/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b --factory-startup -P make_back.py 2>&1 | grep -i "TRIS\|error\|line" ; python -c "
from PIL import Image
s=Image.new('RGB',(1800,1200),(88,86,84))
for i,n in enumerate(('front','three','back')):
    a=Image.open('prev_%s.png'%n).convert('RGBA').resize((600,600)); s.paste(a,(i%3*600,0),a)
a=Image.open('prev_plate.png').convert('RGBA').crop((90,90,710,570)).resize((1000,774)); s.paste(a,(0,470),a)
d=Image.open('design_sheet.jpg').crop((13,13,499,413)).resize((600,494)); s.paste(d,(1200,650)); s.save('prev_sheet.jpg',quality=90)"
