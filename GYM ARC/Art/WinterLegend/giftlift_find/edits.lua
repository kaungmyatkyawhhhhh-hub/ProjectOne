-- MegaLiftClient edits (apply with multi_edit). E1: insert after the APPROACH line.
-- ===== E1 (after: local APPROACH = 45 -- (9 Dec, B6) studs from the pad where the waiting panel shows)
-- (9 Dec, step 0 batch 2, founder: "nobody can find the Gift Lift pad: the tester looked ~3 min") a gold light beam on
-- the pad (seen from the yard entrance and over the gym), the objective card counting down from SOON s before the start,
-- and the gold guide path + marker to the JOIN spot (in join / lift, or for 2 min after tapping the card)
local GuidePath = require(Shared.UI.GuidePath)
local SOON = 180      -- s before the start the card shows "Starts in m:ss"
local GUIDE_FAR = 320 -- studs: no path from further away (other gyms)
local beam = {}
do
	local part = New("Part", { Name = "LiftBeam", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
		Transparency = 1, Size = Vector3.new(1, 1, 1), Position = padPos(), Parent = Workspace })
	local a0 = New("Attachment", { Position = Vector3.new(0, 0.3, 0), Parent = part })
	local a1 = New("Attachment", { Position = Vector3.new(0, 52, 0), Parent = part })
	local function ray(name: string, w0: number, w1: number)
		return New("Beam", { Name = name, Attachment0 = a0, Attachment1 = a1, FaceCamera = true, Width0 = w0, Width1 = w1, Segments = 1,
			LightEmission = 1, LightInfluence = 0, Color = ColorSequence.new(GOLD, Color3.fromHex("#FFF3C4")), Parent = part })
	end
	beam.part, beam.wide, beam.core = part, ray("Wide", 10, 4), ray("Core", 3.5, 1.2)
	beam.light = New("PointLight", { Color = GOLD, Brightness = 1, Range = 22, Shadows = false, Parent = part })
end
local function fade(base: number): NumberSequence
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, base), NumberSequenceKeypoint.new(0.6, math.min(1, base + 0.3)),
		NumberSequenceKeypoint.new(1, 1) })
end
local function setBeam(level: number) -- 0 = dim (between rounds) .. 1 = full (soon / join / lift)
	local breathe = if Theme.ReducedMotion() then 0 else 0.07 * math.sin(os.clock() * 2) * level
	beam.part.Position = padPos()
	beam.wide.Transparency = fade(0.86 - 0.2 * level - breathe)
	beam.core.Transparency = fade(0.62 - 0.32 * level - breathe)
	beam.light.Brightness = 0.5 + 0.9 * level
end
local function joinPoint(): Vector3
	local spot = rig:FindFirstChild("JoinSpot")
	local p = padPos()
	if spot and spot:IsA("BasePart") then return Vector3.new(spot.Position.X, p.Y, spot.Position.Z) end
	return p
end
local guiding = false
local function setGuide(on: boolean)
	local target, owner = GuidePath.Target()
	if on and not guiding then
		if target ~= nil and owner ~= "MegaLift" then return end -- (never takes the path from the tutorial or a guide)
		guiding = true
		GuidePath.Show(joinPoint(), "MegaLift")
		GuidePath.Mark(rig, nil, "MEGA GIFT LIFT")
	elseif not on and guiding then
		guiding = false
		if owner == "MegaLift" then
			GuidePath.Hide("MegaLift")
			GuidePath.Unmark()
		end
	end
end
-- ===== E2 (replace the MegaLiftCard line in Heartbeat)
	local startIn = if s == "idle" then left() + L.Join elseif s == "join" then left() else 0
	local soon = s == "idle" and startIn <= SOON
	player:SetAttribute("MegaLiftCard", if showBanner or (soon and not quiet and not lifting)
		then (if here then "here|" else "") .. (if s == "join" or soon then "Starts in " .. mmss(startIn) else "Lifting now! " .. mmss(left())) else nil)
	setBeam(if soon or s == "join" or s == "lift" then 1 else 0)
	do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local d = root and (root.Position - joinPoint()) * Vector3.new(1, 0, 1)
		local dist = if d then d.Magnitude else math.huge
		local tapped = os.clock() - (player:GetAttribute("MegaLiftGuide") or -1e9) < 120
		local want = not quiet and not here and dist < GUIDE_FAR and (s == "join" or (s == "lift" and left() > 8) or (tapped and s ~= "done"))
		setGuide(want and dist > (if guiding then 10 else 16))
	end
-- ===== NextGoalClient (in card.Activated, goal.kind == "lift", before liftRemote:FireServer("Go"))
				player:SetAttribute("MegaLiftGuide", os.clock()) -- (9 Dec, step 0 batch 2) MegaLiftClient shows the gold path for 2 min
