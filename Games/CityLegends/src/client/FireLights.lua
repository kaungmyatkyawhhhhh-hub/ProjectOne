--!strict
--[[
	FireLights (client, 2 Jan 2027): the beacons and the siren of every fire car near you, as client/Police.lua does it for a patrol car.
	The server says when (the car's attribute Siren, server/Work.lua): only while the crew drives to a call.
	The model's own parts Beacon_BarL / R and Beacon_RearL / R change material and colour, left and right in turn, 2.5 times a second
	= under 3, safe for eyes. No new part, so nothing can flicker. One light without shadows at most, on the nearest car; none on a weak phone.
	The old red van (no model yet) has no beacons: it has the siren only.
]]
local Players = game:GetService("Players")
local JobRules = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("JobRules"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local CarLamps = require(script.Parent:WaitForChild("CarLamps"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd")) :: any

local player = Players.LocalPlayer
local FireLights = {}

local ON, OFF = Color3.fromRGB(255, 34, 26), Color3.fromRGB(96, 10, 10) -- (OFF = the colour the parts have in the model, FireCars36.luau)
local STEP = 0.2 -- two steps = one flash of each side
local GLOW_FROM = 160 -- studs: the light on the road only this near
local SIDE = { Beacon_BarL = 1, Beacon_RearL = 1, Beacon_BarR = 2, Beacon_RearR = 2 }

type Car = { on: boolean, odd: boolean, skin: Instance?, lookAt: number, parts: { { BasePart } }, siren: Sound? }
local cars: { [Model]: Car } = {}
local glow: PointLight? = nil
local phase = false

local function paint(c: Car, left: boolean, right: boolean)
	for i, lit in { left, right } do
		for _, p in c.parts[i] do
			p.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
			p.Color = if lit then ON else OFF
		end
	end
end

-- the beacons of the body it wears now (each client puts the body on itself, and again after a change)
local function find(model: Model, c: Car)
	local skin = model:FindFirstChild("Skin")
	local first = c.parts[1][1] or c.parts[2][1]
	if skin == c.skin and first and first:IsDescendantOf(model) then
		return
	end
	if skin == c.skin and os.clock() < c.lookAt then
		return
	end
	c.skin, c.lookAt, c.parts = skin, os.clock() + 2, { {}, {} }
	for _, d in if skin then skin:GetDescendants() else {} do
		local i = SIDE[tostring(d:GetAttribute("SrcName"))]
		if i and d:IsA("BasePart") then
			table.insert(c.parts[i], d)
		end
	end
end

local function siren(model: Model, c: Car, on: boolean)
	local s = c.siren
	if on and not (s and s.Parent) then
		local root = model.PrimaryPart
		local id = Audio.pickCustom("Siren") -- (the patrol car's, until a fire engine's own recording is chosen)
		if root and id then
			local new = Instance.new("Sound")
			new.Name = "Siren"
			new.SoundId = id
			new.Looped = true
			new.Volume = if model.Name == player.Name then 0.25 else 0.5
			new.RollOffMinDistance = 30
			new.RollOffMaxDistance = 600
			new.Parent = root
			s, c.siren = new, new
		end
	end
	if s and s.Playing ~= on then
		s.Playing = on
	end
end

local function light(model: Model?, red: number)
	local root = model and model.PrimaryPart
	if not root then
		if glow then
			glow.Enabled = false
		end
		return
	end
	local l = glow
	if not (l and l.Parent and l.Parent.Parent == root) then
		if l and l.Parent then
			l.Parent:Destroy()
		end
		local at = Instance.new("Attachment")
		at.Name = "FireGlow"
		at.Parent = root
		local new = Instance.new("PointLight")
		new.Name, new.Color, new.Range, new.Shadows = "FireGlow", ON, 22, false
		new.Parent = at
		l, glow = new, new
	end
	local lamp = l :: PointLight
	local spot = lamp.Parent :: Attachment -- (beside the car, on the side that is lit: on the road, not in the cabin)
	spot.Position = Vector3.new(if red == 1 then -6 else 6, root.Size.Y / 2, 0)
	lamp.Brightness = 3 * (0.25 + 0.75 * CarLamps.night())
	lamp.Enabled = true
end

function FireLights.step()
	phase = not phase
	local folder = workspace:FindFirstChild("PlayerCars")
	local eye = workspace.CurrentCamera.CFrame.Position
	local near: Model?, nearD, nearSide = nil, GLOW_FROM, 1
	for _, m in if folder then folder:GetChildren() else {} do
		if m:IsA("Model") and m:GetAttribute("JobCar") == "fire" then
			local on = JobRules.beacons(m)
			local c = cars[m]
			if not c and on then
				c = { on = false, odd = math.random() < 0.5, skin = nil, lookAt = 0, parts = { {}, {} }, siren = nil } -- (each car on its own beat)
				cars[m] = c
			end
			if c and (on or c.on) then
				find(m, c)
				local left = phase ~= c.odd
				paint(c, on and left, on and not left)
				siren(m, c, on and m:GetAttribute("Siren") == true) -- (by the switch: the lights alone)
				c.on = on
				local root = m.PrimaryPart
				local d = if on and root and c.parts[1][1] then (root.Position - eye).Magnitude else math.huge
				if d < nearD then
					near, nearD, nearSide = m, d, if left then 1 else 2
				end
			end
		end
	end
	for m in cars do
		if m.Parent == nil then
			cars[m] = nil
		end
	end
	-- (the lamp has no shadow: from the driver's seat it painted the whole cab red)
	light(if LowEnd.on or (near and near.Name == player.Name and player:GetAttribute("DriverView")) then nil else near, nearSide)
end

function FireLights.init()
	task.spawn(function()
		while true do
			task.wait(STEP)
			local ok, err = pcall(FireLights.step)
			if not ok then
				warn("[CityLegends] FireLights:", err)
				task.wait(5)
			end
		end
	end)
end

return FireLights
