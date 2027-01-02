--!strict
--[[ DriverBody (26 Dec 2026): somebody sits in the car.
While you drive there is no character (the server only loads one when you get out), so from outside every car was empty:
two thin arms in yours, nothing at all in other players' cars.

The player's own avatar (R6, their clothes, face and hair) is seated by hand from the car's `Eye`: head at the eyes, body
leaning back, legs forward under the wheel. Only on this client, anchored, moved in one BulkMoveTo: no welds, no weight, no
physics, nothing over the network.
  * your car: Driving builds the rig and poses the arms (Render); the body is hidden in the cockpit view
  * other players' cars: the nearest few (DriverBody.start), arms on the wheel and turning with it

Things worn on the back or too tall for the roof are left off. At work he sits there in his work clothes (2 Jan 2027, `dress`).
The Humanoid makes torso and head solid when it starts, without telling (no Changed signal). A solid body inside the car
throws it into the sky, so the body waits far away until that is over (SETTLE frames) and is checked on every frame after. ]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AssetService = game:GetService("AssetService")
local RunService = game:GetService("RunService")

local Cars = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Cars"))
local RoofLine = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RoofLine")) :: { [string]: number }
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))
local WorkData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WorkData")) :: any
local Outfits = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Outfits"))

local DriverBody = {}

local SCALE = 0.8 -- of an R6 avatar (a full one is 1.4 m wide with its arms: wider than a seat)
local RECLINE = math.rad(14)
local LEGS = math.rad(82) -- 90 = straight ahead
local HEAD = Vector3.new(0, -0.14, 0.42) -- the head's middle, from the eyes
local ROOF_GAP = 0.07 -- the roof's thickness and a little air over the hair
local LOWEST = 0.6 -- the most a low roof may push a driver down in the seat
DriverBody.ARM = 0.44 -- arm thickness seen from outside (the cockpit view keeps its thin ones)
local NEAR, NEAR_LOW = 150, 90 -- studs to another player's car
local MOST, MOST_LOW = 5, 2
local SETTLE = 45

export type Body = {
	rig: Model,
	parts: { BasePart },
	offs: { CFrame }, -- in the car root's frame
	cfs: { CFrame },
	faces: { Decal },
	shoulderL: Vector3,
	shoulderR: Vector3,
	hidden: boolean?,
	settle: number, -- frames left far away from the car
	car: Model?, -- (1 Jan 2027: its attribute DriverOut = he stands at the pump, client/PumpHand)
}

local descriptions: { [number]: HumanoidDescription } = {}

-- how high the hair stands over the head's middle, on a full-size avatar. Old hair is a small part with a big SpecialMesh on it:
-- the part's own size says nothing (27 Dec: a 0.8 part under hair of 1.3), so the mesh is asked (yields, once per hair)
local meshSizes: { [string]: Vector3 | false } = {}
local function hairTop(rig: Model): number
	local head, top = rig:FindFirstChild("Head"), 0.63
	for _, acc in rig:GetChildren() do
		local handle = if acc:IsA("Accessory") then acc:FindFirstChild("Handle") :: BasePart? else nil
		local weld = if handle then handle:FindFirstChildWhichIsA("Weld") else nil
		if handle and weld and weld.Part1 == head then
			local size, shift = handle.Size, Vector3.zero
			local mesh = handle:FindFirstChildOfClass("SpecialMesh")
			if mesh and mesh.MeshId ~= "" then
				local real = meshSizes[mesh.MeshId]
				if real == nil then
					local ok, part = pcall(function()
						return AssetService:CreateMeshPartAsync(Content.fromUri(mesh.MeshId))
					end)
					real = if ok and part then part.MeshSize else false
					meshSizes[mesh.MeshId] = real
					if ok and part then
						part:Destroy()
					end
				end
				if real then
					size, shift = real * mesh.Scale, mesh.Offset
				end
			end
			local off = weld.C1 * weld.C0:Inverse() * CFrame.new(shift)
			local half = (math.abs(off.RightVector.Y) * size.X + math.abs(off.UpVector.Y) * size.Y + math.abs(off.LookVector.Y) * size.Z) / 2
			top = math.max(top, off.Position.Y + half)
		end
	end
	return top
