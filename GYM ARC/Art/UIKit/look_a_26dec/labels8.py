# labels of the GYM ARC products, same layout as the Recovery tub (Art/HeldItems/v2/make_labels.py). u 0.5 = the front. Numbers = Config/Boosts.
import os,sys
from PIL import Image,ImageDraw,ImageFont
F='C:/ObsidianOne/Claude+Obsidian/Roblox Playbook/Tools/fonts/Montserrat'
def font(s,w,i=False):
    f=ImageFont.truetype(F+('-Italic' if i else '')+'.ttf',int(s))
    try:f.set_variation_by_axes([w])
    except Exception:pass
    return f
def hx(h):return tuple(int(h[i:i+2],16) for i in(1,3,5))
def fit(d,t,s,w,i,mx):
    while d.textlength(t,font=font(s,w,i))>mx:s-=2
    return font(s,w,i)
# id: name, second line, claim, colour, height of a 2048 wide wrap, front width, whole label in the colour?
L={'Shake':('SHAKE','PROTEIN','+50% EXP','#8E5CF0',900,620,0),'TitanSerum':('TITAN','POWER','2.5X EXP  ·  2X COINS','#F6C042',640,640,0),
 'MonsterMix':('AUTO','MIX','2X AUTO REP SPEED','#3FBF45',760,620,1),'BeastFormula':('BEAST','FORMULA','3X COINS  ·  +25% EXP','#E0262E',512,560,1)}
# what a pass or a boost gives, as a product of the same brand (the shop: read it on the label)
L.update({'P_exp2':('2X EXP','FOREVER','EVERY REP','#3F8CFF',640,640,1),'P_exp15':('2X EXP','15 MIN','EVERY REP','#3F8CFF',900,560,0),'P_pumped':('PUMPED','FOREVER','+15% EXP','#F0622A',640,660,1),
 'P_stamina':('STAMINA','15 MIN','NEVER RUNS OUT','#E8447A',760,640,1),'P_party':('PARTY','30 MIN','2X FOR ALL','#E83FB0',512,560,1),'P_wipes':('WIPES','GYM','CLEAN IT UP','#36A9E0',900,560,0),'WheyIsolate':('WHEY','ISOLATE','2X EXP','#EDE6D6',900,520,0),'P_rush':('RUSH','HOUR','MORE GAINS','#F0622A',900,520,0),'P_dna3':('DNA','X3','3 GENE ROLLS','#2FC7C0',900,500,0),'P_dna10':('DNA','X10','10 GENE ROLLS','#2FC7C0',640,560,1)})
def make(k,out):
    n,l2,cl,col,H,fw,inv=L[k];W=2048;c=hx(col);G=(214,170,86);bg=c if inv else (20,21,24);band=(20,21,24) if inv else c
    im=Image.new('RGB',(W,H),bg);d=ImageDraw.Draw(im);cx=W//2;hh=min(H,620);o=(H-hh)//2
    d.rectangle([0,H-hh*.24,W,H],fill=band);d.rectangle([0,H-hh*.24-6,W,H-hh*.24],fill=G);d.rectangle([0,hh*.045,W,hh*.045+5],fill=G)
    d.text((cx,o*.7+hh*.15),'G Y M   A R C',font=font(hh*.07,700),fill=(255,226,160) if inv else G,anchor='mm')
    f=fit(d,n,hh*.36,900,True,fw);y=o*.8+hh*.37
    d.text((cx+5,y+6),n,font=f,fill=tuple(int(v*.45) for v in bg),anchor='mm');d.text((cx,y),n,font=f,fill=(248,246,240),anchor='mm')
    d.text((cx,o*.8+hh*.605),l2,font=fit(d,l2,hh*(.26 if k in('MonsterMix','P_dna3','P_dna10') else .15),900 if k=='MonsterMix' else 800,True,fw*.8),fill=(20,21,24) if inv else c,anchor='mm')
    d.text((cx,H-hh*.12),cl,font=fit(d,cl,hh*.115,800,False,fw*1.05),fill=(255,226,160) if inv else (18,19,22),anchor='mm')
    im.save(out)
def meal(out):   # the paper band round the tray: straight, front wall only
    im=Image.new('RGB',(1800,420),(240,234,222));d=ImageDraw.Draw(im);O=hx('#F0882A')
    d.rectangle([0,330,1800,420],fill=O);d.rectangle([0,322,1800,330],fill=(214,170,86))
    d.text((900,45),'G Y M   A R C',font=font(44,700),fill=(120,84,30),anchor='mm');d.text((900,190),'MEAL',font=font(230,900,True),fill=(24,25,28),anchor='mm')
    d.text((900,376),'+50% EXP  ·  10 MIN',font=font(66,800),fill=(24,25,28),anchor='mm');im.save(out)
os.makedirs('labels',exist_ok=True)
for k in L:make(k,f'labels/{k}_v3.png')
meal('labels/GymMeal_v3.png')
