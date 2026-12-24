# python check_names.py <folder with the patched scripts> <offline now/ folder>: does every name the patches use exist (declared above) in its script? Luau compiles a wrong name without a word.
import re, sys, glob, os
new, old = sys.argv[1:3]
BUILTIN = set('''and break do else elseif end false for function if in local nil not or repeat return then true until while continue type export self
game workspace script require pcall math string table task os tostring tonumber ipairs pairs next typeof select error warn print Instance UDim2 UDim Vector2 Vector3 Color3 CFrame Enum Rect Font NumberSequence NumberSequenceKeypoint ColorSequence ColorSequenceKeypoint TweenInfo setmetatable number boolean any GuiObject Instance'''.split())
def clean(s):
    s = re.sub(r'--\[\[.*?\]\]', '', s, flags=re.S); s = re.sub(r'"(?:\\.|[^"\\\n])*"', '""', s); return re.sub(r'--[^\n]*', '', s)
bad = 0
for f in sorted(glob.glob(new + '/*.luau')):
    n = os.path.basename(f)[:-5]
    o = [g for g in glob.glob(f'{old}/{n}~*.luau')]
    if n in ('Glow', 'GlowUI') or not o: continue
    best = min(o, key=lambda g: abs(len(open(g, encoding='utf-8').read()) - len(open(f, encoding='utf-8').read())))
    a, b = open(best, encoding='utf-8').read().split('\n'), open(f, encoding='utf-8').read().split('\n')
    have = set(a)
    added = [i for i, l in enumerate(b) if l not in have]
    if not added: print('??', n, 'nothing added'); continue
    for i in added:
        line = clean(b[i])
        above = clean('\n'.join(b[:i + 1]))
        for m in re.finditer(r'(?<![\w.:"])([A-Za-z_]\w*)(?!\w)(?!\s*=[^=][^\n]*(?:,|\}))', line):
            w = m.group(1)
            if w in BUILTIN: continue
            if re.search(r'\blocal [^=\n]*\b' + w + r'\b|\bfor [^\n]*\b' + w + r'\b[^\n]* (?:in|=)|function[^\n(]*\([^)]*\b' + w + r'\b|function ' + w + r'\b', above): continue
            if re.search(r'[{,]\s*' + w + r'\s*=|^\s*' + w + r'\s*=', line): continue
            print('NOT DECLARED', n, i + 1, w, '|', b[i].strip()[:110]); bad += 1
    print('ok ' if not bad else '-- ', n, len(added), 'new lines')
print('PASS' if not bad else f'{bad} to look at')
