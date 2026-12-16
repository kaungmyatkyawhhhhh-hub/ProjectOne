# bash build_tpl_only.sh STAGES... : (17 Dec) re-UV to the classic template + export r15_tpl.glb only (no re-bake: template normals unused)
set -e; cd "$(dirname "$0")"; B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"; PY=/c/Users/kaung/ai3d/venv/Scripts/python; W=$(cygpath -m "$PWD")
for s in "$@"; do $PY reuv.py out/s$s >/dev/null; TPL=1 "$B" -b -P export_glb.py -- "$W/out/s$s" "$W/head.obj" 2>&1 | grep GLB; echo "STAGE $s"; done
