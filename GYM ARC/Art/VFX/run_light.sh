B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"
for w in ${1:-forged gemstone}; do for n in corona_a corona_b fall pool; do "$B" -b --factory-startup -P light3d.py -- $w $n > $w/light_$n.txt 2>&1 & done; wait; grep -h "DONE\|Error\|line \|glare\|cpu" $w/light_*.txt; done
