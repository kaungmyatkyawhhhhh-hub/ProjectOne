"""make_flame_rule.py: puts the rows of flame_table.lua into src/shared/FlameRule.lua, the rest of that file stays (run it from Games/CityLegends after changing a row)."""
import re
t = open('tools/exhaust/flame_table.lua', encoding='utf-8').read()
out = []
for i, b, c in re.findall(r'^\t(\w+) = \{ (.*?) \},( --.*|)$', t, re.M):
    b = re.sub(r', (how|src) = "\w+"', '', b).replace('shift = nil, ', '')
    out.append('\t%s = { %s },' % (i, b))
p = 'src/shared/FlameRule.lua'; s = open(p, encoding='utf-8').read()
a = s.index('FlameRule.CARS = {\n') + len('FlameRule.CARS = {\n'); z = s.index('\n} :: { [string]: Row }')
new = s[:a] + '\n'.join(out) + s[z:]
print(len(out), 'rows,', 'no change' if new == s else 'changed')
open(p, 'w', encoding='utf-8', newline='\n').write(new)
