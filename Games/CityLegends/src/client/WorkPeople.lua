--!strict
--[[
	WorkPeople (client, 1 Jan 2027): the guests of the hands-on jobs (cafe, car dealer): ordinary Roblox characters, R15 blocky,
	clothes and hair colour by chance from their number, only on this player's machine. They stand, look at you, walk to a place,
	nod or are glad, say something in a bubble, sit down, ride along; our own poses on the joints (as client/FirstCustomer). At most
	three at once.
	  local p = WorkPeople.new(seed, CFrame on the ground)   p.go(Vector3)   p.glad()   p.leave(Vector3)   WorkPeople.step(dt)
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Pack = require(script.Parent:WaitForChild("PackKit")) :: any
local Poses = require(script.Parent:WaitForChild("Poses")) :: any
local Act = (require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PoseData")) :: any).Act

local People = {}

local rgb = Color3.fromRGB
local SKIN = { rgb(204, 142, 105), rgb(188, 126, 90), rgb(222, 166, 128), rgb(160, 104, 76) }
local TOP = { rgb(236, 236, 230), rgb(60, 96, 142), rgb(178, 62, 54), rgb(66, 118, 92), rgb(226, 176, 72), rgb(122, 86, 132), rgb(40, 44, 52) }
local LEGS = { rgb(38, 44, 60), rgb(74, 92, 70), rgb(96, 62, 58), rgb(52, 52, 56), rgb(66, 84, 118) } -- (longyi colours)
local HAIR = { rgb(28, 24, 22), rgb(48, 34, 26), rgb(20, 20, 24) }
local WALK = 9

export type Person = { model: Model, root: BasePart, go: (Vector3, { Vector3 }?) -> (), glad: () -> (), leave: (Vector3) -> (), wave: () -> (), act: (string, string?) -> (), look: (Vector3) -> (), say: (string) -> (), sit: (Vector3, number) -> (), ride: (Model?) -> (), gone: boolean }
local all: { any } = {}

local function build(seed: number, given: HumanoidDescription?): (Model, BasePart, { [string]: Motor6D }, number)
	local r = Random.new(seed)
	local function one(list: { Color3 }): Color3
		return list[r:NextInteger(1, #list)]
	end
	local skin, top, legs = one(SKIN), one(TOP), one(LEGS)
	local d = Instance.new("HumanoidDescription")
	d.HeadColor, d.LeftArmColor, d.RightArmColor = skin, skin, skin
	d.TorsoColor, d.LeftLegColor, d.RightLegColor = top, legs, legs
	local m = Players:CreateHumanoidModelFromDescription(given or d, Enum.HumanoidRigType.R15)
	m.Name = "WorkGuest"
	local hum = m:FindFirstChildOfClass("Humanoid") :: Humanoid
	local root = m:FindFirstChild("HumanoidRootPart") :: BasePart
	local up = hum.HipHeight + root.Size.Y / 2
	for _, name in { "Animate", "Health" } do
		local s = m:FindFirstChild(name)
		if s then
			s:Destroy()
		end
	end
	local joints: { [string]: Motor6D } = {}
	for _, j in m:GetDescendants() do
		if j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then -- (new avatars: Motor6Ds, whose Transform is ours)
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
	hum:Destroy()
	root.Anchored = true
	m.PrimaryPart = root
	local head = m:FindFirstChild("Head")
	if given then -- (a player's own look: his face and hair are on it)
		return m, root, joints, up
	end
	if head and head:IsA("MeshPart") then
		head.TextureID = ""
		local face = Instance.new("Decal")
		face.Texture, face.Face = "rbxasset://textures/face.png", Enum.NormalId.Front
		face.Parent = head
	end
	local kit = ReplicatedStorage:FindFirstChild("PedKit")
	local hairs = kit and kit:FindFirstChild("Hair")
	local list = hairs and hairs:GetChildren() or {}
	local pick = list[if #list > 0 then r:NextInteger(1, #list) else 1]
	if pick and pick:IsA("BasePart") and head and head:IsA("BasePart") then
		local hair = pick:Clone() :: BasePart
		hair.Anchored, hair.CanCollide, hair.CanQuery, hair.CanTouch, hair.Massless = false, false, false, false, true
		hair.Color = one(HAIR)
		local off = (pick:GetAttribute("Off") :: CFrame?) or CFrame.new(0, 0.6, 0)
		local w = Instance.new("Weld")
		w.Part0, w.Part1, w.C0 = head, hair, off
		w.Parent = hair
		hair.CFrame = head.CFrame * off
		hair.Parent = m
	end
	return m, root, joints, up
end

-- look = a player's own; alone = whoever made him moves him (People.move), not the job
function People.new(seed: number, at: CFrame, look: HumanoidDescription?, alone: boolean?): Person?
	local ok, m, root, joints, up = pcall(build, seed, look)
	if not ok then
		warn("[CityLegends] a guest could not be made:", m)
		return nil
	end
	local p: any = { model = m, root = root, joints = joints, up = up, at = at.Position, face = at.LookVector, t = 0, gladAt = -9, waveAt = -9, gone = false, walk = 0 }
	p.go = function(to: Vector3, after: { Vector3 }?) -- (and from there to the next ones)
		p.to, p.after, p.seat = to, after, nil
	end
	p.look = function(to: Vector3)
		p.see = to
	end
	p.glad = function()
		p.gladAt = p.t
	end
	p.wave = function()
		p.waveAt = p.t
	end
	-- a pose of shared/PoseData on top of it, with a thing of the WorkKit in his right hand or without (client/Poses)
	p.act = function(name: string, thing: string?)
		p.body = p.body or Poses.figure(m, up, true)
		if p.thing then
			p.thing:Destroy()
			p.thing = nil
		end
		local hand, kitWork = m:FindFirstChild("RightHand"), ReplicatedStorage:FindFirstChild("WorkKit")
		local src = thing and kitWork and kitWork:FindFirstChild(thing)
		if src and src:IsA("BasePart") and hand and hand:IsA("BasePart") then
			local c = src:Clone()
			c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.Massless = false, false, false, false, true
			local w = Instance.new("Weld")
			w.Part0, w.Part1, w.C0 = hand, c, CFrame.new(0, -0.3, -0.2) * CFrame.Angles(math.rad(-90), 0, 0)
			w.Parent = c
			c.Parent = m
			p.thing = c
			task.delay(Act[name].time, function()
				if p.thing == c then
					p.thing = nil
				end
				c:Destroy()
			end)
		end
		Poses.play(p.body, name)
	end
	p.leave = function(to: Vector3)
		p.to, p.after, p.ends, p.seat, p.car = to, nil, p.t + 5, nil, nil
	end
	-- what he says, over his head, for a few seconds
	p.say = function(words: string)
		if p.bubble then
			p.bubble:Destroy()
		end
		local b = Instance.new("BillboardGui")
		b.Name, b.LightInfluence, b.AlwaysOnTop, b.MaxDistance = "Says", 0, true, 90
		b.Size, b.StudsOffsetWorldSpace = UDim2.fromScale(7, 1.7), Vector3.new(0, 2.6, 0)
		b.Adornee, b.Parent = root, root
		local f = Pack.card(Pack.LOOK.dark, { Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = b })
		Pack.text(words, 22, 2, { TextWrapped = true, TextScaled = true, Position = UDim2.fromScale(0.05, 0.1), Size = UDim2.fromScale(0.9, 0.8), ZIndex = 4, Parent = f })
		p.bubble, p.saidAt = b, p.t
	end
	-- he goes there and sits (high = the seat over the floor; 0 = he stands)
	p.sit = function(to: Vector3, high: number)
		p.to, p.seat = to, if high > 0 then high else nil
	end
	p.ride = function(car: Model?)
		p.car = car
	end
	if not alone then
		table.insert(all, p)
	end
	root.CFrame = at * CFrame.new(0, up, 0)
	m.Parent = workspace
	return p
end

function People.drop(p: any)
	if p and not p.gone then
		p.gone = true
		Poses.forget(p.body)
		p.model:Destroy()
		local i = table.find(all, p)
		if i then
			table.remove(all, i)
		end
	end
end

local function turn(p: any, name: string, x: number, z: number?)
	local j = p.joints[name]
	if j then
		j.Transform = CFrame.Angles(0, 0, z or 0) * CFrame.Angles(x, 0, 0)
	end
end

function People.step(dt: number)
	for i = #all, 1, -1 do
		People.move(all[i], dt)
	end
end

-- one of them, one frame
function People.move(p: any, dt: number)
	do
		p.t += dt
		if p.ends and p.t > p.ends then
			People.drop(p)
			return
		end
		if p.bubble and p.t - p.saidAt > 5 then
			p.bubble:Destroy()
			p.bubble = nil
		end
		-- beside the driver, as a real passenger sits (server/OnFoot.seatSpots: the eye mirrored)
		local inCar = p.car and p.car.Parent and p.car.PrimaryPart
		if inCar then
			local eye = p.car:GetAttribute("Eye")
			if typeof(eye) == "Vector3" then
				p.at = inCar.Position - Vector3.new(0, p.up, 0)
				p.root.CFrame = inCar.CFrame * (p.seatAt or CFrame.new(-eye.X, eye.Y - 2, eye.Z + 0.35)) -- (seatAt: in the back, client/TaxiGuest)
				for _, side in { "Right", "Left" } do
					turn(p, side .. "Hip", 1.45)
					turn(p, side .. "Knee", -1.2)
					turn(p, side .. "Shoulder", 0.5)
					turn(p, side .. "Elbow", 0.7)
				end
				return
			end
		end
		local way = if p.to then Vector3.new(p.to.X - p.at.X, 0, p.to.Z - p.at.Z) else Vector3.zero
		local moving = way.Magnitude > 0.4
		if moving then
			p.at += way.Unit * math.min(way.Magnitude, (p.pace or WALK) * dt)
			p.at = Vector3.new(p.at.X, if p.to then p.at.Y + (p.to.Y - p.at.Y) * math.min(1, dt * 3) else p.at.Y, p.at.Z)
			p.face = p.face:Lerp(way.Unit, math.min(1, dt * 8))
		else
			p.to = if p.after and #p.after > 0 then table.remove(p.after, 1) else nil
			if p.see then
				local f = Vector3.new(p.see.X - p.at.X, 0, p.see.Z - p.at.Z)
				if f.Magnitude > 0.5 then
					p.face = p.face:Lerp(f.Unit, math.min(1, dt * 6))
				end
			end
		end
		p.walk += ((if moving then 1 else 0) - p.walk) * math.min(1, dt * 9)
		local s = math.sin(p.t * 9) * p.walk
		local glad = math.clamp(1.6 - (p.t - p.gladAt), 0, 1)
		turn(p, "RightHip", s * 0.6)
		turn(p, "LeftHip", -s * 0.6)
		turn(p, "RightKnee", -math.max(0, -s) * 0.7)
		turn(p, "LeftKnee", -math.max(0, s) * 0.7)
		turn(p, "LeftShoulder", -s * -0.5 * (1 - glad) + 2.8 * glad, -0.1)
		turn(p, "RightShoulder", -s * 0.5 * (1 - glad) + 2.8 * glad, 0.1)
		turn(p, "RightElbow", 0.15 + 0.3 * glad)
		turn(p, "LeftElbow", 0.15 + 0.3 * glad)
		local wave = math.clamp(math.min((p.t - p.waveAt) / 0.2, (2 - (p.t - p.waveAt)) / 0.3), 0, 1)
		if wave > 0 then -- (one arm up, the hand goes to and fro)
			turn(p, "RightShoulder", 2.7 * wave, 0.35 * wave)
			turn(p, "RightElbow", 0.3 * wave, math.sin(p.t * 11) * 0.4 * wave)
		end
		if p.body then
			p.body.speed = p.walk * (p.pace or WALK)
		end
		turn(p, "Neck", math.sin(p.t * 1.1) * 0.05)
		turn(p, "Waist", math.sin(p.t * 1.7) * 0.02)
		local lift = glad * math.abs(math.sin(p.t * 7)) * 0.6
		if p.seat and not moving then
			p.down = math.min(1, (p.down or 0) + dt * 2.5)
			for _, side in { "Right", "Left" } do
				turn(p, side .. "Hip", 1.5 * p.down)
				turn(p, side .. "Knee", -1.5 * p.down)
			end
			lift += (p.seat + p.root.Size.Y / 2 - p.up) * p.down
		else
			p.down = 0
		end
		local f = Vector3.new(p.face.X, 0, p.face.Z)
		local foot = p.at + Vector3.new(0, p.up + lift, 0)
		p.root.CFrame = CFrame.lookAt(foot, foot + (if f.Magnitude > 0.01 then f else Vector3.zAxis))
	end
end

function People.clear()
	for i = #all, 1, -1 do
		People.drop(all[i])
	end
end

return People
