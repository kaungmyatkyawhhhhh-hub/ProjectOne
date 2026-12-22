from PIL import Image
for p in ('pc','ph'):
    I=[Image.open(f'{n}_{p}.png').convert('RGB') for n in ('walk','lift','phys')]
    w=1300; I=[i.resize((w,i.height*w//i.width)) for i in I]
    S=Image.new('RGB',(w,sum(i.height+10 for i in I))); y=0
    for i in I: S.paste(i,(0,y)); y+=i.height+10
    S.save(f'sheet_{p}.jpg',quality=88)
