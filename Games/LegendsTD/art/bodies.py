# Whole figures for the units page and the win ribbon, one picture: 3 across, 341 each, in the order of Art.Bodies.   python bodies.py <folder with full_*.png and hut_front.png>
import os,sys; from PIL import Image,ImageFilter
N=["Llanero","Abuela","Capybara","Gallo","Chupacabra","Silbon","Yaga"]; s=Image.new("RGBA",(1024,1024),(20,16,34,0))
for k,n in enumerate(N):
    im=Image.open(os.path.join(sys.argv[1],"hut_front.png" if n=="Yaga" else "full_%s.png"%n)).convert("RGBA"); im=im.crop(im.getbbox()); im.thumbnail((470,470),Image.LANCZOS); q=Image.new("RGBA",(512,512)); q.paste(im,((512-im.width)//2,500-im.height)); a=q.split()[3]   # everybody stands on the lower edge
    big=a.point(lambda v:255 if v>90 else 0).filter(ImageFilter.MaxFilter(13)).filter(ImageFilter.GaussianBlur(1.4)); bg=Image.new("RGBA",q.size,(20,16,34,0)); bg.putalpha(big); bg.alpha_composite(q); s.paste(bg.resize((337,337),Image.LANCZOS),(k%3*341+2,k//3*341+2))
s.save(os.path.join(os.path.dirname(os.path.abspath(__file__)),"icons","bodies.png"))
