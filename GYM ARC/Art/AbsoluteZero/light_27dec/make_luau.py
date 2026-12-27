# looks.py -> AbsoluteZeroLight.luau (one source for the preview and the game)
import importlib,looks
IDS={'fall_ice':127491416628606}
n=lambda v:('%.3f'%v).rstrip('0').rstrip('.') if v!=int(v) else str(int(v))
def lua(v):
    if isinstance(v,bool): return 'true' if v else 'false'
    if isinstance(v,(int,float)): return n(v)
    if isinstance(v,str): return '"%s"'%v
    if isinstance(v,(tuple,list)): return '{ '+', '.join(lua(x) for x in v)+' }'
def row(L):
    o=[]
    for k,v in L.items():
        if k=='tex': v='rbxassetid://%d'%IDS.get(v,v)
        if k in('le','side','lock') and k!='le': continue
        o.append(f'{k} = {lua(v)}')
    return '\t\t{ '+', '.join(o)+' },'
def table():
    out='AZ.Looks = {\n'
    for k,ls in looks.LOOKS.items():
        out+='\t%s = {\n'%k+'\n'.join(row(L) for L in ls)+'\n\t},\n'
    return out+'}\n'
src=open('module.luau',encoding='utf8').read(); assert '--@LOOKS' in src
open('AbsoluteZeroLight.luau','w',encoding='utf8',newline='\n').write(src.replace('--@LOOKS',table()))
print(len(src))
