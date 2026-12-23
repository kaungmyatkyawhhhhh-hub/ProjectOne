# board.sh <front/back letter> <s m l letters> <out.jpg> [relief] : the picture next to Silver, offline (pic54 + silver_board)
S="C:/Users/kaung/AppData/Local/Temp/claude/s/752298097774/scratchpad"; N=bd$$; a=${2:0:1}; b=${2:1:1}; c=${2:2:1}
bash r54/pic.sh $N idle "$1:12:1200x900:15:8.2;$1:168:1200x900:15:8.2;$a:20:860x860:15:8.4;$b:20:860x860:15:8.4;$c:20:1000x860:15:8.4" ${4:-0} < /dev/null
/c/Users/kaung/ai3d/venv/Scripts/python.exe -I r54/silver_board.py $S/$N $3
