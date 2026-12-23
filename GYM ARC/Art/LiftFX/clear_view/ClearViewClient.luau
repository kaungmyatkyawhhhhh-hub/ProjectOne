--!strict
-- ClearViewClient (StarterPlayer.StarterPlayerScripts, 23 Dec, lifting; NOT in the place yet, never run in Play)
-- Onboarding's faults 1 + 2: a loaded plate (squat rack) or a weight stack (curl machine, after you get off) stands between
-- the camera and you, so you see only your outline. The owner switched the lift camera off (10 Dec: "dizzy"), so the camera is
-- never moved here: a machine part that covers you goes see-through on your own screen and comes back when it is clear.
-- Off switch: ReplicatedStorage attribute ClearView = false. Machine parts are CanQuery off, so this is a box test, not a ray.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local STEP = 0.1       -- seconds between looks
local NEAR = 16        -- only machines this close to you (studs)
local FADE = 0.78      -- how see-through a covering part gets (you still see that it is there)
local SPEED = 8        -- fade per second
local MIN_SIZE = 0.9   -- a part must be this big in its two larger sides: bars, posts and cables never fade
local COVER = 2        -- how many of your 4 body points one part's machine must hide before anything fades

type Fade = { want: number, now: number, was: number }
local faded: { [BasePart]: Fade } = {}
local cache: { [Model]: { at: number, parts: { BasePart } } } = {}

local function partsOf(model: Model): { BasePart }
	local c = cache[model]
	if c and os.clock() - c.at < 1 then return c.parts end
	local list = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			local s = d.Size
			local mid = s.X + s.Y + s.Z - math.max(s.X, s.Y, s.Z) - math.min(s.X, s.Y, s.Z)
			if mid >= MIN_SIZE then table.insert(list, d) end
		end
	end
	cache[model] = { at = os.clock(), parts = list }
	return list
end

-- does the line from a to b pass through the part's box?
local function crosses(part: BasePart, a: Vector3, b: Vector3): boolean
	local p, q = part.CFrame:PointToObjectSpace(a), part.CFrame:PointToObjectSpace(b)
	local d, h = q - p, part.Size / 2
	local t0, t1 = 0, 1
	for _, axis in { "X", "Y", "Z" } do
		local o, v, e = (p :: any)[axis], (d :: any)[axis], (h :: any)[axis]
		if math.abs(v) < 1e-6 then
			if math.abs(o) > e then return false end
		else
			local lo, hi = (-e - o) / v, (e - o) / v
			if lo > hi then lo, hi = hi, lo end
			t0, t1 = math.max(t0, lo), math.min(t1, hi)
			if t0 > t1 then return false end
		end
	end
	return true
end

local function look()
	for _, f in faded do f.want = f.was end
	local camera, character = workspace.CurrentCamera, player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not camera or not character or not root or ReplicatedStorage:GetAttribute("ClearView") == false then return end
	if camera.CameraType ~= Enum.CameraType.Custom then return end -- cutscenes look as they were filmed
	local points = {}
	for _, name in { "Head", "UpperTorso", "LowerTorso", "RightUpperLeg" } do
		local p = character:FindFirstChild(name)
		if p and p:IsA("BasePart") then table.insert(points, p.Position) end
	end
	local from = camera.CFrame.Position
	for _, tagged in CollectionService:GetTagged("Machine") do
		if tagged:IsA("Model") and tagged:IsDescendantOf(workspace) and (tagged:GetPivot().Position - root.Position).Magnitude < NEAR then
			local hit: { [BasePart]: boolean }, hidden = {}, 0
			for _, point in points do
				local any = false
				for _, part in partsOf(tagged) do
					if part.Parent and crosses(part, from, point) then hit[part] = true; any = true end
				end
				if any then hidden += 1 end
			end
			if hidden >= COVER then
				for part in hit do
					local f = faded[part]
					if f then f.want = FADE
					else
						local was = part.LocalTransparencyModifier
						if was < FADE then faded[part] = { want = FADE, now = was, was = was } end
					end
				end
			end
		end
	end
end

local since = 0
RunService.Heartbeat:Connect(function(dt)
	since += dt
	if since >= STEP then since = 0; look() end
	for part, f in faded do
		if not part:IsDescendantOf(workspace) then part.LocalTransparencyModifier = f.was; faded[part] = nil; continue end -- a pooled plate goes back clean
		f.now += math.clamp(f.want - f.now, -SPEED * dt, SPEED * dt)
		part.LocalTransparencyModifier = f.now
		if f.want == f.was and math.abs(f.now - f.was) < 0.01 then part.LocalTransparencyModifier = f.was; faded[part] = nil end
	end
end)
CollectionService:GetInstanceRemovedSignal("Machine"):Connect(function(m) cache[m :: any] = nil end)
