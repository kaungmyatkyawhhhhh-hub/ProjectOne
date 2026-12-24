# bash limited.sh <work folder>: the page of a limited set: its checks and its pictures. The three item pictures come from <work>/nsart
K=$1; L=/c/Users/kaung/.rokit/tool-storage/lune-org/lune/0.10.4/lune.exe; I="../../../../Art/UIKit/icons_24dec"
rm -rf $K/jN $K/lN; mkdir -p $K/sN $K/jN $K/lN $K/nsart; cp ../../../../Art/NorthStarLeviathan/shop_pictures/ns_xmas_*.png $K/nsart/
timeout 100 $L run draw.luau $K/out $K/sN ../modules skin > $K/dn.txt 2>&1; echo rc $?; grep -v "buttons tapped\|^tilt" $K/dn.txt | sort | uniq -c
cp $K/sN/limited_*.json $K/sN/glow.json $K/jN/ && rm -f $K/jN/*_{notch,wide,tablet}.json && timeout 200 python look.py $K/jN $K/lN "$I/own" "$I/pack" $K/nsart
