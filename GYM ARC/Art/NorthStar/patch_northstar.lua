-- North Star patch (7 Dec 2026, worker north-star). Run in Edit via execute_luau. Each edit must match exactly once, or
-- the whole patch stops before writing anything. Every edited script must pass loadstring.
local SES = game:GetService("ScriptEditorService")
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local SP = game:GetService("StarterPlayer")

local function count(s, sub)
	local n, i = 0, 1
	while true do
		local a, b = string.find(s, sub, i, true)
		if not a then return n end
		n += 1; i = b + 1
	end
end

local EDITS = {}
local function edit(inst, old, new) table.insert(EDITS, { inst = inst, old = old, new = new }) end

local Config = RS.Shared.Config
------------------------------------------------------------------ Config.Auras
edit(Config.Auras, [[	-- (7 Dec, payer-conversion) a LIMITED aura (Config/Limiteds "NorthStar": max 500 numbered copies, 799 R$, Christmas only). Look
	-- only: NO perk, ever (limiteds are prestige, never power). Owned through LimitedService (data.auras.owned). Placeholder
	-- look (the royal preset) + icon until its own VFX and orb are made.
	{ id = "NorthStar", vfx = "royal",]], [[	-- (7 Dec, payer-conversion) a LIMITED aura (Config/Limiteds "NorthStar": max 500 numbered copies, 799 R$, Christmas only).
	-- Owned through LimitedService (data.auras.owned). (7 Dec, north-star, owner: "boosts are gonna be crazy too") it has
	-- REAL power now: Auras.Perks.NorthStar + Auras.NorthStar below (+100% EXP, 2X COINS, STARLIGHT). Its own look:
	-- the "north_star" preset (Shared/VFX/AuraVFX) + Shared/VFX/NorthStarFX (Blender crown, halo, constellation, trails,
	-- starburst; vault GYM ARC/Art/NorthStar).
	{ id = "NorthStar", vfx = "north_star",]])
edit(Config.Auras, [[	BlizzardAura = { exp = 0.08, text = "+8% EXP" },
}]], [[	BlizzardAura = { exp = 0.08, text = "+8% EXP" },
	-- (7 Dec, north-star) the LIMITED North Star: +100% EXP (ADDS like every boost: a new lifter's EXP doubles, ~+25% at
	-- 6'0", so the boards stay fair), plus Auras.NorthStar below (2X coins + STARLIGHT). Sim: Calc/revenue/northstar_boost_sim.txt
	NorthStar = { exp = 1.0, text = "+100% EXP, 2X Coins, Starlight" },
}
-- (7 Dec, north-star) the North Star's extra perks while worn (AuraService):
--   coins      MULTIPLIES the coin total like the 2x Coins pass (BoostService "NorthStarCoins", in its MULTIPLIED list)
--   starlight  you and every player within `radius` studs of a North Star wearer get +`exp` EXP (one source, never
--              stacks from several wearers; free players gain from standing near one). Checked every `every` s.
Auras.NorthStar = { coins = 2, starlight = { radius = 30, exp = 0.10, every = 2 } }]])

------------------------------------------------------------------ Config.Limiteds
edit(Config.Limiteds, [[--  * cosmetic / prestige only (an aura with NO perk, a skin, a badge): never power, never anything that blocks free progress.]],
	[[--  * never anything that blocks free progress. (7 Dec, owner: "boosts are gonna be crazy too": the North Star has real
--    power, Config/Auras.Perks.NorthStar; it ADDS like every boost and free players near a wearer gain from it too.)]])
edit(Config.Limiteds, [[text = "A Christmas aura. At most 500 will ever exist, and it is never sold again after 7 Jan. Look only: no stat boost.",]],
	[[text = "A Christmas aura: +100% EXP, 2X Coins and Starlight (+10% EXP for every player near you). At most 500 will ever exist, and it is never sold again after 7 Jan.",]])

------------------------------------------------------------------ BoostService
local Server = SSS.Server
edit(Server.BoostService, [[local MULTIPLIED = { PassDoubleGains = true, PassDoubleCoins = true }]],
	[[-- (7 Dec, north-star) the North Star's 2X COINS multiplies too (Config/Auras.NorthStar.coins)
local MULTIPLIED = { PassDoubleGains = true, PassDoubleCoins = true, NorthStarCoins = true }]])

------------------------------------------------------------------ AuraService
edit(Server.AuraService, [[	else
		BoostService.SetPlayer(player, "Aura", nil)
	end
	PlayerData.RefreshMaxStamina(player)]], [[	else
		BoostService.SetPlayer(player, "Aura", nil)
	end
	-- (7 Dec, north-star) the North Star's 2X COINS (multiplied, BoostService) while worn; its STARLIGHT is AuraService.Starlight
	BoostService.SetPlayer(player, "NorthStarCoins", if worn == "NorthStar" then { coins = Auras.NorthStar.coins } else nil)
	PlayerData.RefreshMaxStamina(player)]])
edit(Server.AuraService, [[-- (prompt 61) the worn aura again (its STYLE colour changed: StyleService)]], [[-- (7 Dec, north-star) STARLIGHT: every player within Auras.NorthStar.starlight.radius studs of a North Star wearer (the
-- wearer too) gets +exp EXP (BoostService source "Starlight", one source however many wearers are near). The player
-- attribute "Starlight" = the nearest wearer's name, for the client. Runs every `every` seconds; cheap (wearers x players).
local starlightOn = {}
function AuraService.Starlight()
	local S = Auras.NorthStar.starlight
	local BoostService = require(script.Parent.BoostService)
	local wearers = {}
	for _, p in ipairs(Players:GetPlayers()) do
		local root = p:GetAttribute("Aura") == "NorthStar" and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if root then table.insert(wearers, { name = p.DisplayName, pos = root.Position }) end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		local from = nil
		if root then
			local best = S.radius
			for _, w in ipairs(wearers) do
				local d = (w.pos - root.Position).Magnitude
				if d <= best then best, from = d, w.name end
			end
		end
		if (from ~= nil) ~= (starlightOn[p] == true) then
			starlightOn[p] = from ~= nil or nil
			BoostService.SetPlayer(p, "Starlight", if from then { gains = 1 + S.exp } else nil)
		end
		if p:GetAttribute("Starlight") ~= from then p:SetAttribute("Starlight", from) end
	end
end
Players.PlayerRemoving:Connect(function(p) starlightOn[p] = nil end)
task.spawn(function()
	while true do
		task.wait(Auras.NorthStar.starlight.every)
		local ok, err = pcall(AuraService.Starlight)
		if not ok then warn("[Starlight]", err) end
	end
end)

-- (prompt 61) the worn aura again (its STYLE colour changed: StyleService)]])

------------------------------------------------------------------ AuraVFX: the north_star preset (gold + ice, frost wisps), no generic flare
local VFX = RS.Shared.VFX
edit(VFX.AuraVFX, [[	shadow     = { set = "shadow",    main = C(150,150,165), hot = C(235,235,245) },
}]], [[	shadow     = { set = "shadow",    main = C(150,150,165), hot = C(235,235,245) },
	-- (7 Dec, north-star) NORTH STAR: icy wisps + an ice / gold flame loop; its own layers and its STARBURST are
	-- Shared/VFX/NorthStarFX (AuraClient builds both), so the generic star + pillar flare is off (noFlare)
	north_star = { set = "frost",     main = C(124,203,255), hot = C(255,233,153), noFlare = true },
}]])
edit(VFX.AuraVFX, [[	local self = setmetatable({ _layers = {}, _power = 0, _lod = 0, _owned = {}, _conns = {}, _share = 1, _top = top }, AuraVFX)]],
	[[	local self = setmetatable({ _layers = {}, _power = 0, _lod = 0, _owned = {}, _conns = {}, _share = 1, _top = top, _noFlare = P.noFlare == true }, AuraVFX)]])
