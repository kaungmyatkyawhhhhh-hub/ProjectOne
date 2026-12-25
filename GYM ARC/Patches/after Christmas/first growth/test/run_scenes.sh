#!/bin/bash
# The first growth on the real client script, one line a scene: bash run_scenes.sh [on|today]   (today = without the patch: growth, arms and doctor must FAIL)
cd "$(dirname "$0")/../../../2026-12-24 skin clothes/test" || exit 1
L="${LUNE:-lune}"
for w in ${WHAT_LIST:-growth table arms doctor}; do
	e=(V19=on REALWAIT=1 "WHAT=$w" "MORE=../../../after Christmas/first growth/test/scene"); [ "${1:-on}" = today ] || e+=(FIRST=on)
	env "${e[@]}" timeout 170 "$L" run test_skin.luau new bodies fix v19 < /dev/null 2>&1 | cut -c1-230 | grep "^PASS\|^FAIL\|^==\|rror\|^      " | sed "s/^/$w  /"
done
