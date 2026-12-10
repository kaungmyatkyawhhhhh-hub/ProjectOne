-- patch_sfx.luau (10 Dec 2026, worker lift-fx): LIFT KIT SOUNDS (owner-approved: North Star + ABSOLUTE ZERO sets, ids.json).
-- Run in EDIT mode. Backs up every script it touches to ServerStorage.LiftSfx_Before10Dec, applies plain-text edits (each
-- old text must occur exactly once), compile-checks everything (temp ModuleScripts), then writes with
-- ScriptEditorService:UpdateSourceAsync (MachineClient is over the 200k Source limit).
local SES = game:GetService("ScriptEditorService")
local RS, SPS = game.ReplicatedStorage, game.StarterPlayer.StarterPlayerScripts
local NL = string.char(10)

local jobs = {}
local function job(inst, edits) table.insert(jobs, { inst = inst, edits = edits }) end

-- 1) Config.Sounds: the kit sounds (Audio module: SoundGroups, mute, "Other Players' Sounds", others cap)
job(RS.Shared.Config.Sounds, {
	{ [==[	BigRep = { ids = { 1837830196 }, volume = 0.44, pitch = 0.03, group = "Gameplay", maxLength = 1.2 }, -- APM BOOM Deep Boom 02: a BIG REP]==],
	  [==[	BigRep = { ids = { 1837830196 }, volume = 0.44, pitch = 0.03, group = "Gameplay", maxLength = 1.2 }, -- APM BOOM Deep Boom 02: a BIG REP
	-- (10 Dec, owner-approved LIFT KIT SOUNDS, our own synth, vault Art/LiftVFX/sfx) a limited aura's lift kit: Rep = a soft layer
	-- under the clank (yours only), Sting = replaces BigRep / SetComplete, StingFar = another player's sting (quiet, 40 studs),
	-- Equip = you put the aura on / the Store preview. Picked by Shared.VFX.LiftFX (Config.LiftFX.Sfx).
	LiftKitNorthStarRep = { ids = { 127808218861704, 127289299877046, 95049177742898 }, volume = 0.6, pitch = 0.05, group = "Gameplay", maxLength = 0.4 },
	LiftKitNorthStarSting = { ids = { 76023755256583 }, volume = 0.5, pitch = 0.02, group = "Gameplay", maxLength = 1.4 },
	LiftKitNorthStarStingFar = { ids = { 76023755256583 }, volume = 0.13, pitch = 0.02, group = "Gameplay", range = { 6, 40 }, maxLength = 1.4 },
	LiftKitNorthStarEquip = { ids = { 105722616800103 }, volume = 0.45, group = "Gameplay", maxLength = 1.3 },
	LiftKitAbsoluteZeroRep = { ids = { 103229527421586, 134596029088940, 77898905570462 }, volume = 0.6, pitch = 0.05, group = "Gameplay", maxLength = 0.4 },
	LiftKitAbsoluteZeroSting = { ids = { 124755586954578 }, volume = 0.5, pitch = 0.02, group = "Gameplay", maxLength = 1.5 },
	LiftKitAbsoluteZeroStingFar = { ids = { 124755586954578 }, volume = 0.13, pitch = 0.02, group = "Gameplay", range = { 6, 40 }, maxLength = 1.5 },
	LiftKitAbsoluteZeroEquip = { ids = { 82307890586023 }, volume = 0.45, group = "Gameplay", maxLength = 1.3 },]==] },
})

-- 2) Config.LiftFX: which kits have sounds + the gaps
job(RS.Shared.Config.LiftFX, {
	{ [==[-- fallback map (aura id -> kit) for auras whose Config.Auras entry has no `liftfx` field yet]==],
	  [==[-- (10 Dec, owner: "different sound effects for custom lifting vfx", like Valorant skins) kit -> Config.Sounds prefix
-- ("<prefix>Rep/Sting/StingFar/Equip"). A kit not listed keeps today's sounds (Clank / BigRep / SetComplete).
LiftFX.Sfx = { NorthStar = "LiftKitNorthStar", AbsoluteZero = "LiftKitAbsoluteZero" }
LiftFX.SfxRepGap = 0.35   -- s: a rep sound at most this often (faster taps skip the layer)
LiftFX.SfxStingGap = 1.5  -- s: one sting per lifter (a CRITICAL that also ends the set = one sting)

-- fallback map (aura id -> kit) for auras whose Config.Auras entry has no `liftfx` field yet]==] },
})

