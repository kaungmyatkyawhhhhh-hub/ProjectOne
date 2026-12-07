-- LIFT EFFECT KITS install (worker lift-fx, 7 Dec 2026). Idempotent.
local RS, SS, SSS, SP = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService"), game:GetService("StarterPlayer")
local log = {}
local fx = RS.Shared.VFX.LiftFX
if not SS:FindFirstChild("LiftFX_Before7Dec") then local b = fx:Clone(); b.Name = "LiftFX_Before7Dec"; b.Parent = SS; table.insert(log, "backup") end
local cfg = RS.Shared.Config:FindFirstChild("LiftFX") or Instance.new("ModuleScript")
cfg.Name = "LiftFX"; cfg.Source = [=====[-- Config.LiftFX (7 Dec 2026, worker lift-fx). LIFT EFFECT KITS for LIMITED auras.
-- Owner correction 7 Dec: lift effects are NOT sold on their own. Every LIMITED-stock aura comes with its own custom
-- Blender lift effects (rep pop, heavy-lift aura, CRITICAL ground shockwave + spikes + debris, set-done burst) that play
-- while that aura is WORN. The perk stays on the aura itself; nothing here changes EXP, coins or the CRITICAL chance.
-- Which kit plays: Player attribute "Aura" (the worn aura id, AuraService) -> Config.Auras.ById[id].liftfx, else ByAura[id].
-- Meshes: ReplicatedStorage.GymAssets.LiftFXSets, 30 MeshParts "<Set>_<Piece>" (vault Art/LiftFX, v4 from the sheets).
-- A kit may borrow pieces from other sets (pieces = { Ring = "Galaxy_Ring" }) and tint single pieces (tint = { Bit = c }).
-- Ready kits for the next limited auras: Frost, Inferno, Thunder, Galaxy, Gold (themes only; wire one by adding
-- liftfx = "<kit>" to that aura in Config.Auras).
local LiftFX = {}

LiftFX.OthersMaxActive = 4 -- others' kit effects playing at once on one client; more = the default effect (no spam)
LiftFX.OthersMaxDistance = 70 -- others further away get the default effect

-- c1 = hot core (Neon), c2 = outer body (ForceField / Glass), c3 = deep / floor groove
LiftFX.Sets = {
	-- (7 Dec, with worker north-star) North Star = the CHRISTMAS limited. Christmas: tree-top gold star, red + evergreen,
	-- snow white (owner: "the north star aura rn dont have christmas theme colors"; same values as the aura). Star-crest
	-- shockwave (Galaxy ring, 4 star crests) in red with a gold core, green floor glow, red crystal spikes, gold star sparks,
	-- red shell with a green inner shell, gold star burst.
	NorthStar = {
		name = "NORTH STAR", line = "star-crest shockwave + gold starfall sparks",
		c1 = Color3.fromHex("F4FBFF"), c2 = Color3.fromHex("D7263D"), c3 = Color3.fromHex("0B5A2B"),
		pieces = { Ring = "Galaxy_Ring", Floor = "Galaxy_Floor", Spike = "Frost_Spike", Bit = "Galaxy_Bit", Aura = "Frost_Aura", Emblem = "Galaxy_Emblem" },
		tint = { RingCore = Color3.fromHex("FFC94D"), Floor = Color3.fromHex("1E9E4A"), Bit = Color3.fromHex("FFC94D"),
			AuraInner = Color3.fromHex("23A455"), Emblem = Color3.fromHex("FFC94D") },
		spikes = 5, spikeMode = "rise", bits = 6, bitMaterial = Enum.Material.Neon,
	},
	Frost = {
		name = "FROST SHATTER", line = "Ice spikes burst from the floor on every CRITICAL",
		c1 = Color3.fromHex("EAF8FF"), c2 = Color3.fromHex("7FC6F0"), c3 = Color3.fromHex("3E86C8"),
		spikes = 5, spikeMode = "rise", bits = 6, bitMaterial = Enum.Material.Glass,
	},
	Inferno = {
		name = "INFERNO STOMP", line = "Flames erupt and lava cracks the floor",
		c1 = Color3.fromHex("FFD27A"), c2 = Color3.fromHex("FF6A1A"), c3 = Color3.fromHex("B3201A"),
		spikes = 6, spikeMode = "rise", bits = 6, bitMaterial = Enum.Material.Basalt,
	},
	Thunder = {
		name = "THUNDER SLAM", line = "Lightning strikes down on your lift",
		c1 = Color3.fromHex("F4FCFF"), c2 = Color3.fromHex("7FE6FF"), c3 = Color3.fromHex("6A5CFF"),
		spikes = 3, spikeMode = "strike", bits = 8, bitMaterial = Enum.Material.Neon,
	},
	Galaxy = {
		name = "GALAXY RIFT", line = "A star rift opens under your feet",
		c1 = Color3.fromHex("FFE9FF"), c2 = Color3.fromHex("A77BFF"), c3 = Color3.fromHex("3B1E7A"),
		spikes = 5, spikeMode = "rise", bits = 7, bitMaterial = Enum.Material.Neon,
	},
	Gold = {
		name = "GOLD TITAN", line = "Gold pillars and a crown for the strongest lifts",
		c1 = Color3.fromHex("FFF3C4"), c2 = Color3.fromHex("FFC94D"), c3 = Color3.fromHex("8A5A12"),
		spikes = 6, spikeMode = "rise", bits = 8, bitMaterial = Enum.Material.Metal,
	},
}

-- fallback map (aura id -> kit) for auras whose Config.Auras entry has no `liftfx` field yet
LiftFX.ByAura = { NorthStar = "NorthStar" }

function LiftFX.ForAura(auraId: string?): string?
	if not auraId or auraId == "" then return nil end
	local kit
	pcall(function()
		local Auras = require(script.Parent.Auras)
		local a = Auras.ById and Auras.ById[auraId]
		kit = a and (a.liftfx or a.LiftFX)
	end)
	kit = kit or LiftFX.ByAura[auraId]
	return kit and LiftFX.Sets[kit] and kit or nil
end

-- a kit's mesh name for a piece (its own "<Kit>_<Piece>" or a borrowed one) and a piece's colour
function LiftFX.Piece(set, key: string, piece: string): string
	return (set.pieces and set.pieces[piece]) or (key .. "_" .. piece)
end

function LiftFX.Tint(set, piece: string, default: Color3): Color3
	return (set.tint and set.tint[piece]) or default
end

return LiftFX
]=====]; cfg.Parent = RS.Shared.Config
fx.Source = [=====[-- LiftFX (6 Dec, owner: "put some vfx by modelling the vfx in blender with vfx animation")
-- The lift effects are meshes modelled AND animated in Blender (vault GYM ARC/Art/VFX/lift_vfx.py): the meshes live in
-- ReplicatedStorage.GymAssets.LiftVFX (asset 88403009026307), and each piece plays its own Blender keyframes (Curves,
-- sampled at 30 fps: scale x/y/up + alpha). Client only, short-lived parts in workspace.LiftVFX, one shared updater.
--   Critical(character, ignore)   the CRITICAL lockout: shock ring + ground crack + debris + a short camera kick
--   Drive(character, crit)        the drive of a heavy / CRITICAL rep: power aura (+ speed lines on a CRITICAL)
--   Sweat(character, n)           sweat drops flicked off the head (heavy / low-stamina lockouts)
--   Steam(character)              an exhale of steam at the end of a set
-- One grammar (K06): anticipation in the rep itself, the white-hot moment at lockout, a short fade. No sunburst rays.
-- v3 (7 Dec, worker lift-fx, owner: "exclusive vfx change these lifting vfx ... more 3d modeled vfx in blender"):
--   LIFT FX sets (Config.LiftFX). If the lifter's Player has attribute LiftFX = <set key>, Drive / Critical / Steam play
--   that set's own Blender meshes (GymAssets.LiftFXSets: <Set>_Ring/_Floor/_Spike/_Bit/_Aura/_Emblem, vault
--   Art/LiftFX/build_liftfx_sets.py) instead of the default ones. Rep(character) = a small set-coloured rep pop (yours
--   only). Preview(character, key) plays the whole set once (Store try-on). Others: max Config.LiftFX.OthersMaxActive
--   set effects at once and only within OthersMaxDistance; past that they get the default effect (no spam).
--   Reduce Motion (the game's setting, Theme.ReducedMotion): no camera kick, no Neon flash core, 0.65 size, slower
--   (0.7 speed), never frozen.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CURVES = require(script:WaitForChild("Curves"))
local LIB = ReplicatedStorage:WaitForChild("GymAssets"):WaitForChild("LiftVFX")
local PUFF = "rbxassetid://103857845686175" -- the toon puff flipbook (DrinkFX)

local GOLD = Color3.fromRGB(255, 214, 120) -- (a warm white-gold: pure gold Neon clipped to a flat yellow blob on screen)
local HOT = Color3.fromRGB(255, 110, 25) -- (255,150,50 Neon read as plain yellow in Play)
local AURA_HEAVY = Color3.fromRGB(70, 140, 255) -- (6 Dec, studio-queue: the pale 150/215/255 at 0.55 washed a row lifter white) a deeper blue
local SWEAT = Color3.fromRGB(138, 210, 245) -- (v2, design sheet: #8AD2F5)
-- v2 colours from the Gemini design sheet (vault Art/VFX/sheet/build_spec.json)
local RING_CORE = Color3.fromHex("FFFDF2")
local RING_OUTER = Color3.fromHex("F5D48E")
local CRACK_DARK = Color3.fromHex("3A1614")
local CRACK_CORE = Color3.fromHex("FF6A1A")
local SHARD = Color3.fromHex("676B72")
local AURA_CRIT = Color3.fromHex("F6C453")

-- v3: LIFT FX sets
local SETCFG = nil
pcall(function() SETCFG = require(ReplicatedStorage.Shared.Config.LiftFX) end)
local SETLIB = ReplicatedStorage:WaitForChild("GymAssets"):FindFirstChild("LiftFXSets")
local THEME = nil
pcall(function() THEME = require(ReplicatedStorage.Shared.UI.Theme) end)
-- extra curves (t, sx, sy, up, alpha), same format as the Blender ones
local EXTRA = {
	-- spikes / pillars / flames erupt from the floor, hold, sink and fade (gone by 0.62 s)
	Rise = { { 0, 1, 1, 0.05, 1 }, { 0.06, 1.05, 1.05, 1.15, 1 }, { 0.12, 1, 1, 0.95, 1 }, { 0.18, 1, 1, 1, 1 },
		{ 0.36, 1, 1, 0.98, 0.9 }, { 0.5, 0.92, 0.92, 0.55, 0.45 }, { 0.62, 0.85, 0.85, 0.2, 0 } },
	-- a bolt / emblem pops in, settles, fades (gone by 0.7 s)
	Pop = { { 0, 0.2, 0.2, 0.2, 1 }, { 0.07, 1.18, 1.18, 1.18, 1 }, { 0.14, 0.96, 0.96, 0.96, 1 }, { 0.2, 1, 1, 1, 1 },
		{ 0.45, 1.02, 1.02, 1.02, 0.85 }, { 0.7, 1.08, 1.08, 1.08, 0 } },
	-- a strike: full size at once, flickers, gone by 0.32 s
	Strike = { { 0, 1, 1, 1, 1 }, { 0.05, 1, 1, 1, 0.55 }, { 0.08, 1, 1, 1, 1 }, { 0.16, 1, 1, 1, 0.9 }, { 0.32, 1, 1, 1, 0 } },
	-- the small rep pop ring (0.35 s)
	RepPop = { { 0, 0.35, 0.35, 1.3, 0.9 }, { 0.08, 0.75, 0.75, 1, 0.8 }, { 0.2, 0.95, 0.95, 0.8, 0.35 }, { 0.35, 1.05, 1.05, 0.6, 0 } },
	-- debris: alpha only (the move function flies it)
	Bit = { { 0, 1, 1, 1, 1 }, { 0.45, 1, 1, 1, 1 }, { 0.6, 0.6, 0.6, 0.6, 0 } },
}

local LiftFX = {}
local active = {}
local folder: Folder? = nil
local conn: RBXScriptConnection? = nil

local function reducedMotion(): boolean
	if THEME and THEME.ReducedMotion then
		local ok, on = pcall(THEME.ReducedMotion)
		if ok and on then return true end
	end
	local ok, on = pcall(function() return GuiService.ReducedMotionEnabled end)
	return ok and on == true
end

local function getFolder(): Folder
	if folder and folder.Parent then return folder end
	folder = Instance.new("Folder")
	folder.Name = "LiftVFX"
	folder.Parent = workspace
	return folder
end

local function sample(curve, t: number)
	local n = #curve
	if t >= curve[n][1] then local k = curve[n] return k[2], k[3], k[4], k[5], true end
	for i = 2, n do
		local b = curve[i]
		if t < b[1] then
			local a = curve[i - 1]
			local f = (t - a[1]) / (b[1] - a[1])
			return a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f, a[4] + (b[4] - a[4]) * f, a[5] + (b[5] - a[5]) * f, false
		end
	end
	local k = curve[1]
	return k[2], k[3], k[4], k[5], false
end

local function step()
	local now = os.clock()
	for i = #active, 1, -1 do
		local e = active[i]
		local t = (now - e.t0) * e.speed
		if t < 0 then continue end
		local sx, sy, sz, a, finished = sample(e.curve, t)
		local part = e.part
		if finished or not part.Parent then
			part:Destroy()
			table.remove(active, i)
			if e.onDone then e.onDone() end
			continue
		end
		-- Blender is Z-up: its x / y / up scale -> Roblox X / Z / Y
		part.Size = Vector3.new(math.max(e.base.X * sx, 0.01), math.max(e.base.Y * sz, 0.01), math.max(e.base.Z * sy, 0.01))
		part.Transparency = 1 - math.clamp(a, 0, 1) * e.alpha
		if e.move then part.CFrame = e.move(t, e) end
	end
	if #active == 0 and conn then
		conn:Disconnect()
		conn = nil
	end
end

local function spawn(name: string, cframe: CFrame, base: Vector3, color: Color3, alpha: number, opts)
	local template = LIB:FindFirstChild(name) or (SETLIB and SETLIB:FindFirstChild(name))
	if not template then return nil end
	local curve = CURVES[opts and opts.curve or name] or EXTRA[opts and opts.curve or name]
	if not curve then return nil end
	local part = template:Clone()
	part.Color = color
	part.CFrame = cframe
	part.Size = Vector3.new(0.01, 0.01, 0.01)
	part.Transparency = 1
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	if opts and opts.material then part.Material = opts.material end
	part.Parent = getFolder()
	local e = { part = part, curve = curve, base = base, alpha = alpha, t0 = os.clock() + (opts and opts.delay or 0),
		speed = opts and opts.speed or 1, move = opts and opts.move, cf = cframe }
	if opts then for k, v in pairs(opts) do if e[k] == nil then e[k] = v end end end
	table.insert(active, e)
	if not conn then conn = RunService.RenderStepped:Connect(step) end
	return e
end

local function bodyScale(character): number
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return root and math.clamp(root.Size.Y / 2, 0.6, 3) or 1
end

-- the floor under the lifter's feet (every character ignored; a lifting platform counts as floor, so the crack is never
-- hidden under it), or the feet if nothing is hit
local function floorAt(character, ignore): Vector3?
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	ignore = nil
	local from = root.Position
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot and foot.Position.Y < from.Y then from = foot.Position end
	end
	from += Vector3.new(0, 1, 0)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local list = { getFolder() }
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(list, p.Character) end end
	if ignore then table.insert(list, ignore) end
	params.FilterDescendantsInstances = list
	local hit = workspace:Raycast(from, Vector3.new(0, -14, 0), params)
	return hit and hit.Position or (root.Position - Vector3.new(0, 3 * bodyScale(character), 0))
end

local kick = nil
local function cameraKick(power: number)
	if reducedMotion() then return end
	kick = { t0 = os.clock(), power = power }
	RunService:UnbindFromRenderStep("LiftFXKick")
	RunService:BindToRenderStep("LiftFXKick", Enum.RenderPriority.Camera.Value + 1, function()
		local camera = workspace.CurrentCamera
		local t = os.clock() - kick.t0
		if t > 0.3 or not camera then
			RunService:UnbindFromRenderStep("LiftFXKick")
			return
		end
		local d = (1 - t / 0.3) ^ 2 * kick.power
		camera.CFrame *= CFrame.new(math.sin(t * 61) * 0.12 * d, -math.abs(math.sin(t * 47)) * 0.18 * d, 0)
	end)
end

-- ===================================================================== v3: LIFT FX sets
local othersActive = 0
local forced = {} -- [character] = set key (Store preview)

local function setFor(character, isLocal: boolean?)
	if not SETCFG or not SETLIB then return nil end
	local key = forced[character]
	if not key then
		local player = Players:GetPlayerFromCharacter(character)
		key = player and SETCFG.ForAura(player:GetAttribute("Aura")) -- (7 Dec) the worn LIMITED aura's kit
	end
	local set = key and key ~= "" and SETCFG.Sets[key]
	if not set or not SETLIB:FindFirstChild(SETCFG.Piece(set, key, "Ring")) then return nil end
	return set, key
end

-- others' set effects: capped and only near the camera (else the default plays)
local function othersOk(character): boolean
	if not SETCFG then return false end
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local camera = workspace.CurrentCamera
	if not root or not camera or (camera.CFrame.Position - root.Position).Magnitude > SETCFG.OthersMaxDistance then return false end
	return othersActive < SETCFG.OthersMaxActive
end

local function claimOther(seconds: number)
	othersActive += 1
	task.delay(seconds, function() othersActive -= 1 end)
end

-- a set piece's size with its Blender proportions (the template keeps the mesh's ratio), longest side = `longest`
local function dims(name: string, longest: number): Vector3
	local t = SETLIB and SETLIB:FindFirstChild(name)
	if not t then return Vector3.one * longest end
	local m = math.max(t.Size.X, t.Size.Y, t.Size.Z)
	return t.Size / m * longest
end

local function look()
	local calm = reducedMotion()
	return calm, (calm and 0.65 or 1), (calm and 0.7 or 1)
end

local function setCritical(character, set, key, isLocal)
	local ground = floorAt(character)
	if not ground then return end
	local calm, k, speed = look()
	local s = bodyScale(character) * k
	local flat = CFrame.new(ground)
	local turn = CFrame.Angles(0, math.random() * math.pi * 2, 0)
	-- ring: an outer ForceField body + a hot Neon core (no Neon core with Reduce Motion: no flash)
	spawn(SETCFG.Piece(set, key, "Ring"), flat * CFrame.new(0, 0.35 * s, 0) * turn, dims(SETCFG.Piece(set, key, "Ring"), 8 * s), set.c2, 0.85,
		{ curve = "ShockRing", material = Enum.Material.ForceField, speed = speed * 1.3 })
	if not calm then
		spawn(SETCFG.Piece(set, key, "Ring"), flat * CFrame.new(0, 0.25 * s, 0) * turn, dims(SETCFG.Piece(set, key, "Ring"), 5.6 * s) * Vector3.new(1, 0.22, 1), SETCFG.Tint(set, "RingCore", set.c1), 0.6, -- (north-star play 7 Dec) flat: a full-height crown core read as a yellow band at the hips
			{ curve = "ShockRing", material = Enum.Material.Neon, speed = 1.35 })
	end
	-- the floor mark: a dark groove under a set-coloured glow
	spawn(SETCFG.Piece(set, key, "Floor"), flat * CFrame.new(0, 0.04, 0) * turn, dims(SETCFG.Piece(set, key, "Floor"), 8.6 * s) + Vector3.new(0, 0.02, 0), set.c3, 0.9,
		{ curve = "CrackDark", material = Enum.Material.SmoothPlastic, speed = speed })
	spawn(SETCFG.Piece(set, key, "Floor"), flat * CFrame.new(0, 0.07, 0) * turn, dims(SETCFG.Piece(set, key, "Floor"), 8.2 * s) + Vector3.new(0, 0.05, 0), SETCFG.Tint(set, "Floor", set.c2), 1,
		{ curve = "GroundCrack", material = calm and Enum.Material.SmoothPlastic or Enum.Material.Neon, speed = speed })
	-- spikes: rise from the floor in a ring around the lifter (Thunder: bolts strike down)
	-- (owner eye) spikes and bolts fill the far 240 degrees only: nothing stands between the camera and the lifter
	local n = set.spikes or 5
	local camera = workspace.CurrentCamera
	local toCam = camera and (camera.CFrame.Position - ground) or Vector3.new(0, 0, 1)
	local camA = math.atan2(toCam.Z, toCam.X)
	for i = 1, n do
		local a = camA + math.rad(60) + ((i - 0.5) / n) * math.rad(240) + (math.random() - 0.5) * 0.25
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local at = ground + dir * (2.6 + math.random() * 0.6) * s
		if set.spikeMode == "strike" then
			local h = 7 * s
			at = ground + dir * 3.6 * s
			local cf = CFrame.lookAt(at, at - dir) * CFrame.new(0, h / 2, 0)
			spawn(SETCFG.Piece(set, key, "Spike"), cf, dims(SETCFG.Piece(set, key, "Spike"), h) * Vector3.new(0.6, 1, 1), set.c1, 0.95,
				{ curve = "Strike", material = calm and Enum.Material.SmoothPlastic or Enum.Material.Neon, delay = (i - 1) * 0.05, speed = speed })
		else
			local h = (1.5 + math.random() * 0.9) * s -- (founder 7 Dec) knee-to-waist high: never over the face
			local lean = CFrame.Angles(0, -a, 0) * CFrame.Angles(0, 0, -0.32) -- lean outward
			local base = CFrame.new(at) * lean
			spawn(SETCFG.Piece(set, key, "Spike"), base * CFrame.new(0, h / 2, 0), dims(SETCFG.Piece(set, key, "Spike"), h), set.c2, 0.95,
				{ curve = "Rise", material = set.bitMaterial == Enum.Material.Metal and Enum.Material.Metal or Enum.Material.Glass,
					delay = (i % 2) * 0.03, speed = speed * 1.6, -- gone by ~0.39 s
					move = function(t, e) return base * CFrame.new(0, e.part.Size.Y / 2, 0) end })
		end
	end
	if isLocal ~= false then
		for i = 1, set.bits or 6 do
			local angle = (i / (set.bits or 6)) * math.pi * 2 + math.random() * 0.8
			local dir = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local out, up = (7 + math.random() * 5) * s, (13 + math.random() * 6) * s
			local spin = CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
			local origin = ground + dir * 1.2 * s
			spawn(SETCFG.Piece(set, key, "Bit"), CFrame.new(origin), dims(SETCFG.Piece(set, key, "Bit"), 0.9 * s), SETCFG.Tint(set, "Bit", set.c1), 1, {
				curve = "Bit", material = set.bitMaterial, speed = speed,
				move = function(t)
					local y = up * t - 0.5 * 60 * t * t
					return CFrame.new(origin + dir * out * t + Vector3.new(0, math.max(y, 0) + 0.3 * s, 0)) * spin * CFrame.Angles(t * 9, t * 5, 0)
				end,
			})
		end
		cameraKick(1)
	end
end

local function setDrive(character, set, key, crit)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local calm, k, speed = look()
	local s = bodyScale(character)
	local feet = function() return root.CFrame * CFrame.new(0, -3 * s, 0) end
	local alpha = crit and (calm and 0.4 or 0.55) or 0.3 -- (founder 7 Dec) the lifter stays readable through the shells
	for i, mul in ipairs({ 1, 0.86 }) do
		local dir = i == 1 and 1 or -1
		spawn(SETCFG.Piece(set, key, "Aura"), feet(), dims(SETCFG.Piece(set, key, "Aura"), 6.2 * s * mul * (crit and 1.1 or 1)), i == 1 and set.c2 or SETCFG.Tint(set, "AuraInner", set.c1), alpha * (i == 1 and 1 or 0.7), {
			curve = i == 1 and "AuraShellA" or "AuraShellB", material = Enum.Material.ForceField, speed = speed,
			move = function(t, e) return feet() * CFrame.new(0, e.part.Size.Y / 2, 0) * CFrame.Angles(0, dir * t * 5, 0) end,
		})
	end
	if crit then
		spawn("SpeedLines", feet(), Vector3.new(6.5, 6, 6.5) * s, set.c1, calm and 0.45 or 0.8, { speed = speed,
			move = function(t, e) return feet() * CFrame.new(0, e.part.Size.Y / 2, 0) * CFrame.Angles(0, t * 2, 0) end,
		})
	end
end

local function setFinish(character, set, key)
	local head = character and character:FindFirstChild("Head")
	if not head then return end
	local calm, k, speed = look()
	local s = bodyScale(character) * k
	local above = function() return CFrame.new(head.Position + Vector3.new(0, 2.6 * s, 0)) end
	local face = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position or head.Position + Vector3.new(0, 0, -5)
	spawn(SETCFG.Piece(set, key, "Emblem"), above(), dims(SETCFG.Piece(set, key, "Emblem"), 2.2 * s), SETCFG.Tint(set, "Emblem", set.c2), 1, {
		curve = "Pop", material = set.bitMaterial == Enum.Material.Metal and Enum.Material.Metal or Enum.Material.Glass, speed = speed,
		move = function(t)
			local p = above().Position + Vector3.new(0, t * 1.2 * s, 0)
			local flatFace = Vector3.new(face.X, p.Y, face.Z)
			return CFrame.lookAt(p, flatFace) * CFrame.Angles(0, if calm then 0 else math.sin(t * 6) * 0.5, 0)
		end,
	})
end

-- ===================================================================== public
-- the CRITICAL lockout. local = the lifter is you (camera kick + debris); others get the ring and the crack only
function LiftFX.Critical(character, ignore, isLocal: boolean?)
	local set, key = setFor(character)
	if set and (isLocal ~= false or othersOk(character)) then
		if isLocal == false then claimOther(0.8) end
		return setCritical(character, set, key, isLocal)
	end
	local ground = floorAt(character, ignore)
	if not ground then return end
	local s = bodyScale(character)
	local flat = CFrame.new(ground)
	-- (6 Dec key-pose sheet check: 15 / 10 studs read as a white disc; the build spec says 7.2 wide, crack 8)
	spawn("ShockRing", flat * CFrame.new(0, 0.3, 0), Vector3.new(7.6, 1.2, 7.6) * s, RING_OUTER, 0.7, { material = Enum.Material.ForceField })
	spawn("ShockRing", flat * CFrame.new(0, 0.2, 0), Vector3.new(5.4, 0.8, 5.4) * s, RING_CORE, 0.55, { speed = 1.35 })
	-- the crack is 3 layers (sheet): a dark scorched groove, a hot glowing core on top, a dented crater in the middle
	local turn = CFrame.Angles(0, math.random() * math.pi * 2, 0)
	spawn("Crater", flat * CFrame.new(0, 0.02, 0) * turn, Vector3.new(2.6, 0.12, 2.6) * s, CRACK_DARK, 0.85, { material = Enum.Material.SmoothPlastic })
	spawn("CrackDark", flat * CFrame.new(0, 0.03, 0) * turn, Vector3.new(8, 0.02, 8) * s, CRACK_DARK, 0.9, { material = Enum.Material.SmoothPlastic })
	spawn("GroundCrack", flat * CFrame.new(0, 0.05, 0) * turn, Vector3.new(8, 0.02, 8) * s, CRACK_CORE, 1)
	if isLocal ~= false then
		for i = 1, 5 do
			local angle = (i / 5) * math.pi * 2 + math.random() * 0.8
			local dir = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local out, up = (7 + math.random() * 5) * s, (13 + math.random() * 6) * s
			local spin = CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
			local origin = ground + dir * 1.2 * s
			spawn("Shard" .. (i % 3 + 1), CFrame.new(origin), Vector3.new(0.9, 0.3, 0.75) * s, SHARD, 1, {
				material = Enum.Material.Slate,
				move = function(t)
					local y = up * t - 0.5 * 60 * t * t
					return CFrame.new(origin + dir * out * t + Vector3.new(0, math.max(y, 0) + 0.3 * s, 0)) * spin * CFrame.Angles(t * 9, t * 5, 0)
				end,
			})
		end
		cameraKick(1)
	end
end

-- the drive of a heavy rep (a faint cool aura) or a CRITICAL (gold aura + speed lines), riding with the lifter
function LiftFX.Drive(character, crit: boolean?)
	local set, key = setFor(character)
	if set then
		local mine = character == (Players.LocalPlayer and Players.LocalPlayer.Character)
		if mine or othersOk(character) then
			if not mine then claimOther(0.6) end
			return setDrive(character, set, key, crit)
		end
	end
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local s = bodyScale(character)
	local feet = function() return root.CFrame * CFrame.new(0, -3 * s, 0) end
	local color = crit and AURA_CRIT or AURA_HEAVY
	local alpha = crit and 1 or 0.3 -- (6 Dec, studio-queue: 0.55 = the lifter's body went white through two ForceField shells)
	local spin = 0
	for i, name in ipairs({ "AuraShellA", "AuraShellB" }) do
		local dir = i == 1 and 1 or -1
		spawn(name, feet(), Vector3.new(5.2, 7.5, 5.2) * s * (crit and 1.1 or 1), color, alpha, {
			material = Enum.Material.ForceField,
			move = function(t, e) return feet() * CFrame.new(0, e.part.Size.Y / 2, 0) * CFrame.Angles(0, dir * (t * 5 + spin), 0) end,
		})
	end
	if crit then
		spawn("SpeedLines", feet(), Vector3.new(6.5, 6, 6.5) * s, Color3.new(1, 1, 1), 0.8, {
			move = function(t, e) return feet() * CFrame.new(0, e.part.Size.Y / 2, 0) * CFrame.Angles(0, t * 2, 0) end,
		})
	end
end

-- (v3) a small set-coloured pop at the feet on each of YOUR reps (only with a set equipped; others never see it)
function LiftFX.Rep(character)
	local set, key = setFor(character)
	if not set then return end
	local ground = floorAt(character)
	if not ground then return end
	local calm, k, speed = look()
	local s = bodyScale(character) * k
	spawn(SETCFG.Piece(set, key, "Ring"), CFrame.new(ground) * CFrame.new(0, 0.2 * s, 0) * CFrame.Angles(0, math.random() * 6.28, 0),
		dims(SETCFG.Piece(set, key, "Ring"), 4.2 * s), set.c2, calm and 0.3 or 0.45, { curve = "RepPop", material = Enum.Material.ForceField, speed = speed })
end

-- sweat drops flicked off the head, arcing out and down
function LiftFX.Sweat(character, n: number?)
	local head = character and character:FindFirstChild("Head")
	if not head then return end
	local s = bodyScale(character)
	for _ = 1, n or 3 do
		local angle = math.random() * math.pi * 2
		local dir = (head.CFrame.RightVector * math.cos(angle) + head.CFrame.LookVector * math.sin(angle) * 0.5).Unit
		local origin = head.Position + Vector3.new(0, 0.3 * s, 0)
		local out, up = (3 + math.random() * 2) * s, (6 + math.random() * 3) * s
		spawn("SweatDrop", CFrame.new(origin), Vector3.new(0.22, 0.42, 0.22) * s, SWEAT, 0.9, {
			material = Enum.Material.Glass,
			move = function(t)
				local vel = dir * out + Vector3.new(0, up - 40 * t, 0)
				local pos = origin + dir * out * t + Vector3.new(0, up * t - 20 * t * t, 0)
				return CFrame.lookAt(pos, pos + vel) * CFrame.Angles(-math.pi / 2, 0, 0)
			end,
		})
	end
end

-- a breath of steam out of the mouth (set done); (v3) with a set equipped, the set's emblem pops over the head too
function LiftFX.Steam(character)
	local head = character and character:FindFirstChild("Head")
	if not head then return end
	local set, key = setFor(character)
	if set then setFinish(character, set, key) end
	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(0, -0.1, -0.6)
	attachment.Parent = head
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = PUFF
	emitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
	emitter.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	emitter.Color = ColorSequence.new(set and set.c1 or Color3.fromRGB(235, 240, 245))
	emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1.8) })
	emitter.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
	emitter.Lifetime = NumberRange.new(0.7, 0.9)
	emitter.Speed = NumberRange.new(3, 5)
	emitter.Acceleration = Vector3.new(0, 4, 0)
	emitter.Drag = 3
	emitter.EmissionDirection = Enum.NormalId.Front
	emitter.SpreadAngle = Vector2.new(20, 20)
	emitter.Rate = 0
	emitter.LightInfluence = 0.4
	emitter.Parent = attachment
	emitter:Emit(3)
	game:GetService("Debris"):AddItem(attachment, 1.2)
