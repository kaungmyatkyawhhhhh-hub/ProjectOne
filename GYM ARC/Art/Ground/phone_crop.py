"""Studio capture (1354x801, camera FOV 83.7) -> phone 844x390 at FOV 70: crop the middle 2.164:1 band, resize.
    python phone_crop.py <in.jpg> <out.jpg>"""
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert('RGB')
w, h = im.size
ch = round(w / (844 / 390))
top = (h - ch) // 2
im.crop((0, top, w, top + ch)).resize((844, 390), Image.LANCZOS).save(sys.argv[2], quality=92)
