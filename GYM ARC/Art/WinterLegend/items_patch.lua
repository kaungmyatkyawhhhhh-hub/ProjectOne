-- FROST MANTLE (Climb step 4, 10,000 canes, back slot, +15% EXP) + SNOWFLAKE HALO (Sat 19 Dec drop, 2,500 canes, above the
-- head, +6% EXP), 8 Dec 2026. Run after the models are in ReplicatedStorage.XmasItems (Accessories "FrostMantle",
-- "SnowflakeHalo") and their card pictures are uploaded: fill IMG below first.
local IMG = { FrostMantle = "rbxassetid://0", SnowflakeHalo = "rbxassetid://0" }
assert(IMG.FrostMantle ~= "rbxassetid://0" and IMG.SnowflakeHalo ~= "rbxassetid://0", "fill the card pictures first")
local SES = game:GetService("ScriptEditorService")
local RS = game.ReplicatedStorage
local cfg = RS.Shared.Config
local S = game.ServerScriptService.Server
local SP = game.StarterPlayer.StarterPlayerScripts
local out = {}
local function patch(m, list)
	local src = m.Source
	for _, p in ipairs(list) do
		local a, b = p[1], p[2]
		local s, e = string.find(src, a, 1, true)
		assert(s, m.Name .. ": not found: " .. a:sub(1, 90))
		assert(not string.find(src, a, e + 1, true), m.Name .. ": twice: " .. a:sub(1, 90))
		src = string.sub(src, 1, s - 1) .. b .. string.sub(src, e + 1)
	end
	SES:UpdateSourceAsync(m, function() return src end)
	table.insert(out, m.Name .. " ok")
end
assert(RS.XmasItems:FindFirstChild("FrostMantle") and RS.XmasItems:FindFirstChild("SnowflakeHalo"), "models not in XmasItems")

-- 1. Seasonal: two rows + Stacks() (neck / back / halo items go WITH the one head item)
patch(cfg.Seasonal, {
	{ "		effect = \"+4% EXP\", boost = { exp = 0.04 }, how = \"The Blizzard Climb: 400 Candy Canes\" },\n}\n",
	  "		effect = \"+4% EXP\", boost = { exp = 0.04 }, how = \"The Blizzard Climb: 400 Candy Canes\" },\n"
	  .. "	-- (8 Dec, Grinder plan v2, founder OK) the FROST MANTLE: the Climb's step 4 (10,000 canes), a BACK item (worn over any\n"
	  .. "	-- skin, stacks with Frost Titan and any head item). High-detail skinned cape, bone chain sway (MantleSwayClient).\n"
	  .. "	-- Art/FrostMantle (roblox-3d-model-from-sheet).\n"
	  .. "	{ id = \"FrostMantle\", kind = \"accessory\", model = \"FrostMantle\", hidesHats = false, back = true, name = \"Frost Mantle\", short = \"mantle\",\n"
	  .. "		rarity = \"Legendary\", season = \"Christmas 2026\", image = \"" .. IMG.FrostMantle .. "\", color = \"#BFEFFF\",\n"
	  .. "		effect = \"+15% EXP\", boost = { exp = 0.15 }, how = \"The Blizzard Climb: 10,000 Candy Canes\" },\n"
	  .. "	-- (8 Dec) the SATURDAY 19 DEC grinder drop: a glowing ice snowflake ring floating above the head (spins, bobs). A HALO\n"
	  .. "	-- item: goes with any head item (the Crown too). Art/SnowflakeHalo.\n"
	  .. "	{ id = \"SnowflakeHalo\", kind = \"accessory\", model = \"SnowflakeHalo\", hidesHats = false, halo = true, name = \"Snowflake Halo\", short = \"halo\",\n"
	  .. "		rarity = \"Legendary\", season = \"Christmas 2026\", image = \"" .. IMG.SnowflakeHalo .. "\", color = \"#9FE3FF\",\n"
	  .. "		effect = \"+6% EXP\", boost = { exp = 0.06 }, how = \"Saturday 19 Dec: 2,500 Candy Canes\" },\n"
	  .. "}\n" },
	{ "Seasonal.ById = {}\n",
	  "-- (8 Dec) does it go WITH the one head item? (neck, back and halo items do; a head item takes the other head items off)\n"
	  .. "function Seasonal.Stacks(item): boolean\n"
	  .. "	return type(item) == \"table\" and (item.neck or item.back or item.halo) == true\n"
	  .. "end\n"
	  .. "Seasonal.ById = {}\n" },
	{ "			if item.neck or item.back then -- (neck / back items stack with the head item; back = the planned Frost Mantle)\n",
	  "			if Seasonal.Stacks(item) then -- (neck / back / halo items stack with the head item)\n" },
})

