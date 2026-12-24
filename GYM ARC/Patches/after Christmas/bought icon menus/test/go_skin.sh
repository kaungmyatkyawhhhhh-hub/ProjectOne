K=$1; L=/c/Users/kaung/.rokit/tool-storage/lune-org/lune/0.10.4/lune.exe; I="C:/ObsidianOne/Claude+Obsidian/GYM ARC/Art/UIKit/icons_24dec"
$L run draw.luau $K/out $K/s_skin ../modules skin 2>&1 | grep -v "^tilt\|tapped"
python look.py $K/s_skin $K/look_skin "$I/own" "$I/pack"
