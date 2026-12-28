#!/bin/sh
# sh tools/guns/long28/job.sh <gun> [far]: bake, .glb, pictures, phone photos, compare.jpg (one place in the queue)
b="/c/Program Files/Blender Foundation/Blender 3.6/blender.exe"; d=tools/guns/long28
[ "$2" = photo ] || "$b" -b --factory-startup --python $d/run.py -- "$1" || exit 1
"$b" -b --factory-startup --python $d/photo.py -- "$1" bench close && python $d/compare.py "$1" && "$b" -b --factory-startup --python $d/icon.py -- "$1" && python $d/sheet.py "$1" && "$b" -b --factory-startup --python $d/verify.py -- "$1"
