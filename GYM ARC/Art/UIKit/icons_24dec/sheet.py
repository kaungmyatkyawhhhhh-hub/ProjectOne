# ONE sheet: now beside new, phone and PC
from PIL import Image,ImageDraw,ImageFont
G='../gui_22dec/';N=G+'now_v4658/';F=lambda s:ImageFont.truetype(G+'ironhouse/Montserrat-Black.ttf',s)
R=[('Walking around','phone_hud_walking','pc_hud_walking','hud'),('More','pc_more_drawer','pc_more_drawer','more'),('Shop','phone_store','pc_store','shop'),('Items','phone_inventory','pc_inventory_filled','items'),('Daily reward','pc_daily_streak','pc_daily_streak','daily'),('Daily workout','phone_daily','phone_daily','work'),('Christmas calendar','pc_christmas_calendar','pc_christmas_calendar','xmas')]
w1,h1,w2=760,351,575;W=30+2*(w1+20)+2*(w2+20)+10;S=Image.new('RGB',(W,110+len(R)*(h1+62)+20),(15,17,22));d=ImageDraw.Draw(S)
X=[30,30+w1+20,30+2*(w1+20),30+2*(w1+20)+w2+20]
for x,t,c in zip(X,('PHONE NOW','PHONE NEW','PC NOW','PC NEW'),('#9aa4b5','#3ddc97')*2): d.text((x,34),t,font=F(38),fill=c)
def fit(p,w,h):
    m=Image.open(p).convert('RGB');k=max(w/m.width,h/m.height);m=m.resize((round(m.width*k),round(m.height*k)),3);l=(m.width-w)//2;t=(m.height-h)//2;return m.crop((l,t,l+w,t+h))
for i,(t,a,b,n) in enumerate(R):
    y=110+i*(h1+62);d.text((30,y),t,font=F(28),fill='#fff')
    if a==b: d.text((30+d.textlength(t,font=F(28))+18,y+8),'(only a phone shot of this one)' if a[1]=='h' else '(only a PC shot of this one)',font=F(17),fill='#9aa4b5')
    for x,p,w in zip(X,(N+a+'.jpg',n+'_ph.png',N+b+'.jpg',n+'_pc.png'),(w1,w1,w2,w2)): S.paste(fit(p,w,h1),(x,y+42))
S.save('OUR MENUS with the bought icons.jpg',quality=92);print(S.size)
