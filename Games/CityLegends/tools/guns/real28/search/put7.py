import re,json
from recipe import E
from build import names
O=json.load(open('built7.json'));C='D:/ObsidianOne/Claude+Obsidian/Games/CityLegends/'
n=lambda v:('%.3f'%v).rstrip('0').rstrip('.')
def row(k):
    e=E[k];r=['\t-- '+e['why']]
    f=['on = true','level = "%s"'%e.get('level','Feedback')]+['%s = %s'%(x,n(e[x])) for x in('max','gap','ear','near') if x in e]+['roles = { %s }'%', '.join('"%s"'%l['role'] for l in e['layers'])]
    r.append('\t%s = { %s, layers = {'%(k,', '.join(f)))
    for l,ts in zip(e['layers'],O[k]):
        r.append('\t\t{ -- '+l['name'])
        for t in ts:
            assert t['vol']<=10
            r.append('\t\t\t{ id = %s, volume = %s, speed = %s, from = %s, to = %s }, -- %s'%(t['id'],n(t['vol']),n(t['speed']),n(t['frm']),n(t['to']),' '.join(names[t['id']].split())))
        r.append('\t\t},')
    return '\n'.join(r+['\t} },'])
for p in ('src/shared/SoundBank.lua','tools/guns/real28/sound_rows.lua'):
    b=open(C+p,'rb').read();crlf=b'\r\n' in b;s=b.decode('utf-8').replace('\r\n','\n')
    for k in O:
        m=re.findall(r'(?:\t--[^\n]*\n)\t%s = \{.*?\n\t\} \},(?=\n)'%k,s,re.S);assert len(m)==1,(p,k,len(m))
        s=s.replace(m[0],row(k))
    if p.startswith('src'):
        o='\t\ttune = true: keeps the pitch';assert s.count(o)==1
        s=s.replace(o,'\t\troles = what each layer is (a gun, the owner\'s 7 layers: snap, body, thump for the shot; impact, texture, spray, signature for the hit);\n\t\t\tonly tools/sound/test_layers.py reads it,\n'+o)
    open(C+p,'wb').write((s.replace('\n','\r\n') if crlf else s).encode('utf-8'))
