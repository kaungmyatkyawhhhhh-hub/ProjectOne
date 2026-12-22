B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"
for k in Inferno Frostbite BlackMarble; do python paint.py $k ${1:-1024} & done; wait
"$B" -b --factory-startup -P scene.py -- line.png line; "$B" -b --factory-startup -P scene.py -- back.png back
for k in Inferno Frostbite BlackMarble; do "$B" -b --factory-startup -P scene.py -- close_$k.png close:$k; done; echo ALLDONE
