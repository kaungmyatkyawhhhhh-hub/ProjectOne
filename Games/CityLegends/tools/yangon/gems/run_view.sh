#!/bin/sh
# waits for the shared PC's heavy lock, renders, frees it
L="D:/ObsidianOne/Claude+Obsidian/Games/CityLegends/build/swarm/heavy.lock"; i=0
until mkdir "$L" 2>/dev/null; do i=$((i+1)); [ $i -gt 200 ] && echo "lock busy" && exit 1; sleep 3; done
trap 'rmdir "$L"' EXIT
"C:/Program Files/Blender Foundation/Blender 3.6/blender.exe" -b --factory-startup --python "D:/ObsidianOne/Claude+Obsidian/Games/CityLegends/tools/yangon/gems/view.py" -- "$@" 2>&1 | grep -E "SHOT|Error|error|Trace|line " 
