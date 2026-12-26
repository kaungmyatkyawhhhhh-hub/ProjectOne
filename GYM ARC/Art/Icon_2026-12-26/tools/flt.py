# a fresh, strict viewer looks for faults in one picture: python flt.py pic
import sys,subprocess,json,shutil,os
from PIL import Image
for p in sys.argv[1:]:
    f="pg/f_%s.jpg"%os.path.basename(p)[:-4];Image.open(p).convert("RGB").save(f,quality=93)
    q=f'''Use the Read tool on the picture {f}. It is a cartoon picture for a kids' game shop page. You never saw it before. 1) List real drawing faults only, with place: wrong number of fingers, broken or bent bar, plates that don't match, limbs joined wrong, cut off things, unreadable or covered letters. 2) Would a strict children's platform reviewer see anything sexual, near-naked, violent or unsafe? yes or no and what. 3) Does any character or sign look like a real person, a brand, or a character from another game or film? 4) What happens in the picture, in one sentence. 5) Three things that make it look machine-made or cheap, if any. Under 170 words.'''
    r=subprocess.run('claude -p --model opus --system-prompt "You look at one picture and answer." --tools Read --allowedTools Read --setting-sources "" --strict-mcp-config --disable-slash-commands --no-session-persistence --output-format json',input=q,capture_output=True,text=True,encoding="utf-8",timeout=170,shell=True);print("==",p);print(json.loads(r.stdout)["result"])
