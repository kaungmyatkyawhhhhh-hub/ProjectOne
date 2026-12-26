# four 960x540 quarter zooms -> one 1920x1080: python q4.py a b c d out
import sys;from PIL import Image
s=Image.new("RGB",(1920,1080))
for p,o in zip(sys.argv[1:5],((0,0),(960,0),(0,540),(960,540))):s.paste(Image.open(p).convert("RGB"),o)
s.save(sys.argv[5])
