-- Shared.VFX.LiftKits.NorthStar. NORTH STAR lift beats, v4.1 (22 Dec 2026, lifting; vault Art/VFX/loaded/northstar).
-- v2 (15 Dec) was calm but weightless and its release looked like a magic circle. v3 (solid star stamp) hit hard but tired
-- the eye and read as a floor sticker: it lost blind to v2. v4 = v2's see-through ring, plus WEIGHT:
--   REP      0.28 s: a dark press and a small white-gold hit under the feet on frame 0, the gold ring, chalk pushed out along
--            the floor. Builds over the set (rep 1 small, rep 8+ full).
--   RELEASE  0.7 s (set end, CRITICAL): the same hit, bigger, and the floor CRACKS in the shape of the North Star with light
--            coming through it; 8 gold sparks (4 for others). No tick ring, no polygon, no second bloom.
-- v4 beat v2 blind (Gemini 7 to 6, a fresh agent 6 to 4.5). v4.1 = their two shared complaints: the rep's chalk is half as
-- thick, and the crack runs outward, turns at random and cools to gold instead of standing still.
-- One moment a frame: CRITICAL > set end > rep. All on the floor or low round the legs: never over the face, bar or HUD.
-- Reduced Motion (LiftFX look()): smaller, slower, no chalk, the crack fades in at full size instead of snapping.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Big = require(ReplicatedStorage.Shared.VFX:WaitForChild("NorthStarBig")) -- (only its Spark mesh piece)
local IMAGES = (function()
	local ok, fx = pcall(require, ReplicatedStorage.Shared.VFX:WaitForChild("NorthStarFX"))
	return ok and fx.Images or {}
end)()
local RING = IMAGES.ground or ""
local BLOOM = "rbxassetid://" .. tostring((function()
	local ok, fx = pcall(require, ReplicatedStorage.Shared.VFX:WaitForChild("NorthStarFX"))
	local img = ok and fx.Images and fx.Images.bloom
	return img and string.match(img, "%d+") or "0"
end)())

