# the other 95 pictures (aura and roll are pure light: they stay ours) on 13 sheets: python sheets2.py <big folder>
import sys
from PIL import Image
from sheets import solid
G,M=(0,255,0),(255,0,255)
def w(s):return s.split()
# name: key colour, columns, rows, pictures in reading order
SETS2={
'C':(G,4,2,w('rank_BarBender rank_Goliath rank_HollowKing rank_GymGod rank_Godslayer rank_Bloodiron rank_Graveborn rank_Nameless')),
'D':(M,4,2,w('rank_GymRat rank_HeavyHitter rank_IronBeast rank_Juggernaut rank_Leviathan rank_Powerhouse rank_Regular rank_Unkillable')),
'E':(M,4,2,w('rank_Rookie rank_Tiny rank_WorldBreaker weight arrow bolt exp crew2')),
'F':(M,4,2,w('pulse luck gear giftgreen gifts tick stats medal')),
'H':(G,4,2,w('coins1 coins2 coins3 coins4 crown bell cane clock')),
'I':(G,4,2,w('dna dna3 dna10 giftpurple premium rush whistle whistle2')),
'J':(G,4,3,w('bar1 bar2 bar3 bar4 bar5 bar6 dumb1 belt armtable bench tire sleigh')),
'K':(G,4,3,w('s_bolt s_crew s_dna s_exp s_glow s_luck s_pulse s_rep s_time s_top s_weight')),
'P':(G,3,2,w('crewstar exp2 expclock f_BeastFormula f_CoconutWater f_Creatine')),
'Q':(G,3,2,w('f_ElitePreWorkout f_GainsSupp f_MassGainer f_ProteinPowder f_StarterBoost f_TitanSerum')),
'R':(M,3,2,w('f_BcaaRecovery f_GymMeal f_MonsterMix f_Supplements f_StaminaSupp f_WheyIsolate')),
'S':(G,3,2,w('fire shakes stamina starter supps trash')),
}
if __name__=='__main__':
    done=[n for v in SETS2.values() for n in v[3]];print(len(done),len(set(done)))
    for k,(key,c,r,names) in SETS2.items():
        S=Image.new('RGB',(1536,1024),key);cw,ch=1536//c,1024//r;m=min(cw,ch)*.82 if c==3 else min(cw,ch)*.88
        for i,n in enumerate(names):
            a=Image.open(f'{sys.argv[1]}/{n}.png').convert('RGBA');a=a.crop(a.getchannel('A').point(lambda v:255*(v>8)).getbbox());a=solid(a);s=m/max(a.size);a=a.resize((round(a.width*s),round(a.height*s)),Image.LANCZOS)
            S.paste(a,(i%c*cw+(cw-a.width)//2,i//c*ch+(ch-a.height)//2),a)
        S.save(f'ours_{k}.png')
