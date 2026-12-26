# words, sizes and the real logo on the four finished pictures (exact, no AI letters)
from txt import *;from logo import logo;from PIL import ImageEnhance
R=dict(edge="#ffffff",ink="#8a0f0c")
def T(raw,ws,lg=None):
    i=Image.open(f"ideas/{raw}_raw.png").convert("RGBA")
    for t,x,y,h in ws:put(i,t,x,y,h,4)
    if lg:q=logo(lg[2]);i.alpha_composite(q,(lg[0]-q.width//2,lg[1]-q.height))
    return i.convert("RGB")
W=dict(growth=[("TOO BIG!",-6,-14,150)],boss=[("TOO EASY!",10,0,170)],lift=[("1000 LB",-4,8,122)])
P=dict(growth=(1092,1072,230),boss=(900,1074,230),lift=(1024,1074,215))
for n in W:T(n,W[n]).save(f"ideas/g_{n}.png");T(n,W[n],P[n]).save(f"ideas/gl_{n}.png")
def icon(num="6'6\"",at=(430,760,205),lg=270):
    i=ImageEnhance.Color(Image.open("ideas/icon_final_raw.png").convert("RGB").crop((30,24,1204,1198)).resize((1024,1024),Image.LANCZOS)).enhance(1.12).convert("RGBA")
    put(i,"5'0\"",2,4,165,4);put(i,num,*at,4,**R)
    if lg:q=logo(lg);i.alpha_composite(q,(4,1024-q.height))
    return i.convert("RGB")
if __name__=="__main__":icon().save("ideas/g_icon.png")
