# Compact BodyR15Data source for v23 (rows expand to the same table as make_r15_data.py). argv[1] = ids json.
import json, sys
IDS = json.load(open(sys.argv[1]))
rows = []
for gs in range(26):
    j = json.load(open(f'sdf/r15v26/gs{gs:02d}.json')); J = j['joints']; i = IDS.get(str(gs), {})
    v = [j['height'], i.get('model', 0), i.get('color', 0), i.get('normal', 0), J['Neck'][2], i.get('rough', 0), J['Waist'][2],
         J['HipP'][0], J['HipP'][2], J['KneeP'][2], J['AnkleP'][2], J['ShoulderP'][0], J['ShoulderP'][2],
         J['ElbowP'][0], J['ElbowP'][2], J['WristP'][0], J['WristP'][2]]
    rows.append('{' + ','.join(str(int(x)) if k in (1, 2, 3, 5) else f'{x:.3f}' for k, x in enumerate(v)) + '}')
src = ('-- v26 bodies (16 Dec 2026, Silver 1:1 rounds + paintover: sdf/build_v26.py -> v26_to_r15.py -> blender_r15v26_bake.py; neutral skin maps, tinted to the player skin by StageBodyClient). Row: height, model, color, normal, neckY, rough, waistY, hipX, hipY, kneeY, ankleY, shX, shY, elX, elY, wrX, wrY\n'
       'local R = {\n' + ',\n'.join(rows) + '\n}\nlocal V = Vector3.new\nlocal D = {}\nfor i, r in R do\n'
       '\tlocal j = { Neck = V(0, r[5], 0), Waist = V(0, r[7], 0) }\n'
       '\tfor _, p in { { "Hip", 8, 9 }, { "Knee", 8, 10 }, { "Ankle", 8, 11 }, { "Shoulder", 12, 13 }, { "Elbow", 14, 15 }, { "Wrist", 16, 17 } } do\n'
       '\t\tlocal y = r[p[3]]; local x = r[p[2]]\n\t\tj["Left" .. p[1]] = V(-x, y, 0); j["Right" .. p[1]] = V(x, y, 0)\n\tend\n'
       '\tD[i - 1] = { height = r[1], model = r[2], color = r[3], normal = r[4], rough = r[6], joints = j }\nend\nreturn D\n')
open('sdf/BodyR15Data_v26_compact.luau', 'w').write(src); print(len(src))
