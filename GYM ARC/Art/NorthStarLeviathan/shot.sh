#!/bin/bash
# shot.sh FILE.blend OUT views [box]
BL="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"; rm -f gate/_s_*.png
"$BL" -b "$1" --python look.py -- gate/_s "$3" $4 2>&1 | grep -iE "error|line "
python - "$2" "$3" <<'P'
import sys
from PIL import Image
a=[Image.open(f'gate/_s_{v}.png').convert('RGB') for v in sys.argv[2].split(',')];n=2 if len(a)>2 else 1;r=(len(a)+n-1)//n
s=Image.new('RGB',(1100*n,620*r));[s.paste(i,(1100*(k%n),620*(k//n))) for k,i in enumerate(a)];s.save(sys.argv[1],quality=90)
P