end

-- (2 Jan 2027) the clothes of his job and rank, as server/WorkWear puts them on him on foot
local function dress(rig: Model, userId: number)
	local player = Players:GetPlayerByUserId(userId)
	local W = if player then WorkData.Wear[player:GetAttribute("RankJob") :: any] else nil
	local rank = if player then player:GetAttribute("DeptRank") else nil
	local look = if W then WorkData.clothes(W, rank) else nil
	if not look or look.shirt == 0 or look.pants == 0 then
		return
	end
	for _, x in rig:GetChildren() do
		if x:IsA("Shirt") or x:IsA("Pants") or x:IsA("ShirtGraphic") then
			x:Destroy()
		end
	end
	local shirt, pants = Instance.new("Shirt"), Instance.new("Pants")
	shirt.ShirtTemplate, pants.PantsTemplate = "rbxassetid://" .. look.shirt, "rbxassetid://" .. look.pants
	shirt.Parent, pants.Parent = rig, rig
	rig:SetAttribute("Gear", if W.gear then rank or 1 else nil)
end
local IN_CAR = { Vest = true, Scarf = true, Glasses = true } -- (a hat goes through the roof, a belt and a holster through the seat)

-- an avatar as an R6 model (yields; nil when Roblox's avatar service is down)
function DriverBody.rig(userId: number): Model?
	for attempt = 1, 3 do
		local ok, rig = pcall(function()
			local look = descriptions[userId]
			if not look then
				look = Players:GetHumanoidDescriptionFromUserId(userId)
				-- hair and face stay; a hat would come through the roof, a cape or a sword through the seat
				look.HatAccessory, look.BackAccessory, look.ShouldersAccessory = "", "", ""
				look.FrontAccessory, look.WaistAccessory, look.NeckAccessory = "", "", ""
				descriptions[userId] = look
			end
			return Players:CreateHumanoidModelFromDescription(descriptions[userId], Enum.HumanoidRigType.R6)
		end)
		if ok then
			rig:SetAttribute("HairTop", hairTop(rig))
			dress(rig, userId)
			return rig
		end
		task.wait(attempt)
	end
	-- no avatar (a Studio test player, or the service is down): the plain default one
	local ok, rig = pcall(function()
		return Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R6)
	end)
	return if ok then rig else nil
end

