# bash road.sh <work folder>: the one road (IconRoad): its checks and its pictures
K=$1; L=/c/Users/kaung/.rokit/tool-storage/lune-org/lune/0.10.4/lune.exe; I="../../../../Art/UIKit/icons_24dec"
rm -rf $K/jR $K/lR; mkdir -p $K/sN $K/jR $K/lR $K/nsart
timeout 100 $L run draw.luau $K/out $K/sN ../modules skin > $K/dr.txt 2>&1; echo rc $?; grep -v "buttons tapped\|^tilt" $K/dr.txt | sort | uniq -c
cp $K/sN/road_*.json $K/sN/glow.json $K/jR/ && rm -f $K/jR/*_{notch,wide,tablet}.json && timeout 200 python look.py $K/jR $K/lR "$I/own" "$I/pack" $K/nsart
