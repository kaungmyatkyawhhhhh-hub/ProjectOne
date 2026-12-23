-- lune run check.luau : today's cameras must FAIL, the new ones must PASS (every height, three screens, whole rep)
local fs, luau, rbx = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox")
local Vector3 = rbx.Vector3
-- lune 0.10.4's CFrame.lookAt looks AWAY from the target in some directions: our own, tested below
local CFrame = { new = rbx.CFrame.new, Angles = rbx.CFrame.Angles, lookAt = function(eye, at, up)
	local back = (eye - at).Unit
	local right = (up or Vector3.new(0, 1, 0)):Cross(back).Unit
	return rbx.CFrame.fromMatrix(eye, right, back:Cross(right), back)
end }
for _, eye in { Vector3.new(0, 6, 10), Vector3.new(3, 1, -7), Vector3.new(-5, 9, 2) } do
	local at = Vector3.new(1, 4, 0)
	local cf = CFrame.lookAt(eye, at)
	local p = cf:PointToObjectSpace(at)
	assert(cf.LookVector:Dot((at - eye).Unit) > 0.999 and p.Z < 0 and math.abs(p.X) < 1e-3 and math.abs(p.Y) < 1e-3 and cf.UpVector.Y > 0, "lookAt")
end
local V = luau.load(luau.compile(fs.readFile("LiftView.luau")), { debugName = "LiftView", environment = { CFrame = CFrame, Vector3 = Vector3 } })()
local v3, rad = Vector3.new, math.rad
local up180 = CFrame.Angles(0, math.pi, 0)
local ROOT = { -- Config.Poses body frames on a machine at 0
	BenchPress = CFrame.lookAt(v3(0, 2.35, -0.9), v3(0, 3.35, -0.9), v3(0, 0, -1)),
	InclinePress = CFrame.new(0, 3.2, -0.6) * CFrame.Angles(rad(30), 0, 0) * CFrame.lookAt(v3(), v3(0, 1, 0), v3(0, 0, -1)),
	LegPress = CFrame.lookAt(v3(0, 2, -0.6), v3(0, 2.766, 0.043), v3(0, 0.643, -0.766)),
	Crunch = CFrame.lookAt(v3(0, 2.35, -0.6), v3(0, 3.35, -0.6), v3(0, 0, -1)),
	LegCurl = CFrame.lookAt(v3(0, 2.3, 0), v3(0, 1.3, 0), v3(0, 0, 1)),
	HipThrust = CFrame.lookAt(v3(0, 1.5, 0.6), v3(0, 2.5, 0.6), v3(0, 0, 1)),
	PushUp = CFrame.new(0, 2.2, 0) * up180, PlanchePushUp = CFrame.new(0, 4.6, 0) * up180,
}
local function hipsOf(pose, cf, s) -- hip points through the rep
	local list = {}
	if pose == "PushUp" or pose == "PlanchePushUp" then
		local ahead = if pose == "PlanchePushUp" then 0.65 * 1.5 else 0 -- MachineClient moves a planche forward 0.55-0.65 of the arm (1.5 assumed)
		for _, d in { 0, 1 } do table.insert(list, cf:PointToWorldSpace(v3(0, (0.45 - d * 0.7) * s, (1.55 - ahead) * s))) end
	else
		for _, sag in (if pose == "HipThrust" then { 0, 20, 40 } else { 0 }) do
			for _, k in { 0.8, 1.15 } do
				table.insert(list, cf:PointToWorldSpace(v3(0, (0.4 - math.cos(rad(sag)) * (k + 0.4)) * s, math.sin(rad(sag)) * (k + 0.4) * s)))
			end
		end
	end
	return list
end
local bad = 0
local function test(label, pose, want, camFor)
	local fails, total, sample, least = 0, 0, nil, 9
	for _, s in { 0.8, 1, 1.2, 1.4 } do
		for _, asp in { 16 / 9, 19.5 / 9, 4 / 3 } do
			for _, cam in camFor(s) do
				for _, hips in hipsOf(pose, ROOT[pose], s) do
					local j = V.Judge(cam, 70, asp, ROOT[pose], pose, hips)
					total += 1
					least = math.min(least, math.max(math.abs(j.x), math.abs(j.y)))
					if not j.ok then fails += 1 sample = sample or j.why end
				end
			end
		end
	end
	local good = if want == "PASS" then fails == 0 else fails == total
	if not good then bad += 1 end
	print(string.format("%-4s %-14s %-9s %3d of %3d views break the rule, hips at least %.2f out  %s", if good then "ok" else "BAD", pose, label, fails, total, least, sample or ""))
end
for pose in V.Lying do
	local cf = ROOT[pose]
	test("today", pose, "FAIL", function(s) -- bench: 25 deg off the feet, 39 up; the rest: walking up from the feet end, free camera
		local focus, feet = V.Focus(cf, 2 * s), V.BadSide(cf, pose)
		local a, e, d = rad(if pose == "BenchPress" then 25 else 20), rad(if pose == "BenchPress" then 39 else 18), if pose == "BenchPress" then 10.3 else 12.5 * s
		local dir = CFrame.Angles(0, a, 0):VectorToWorldSpace(feet) * math.cos(e) + v3(0, math.sin(e), 0)
		return { CFrame.lookAt(focus + dir * d, focus) }
	end)
	test("new", pose, "PASS", function(s)
		local list = {}
		for _, side in { 1, -1 } do for _, view in V.Views(cf, 2 * s, pose, s, v3(side, 0, 0)) do table.insert(list, CFrame.lookAt(view.eye, view.focus)) end end
		return list
	end)
end
local cf = CFrame.new(0, 3, 0) * up180
print("squat from behind:", V.Judge(CFrame.lookAt(v3(0, 6, -10), v3(0, 4, 0)), 70, 16 / 9, cf, "Squat", v3(0, 2, 0)).why, "| from the front ok:", V.Judge(CFrame.lookAt(v3(0, 6, 10), v3(0, 4, 0)), 70, 16 / 9, cf, "Squat", v3(0, 2, 0)).ok, "| curl:", V.Judge(CFrame.new(), 70, 1, cf, "BicepCurl", v3()).why)
print(if bad == 0 then "ALL OK" else bad .. " BAD")
