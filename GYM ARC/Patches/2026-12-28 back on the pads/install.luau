-- Back on the pads (28 Dec 2026, body-limbs): Studio, Edit mode, execute_luau. UNDO = true puts everything back.
-- Changes text in three scripts and nothing else. Every place must be found exactly once in all three, or nothing is written.
local UNDO = false
local EDITS = {
	{ game:GetService("ReplicatedStorage").Shared.Config.Poses, {
		{ [==[
local Poses = {
]==],
[==[
-- pad, padAt = the cushion the body rests on, in the machine's space: the way off it, and how far along that way its surface is
-- (MachineClient bars.padRise lifts a big body by its own depth; padMost, padTilt = how it does, see there).

local Poses = {
]==] },
		{ [==[
		exit = Vector3.new(3, 0, 0.5),
		follow = "Hands",
	},
	InclinePress]==],
[==[
		exit = Vector3.new(3, 0, 0.5),
		follow = "Hands", pad = Vector3.yAxis, padAt = 1.795, padMost = 0.75, padTilt = 0.3,
	},
	InclinePress]==] },
		{ [==[
		exit = Vector3.new(3, 0, 0.5),
		follow = "Hands",
	},
	Squat]==],
[==[
		exit = Vector3.new(3, 0, 0.5),
		follow = "Hands", pad = Vector3.new(0, 0.866, 0.500), padAt = 1.977, padMost = 0.75, padTilt = 0.45,
	},
	Squat]==] },
		{ [==[
		exit = Vector3.new(2.8, 0, -0.6),
		follow = "Rail",
]==],
[==[
		exit = Vector3.new(2.8, 0, -0.6),
		follow = "Rail", pad = Vector3.new(0, 0.766, 0.643), padAt = 0.645, padMost = 0.85, padTilt = 0.2,
]==] },
		{ [==[
	HackSquat = { kind = "Stand",]==],
[==[
	HackSquat = { kind = "Stand", pad = Vector3.new(0, 0.208, 0.978), padAt = -0.068, padMost = 0.7,]==] },
		{ [==[
		follow = "Chest", contract = true,
]==],
[==[
		follow = "Chest", contract = true, pad = Vector3.yAxis, padAt = 1.8,
]==] },
		{ [==[
		exit = Vector3.new(3, 0, 0), follow = "None", contract = true,
	},
	HipThrust = { kind = "Thrust", padTop = 0.955,]==],
[==[
		exit = Vector3.new(3, 0, 0), follow = "None", contract = true, pad = Vector3.yAxis, padAt = 1.775,
	},
	HipThrust = { kind = "Thrust", pad = Vector3.yAxis, padAt = 0.955, padMost = 0.5, padTilt = 0.25, padTop = 0.955,]==] },
		{ [==[
	ReverseFly = { kind = "Sit",]==],
[==[
	ReverseFly = { kind = "Sit", pad = Vector3.yAxis, padAt = 2.01,]==] },
	} },
	{ game:GetService("ReplicatedStorage").Shared.LiftView, {
		{ [==[
function LiftView.Views(rootCF, rootHeight, pose, scale, camDir)
]==],
[==[
function LiftView.Views(rootCF, rootHeight, pose, scale, camDir, rise)
]==] },
		{ [==[
	local offset = if TIPPED[pose] then Vector3.new(0, 0, -spec.shift * scale) else Vector3.new(0, spec.shift * scale, 0)
]==],
[==[
	local offset = (if TIPPED[pose] then Vector3.new(0, 0, -spec.shift * scale) else Vector3.new(0, spec.shift * scale, 0)) + (rise or Vector3.zero)
]==] },
		{ [==[
function LiftView.Enter(model, pose, character, again)
]==],
[==[
-- rise (28 Dec) = how far a big back lies off the pad (root space): the look point goes with it
function LiftView.Enter(model, pose, character, again, rise)
]==] },
		{ [==[
if scaleValue then scaleValue.Value else 1, toCam)
]==],
[==[
if scaleValue then scaleValue.Value else 1, toCam, rise)
]==] },
	} },
	{ game:GetService("StarterPlayer").StarterPlayerScripts.MachineClient, {
		{ [==[
local function setJoint(character, key, cframe)
]==],
[==[
local function setJoint(character, key, cframe)
	if key == "Root" and bars.rise then cframe = bars.rise * cframe end -- (bars.padRise)
]==] },
		{ [==[
function bars.near(position: Vector3, distance: number): boolean
]==],
[==[
-- (28 Dec, body-limbs) big backs sank through the pads (1.0 at size 25): the server lays the plain body on the machine, the worn one is
-- deeper. This is how it comes off the pad here, as a Root joint move (nil = it doesn't reach the pad); hands, feet and bar are placed from
-- there. Config.Poses: pad, padAt = the cushion; padTilt = radians the trunk tips per stud lifted, so the hips stay low (feet on the floor, hands
-- on the grips); padMost = the most it lifts, the rest presses into the cushion. 0.47, not half: so does a light one. frame = the torso, when it isn't at rest.
function bars.padRise(character, model, pose, frame: CFrame?): (CFrame?, number?)
	if not (character and pose and pose.pad) then return nil end
	local lowerRest, upperRest, root = bars.restFrames(character)
	local part, at = bars.rig.Part(character, "UpperTorso"), frame or upperRest
	if pose.kind == "Sit" then -- (on the thighs, level from the hips)
		part = bars.rig.Part(character, "RightUpperLeg")
		local hip = part and part:FindFirstChild("RightHip")
		at = hip and lowerRest and lowerRest * bars.c0(hip)
	end
	if not (lowerRest and at) then return nil end
	local pivot = model:GetPivot()
	local need = math.min(pose.padAt + part.Size.Z * 0.47 - pivot:PointToObjectSpace(at.Position):Dot(pose.pad), pose.padMost or 0.75)
	if need <= 0 then return nil end
	local tilt = need * (pose.padTilt or 0)
	local hips = need - math.sin(tilt) * (upperRest.Position - lowerRest.Position).Magnitude
	return CFrame.new(root.CFrame:VectorToObjectSpace(pivot:VectorToWorldSpace(pose.pad)) * hips) * CFrame.Angles(-tilt, 0, 0), tilt
end
function bars.near(position: Vector3, distance: number): boolean
]==] },
		{ [==[
	lowerBody(character, rad(66 * d), -rad(12))
	bars.holdHandles(character, model, "Handle", Vector3.new(0.6, -1, -0.2))
]==],
[==[
	-- (28 Dec) the back slides along the pad, not through it; a deep one stands more upright, so the hips stay near the pad too.
	-- The feet stay planted flat on the platform, as far forward as its toe lip lets them
	local deep = bars.padRise(character, model, Poses.HackSquat)
	local lean = -rad(12) + (if deep then deep.Position.Magnitude else 0) * 0.5
	lowerBody(character, rad(60 * d), lean) -- (66 before: on planted feet that is far below parallel)
	local lower, frame = bars.frames(character)
	local hip, root, foot = lower and character:FindFirstChild("RightHip", true), character:FindFirstChild("HumanoidRootPart"), character:FindFirstChild("RightFoot")
	if hip and foot then
		local rise, out = bars.padRise(character, model, Poses.HackSquat, frame), root.CFrame.LookVector
		local at = lower * bars.c0(hip).Position + (if rise then root.CFrame:VectorToWorldSpace(rise.Position) else Vector3.zero)
		at -= root.CFrame.RightVector * (at - root.Position):Dot(root.CFrame.RightVector) -- (the middle, not the right hip)
		bars.stance(character, at, lean, 0, out * math.max(1.2 - foot.Size.Z / 2, 0))
	end
	bars.holdHandles(character, model, "Handle", Vector3.new(0.6, -1, -0.2))
]==] },
		{ [==[
	local base = root.CFrame * bars.c0(rootJoint) * bars.c1(rootJoint):Inverse()
	local hipAt =]==],
[==[
	local base = root.CFrame * bars.c0(rootJoint) * (bars.rise or CFrame.identity) * bars.c1(rootJoint):Inverse()
	local hipAt =]==] },
		{ [==[
	bars.legIK(character, target, rad(35), root.CFrame * bars.c0(rootJoint) * move * bars.c1(rootJoint):Inverse())
]==],
[==[
	bars.legIK(character, target, rad(35), (bars.frames(character)))
]==] },
		{ [==[
-- back), `spine` of it bent at the waist (the rest tilts the pelvis), both feet planted flat where they stand.
function bars.stance(character, hipTarget: Vector3, lean: number, spine: number)
]==],
[==[
-- back), `spine` of it bent at the waist (the rest tilts the pelvis), both feet planted flat where they stand (or `step` from there).
function bars.stance(character, hipTarget: Vector3, lean: number, spine: number, step: Vector3?)
]==] },
		{ [==[
	local hipRest, ankle, a, b = bars.legRest(character, lowerRest)
	if not hipRest then return end
	local flat = Vector3.new(hipTarget.X - ankle.X]==],
[==[
	local hipRest, ankle, a, b = bars.legRest(character, lowerRest)
	if not hipRest then return end
	if step then ankle += step end
	local flat = Vector3.new(hipTarget.X - ankle.X]==] },
		{ [==[
	anim(character, depth, jitter, model, fx)
]==],
[==[
	local pose = Poses[poseFor(model)]
	bars.rise, bars.tilt = nil, nil
	if pose and pose.kind ~= "Stand" then bars.rise, bars.tilt = bars.padRise(character, model, pose) end -- (the hack squat moves itself)
	anim(character, depth, jitter, model, fx)
	bars.rise, bars.tilt = nil, nil
]==] },
		{ [==[
			if current and current.model == model then frameCamera(model, true) end
		end)
		return
]==],
[==[
			if current and current.model == model then frameCamera(model, true) end
		end, (bars.padRise(player.Character, model, Poses[poseFor(model)]) or CFrame.identity).Position)
		return
]==] },
		{ [==[
	local back = bars.c0(rootJoint):PointToObjectSpace((toUpper * CFrame.new(0, upper.Size.Y * 0.15, upper.Size.Z / 2)).Position)
	bars.base(character, CFrame.new(back) * Angles(-rad(40)]==],
[==[
	local back = bars.c0(rootJoint):PointToObjectSpace((toUpper * CFrame.new(0, upper.Size.Y * 0.15 - (bars.tilt or 0) * 2, upper.Size.Z / 2)).Position) -- (28 Dec: a lifted big back turns on the pad's front edge, or the edge digs in as the hips drop)
	bars.base(character, CFrame.new(back) * Angles(-rad(40)]==] },
		{ [==[
local function resetPose(character)
]==],
[==[
local function resetPose(character)
	bars.rise = nil -- (left over only if a pose broke off with an error)
]==] },
		{ [==[
	local knee = 5 + (workspace:GetAttribute("TestLegKnee") or 140) * d -- (TestLegKnee: Studio tuning only)
]==],
[==[
	local knee = 5 + (workspace:GetAttribute("TestLegKnee") or 140) * d -- (TestLegKnee: Studio tuning only)
	setJoint(character, "Root", CFrame.identity) -- (28 Dec: bars.rise)
]==] },
		{ [==[
		setJoint(character, side[1] .. "Hip", Angles(rad(101 + knee / 2) + jitter * 0.3, 0, side[2] * rad(6)))
]==],
[==[
		setJoint(character, side[1] .. "Hip", Angles(rad(101 + knee / 2) + jitter * 0.3 + (bars.tilt or 0), 0, side[2] * rad(6))) -- (tilt: the legs stay on the sled's line)
]==] },
		{ [==[
	local out = frame.LookVector -- (lying face up: the chest, the torso's front, faces the sky)
	local toFeet = -frame.UpVector
]==],
[==[
	local flat = frame * Angles(bars.tilt or 0, 0, 0) -- (a tipped big trunk still presses the way the bench points)
	local out = flat.LookVector -- (lying face up: the chest, the torso's front, faces the sky)
	local toFeet = -flat.UpVector
]==] },
	} },
}
assert(not game:GetService("RunService"):IsRunning(), "Edit mode only")
local function count(s, find) local n, at = 0, 1 while true do local a, b = s:find(find, at, true) if not a then return n end n, at = n + 1, b + 1 end end
local ready = {}
for _, entry in ipairs(EDITS) do
	local source = entry[1].Source:gsub("\r\n", "\n")
	for i, edit in ipairs(entry[2]) do
		local from, to = edit[if UNDO then 2 else 1], edit[if UNDO then 1 else 2]
		assert(count(source, from) == 1, entry[1].Name .. " place " .. i .. ": found " .. count(source, from) .. " times, nothing written")
		local a, b = source:find(from, 1, true)
		source = source:sub(1, a - 1) .. to .. source:sub(b + 1)
	end
	if loadstring and loadstring(entry[1].Source) then assert(loadstring(source)) end
	table.insert(ready, { entry[1], source })
end
local editor = game:GetService("ScriptEditorService") -- (Source itself takes only 200,000 characters, MachineClient has 310,000)
for _, r in ipairs(ready) do editor:UpdateSourceAsync(r[1], function() return r[2] end) end
return (if UNDO then "put back: " else "installed: ") .. #ready .. " scripts"
