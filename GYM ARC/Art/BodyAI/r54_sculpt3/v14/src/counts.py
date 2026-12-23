# triangle targets for try i: parts named in argv[2] step away from their base count, the others keep what they had
import sys, json, os; H = os.path.dirname(os.path.abspath(__file__)); f = f'{H}/counts.json'; B = dict(UpperTorso=1820, UpperArm=1060, LowerArm=750, UpperLeg=700, LowerLeg=640); i = int(sys.argv[1]); o = sys.argv[2].split(',') if len(sys.argv) > 2 and sys.argv[2] else []
C = json.load(open(f)) if i and os.path.exists(f) else dict(B)
for n in o: C[n] = B[n] + (0, -14, 14, -30, 26, -46)[i]
json.dump(C, open(f, 'w')); print(json.dumps(C, separators=(',', ':')))
