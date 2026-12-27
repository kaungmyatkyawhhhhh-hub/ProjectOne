--!strict
--[[
	FirstCustomer (client, 27 Dec 2026): somebody stands at the first drop, waves and whistles. No words: a new player sees
	where to stop. Why: three judges saw the first drive without its arrows and all chose this kerb, but none was sure
	(vault "City Legends/2026-12-26 Invisible tutorial - test.md").
	A Roblox character (R15 blocky, hair of the street people's kit) in a yellow shirt under a big red umbrella: seen in Studio,
	the umbrella is what the eye finds from 200 studs, not the person. Our own poses, set on the joints: arm up and wave, up on
	the toes; delivered = both arms up and three hops (the umbrella rests on the shoulder).
	High over them floats an opening-day balloon on a rope, as Yangon's new shops have: from 800 studs away (and by night, when
	the kerb is dark) it is the one thing that says "there". Model: tools/yangon/opening_balloon, kept in PedKit.
	Only this client sees it. One character while the first drive is on, moved only while the camera is within FAR of it.

	FirstCustomer.start(drop, way)   way = where the lane goes there. Called by client/Guide when the drive begins
	FirstCustomer.happy()            delivered; customer and balloon go when the player is 160 studs away and looks elsewhere
	FirstCustomer.stop()             the drive was left
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Audio = require(script.Parent:WaitForChild("Audio")) :: any
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")) :: any

local FirstCustomer = {}

local ASIDE, ALONG = -1, 7 -- studs from the drop: on the kerb side of the pavement (behind it is grass, 1.5 lower), and past
-- the drop, so the car stops in front of them
local BROLLY, BROLLY_COL = 1.7, Color3.fromRGB(214, 38, 32) -- the street people's umbrella, this much bigger
local BALLOON = Vector3.new(-9, 0, 9) -- the rope's foot: x aside (kerb side), z past the drop
local FAR = 420 -- studs: poses only from here on
local WHISTLE = { 230, 110 } -- studs from the car: a whistle at each
local SKIN = Color3.fromRGB(204, 142, 105)
local SHIRT = Color3.fromRGB(255, 190, 40)
local TROUSERS = Color3.fromRGB(38, 44, 60)
local HAIR = Color3.fromRGB(28, 24, 22)

type Who = { model: Model, root: BasePart, joints: { [string]: Motor6D }, foot: CFrame, up: number, t0: number, glad: number?, whistled: number, grounded: boolean, nextRay: number }
local who: Who? = nil
local token = 0
local link: RBXScriptConnection? = nil
local brolly: BasePart?, brollyHand: BasePart? = nil, nil
local balloon: { model: Model, foot: CFrame, parts: { BasePart }, offs: { CFrame }, next: number, grounded: boolean }? = nil

local function sway(now: number)
	local b = balloon
	if not b or now < b.next then
		return
	end
	b.next = now + 1 / 20
	-- the wind leans it over a little and lets it come back, never twice the same way
	local x, z = math.noise(now * 0.11, 3.7) * 0.09 + 0.03, math.noise(now * 0.13, 9.1) * 0.09
	local cf = b.foot * CFrame.Angles(x, 0, z)
	for i, p in b.parts do
		p.CFrame = cf * b.offs[i]
	end
end

local function raise(drop: Vector3, dir: Vector3, right: Vector3)
	local kit = ReplicatedStorage:FindFirstChild("PedKit")
	local src = kit and kit:FindFirstChild("OpeningBalloon")
	if not src then
		return
	end
	local at = drop + right * BALLOON.X + dir * BALLOON.Z - Vector3.new(0, 1.5, 0)
	local m = src:Clone() :: Model
	local b = { model = m, foot = CFrame.new(at), parts = {}, offs = {}, next = 0, grounded = false }
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			table.insert(b.parts, p)
			table.insert(b.offs, CFrame.new(p:GetAttribute("Offset") :: Vector3) * p.CFrame.Rotation)
		end
	end
	balloon = b
	sway(os.clock())
	m.Parent = workspace
end

local function build(): (Model, BasePart, { [string]: Motor6D }, number)
	local d = Instance.new("HumanoidDescription")
	d.HeadColor, d.LeftArmColor, d.RightArmColor = SKIN, SKIN, SKIN
	d.TorsoColor, d.LeftLegColor, d.RightLegColor = SHIRT, TROUSERS, TROUSERS
	local m = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
	m.Name = "FirstCustomer"
	local hum = m:FindFirstChildOfClass("Humanoid") :: Humanoid
	local up = hum.HipHeight + (m:FindFirstChild("HumanoidRootPart") :: BasePart).Size.Y / 2
	for _, name in { "Animate", "Health" } do
		local s = m:FindFirstChild(name)
		if s then
			s:Destroy()
		end
	end
	local joints: { [string]: Motor6D } = {}
	for _, j in m:GetDescendants() do
		-- (new avatars come with AnimationConstraint joints: Motor6Ds instead, whose Transform is ours. As in server/Cortion)
		if j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then
			local mo = Instance.new("Motor6D")
			mo.Name = j.Name
			mo.Part0, mo.Part1 = j.Attachment0.Parent :: BasePart, j.Attachment1.Parent :: BasePart
			mo.C0, mo.C1 = j.Attachment0.CFrame, j.Attachment1.CFrame
			mo.Parent = j.Parent
			j:Destroy()
			joints[mo.Name] = mo
		elseif j:IsA("Motor6D") then
			joints[j.Name] = j
		elseif j:IsA("BasePart") then
			j.CanCollide, j.CanQuery, j.CanTouch = false, false, false
		end
	end
	hum:Destroy() -- (only a figure: nothing to fall over, no name over its head)
	local root = m:FindFirstChild("HumanoidRootPart") :: BasePart
	root.Anchored = true
	m.PrimaryPart = root
	local kit = ReplicatedStorage:FindFirstChild("PedKit")
	local hairs = kit and kit:FindFirstChild("Hair")
	local pick = hairs and hairs:FindFirstChild("Brown")
	local head = m:FindFirstChild("Head")
	if pick and pick:IsA("BasePart") and head and head:IsA("BasePart") then
		local hair = pick:Clone() :: BasePart
		hair.Name = "Hair"
		hair.Anchored, hair.CanCollide, hair.CanQuery, hair.CanTouch, hair.Massless = false, false, false, false, true
		hair.Color = HAIR
		local off = (pick:GetAttribute("Off") :: CFrame?) or CFrame.new(0, 0.6, 0)
		local w = Instance.new("Weld")
		w.Part0, w.Part1, w.C0 = head, hair, off
		w.Parent = hair
		hair.CFrame = head.CFrame * off
		hair.Parent = m
	end
	-- (an avatar's own head picture came out as a white, blank face: the plain head with Roblox's own smile instead)
	if head and head:IsA("MeshPart") then
		head.TextureID = ""
		local face = Instance.new("Decal")
		face.Texture, face.Face = "rbxasset://textures/face.png", Enum.NormalId.Front
		face.Parent = head
	end
	local um, hand = kit and kit:FindFirstChild("Umbrella"), m:FindFirstChild("LeftHand")
	if um and um:IsA("BasePart") and hand and hand:IsA("BasePart") then
		local b = um:Clone() :: BasePart
		b.Name = "Umbrella"
		b.Size *= BROLLY
		b.Color = BROLLY_COL
		b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch = true, false, false, false
		b.Parent = m
		brolly, brollyHand = b, hand
	end
	return m, root, joints, up
end

-- the pavement under them, once it has streamed in
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
local function findGround(w: Who)
	local map = Config.mapRoot()
	local roads = map and map:FindFirstChild("Roads")
	local collide = roads and roads:FindFirstChild("Collide")
	if not collide then
		return
	end
	params.FilterDescendantsInstances = { collide, workspace.Terrain }
	local hit = workspace:Raycast(w.foot.Position + Vector3.new(0, 6, 0), Vector3.new(0, -14, 0), params)
	if hit then
		w.grounded = true
		w.foot = w.foot.Rotation + hit.Position
	end
	local b = balloon
	if hit and b and not b.grounded then -- (its rope is tied behind them, on the grass)
		b.grounded = true
		local low = workspace:Raycast(b.foot.Position + Vector3.new(0, 7, 0), Vector3.new(0, -16, 0), params)
		if low then
			b.foot = CFrame.new(low.Position)
		end
	end
end

local function turn(w: Who, name: string, x: number, z: number?)
	local j = w.joints[name]
	if j then
		j.Transform = CFrame.Angles(0, 0, z or 0) * CFrame.Angles(x, 0, 0)
	end
end

local function pose(w: Who, now: number)
	local t = now - w.t0
	local lift, lean = 0, 0
	if w.glad then
		-- three hops with both arms up, then they stand and breathe
		local g = now - w.glad
		local hop = if g < 1.5 then math.abs(math.sin(g * math.pi / 0.5)) else 0
		local arms = 1 - math.clamp((g - 1.7) / 0.5, 0, 1)
		lift = hop * 1.1
		turn(w, "RightShoulder", 2.95 * arms, -0.28 * arms)
		turn(w, "LeftShoulder", 0.55 + 0.5 * arms, -0.1)
		turn(w, "RightElbow", 0.35 * arms)
		turn(w, "LeftElbow", 1.45)
		for _, side in { "Right", "Left" } do
			turn(w, side .. "Hip", 0.5 * (1 - hop) * arms)
			turn(w, side .. "Knee", -1 * (1 - hop) * arms)
			turn(w, side .. "Ankle", 0.5 * (1 - hop) * arms)
		end
		lift -= 0.28 * (1 - hop) * arms
	else
		-- a big wave over the head, 1.6 times a second, a short rest after every fourth; the weight goes with it
		local rest = math.clamp((math.abs((t % 3.1) - 2.75) - 0.2) / 0.15, 0, 1)
		local swing = math.sin(t * 2 * math.pi * 1.6) * rest
		turn(w, "RightShoulder", 2.85, -0.22 - swing * 0.42)
		turn(w, "RightElbow", 0.3 + 0.12 * swing, swing * -0.22)
		turn(w, "LeftShoulder", 0.55 + 0.04 * swing, -0.1) -- (the fist with the umbrella, in front of the chest)
		turn(w, "LeftElbow", 1.45)
		turn(w, "Waist", -0.05, swing * 0.05)
		turn(w, "Neck", 0.04, swing * -0.05)
		lean = swing * 0.03
		lift = 0.09 * (0.5 + 0.5 * math.sin(t * 2 * math.pi * 1.6 + 0.6)) * rest -- (up on the toes)
		turn(w, "RightAnkle", lift * -1.2)
		turn(w, "LeftAnkle", lift * -1.2)
	end
	w.root.CFrame = w.foot * CFrame.new(0, w.up + lift, 0) * CFrame.Angles(0, 0, lean)
	local b, hand = brolly, brollyHand
	if b and hand then -- (upright whatever the arm does, leaning a little back over the head)
		b.CFrame = CFrame.new(hand.Position) * w.foot.Rotation * CFrame.Angles(0.1 + lean, 0, -0.1) * CFrame.new(0, b.Size.Y / 2 - 0.6, 0)
	end
end

local function stop()
	token += 1
	if link then
		link:Disconnect()
		link = nil
	end
	if who then
		who.model:Destroy()
		who = nil
		brolly, brollyHand = nil, nil
	end
	if balloon then
		balloon.model:Destroy()
		balloon = nil
	end
end
FirstCustomer.stop = stop

-- the balloon is seen from far away: it must never vanish before somebody's eyes
local function inView(cam: Camera): boolean
	local b = balloon
	if not b then
		return false
	end
	for _, up in { 0, 30, 77 } do
		local at, inside = cam:WorldToViewportPoint(b.foot.Position + Vector3.new(0, up, 0))
		if inside and at.Z > 0 then
			return true
		end
	end
	return false
end

local function step()
	local w = who
	local cam = workspace.CurrentCamera
	if not w or not cam then
		return
	end
	local now = os.clock()
	local gap = (cam.CFrame.Position - w.foot.Position).Magnitude
	if w.glad and now - w.glad > 4 and gap > 160 and (gap > 1200 or not inView(cam)) then
		stop()
		return
	end
	sway(now)
	if gap > FAR then
		return
	end
	if not w.grounded and now >= w.nextRay then
		w.nextRay = now + 0.5
		findGround(w)
	end
	local nextAt = WHISTLE[w.whistled + 1]
	if nextAt and gap < nextAt and not w.glad then
		w.whistled += 1
		local s = Audio.play("CustomerWhistle", 1.4, 0.97 + math.random() * 0.06, w.root) :: Sound
		s.RollOffMode = Enum.RollOffMode.InverseTapered
		s.RollOffMinDistance, s.RollOffMaxDistance = 40, 330
	end
	pose(w, now)
end

function FirstCustomer.start(drop: Vector3, way: Vector3)
	stop()
	token += 1
	local mine = token
	task.spawn(function()
		local ok, m, root, joints, up = pcall(build)
		if not ok then
			warn("[CityLegends] FirstCustomer:", m)
			return
		end
		if token ~= mine then
			m:Destroy()
			return
		end
		local dir = Vector3.new(way.X, 0, way.Z).Unit
		local right = dir:Cross(Vector3.yAxis)
		local at = drop + dir * ALONG + right * ASIDE
		local face = (-dir * 1 - right * 0.35).Unit -- (to the cars that come, a little to the road)
		local w: Who = { model = m, root = root, joints = joints, foot = CFrame.lookAt(at, at + face), up = up, t0 = os.clock(), whistled = 0, grounded = false, nextRay = 0 }
		who = w
		pose(w, os.clock())
		m.Parent = workspace
		raise(drop, dir, right)
		link = RunService.PreSimulation:Connect(step)
	end)
end

function FirstCustomer.happy()
	if who then
		who.glad = os.clock()
	else
		stop()
	end
end

return FirstCustomer
