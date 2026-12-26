# python ready.py <big folder> <ready folder>: cuts each render to the object, adds one soft shadow (and a thin edge light), 256 px square
import sys,os,glob,numpy as np
from scipy.ndimage import gaussian_filter,distance_transform_edt
from PIL import Image,ImageFilter
S=256
for p in glob.glob(sys.argv[1]+'/*.png'):
    a=Image.open(p).convert('RGBA');a=a.crop(a.getchannel('A').point(lambda v:255*(v>8)).getbbox());k=(S-14)/max(a.size);a=a.resize((round(a.width*k),round(a.height*k)),Image.LANCZOS)
    o=Image.new('RGBA',(S,S));x,y=(S-a.width)//2,(S-a.height)//2-2
    m=Image.new('L',(S,S));m.paste(a.getchannel('A'),(x,y+8));m=m.filter(ImageFilter.GaussianBlur(5)).point(lambda v:round(v*.42));s=Image.new('RGBA',(S,S),(8,10,14,255));s.putalpha(m);o=Image.alpha_composite(o,s)
    # (a picture that is nearly all black gets a little more light)
    q=np.asarray(a).astype(float);l=q[...,:3].mean(-1)[q[...,3]>128].mean()
    l={'dumb1':48,'bench':62,'weight':66,'bar1':66,'bag':60}.get(os.path.basename(p)[:-4],l)
    if l<95:q[...,:3]=255*(q[...,:3]/255)**(1-.32*(95-l)/50);a=Image.fromarray(np.clip(q,0,255).astype(np.uint8));print(os.path.basename(p),round(l))
    # a thin cool light along the object's own edge, strongest at the top left: a dark tub stands out on dark steel (26 Dec)
    A=np.asarray(a).astype(float);al=A[...,3]/255;d=distance_transform_edt(np.pad(al>.5,1))[1:-1,1:-1];gy,gx=np.gradient(gaussian_filter(al,3));n=np.hypot(gx,gy)+1e-6
    side=np.clip(.55+.45*(gx*.5+gy*.8)/n,0,1);rim=np.clip(1-d/5.5,0,1)**1.3*side*(d>0)*np.clip(1.15-A[...,:3].mean(-1)/255*1.1,0,1)
    A[...,:3]+=(np.array([214,226,246])-A[...,:3])*(rim*.62)[...,None];a=Image.fromarray(np.clip(A,0,255).astype(np.uint8))
    t=Image.new('RGBA',(S,S));t.paste(a,(x,y));o=Image.alpha_composite(o,t);o.save(os.path.join(sys.argv[2],os.path.basename(p)))
