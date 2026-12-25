#!/bin/bash
# Every offline scene of the new bodies, one line each. In this folder: bash run_all.sh [folder for the full outputs]
# A scene without its last line ("== bodies fix: ...") is a FAIL here: the script stopped half-way. A script error is a FAIL too (test_skin.luau, W.onError), and so is a Doctor that stopped.
# The scenes don't touch each other and mostly wait: JOBS=6 runs six at a time (default 4). FIRST=on or off in front: with the first growth's patch in.
# FAIL lines under a scene that says ALL PASS are the Doctor's: about bodies that are wrong on purpose, or SPIKE and FEET, which the stand-in's loose parts can't pass (they run in Play).
cd "$(dirname "$0")/../../2026-12-24 skin clothes/test" || exit 1
L="${LUNE:-lune}"; OUT="${1:-$(mktemp -d)}"; mkdir -p "$OUT"; n=0
one() { while [ "$(jobs -rp | wc -l)" -ge "${JOBS:-4}" ]; do wait -n; done; n=$((n + 1)); scene "$@" > "$OUT/line_$(printf %03d $n).out" 2>&1 & }
scene() { # name of the scene (- = the base scene v19), WHAT
	local f="$OUT/${1/-/base}_${2:-all}.txt"; local e=(V19=on REALWAIT=1)
	[ "$1" = "-" ] || e+=("MORE=$1"); [ -z "$2" ] || e+=("WHAT=$2"); [ "$1" = "snap" ] && e+=("OUT=$OUT/snap.json")
	env "${e[@]}" timeout "${LIMIT:-170}" "$L" run test_skin.luau new bodies fix v19 < /dev/null > "$f" 2>&1
	local last; last=$(grep "^== bodies fix" "$f" | tail -1); last=${last#== bodies fix: }
	grep -q "the check itself errored" "$f" && last="the Doctor stopped half-way: $(grep -m1 -o "the check itself errored.*" "$f" | cut -c27-140)"
	printf '%-10s %-7s %3s pass  %s\n' "$1" "$2" "$(grep -c '^PASS' "$f")" "${last:-NO LAST LINE, stopped half-way: $(grep -m1 -E 'attempt|error|invalid|not ' "$f" | cut -c1-140)}"
	grep -m4 "^FAIL" "$f" | cut -c1-200 | sed 's/^/           /'
}
for m in - uneven pieces settled asks offswell dyes cloth doctor restarm snap joints; do one $m; done
for w in race half late; do # (broken: a stage missing in the new set, can't happen in the saved place)
	 one race $w; done
for w in one quick slow next grow skin swell; do one switch $w; done
for w in back flips offgs wrong; do one race2 $w; done # (gslate, gone: made-up cases, the folder comes piece by piece or is destroyed)
for w in base clones respawn shirts slow tint; do one limbs $w; done
for w in hover mem first flip others creep; do one half $w; done
for w in joints wrong right cache; do one doctor2 $w; done
for w in rest limb half npc cache; do one doc4 $w; done
for w in math life place write; do one rest4 $w; done
for w in run break others; do one rest5 $w; done
for w in mark k nan; do one rest6 $w; done
wait; cat "$OUT"/line_*.out; bad=$(cat "$OUT"/line_*.out | grep " pass  " | grep -vc "ALL PASS$")
echo "== $n scenes, $bad scenes with a FAIL (full outputs: $OUT)"; [ $bad = 0 ]
