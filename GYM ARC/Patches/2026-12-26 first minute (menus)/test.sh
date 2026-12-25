# bash test.sh <folder with GlowUI, Glow, GlowStore copies> <out folder>: the checks, then the pictures
H="$(cd "$(dirname "$0")" && pwd -W 2>/dev/null || pwd)"; T="$H/../after Christmas/bought icon menus/test"; L=/c/Users/kaung/.rokit/tool-storage/lune-org/lune/0.10.4/lune.exe; I="$H/../../Art/UIKit/icons_24dec"
rm -rf "$2"; mkdir -p "$2/j" "$2/p"
sed '/-- More$/,$d' "$T/draw.luau" > "$2/run.luau"; cat "$H/test_tail.luau" >> "$2/run.luau"
"$L" run "$2/run.luau" "$1" "$2/j" "$T/../modules" skin "$H/First.luau" || exit 1
