#!/bin/bash
# bash run_tests.sh <MachineClient> <MachineService> <folder with LiftMotion~241 and LiftFramingClient~157> <scratch folder>
# LiftSoul is the copy in Art/UIKit/gui_22dec/lift_soul/build (24 Dec)
# (offline copies of the game's source stay out of this public folder)
cd "$(dirname "$0")"; SOUL="${SOUL:-../../Art/UIKit/gui_22dec/lift_soul/build/LiftSoul.luau}"; L="${LUNE:-$HOME/.rokit/tool-storage/lune-org/lune/0.10.4/lune.exe}"
python gen_patch.py "$1" "$2" "$4" "$SOUL" || exit 1
"$L" run test "$1" "$2" "$3" old . "$1" "$SOUL"
"$L" run test "$4/MachineClient.luau" "$4/MachineService.luau" "$3" new . "$1" "$4/LiftSoul.luau"
