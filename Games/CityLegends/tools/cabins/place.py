"""Fills the table CARS in CabinPlace27.luau from imports/sync/cabins27/*.json and ids.json.  python place.py
ids.json: {"white": <all-white picture>, "<car id>": {"model": n, "c": n, "r": n, "m": n}} (0 or missing = not uploaded yet). Prints each car's OWN_NEEDLES lines too."""
import json, os, glob, re
HERE = os.path.dirname(os.path.abspath(__file__)); SYNC = os.path.abspath(HERE+'/../../imports/sync/cabins27'); F = HERE+'/CabinPlace27.luau'
vec = lambda q: 'v(%s)' % ', '.join('%.5f' % x for x in q)
def run():
    ids = json.load(open(HERE+'/ids.json')) if os.path.exists(HERE+'/ids.json') else {}; o = ['local CARS = {']
    import moves; turn = moves.hinges()  # {car: {'hinge': {file: [what, place]}}}: which pieces move, and where their hinge is
    for p in sorted(glob.glob(SYNC+'/*.json')+glob.glob(SYNC+'/../cabins33/*.json')):  # (cabins33: new surfaces on a car's own inside, surfaces/resurface.py)
        j = json.load(open(p)); i = ids.get(j['id'], {})
        if not i.get('model'): continue  # not uploaded yet
        mirror = j.get('mirror') or next((q['centre'] for q in j['parts'] if q['kind'] == 'Mirror_In'), [0, 0, 0])
        o += ['\t%s = {' % j['id'], '\t\tmodel = %d,' % i.get('model', 0), '\t\tpic = { c = %d, r = %d, m = %d%s },' % (*(i.get(x, 0) for x in 'crm'), (', n = %d' % i['n'] if i.get('n') else '')+(' }, seat = { c = %d, r = %d, m = %d, n = %d' % tuple(i[x] for x in ('sc', 'sr', 'sm', 'sn')) if i.get('sc') else '')), *(['\t\ttwo = true,'] if j.get('two') else []), '\t\told = { %s },' % ', '.join('"%s"' % x for x in j['old']), '\t\tcover = { %s },' % ', '.join('%s = true' % x for x in j['cover']), '\t\tmirror = %s,' % vec(j['mirror'] or mirror), '\t\tref = { -- parts that stay: name, middle from the root, size']
        o += ['\t\t\t{ "%s", %s, %s },' % (n, vec(c), vec(s)) for n, c, s in j['ref']]; o += ['\t\t},', '\t\tparts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge']; hinge = turn.get(j['id'], {}).get('hinge', {})
        o += ['\t\t\t{ "%s", "%s", "%s", %s, %s, { %d, %d, %d }, "%s", "%s"%s },' % (q['file'], q['name'], q['place'], vec(q['centre']), vec(q['size']), *q['color'], q['variant'], q['kind'], ', "%s", %s' % (hinge[q['file']][0], vec(hinge[q['file']][1])) if q['file'] in hinge else '') for q in j['parts']]; o += ['\t\t},', '\t},']
    s = open(F, encoding='utf8').read(); a, b = s.index('local CARS = {'), s.index('-- END CARS'); s = s[:a]+'\n'.join(o+['}'])+'\n'+s[b:]; s = re.sub(r'local WHITE = "rbxassetid://\d+"', 'local WHITE = "rbxassetid://%d"' % ids.get('white', 0), s); t = F+'.%d.tmp' % os.getpid(); open(t, 'w', encoding='utf8', newline='\n').write(s); os.replace(t, F); print('CabinPlace27.luau filled')
if __name__ == '__main__': run()
