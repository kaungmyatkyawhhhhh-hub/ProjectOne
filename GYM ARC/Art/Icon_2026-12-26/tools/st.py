# stitch two half zooms (1568x784 each) into one square: python st.py top bottom out size
import sys;from PIL import Image
a,b=[Image.open(p).convert("RGB") for p in sys.argv[1:3]];s=Image.new("RGB",(a.width,a.height+b.height));s.paste(a,(0,0));s.paste(b,(0,a.height));s.resize((int(sys.argv[4]),)*2,Image.LANCZOS).save(sys.argv[3])
