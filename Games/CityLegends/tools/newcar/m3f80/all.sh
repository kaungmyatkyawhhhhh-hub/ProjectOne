#!/bin/sh
# sh all.sh <shots> <samples> <width> : everything after build.py, as one job of the 3D queue (sh tools/swarm/slot.sh sh tools/newcar/m3f80/all.sh ...)
cd "$(dirname "$0")/../../.."; B="/c/Program Files/Blender Foundation/Blender 3.6/blender.exe"; G="$(pwd -W 2>/dev/null || pwd)"; O=build/new4/bnw_m3_f80
# before this: keep.py, build.py, closing.py
python tools/newcar/m3f80/pack.py | tail -c 120
"$B" -b --factory-startup -P "$G/tools/newcar/m3f80/to_blend.py" 2>&1 | grep -E "DONE|Error|error|line" 
[ -n "$DOORS" ] && "$B" -b --factory-startup -P "$G/tools/newcar/m3f80/doors_out.py" -- $DOORS 2>&1 | grep -E "SWING|DOORS|Error|line"
[ -n "$1" ] && "$B" -b --factory-startup -P "$G/tools/newcar/m3f80/shots.py" -- "$G/$O/c_" "$2" "$3" "$1" 2>&1 | grep -E "WHEEL|Saved|Error|line"
if [ -n "$FINAL" ]; then
"$B" -b --factory-startup --python "$G/tools/pack_cars.py" -- "$G/imports/new_cars/bnw_m3_f80.fbx" "bnw_m3_f80=$G/imports/new_cars/bnw_m3_f80.blend" 2>&1 | grep -E "parts|Error"
"$B" -b --factory-startup --python "$G/tools/cabins/dump_car.py" -- "$G/imports/new_cars/bnw_m3_f80_doors.fbx" "$G/$O/gate/bnw_m3_f80.glb" "$G/$O/car.npz" 2>&1 | grep -E "^ok|Error"
fi
echo FINISHED
