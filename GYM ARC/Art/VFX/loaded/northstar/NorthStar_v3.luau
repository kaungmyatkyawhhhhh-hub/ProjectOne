-- Shared.VFX.LiftKits.NorthStar. NORTH STAR lift beats, v3 "LOADED" (22 Dec 2026, lifting; vault GYM ARC/VFX direction.md).
-- v2 (15 Dec) was calm but generic: soft gold rings and glows (blind 6 to 6.5). v3 = one hard shape you can name in solid black:
--   REP      an 8-point compass star is STAMPED on the floor on the lockout frame (0.05 s hit, 0.03 s hold, 0.2 s the rays
--            pull back in), with 6 knurl chips. It grows over the set (rep 1 small, rep 8+ full size). 0.28 s in all.
--   RELEASE  (set end / CRITICAL) the star at full size and two broken plate arcs that slam in from outside, twist and LOCK
--            round it, like plates loaded on a bar; hold; the arcs break into chips. 0.7 s. 2 shapes, at most 16 chips.
-- One moment a frame: CRITICAL > set end > rep (they used to stack on rep 10). Sound is LiftFX's, on the same frame.
-- Reduced Motion: no chips, no light flash, no overshoot or twist. Low graphics and phones: half the chips, the shapes stay.
-- Pooled: parts are parked and reused, nothing is built per rep after the first few.
-- Meshes: GymAssets.NorthStarLift (Art/VFX/loaded/northstar/build_star8.py, Gemini sheet, IoU star .95 arc .97 chip .95).
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LIB = ReplicatedStorage:WaitForChild("GymAssets"):WaitForChild("NorthStarLift")
local C = Color3.fromHex
local LOOK = { -- colour, material
	Star_Edge = { C("2A1A08"), Enum.Material.SmoothPlastic }, Star_Gold = { C("FFC24A"), Enum.Material.SmoothPlastic },
	Star_Light = { C("F4FBFF"), Enum.Material.SmoothPlastic }, Star_Shade = { C("7CC4EE"), Enum.Material.SmoothPlastic },
	Star_Core = { C("FFFFFF"), Enum.Material.SmoothPlastic },
	Arc_Edge = { C("2A1A08"), Enum.Material.SmoothPlastic }, Arc_Gold = { C("FFC24A"), Enum.Material.SmoothPlastic },
	Arc_Core = { C("FFFBEA"), Enum.Material.SmoothPlastic },
	Chip = { C("FFC24A"), Enum.Material.SmoothPlastic },
}
local SETS = {
	Star = { "Star_Edge", "Star_Gold", "Star_Light", "Star_Shade", "Star_Core" },
	Arc = { "Arc_Edge", "Arc_Gold", "Arc_Core" },
	Chip = { "Chip" },
}
local STAR_R, ARC_R = 1.14, 1.56 -- outer radius of the meshes at scale 1
local PARK = CFrame.new(0, 6000, 0) -- (far above the map: below it, the kill height could eat the pool)
local FLASH_GAP = 0.5 -- at most 2 light flashes a second

local Kit = {}
Kit.RepTime, Kit.ReleaseTime, Kit.BuildReps = 0.28, 0.7, 8

task.spawn(function() game:GetService("ContentProvider"):PreloadAsync(LIB:GetChildren()) end) -- (the first stamp drew late in Play)

---------------------------------------------------------------- pool
local free = { Star = {}, Arc = {}, Chip = {} }
local function take(kind: string, folder: Instance)
	local rig = table.remove(free[kind])
	while rig and not rig.parts[1].Parent do rig = table.remove(free[kind]) end
	if rig then return rig end
	rig = { kind = kind, parts = {}, size = {}, at = {} }
	for i, name in ipairs(SETS[kind]) do
		local src = LIB:FindFirstChild(name)
		if not src then return nil end
		local p = src:Clone()
		p.Name = "NS_" .. name
		p.Color, p.Material = LOOK[name][1], LOOK[name][2]
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.CFrame, p.Parent = PARK, folder
		rig.parts[i], rig.size[i], rig.at[i] = p, src.Size, src:GetAttribute("Offset") or Vector3.zero
	end
	return rig
end
local function give(rig)
	for _, p in rig.parts do p.CFrame = PARK end
	table.insert(free[rig.kind], rig)
end
-- wide = scale across the floor, tall = scale off the floor, fade 0 (solid) .. 1 (gone)
local function pose(rig, cf: CFrame, wide: number, tall: number, fade: number)
	local k = Vector3.new(math.max(wide, 0.01), math.max(tall, 0.01), math.max(wide, 0.01))
	for i, p in rig.parts do
		p.Size = rig.size[i] * k
		p.Transparency = fade
		p.CFrame = cf * CFrame.new(rig.at[i] * k)
	end
end

