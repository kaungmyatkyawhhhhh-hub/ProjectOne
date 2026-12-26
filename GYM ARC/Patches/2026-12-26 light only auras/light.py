# LIGHT ONLY auras: the pictures one camera-facing layer each, black = nothing -> tex/<name>.png (512, white-free edge). No body, no object in any of them.
import os,sys
src=open('aura2d.py',encoding='utf8').read().split('def shot(')[0]
exec('\n'.join(l for l in src.split('\n') if not l.startswith('B={')))
os.makedirs('tex',exist_ok=True)
def save(n,im,cy,S,edge=.10):   # square window S wide round (CX,cy)
    im=np.clip(im,0,1.4);pad=600;P=cv2.copyMakeBorder(im.astype(np.float32),pad,pad,pad,pad,cv2.BORDER_CONSTANT);x0,y0=int(CX-S/2)+pad,int(cy-S/2)+pad;q=cv2.resize(P[y0:y0+S,x0:x0+S],(512,512),interpolation=cv2.INTER_AREA)
    yy_,xx_=np.mgrid[0:512,0:512]/511.;f=np.clip(np.minimum.reduce([xx_,1-xx_,yy_,1-yy_])/edge,0,1);f=f*f*(3-2*f);a=np.clip(q.max(2),0,1)*f;c=np.clip(q/np.maximum(q.max(2,keepdims=True),1e-3),0,1)
    c[a<.004]=0;cv2.imwrite(f'tex/{n}.png',np.dstack([c[...,::-1]*255,a*255]).round().astype(np.uint8));print(n,'stud size /body height',round(S/472,2),'centre above feet',round((FEET-cy)/472,2))
hole=lambda cx,cy,rx,ry:ss(.6,1.15,np.hypot((xx-cx)/rx,(yy-cy)/ry))[...,None]
G=lambda c,s:np.exp(-c**2/s)
def rays(cx,cy,r0,r1,n,seed,c0,c1):   # a crown of light: soft rays of uneven length, empty in the middle
    dx,dy=xx-cx,yy-cy;d=np.hypot(dx,dy);a=np.arctan2(dy,dx);r=rg(seed);o=np.zeros((H,W),np.float32)
    for i in range(n):
        q=np.abs((a-(i+r.uniform(-.25,.25))*2*math.pi/n+math.pi)%(2*math.pi)-math.pi);ln=r0+(r1-r0)*(1 if i%2==0 else .62)*r.uniform(.88,1.05);u=np.clip((d-r0)/(ln-r0),0,1);w=(math.pi/n*.62)*(1-u*.72);o=o+np.exp(-(q/w)**2*1.6)*(1-u)**1.3*ss(r0*.55,r0*1.05,d)
    o=np.clip(o,0,1)[...,None];return o*(np.array(c0)*o+np.array(c1)*(1-o))
def arcs(cx,cy,L,col,blur=1.6,glow=14):   # sweeping lines of light: (radius x, radius y, start, length, width, tilt)
    im=np.zeros((H*2,W*2),np.float32)
    for rx,ry,s0,ln,w,tl in L:
        for i in range(300):
            u=i/299;t=s0+ln*u;x,y=rx*math.cos(t),ry*math.sin(t);x,y=x*math.cos(tl)-y*math.sin(tl),x*math.sin(tl)+y*math.cos(tl);v=math.sin(math.pi*u)**.9;cv2.circle(im,(int(2*(cx+x)),int(2*(cy+y))),max(1,int(w*v*2)),float(v),-1,cv2.LINE_AA)
    im=cv2.resize(im,(W,H),interpolation=cv2.INTER_AREA);k=np.clip(cv2.GaussianBlur(im,(0,0),blur)*.8+cv2.GaussianBlur(im,(0,0),glow)*.9,0,1)[...,None];return k*(np.array(col)*(1-k*.45)+k*.45)
