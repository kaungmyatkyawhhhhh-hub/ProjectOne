-- Shared.VFX.LiftKits.NorthStar. NORTH STAR lift beats, v2 (15 Dec 2026, north-star-lift).
-- Owner, 15 Dec: "we need to redo the north star aura lifting vfx, theyre overstimulating and dont feel satisfying and it
-- looks like we overdid it in a bad quality way". v1 (8 Dec, "bigger and flashier") stacked a star flash, a flare sprite,
-- a floor ring, 6 spark streaks, the wings burst, the compass UNLEASH every 2.5 s and the serpent surge on EVERY rep,
-- plus a crack, spikes and an emblem. v2 = quality over quantity, 3 layers in all:
--   1 IDLE     NorthStarFX alone (soft glints + body light + floor glow + the resting compass / serpent). Nothing here
--              wakes them: no Big.FireRep / Burst / FireCrit, so the compass stays in idle and the serpent rests.
--   2 REP      ONE crisp beat on the lockout frame: a thin gold ring snaps out on the floor under the lifter
--              (0 -> full in 0.25 s, ease-out, then gone) + the body light ticks up. It builds over the set: rep 1 is
--              small and soft, rep 8+ is full size and brighter. Nothing between reps.
--   3 RELEASE  the set's last rep (LiftFX.Steam -> Kit.Finish) and a CRITICAL (Kit.Critical): one clean release, a
--              warm floor bloom, 2 rings (gold, then pale ice 0.08 s later, 1.25x wider), 8 gold sparks that arc out low
--              and fall, the body light flashes. 0.7 s. No crack, spikes, emblem, flare card or camera kick.
-- Rules: all on the floor or low around the legs (never over the face, the bar or the HUD), vector rings (SurfaceGui
-- circles: no pixelated flipbooks), LightInfluence 0 at 15%+ transparency (no white blowout under the bloom).
-- Others: Rep plays only for yourself (MachineClient); others' release has half the sparks and one ring.
-- Reduced Motion (LiftFX look()): smaller, slower. Overstim kid sim: vault Calc/northstar_lift_overstim.py (v1 5 flashes/s FAIL, v2 2).
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Big = require(ReplicatedStorage.Shared.VFX:WaitForChild("NorthStarBig")) -- (only its Spark mesh piece)
local IMAGES = (function()
	local ok, fx = pcall(require, ReplicatedStorage.Shared.VFX:WaitForChild("NorthStarFX"))
	return ok and fx.Images or {}
end)()
local RING = IMAGES.ground or ""
local SIGIL = IMAGES.sigil or "" -- the North Star 8-point floor sigil (our own texture)
local BLOOM = "rbxassetid://" .. tostring((function()
	local ok, fx = pcall(require, ReplicatedStorage.Shared.VFX:WaitForChild("NorthStarFX"))
	local img = ok and fx.Images and fx.Images.bloom
	return img and string.match(img, "%d+") or "0"
end)())

local GOLD = Color3.fromHex("FFD078") -- champagne gold (blind review 15 Dec)
local ICE = Color3.fromHex("B5E8FF") -- crystalline ice
local WARM = Color3.fromHex("FFB347")

local Kit = {}
Kit.RepTime = 0.25 -- the rep beat's snap
Kit.ReleaseTime = 0.7
Kit.BuildReps = 8 -- reps to reach the full beat

local live, conn = {}, nil
local function tick()
	local now = os.clock()
	for i = #live, 1, -1 do
		local e = live[i]
		local t = (now - e.t0) * e.speed
		if t < 0 then continue end
		if t >= e.dur then
			e.root:Destroy()
			table.remove(live, i)
			continue
		end
		e.update(t, e)
	end
	if #live == 0 and conn then conn:Disconnect() conn = nil end
end
local function run(e)
	e.t0, e.speed = os.clock() + (e.delay or 0), e.speed or 1
	table.insert(live, e)
	if not conn then conn = RunService.RenderStepped:Connect(tick) end
end
local function easeOut(x) x = math.clamp(x, 0, 1) return 1 - (1 - x) ^ 3 end

