# our 12 most seen pictures (the clean 512 px renders, no shadow) on two sheets for ChatGPT: python sheets.py <big folder>
import sys,numpy as np
from scipy.ndimage import binary_erosion
from PIL import Image
def solid(a): # (a clear cup would let the key colour through: a light grey behind it, the edge stays soft)
    m=binary_erosion(np.asarray(a)[...,3]>40,iterations=2);b=Image.new('RGBA',a.size,(205,205,218,255));b.putalpha(Image.fromarray((m*255).astype('uint8')));return Image.alpha_composite(b,a)
SETS={'A':((0,255,0),['shop','bag','dumbred','coin','coins','f_Shake']),'B':((255,0,255),['more','daily','xmas','f_PreWorkout','rank_Lifter','top'])}
if __name__=='__main__':
    for k,(key,names) in SETS.items():
        S=Image.new('RGB',(1536,1024),key)
        for i,n in enumerate(names):
            a=Image.open(f'{sys.argv[1]}/{n}.png').convert('RGBA');a=a.crop(a.getchannel('A').point(lambda v:255*(v>8)).getbbox());a=solid(a);s=400/max(a.size);a=a.resize((round(a.width*s),round(a.height*s)),Image.LANCZOS)
            S.paste(a,(i%3*512+(512-a.width)//2,i//3*512+(512-a.height)//2),a)
        S.save(f'ours_{k}.png')