end

-- (v3) Store try-on (the aura card preview): plays kit `key` once on `character` (heavy drive, CRITICAL drive + impact, set-done emblem)
function LiftFX.Preview(character, key: string)
	if not (SETCFG and SETCFG.Sets[key]) then return { Destroy = function() end } end
	forced[character] = key
	task.spawn(function()
		LiftFX.Drive(character, false)
		task.wait(0.7)
		LiftFX.Rep(character)
		task.wait(0.5)
		LiftFX.Drive(character, true)
		task.wait(0.45)
		LiftFX.Critical(character, nil, true)
		task.wait(1.1)
		LiftFX.Steam(character)
		task.wait(0.8)
		if forced[character] == key then forced[character] = nil end
	end)
	-- stops by itself after ~3.6 s; :Destroy() ends the forced look early (pieces already spawned fade out on their own)
	return { Destroy = function() if forced[character] == key then forced[character] = nil end end }
end

return LiftFX
]=====]
-- the cancelled sold-sets service, if an earlier install put it in
local svc = SSS:FindFirstChild("LiftFXService"); if svc then svc:Destroy(); table.insert(log, "old service removed") end
-- client: the kit's rep pop on your own normal reps (LiftFX.Rep is a no-op without a kit)
local mc = SP.StarterPlayerScripts.MachineClient
local a = "if state.big or state.testBig then require(Shared.VFX.LiftFX).Critical(character, model, mine) end"
local b2 = "if state.big or state.testBig then require(Shared.VFX.LiftFX).Critical(character, model, mine) elseif mine then require(Shared.VFX.LiftFX).Rep(character) end -- (7 Dec) limited aura lift kit: rep pop"
-- (north-star 7 Dec) MachineClient is over the 200K `.Source =` limit: write it through ScriptEditorService
if mc.Source:find(a, 1, true) then
	local src = mc.Source:gsub(a:gsub("%p", "%%%0"), (b2:gsub("%%", "%%%%")))
	game:GetService("ScriptEditorService"):UpdateSourceAsync(mc, function() return src end)
	table.insert(log, "client rep")
