# Compact BodyR15Data source for v22 (rows expand to the same table as make_r15_data.py). argv[1] = ids json.
import json, sys
IDS = json.load(open(sys.argv[1]))
rows = []
for gs in range(26):
    j = json.load(open(f'sdf/r15v22/gs{gs:02d}.json')); J = j['joints']; i = IDS.get(str(gs), {})
    v = [j['height'], i.get('model', 0), i.get('color', 0), i.get('normal', 0), J['Neck'][2], J['Waist'][2],
         J['HipP'][0], J['HipP'][2], J['KneeP'][2], J['AnkleP'][2], J['ShoulderP'][0], J['ShoulderP'][2],
         J['ElbowP'][0], J['ElbowP'][2], J['WristP'][0], J['WristP'][2]]
    rows.append('{' + ','.join(str(int(x)) if k in (1, 2, 3) else f'{x:.3f}' for k, x in enumerate(v)) + '}')
src = ('-- v22 bodies (16 Dec 2026, sdf/build_v22.py -> v22_to_r15.py -> blender_r15v22_bake.py). Row: height, model, color, normal, neckY, waistY, hipX, hipY, kneeY, ankleY, shX, shY, elX, elY, wrX, wrY\n'
       'local R = {\n' + ',\n'.join(rows) + '\n}\nlocal V = Vector3.new\nlocal D = {}\nfor i, r in R do\n'
       '\tlocal j = { Neck = V(0, r[5], 0), Waist = V(0, r[6], 0) }\n'
       '\tfor _, p in { { "Hip", 7, 8 }, { "Knee", 7, 9 }, { "Ankle", 7, 10 }, { "Shoulder", 11, 12 }, { "Elbow", 13, 14 }, { "Wrist", 15, 16 } } do\n'
       '\t\tlocal y = r[p[3]]; local x = r[p[2]]\n\t\tj["Left" .. p[1]] = V(-x, y, 0); j["Right" .. p[1]] = V(x, y, 0)\n\tend\n'
       '\tD[i - 1] = { height = r[1], model = r[2], color = r[3], normal = r[4], joints = j }\nend\nreturn D\n')
open('sdf/BodyR15Data_v22_compact.luau', 'w').write(src); print(len(src))