local CRACK, DUST = "rbxassetid://80872248878280", "rbxassetid://135968194093257" -- make_starcrack.py
local BLACK = Color3.fromHex("0C0806")
local GOLD = Color3.fromHex("FFD078") -- champagne gold (blind review 15 Dec)
local HIT = Color3.fromHex("FFF4D6")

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
local function plate(folder, ground: Vector3, diameter: number, up: number?)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Transparency = "NS_Beat", Vector3.new(diameter, 0.05, diameter), 1
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.CFrame = CFrame.new(ground + Vector3.new(0, 0.36 + (up or 0), 0)) -- (just over NorthStarFX's floor glow at +0.3) * CFrame.Angles(0, math.random() * 6.28, 0)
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
	img.BackgroundTransparency, img.Image, img.ImageColor3 = 1, BLOOM, color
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

-- a baked floor picture. grow = { from, seconds }: snaps out from that share of its size; hold = the share of its life before it fades
local function decal(folder, ground, image, diameter, dur, speed, alpha, grow, hold, up, cool)
	local p, sg = plate(folder, ground, diameter, up)
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency, img.Image, img.ImageTransparency = 1, image, 1
	img.AnchorPoint, img.Position, img.Size, img.ZIndex = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(grow[1], grow[1]), 3
	img.Parent = sg
	if cool then img.Rotation = math.random(0, 359) end
	run({ root = p, dur = dur, speed = speed, update = function(t)
		if cool then img.ImageColor3 = Color3.new(1, 1, 1):Lerp(cool, math.clamp((t / dur - 0.2) / 0.5, 0, 1)) end
		local k = grow[1] + (1 - grow[1]) * easeOut(t / grow[2])
		img.Size = UDim2.fromScale(k, k)
		img.ImageTransparency = 1 - alpha * math.min(1, t / 0.03) * (1 - math.max(0, (t / dur - hold) / (1 - hold)) ^ 1.4)
	end })
end
-- the hit: the floor goes dark under the load, a small white-gold core on top (frame 0)
local function hit(folder, ground, d, dur, speed, strength)
	local p, sg = plate(folder, ground, d, -0.02)
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency, img.Image, img.ImageColor3, img.ImageTransparency = 1, BLOOM, BLACK, 0.25
	img.Size, img.Parent = UDim2.fromScale(1, 1), sg
	run({ root = p, dur = dur, speed = speed, update = function(t) img.ImageTransparency = 0.25 + 0.75 * (t / dur) ^ 2 end })
	bloom(folder, ground, d * 0.62, dur * 0.6, speed, HIT, strength)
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

local PLAY = {}
PLAY[1] = function(character, api) -- rep
	local ground = api.floorAt(character)
	if not ground then return end
	local calm, k, speed = api.look()
	local s = api.bodyScale(character) * k
	local build = math.clamp((nextRep(character) - 1) / (Kit.BuildReps - 1), 0, 1) -- 0 on rep 1 .. 1 on rep 8+
	local D = (7 + 1.4 * build) * s -- grows ~20% over the set
	local folder = api.folder()
	hit(folder, ground, D * 0.62, 0.2, speed, 0.75 + 0.2 * build)
	ring(folder, ground, D, GOLD, 0.35 - 0.2 * build, Kit.RepTime, speed, 0.03)
	if calm then return end
	decal(folder, ground, DUST, D * 0.95, 0.28, speed, 0.2 + 0.1 * build, { 0.4, 0.2 }, 0.2, 0.01)
	lightPulse(character, 0.5 + 0.7 * build, 0.3)
end
local function release(character, api, mine: boolean, big: boolean)
	local ground = api.floorAt(character)
	if not ground then return end
	local calm, k, speed = api.look()
	local s = api.bodyScale(character) * k
	local folder = api.folder()
	local D = (big and 12 or 10.5) * s
	hit(folder, ground, D * 0.6, 0.3, speed, 0.95)
	decal(folder, ground, CRACK, D, Kit.ReleaseTime, speed, 1, if calm then { 1, 1 } else { 0.35, 0.12 }, 0.35, 0.02, GOLD)
	ring(folder, ground, D, GOLD, 0.1, 0.35, speed, 0.03)
	if not calm then decal(folder, ground, DUST, D * 1.05, 0.55, speed, 0.65, { 0.4, 0.35 }, 0.25, 0.01) end
	sparks(folder, ground + Vector3.new(0, 0.6 * s, 0), if mine then (calm and 4 or 8) else 4, s, speed)
	if mine then lightPulse(character, big and 2.2 or 1.6, Kit.ReleaseTime) end
end
PLAY[2] = function(character, api, mine) release(character, api, mine, false) end -- set end
PLAY[3] = function(character, api, mine) release(character, api, mine, true) end -- CRITICAL

-- several moments can land on one frame (rep 10 that is also a CRITICAL): only the biggest one plays
local pending = setmetatable({}, { __mode = "k" })
local function ask(character, api, mine, rank)
	local p = pending[character]
	if p then
		p.ended = p.ended or rank == 2
		p.rank = math.max(p.rank, rank)
		return true
	end
	p = { rank = rank, ended = rank == 2 }
	pending[character] = p
	task.defer(function()
		pending[character] = nil
		if not character.Parent then return end
		PLAY[p.rank](character, api, mine)
		if p.ended then streak[character] = nil end
	end)
	return true -- no default pop, crack or emblem under it
end

function Kit.Rep(character, set, api) return ask(character, api, true, 1) end
function Kit.Critical(character, set, api, isLocal) return ask(character, api, isLocal ~= false, 3) end
function Kit.Finish(character, set, api)
	return ask(character, api, character == (Players.LocalPlayer and Players.LocalPlayer.Character), 2)
end

return Kit
