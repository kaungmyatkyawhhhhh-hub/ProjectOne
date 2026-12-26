import icon2 as I
from txt import put;from logo import logo;from PIL import Image,ImageEnhance
P3=(("+500",790,150,56),("+500",765,248,70),("+500",722,360,90))
I.make(num=False,pops=P3,out="r12_pops3")
i=Image.open("ideas/r12_pops3.png").convert("RGBA");put(i,"5'0\"",690,880,112,4);i.convert("RGB").save("ideas/r12_pops3_5ft.png")
I.make(num=True,pops=(("+500",800,190,62),("+500",745,300,82)),out="r12_pops_num")
i=Image.open("ideas/g_icon.png").convert("RGBA")
for t,x,y,h in(("+500",790,330,62),("+500",745,430,82)):put(i,t,x,y,h,4,**I.G)
i.convert("RGB").save("ideas/r12_split_pops.png")
