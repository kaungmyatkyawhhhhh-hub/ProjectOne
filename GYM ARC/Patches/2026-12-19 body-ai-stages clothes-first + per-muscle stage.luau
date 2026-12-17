-- NOTE: the first draft only. The final source as saved in v4406 is 'StageBodyClient v4406.luau' (adds veil on arrival,
-- fetch-status check, 15 s unveil guard, per-part swell inside a mesh tier).
-- body-ai-stages, 19 Dec: run in Studio Edit (execute_luau). Patches StarterPlayerScripts.StageBodyClient.
-- (1) owner: "while im loading, the npcs are naked": a body only becomes its muscle mesh (skin coloured) once its
--     Shirt / Pants textures are loaded on this client; NPCs get their classic clothes BEFORE the build, not after.
-- (2) owner: "even when i train chest so much, my chest havent grow": a part's stage leans to its most trained muscle
--     (mean + half the gap to the max) instead of the plain mean of up to 10 muscles.
local sc = game.StarterPlayer.StarterPlayerScripts.StageBodyClient
local src = sc.Source
local function rep(old, new)
	local a, b = src:find(old, 1, true)
	assert(a, "anchor not found: " .. old:sub(1, 60))
	assert(not src:find(old, b + 1, true), "anchor not unique: " .. old:sub(1, 60))
	src = src:sub(1, a - 1) .. new .. src:sub(b + 1)
end

-- (1a) the NPC's classic clothes as their own step (dressNpc keeps the skin paint + rebuild)
rep([[	if not character:FindFirstChildOfClass("Shirt") then local x = Instance.new("Shirt") x.ShirtTemplate = set.shirt x.Parent = character end
	if not character:FindFirstChildOfClass("Pants") then local x = Instance.new("Pants") x.PantsTemplate = set.pants x.Parent = character end]],
[[	npcClothes(character)]])
rep([[local function dressNpc(player, character: Model, st)]],
[[-- (19 Dec, owner: "while im loading, the npcs are naked") the NPC's classic set is put on BEFORE its muscle body is built,
-- and no body is built (skin parts, stage meshes) until its Shirt / Pants textures are loaded on this client: meanwhile it
-- keeps the server's painted outfit. Preloaded once per template; a failed fetch still counts (never stuck plain).
local clothReady: { [string]: any } = {}
local function npcSet(character: Model)
	local sets = Body.NpcClothes or {}
	local h = 0
	for i = 1, #character.Name do h = (h * 31 + string.byte(character.Name, i)) % 997 end
	return sets[(h % math.max(#sets, 1)) + 1] or { shirt = Body.SafeClothes.Shirt, pants = Body.SafeClothes.Pants }
end
function npcClothes(character: Model)
	local set = npcSet(character)
	if not character:FindFirstChildOfClass("Shirt") then local x = Instance.new("Shirt") x.ShirtTemplate = set.shirt x.Parent = character end
	if not character:FindFirstChildOfClass("Pants") then local x = Instance.new("Pants") x.PantsTemplate = set.pants x.Parent = character end
end
local function clothesReady(character: Model): boolean
	local ready = true
	for _, c in ipairs(character:GetChildren()) do
		local tpl = if c:IsA("Shirt") then c.ShirtTemplate elseif c:IsA("Pants") then c.PantsTemplate else nil
		if tpl and tpl ~= "" and clothReady[tpl] ~= true then
			ready = false
			if clothReady[tpl] == nil then
				clothReady[tpl] = "loading"
				local item = c
				task.spawn(function()
					pcall(function() game:GetService("ContentProvider"):PreloadAsync({ item }) end)
					clothReady[tpl] = true
				end)
			end
		end
	end
	return ready
end
-- the default sets start downloading at once (NPCs' safe set, the players' default tank + shorts)
task.spawn(function()
	local list = {}
	for _, pair in ipairs({ { "Shirt", Body.SafeClothes.Shirt }, { "Pants", Body.SafeClothes.Pants },
		{ "Shirt", "rbxassetid://17424992678" }, { "Pants", "rbxassetid://91812183024408" } }) do
		local x = Instance.new(pair[1]) :: any
		if pair[1] == "Shirt" then x.ShirtTemplate = pair[2] else x.PantsTemplate = pair[2] end
		table.insert(list, x)
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
	for _, x in ipairs(list) do clothReady[if x:IsA("Shirt") then x.ShirtTemplate else x.PantsTemplate] = true end
end)

local function dressNpc(player, character: Model, st)]])
rep([[	local sets = Body.NpcClothes or {}
	local h = 0
	for i = 1, #character.Name do h = (h * 31 + string.byte(character.Name, i)) % 997 end
	local set = sets[(h % math.max(#sets, 1)) + 1] or { shirt = Body.SafeClothes.Shirt, pants = Body.SafeClothes.Pants }
	npcClothes(character)]], [[	npcClothes(character)]])

-- (1b) the gate in update(): clothes on (NPCs) and loaded before anything is built
rep([[	local raw = rawStage(player)
	if not raw then return end]], [[	local raw = rawStage(player)
	if not raw then return end
	if typeof(player) == "table" and (player :: any).npc then npcClothes(character) end
	if not states[character] and not clothesReady(character) then return end]])

-- (2) per-part stage leans to the most trained muscle
rep([[	local sum, n = 0, 0
	if only then for _, id in ipairs(only) do local v = looks[id] if v then sum += math.clamp(v, 0, 1) n += 1 end end]],
[[	local sum, n, most = 0, 0, 0
	if only then for _, id in ipairs(only) do local v = looks[id] if v then v = math.clamp(v, 0, 1) sum += v n += 1 most = math.max(most, v) end end]])
rep([[	local look = math.clamp(sum / n, LOOK_FROM, LOOK_TO)]],
[[	-- (19 Dec, owner: "even when i train chest so much, my chest havent grow") a part's stage leans to its most trained
	-- muscle: mean + half the gap to the max (the torso averages 10 muscles, chest is 2 of them: chest alone never showed)
	local mean = sum / n
	local look = math.clamp(if only then mean + (most - mean) * 0.5 else mean, LOOK_FROM, LOOK_TO)]])

-- npcClothes must be a local: turn the 'function npcClothes' into a local function
src = src:gsub("\nfunction npcClothes%(", "\nlocal function npcClothes(", 1)
sc.Source = src
return "patched, " .. #src:split("\n") .. " lines"
