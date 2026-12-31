# sh ot30_shot.sh <place> <short glb folder> <round> <view,view..> [night]   (one Blender through the queue; needs about 0.6 GB)
D="D:/ObsidianOne/Claude+Obsidian/Games/CityLegends"; cd "$D"
QUICK=1 sh tools/swarm/slot.sh "C:/Program Files/Blender Foundation/Blender 3.6/blender.exe" -b -P tools/yangon/city/ot30_render.py -- "$D/build/famous30/$1" "$D/imports/sync/landmarks/$2/new.glb" $3 $4 $5 2>&1 | grep -iE "error|Traceback|line [0-9]|Saved"
