from PIL import Image,ImageDraw,ImageFont
import os,re
G=[('PRODUCTS (one GYM ARC brand)','f_Shake f_GymMeal f_TitanSerum f_MonsterMix f_BeastFormula f_StaminaSupp f_CoconutWater f_BcaaRecovery f_Creatine f_ProteinPowder f_Supplements f_PreWorkout f_ElitePreWorkout f_MassGainer f_WheyIsolate f_GainsSupp f_StarterBoost exp2 expclock fire stamina crewstar trash shakes supps starter premium roll'),
('GYM AND MENU THINGS','bar1 bar2 bar3 bar4 bar5 bar6 dumb1 dumbred weight belt bench tire armtable bag shop more whistle whistle2 top medal stats bell gear clock rush crown coin coins coins1 coins2 coins3 coins4 daily gifts giftgreen giftpurple xmas cane sleigh dna dna3 dna10 aura tick'),
('SIGNS (enamel pins)','exp crew2 arrow bolt pulse luck'),('SMALL, NEXT TO A NUMBER (one calm colour)','s_exp s_pulse s_time s_bolt s_weight s_rep s_dna s_crew s_top s_glow s_luck'),
('RANKS',' '.join('rank_'+n for n in 'Tiny Rookie Regular GymRat Lifter HeavyHitter Powerhouse Juggernaut IronBeast BarBender Goliath WorldBreaker Leviathan GymGod Godslayer Unkillable Bloodiron Graveborn HollowKing Nameless'.split()))]
f=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',22);have={x[:-4] for x in os.listdir('ready')};used={k for _,n in G for k in n.split()};assert have==used,(have^used)
import numpy as np
BR=Image.open('C:/ObsidianOne/Claude+Obsidian/GYM ARC/Art/UIKit/icons_24dec/own/shape_brushed.png').convert('RGBA')
def steel(S): # the live card: steel light, main, deep from the top left, brushed, dim gold rim
    y,x=np.mgrid[0:S,0:S]/S;p=x*.42+y*.91;p=p/p.max();c=np.stack([np.interp(p,[0,.42,1],[int(h[i:i+2],16) for h in('6B7386','343A47','14171E')]) for i in(0,2,4)],-1)
    im=Image.fromarray(np.dstack([c,np.full((S,S),255)]).astype(np.uint8));b=BR.crop((0,0,S*2,S*2)).resize((S,S));b.putalpha(b.getchannel('A').point(lambda v:round(v*.75)));im.alpha_composite(b);d=ImageDraw.Draw(im);d.rectangle([0,0,S-1,S-1],outline=(6,7,10),width=2);d.rectangle([3,3,S-4,S-4],outline=(110,88,40));return im.convert('RGB')
def sheet(S,C,P,out,t0):
    H=70+sum(44+((len(n.split())+C-1)//C)*(S+10) for _,n in G);o=Image.new('RGB',(C*(S+10)+30,H),(22,25,31));d=ImageDraw.Draw(o);d.text((20,14),t0,font=f,fill=(246,199,90));y=54
    for t,n in G:
        d.text((20,y),t,font=f,fill=(235,238,244));y+=36
        for i,k in enumerate(n.split()):
            x=20+i%C*(S+10);yy=y+i//C*(S+10);o.paste(steel(S),(x,yy));a=Image.open(f'ready/{k}.png').convert('RGBA').resize((P,P),Image.LANCZOS);o.paste(a,(x+(S-P)//2,yy+(S-P)//2),a)
        y+=((len(n.split())+C-1)//C)*(S+10)+8
    o.save(out)
sheet(128,12,112,'set_pc.png','WHOLE SET, PC size');sheet(70,16,60,'set_phone.png','WHOLE SET, PHONE size (60 pixels)')
