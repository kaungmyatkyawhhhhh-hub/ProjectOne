#!/bin/sh
# builds the files at the same time (KITS=jobs: only that one):  sh tools/jail_kit/b.sh [options for run.py]
B="/c/Program Files/Blender Foundation/Blender 3.6/blender.exe"; L="${TMPDIR:-/tmp}"
for w in ${KITS:-shell inside bits jobs}; do "$B" -b --factory-startup --python tools/jail_kit/run.py -- $w "$@" > "$L/jail_$w.txt" 2>&1 & done; wait
for w in ${KITS:-shell inside bits jobs}; do echo "== $w"; grep -E "TOTAL|FLICKER|^   |Error|error|line [0-9]|DONE" "$L/jail_$w.txt" | head -40; done
