# go54.sh <sculpt|base|stage> <stages...> : run the chain from that step on, every step capped. Stops at the first step whose output file is not new.
P=/c/Users/kaung/ai3d/venv/Scripts/python.exe; BL="C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"; C="$P -I r54/cap.py"; s=$1; shift; L=$($P -I -c "import sys; print(','.join('z' if g=='0' else chr(96+int(g)) for g in sys.argv[1:]))" $@)
step() { n=$1; shift; f="$1"; shift; t=$(date +%s); "$@" > r54/_$n.log 2>&1; for q in $f; do [ $(stat -c %Y $q) -ge $t ] || { echo "FAILED at $n: $q is old"; grep -E "rror|line " r54/_$n.log | tail -5; exit 1; }; done; grep -E "Body|open|False" r54/_$n.log; }
F() { for l in ${L//,/ }; do echo -n "r54/$1_$l.$2 "; done; }
[ $s = sculpt ] && { step sculpt r54/dense.npz $C 900 $P -I r54/sculpt54.py; step dec r54/lo.npz $C 700 "$BL" -b --factory-startup -P r54/dec54.py; }
[ $s != stage ] && step base r54/base.npz $C 700 $P -I r54/build54.py base
step build "$(F body npz)" $C 700 $P -I r54/build54.py stage $@
step ao "$(F ao npz)" $C 700 "$BL" -b --factory-startup -P r54/ao54.py -- $L
G=""; for l in ${L//,/ }; do G="$G r54/Body30$l.glb"; done; step finish "$G" $C 700 $P -I r54/finish54.py $L
$P -I r54/hem.py $L > r54/_c1.log 2>&1 & $P -I r54/poke.py $L > r54/_c2.log 2>&1 & $P -I r54/closed.py $L > r54/_c3.log 2>&1 & wait; cat r54/_c1.log r54/_c2.log r54/_c3.log; echo CHAIN OK
