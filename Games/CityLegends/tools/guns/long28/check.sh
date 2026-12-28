#!/bin/sh
# check.sh <gun>: the 3D gate, the upload check, then the numbers of the last run. From Games/CityLegends.
o=build/guns28/$1; (cd ../..; python "Roblox Playbook/Tools/model_gate.py" Games/CityLegends/$o/$1.glb --max-tris 12000; python "Roblox Playbook/Tools/model_gate.py" Games/CityLegends/$o/$1_far.glb --max-tris 2500)
python tools/upload_check.py $o/$1_color.png $o/$1_normal.png $o/$1_roughness.png $o/$1_metalness.png $o/icon_$1.png 2>/dev/null | cut -c1-160
python -c "from PIL import Image;import sys;[print(f[-22:], Image.open(f).size, Image.open(f).mode) for f in sys.argv[1:]]" $o/$1_color.png $o/$1_normal.png $o/$1_roughness.png $o/$1_metalness.png $o/icon_$1.png
grep -aE "HIDDEN|RIM|RAYS|FAR 2|rror:" $o/log.txt | cut -c1-420; ls -la $o/*.glb