def bulbs(seed,part):   # rows of small warm lights hanging in swags, soft round glows only
    o=np.zeros((H,W,3),np.float32);C_=((1,.22,.16),(.25,.95,.35),(1,.72,.2),(1,.93,.78));k=0
    for y0,sag,rx in((205,60,250),(330,58,262),(455,56,240),(572,40,205)):
        for i in range(9):
            u=i/8;x=CX-rx+2*rx*u;y=y0+sag*(1-(2*u-1)**2);k+=1
            if (k%2)!=part:continue
            c=np.array(C_[(k//2+seed)%4]);d=np.hypot(xx-x,yy-y);o=o+(np.exp(-(d/7.)**2)[...,None]*(c*.6+.4)*1.1+np.exp(-(d/24)**2)[...,None]*c*.60)
    return o
FL=np.zeros((H,W),np.float32)
save('star_sky',aurora(41)*(ss(400,250,yy)*ss(4,120,yy))[...,None]*1.15,215,560)
save('star_sky2',aurora(57)[:,::-1]*(ss(400,250,yy)*ss(4,120,yy))[...,None]*1.15,215,560)
save('star',np.clip(startlight(CX,260,225,(1,.84,.45))*1.25,0,1.3),260,560,.04)
hf=wing(-1,5,42);hi=wing(1,8,10);fire=ramp(hf,[(.5,.05,0),(1,.34,.03),(1,.80,.35)]);ice=ramp(hi,[(.02,.12,.55),(.16,.52,1),(.82,.96,1)])
fi=scr(fire,ice);fi=np.clip(cv2.GaussianBlur(fi,(0,0),5)*.75+fi*.18+cv2.GaussianBlur(fi,(0,0),26)*.55,0,1)   # soft light, no feather edge
save('fire_ice',fi*ss(4,90,yy)[...,None],300,700)
def candy(cx,cy):   # five soft ribbons of red and white light, thin and long, turning round the body; no stripes, no hooks
    dx,dy=xx-cx,yy-cy;d=np.hypot(dx,dy)+1e-3;t=d/290.;o=np.zeros((H,W,3),np.float32)
    for i in range(10):
        a=np.arctan2(dy,dx)-t*1.05-i*math.pi/5;q=(a+math.pi)%(2*math.pi)-math.pi;w=.20*np.clip(1.1-t*.55,.2,1);m=np.exp(-(q/w)**2*1.5)*ss(.22,.50,t)*ss(1.08,.62,t);o=scr(o,m[...,None]*np.array((1,.07,.13) if i%2 else (1,.88,.88))*(1. if i%2 else .72))
    return np.clip(o*.9+cv2.GaussianBlur(o,(0,0),18)*.6,0,1).astype(np.float32)
save('candy',candy(CX,385),385,700)
_d=np.hypot(xx-CX,yy-385)   # (drawn in the middle of the canvas so no ray is cut; it hangs at 262)
sun=scr(rays(CX,385,70,318,16,3,(1,.95,.74),(1,.55,.08))*1.15,rays(CX,385,80,215,40,9,(1,.90,.60),(1,.50,.06))*.55)
save('legend_rays',scr(sun,(np.exp(-((_d-60)/70)**2)*.42)[...,None]*np.array((1,.62,.16))),385,700,.05)
ring=sum((np.exp(-((_d-r)/w)**2)*g+np.exp(-((_d-r)/(w*6))**2)*g*.38) for r,w,g in((150,3.6,1.),(168,1.5,.6)))
an=np.arctan2(yy-385,xx-CX);ring=ring*(.35+.65*(.5+.5*np.cos(an*3))**1.2)
save('legend_ring',ring[...,None]*(np.array((1,.70,.20))*(1-np.clip(ring,0,1)[...,None]*.55)+np.clip(ring,0,1)[...,None]*.55),385,700,.05)
save('blizzard',scr(arcs(CX,330,[(250,72,.2,3.6,4.2,-.30),(225,58,3.3,3.4,3.2,-.22),(200,200,3.6,1.9,2.6,0),(236,236,.5,1.7,2.4,0),(265,96,2.2,3.0,2.8,.34)],(.40,.76,1)),sparks(60,((.85,.95,1),(.5,.8,1)),4,(70,70,620,600),(1.2,3.2),2.2)*.9),330,640)
save('fairy_a',bulbs(1,0),385,640);save('fairy_b',bulbs(2,1),385,640)
