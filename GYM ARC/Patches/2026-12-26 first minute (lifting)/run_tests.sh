#!/bin/bash
# bash run_tests.sh <MachineClient> <MachineService> <folder with LiftMotion~241 and LiftFramingClient~157> <scratch folder>
# (offline copies of the game's source stay out of this public folder)
cd "$(dirname "$0")"; L="${LUNE:-$HOME/.rokit/tool-storage/lune-org/lune/0.10.4/lune.exe}"
python gen_patch.py "$1" "$2" "$4" || exit 1
"$L" run test "$1" "$2" "$3" old .
"$L" run test "$4/MachineClient.luau" "$4/MachineService.luau" "$3" new . "$1"
