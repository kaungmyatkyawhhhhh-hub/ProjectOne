"""Four captures (each 980x550) of one ChatGPT picture shown 1536 css px wide at 125 % -> gpt/out18/<name>.png, 1920x1080, no scaling at all.
python -X utf8 -I gpt/join18.py <tool-results folder> name=topleft,topright,lowleft,lowright ..."""
import sys; from PIL import Image,ImageFilter; import numpy as np
for q in sys.argv[2:]:
    n,f=q.split("="); p=[Image.open(f"{sys.argv[1]}/mcp-claude-in-chrome-blob-{v}.png").convert("RGB") for v in f.split(",")]; A=[np.asarray(v).astype(int) for v in p]
    s=[abs(A[0][:,942:978]-A[1][:,2:38]).mean(),abs(A[0][532:548]-A[2][2:18]).mean()]
    o=Image.new("RGB",(1920,1080)); [o.paste(v,(x,y)) for v,(x,y) in zip(p,((0,0),(940,0),(0,530),(940,530)))]; o.save(f"gpt/out18/{n}.png"); print(n,p[0].size,"seams",[round(float(v),2) for v in s])