end
if SS:FindFirstChild("LiftFXSets_v4_raw") or workspace:FindFirstChild("LiftFXSets_v4_raw") then
do
-- LIFT FX v4 mesh swap (run in Edit after insert_asset 98001459720976 into ServerStorage as "LiftFXSets_v4_raw").
-- Flattens the glb's _Node models into one Folder of 30 MeshParts named <Set>_<Piece>, keeps the old v3 folder as a backup.
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local raw = SS:FindFirstChild("LiftFXSets_v4_raw") or workspace:FindFirstChild("LiftFXSets_v4_raw")
assert(raw, "insert 98001459720976 as LiftFXSets_v4_raw first")
local new = Instance.new("Folder")
new.Name = "LiftFXSets"
local n = 0
for _, d in raw:GetDescendants() do
	if d:IsA("MeshPart") then
		local name = d.Name:gsub("_Node$", "")
		local m = d.Parent
		if not name:match("^%u%l+_%u%l+$") and m and m:IsA("Model") then
			name = m.Name:gsub("_Node$", "")
		end
		if name:match("^%u%l+_%u%l+$") and not new:FindFirstChild(name) then
			local p = d:Clone()
			for _, c in p:GetChildren() do c:Destroy() end
			p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = name, true, false, false, false, false
			p.Parent = new
			n += 1
		end
	end
end
assert(n == 30, "expected 30 pieces, got " .. n)
local ga = RS:WaitForChild("GymAssets")
local old = ga:FindFirstChild("LiftFXSets")
if old then
	local bk = SS:FindFirstChild("LiftFXSets_v3_Before7Dec")
	if bk then bk:Destroy() end
	old.Name = "LiftFXSets_v3_Before7Dec"
	old.Parent = SS
end
new.Parent = ga
raw:Destroy()
table.insert(log, "meshes v4:" .. n)

end
end
local sets = RS:FindFirstChild("GymAssets") and RS.GymAssets:FindFirstChild("LiftFXSets")
table.insert(log, "sets:" .. (sets and #sets:GetChildren() or -1))
return table.concat(log, ", ")
