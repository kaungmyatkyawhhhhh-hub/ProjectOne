M=$1; grep -q "put(25, .524, .392, .286, .272, .236" $M/blocks.py || { echo "merge is not complete"; exit 1; }; P=/c/Users/kaung/ai3d/venv/Scripts/python.exe; S=C:/Users/kaung/AppData/Local/Temp/claude/s/752298097774/scratchpad
bash r54/trial.sh $M $M/t1.jpg < /dev/null
for f in blocks chart curve sculpt54 micro54 skin54 soft cuff; do cp $M/$f.py r54/$f.py; done; cp $M/dense.npz $M/blocks.json r54/; touch r54/dense.npz
NOSC=1 ST="25 16 8" bash r54/tight.sh < /dev/null | grep -v "^wrist"
$P -I r54/wristmap.py y,p,h | grep -v " 0%"; $P -I sw_shorts/kneepoke.py $M 2>&1 | grep -v "outside 0"
bash r54/board.sh y hpy $S/$2.jpg 0; date +%T