-- reps in this set, per character (a 5 s gap or the set's end starts over)
local streak = setmetatable({}, { __mode = "k" })
local function nextRep(character): number
	local s = streak[character]
	local now = os.clock()
	if not s or now - s.last > 5 then s = { n = 0, last = now } streak[character] = s end
	s.n += 1
	s.last = now
	return s.n
end

-- a flat, invisible floor plate with a SurfaceGui canvas (vector rings stay crisp at any size)
local function plate(folder, ground: Vector3, diameter: number)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Transparency = "NS_Beat", Vector3.new(diameter, 0.05, diameter), 1
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.CFrame = CFrame.new(ground + Vector3.new(0, 0.36, 0)) -- (just over NorthStarFX's floor glow at +0.3) * CFrame.Angles(0, math.random() * 6.28, 0)
	local sg = Instance.new("SurfaceGui")
	sg.Face, sg.LightInfluence, sg.Brightness, sg.AlwaysOnTop = Enum.NormalId.Top, 0, 1, false
	sg.SizingMode, sg.CanvasSize = Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(512, 512) -- (no ZOffset: it hid the plate)
	sg.Adornee, sg.Parent = p, p
	p.Parent = folder
	return p, sg
end

-- one ring: the aura's own soft ring texture (NorthStarFX.Images.ground, a clean radial ring, no flipbook), grows to the
-- plate's edge with an ease-out and fades; peak = 0 (solid) .. 1 (gone)
local function ring(folder, ground, diameter, color, peak, dur, speed, delay)
	local p, sg = plate(folder, ground, diameter)
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency, img.Image, img.ImageColor3, img.ImageTransparency = 1, RING, color, 1
	img.AnchorPoint, img.Position, img.Size, img.ZIndex = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0, 0), 2
	img.Parent = sg
	run({ root = p, dur = dur, speed = speed, delay = delay, update = function(t)
		local x = t / dur
		local r = 0.58 + 0.42 * easeOut(x * 1.6) -- fast first, 70% -> 120% of the beat size
		img.Size = UDim2.fromScale(r, r)
		img.ImageTransparency = peak + (1 - peak) * (x ^ 1.6)
	end })
end

local function bloom(folder, ground, diameter, dur, speed, color, strength)
	local p, sg = plate(folder, ground, diameter)
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency, img.Image, img.ImageColor3 = 1, BLOOM, color or WARM
	img.AnchorPoint, img.Position, img.Size, img.ZIndex = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1), 1
	img.ImageTransparency = 1
	img.Parent = sg
	run({ root = p, dur = dur, speed = speed, update = function(t)
		local x = t / dur
		local up = math.min(1, x / (if strength and strength > 0.6 then 0.08 else 0.15))
		img.ImageTransparency = 1 - (strength or 0.42) * up * (1 - x) ^ 1.3
		local s = 0.7 + 0.3 * easeOut(x)
		img.Size = UDim2.fromScale(s, s)
	end })
end

-- the ice sigil unfolds: scales 0.55 -> 1 with an ease-out, turns 30 deg, holds, then dissolves
local function sigil(folder, ground, diameter, dur, speed, delay)
	local p, sg = plate(folder, ground, diameter)
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency, img.Image, img.ImageColor3, img.ImageTransparency = 1, SIGIL, ICE, 1
	img.AnchorPoint, img.Position, img.Size, img.ZIndex = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.55, 0.55), 3
	img.Parent = sg
	run({ root = p, dur = dur, speed = speed, delay = delay, update = function(t)
		local x = t / dur
		local k = 0.55 + 0.45 * easeOut(math.min(1, x / 0.3))
		img.Size = UDim2.fromScale(k, k)
		img.Rotation = 25 * easeOut(x)
		img.ImageTransparency = if x < 0.12 then 1 - 0.8 * (x / 0.12) else 0.2 + 0.8 * math.max(0, (x - 0.5) / 0.5) ^ 1.4
	end })
end

