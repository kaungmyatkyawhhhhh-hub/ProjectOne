-- LIFT FX install (worker lift-fx, 7 Dec 2026). Idempotent.
local RS, SS, SSS, SP = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService"), game:GetService("StarterPlayer")
local log = {}
local fx = RS.Shared.VFX.LiftFX
if not SS:FindFirstChild("LiftFX_Before7Dec") then local b = fx:Clone(); b.Name = "LiftFX_Before7Dec"; b.Parent = SS; table.insert(log, "backup") end
local cfg = RS.Shared.Config:FindFirstChild("LiftFX") or Instance.new("ModuleScript")
cfg.Name = "LiftFX"; cfg.Source = [=====[-- Config.LiftFX (7 Dec 2026, worker lift-fx). Exclusive LIFT FX sets: Blender-modelled lifting VFX that replace the
-- default lift effects (heavy drive aura, CRITICAL ring + floor + debris, set-done burst, rep pop) while EQUIPPED.
-- Owner rules: a paid item gives a REAL boost (never look only), only while equipped, one set at a time, perks scale with
-- price, no fake timers / stock / old prices, free progress never blocked (everyone keeps the default effect + 8% crit).
-- Perk = CRITICAL rep chance (Gains.BigRep: base 1/12 = 8%, a CRITICAL = x3 EXP). Avg EXP gain = (1 + 2p) / (1 + 2/12).
-- Meshes: ReplicatedStorage.GymAssets.LiftFXSets (vault Art/LiftFX/build_liftfx_sets.py). Ownership: a normal game pass in
-- Config.Monetization.Passes, key = Sets[key].product ("LiftFX_<key>"); id nil = not on the Creator Hub yet (hidden).
-- MonetizationService sets Player attribute "Pass_LiftFX_<key>" when owned. Prices = Roblox's live price (price here is
-- only the planned price). Cards sell the LOOK first; the perk is shown as a big "+N% EXP" (founder 7 Dec: plain words;
-- the exact average). payer-conversion 7 Dec: crit is its own axis, nothing else touches it, hard ceiling MaxCrit.
-- Equipped set: Player attribute "LiftFX" (key or ""), set by the server (LiftFXService) only if owned.
local LiftFX = {}

LiftFX.BaseCrit = 1 / 12
LiftFX.MaxCrit = 0.20 -- hard ceiling: the crit chance is ONE number from the equipped set, never added to anything
LiftFX.Order = { "Frost", "Inferno", "Thunder", "Galaxy", "Gold" }
LiftFX.OthersMaxActive = 4 -- others' set effects playing at once on one client; more = the default effect (no spam)
LiftFX.OthersMaxDistance = 70 -- others further away get the default effect

-- c1 = hot core (Neon), c2 = outer body (ForceField / SmoothPlastic), c3 = deep / floor groove
LiftFX.Sets = {
	Frost = {
		name = "FROST SHATTER", tier = "Rare", price = 149, product = "LiftFX_Frost", icon = "rbxassetid://105017764927256", gain = 0.05,
		c1 = Color3.fromHex("EAF8FF"), c2 = Color3.fromHex("7FC6F0"), c3 = Color3.fromHex("3E86C8"),
		spikes = 5, spikeMode = "rise", bits = 6, bitMaterial = Enum.Material.Glass,
		line = "Ice spikes burst from the floor on every CRITICAL",
	},
	Inferno = {
		name = "INFERNO STOMP", tier = "Epic", price = 299, product = "LiftFX_Inferno", icon = "rbxassetid://140424037618139", gain = 0.09,
		c1 = Color3.fromHex("FFD27A"), c2 = Color3.fromHex("FF6A1A"), c3 = Color3.fromHex("B3201A"),
		spikes = 6, spikeMode = "rise", bits = 6, bitMaterial = Enum.Material.Basalt,
		line = "Flames erupt and lava cracks the floor",
	},
	Thunder = {
		name = "THUNDER SLAM", tier = "Epic", price = 449, product = "LiftFX_Thunder", icon = "rbxassetid://100465572043984", gain = 0.13,
		c1 = Color3.fromHex("F4FCFF"), c2 = Color3.fromHex("7FE6FF"), c3 = Color3.fromHex("6A5CFF"),
		spikes = 3, spikeMode = "strike", bits = 8, bitMaterial = Enum.Material.Neon,
		line = "Lightning strikes down on your lift",
	},
	Galaxy = {
		name = "GALAXY RIFT", tier = "Legendary", price = 699, product = "LiftFX_Galaxy", icon = "rbxassetid://79377018072685", gain = 0.16,
		c1 = Color3.fromHex("FFE9FF"), c2 = Color3.fromHex("A77BFF"), c3 = Color3.fromHex("3B1E7A"),
		spikes = 5, spikeMode = "rise", bits = 7, bitMaterial = Enum.Material.Neon,
		line = "A star rift opens under your feet",
	},
	Gold = {
		name = "GOLD TITAN", tier = "Mythic", price = 999, product = "LiftFX_Gold", icon = "rbxassetid://115100895514240", gain = 0.2,
		c1 = Color3.fromHex("FFF3C4"), c2 = Color3.fromHex("FFC94D"), c3 = Color3.fromHex("8A5A12"),
		spikes = 6, spikeMode = "rise", bits = 8, bitMaterial = Enum.Material.Metal,
		line = "Gold pillars and a crown for the strongest lifts",
	},
}

-- (founder 7 Dec) each set is priced by its AVERAGE EXP gain (gain: +5 / +9 / +13 / +16 / +20%, shown on the card as
-- "+N% EXP"); its CRITICAL chance is worked out from that, so the card's number is exactly true on average:
-- avg = (1 + 2p) / (1 + 2 * BaseCrit)  ->  p = ((1 + gain) * (1 + 2 * BaseCrit) - 1) / 2
for _, set in pairs(LiftFX.Sets) do
	set.crit = math.min(((1 + set.gain) * (1 + 2 * LiftFX.BaseCrit) - 1) / 2, LiftFX.MaxCrit)
end

function LiftFX.CritFor(key: string?): number
	local set = key and LiftFX.Sets[key]
	return math.min(set and set.crit or LiftFX.BaseCrit, LiftFX.MaxCrit)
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
		key = player and player:GetAttribute("LiftFX")
	end
	local set = key and key ~= "" and SETCFG.Sets[key]
	if not set or not SETLIB:FindFirstChild(key .. "_Ring") then return nil end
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
	spawn(key .. "_Ring", flat * CFrame.new(0, 0.35 * s, 0) * turn, dims(key .. "_Ring", 8 * s), set.c2, 0.85,
		{ curve = "ShockRing", material = Enum.Material.ForceField, speed = speed * 1.3 })
	if not calm then
		spawn(key .. "_Ring", flat * CFrame.new(0, 0.25 * s, 0) * turn, dims(key .. "_Ring", 5.6 * s), set.c1, 0.6,
			{ curve = "ShockRing", material = Enum.Material.Neon, speed = 1.35 })
	end
	-- the floor mark: a dark groove under a set-coloured glow
	spawn(key .. "_Floor", flat * CFrame.new(0, 0.04, 0) * turn, dims(key .. "_Floor", 8.6 * s) + Vector3.new(0, 0.02, 0), set.c3, 0.9,
		{ curve = "CrackDark", material = Enum.Material.SmoothPlastic, speed = speed })
	spawn(key .. "_Floor", flat * CFrame.new(0, 0.07, 0) * turn, dims(key .. "_Floor", 8.2 * s) + Vector3.new(0, 0.05, 0), set.c2, 1,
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
			spawn(key .. "_Spike", cf, dims(key .. "_Spike", h) * Vector3.new(0.6, 1, 1), set.c1, 0.95,
				{ curve = "Strike", material = calm and Enum.Material.SmoothPlastic or Enum.Material.Neon, delay = (i - 1) * 0.05, speed = speed })
		else
			local h = (1.5 + math.random() * 0.9) * s -- (founder 7 Dec) knee-to-waist high: never over the face
			local lean = CFrame.Angles(0, -a, 0) * CFrame.Angles(0, 0, -0.32) -- lean outward
			local base = CFrame.new(at) * lean
			spawn(key .. "_Spike", base * CFrame.new(0, h / 2, 0), dims(key .. "_Spike", h), set.c2, 0.95,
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
			spawn(key .. "_Bit", CFrame.new(origin), dims(key .. "_Bit", 0.9 * s), set.c1, 1, {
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
		spawn(key .. "_Aura", feet(), dims(key .. "_Aura", 6.2 * s * mul * (crit and 1.1 or 1)), i == 1 and set.c2 or set.c1, alpha * (i == 1 and 1 or 0.7), {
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
	spawn(key .. "_Emblem", above(), dims(key .. "_Emblem", 2.2 * s), set.c2, 1, {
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
	spawn(key .. "_Ring", CFrame.new(ground) * CFrame.new(0, 0.2 * s, 0) * CFrame.Angles(0, math.random() * 6.28, 0),
		dims(key .. "_Ring", 4.2 * s), set.c2, calm and 0.3 or 0.45, { curve = "RepPop", material = Enum.Material.ForceField, speed = speed })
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

-- (v3) Store try-on: plays set `key` once on `character` (heavy drive, CRITICAL drive + impact, set-done emblem)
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
local svc = SSS:FindFirstChild("LiftFXService") or Instance.new("Script")
svc.Name = "LiftFXService"; svc.Source = [=====[-- LiftFXService (7 Dec 2026, worker lift-fx). Which LIFT FX set a player has EQUIPPED (Config.LiftFX).
-- Ownership is the normal pass path: each set is a pass in Config.Monetization.Passes (key "LiftFX_<key>"), and
-- MonetizationService sets Player attribute "Pass_LiftFX_<key>" = true when owned (join check, purchase, owner gift).
-- Studio test: Player attribute "LiftFXTestOwn_<key>" = true counts as owned (Studio only).
-- Player attribute "LiftFX" = equipped key ("" = default effect); the server sets it only for an owned set, one at a time.
-- The perk (CRITICAL chance) reads it on the server: MachineService -> Config.LiftFX.CritFor(player:GetAttribute("LiftFX")).
-- Remote: ReplicatedStorage.Remotes.LiftFXEquip (RemoteFunction): InvokeServer(key or "") -> ok, equippedKey, reason
-- The choice persists in DataStore "LiftFXEquip_v1" (one small key per user; failures just fall back to default).
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Cfg = require(ReplicatedStorage.Shared.Config.LiftFX)
local store = nil
pcall(function() store = DataStoreService:GetDataStore("LiftFXEquip_v1") end)

local remotes = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage
local equipRF = remotes:FindFirstChild("LiftFXEquip")
if not equipRF then
	equipRF = Instance.new("RemoteFunction")
	equipRF.Name = "LiftFXEquip"
	equipRF.Parent = remotes
end

local function owns(player: Player, key: string): boolean
	local set = Cfg.Sets[key]
	if not set then return false end
	if RunService:IsStudio() and player:GetAttribute("LiftFXTestOwn_" .. key) then return true end
	return player:GetAttribute("Pass_" .. set.product) == true
end

local function save(player: Player, key: string)
	if not store then return end
	task.spawn(function() pcall(store.SetAsync, store, tostring(player.UserId), key) end)
end

local function equip(player: Player, key: string?): (boolean, string, string?)
	key = key or ""
	if key ~= "" and not owns(player, key) then return false, player:GetAttribute("LiftFX") or "", "not owned" end
	player:SetAttribute("LiftFX", key)
	save(player, key)
	return true, key, nil
end

equipRF.OnServerInvoke = function(player, key)
	if key ~= nil and typeof(key) ~= "string" then return false, player:GetAttribute("LiftFX") or "", "bad key" end
	if key and key ~= "" and not Cfg.Sets[key] then return false, player:GetAttribute("LiftFX") or "", "bad key" end
	return equip(player, key)
end

Players.PlayerAdded:Connect(function(player)
	player:SetAttribute("LiftFX", "")
	local saved = nil
	if store then pcall(function() saved = store:GetAsync(tostring(player.UserId)) end) end
	if typeof(saved) ~= "string" or not Cfg.Sets[saved] then saved = nil end
	local joinedAt = os.clock()
	for _, key in ipairs(Cfg.Order) do
		local function changed()
			if not player.Parent then return end
			if not owns(player, key) then
				if player:GetAttribute("LiftFX") == key then player:SetAttribute("LiftFX", "") end -- a gift taken back
			elseif key == saved and player:GetAttribute("LiftFX") == "" then
				player:SetAttribute("LiftFX", key) -- their saved choice, once its pass check lands
			elseif os.clock() - joinedAt > 20 then
				equip(player, key) -- bought (or gifted) during play: worn at once
			end
		end
		player:GetAttributeChangedSignal("Pass_" .. Cfg.Sets[key].product):Connect(changed)
		player:GetAttributeChangedSignal("LiftFXTestOwn_" .. key):Connect(changed)
		changed()
	end
end)
]=====]; svc.Parent = SSS
-- server: CRITICAL chance comes from the equipped set
local ms = SSS.Server.MachineService
local old = "session.nextBig = math.random() < Gains.BigRep.Chance"
local new = "session.nextBig = math.random() < require(game:GetService(\"ReplicatedStorage\").Shared.Config.LiftFX).CritFor(player:GetAttribute(\"LiftFX\")) -- (7 Dec) LIFT FX set crit"
if ms.Source:find(old, 1, true) then ms.Source = ms.Source:gsub(old:gsub("%p", "%%%0"), (new:gsub("%%", "%%%%"))); table.insert(log, "server crit") end
-- client: rep pop on your own normal reps (LiftFX.Rep is a no-op with no set)
local mc = SP.StarterPlayerScripts.MachineClient
local a = "if state.big or state.testBig then require(Shared.VFX.LiftFX).Critical(character, model, mine) end"
local b2 = "if state.big or state.testBig then require(Shared.VFX.LiftFX).Critical(character, model, mine) elseif mine then require(Shared.VFX.LiftFX).Rep(character) end -- (7 Dec) LIFT FX rep pop"
if mc.Source:find(a, 1, true) then mc.Source = mc.Source:gsub(a:gsub("%p", "%%%0"), (b2:gsub("%%", "%%%%"))); table.insert(log, "client rep") end

-- Monetization.Passes: the 5 LIFT FX passes (hidden until they get ids)
local mon = RS.Shared.Config.Monetization
if not mon.Source:find("LiftFX_Frost", 1, true) then
	local i = mon.Source:find('{ key = "HolidayPass"', 1, true)
	local ls = i and mon.Source:sub(1, i - 1):match(".*()" .. string.char(10))
	if ls then
		mon.Source = mon.Source:sub(1, ls) .. [=[	-- (7 Dec, worker lift-fx) LIFT FX sets: Blender lift effects + CRITICAL chance while equipped (Config.LiftFX, LiftFXService).
	-- liftfx = the set key (the Store's LIFT FX tab shows these, not the normal pass grid). Id from the Creator Hub (nil = hidden).
	{ key = "LiftFX_Frost", id = nil, liftfx = "Frost", name = "Frost Shatter", text = "LIFT FX: Ice spikes burst from the floor on every CRITICAL. +5% EXP on average while equipped (more CRITICAL reps).", price = 149 },
	{ key = "LiftFX_Inferno", id = nil, liftfx = "Inferno", name = "Inferno Stomp", text = "LIFT FX: Flames erupt and lava cracks the floor. +9% EXP on average while equipped (more CRITICAL reps).", price = 299 },
	{ key = "LiftFX_Thunder", id = nil, liftfx = "Thunder", name = "Thunder Slam", text = "LIFT FX: Lightning strikes down on your lift. +13% EXP on average while equipped (more CRITICAL reps).", price = 449 },
	{ key = "LiftFX_Galaxy", id = nil, liftfx = "Galaxy", name = "Galaxy Rift", text = "LIFT FX: A star rift opens under your feet. +16% EXP on average while equipped (more CRITICAL reps).", price = 699 },
	{ key = "LiftFX_Gold", id = nil, liftfx = "Gold", name = "Gold Titan", text = "LIFT FX: Gold pillars and a crown for the strongest lifts. +20% EXP on average while equipped (more CRITICAL reps).", price = 999 },
]=] .. mon.Source:sub(ls + 1)
		table.insert(log, "passes")
	else table.insert(log, "PASSES ANCHOR MISSING") end
end
local sets = RS:FindFirstChild("GymAssets") and RS.GymAssets:FindFirstChild("LiftFXSets")
table.insert(log, "sets:" .. (sets and #sets:GetChildren() or -1))
return table.concat(log, ", ")
