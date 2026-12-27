from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
import sys,glob,numpy as np
R=sys.argv[1]+'/'   # folder with the real screenshot; argv[2] = folder with head.png and Oswald-Bold.ttf
O='../icons_24dec/own/';K=4
F=lambda s,v:(lambda f:(f.set_variation_by_axes([v]),f)[1] if hasattr(f,'get_variation_axes') and 0 else f)(ImageFont.truetype(sys.argv[2]+'/Oswald-Bold.ttf',int(s*K)))
hexa=lambda h:np.array([int(h[i:i+2],16) for i in(0,2,4)],float)
def grad(w,h,cs):
    t=np.linspace(0,1,h)[:,None];c=[hexa(x) for x in cs];a=np.where(t<.5,c[0]+(c[1]-c[0])*t*2,c[1]+(c[2]-c[1])*(t*2-1));return np.repeat(a[:,None],w,1)
def lines(text,f,most):                       # as narrow as the words, never one word alone on a line
    w=lambda s:f.getlength(s)/K
    if w(text)<=most:return [text]
    ws=text.split();best=min(range(2,len(ws)-1),key=lambda i:max(w(' '.join(ws[:i])),w(' '.join(ws[i:]))));return [' '.join(ws[:best]),' '.join(ws[best:])]
def plate(name,text,head,k=1.0,tail=.75,most=330):
    fn,ft=F(15*k,700),F(21*k,500);L=lines(text,ft,most*k);tw=max([ft.getlength(l) for l in L]+[fn.getlength(name)])/K;p=9*k;fs=50*k if len(L)==1 else 62*k;lh=25*k
    H=max(fs,18*k+lh*len(L))+2*6*k;W=6*k+fs+p+tw+14*k;T=11*k;w,h=int(W*K),int(H*K);M=int(16*K)
    im=Image.new('RGBA',(w+2*M,h+2*M+int(T*K)));mk=Image.new('L',im.size);d=ImageDraw.Draw(mk);r=int(5*k*K);tx=M+int(w*tail)
    d.rounded_rectangle((M,M,M+w,M+h),r,fill=255);d.polygon([(tx-int(10*k*K),M+h-2),(tx+int(10*k*K),M+h-2),(tx+int(3*k*K),M+h+int(T*K))],fill=255)
    sh=mk.filter(ImageFilter.GaussianBlur(4*K)).point(lambda v:int(v*.6));im.paste((6,8,12,255),(0,3*K),None) if 0 else None
    s=Image.new('RGBA',im.size,(5,7,11,255));s.putalpha(sh);im=Image.alpha_composite(im,ImageChops.offset(s,0,3*K))
    def fill(mask,cols,br,light):
        a=grad(im.width,im.height,cols);b=Image.open(O+'shape_brushed.png').convert('RGBA');t=np.asarray(b.resize((700,700)));n=np.tile(t,(im.height//700+1,im.width//700+1,1))[:im.height,:im.width].astype(float);al=n[...,3:]/255*br
        a=a*(1-al)+n[...,:3]*al;x=np.linspace(0,1,im.width)[None,:,None];a=a*(1+light*np.exp(-((x-.28)/.22)**2));o=Image.fromarray(np.clip(a,0,255).astype(np.uint8)).convert('RGBA');o.putalpha(mask);return o
    er=lambda m,px:m.filter(ImageFilter.MinFilter(2*int(px)+1))
    im=Image.alpha_composite(im,fill(mk,['0b0d12']*3,0,0));g=er(mk,1.1*k*K);im=Image.alpha_composite(im,fill(g,['F3D25E','D79F1C','8a6210'],.35,.25));i=er(g,1.7*k*K);im=Image.alpha_composite(im,fill(i,['4a5161','2b303c','171b23'],.42,.22))
    # the face in a dark well with a thin steel edge
    x0,y0=M+int(6*k*K),M+int((H-fs)/2*K);n=int(fs*K);wl=Image.new('L',im.size);ImageDraw.Draw(wl).rounded_rectangle((x0,y0,x0+n,y0+n),int(4*k*K),fill=255)
    im=Image.alpha_composite(im,fill(wl,['8790a3','596173','3a404d'],.2,0));w2=er(wl,1.2*k*K);im=Image.alpha_composite(im,fill(w2,['323845','1f242e','12151c'],.3,0))
    a=head.copy();a=a.resize((int(n*.98),int(n*.98*a.height/a.width)),Image.LANCZOS);t=Image.new('RGBA',im.size);t.paste(a,(x0+int(n*.01),y0+int(n*.09)),a);t.putalpha(ImageChops.multiply(t.getchannel('A'),w2));im=Image.alpha_composite(im,t)
    d=ImageDraw.Draw(im);X=x0+n+int(p*K);b=18*k+lh*len(L);Y=M+int((H-b)/2*K)-int(2.5*k*K)
    for q,c in((1,(8,10,14,170)),(0,(255,210,87,255))):d.text((X,Y+q*K),name,font=fn,fill=c)
    for j,l in enumerate(L):
        for q,c in((1,(8,10,14,190)),(0,(238,242,248,255))):d.text((X,Y+int((17+j*25)*k*K)+q*K),l,font=ft,fill=c)
    return im.resize((im.width//K,im.height//K),Image.LANCZOS),W,H
def old(name,text,k,most):                    # the box of today, redrawn from the owner's description only for the second line
    pass
if __name__=='__main__':
    a=Image.open(glob.glob(R+'*8xnu33.jpg')[0]).convert('RGBA');head=Image.open(sys.argv[2]+'/head.png').convert('RGBA');head=head.crop(head.getbbox())
    b=a.copy();box=(462,112,1098,188)          # take the old box out: fill with the floor next to it
    src=a.crop((462,190,1098,266)).filter(ImageFilter.GaussianBlur(2));f=np.asarray(a).copy();
    from scipy.ndimage import gaussian_filter
    rows=f[108:112,462:1098,:3].astype(float).mean(0);rows2=f[188:192,462:1098,:3].astype(float).mean(0);t=np.linspace(0,1,76)[:,None,None];z=rows[None]*(1-t)+rows2[None]*t;z+=np.random.default_rng(2).normal(0,1.5,z.shape);f[112:188,462:1098,:3]=np.clip(z,0,255);b=Image.fromarray(f)
    p,W,H=plate('JAY CUTTER','See these legs? Built them one plate at a time.',head,1.18,.86);b.alpha_composite(p,(int(780-p.width/2),92));print(W,H)
    q,W2,H2=plate('ARNIE STRONGEGGER',"So you're Dex's new project. Come find me when you can lift more than me.",head,1.18,.5)
    f=ImageFont.truetype('arialbd.ttf',26);S=Image.new('RGBA',(1559,2*430+70+230),(18,20,26,255));d=ImageDraw.Draw(S)
    d.text((14,4),'NOW (real screenshot, phone layout)',font=f,fill=(240,200,90));S.paste(a.crop((0,0,1559,390)),(0,38));d.text((14,436),'NEW (drawn over the same picture; the face is a stand-in)',font=f,fill=(240,200,90));S.paste(b.crop((0,0,1559,390)),(0,470))
    d.text((14,868),'A long line: two even lines, no word alone',font=f,fill=(240,200,90));S.paste((46,48,54,255),(0,902,1559,1160));S.alpha_composite(q.resize((int(q.width*1.35),int(q.height*1.35)),Image.LANCZOS),(420,925));S.convert('RGB').save('box.jpg',quality=92)
