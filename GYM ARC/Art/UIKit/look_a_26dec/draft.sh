B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"; cd "$(dirname "$0")"
"$B" -b --factory-startup -P render.py -- $PWD/${O:-ic} "$@" 2>&1 | grep -E "FAILED"
