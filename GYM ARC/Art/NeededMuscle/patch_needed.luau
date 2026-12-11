-- patch_needed.luau (10 Dec 2026, worker lift-fx): NEEDED MUSCLE. Run in EDIT mode AFTER Art/StationMarkers/patch_markers.luau
-- (it edits the double-outline code that patch adds). The runner first sets:
--   _G.LIFTFX_NEEDED_MODULE = <Art/NeededMuscle/NeededMuscles.luau>      -> ReplicatedStorage.Shared.NeededMuscles (ModuleScript)
--   _G.LIFTFX_NEEDED_GLOW   = <Art/NeededMuscle/NeededGlowClient.luau>   -> StarterPlayerScripts.NeededGlowClient (LocalScript)
-- Edits: MachineService (x1.25 EXP on a needed machine), MachineClient (the shown gain counts it too), MachineSignsClient (the
-- warm-gold double outline + "+25% NEEDED" in the diamond on needed machines). Each old text must occur exactly once;
-- everything is compile-checked (temp ModuleScript) before anything is written.
local RS, SSS, SPS = game.ReplicatedStorage, game.ServerScriptService, game.StarterPlayer.StarterPlayerScripts
local MODULE_SRC, GLOW_SRC = _G.LIFTFX_NEEDED_MODULE, _G.LIFTFX_NEEDED_GLOW
assert(type(MODULE_SRC) == "string" and #MODULE_SRC > 500, "set _G.LIFTFX_NEEDED_MODULE first")
assert(type(GLOW_SRC) == "string" and #GLOW_SRC > 500, "set _G.LIFTFX_NEEDED_GLOW first")
assert(string.find(SPS.MachineSignsClient.Source, "SignEdgeOuter", 1, true), "run patch_markers.luau first")

local jobs = {}
local function job(inst, edits) table.insert(jobs, { inst = inst, edits = edits }) end

job(SSS.Server.MachineService, {
	{ [==[	-- (4 Dec) a failed RED rep: FailShare of its EXP (no stamina back)]==],
	  [==[	-- (10 Dec, NEEDED MUSCLE, owner-approved) a machine that trains a group the NEXT card needs ("NEEDS CORE, SHOULDERS") pays
	-- x1.25 EXP while it's needed (Shared/NeededMuscles: the card's own rule)
	if machine.trains ~= "Stamina" then
		local okN, needMult = pcall(function() return require(ReplicatedStorage.Shared.NeededMuscles).BonusFor(data, machine) end)
		if okN and type(needMult) == "number" and needMult ~= 1 then
			for muscleId, amount in pairs(xp) do xp[muscleId] = amount * needMult end
		end
	end
	-- (4 Dec) a failed RED rep: FailShare of its EXP (no stamina back)]==] },
})

job(SPS.MachineClient, {
	{ [==[* (state.failed and Gains.Zones.FailShare or 1) * (Gains.Zones.Bonus[machineModel:GetAttribute("Zone") or "Green"] or 1)]==],
	  [==[* (state.failed and Gains.Zones.FailShare or 1) * (Gains.Zones.Bonus[machineModel:GetAttribute("Zone") or "Green"] or 1) * require(Shared.NeededMuscles).BonusFor(ClientData.Get(), machine) --[[10 Dec: NEEDED MUSCLE, as the server]]]==] },
})

job(SPS.MachineSignsClient, {
	-- the gold
	{ [==[local UIConfig = require(Config.UI)
]==], [==[local UIConfig = require(Config.UI)
-- (10 Dec, NEEDED MUSCLE) a machine that trains a group the NEXT card needs: the double outline in warm gold, "+25% NEEDED"
local NeededMuscles = require(Shared.NeededMuscles)
local NEED_GOLD = Color3.fromRGB(255, 205, 95)
]==] },
	-- the line in the diamond (plain outlined text, the kit's gold; no plate)
	{ [==[local shareLabel = stroked(scaledText({ Position = UDim2.fromScale(0.15, 0.78), Size = UDim2.fromScale(0.7, 0.18), FontFace = Theme.Fonts.Bold, TextColor3 = SIGN.Red, Parent = safe }, 1, 36), 2)]==],
	  [==[local shareLabel = stroked(scaledText({ Position = UDim2.fromScale(0.15, 0.78), Size = UDim2.fromScale(0.7, 0.18), FontFace = Theme.Fonts.Bold, TextColor3 = SIGN.Red, Parent = safe }, 1, 36), 2)
local needLabel = stroked(scaledText({ Position = UDim2.fromScale(0.1, 0.02), Size = UDim2.fromScale(0.8, 0.13), FontFace = Theme.Fonts.Bold, TextColor3 = Theme.Colors.Gold,
	Text = NeededMuscles.BonusText, Visible = false, Parent = safe }, 1, 26), 2)]==] },
	-- fill: is this machine needed? tint + line (the drawing cache keys on it too)
	{ [==[	local lockNow = if machine.armWrestle then nil else lockText(machine, model)
	if drawn.model == model and drawn.lock == lockNow then return end
	drawn.model, drawn.lock = model, lockNow]==],
	  [==[	local lockNow = if machine.armWrestle then nil else lockText(machine, model)
	local needNow = not machine.armWrestle and lockNow == nil and machine.trains ~= "Stamina" and not UIBus.InTutorial() -- (kid sims: off in the tutorial)
		and NeededMuscles.Helps(machine, NeededMuscles.FromText(player:GetAttribute("SpurtNeeds")))
	setNeedTint(needNow)
	if drawn.model == model and drawn.lock == lockNow and drawn.need == needNow then return end
	drawn.model, drawn.lock, drawn.need = model, lockNow, needNow
	needLabel.Visible = needNow
	-- (room for the line: the body figure moves down a little and shrinks while it shows)
	figureSlot.Position = UDim2.fromScale(0.5, if needNow then 0.15 else 0.02)
	figureSlot.Size = UDim2.fromScale(if needNow then 0.4 else 0.5, if needNow then 0.4 else 0.5)]==] },
	-- setNeedTint, before fill
	{ [==[local drawn = { model = nil, lock = nil }]==], [==[local drawn = { model = nil, lock = nil, need = nil }
local tintGold = false
function setNeedTint(on: boolean)
	if on == tintGold then return end
	tintGold = on
	local c = if on then NEED_GOLD else SIGN.Edge
	for _, p in ipairs(edges) do p.Color = c end
	for _, p in ipairs(outerEdges) do p.Color = c end
	for _, p in ipairs(floorStrips) do p.Color = c end
	for _, p in ipairs(floorOuter) do p.Color = c end
	for _, g in ipairs(floorGlow) do g.band.BackgroundColor3 = c end
	glowImage.ImageColor3 = c
	glow.Color = c
end]==] },
})

-- forward declaration for setNeedTint (fill is above the floor parts' users; a global would leak): make it a local declared early
job(SPS.MachineSignsClient, {
	{ [==[local NEED_GOLD = Color3.fromRGB(255, 205, 95)
]==], [==[local NEED_GOLD = Color3.fromRGB(255, 205, 95)
local setNeedTint -- (defined next to fill)
]==] },
	{ [==[function setNeedTint(on: boolean)]==], [==[setNeedTint = function(on: boolean)]==] },
})

-- apply to strings, compile-check all, then write all
local out = {}
local pending = {}
for _, j in ipairs(jobs) do
	local s = pending[j.inst] or j.inst.Source
	for _, e in ipairs(j.edits) do
		local old, new = e[1], e[2]
		local a, b = string.find(s, old, 1, true)
		assert(a, j.inst.Name .. " not found: " .. string.sub(old, 1, 70))
		assert(not string.find(s, old, b + 1, true), j.inst.Name .. " found twice: " .. string.sub(old, 1, 70))
		s = string.sub(s, 1, a - 1) .. new .. string.sub(s, b + 1)
	end
	pending[j.inst] = s
end
for inst, src in pairs(pending) do table.insert(out, { inst = inst, src = src }) end
table.insert(out, { src = MODULE_SRC, make = function()
	local m = RS.Shared:FindFirstChild("NeededMuscles") or Instance.new("ModuleScript")
	m.Name = "NeededMuscles"
	m.Source = MODULE_SRC
	m.Parent = RS.Shared
end })
table.insert(out, { src = GLOW_SRC, make = function()
	local l = SPS:FindFirstChild("NeededGlowClient") or Instance.new("LocalScript")
	l.Name = "NeededGlowClient"
	l.Source = GLOW_SRC
	l.Parent = SPS
end })
for _, o in ipairs(out) do
	local probe = Instance.new("ModuleScript")
	probe.Source = "do return {} end" .. string.char(10) .. o.src
	local ok, err = pcall(require, probe)
	probe:Destroy()
	assert(ok, "compile failed in " .. (o.inst and o.inst.Name or "new script") .. ": " .. tostring(err))
end
for _, o in ipairs(out) do
	if o.make then o.make() else o.inst.Source = o.src end
end
return "needed muscle patched: " .. #out .. " scripts, compile ok"
