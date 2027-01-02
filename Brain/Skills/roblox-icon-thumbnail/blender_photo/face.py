from PIL import Image,ImageDraw
for n in('smile','sad'):
    i=Image.new('L',(2048,2048),0);d=ImageDraw.Draw(i);k=4096/2048
    for x in(690,1358):d.ellipse((x-62,760-130,x+62,760+130),fill=255)
    if n=='smile':
        d.arc((560,700,1488,1480),28,152,fill=255,width=58)
    else:
        d.arc((700,1290,1348,1800),215,325,fill=255,width=54)
        d.line((560,560,790,470),fill=255,width=50);d.line((1488,560,1258,470),fill=255,width=50)
    i.resize((1024,1024),1).save(f'face_{n}.png')
