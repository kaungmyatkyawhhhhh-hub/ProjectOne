-- ABSOLUTE ZERO drop install (worker absolute-zero, 8 Dec 2026). Paste into execute_luau (Edit) AFTER:
--   1. the founder says the publish is out (don't save over the release candidate before),
--   2. GymAssets.AbsoluteZeroVFX + GymAssets.AbsoluteZeroHaloVFX are inserted (insert_asset of the two glb models),
--   3. MODULES below are filled from the files (this script reads them from the AZ_SRC folder if present: put
--      StringValues AbsoluteZeroFX / ZeroHaloFX / ZeroHaloClient with the file text in ServerStorage.AZ_SRC first).
-- Idempotent: every patch checks its marker first. Prints what it did.
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local Shared = RS:WaitForChild("Shared")
local src = game:GetService("ServerStorage"):FindFirstChild("AZ_SRC")
local log = {}
local function put(parent, class, name, text)
	if not text then table.insert(log, "skip " .. name .. " (no source)") return end
	local s = parent:FindFirstChild(name) or Instance.new(class)
	s.Name = name
	s.Source = text
	s.Parent = parent
	table.insert(log, "wrote " .. s:GetFullName())
end
local function text(n) local v = src and src:FindFirstChild(n) return v and v.Value or nil end
put(Shared.VFX, "ModuleScript", "AbsoluteZeroFX", text("AbsoluteZeroFX"))
put(Shared.VFX, "ModuleScript", "ZeroHaloFX", text("ZeroHaloFX"))
put(SSS, "LocalScript", "ZeroHaloClient", text("ZeroHaloClient"))

local function patch(script, marker, find, repl)
	local s = script.Source
	if string.find(s, marker, 1, true) then table.insert(log, "ok " .. script.Name .. " (" .. marker .. ")") return end
	local a, b = string.find(s, find, 1, true)
	if not a then table.insert(log, "MISS " .. script.Name .. ": " .. string.sub(find, 1, 50)) return end
	script.Source = string.sub(s, 1, a - 1) .. repl .. string.sub(s, b + 1)
	table.insert(log, "patched " .. script.Name .. " (" .. marker .. ")")
end

-- AuraVFX: fallback presets (used only if the mesh set is missing; also makes AuraVFX.Valid true for the two looks)
patch(Shared.VFX.AuraVFX, "absolute_zero =",
	"	north_star = { set = \"frost\",     main = C(124,203,255), hot = C(255,233,153), noFlare = true, noRibbons = true },",
	"	north_star = { set = \"frost\",     main = C(124,203,255), hot = C(255,233,153), noFlare = true, noRibbons = true },\n" ..
	"	-- ABSOLUTE ZERO drop (19 Dec): whole mesh auras in Shared/VFX/AbsoluteZeroFX; these are the fallbacks\n" ..
	"	absolute_zero = { set = \"frost\", main = C(111,211,247), hot = C(255,255,255), noFlare = true, noRibbons = true },\n" ..
	"	whiteout   = { set = \"frost\",     main = C(232,244,255), hot = C(184,196,214), noRibbons = true },")

-- AuraClient: AZ looks build AbsoluteZeroFX (whole aura) like North Star
local AZ_HEAD = "\n-- (8 Dec, absolute-zero) ABSOLUTE ZERO + WHITEOUT are whole Blender-mesh auras (Shared/VFX/AbsoluteZeroFX)\n" ..
	"local okAZ, AbsoluteZeroFX = pcall(require, Shared.VFX.AbsoluteZeroFX)\n" ..
	"local function azPreset(preset) local p = type(preset) == \"string\" and (string.match(preset, \"^(.-)@\") or preset) return okAZ and p and AbsoluteZeroFX.Presets[p] and p or nil end\n"
for _, sc in { SSS:FindFirstChild("AuraClient") } do
	patch(sc, "okAZ, AbsoluteZeroFX",
		"local function isNorthStar(preset) return type(preset) == \"string\" and (string.match(preset, \"^(.-)@\") or preset) == NorthStarFX.Preset end\n",
		"local function isNorthStar(preset) return type(preset) == \"string\" and (string.match(preset, \"^(.-)@\") or preset) == NorthStarFX.Preset end\n" .. AZ_HEAD)
	patch(sc, "AbsoluteZeroFX.Build, character",
		"		local whole = handle ~= nil\n",
		"		if not handle and azPreset(preset) then\n" ..
		"			local okZ, h = pcall(AbsoluteZeroFX.Build, character, { others = other ~= player, preset = azPreset(preset) })\n" ..
		"			if okZ then handle = h else warn(\"[AuraClient] AbsoluteZeroFX: \" .. tostring(h)) end\n" ..
		"		end\n" ..
		"		local whole = handle ~= nil\n")
end

-- AuraStandClient: the stand wears the AZ mesh aura when the drop's aura is on it
local stand = SSS:FindFirstChild("AuraStandClient")
if stand then
	patch(stand, "AbsoluteZeroFX",
		"	-- (7 Dec, north-star v3) North Star = the whole Blender-mesh aura (NorthStarFX) alone; AuraVFX for every other look\n",
		"	-- (8 Dec, absolute-zero) ABSOLUTE ZERO / WHITEOUT = the whole mesh aura AbsoluteZeroFX\n" ..
		"	local low = string.lower(preset)\n" ..
		"	local az = if string.find(low, \"absolute\") then \"absolute_zero\" elseif string.find(low, \"whiteout\") then \"whiteout\" else nil\n" ..
		"	if az then\n" ..
		"		local okM, AZ = pcall(require, Shared.VFX.AbsoluteZeroFX)\n" ..
		"		local ok3, h3 = false, nil\n" ..
		"		if okM then ok3, h3 = pcall(AZ.Build, body, { others = false, preset = az }) end\n" ..
		"		if ok3 and h3 then h3:SetPower(1); stands[model].handle, stands[model].extra = h3, h3; return end\n" ..
		"		warn(\"[AuraStand] AbsoluteZeroFX: \" .. tostring(h3))\n" ..
		"	end\n" ..
		"	-- (7 Dec, north-star v3) North Star = the whole Blender-mesh aura (NorthStarFX) alone; AuraVFX for every other look\n")
end

-- LimitedShop: AZ aura try-on, the HALO kind word + its try-on (the mesh halo behind the head)
local shop = Shared.UI.LimitedShop
patch(shop, "Halo = \"HALO\"", "local KIND_WORD = { Aura = \"AURA\", Gauntlets = \"GAUNTLETS\", Pack = \"PACK\" }",
	"local KIND_WORD = { Aura = \"AURA\", Gauntlets = \"GAUNTLETS\", Pack = \"PACK\", Halo = \"HALO\" }")
patch(shop, "AbsoluteZeroFX", "	if string.find(string.lower(aura), \"north\") then\n		local ok, NorthStarFX",
	"	local lowAura = string.lower(aura)\n" ..
	"	if string.find(lowAura, \"absolute\") or string.find(lowAura, \"whiteout\") then -- (8 Dec, absolute-zero)\n" ..
	"		local ok, AZ = pcall(require, Shared.VFX.AbsoluteZeroFX)\n" ..
	"		if ok then\n" ..
	"			local ok2, h = pcall(AZ.Build, body, { others = true, preset = if string.find(lowAura, \"whiteout\") then \"whiteout\" else \"absolute_zero\" })\n" ..
	"			if ok2 and h then handle = h end\n" ..
	"		end\n" ..
	"	end\n" ..
	"	if not handle and string.find(lowAura, \"north\") then\n		local ok, NorthStarFX")
patch(shop, "previews.Halo", "previews.Pack = function(body: Model, it)",
	"previews.Halo = function(body: Model, it) -- (8 Dec, absolute-zero) the ABSOLUTE ZERO HALO behind the head\n" ..
	"	local ok, Halo = pcall(require, Shared.VFX.ZeroHaloFX)\n" ..
	"	if not ok then return nil end\n" ..
	"	local ok2, h = pcall(Halo.Build, body, { others = true })\n" ..
	"	return function() if ok2 and h then pcall(h.Destroy, h) end end\n" ..
	"end\n" ..
	"previews.Pack = function(body: Model, it)")
print(table.concat(log, "\n"))