-- gold sparks: the Big "Spark" streak mesh, launched low and outward, falling back (stays under the waist)
local function sparks(folder, at: Vector3, n: number, s: number, speed: number)
	for i = 1, n do
		local m = Instance.new("Model")
		m.Name = "NS_Spark"
		m.Parent = folder
		local pc = Big.Piece("Spark", m)
		if not pc then m:Destroy() return end
		local a = (i / n) * math.pi * 2 + math.random() * 0.4
		local dir = Vector3.new(math.cos(a), 0.55 + math.random() * 0.25, math.sin(a)).Unit
		local v = (7 + math.random() * 3) * s
		local dur = 0.5 + math.random() * 0.15
		run({ root = m, dur = dur, speed = speed, update = function(t)
			local vel = dir * v + Vector3.new(0, -22 * t, 0)
			local p = at + dir * v * t + Vector3.new(0, -11 * t * t, 0)
			local cf = CFrame.lookAt(p, p + vel) * CFrame.Angles(0, math.pi / 2, 0)
			workspace:BulkMoveTo(pc.parts, pc.pose(cf, s * 0.7 * (1 - 0.5 * t / dur), 0.85 * (1 - (t / dur) ^ 2)), Enum.BulkMoveMode.FireCFrameChanged)
		end })
	end
end

-- the wearer's NorthStarFX body light (NS_Body PointLight): a short lift and settle
local function lightPulse(character, amount: number, dur: number)
	-- NorthStarFX puts its rig in workspace.AuraLocal as "NorthStarAura" with attribute Owner = the character's name
	local folder = workspace:FindFirstChild("AuraLocal")
	local light
	for _, rig in ipairs(folder and folder:GetChildren() or {}) do
		if rig.Name == "NorthStarAura" and rig:GetAttribute("Owner") == character.Name then
			local body = rig:FindFirstChild("NS_Body")
			light = body and body:FindFirstChildOfClass("PointLight")
			break
		end
	end
	if not light then return end
	local base = light:GetAttribute("NSBase") or light.Brightness
	light:SetAttribute("NSBase", base)
	task.spawn(function()
		local t0 = os.clock()
		while light.Parent and os.clock() - t0 < dur do
			local x = (os.clock() - t0) / dur
			light.Brightness = base + amount * (1 - x) ^ 2
			RunService.RenderStepped:Wait()
		end
		if light.Parent then light.Brightness = base end
	end)
end

local function release(character, api, mine: boolean, big: boolean)
	local ground = api.floorAt(character)
	if not ground then return end
	local calm, k, speed = api.look()
	local s = api.bodyScale(character) * k
	local folder = api.folder()
	local D = (big and 13 or 11.5) * s
	bloom(folder, ground, D * 0.4, 0.14, speed, Color3.fromHex("FFF4D6"), 0.85) -- white-gold impact at the feet
	bloom(folder, ground, D * 0.8, Kit.ReleaseTime, speed, WARM, 0.32)
	ring(folder, ground, D, GOLD, 0.1, 0.4, speed, 0.05) -- the gold shockwave
	if not calm then sigil(folder, ground, D * 0.85, Kit.ReleaseTime - 0.1, speed, 0.1) end -- the ice North Star sigil
	sparks(folder, ground + Vector3.new(0, 0.6 * s, 0), if mine then (calm and 4 or 8) else 4, s, speed)
	if mine then lightPulse(character, big and 2.2 or 1.6, Kit.ReleaseTime) end
end

function Kit.Rep(character, set, api)
	local ground = api.floorAt(character)
	if not ground then return false end
	local calm, k, speed = api.look()
	local s = api.bodyScale(character) * k
	local n = nextRep(character)
	local build = math.clamp((n - 1) / (Kit.BuildReps - 1), 0, 1) -- 0 on rep 1 .. 1 on rep 8+
	local D = (7 + 1.4 * build) * s -- grows ~20% over the set
	bloom(api.folder(), ground, D * 0.3, 0.1, speed, Color3.fromHex("FFF4D6"), 0.5 + 0.2 * build) -- compressed white-gold impact
	ring(api.folder(), ground, D, GOLD, 0.5 - 0.2 * build, Kit.RepTime, speed, 0.03)
	if not calm then lightPulse(character, 0.5 + 0.7 * build, 0.3) end
	return true -- the default rep pop never plays under it
end

function Kit.Critical(character, set, api, isLocal)
	release(character, api, isLocal ~= false, true)
	return true -- (15 Dec) no star-crest crack / spikes / bits under it any more
end

function Kit.Finish(character, set, api)
	release(character, api, character == (Players.LocalPlayer and Players.LocalPlayer.Character), false)
	streak[character] = nil
	return true -- no emblem pop
end

return Kit