---------------------------------------------------------------- one updater
local live, conn = {}, nil
local function tick()
	local now = os.clock()
	for i = #live, 1, -1 do
		local e = live[i]
		local t = (now - e.t0) * e.speed
		if t >= e.dur then
			give(e.rig)
			table.remove(live, i)
		elseif t >= 0 then
			e.update(e.rig, t)
		end
	end
	if #live == 0 and conn then conn:Disconnect() conn = nil end
end
local function run(kind, folder, dur, speed, delay, update)
	local rig = take(kind, folder)
	if not rig then return end
	table.insert(live, { rig = rig, t0 = os.clock() + (delay or 0) / speed, dur = dur, speed = speed, update = update })
	if not conn then conn = RunService.RenderStepped:Connect(tick) end
end
local function clamp01(x) return math.clamp(x, 0, 1) end
local function out5(x) return 1 - (1 - clamp01(x)) ^ 5 end -- Quint out
local function in2(x) return clamp01(x) ^ 2 end -- Quad in

---------------------------------------------------------------- pieces
-- hit (0 .. 0.05 s, 10% over), hold, then the rays pull back into the core
local function star(folder, ground, turn, radius, dur, hold, calm, speed)
	local k = radius / STAR_R
	local low = k * 0.4 -- (Play, 22 Dec) at full height the ridge buried the lifter's toes
	run("Star", folder, dur, speed, 0, function(rig, t)
		local leave = in2((t - hold) / (dur - hold))
		local s = if calm then 1 elseif t < 0.05 then 0.5 + 0.6 * out5(t / 0.05) elseif t < 0.09 then 1.1 - 0.1 * (t - 0.05) / 0.04 else 1
		pose(rig, CFrame.new(ground) * turn, k * s * (if calm then 1 else 1 - 0.75 * leave), low * (1 - 0.6 * leave), if calm then leave else in2((leave - 0.45) / 0.55))
	end)
end
-- a broken plate arc: from 1.7x out, slams to 0.95x, settles at 1 and twists 24 degrees into the lock
local function arc(folder, ground, turn, side, radius, dur, calm, speed)
	local k = radius / ARC_R
	run("Arc", folder, dur, speed, 0, function(rig, t)
		local x = out5(t / 0.08)
		local leave = in2((t - 0.22) / (dur - 0.22))
		local s = if calm then 1 elseif t < 0.08 then 1.7 - 0.75 * x elseif t < 0.13 then 0.95 + 0.05 * (t - 0.08) / 0.05 else 1
		local twist = if calm then 0 else math.rad(-24 * (1 - x) + 10 * leave)
		pose(rig, CFrame.new(ground) * turn * CFrame.Angles(0, side + twist, 0), k * s, k * (1 - 0.9 * leave), if calm then leave else math.max(1 - clamp01(t / 0.03), in2((leave - 0.4) / 0.6)))
	end)
end
-- knurl chips: thrown low and outward from a ring of radius r, tumbling, shrinking as they land (never above the waist)
local function chips(folder, ground, n, r, size, throw, dur, speed, delay)
	for i = 1, n do
		local a = (i + math.random() * 0.6) / n * math.pi * 2
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local out, up = throw * (0.8 + math.random() * 0.4), throw * (0.55 + math.random() * 0.3)
		local spin, k = Vector3.new(math.random(-9, 9), math.random(-9, 9), math.random(-9, 9)), size * (0.8 + math.random() * 0.4)
		run("Chip", folder, dur, speed, delay, function(rig, t)
			local x = t / dur
			local y = up * x * 1.6 * (1 - x)
			pose(rig, CFrame.new(ground + dir * (r + out * out5(x * 0.6)) + Vector3.new(0, 0.25 + y, 0)) * CFrame.Angles(spin.X * x, a + spin.Y * x, spin.Z * x), k * (1 - in2(x)), k * (1 - in2(x)), 0)
		end)
	end
end

local lastFlash = -1
-- the wearer's NorthStarFX body light: a short lift and settle, at most 2 a second
local function lightPulse(character, amount: number, dur: number)
	if os.clock() - lastFlash < FLASH_GAP then return end
	local folder, light = workspace:FindFirstChild("AuraLocal"), nil
	for _, rig in ipairs(folder and folder:GetChildren() or {}) do
		if rig.Name == "NorthStarAura" and rig:GetAttribute("Owner") == character.Name then
			local body = rig:FindFirstChild("NS_Body")
			light = body and body:FindFirstChildOfClass("PointLight")
			break
		end
	end
	if not light then return end
	lastFlash = os.clock()
	local base = light:GetAttribute("NSBase") or light.Brightness
	light:SetAttribute("NSBase", base)
	task.spawn(function()
		local t0 = os.clock()
		while light.Parent and os.clock() - t0 < dur do
			light.Brightness = base + amount * (1 - (os.clock() - t0) / dur) ^ 2
			RunService.RenderStepped:Wait()
		end
		if light.Parent then light.Brightness = base end
	end)
