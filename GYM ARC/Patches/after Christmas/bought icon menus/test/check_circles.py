# Fails when a module that Kit loads while it is loading itself asks for Kit at once (a circle: the whole UI is dead).
# Runs on the IconMenus modules: a require() at the top level, or straight inside Dress.Kit / Dress.Theme, must not lead to Kit.
import re, pathlib, sys
R = pathlib.Path(__file__).resolve().parent.parent / 'modules' / 'IconMenus'
def direct(name):
    out, depth = set(), None
    for line in (R / f'{name}.luau').read_text(encoding='utf-8').split('\n'):
        ind = len(line) - len(line.lstrip('\t'))
        if ind == 0:
            depth = 1 if re.match(r'function Dress\.(Kit|Theme|Loadline)\(', line) else 0
        if ind <= (depth or 0) and '-- (later)' not in line:
            out |= set(re.findall(r'require\(script\.Parent(?:\.Parent)?\.(\w+)\)', line))
    return out
bad = []
def walk(name, path):
    for n in direct(name):
        if n == 'Kit': bad.append(' > '.join(path + [n]))
        elif (R / f'{n}.luau').exists() and n not in path: walk(n, path + [n])
walk('Dress', ['Dress'])
print('CIRCLE FAIL ' + '; '.join(bad) if bad else 'no circles: PASS'); sys.exit(bool(bad))
