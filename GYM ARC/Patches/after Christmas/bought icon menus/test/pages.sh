# bash pages.sh <work folder>: patch 13 on copies, the page checks, and the pictures (the five new icons come from <work>/newicons until they are uploaded)
K=$1; L=/c/Users/kaung/.rokit/tool-storage/lune-org/lune/0.10.4/lune.exe; I="C:/ObsidianOne/Claude+Obsidian/GYM ARC/Art/UIKit/icons_24dec"
python ../build.py && $L run apply_pages.luau $K/out $K/new $K/pages && rm -rf $K/sP $K/jP $K/lP && mkdir -p $K/sP $K/jP $K/lP
$L run draw.luau $K/out $K/sP ../modules skin "" $K/pages 2>&1 | grep -v "buttons tapped\|^tilt" | sort | uniq -c
cp $K/sP/pages_*.json $K/sP/glow.json $K/jP/; for s in big notch wide small tablet; do case " $2 " in *" all "*) ;; *) rm -f $K/jP/*_$s.json;; esac; done
python look.py $K/jP $K/lP "$I/own" "$I/pack" $K/newicons
