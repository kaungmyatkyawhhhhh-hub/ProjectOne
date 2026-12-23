# micro.sh <letter> [size] : bake the fine layer of the bare arms and lower legs ONLY (owner's account was warned: no picture of chest, belly, back, hips or thighs is ever made). Two jobs side by side, then join the mesh files
P=/c/Users/kaung/ai3d/venv/Scripts/python.exe; C="$P -I r54/cap.py 900 $P -I r54/micro54.py $1 ${2:-512}"
$C UpperArm LowerArm > r54/_m2.log 2>&1 & $C LowerLeg > r54/_m3.log 2>&1 & wait; grep -h -E "charts|rror" r54/_m2.log r54/_m3.log
$P -I -c "
import numpy as np; o={}
for f in ('UpperArm','LowerLeg'): o.update(dict(np.load(f'r54/bare_$1_{f}.npz')))
np.savez('r54/bare_$1.npz',**o)"
