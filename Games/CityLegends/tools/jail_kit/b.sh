#!/bin/sh
# builds the three files at the same time:  sh tools/jail_kit/b.sh [options for run.py]
B="/c/Program Files/Blender Foundation/Blender 3.6/blender.exe"; L="${TMPDIR:-/tmp}"
for w in shell inside bits; do "$B" -b --factory-startup --python tools/jail_kit/run.py -- $w "$@" > "$L/jail_$w.txt" 2>&1 & done; wait
for w in shell inside bits; do echo "== $w"; grep -E "TOTAL|FLICKER|^   |Error|error|line [0-9]|DONE" "$L/jail_$w.txt" | head -40; done
