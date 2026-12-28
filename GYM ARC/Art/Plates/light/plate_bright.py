# Is a stand-in plate as bright as today's? Same renderer, same light, same print; the flat face between hub and rim, both faces.
#   python plate_bright.py [light.glb]      FAIL = any face of any weight differs by more than 5%
import sys,os,math,numpy as np
H=os.path.dirname(os.path.abspath(__file__)); S="C:/Users/kaung/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8a77ca2e-88c8-4488-a221-ca3ac3b8e9a3/speed/60fps"
sys.path.insert(0,S)
import plates as P   # (the offline renderer: views.py uses it too)
NEW=P.glb(sys.argv[1] if len(sys.argv)>1 else H+"/GymArcPlateLight.glb")
R=np.array([[0,0,-1],[0,1,0],[1,0,0]],float)
COL={45:(0x1c,0x4c,0x9e),35:(0xc8,0x4a,0x0a),25:(0xd0,0xa4,0x16),10:(0x24,0x79,0x3f)}
def face(M,lb,ang):
    p,n,u,f,sh=M; q=p*2.3
    img=np.asarray(P.draw([(q@R.T,n@R.T,u,f,np.array(COL[lb])/255,P.mips(P.P+f"tex/bumper_{lb}.png"),sh)],5.2,(520,520),ang,0),float)
    if img.max()<=1.001: img=img*255
    px=(720/2/math.tan(math.radians(35)))*2.3/5.2          # plate diameter in pixels
    y,x=np.mgrid[0:520,0:520]; r=np.hypot(x-260,y-260)/px
    ring=img[(r>0.23)&(r<0.37)][:,:3]
    return float(np.median(ring@np.array([.2126,.7152,.0722])))   # median: the white letters don't count
bad=0
for lb in COL:
    old=P.glb(P.P+f"free/mesh/GymArcFree_{lb}.glb")
    for name,a in (("front",0),("back",180)):
        o,n=face(old,lb,a),face(NEW,lb,a); d=100*(n/o-1); ok=abs(d)<=5; bad+=not ok
        print(f"{'PASS' if ok else 'FAIL'} {lb:>3} {name:<5} today {o:6.1f}  light {n:6.1f}  {d:+.1f}%")
print("PLATE BRIGHTNESS:","PASS" if not bad else f"FAIL ({bad} faces)"); sys.exit(1 if bad else 0)