-- 3) Shared.VFX.LiftFX: play them
job(RS.Shared.VFX.LiftFX, {
	{ [==[local function claimOther(seconds: number)
	othersActive += 1
	task.delay(seconds, function() othersActive -= 1 end)
end]==], [==[local function claimOther(seconds: number)
	othersActive += 1
	task.delay(seconds, function() othersActive -= 1 end)
end

-- (10 Dec, owner-approved LIFT KIT SOUNDS) a kit's OWN sounds (Config.LiftFX.Sfx -> Config.Sounds "<prefix>Rep/Sting/
-- StingFar/Equip", played through Shared.Audio: groups, mute, "Other Players' Sounds", its others cap). Yours: 2D, full volume;
-- others: the sting only, 3D, quiet, 40 studs. Rep at most every SfxRepGap s, one sting per SfxStingGap s per lifter.
-- Preview bodies (forced) stay silent here: Preview plays its own once-per-selection set.
local audioMod = nil
local function audio()
	if audioMod == nil then
		local ok, m = pcall(function() return require(ReplicatedStorage.Shared.Audio) end)
		audioMod = ok and m or false
	end
	return audioMod or nil
end
local sfxLast = setmetatable({}, { __mode = "k" })
local function sfxPrefix(key): string?
	return SETCFG and SETCFG.Sfx and key and SETCFG.Sfx[key] or nil
end
local function kitSound(character, key, kind: string, volume: number?): boolean
	local prefix, A = sfxPrefix(key), audio()
	if not prefix or not A or not character then return false end
	if forced[character] then return true end
	local last = sfxLast[character] or {}
	sfxLast[character] = last
	local now = os.clock()
	local gap = if kind == "Rep" then (SETCFG.SfxRepGap or 0.35) elseif kind == "Sting" then (SETCFG.SfxStingGap or 1.5) else 0.5
	if last[kind] and now - last[kind] < gap then return true end
	last[kind] = now
	local opts = if volume then { volume = volume } else nil
	if character == (Players.LocalPlayer and Players.LocalPlayer.Character) then
		pcall(A.Play2D, prefix .. kind, opts)
	elseif kind == "Sting" then
		local root = character:FindFirstChild("HumanoidRootPart")
		if root then pcall(A.PlayAt, prefix .. "StingFar", root, opts) end
	end
	return true
end]==] },
	{ [==[		if isLocal == false then claimOther(1.2) end
		local kit = kitFor(set)]==], [==[		if isLocal == false then claimOther(1.2) end
		kitSound(character, key, "Sting") -- (10 Dec) the kit's sting (yours 2D; others quiet 3D)
		local kit = kitFor(set)]==] },
	{ [==[function LiftFX.Rep(character)
	local set, key = setFor(character)
	if not set then return end]==], [==[function LiftFX.Rep(character)
	local set, key = setFor(character)
	if not set then return end
	kitSound(character, key, "Rep") -- (10 Dec) the kit's soft rep layer (yours only)]==] },
	{ [==[-- (v3) Store try-on (the aura card preview): plays kit `key` once on `character` (heavy drive, CRITICAL drive + impact, set-done emblem)
-- (7 Dec, north-star) quiet = a display (the North Star stand mannequin): no camera kick for the viewer
function LiftFX.Preview(character, key: string, quiet: boolean?)
	if not (SETCFG and SETCFG.Sets[key]) then return { Destroy = function() end } end]==],
	  [==[-- (10 Dec) the kit sting for YOUR character, if your kit has sounds: true = the kit handled it (skip BigRep / SetComplete)
function LiftFX.Sting(character, volume: number?): boolean
	if not character then return false end
	local set, key = setFor(character)
	if not set or not sfxPrefix(key) then return false end
	kitSound(character, key, "Sting", volume)
	return true
end

-- (v3) Store try-on (the aura card preview): plays kit `key` once on `character` (heavy drive, CRITICAL drive + impact, set-done emblem)
-- (7 Dec, north-star) quiet = a display (the North Star stand mannequin): no camera kick for the viewer
-- (10 Dec) withSound = the Store just selected this aura: its sound set once (equip, a rep, the sting), 2D, on the beats
function LiftFX.Preview(character, key: string, quiet: boolean?, withSound: boolean?)
	if not (SETCFG and SETCFG.Sets[key]) then return { Destroy = function() end } end
	local prefix, A = sfxPrefix(key), audio()
	if withSound and prefix and A then
		pcall(A.Play2D, prefix .. "Equip", { volume = 0.8 })
		task.delay(0.7, function() pcall(A.Play2D, prefix .. "Rep") end)
		task.delay(1.65, function() pcall(A.Play2D, prefix .. "Sting") end)
	end]==] },
})

-- 4) MachineClient: the kit sting replaces BigRep / SetComplete (no new locals: it is at the 200-local limit)
job(SPS.MachineClient, {
	{ [==[		if state.big then Audio.Play2D("BigRep") end]==],
	  [==[		if state.big and not require(Shared.VFX.LiftFX).Sting(character) then Audio.Play2D("BigRep") end -- (10 Dec: a lift kit's own sting)]==] },
	{ [==[		Audio.Play2D("BigRep")
	elseif character and not setDone]==], [==[		if not require(Shared.VFX.LiftFX).Sting(character) then Audio.Play2D("BigRep") end -- (10 Dec: a lift kit's own sting)
	elseif character and not setDone]==] },
	{ [==[			Audio.Play2D("BigRep")
		end
	end
	-- (4 Dec, RED zone)]==], [==[			if not require(Shared.VFX.LiftFX).Sting(character) then Audio.Play2D("BigRep") end -- (10 Dec: a lift kit's own sting)
		end
	end
	-- (4 Dec, RED zone)]==] },
	{ [==[		Audio.Play2D("SetComplete")
		if character then chalkPuff(character, 20)]==], [==[		if not require(Shared.VFX.LiftFX).Sting(character, 0.8) then Audio.Play2D("SetComplete") end -- (10 Dec: a lift kit's sting, 80%)
		if character then chalkPuff(character, 20)]==] },
})

-- 5) LimitedShop: the selected aura's sound set plays once (the preview loops its look every beat; the sound doesn't)
job(RS.Shared.UI.LimitedShop, {
	{ [==[stage.liftT, stage.nextLift = -1, os.clock() + 1.6]==], [==[stage.liftT, stage.nextLift = -1, os.clock() + 1.6
	stage.sfxOnce = true -- (10 Dec) the kit's sound set plays on the first beat after you pick this aura]==] },
	{ [==[pcall(LiftFX.Preview, stage.body, liftKey, true)]==], [==[pcall(LiftFX.Preview, stage.body, liftKey, true, stage.sfxOnce) stage.sfxOnce = false]==] },
})

-- 6) new LocalScript: YOUR equip sound
local EQUIP_SRC = [==[-- LiftKitEquipClient (10 Dec 2026, worker lift-fx; owner-approved LIFT KIT SOUNDS). When YOU put on a limited aura whose lift
-- kit has sounds (Config.LiftFX.Sfx), its Equip sound plays once (2D, through Shared.Audio). Not on join / respawn.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cfg = require(Shared:WaitForChild("Config"):WaitForChild("LiftFX"))
local Audio = require(Shared:WaitForChild("Audio"))

local ready = false
task.delay(8, function() ready = true end) -- (the saved aura arriving on join is not an equip)
local last = player:GetAttribute("Aura")
player:GetAttributeChangedSignal("Aura"):Connect(function()
	local now = player:GetAttribute("Aura")
	if now == last then return end
	last = now
	if not ready or not Cfg.ForAura or not Cfg.Sfx then return end
	local key = Cfg.ForAura(now)
	local prefix = key and Cfg.Sfx[key]
	if prefix then pcall(Audio.Play2D, prefix .. "Equip") end
end)
]==]

-- apply to strings
local out = {}
for _, j in ipairs(jobs) do
	local s = j.inst.Source
	for _, e in ipairs(j.edits) do
		local old, new = e[1], e[2]
		local a, b = string.find(s, old, 1, true)
		assert(a, j.inst:GetFullName() .. " not found: " .. string.sub(old, 1, 80))
		assert(not string.find(s, old, b + 1, true), j.inst:GetFullName() .. " found twice: " .. string.sub(old, 1, 80))
		s = string.sub(s, 1, a - 1) .. new .. string.sub(s, b + 1)
	end
	table.insert(out, { inst = j.inst, src = s })
end
local function setSource(inst, src) SES:UpdateSourceAsync(inst, function() return src end) end
-- compile check
local checks = table.clone(out)
table.insert(checks, { name = "LiftKitEquipClient", src = EQUIP_SRC })
for _, o in ipairs(checks) do
	local probe = Instance.new("ModuleScript")
	probe.Name = "LiftSfxCompileProbe"
	probe.Parent = game.ServerStorage
	local okSet, err = pcall(setSource, probe, "do return {} end" .. NL .. o.src)
	local ok = false
	if okSet then ok, err = pcall(require, probe) end
	probe:Destroy()
	assert(ok, "compile failed in " .. (o.inst and o.inst.Name or o.name) .. ": " .. tostring(err))
end
-- back up, then write
local backup = game.ServerStorage:FindFirstChild("LiftSfx_Before10Dec") or Instance.new("Folder")
backup.Name = "LiftSfx_Before10Dec"
backup.Parent = game.ServerStorage
for _, o in ipairs(out) do
	if not backup:FindFirstChild(o.inst.Name) then
		local c = o.inst:Clone()
		for _, child in ipairs(c:GetChildren()) do child:Destroy() end
		c.Parent = backup
	end
end
for _, o in ipairs(out) do setSource(o.inst, o.src) end
local l = SPS:FindFirstChild("LiftKitEquipClient") or Instance.new("LocalScript")
l.Name = "LiftKitEquipClient"
l.Parent = SPS
setSource(l, EQUIP_SRC)
return "lift kit sounds patched: " .. #out .. " scripts + LiftKitEquipClient, compile ok"