end

-- phones and graphics 1 to 3 throw half the chips
local function chipShare(): number
	local ok, level = pcall(function() return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value end)
	if ok and level >= 1 and level <= 3 then return 0.5 end
	return if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then 0.5 else 1
end
-- the star's long ray points away from the camera, so it reads the same from every seat
local function facing(ground: Vector3): CFrame
	local camera = workspace.CurrentCamera
	local d = camera and (ground - camera.CFrame.Position) or Vector3.zAxis
	return CFrame.Angles(0, math.atan2(-d.X, -d.Z), 0)
end

---------------------------------------------------------------- moments
-- the floor point midway between the feet (floorAt gives the lower foot: off-centre on a bench)
local function middle(character, api): Vector3?
	local ground = api.floorAt(character)
	local l, r = character:FindFirstChild("LeftFoot"), character:FindFirstChild("RightFoot")
	if not (ground and l and r) then return ground end
	local m = (l.Position + r.Position) / 2
	return Vector3.new(m.X, ground.Y, m.Z)
end
local streak = setmetatable({}, { __mode = "k" }) -- reps in this set (a 5 s gap or the set's end starts over)
local function nextRep(character): number
	local s, now = streak[character], os.clock()
	if not s or now - s.last > 5 then s = { n = 0, last = now } streak[character] = s end
	s.n += 1
	s.last = now
	return s.n
end

local PLAY = {}
PLAY[1] = function(character, api, mine) -- rep
	local ground = middle(character, api)
	if not ground then return end
	local calm, k, speed = api.look()
	local s = api.bodyScale(character) * k
	local build = clamp01((nextRep(character) - 1) / (Kit.BuildReps - 1)) -- 0 on rep 1 .. 1 on rep 8+
	local radius = (2.5 + 0.9 * build) * s
	ground += Vector3.new(0, 0.05, 0)
	star(api.folder(), ground, facing(ground), radius, Kit.RepTime, 0.08, calm, speed)
	if calm then return end
	chips(api.folder(), ground, math.ceil(6 * chipShare()), radius * 0.55, 0.32 * s, 2.6 * s, Kit.RepTime, speed)
	lightPulse(character, 0.5 + 0.7 * build, 0.25)
end
local function release(character, api, mine, big)
	local ground = middle(character, api)
	if not ground then return end
	local calm, k, speed = api.look()
	local s = api.bodyScale(character) * k
	local folder, radius = api.folder(), (big and 5 or 4.4) * s
	ground += Vector3.new(0, 0.05, 0)
	local turn = facing(ground)
	star(folder, ground, turn, radius * 0.76, Kit.ReleaseTime, 0.24, calm, speed)
	arc(folder, ground, turn, 0, radius, Kit.ReleaseTime, calm, speed)
	arc(folder, ground, turn, math.pi, radius, Kit.ReleaseTime, calm, speed)
	if calm then return end
	local share = chipShare() * (if mine then 1 else 0.5)
	chips(folder, ground, math.ceil((big and 8 or 6) * share), radius * 0.95, 0.42 * s, 3.4 * s, 0.42, speed, 0.07) -- the lock throws chips
	chips(folder, ground, math.ceil((big and 8 or 6) * share), radius * 0.8, 0.32 * s, 1.6 * s, 0.36, speed, 0.34) -- the arcs break up
	if mine then lightPulse(character, big and 2.2 or 1.6, 0.5) end
end
PLAY[2] = function(character, api, mine) release(character, api, mine, false) streak[character] = nil end -- set end
PLAY[3] = function(character, api, mine) release(character, api, mine, true) end -- CRITICAL

-- several moments can land on one frame (rep 10 that is also a CRITICAL): only the biggest one plays
local pending = setmetatable({}, { __mode = "k" })
local function ask(character, api, mine, rank)
	local p = pending[character]
	if p then
		p.ended = p.ended or rank == 2
		if rank > p.rank then p.rank = rank end
		return
	end
	p = { rank = rank, ended = rank == 2 }
	pending[character] = p
	task.defer(function()
		pending[character] = nil
		if not character.Parent then return end
		PLAY[p.rank](character, api, mine)
		if p.ended then streak[character] = nil end
	end)
end

function Kit.Rep(character, set, api)
	ask(character, api, true, 1)
	return true -- the default rep pop never plays under it
end
function Kit.Critical(character, set, api, isLocal)
	ask(character, api, isLocal ~= false, 3)
	return true
end
function Kit.Finish(character, set, api)
	ask(character, api, character == (Players.LocalPlayer and Players.LocalPlayer.Character), 2)
	return true -- no emblem pop
end

return Kit
