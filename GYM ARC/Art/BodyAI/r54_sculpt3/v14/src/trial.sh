# trial.sh <folder> <out.jpg> [views] : sculpt a merged folder and draw the dense body (no triangle work), through the queue
P=/c/Users/kaung/ai3d/venv/Scripts/python.exe; $P -I $1/blocks.py > $1/_b.log 2>&1 || tail -3 $1/_b.log
bash slot.sh $P -I r54/cap.py 1000 $P -I $1/sculpt54.py > $1/_sculpt.log 2>&1; grep -E "rror|Trace|peak" $1/_sculpt.log | tail -3
bash slot.sh $P -I r54/cap.py 700 $P -I r54/soft.py $1 dense idle "${3:-0;180;35;90}" $2 4 620 2>&1 | grep -E "rror|peak" | tail -3
