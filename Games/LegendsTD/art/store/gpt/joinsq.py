"""Six captures (each 980x550) of one square ChatGPT picture shown 1003.2 css px wide at 125 % -> gpt/out18/<name>.png, 1254x1254, no scaling at all.
Regions: left [0,y,784,y+440], right [220,y,1004,y+440]; rows y=0 and y=300 with the picture at top 0, then y=0 with the picture moved up 564.
python -X utf8 -I gpt/joinsq.py <tool-results folder> name=r1left,r1right,r2left,r2right,r3left,r3right ..."""
import sys,os; from PIL import Image; import numpy as np; M=int(os.environ.get("MID","300"))*5//4  # css y of the middle row: 300 (window 742 high) or 240 (686 high)
for q in sys.argv[2:]:
    n,f=q.split("="); p=[Image.open(f"{sys.argv[1]}/mcp-claude-in-chrome-blob-{v}.png").convert("RGB") for v in f.split(",")]
    o=Image.new("RGB",(1255,1255)); X,Y=(0,275),(0,M,705)
    [o.paste(p[r*2+c],(X[c],Y[r])) for r in range(3) for c in (0,1)]
    A=[np.asarray(v).astype(int) for v in p]; print(n,p[0].size,"seams",round(float(np.abs(A[0][:,275:]-A[1][:,:705]).mean()),2),round(float(np.abs(A[0][M:]-A[2][:550-M]).mean()),2),round(float(np.abs(A[2][705-M:]-A[4][:M-155]).mean()),2))
    o.crop((0,0,1254,1254)).save(f"gpt/out18/{n}.png")
