local function at(path) local x = game for _, n in ipairs(string.split(path, ".")) do x = x:FindFirstChild(n) or error("missing: " .. path) end return x end
local function swap(list, back)
	local ready = {}
	for _, e in ipairs(list) do
		local s = at(e[1]) local src = s.Source
		for i, pair in ipairs(e[2]) do
			local old, new = pair[if back then 2 else 1], pair[if back then 1 else 2]
			local a, b = string.find(src, old, 1, true)
			assert(a, e[1] .. " edit " .. i .. ": text not found")
			assert(not string.find(src, old, b + 1, true), e[1] .. " edit " .. i .. ": text found twice")
			src = string.sub(src, 1, a - 1) .. new .. string.sub(src, b + 1)
		end
		assert(loadstring(src), e[1] .. " does not compile")
		table.insert(ready, { s, src })
	end
	table.sort(ready, function(x, y) return #x[2] > #y[2] end) -- (Source takes 200,000 letters at most: the long ones first, through the script editor)
	for _, r in ipairs(ready) do if #r[2] < 199000 then r[1].Source = r[2] else game:GetService("ScriptEditorService"):UpdateSourceAsync(r[1], function() return r[2] end) end end
end
local function module(parent, name, src)
	assert(loadstring(src), name .. " does not compile")
	local x = parent:FindFirstChild(name) or Instance.new("ModuleScript")
	x.Name = name x.Source = src x.Parent = parent
end
local edits = (function()
-- { script path, { { old text (must be there exactly once), new text }, ... } }     base: v4988 (body v19 in)
return {
	{ "ReplicatedStorage.Shared.Config.GrowthSpurts", {
		-- the switch and the table
		{ [==[function GrowthSpurts.GetHeight(spurts)
	local height = spurts == 0]==], [==[-- (26 Dec, body-limbs; owner: "For first growth i think 1 is better") THE FIRST GROWTH YOU CAN SEE: Growth Spurt 1 puts body size 6 on at once, at 5'4".
-- Growths 2 to 19 spread the way up to size 20: arms, trunk and legs take turns. From growth 20 on nothing is different. The EXP goals are the same.
-- One switch, for everybody in the server: attribute FirstGrowth = 1 on this module. Players who came with an empty save (no rep yet) while it was on
-- carry the mark onboarding.size0 (FirstMinute.MarkBody, no clock) and keep the stock body until their first growth. Attribute taken off = the old sizes and heights.
-- Sizes: Muscles.GrowthLook (each part wears the bigger of this table and the old rule). Vault: Patches/after Christmas/first growth.
GrowthSpurts.FirstGrowth = {
	arms = { 6, 7, 8, 9, 9, 10, 11, 11, 12, 13, 14, 14, 15, 16, 17, 17, 18, 19, 20 },
	trunk = { 6, 7, 7, 8, 9, 10, 10, 11, 12, 13, 13, 14, 15, 16, 16, 17, 18, 19, 19 },
	legs = { 6, 6, 7, 8, 9, 9, 10, 11, 12, 12, 13, 14, 15, 15, 16, 17, 17, 18, 19 },
	height = { 64.3, 64.9, 65.4, 65.9, 66.4, 67.0, 67.5, 68.0, 68.6, 69.1, 69.6, 70.2, 70.7, 71.2, 71.7, 72.3, 72.8, 73.3, 73.9 },
}
local module = script
function GrowthSpurts.FirstGrowthSince(): number? -- nil = off
	local since = module:GetAttribute("FirstGrowth")
	return if type(since) == "number" then since else nil
end
function GrowthSpurts.GetHeight(spurts)
	return GrowthSpurts.FirstGrowthSince() and GrowthSpurts.FirstGrowth.height[spurts] or GrowthSpurts.OldHeight(spurts)
end
-- the height without the table (Muscles.StageHeights: the size curve was made with these)
function GrowthSpurts.OldHeight(spurts)
	local height = spurts == 0]==] },
		-- the first growth is one big step: nobody creeps up to it
		{ [==[	if GrowthSpurts.IsMaxed(spurts) then return base end
	local ok, share]==], [==[	if GrowthSpurts.IsMaxed(spurts) or (spurts == 0 and GrowthSpurts.FirstGrowthSince()) then return base end
	local ok, share]==] },
	} },
	{ "ReplicatedStorage.Shared.Config.Muscles", {
		{ [==[		local a, b = GS.GetHeight(n), GS.GetHeight(n + 1)
		local creep]==], [==[		local a, b = GS.OldHeight(n), GS.OldHeight(n + 1) -- (26 Dec: not the first-growth heights, or the size curve would move)
		local creep]==] },
		{ [==[function Muscles.TotalExp(muscleData)]==], [==[-- (26 Dec, body-limbs) the first growth you can see (GrowthSpurts.FirstGrowth): the look one muscle of a PLAYER is drawn with. Never less than
-- `look` (the old rule), except in the first bar of a player who began with the switch on (onboarding.size0): the stock body stays on until the growth.
Muscles.GrowthRow = { Biceps = "arms", Triceps = "arms", Forearms = "arms", Quads = "legs", Hamstrings = "legs", Glutes = "legs", Calves = "legs" } -- (the others: trunk)
function Muscles.GrowthLook(id: string, look: number, data): number
	local GS = require(script.Parent.GrowthSpurts)
	if not GS.FirstGrowthSince() then return look end
	local n = Muscles.StagesDone(data)
	if n == 0 then
		return if type(data.onboarding) == "table" and data.onboarding.size0 == true then Muscles.CurveShare(0) else look
	end
	local size = GS.FirstGrowth[Muscles.GrowthRow[id] or "trunk"][n]
	return if size then math.max(look, Muscles.CurveShare(size)) else look
end
function Muscles.TotalExp(muscleData)]==] },
	} },
	{ "ReplicatedStorage.Shared.Config.PosingComp", {
		-- contests: the classes go by height, the growths in them stay the same
		{ [==[function PosingComp.DivisionFor(height: number, alterTier: number?)
	for _, division in ipairs(PosingComp.Divisions) do
		if height <= division.maxHeight and]==], [==[PosingComp.FirstGrowthMax = { Bantam = 67.2, Middle = 70.4 } -- (26 Dec) with the heights of GrowthSpurts.FirstGrowth: again growths 0-6, 7-12 (Heavy's 73.5 still parts 18 and 19)
function PosingComp.DivisionFor(height: number, alterTier: number?)
	local new = if require(script.Parent.GrowthSpurts).FirstGrowthSince() then PosingComp.FirstGrowthMax else {}
	for _, division in ipairs(PosingComp.Divisions) do
		if height <= (new[division.id] or division.maxHeight) and]==] },
	} },
	{ "ServerScriptService.Server.BodyService", {
		-- the old extra on some muscles is not in the approved bodies
		{ [==[		local silhouette = if milestone >= 20 then]==], [==[		-- (26 Dec, body-limbs + coordinator) with the first growth's switch no extra any more: it made the arms jump at growth 14 and shrink at 17,
		-- the legs jump at 17 and shrink at 21, on bodies the owner approved with every part in step
		local silhouette = if GrowthSpurts.FirstGrowthSince() then {} elseif milestone >= 20 then]==] },
		{ [==[			parts[index] = string.format("%.3f", drawn[muscle.id] * (silhouette[muscle.group] or 1))]==],
			[==[			parts[index] = string.format("%.3f", Muscles.GrowthLook(muscle.id, drawn[muscle.id] * (silhouette[muscle.group] or 1), data)) -- (26 Dec: the first growth you can see)]==] },
		{ [==[			-- bigger head (3 Nov)
]==], [==[			-- bigger head (3 Nov)
			if GrowthSpurts.FirstGrowthSince() then BodyService.PublishData(player, data) end -- (26 Dec) the new size goes out in the same step as the new height, not 0.35 s after it
]==] },
	} },
	{ "ReplicatedStorage.Shared.VFX.GrowthFX", {
		-- the real body is not shown again before the first growth's size is on
		{ [==[toShown ~= fromShown and os.clock() < deadline do task.wait() end
			task.wait(0.1)
]==], [==[toShown ~= fromShown and os.clock() < deadline do task.wait() end
			task.wait(0.1)
			-- (26 Dec, body-limbs) Growth Spurt 1 jumps from size 0 to 6: the gold figure stays until this screen has it on (a slow phone), 2 s at most
			if tonumber(info.spurts) == 1 and GrowthSpurts.FirstGrowthSince() then
				local till = os.clock() + 2
				while (player:GetAttribute("BodySizeOn") or 0) < GrowthSpurts.FirstGrowth.trunk[1] and character.Parent and os.clock() < till do task.wait() end
				st.beat = os.clock()
			end
]==] },
	} },
	{ "StarterPlayer.StarterPlayerScripts.StageBodyClient", {
		-- the switch, as every other part of this script asks for it
		{ [==[	return if NEW_SET.on then new else NEW_SET.old
end
stagesFolder = NEW_SET.pick()
]==], [==[	return if NEW_SET.on then new else NEW_SET.old
end
stagesFolder = NEW_SET.pick()
-- (26 Dec, body-limbs) THE FIRST GROWTH YOU CAN SEE (Config.GrowthSpurts.FirstGrowth, its switch FirstGrowth on that module): size 0 to size 6 in one step
NEW_SET.growths = require(Shared.Config.GrowthSpurts) :: any
function NEW_SET.first(): boolean return NEW_SET.on and NEW_SET.growths.FirstGrowthSince() ~= nil end
]==] },
		-- the size of the first growth is loaded ahead, not size 1
		{ [==[		local list = stageMeshes(st, character, rigInfo(math.min(gs + 1, MAX_STAGE)) or info, partStages, 1)
]==], [==[		local up, ahead = 1, partStages
		if gs < 6 and NEW_SET.first() then -- (26 Dec: what comes next is the first growth)
			up, ahead = 0, {}
			for name, g in pairs(partStages) do ahead[name] = math.max(g + 1, NEW_SET.growths.FirstGrowth.trunk[1]) end
		end
		local list = stageMeshes(st, character, rigInfo(math.min(gs + 1, MAX_STAGE)) or info, ahead, up)
]==] },
		-- which size is really on (for "NOW!" in the growth moment)
		{ [==[	st.gs, st.s, st.partKey = gs, s, partKey
]==], [==[	st.gs, st.s, st.partKey = gs, s, partKey
	if player == Players.LocalPlayer and player:GetAttribute("BodySizeOn") ~= gs then player:SetAttribute("BodySizeOn", gs) end -- (26 Dec) the size this screen really shows by now
]==] },
		-- size 0 lets its arms hang
		{ [==[function REST.arm(character, st, rest, side: string, on: boolean, dt: number)
]==], [==[-- (26 Dec) SIZE 0 LETS ITS ARMS HANG. The stock arms lean out 11 degrees and standing adds 5: wider over the hands than size 1. In the row the owner
-- approved size 0 stands with them 5 degrees further in. Only a hanging arm, never one whose hand is placed; with the first growth's switch.
REST.inward = math.rad(5)
function REST.hang(st, arm, side: string, on: boolean, w: number)
	local joint = arm.hang
	local now = joint.Transform
	local from = if arm.hung and now == arm.hung then arm.hungFrom else now -- (nobody wrote since)
	local k = 0
	if on and (st.pgs and st.pgs[REST.sides[side]]) == 0 and NEW_SET.first() then
		local posed = Body.Posed[arm.joint]
		if not (posed and os.clock() - posed < 0.1) then k = REST.fade(math.acos(math.clamp(from.UpVector.Y, -1, 1)), 45, 60) * w end
		k *= math.clamp((if side == "Left" then from.UpVector.X else -from.UpVector.X) / math.sin(REST.inward), 0, 1) -- (never further in than straight down, whatever the engine hands back)
		if k ~= k then k = 0 end
	end
	if k > 0 then
		joint.Transform = CFrame.Angles(0, 0, (if side == "Left" then REST.inward else -REST.inward) * k) * from
		arm.hungFrom, arm.hung = from, joint.Transform
	elseif arm.hung then
		if from ~= now then joint.Transform = from end
		arm.hung = nil
	end
end
function REST.arm(character, st, rest, side: string, on: boolean, dt: number)
]==] },
		{ [==[	local now = arm.joint.Transform
	local from = if arm.now]==], [==[	REST.hang(st, arm, side, on, rest.w)
	local now = arm.joint.Transform
	local from = if arm.now]==] },
	} },
}
end)()
for _, e in ipairs(edits) do local l = e[2] for i = 1, #l // 2 do l[i], l[#l + 1 - i] = l[#l + 1 - i], l[i] end end -- (from the last edit to the first)
swap(edits, true)
game.ReplicatedStorage.Shared.Config.GrowthSpurts:SetAttribute("FirstGrowth", nil)
return "first growth patch out"