-- Seats the rig: strips it to what can be seen in a car and works out where each piece sits. The arms are left to the caller.
function DriverBody.seat(rig: Model, model: Model): Body?
	local eye = (model:GetAttribute("Eye") :: Vector3?) or Vector3.new(-1.3, 1, 0)
	local head, torso = rig:FindFirstChild("Head") :: BasePart?, rig:FindFirstChild("Torso") :: BasePart?
	if not head or not torso then
		return nil
	end
	rig:ScaleTo(SCALE)
	local hum = rig:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.PlatformStand = true
	end
	-- a low roof pushes the driver down in the seat. The root is at half the car's height, but the drawn roof slopes: over the
	-- driver's head it is up to 0.35 lower than the car's full height (shared/RoofLine, measured on every car, 27 Dec)
	local at = eye + HEAD
	local id = model:GetAttribute("CarId")
	local roof = (type(id) == "string" and RoofLine[Cars.modelOf(id)]) or ((model:GetAttribute("Height") :: number?) or 99) / 2
	local clear = ((rig:GetAttribute("HairTop") :: number?) or 0.95) * SCALE + ROOF_GAP
	local headCF = CFrame.new(at.X, math.max(math.min(at.Y, roof - clear), at.Y - LOWEST), at.Z)
	local neck = headCF.Position - Vector3.new(0, 0.5 * SCALE, 0)
	local torsoCF = CFrame.new(neck) * CFrame.Angles(RECLINE, 0, 0) * CFrame.new(0, -SCALE, 0)
	local hip = (torsoCF * CFrame.new(0, -SCALE, 0)).Position + Vector3.new(0, 0.42 * SCALE, 0)
	local body: Body = {
		rig = rig, parts = {}, offs = {}, cfs = {}, faces = {}, settle = SETTLE, car = model,
		shoulderL = (torsoCF * CFrame.new(-SCALE - DriverBody.ARM * 0.45, SCALE * 0.72, 0)).Position,
		shoulderR = (torsoCF * CFrame.new(SCALE + DriverBody.ARM * 0.45, SCALE * 0.72, 0)).Position,
	}
	local function add(p: BasePart, cf: CFrame)
		table.insert(body.parts, p)
		table.insert(body.offs, cf)
		table.insert(body.cfs, cf)
	end
	add(head, headCF)
	add(torso, torsoCF)
	for name, x in { ["Left Leg"] = -0.48, ["Right Leg"] = 0.48 } do
		local leg = rig:FindFirstChild(name) :: BasePart?
		if leg then
			leg.Size *= Vector3.new(0.94, 1, 0.94) -- (as wide as the torso its sides would flicker)
			add(leg, CFrame.new(hip + Vector3.new(x * SCALE, 0, 0)) * CFrame.Angles(LEGS, 0, 0) * CFrame.new(0, -SCALE, 0))
		end
	end
	for _, acc in rig:GetChildren() do
		if acc:IsA("Accessory") then
			local handle = acc:FindFirstChild("Handle") :: BasePart?
			local weld = if handle then handle:FindFirstChildWhichIsA("Weld") else nil
			local off = if weld and weld.Part1 == head then weld.C1 * weld.C0:Inverse() else nil
			if handle and off then
				add(handle, headCF * off)
			else
				acc:Destroy()
			end
		end
	end
	local gear = rig:GetAttribute("Gear")
	for _, x in if type(gear) == "number" then Outfits.pieces(rig, gear) or {} else {} do
		if IN_CAR[x.part.Name] and (x.to == head or x.to == torso) then
			x.part.Parent = rig
			-- (without the hat's brim over them the glasses sat under his eyes)
			local lift = CFrame.new(0, if x.part.Name == "Glasses" then 0.16 * SCALE else 0, 0)
			add(x.part, (if x.to == head then headCF else torsoCF) * lift * x.at)
		else
			x.part:Destroy()
		end
	end
	for _, d in rig:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.CastShadow = false
			d.CFrame = CFrame.new(0, 20000, 0)
		elseif d:IsA("Decal") then
			table.insert(body.faces, d)
		elseif d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Sound") or d:IsA("ParticleEmitter") then
			d:Destroy()
		end
	end
	local rp = rig:FindFirstChild("HumanoidRootPart") :: BasePart?
	if rp then
		rp.Transparency = 1
	end
	return body
end

-- every frame, after the car has moved
function DriverBody.place(body: Body, root: CFrame, hidden: boolean)
	hidden = hidden or (body.car ~= nil and body.car:GetAttribute("DriverOut") == true)
	if hidden ~= (body.hidden == true) then
		body.hidden = hidden
		local t = if hidden then 1 else 0
		for _, p in body.parts do
			p.LocalTransparencyModifier = t
		end
		for _, f in body.faces do
			f.LocalTransparencyModifier = t
		end
	end
	for i = 1, 2 do -- head and torso (see the top)
		if body.parts[i].CanCollide then
			body.parts[i].CanCollide = false
			body.settle = math.max(body.settle, 10)
			body.parts[i].CFrame = CFrame.new(0, 20000, 0)
		end
	end
	body.settle -= 1
	if hidden or body.settle > 0 then
		return
	end
	local cfs = body.cfs
	for i, off in body.offs do
		cfs[i] = root * off
	end
	workspace:BulkMoveTo(body.parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

-- a straight arm from the shoulder to the hand on the wheel (Driving's own arms do the same in Render)
local ALONG = CFrame.Angles(math.pi / 2, 0, 0)

type Other = { body: Body?, armL: BasePart?, armR: BasePart?, busy: boolean, steer: number }
local others: { [Model]: Other } = {}

local function drop(model: Model)
	local o = others[model]
	others[model] = nil
	if o and o.body then
		o.body.rig:Destroy()
	end
end

-- its owner is in it: a player on foot has a character, a driver has none
local function driverOf(model: Model): Player?
	local id = model:GetAttribute("Owner")
	local pl = if type(id) == "number" then Players:GetPlayerByUserId(id) else nil
	return if pl and pl ~= Players.LocalPlayer and not pl.Character then pl else nil
end

local function wants(model: Instance, camPos: Vector3, far: number): number?
	if not model:IsA("Model") or not model.PrimaryPart or not model:GetAttribute("ArmsFitted") or not driverOf(model) then
		return nil
	end
	local d = (model.PrimaryPart.Position - camPos).Magnitude
	return if d < far then d else nil
end

local function make(model: Model)
	local o: Other = { busy = true, steer = 0 }
	others[model] = o
	task.spawn(function()
		local owner = driverOf(model)
		local rig = if owner then DriverBody.rig(owner.UserId) else nil
		if not rig or others[model] ~= o then
			if rig then
				rig:Destroy()
			end
			if others[model] == o then
				others[model] = nil
			end
			return
		end
		local body = DriverBody.seat(rig, model)
		if not body then
			rig:Destroy()
			others[model] = nil
			return
		end
		o.armL, o.armR = rig:FindFirstChild("Left Arm") :: BasePart?, rig:FindFirstChild("Right Arm") :: BasePart?
		for _, a in { o.armL, o.armR } do
			if a then
				table.insert(body.parts, a)
				table.insert(body.offs, CFrame.identity)
				table.insert(body.cfs, CFrame.identity)
			end
		end
		rig.Parent = workspace.CurrentCamera
		o.body, o.busy = body, false
	end)
end

local function pose(model: Model, o: Other, dt: number)
	local body, root = o.body, model.PrimaryPart
	local mount = model:GetAttribute("SteerMount") :: CFrame?
	if not body or not root or not mount then
		return
	end
	local want = -((model:GetAttribute("Steer") :: number?) or 0) * 0.9
	o.steer += (want - o.steer) * math.min(1, dt * 8)
	local wheel = mount * CFrame.Angles(0, 0, o.steer)
	for side, arm in { L = o.armL, R = o.armR } do
		local grip = model:GetAttribute("Grip" .. side) :: Vector3?
		local i = if arm then table.find(body.parts, arm) else nil
		if arm and grip and i then
			local from = if side == "L" then body.shoulderL else body.shoulderR
			local hand = (wheel * CFrame.new(grip)).Position
			local tip = hand + (hand - from).Unit * 0.2
			local len = (tip - from).Magnitude
			if math.abs(arm.Size.Y - len) > 0.03 then
				arm.Size = Vector3.new(DriverBody.ARM, len, DriverBody.ARM)
			end
			body.offs[i] = CFrame.lookAt((from + tip) / 2, tip) * ALONG
		end
	end
	DriverBody.place(body, root.CFrame, false)
end

-- other players' drivers: who is near is looked up twice a second, the near ones move every frame
function DriverBody.start()
	local look = 0
	RunService.RenderStepped:Connect(function(dt)
		look -= dt
		local cam = workspace.CurrentCamera
		if look <= 0 and cam then
			look = 0.5
			local folder = workspace:FindFirstChild("PlayerCars")
			local camPos = cam.CFrame.Position
			local far, most = if LowEnd.on then NEAR_LOW else NEAR, if LowEnd.on then MOST_LOW else MOST
			local near: { { m: Model, d: number } } = {}
			for _, m in if folder then folder:GetChildren() else {} do
				-- (a driver already there stays a little longer, so nobody blinks in and out at the edge)
				local d = wants(m, camPos, if others[m :: Model] then far * 1.25 else far)
				if d then
					table.insert(near, { m = m :: Model, d = d })
				end
			end
			table.sort(near, function(a, b)
				return a.d < b.d
			end)
			local keep: { [Model]: boolean } = {}
			for i = 1, math.min(most, #near) do
				keep[near[i].m] = true
			end
			for m in others do
				if not keep[m] then
					drop(m)
				end
			end
			for m in keep do
				if not others[m] then
					make(m)
				end
			end
		end
		for m, o in others do
			if not o.busy then
				pose(m, o, dt)
			end
		end
	end)
end

return DriverBody
