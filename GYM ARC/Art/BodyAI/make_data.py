"""ids.json + out/s*/joints.json -> BodyAIData.luau (ServerStorage.ClaudeTools.BodyAIData)"""
import json
I=json.load(open('ids.json')); ST=['0.2','0.4','0.6','0.8','1.0','1.2','1.4']; rows=[]
for s in ST:
    J=json.load(open(f'out/s{s}/joints.json')); R=J['r15']; r=lambda k:R[k]
    hipx=min(r('RightHip')[0], r('RightKnee')[0]+.1)   # (hands below the crotch can pull the hip centre out)
    v=[J['height'],I[s]['model'],I[s]['normal'],r('Neck')[1],r('Waist')[1],hipx,r('RightHip')[1],r('RightKnee')[0],r('RightKnee')[1],r('RightAnkle')[0],r('RightAnkle')[1],
       r('RightShoulder')[0],r('RightShoulder')[1],r('RightElbow')[0],r('RightElbow')[1],r('RightWrist')[0],r('RightWrist')[1]]
    rows.append('\t["%s"] = {'%s+','.join(str(int(x)) if k in (1,2) else '%.3f'%x for k,x in enumerate(v))+'},')
gsmap=[min(ST,key=lambda x:abs(float(x)-max(1.4*g/25,.2))) for g in range(26)]
src='''-- BodyAIData (16 Dec 2026, v4: flat neck cut, domed joint ends, 1.4 legs +25%%, real backs 0.2-0.6, smooth knees 1.0): GYM ARC body stages made from the
-- owner's ChatGPT bodies -> local Hunyuan3D -> R15 parts (vault GYM ARC/Art/BodyAI, make_data.py). Same table shape as BodyR15Data.
-- Row: height, model, normal, neckY, waistY, hipX, hipY, kneeX, kneeY, ankleX, ankleY, shX, shY, elX, elY, wrX, wrY (right side; left = -x)
local COLOR = %d
local S = {
%s
}
local MAP = { %s } -- GS0..GS25 -> stage
local V = Vector3.new
local D = {}
for i, st in MAP do
	local r = S[st]
	local j = { Neck = V(0, r[4], 0), Waist = V(0, r[5], 0) }
	for _, p in { { "Hip", 6 }, { "Knee", 8 }, { "Ankle", 10 }, { "Shoulder", 12 }, { "Elbow", 14 }, { "Wrist", 16 } } do
		j["Right" .. p[1]] = V(r[p[2]], r[p[2] + 1], 0); j["Left" .. p[1]] = V(-r[p[2]], r[p[2] + 1], 0)
	end
	D[i - 1] = { stage = st, height = r[1], model = r[2], color = COLOR, normal = r[3], joints = j }
end
return D
'''%(I['color'],'\n'.join(rows),', '.join('"%s"'%g for g in gsmap))
open('BodyAIData.luau','w',newline='\n').write(src); print(src)
