-- patch_hooks.luau (8 Dec 2026, worker lift-fx). Idempotent; run in Edit. Adds to the North Star aura:
--   Config.LiftFX.northStarCentre = "wings" | "dragon"   (the serpent dragon swaps in for the claws, no other edits)
--   NorthStarBig.OnRep / OnCrit / OnAttach / OnDetach events + NorthStarBig.Centre()  (LiftKits.NorthStar fires Rep/Crit)
local RS = game:GetService("ReplicatedStorage")
local log = {}
local function patch(m, pairs_, marker)
	local s = m.Source
	if string.find(s, marker, 1, true) then table.insert(log, m.Name .. ": already") return end
	for _, ab in pairs_ do
		local i, j = string.find(s, ab[1], 1, true)
		assert(i, m.Name .. " missing: " .. ab[1]:sub(1, 40))
		assert(not string.find(s, ab[1], j + 1, true), m.Name .. " dup: " .. ab[1]:sub(1, 40))
		s = s:sub(1, i - 1) .. ab[2] .. s:sub(j + 1)
	end
	m.Source = s
	table.insert(log, m.Name .. ": patched " .. #pairs_)
end
patch(RS.Shared.VFX.NorthStarBig, {
	{ [=====[local NorthStarBig = {}
NorthStarBig.__index = NorthStarBig
]=====], [=====[local NorthStarBig = {}
NorthStarBig.__index = NorthStarBig

-- HOOKS for other North Star pieces (8 Dec, founder: the serpent dragon by ns-gauntlets swaps in as the centrepiece).
--   NorthStarBig.OnRep:Connect(function(character, power) end)   -- every North Star rep (power ~0.55)
--   NorthStarBig.OnCrit:Connect(function(character) end)         -- every North Star critical
--   NorthStarBig.OnAttach:Connect(function(character, handle) end) / OnDetach:Connect(function(character) end)
--   NorthStarBig.Centre() -> "wings" | "dragon" (Config.LiftFX.northStarCentre); "dragon" = no claws are built here,
--   everything else (vortexes, crown flare, LiftKits.NorthStar bursts, north-star's ring / tip glows) stays.
-- Client only; fired for every wearer (you, others, the stand mannequin): check the character yourself.
local evRep, evCrit, evAttach, evDetach = Instance.new("BindableEvent"), Instance.new("BindableEvent"), Instance.new("BindableEvent"), Instance.new("BindableEvent")
NorthStarBig.OnRep, NorthStarBig.OnCrit, NorthStarBig.OnAttach, NorthStarBig.OnDetach = evRep.Event, evCrit.Event, evAttach.Event, evDetach.Event
function NorthStarBig.FireRep(character: Model, power: number?) evRep:Fire(character, power or 0.55) end
function NorthStarBig.FireCrit(character: Model) evCrit:Fire(character) end
function NorthStarBig.Centre(): string
	local ok, cfg = pcall(function() return require(ReplicatedStorage.Shared.Config.LiftFX) end)
	local v = ok and type(cfg) == "table" and cfg.northStarCentre
	return if v == "dragon" then "dragon" else "wings"
end
]=====] },
	{ [=====[	for i, phi in (if reduced then SPEC.fan4 else SPEC.fan6) do]=====], [=====[	for i, phi in (if NorthStarBig.Centre() == "dragon" then {} elseif reduced then SPEC.fan4 else SPEC.fan6) do]=====] },
	{ [=====[	self:SetLOD(ns and ns._lod or 0)
	return self]=====], [=====[	self:SetLOD(ns and ns._lod or 0)
	evAttach:Fire(character, self)
	return self]=====] },
	{ [=====[	if self._rig then self._rig:Destroy() end
end]=====], [=====[	if self._rig then self._rig:Destroy() end
	evDetach:Fire(self._char)
end]=====] },
}, [=====[NorthStarBig.OnRep]=====])
patch(RS.Shared.VFX.LiftKits.NorthStar, {
	{ [=====[	if h then h:Burst(0.55) end
	return true]=====], [=====[	if h then h:Burst(0.55) end
	Big.FireRep(character, 0.55)
	return true]=====] },
	{ [=====[	if h then h:Burst(1) end
	return false]=====], [=====[	if h then h:Burst(1) end
	Big.FireCrit(character)
	return false]=====] },
}, [=====[Big.FireRep]=====])
do
	local m = RS.Shared.Config.LiftFX
	local s = m.Source
	if string.find(s, "northStarCentre", 1, true) then table.insert(log, "Config: already") else
		local i, j = string.find(s, "LiftFX.ByAura = ", 1, true)
		assert(i, "Config: ByAura line missing")
		local eol = string.find(s, "\n", j, true)
		s = s:sub(1, eol) .. 'LiftFX.northStarCentre = "wings" -- (8 Dec) "wings" = NorthStarBig claws | "dragon" = the serpent dragon (ns-gauntlets) replaces them\n' .. s:sub(eol + 1)
		m.Source = s
		table.insert(log, "Config: added northStarCentre")
	end
end
return table.concat(log, " | ")
