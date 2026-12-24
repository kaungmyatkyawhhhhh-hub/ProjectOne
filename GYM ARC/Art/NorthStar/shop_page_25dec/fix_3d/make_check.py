# glues one paste for execute_luau: python make_check.py [install] > paste.luau
import pathlib, sys; sys.stdout.reconfigure(encoding='utf-8', newline='\n')
d=pathlib.Path(__file__).parent;r=lambda n:(d/n).read_text(encoding='utf-8')
print('local PORTRAIT = [=[\n'+r('../../../../Patches/2026-12-25 North Star page/LimitedLive.luau')+']=]\nlocal EDITS = (function()\n'+r('edits.luau')+'end)()\n'+r('install.luau' if 'install' in sys.argv else 'check.luau'))
