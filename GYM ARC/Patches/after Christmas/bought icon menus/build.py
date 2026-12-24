# python build.py: parts + head + tail -> patches/*.luau, and every module -> patches/0_modules.luau (one paste each)
import glob, os
os.chdir(os.path.dirname(os.path.abspath(__file__)))
rd = lambda p: open(p, encoding='utf-8').read()
def wr(p, s): open(p, 'w', encoding='utf-8', newline='\n').write(s)
def long(s):
    n = 1
    while ']' + '=' * n + ']' in s: n += 1
    return '[' + '=' * n + '[\n' + s + ']' + '=' * n + ']'
head, tail = rd('parts/_head.luau'), rd('parts/_tail.luau')
for f in sorted(glob.glob('parts/[0-9]*_*.luau')): wr('patches/' + os.path.basename(f), head + rd(f) + tail)
mods = [('S.Config', 'IconArt', 'modules/IconArt.luau'), ('S.UI', 'IconMenus', 'modules/IconMenus.luau')]
mods += [('S.UI.IconMenus', os.path.basename(f)[:-5], f.replace('\\', '/')) for f in sorted(glob.glob('modules/IconMenus/*.luau'))]
out = head.replace('-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.',
    '-- The new modules and the seven switches, all OFF. Run in Studio (Edit) through MCP execute_luau, first of all. Safe to run again: it writes the modules anew (the switches only once).')
out += 'local MODULES = {\n' + ''.join('\t{ function() return %s end, "%s", %s },\n' % (a, b, long(rd(c))) for a, b, c in mods) + '}\n' + rd('parts/_switches.luau')
wr('patches/0_modules.luau', out)
print('built', len(glob.glob('patches/*.luau')), 'files,', len(mods), 'modules')
