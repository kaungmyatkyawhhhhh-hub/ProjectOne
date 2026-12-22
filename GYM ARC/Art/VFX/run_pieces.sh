# builds, checks backfaces and makes the SHEET | RENDER pictures; both pieces at the same time
B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"
one(){ "$B" -b --factory-startup -P legendary_back.py -- $1 > $1/log.txt 2>&1; echo "$1 $("$B" -b --factory-startup -P ../NorthStarDragon/check_backfaces.py -- $1/$1_back.glb 2>&1 | grep FLAGGED)"; }
for w in forged gemstone; do one $w & done; wait
grep -h "PART\|TOTAL\|Error\|line " forged/log.txt gemstone/log.txt; python side_by_side.py
