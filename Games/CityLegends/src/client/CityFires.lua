--!strict
--[[
	CityFires (client, 2 Jan 2027, owner: "they can just see where there is fire happening rn"): the fires of the city for everybody who
	comes by (server/WorkCalls keeps them in ReplicatedStorage.CityCalls): flames, a tall column of smoke you see from two streets away,
	one sound. The firefighter's own one is drawn flame by flame in WorkFlames: here only its smoke. Looked at once a second, nothing far away exists.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Flames = require(script.Parent:WaitForChild("WorkFlames")) :: any
local Pad = require(script.Parent:WaitForChild("WorkPad")) :: any

local CityFires = {}
local SEE, LOUD = 900, 160 -- studs
type Look = { part: BasePart, fire: ParticleEmitter, lamp: PointLight, sound: Sound?, hp: number }
local seen: { [Instance]: Look } = {}

local function keys(list: { { number } }): NumberSequence
	local k = {}
	for i, p in list do
		k[i] = NumberSequenceKeypoint.new(p[1], p[2])
	end
	return NumberSequence.new(k)
end

local function burn(at: Vector3): Look
	local p = Instance.new("Part")
	p.Name, p.Transparency, p.Size, p.CFrame = "CityFire", 1, Vector3.new(7, 0.2, 7), CFrame.new(at + Vector3.new(0, 0.3, 0))
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	local f = Instance.new("ParticleEmitter")
	f.Texture, f.LightEmission, f.LightInfluence = "rbxasset://textures/particles/fire_main.dds", 0.45, 0
	f.Color, f.Brightness, f.Squash = Flames.HOT, 2.2, Flames.TALL
	f.Lifetime, f.Speed, f.SpreadAngle = NumberRange.new(0.5, 0.9), NumberRange.new(6, 10), Vector2.new(8, 8)
	f.Rotation, f.Size, f.Transparency = NumberRange.new(0, 360), Flames.size(1.4), Flames.THIN
	f.Rate = 40
	f.Parent = p
	local s = Instance.new("ParticleEmitter")
	s.Texture, s.Color = "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(Color3.fromRGB(48, 46, 45))
	s.Lifetime, s.Speed, s.SpreadAngle = NumberRange.new(6, 8), NumberRange.new(9, 13), Vector2.new(7, 7)
	s.Rotation, s.Size, s.Transparency = NumberRange.new(0, 360), NumberSequence.new(4, 20), keys({ { 0, 1 }, { 0.1, 0.3 }, { 0.5, 0.5 }, { 1, 1 } })
	s.Rate = 10
	s.Parent = p
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = Color3.fromRGB(255, 150, 70), 34, 1.5, false
	l.Parent = p
	p.Parent = workspace
	return { part = p, fire = f, lamp = l, sound = nil, hp = 1 }
end
local function out(node: Instance, look: Look)
	seen[node] = nil
	if look.sound then
		Pad.stop(look.sound)
	end
	look.lamp.Enabled = false
	for _, e in look.part:GetChildren() do
		if e:IsA("ParticleEmitter") then
			e.Enabled = false
		end
	end
	task.delay(8, look.part.Destroy, look.part) -- (the last smoke goes up)
end

function CityFires.step()
	local folder = ReplicatedStorage:FindFirstChild("CityCalls")
	local here = workspace.CurrentCamera.CFrame.Position
	for _, c in if folder then folder:GetChildren() else {} do
		local at, hp = c:GetAttribute("At"), c:GetAttribute("Hp")
		if c:GetAttribute("Job") == "fire" and typeof(at) == "Vector3" and type(hp) == "number" then
			local d = (at - here).Magnitude
			local look = seen[c]
			if d > SEE then
				if look then
					out(c, look)
				end
				continue
			end
			local l = look or burn(at)
			seen[c] = l
			local mine = Flames.pos == at -- (his own fire: WorkFlames has its flames, lamp and sound; the smoke shows him where)
			l.fire.Enabled, l.lamp.Enabled = not mine, not mine
			if l.hp ~= hp then
				l.hp, l.fire.Rate, l.lamp.Brightness = hp, 8 + 32 * hp, 0.3 + 1.2 * hp
			end
			if d < LOUD and not mine and not l.sound then
				l.sound = Pad.loop("WorkFire", 0.7, l.part)
			elseif (mine or d > LOUD * 1.2) and l.sound then
				Pad.stop(l.sound)
				l.sound = nil
			end
		end
	end
	for c, l in seen do
		if not c.Parent then
			out(c, l)
		end
	end
end

function CityFires.start()
	task.spawn(function()
		while true do
			CityFires.step()
			task.wait(1)
		end
	end)
end

return CityFires