edit(VFX.AuraVFX, [[	if self._lod > 0 or reducedMotion() then return end
	self._flareStar:Emit(1)
	self._flarePillar:Emit(1)]], [[	if self._lod > 0 or reducedMotion() then return end
	if not self._noFlare then
		self._flareStar:Emit(1)
		self._flarePillar:Emit(1)
	end]])

------------------------------------------------------------------ AuraClient: NorthStarFX rides in the prestige slot + mannequins
local AuraClient = SP.StarterPlayerScripts.AuraClient
edit(AuraClient, [[local PRESTIGE_LAYER = false]], [[local PRESTIGE_LAYER = false
-- (7 Dec, north-star) the NORTH STAR's own layers (Blender crown, halo, constellation, trails, starburst) ride in the same
-- slot as the prestige layer: built, powered, LOD'd, burst and destroyed with the effect
local NorthStarFX = require(Shared.VFX.NorthStarFX)
local function isNorthStar(preset) return type(preset) == "string" and (string.match(preset, "^(.-)@") or preset) == NorthStarFX.Preset end]])
edit(AuraClient, [[			if PRESTIGE_LAYER then okP, prestige = pcall(AuraPrestige.Build, character, Auras.TierOfLook(preset), main, hot) end]],
	[[			if isNorthStar(preset) then okP, prestige = pcall(NorthStarFX.Build, character, { others = other ~= player })
			elseif PRESTIGE_LAYER then okP, prestige = pcall(AuraPrestige.Build, character, Auras.TierOfLook(preset), main, hot) end]])

------------------------------------------------------------------ StoreClient: the card text states the real numbers
local Store = SP.StarterPlayerScripts.StoreClient
edit(Store, [[YOURS: #%d OF %s</font>\nYour own numbered copy\nWear it from ITEMS > AURAS\nLook only: no stat boost']],
	[[YOURS: #%d OF %s</font>\n+100%% EXP · 2X Coins · Starlight\nWear it from ITEMS > AURAS\nYour own numbered copy']])
edit(Store, [[%s / %s LEFT</font>\nAt most %s will ever exist\nEach copy has its own number\nOn sale until %s. Look only', Kit.Format(left or 0), cap, cap, limitedEnds(lim))]],
	[[%s / %s LEFT</font>\n+100%% EXP · 2X Coins\nStarlight: +10%% EXP for players near you\nAt most %s will ever exist · until %s', Kit.Format(left or 0), cap, cap, limitedEnds(lim))]])

------------------------------------------------------------------ check, then write
local newSrc = {}
for _, e in ipairs(EDITS) do
	local src = newSrc[e.inst] or e.inst.Source
	local n = count(src, e.old)
	if n ~= 1 then error(("edit not unique in %s: %d matches for %q"):format(e.inst:GetFullName(), n, string.sub(e.old, 1, 80))) end
	local a, b = string.find(src, e.old, 1, true)
	newSrc[e.inst] = string.sub(src, 1, a - 1) .. e.new .. string.sub(src, b + 1)
end
for inst, src in pairs(newSrc) do
	local fn, err = loadstring(src)
	if not fn then error("loadstring failed for " .. inst:GetFullName() .. ": " .. tostring(err)) end
end
local out = {}
for inst, src in pairs(newSrc) do
	SES:UpdateSourceAsync(inst, function() return src end)
	table.insert(out, inst.Name)
end
return "patched: " .. table.concat(out, ", ")
