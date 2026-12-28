"""imports/sync/new5/<id>.json -> a Luau table for tools/newcar/CarBuild.luau (build/CarBuildData.luau)"""
import glob, json, os
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
def lua(v):
    if isinstance(v, dict): return '{' + ','.join(f'[{json.dumps(k)}]={lua(x)}' for k, x in v.items() if x is not None) + '}'
    if isinstance(v, list): return '{' + ','.join(map(lua, v)) + '}'
    return json.dumps(v)
D = {(j := json.load(open(f)))['id']: j for f in sorted(glob.glob(R + '/imports/sync/new5/*.json'))}
open(R + '/build/CarBuildData.luau', 'w').write('return ' + lua(D)); print(len(D), 'cars')