-- 2. AdventService: every ".neck" head-only check reads Stacks()
do
	local A = S.AdventService
	local src = A.Source
	local n
	src, n = string.gsub(src, "not Seasonal%.ById%[reward%.unlock%]%.neck", "not Seasonal.Stacks(Seasonal.ById[reward.unlock])")
	assert(n == 1, "AdventService reward neck " .. n)
	src, n = string.gsub(src, "and not it%.neck and", "and not Seasonal.Stacks(it) and")
	assert(n == 1, "AdventService it.neck (calendar) " .. n)
	src, n = string.gsub(src, "if not %(mine and mine%.neck%) then", "if not (mine and Seasonal.Stacks(mine)) then")
	assert(n == 1, "AdventService mine.neck " .. n)
	src, n = string.gsub(src, "it%.id ~= id and not it%.neck then", "it.id ~= id and not Seasonal.Stacks(it) then")
	assert(n == 1, "AdventService headOnly " .. n)
	SES:UpdateSourceAsync(A, function() return src end)
	table.insert(out, "AdventService neck -> Stacks ok")
end

-- 3. Config.Advent: Climb step 4 (the new top) and the 19 Dec Saturday drop
patch(cfg.Advent, {
	{ "line = \"The top of the climb\", color = \"#F2B51F\", bg = \"#2A2140\", icon = \"trophy\", top = true,",
	  "line = \"A crown of ice\", color = \"#F2B51F\", bg = \"#2A2140\", icon = \"trophy\"," },
	{ "		image = \"rbxassetid://128015359380384\" },\n}\n",
	  "		image = \"rbxassetid://128015359380384\" },\n"
	  .. "	-- (8 Dec, Grinder plan v2) step 4, the new top: the FROST MANTLE (a back item, Config/Seasonal), ladder total 16,900\n"
	  .. "	{ id = \"FrostMantle\", name = \"Frost Mantle\", kind = \"hat\", rarity = \"Legendary\", price = 10000, line = \"The top of the climb\", color = \"#BFEFFF\",\n"
	  .. "		bg = \"#0F2A44\", icon = \"trophy\", top = true, image = \"" .. IMG.FrostMantle .. "\" },\n"
	  .. "}\n" },
	{ "		icon = \"sparkles\", day = 12, image = \"rbxassetid://91744950255956\" }, -- (the aura card: the real aura on our buff lifter)\n",
	  "		icon = \"sparkles\", day = 12, image = \"rbxassetid://91744950255956\" }, -- (the aura card: the real aura on our buff lifter)\n"
	  .. "	-- (8 Dec, Grinder plan v2) wave 2, the grinder drop: SNOWFLAKE HALO (Config/Seasonal, a halo item)\n"
	  .. "	{ id = \"SnowflakeHalo\", name = \"Snowflake Halo\", kind = \"hat\", rarity = \"Legendary\", price = 2500, line = \"A glowing snowflake above you · +6% EXP\",\n"
	  .. "		color = \"#9FE3FF\", bg = \"#102A44\", icon = \"sparkles\", day = 19, image = \"" .. IMG.SnowflakeHalo .. "\" },\n" },
})

-- 4. AdventClient: the Climb has 4 steps (columns from the list, not 3)
patch(SP.AdventClient, {
	{ "Text = \"Three steps above the shop. Every lift climbs.\"", "Text = \"Four steps above the shop. Every lift climbs.\"" },
	{ "local HEIGHTS = { 0.37, 0.51, 0.65 }", "local HEIGHTS = { 0.36, 0.48, 0.6, 0.72 } -- (8 Dec: step 4, the Frost Mantle)" },
	{ "Position = UDim2.new((i - 1) / 3, 5, 0, 0), Size = UDim2.new(1 / 3, -10, 1, 0), Parent = steps })",
	  "Position = UDim2.new((i - 1) / #Advent.Climb, 4, 0, 0), Size = UDim2.new(1 / #Advent.Climb, -8, 1, 0), Parent = steps })" },
})

return table.concat(out, "\n")
