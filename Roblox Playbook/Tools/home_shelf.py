"""Home shelf test (from @nebula.blx, 22 Dec 2026): put new thumbnails on a fake Roblox home page among real rivals and see which one a kid would click.
  python home_shelf.py OUT_DIR --ours a.png b.png --rivals folder_or_files... [--cols 4 --rows 3 --shuffles 3]
Writes shelf_1.png ... (PC size), shelf_1_phone.png (2 columns, phone size) and KEY.txt (which tile is ours).
Each shuffle holds ONE of ours, so ours never compete with each other, at a different spot every time.
Use: give the shelf, not the key, to a judge who has not seen our art: "You are 9, on the Roblox home page. Which 3 do you click first, and which would you never click? Say the tile number and why."
A new thumbnail passes when it is in the top 3 in most shuffles AND beats the current live one in the same slots. Then the real test is Roblox's own numbers."""
import sys,os,glob,random,argparse
from PIL import Image,ImageDraw,ImageFont
def files(a):
    o=[]
    for p in a: o+=sorted(f for f in glob.glob(glob.escape(p)+'/*') if f.lower().endswith(('.png','.jpg','.jpeg','.webp'))) if os.path.isdir(p) else [p]
    return o
def wide(p,w,h):
    i=Image.open(p).convert('RGB');k=max(w/i.width,h/i.height);i=i.resize((round(i.width*k),round(i.height*k)),Image.LANCZOS)
    x,y=(i.width-w)//2,(i.height-h)//2;return i.crop((x,y,x+w,y+h))
def shelf(P,cols,w,out):
    h=round(w*9/16);g=max(8,w//22);bar=max(7,w//26);r=max(5,w//28);R=-(-len(P)//cols);S=Image.new('RGB',(cols*(w+g)+g,R*(h+bar+3*g)+g),(35,37,39));d=ImageDraw.Draw(S);rnd=random.Random(1)
    try: f=ImageFont.truetype('arialbd.ttf',max(11,w//22))
    except OSError: f=ImageFont.load_default()
    for k,p in enumerate(P):
        x=g+k%cols*(w+g);y=g+k//cols*(h+bar+3*g);m=Image.new('L',(w,h));ImageDraw.Draw(m).rounded_rectangle((0,0,w-1,h-1),r,fill=255);S.paste(wide(p,w,h),(x,y),m)
        d.rounded_rectangle((x,y+h+g//2,x+int(w*rnd.uniform(.5,.85)),y+h+g//2+bar),bar//2,fill=(150,152,160));d.text((x+w,y+h+g//2+bar//2),str(k+1),font=f,fill=(110,112,118),anchor='rm')
    S.save(out)
if __name__=='__main__':
    a=argparse.ArgumentParser();a.add_argument('out');a.add_argument('--ours',nargs='+',required=True);a.add_argument('--rivals',nargs='+',required=True);a.add_argument('--cols',type=int,default=4);a.add_argument('--rows',type=int,default=3);a.add_argument('--shuffles',type=int,default=3);a.add_argument('--seed',type=int,default=7);a=a.parse_args()
    O,V=files(a.ours),files(a.rivals);n=a.cols*a.rows-1;assert len(V)>=n,f'need {n} rivals, got {len(V)}';os.makedirs(a.out,exist_ok=True);rnd=random.Random(a.seed);K=[];c=0
    for s in range(a.shuffles):
        riv=rnd.sample(V,n);spot=rnd.randrange(n+1)   # same rivals and same spot for every one of ours = a fair comparison
        for o in O:
            c+=1;P=riv[:spot]+[o]+riv[spot:];shelf(P,a.cols,300,f'{a.out}/shelf_{c}.png');shelf(P,2,170,f'{a.out}/shelf_{c}_phone.png');K.append(f'shelf_{c}: tile {spot+1} = {o}')
    open(f'{a.out}/KEY.txt','w',encoding='utf-8').write('\n'.join(K));print('\n'.join(K))
