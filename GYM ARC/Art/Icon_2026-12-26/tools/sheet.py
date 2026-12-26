# the ONE sheet: python sheet.py out.jpg   (reads fin/icon.png fin/growth.png fin/boss.png fin/lift.png, results.txt)
import sys;from PIL import Image,ImageDraw,ImageFont
OUT=sys.argv[1];sys.argv=['jd','icon','1'];from jd import fit
B="C:/ObsidianOne/Claude+Obsidian/Roblox Playbook/Tools/fonts/Montserrat-Italic.ttf"
def F(s,w=700):
    try:f=ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf" if w>600 else "C:/Windows/Fonts/segoeui.ttf",s)
    except OSError:f=ImageFont.truetype("arial.ttf",s)
    return f
W=1880;S=Image.new("RGB",(W,2400),(24,26,32));d=ImageDraw.Draw(S);M=50
def pic(p,x,y,w,h,r=14):
    m=Image.new("L",(w*2,h*2));ImageDraw.Draw(m).rounded_rectangle((0,0,w*2-1,h*2-1),r*2,fill=255);S.paste(fit(p,w,h),(x,y),m.resize((w,h)))
def t(x,y,s,z=24,w=700,c=(238,240,246)):d.text((x,y),s,font=F(z,w),fill=c)
G=(168,174,190);y=36
t(M,y,"GYM ARC: new icon and thumbnails",44);t(M,y+58,"Nothing is uploaded. Say yes or no to the icon and to each thumbnail.",24,400,G);y+=130
t(M,y,"LIVE NOW",26,c=(255,140,130));t(M+960,y,"NEW ICON",26,c=(120,226,150));y+=44
pic("riv/live_icon.png",M,y,300,300);pic("riv/live_thumb.jpg",M+320,y,533,300)
pic("fin/icon.png",M+960,y,480,480,18);x=M+960+510
for z in(150,100,50):pic("fin/icon.png",x,y,z,z,max(6,z//12));t(x+z+16,y+z//2-14,{150:"on a phone",100:"in search",50:"very small"}[z],20,400,G);y+=z+24
y-=150+100+50+72
wrong=["7'0\": players stop at 6'6\"","old puffy body, bare arms and chest look","old logo and Santa hats","600 LB and +500 are on the old one"]
for i,s in enumerate(["7'0\" is not true: players stop at 6'6\"","the old puffy body, old logo, Santa hats","two more live pictures are dark, empty map shots"]):t(M,y+322+i*34,"•  "+s,22,400,G)
y+=530
t(M,y,"NEW THUMBNAILS",26,c=(120,226,150));y+=44;w=(W-2*M-40)//3;h=w*9//16
for i,(n,c) in enumerate((("growth","1  Growth"),("boss","2  Boss fight"),("lift","3  Heavy lift"))):pic(f"fin/{n}.png",M+i*(w+20),y,w,h);t(M+i*(w+20),y+h+10,c,24)
y+=h+66
t(M,y,"NEXT TO THIS WEEK'S TOP GYM GAMES, phone size",26);y+=44
R=["legends","powerlift","NEW","gymstar","strongman","monster","LIVE","walls","transform","league"];z=(W-2*M-9*18)//10
for i,r in enumerate(R):
    x=M+i*(z+18)
    if r=="NEW":d.rounded_rectangle((x-6,y-6,x+z+5,y+z+5),20,fill=(120,226,150))
    if r=="LIVE":d.rounded_rectangle((x-6,y-6,x+z+5,y+z+5),20,fill=(255,140,130))
    pic({"NEW":"fin/icon.png","LIVE":"riv/live_icon.png"}.get(r,f"riv/icon/{r}.png"),x,y,z,z)
    if r in("NEW","LIVE"):t(x+z/2-24,y+z+8,r.lower(),20,c=(120,226,150) if r=="NEW" else (255,140,130))
y+=z+58
t(M,y,"BLIND TEST: average place out of 12, lower is better",26);y+=48
X=[M,M+330,M+520,M+740,M+930,M+1130]
for x,h in zip(X[1:],("new","live","new","live")):t(x,y+30,h,20,400,G)
t(X[1],y,"quick AI judges",20,700,G);t(X[3],y,"stronger AI judges",20,700,G);y+=62
for n,a1,b1,a2,b2,v in (("Icon","2.0","4.3","2.8","2.6","wins with one, ties with the other"),("1  Growth","2.7","7.3","2.3","4.2","wins with both"),("2  Boss fight","4.0","7.3","4.2","4.2","wins with one, ties with the other"),("3  Heavy lift","4.2","7.3","2.6","4.2","wins with both")):
    t(X[0],y,n,24)
    for x,q,g in((X[1],a1,1),(X[2],b1,0),(X[3],a2,1),(X[4],b2,0)):t(x,y,q,24,700,(120,226,150) if g else (255,140,130))
    t(X[5],y+2,v,22,400,G);y+=38
y+=14
for l in ("12 to 16 judges for each number. They saw ours among 11 of this week's top games and were not told which was ours.","This is weak proof: they are AI judges playing 9-year-olds, not children. The real test is Roblox's own, against the live pictures."):t(M,y,l,22,400,G);y+=32
S.crop((0,0,W,y+30)).save(OUT,quality=92)
