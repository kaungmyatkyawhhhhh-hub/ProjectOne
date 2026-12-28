#!/bin/sh
# sh all.sh <shots> <samples> <width> : everything after build.py, as one job of the 3D queue (sh tools/swarm/slot.sh sh tools/newcar/g63/all.sh ...)
cd "$(dirname "$0")/../../.."; B="/c/Program Files/Blender Foundation/Blender 3.6/blender.exe"; G="$(pwd -W 2>/dev/null || pwd)"; O=build/new4/bentz_g63
python tools/newcar/g63/pack.py | tail -c 120
[ -f imports/new_cars/bentz_g63_cabin.blend ] || "$B" -b --factory-startup "$G/$O/body.blend" -P "$G/tools/newcar/g63/cabin_out.py" 2>&1 | grep -E "CABIN|rror"
"$B" -b --factory-startup -P "$G/tools/newcar/g63/to_blend.py" 2>&1 | grep -E "DONE|Error|error|line" 
[ -n "$DOORS" ] && "$B" -b --factory-startup -P "$G/tools/newcar/g63/doors_out.py" -- $DOORS 2>&1 | grep -E "SWING|DOORS|Error|line"
[ -n "$1" ] && "$B" -b --factory-startup -P "$G/tools/newcar/g63/shots.py" -- "$G/$O/c_" "$2" "$3" "$1" 2>&1 | grep -E "WHEEL|Saved|Error|line"
if [ -n "$FINAL" ]; then
"$B" -b --factory-startup --python "$G/tools/pack_cars.py" -- "$G/imports/new_cars/bentz_g63.fbx" "bentz_g63=$G/imports/new_cars/bentz_g63.blend" 2>&1 | grep -E "parts|Error"
"$B" -b --factory-startup --python "$G/tools/cabins/dump_car.py" -- "$G/imports/new_cars/bentz_g63_doors.fbx" "$G/$O/gate/bentz_g63.glb" "$G/$O/car.npz" 2>&1 | grep -E "^ok|Error"
fi
echo FINISHED
