-- MADE by gen_all.py's pieces + all_in_one.luau: the whole first minute in one file, for Studio (Edit) to read. Runs nothing by itself.
local r = {}
do local f = (function()
-- THE WHOLE FIRST MINUTE IN ONE INSTALL (gym-arc-first-minute, 26 Dec). gen_all.py makes the pieces that fill shared.FM; paste this file first (Edit), then the pieces.
-- shared.FMrun("dry") reads only: every edit of all six parts, one on top of the other, on the live text. "apply" writes all or nothing. "undo" only while Studio stays open.
-- Round2: some scripts hand over to a child "Round2" (Config/GlowUI). An edit of the parent goes into the child too when its text is there once ("mirror").
shared.FM = shared.FM or { edits = {}, src = {} }
local FM = shared.FM
local ROOT = { Shared = "ReplicatedStorage.Shared", Server = "ServerScriptService.Server", Client = "StarterPlayer.StarterPlayerScripts" }
local function at(path)
	local a, b = path:match("^(%w+)%.(.+)$")
	if ROOT[a] then path = ROOT[a] .. "." .. b end
	local x = game
	for _, n in string.split(path, ".") do x = x and x:FindFirstChild(n) end
	return x
end
local function count(s, f) local n, i = 0, 1 while true do local a, b = s:find(f, i, true) if not a then return n end n += 1 i = b + 1 end end
function shared.FMsum(s) local a = 0 for i = 1, #s, 4096 do for _, c in { string.byte(s, i, i + 4095) } do a = (a * 31 + c) % 1000003 end end return #s .. ":" .. a end
local function write(s, src)
	if #src < 199000 then s.Source = src else game:GetService("ScriptEditorService"):UpdateSourceAsync(s, function() return src end) end
end
shared.FMrun = function(mode)
	if mode == "undo" then
		for _, b in FM.before or {} do write(b[1], b[2]) end
		for _, s in FM.made or {} do s:Destroy() end
		FM.before, FM.made = nil, nil
		return "undone"
	end
	local out, src, order, bad, places, mirrors = {}, {}, {}, 0, 0, 0
	local half = {}
	local function say(t, fault) if fault then bad += 1 end table.insert(out, t) end
	local function swap(s, old, new) local a, b = src[s]:find(old, 1, true) src[s] = src[s]:sub(1, a - 1) .. new .. src[s]:sub(b + 1) end
	for _, part in FM.order do
		for i, e in FM.edits[part] do
			local s = at(e[1])
			if not s then say(part .. " " .. i .. " MISSING " .. e[1], true) continue end
			if not src[s] then src[s] = s.Source:gsub("\r\n", "\n") table.insert(order, s) end
			local n = count(src[s], e[2])
			if n ~= 1 then say(part .. " " .. i .. " " .. e[1] .. " found " .. n .. "x: " .. e[2]:sub(1, 80), true) else swap(s, e[2], e[3]) places += 1 end
			local child = part ~= "onboarding" and s:FindFirstChild("Round2")
			if child and child:IsA("LuaSourceContainer") then
				if not src[child] then src[child] = child.Source:gsub("\r\n", "\n") table.insert(order, child) end
				local m = count(src[child], e[2])
				local h = half[part .. " " .. e[1]] or { 0, 0 }
				half[part .. " " .. e[1]] = h
				if m == 1 then swap(child, e[2], e[3]) mirrors += 1 h[1] += 1 else say(part .. " " .. i .. " not in " .. e[1] .. ".Round2 (" .. m .. "x)") h[2] += 1 end
			end
		end
	end
	for name, h in half do if h[1] > 0 and h[2] > 0 then say("HALF " .. name .. ".Round2: " .. h[1] .. " edits fit, " .. h[2] .. " don't", true) end end
	for _, s in order do local fn, err = loadstring(src[s]) if not fn then say("SYNTAX " .. s:GetFullName() .. " " .. tostring(err), true) end end
	for _, n in FM.new do
		local parent, text = at(n[1]), FM.src[n[2]]
		if not parent then say("NO PLACE " .. n[1], true) continue end
		if parent:FindFirstChild(n[2]) then say("ALREADY THERE " .. n[2], true) end
		if not text then say("NOT PASTED " .. n[2], mode == "apply") continue end
		local fn, err = loadstring(text) if not fn then say("SYNTAX " .. n[2] .. " " .. tostring(err), true) end
	end
	if mode == "apply" and bad == 0 then
		FM.before, FM.made = {}, {}
		for _, n in FM.new do
			local m = Instance.new(n[3]) m.Name, m.Source = n[2], FM.src[n[2]] m.Parent = at(n[1])
			table.insert(FM.made, m)
		end
		table.sort(order, function(a, b) return #src[a] > #src[b] end) -- (the long ones first)
		for _, s in order do table.insert(FM.before, { s, s.Source }) write(s, src[s]) end
		for _, s in order do if (s.Source:gsub("\r\n", "\n")) ~= src[s] then say("NOT WRITTEN " .. s.Name, true) end end
	end
	return ("%s: bad=%d edits=%d mirrored=%d scripts=%d new=%d\n%s"):format(mode, bad, places, mirrors, #order, #FM.new, table.concat(out, "\n"))
end
return "ready"

end) table.insert(r, f()) end
table.insert(r, 'e_auras' .. ' ' .. tostring((function()
local E = (function()
-- edits to ReplicatedStorage.Shared.VFX.GrowthFX for the first growth (26 Dec 2026). { old, new }: each old text must be there
-- EXACTLY once; written against the copy of 24 Dec, so check the fit on the live source first (all or nothing).
-- Without hooks.first, or with the switch off, nothing changes for anyone.
return {
	{ "\trunning = true\n\tlastShown = false\n", "\trunning = true\n\tlastShown = false\n\t-- (26 Dec, new first minute) the first growth: no text, your grey old self beside the new you (FirstMinuteFX; its switch decides)\n\tlocal firstFX = if hooks.first then require(script.Parent:WaitForChild(\"FirstMinuteFX\")) else nil\n\tif firstFX and not firstFX.On() then firstFX = nil end\n" },
	{ "\t\tholder.Parent = gui\n\t\tlocal holderSize", "\t\tholder.Parent = gui\n\t\tif firstFX then holder.Visible = false end\n\t\tlocal holderSize" },
	{ "\t\tlocal figure = goldCopy(character)\n", "\t\tif firstFX then st.first = firstFX.Before(goldCopy(character)) end\n\t\tlocal figure = goldCopy(character)\n" },
	{ "\t\t\tAlterFX.Burst(character, THEME, true)\n", "\t\t\tlocal lookTime = if st.first then st.first:Reveal({ base = base, height = bodyH * ratio, camera = camera, font = AlterFX.TitleFont }) else nil\n\t\t\tif not lookTime then AlterFX.Burst(character, THEME, true) end\n" },
	{ "\t\t\twait_(RESULT_TIME + (if tier >= 4 then 0.6 else 0))\n", "\t\t\twait_(lookTime or RESULT_TIME + (if tier >= 4 then 0.6 else 0))\n" },
	{ "\t\t-- 5. back\n", "\t\t-- 5. back\n\t\tif st.first then st.first:Destroy() end\n" },
	{ "{ \"rim\", \"figure\", \"shell\", \"ring\", \"cc\", \"gui\" }", "{ \"rim\", \"figure\", \"shell\", \"ring\", \"cc\", \"gui\", \"first\" }" },
}
end)()
local out = {} for _, p in E do table.insert(out, { "Shared.VFX.GrowthFX", p[1], p[2] }) end
shared.FM.edits.auras = out
local all = "" for _, e in out do all ..= e[1] .. e[2] .. e[3] end
return #out .. " edits " .. shared.FMsum(all)

end)()))
table.insert(r, 'e_bodies' .. ' ' .. tostring((function()
local E = (function()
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
local out = {} for _, s in E do for _, p in s[2] do table.insert(out, { s[1], p[1], p[2] }) end end
shared.FM.edits.bodies = out
local all = "" for _, e in out do all ..= e[1] .. e[2] .. e[3] end
return #out .. " edits " .. shared.FMsum(all)

end)()))
table.insert(r, 'e_lifting' .. ' ' .. tostring((function()
local out = {
{ "Client.MachineClient", [====[

local STAMINA_SEGMENTS = 10]====], [====[

FEEL.First = require(Shared:WaitForChild("FirstLift")) -- (26 Dec) a new player's first reps; does nothing unless the server set FirstMinute on you

local STAMINA_SEGMENTS = 10]====] },
{ "Client.MachineClient", [====[
repDepth = function(state, now)
]====], [====[
repDepth = function(state, now)
	if state.first then return FEEL.First.Depth(state, now) end
]====] },
{ "Client.MachineClient", [====[
	if not current or current.racking then return end
	-- (owner, 6 Dec: "if they try to lift]====], [====[
	if not current or current.racking then return end
	if FEEL.First.Active(current) then FEEL.First.Begin(current, repState, liftTier(current.machine)) return end
	-- (owner, 6 Dec: "if they try to lift]====] },
{ "Client.MachineClient", [====[
function tryLift()
	if not current then return end
]====], [====[
function tryLift()
	if not current then return end
	if FEEL.First.Active(current) then FEEL.First.Tap(current, beginRep) return end
]====] },
{ "Client.MachineClient", [====[
	if not current or not pumpReady() then return false end
]====], [====[
	if not current or FEEL.First.On() or not pumpReady() then return false end
]====] },
{ "Client.MachineClient", [====[
local function onLockout(model, character, state)
	local machine = Machines.ById[model:GetAttribute("MachineId")]
]====], [====[
local function onLockout(model, character, state)
	local machine = Machines.ById[model:GetAttribute("MachineId")]
	if state.first and current and model == current.model then
		current.lockedSeq, current.lockedBig, current.lastLockout = state.seq, true, os.clock()
		current.reps += 1
		refreshReps()
		pump(character, machine)
		FEEL.First.Land(state, model, character, barOf(model), bars.metal(machine, state.tier))
		UIBus.TutorialRep:Fire(machine, current.reps)
		return
	end
]====] },
{ "Client.MachineClient", [====[
	elseif input.UserInputType == Enum.UserInputType.Touch then
		POPUP.tapStarts[input]]====], [====[
	elseif input.UserInputType == Enum.UserInputType.Touch and FEEL.First.Active(current) then
		tryLift()
	elseif input.UserInputType == Enum.UserInputType.Touch then
		POPUP.tapStarts[input]]====] },
{ "Client.MachineClient", [====[
	lastJumpRequest = now
	if current and now]====], [====[
	lastJumpRequest = now
	if FEEL.First.Active(current) then return end
	if current and now]====] },
{ "Client.MachineClient", [====[
	current.openedAt = os.clock()

	-- chalk up]====], [====[
	current.openedAt = os.clock()
	FEEL.First.Enter(current, tryLift)

	-- chalk up]====] },
{ "Client.MachineClient", [====[
	current = nil
	require(Shared.LiftView).Leave()]====], [====[
	FEEL.First.Leave()
	current = nil
	require(Shared.LiftView).Leave()]====] },
{ "Server.MachineService", [====[
		local noZones = inTutorial(data)
		local work = Machines.UsableTier(machine, p0, lv0, pl0)
		local baseline]====], [====[
		local noZones = inTutorial(data) or player:GetAttribute("FirstMinute") == true -- (26 Dec) a first rep can't fail
		local work = Machines.UsableTier(machine, p0, lv0, pl0)
		local baseline]====] },
{ "Server.MachineService", [====[
	local exactCost = baseCost + (session.staminaCarry or 0)
]====], [====[
	if player:GetAttribute("FirstMinute") == true then baseCost = 0 end -- (26 Dec) and never runs out
	local exactCost = baseCost + (session.staminaCarry or 0)
]====] },
{ "Server.MachineService", [====[
	session.model:SetAttribute("Reps", (session.model:GetAttribute("Reps") or 0) + 1)
]====], [====[
	session.model:SetAttribute("Reps", (session.model:GetAttribute("Reps") or 0) + 1)
	if player:GetAttribute("FirstMinute") == true and machine.plateKind == "Bar" and not machine.dumbbell then -- (26 Dec) the others see the plates of rep 4 and 7 (a look only)
		local first = require(game:GetService("ReplicatedStorage").Shared.FirstLift)
		if not session.firstText or session.model:GetAttribute("PlateLoad") ~= session.firstText then
			session.firstOwn, session.firstBase = session.model:GetAttribute("PlateLoad"), first.BarText(session.model, machine)
		end
		session.firstText = first.AddPlates(session.firstBase, tonumber(player:GetAttribute("FirstReps")) or (session.reps or 0) + 1)
		session.model:SetAttribute("PlateLoad", session.firstText)
	end
]====] },
{ "Server.MachineService", [====[
		local load = session.model:GetAttribute("PlateLoad")
		if type(load)]====], [====[
		local load = session.model:GetAttribute("PlateLoad")
		if load ~= nil and load == session.firstText then load = session.firstOwn end -- (26 Dec) plates that came by themselves aren't the player's own choice
		if type(load)]====] },
{ "Server.MachineService", [====[
	local failed = loadedCost == nil and zone == "Red" and]====], [====[
	local failed = loadedCost == nil and zone == "Red" and player:GetAttribute("FirstMinute") ~= true and]====] },
{ "Server.MachineService", [====[
	local big = session.nextBig
]====], [====[
	local big = session.nextBig and player:GetAttribute("FirstMinute") ~= true
]====] },
{ "Server.MachineService", [====[
	session.nextBig = math.random() < Gains.BigRep.Chance
]====], [====[
	session.nextBig = player:GetAttribute("FirstMinute") ~= true and math.random() < Gains.BigRep.Chance
]====] },
{ "Server.MachineService", [====[
	enter(player, model)
	return sessions[player] ~= nil
end
]====], [====[
	enter(player, model)
	return sessions[player] ~= nil
end
-- (26 Dec, the first minute) puts a player on this machine, off their old one first. -> true, or false and why: "taken" (a player is on
-- it; a gym-goer steps off by itself), "not ready" (no living body or no save yet: ask again), "no machine", "refused" (locked).
-- They keep their old machine unless this one is free. Off again: MachineService.LeavePlayer(player)
function MachineService.Seat(player, model): (boolean, string?)
	if sessions[player] and sessions[player].model == model then return true end
	local machine = model and model.Parent and Machines.ById[model:GetAttribute("MachineId")]
	if not machine or machine.dumbbell then return false, "no machine" end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 or not character:FindFirstChild("HumanoidRootPart") or not PlayerData.Get(player) then return false, "not ready" end
	if humanoid.Sit then -- (on a stool or the skateboard)
		humanoid.Sit = false
		task.wait(0.1)
	end
	local occupant = occupants[model]
	if occupant and not isNpc(occupant) then return false, "taken" end
	leave(player)
	enter(player, model)
	if sessions[player] then return true end
	return false, "refused"
end
]====] },
{ "Shared.UI.LiftSoul", [====[
	ui.cash.Visible = not picking and os.clock() - last.cash < 0.9
end
]====], [====[
	ui.cash.Visible = not picking and os.clock() - last.cash < 0.9
	require(Shared.FirstLift).Calm(ui) -- (26 Dec) a new player's first minute: only Stop stays
end
]====] },
{ "Shared.UI.LiftSoul", [====[
	ui.beat.Visible = bar or attempt ~= nil
]====], [====[
	ui.beat.Visible = (bar or attempt ~= nil) and player:GetAttribute("FirstMinute") ~= true
]====] },
}
shared.FM.edits.lifting = out
local all = "" for _, e in out do all ..= e[1] .. e[2] .. e[3] end
return #out .. " edits " .. shared.FMsum(all)

end)()))
table.insert(r, 'e_menus' .. ' ' .. tostring((function()
local E = (function()
-- Small edits so the old screen waits for First.Allowed (list for the patch; not applied anywhere yet). Without FirstMinute = true each does nothing.
-- { script, old text, new text }. Every old text must be found exactly once.
return {
	-- SHOP, BODY, ITEMS, MORE: not in the column (nor in MORE) until the child has met them
	{ "SideMenu", "\t\tif not entry.hidden and not entry.placeholder and not (SideMenu.HideLocked and entry.locked) then table.insert(list, entry) end\n",
		"\t\tif not entry.hidden and not entry.placeholder and not (SideMenu.HideLocked and entry.locked) and (not first or first.Allowed(entry.id)) then table.insert(list, entry) end\n" },
	{ "SideMenu", "\t\tif entry.hidden or entry.placeholder or (SideMenu.HideLocked and entry.locked) then entry.button.Visible = false end\n",
		"\t\tif entry.hidden or entry.placeholder or (SideMenu.HideLocked and entry.locked) or (first and not first.Allowed(entry.id)) then entry.button.Visible = false end\n" },
	{ "SideMenu", "\tmenuEntry.button.Visible = needMenu\n", "\tif first and not first.Allowed(\"Menu\") then needMenu = false end\n\tmenuEntry.button.Visible = needMenu\n" },
	{ "SideMenu", "\tif calm then calm.Changed:Connect(function() Layout.Dirty(relayout) end) end\n",
		"\tif calm then calm.Changed:Connect(function() Layout.Dirty(relayout) end) end\n\tif first then first.Met.Event:Connect(function() Layout.Dirty(relayout) end) end\n\tfor _, name in ipairs(if first then { \"FirstMinute\", \"FirstButtons\" } else {}) do Players.LocalPlayer:GetAttributeChangedSignal(name):Connect(function() Layout.Dirty(relayout) end) end\n" },
	{ "SideMenu", "if calm and not calm.On() then calm = nil end\n", "if calm and not calm.On() then calm = nil end\nlocal first = if calm then require(script.Parent.IconMenus.First) else nil -- (the first minute: each button when it is first needed)\n" },
	-- the slim grow bar and BOOSTS
	{ "Calm", "\tlocal show = Calm.Walking() and rc ~= nil", "\tlocal show = Calm.Walking() and First.Allowed(\"Bar\") and rc ~= nil" },
	{ "Calm", "\tboost.Visible = rowCount > 0\n\tif rowCount > 0 then\n", "\tlocal boosts = rowCount > 0 and First.Allowed(\"Boosts\")\n\tboost.Visible = boosts\n\tif boosts then\n" },
	{ "Calm", "local Glow = require(script.Parent.Parent.Glow)\nlocal LEFT, RIGHT", "local Glow = require(script.Parent.Parent.Glow)\nlocal First = require(script.Parent.First) -- (the first minute)\nlocal LEFT, RIGHT" },
}
end)()
local out = {} for _, p in E do table.insert(out, { if p[1] == "Calm" then "Shared.UI.IconMenus.Calm" else "Shared.UI." .. p[1], p[2], p[3] }) end
shared.FM.edits.menus = out
local all = "" for _, e in out do all ..= e[1] .. e[2] .. e[3] end
return #out .. " edits " .. shared.FMsum(all)

end)()))
table.insert(r, 'e_money' .. ' ' .. tostring((function()
local E = (function()
-- { script, { { find (exactly once), replace }, ... } }
return {
{ "Shared.Config.GrowthSpurts", {
	{ [[function GrowthSpurts.Progress(data, groups, trainable)
]], [[function GrowthSpurts.Progress(data, groups, trainable)
	local FirstMinute = require(script.Parent.FirstMinute) -- (new first minute) Growth Spurt 1 = 10 reps on any machine
	if FirstMinute.Is(data) then return FirstMinute.Progress(data, groups) end
]] },
	{ [[function GrowthSpurts.Amounts(progress, groups): (number, number)
]], [[function GrowthSpurts.Amounts(progress, groups): (number, number)
	if progress.reps then return progress.reps, progress.needReps end -- (new first minute)
]] },
} },
{ "Server.LiveConfig", {
	{ [[	Xmas_CaneMult = 1,]], [[	FirstMinute_Share = 0, -- share of new players with the new first minute: 0, 50 or 100 (Config/FirstMinute). Read when a player joins
	Xmas_CaneMult = 1,]] },
	{ [[				snapshot = result
				apply()
]], [[				snapshot = result
				apply()
				ReplicatedStorage:SetAttribute("LiveConfigReady", true) -- (PlayerData: the share is the real one now)
]] },
	{ [[			task.wait(5 * attempt)]], [[			task.wait(if attempt == 1 then 1 else 5 * attempt) -- (the first players wait up to 5 s for it)]] },
} },
{ "Server.PlayerData", {
	{ [[local function onPlayerAdded(player)
]], [[-- (new first minute) the live share. A server's first players can be here before Configs are: wait for it, only in the
-- server's first seconds. nil = not known (nothing is decided this visit). Studio: Workspace attribute TestStart = "new" / "old"
local serverStart = os.clock()
local function startShare(): number?
	local test = IS_STUDIO and workspace:GetAttribute("TestStart")
	if IS_STUDIO then return if test == "new" then 100 else 0 end
	if not Onboarding.NedFirst then return 0 end -- (safety: no new start before the tutorial goes to Ned first; at the shop the child couldn't pay yet)
	while not ReplicatedStorage:GetAttribute("LiveConfigReady") and os.clock() - serverStart < 5 do task.wait(0.1) end
	if not ReplicatedStorage:GetAttribute("LiveConfigReady") then return nil end
	return require(ReplicatedStorage.Shared.LiveSwitches).Get(require(Config.FirstMinute).ShareKey, 0)
end
local function onPlayerAdded(player)
]] },
	{ [[	local ownsLock = data ~= nil

	if not player.Parent then
]], [[	local ownsLock = data ~= nil
	local share = if not data or (data.growthSpurts or 0) == 0 then startShare() else nil -- (before the "left" check: it can wait)

	if not player.Parent then
]] },
	{ [[		-- (28 Oct) "TestHallOfFame" (true): the end of Tier 3,]], [[		-- (26 Dec, first minute) optional "TestFirst" (text "reps,growths,ned,bar", e.g. "10,1,0,0"; with TestStart = "new"): comes back in the
		-- middle of the first minute. A fifth word "old" = a save from before this update that has these reps
		local testFirst = workspace:GetAttribute("TestFirst")
		if type(testFirst) == "string" then
			local v = string.split(testFirst, ",")
			local spurts, ned, bar = tonumber(v[2]) or 0, tonumber(v[3]) or 0, tonumber(v[4]) or 0
			data.stats.totalReps, data.stats.beatNed, data.growthSpurts, data.bar = tonumber(v[1]) or 0, ned, spurts, bar
			local o = data.onboarding
			o.geneticsRevealed, o.tutorialVersion = true, Onboarding.Version
			o.tutorialStep = if spurts == 0 then 2 elseif ned == 0 then Onboarding.NedStep else #Onboarding.Steps
			if v[5] ~= "old" then o.start, o.startKept, o.startFresh, o.size0, o.grown = "new", true, true, true, if spurts > 0 then true else nil end
			if ned > 0 then data.coins += 1000 end
		end
		-- (28 Oct) "TestHallOfFame" (true): the end of Tier 3,]] },
	{ [[	local granted = 0
	pcall(function()
		local Machines = require(Config.Machines)
		for _ = 1, 10 do
			if GrowthSpurts.IsMaxed(data.growthSpurts or 0) then break end
]], [[	local FirstMinute = require(Config.FirstMinute)
	FirstMinute.MarkBody(data)
	player:SetAttribute("StartGroup", FirstMinute.Assign(data, player.UserId, share))
	FirstMinute.ShowReps(player, data)
	local granted = 0
	pcall(function()
		local Machines = require(Config.Machines)
		for _ = 1, 10 do
			if FirstMinute.Is(data) then break end -- (10 reps done: the player taps GROW, it isn't given quietly)
			if GrowthSpurts.IsMaxed(data.growthSpurts or 0) then break end
]] },
	{ [[	data.growthSpurts += 1
	data.dnaTokens = math.max(0, data.dnaTokens or 0) + require(Config.DNA).PerGrowthSpurt -- (the free token, once per spurt)
]], [[	data.growthSpurts += 1
	PlayerData.SetFlag(player, "grown", true) -- (new first minute: never again, also after a reset to spurt 0)
	data.dnaTokens = math.max(0, data.dnaTokens or 0) + require(Config.DNA).PerGrowthSpurt -- (the free token, once per spurt)
]] },
	{ [[	pcall(Analytics.EventFields, player, "BarBought",]], [[	task.defer(pcall, Analytics.StartCheck, player)
	pcall(Analytics.EventFields, player, "BarBought",]] },
} },
{ "Server.TitleService", {
	{ [[	PlayerData.SetStat(player, "totalReps", data.stats.totalReps + 1)
]], [[	PlayerData.SetStat(player, "totalReps", data.stats.totalReps + 1)
	require(ReplicatedStorage.Shared.Config.FirstMinute).ShowReps(player, data)
	pcall(require(script.Parent.Analytics).Rep, player) -- (the first rep counts at once, not at the next 5 s look)
]] },
} },
{ "Server.SpurtMilestoneService", {
	{ [[	if GrowthSpurts.IsMaxed(spurts) then return end
]], [[	if GrowthSpurts.IsMaxed(spurts) then return end
	local FirstMinute = require(Config.FirstMinute)
	if spurts == 0 and (FirstMinute.Fresh(data) or data.onboarding.nedPaid) then return end -- (10 reps: its coins come at Ned's win, its rolls at the end of the tutorial)
]] },
} },
{ "ServerScriptService.BossGateServer", {
	{ [[local function liftOff(player: Player)
	local data = PlayerData.Get(player)
	if not data then return end
	if lastTry[player] and os.clock() - lastTry[player] < 3 then return end
	lastTry[player] = os.clock()
]], [[-- race: he was beaten in the first minute's race (Server/FirstNed), not with F. 
local function beat(player: Player, race: boolean?)
	local data = PlayerData.Get(player)
	if not data then return end
]] },
	{ [[
task.spawn(function()
	local npcs = Workspace:WaitForChild("NPCs", 20)]], [[local function liftOff(player: Player)
	if lastTry[player] and os.clock() - lastTry[player] < 3 then return end
	lastTry[player] = os.clock()
	beat(player)
end
require(Server.FirstNed).Beat = function(player) beat(player, true) end

task.spawn(function()
	local npcs = Workspace:WaitForChild("NPCs", 20)]] },
	{ [[	PlayerData.SetStat(player, stat, before + 1)
	if before == 0 then
		PlayerData.AddCoins(player, RIVAL_COINS, "Rival")
		remote:FireClient(player, "Say", { line = RIVAL_LINES.first, won = true, coins = RIVAL_COINS })
]], [[	-- (new first minute) the coins first, then the win: the counter appears with the win and counts up to the real number
	local FirstMinute = require(Config.FirstMinute)
	local coins = if FirstMinute.Fresh(data) then FirstMinute.NedCoins else RIVAL_COINS
	local had = data.coins
	if before == 0 then
		PlayerData.AddCoins(player, coins, "Rival")
		if FirstMinute.Fresh(data) then PlayerData.SetFlag(player, "nedPaid", true) end
	end
	local paid = data.coins - had
	PlayerData.SetStat(player, stat, before + 1)
	if before == 0 then require(Server.FirstNed).Beaten(player, paid) end
	if race then -- (the race has its own scene: no line, no card)
		pcall(require(Server.Analytics).StartCheck, player)
		remote:FireClient(player, "NedRace", { coins = paid, total = data.coins })
		if before == 0 then banner(player, RIVAL_NAME) end
		return
	end
	if before == 0 then
		pcall(require(Server.Analytics).StartCheck, player)
		remote:FireClient(player, "Say", { line = RIVAL_LINES.first, won = true, coins = coins })
]] },
} },
{ "Server.ActionService", {
	{ [[		if def and def.gift and def.gift.coins and step == before + 1 then]], [[		local FirstMinute = require(Config.FirstMinute)
		if def and def.gift and def.gift.coins and step == before + 1 and FirstMinute.FinishBonus(PlayerData.Get(player)) == nil then]] },
	{ [[			PlayerData.AddCoins(player, Onboarding.FinishCoins, "Onboarding:TutorialDone")
]], [[			local save = PlayerData.Get(player)
			PlayerData.AddCoins(player, if save.onboarding.nedPaid then FirstMinute.FinishCoins else Onboarding.FinishCoins, "Onboarding:TutorialDone")
			if FirstMinute.Fresh(save) or save.onboarding.nedPaid then -- (the first bar's free trainer rolls)
				pcall(function()
					local TrainerService = require(script.Parent.TrainerService)
					TrainerService.AddFreeRolls(player, FirstMinute.Rolls)
					if TrainerService.AddSpotRolls then TrainerService.AddSpotRolls(player, FirstMinute.Rolls) end
				end)
			end
]] },
} },
{ "Server.Analytics", {
	-- the old 29-step funnel stops (steps 07-11 don't exist, 12 counted them as done; "bar full" came only with the growth)
	{ [[local function log(player, number: number)
]], [[local function log(player, number: number)
	do return end -- (new first minute: replaced by Analytics.StartCheck below)
]] },
	{ [[-- Called when a player's data has loaded.
function Analytics.Joined(player, data)
]], [[-- (new first minute) the ONBOARDING funnel, for both starts: every step is a fact in the save, looked at when it can change
-- (rep, growth, Ned, bar, every 5 s, leaving), in this order, and a step is sent only when all before it are true. The two
-- starts do Ned and the shop in a different order, so 06 = one of them, 07 = both. Field 1 = the group ("new" / "old" /
-- "mixed" / "unknown"). New saves only. "Still here after 5 minutes" is NOT a step: Roblox marks every earlier step as done
-- when a later one arrives, so a child who stands around for 5 minutes would count as grown. It is a "FirstSession" event.
local START_STEPS = { "01. Joined", "02. First rep", "03. 10 reps", "04. Growth bar full", "05. Growth Spurt 1",
	"06. Ned or the POWER BAR", "07. Ned and the POWER BAR" }
local function startFact(data, step: number): boolean
	local stats = type(data.stats) == "table" and data.stats or {}
	local spurts = tonumber(data.growthSpurts) or 0
	if step == 1 then return true end
	if step == 2 then return (tonumber(stats.totalReps) or 0) >= 1 end
	if step == 3 then return (tonumber(stats.totalReps) or 0) >= 10 end
	if step == 4 then return spurts >= 1 or GrowthSpurts.Progress(data, Muscles.Groups, Machines.TrainableMuscles(0)).ready == true end
	if step == 5 then return spurts >= 1 end
	local done = (if (tonumber(stats.beatNed) or 0) >= 1 then 1 else 0) + (if (tonumber(data.bar) or 0) >= 1 then 1 else 0)
	return done >= step - 5
end
function Analytics.StartCheck(player)
	local data = everyone[player]
	local a = type(data) == "table" and data.analytics
	if type(a) ~= "table" then return end
	while type(a.start) == "number" and a.start < #START_STEPS and startFact(data, a.start + 1) do
		a.start += 1
		pcall(AnalyticsService.LogOnboardingFunnelStepEvent, AnalyticsService, player, a.start, START_STEPS[a.start],
			{ [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = tostring(player:GetAttribute("StartGroup") or "none") })
		if IS_STUDIO then print("[Analytics] funnel step " .. START_STEPS[a.start] .. " | " .. tostring(player:GetAttribute("StartGroup"))) end
	end
end
-- (onboarding's server script) a step of the new start begins: event "FirstMinute", value = seconds since joining, fields = the
-- step, the group. Once per save and step. Not a funnel: the old start doesn't have these steps
function Analytics.FirstStep(player, step: string)
	local data = everyone[player]
	local a = type(data) == "table" and data.analytics
	if type(a) ~= "table" or type(a.start) ~= "number" then return end
	a.steps = a.steps or {}
	if a.steps[step] then return end
	a.steps[step] = true
	Analytics.EventFields(player, "FirstMinute", if fsJoined[player] then math.floor(os.clock() - fsJoined[player]) else 0,
		{ step, player:GetAttribute("StartGroup") or "none" })
end
-- a rep was counted (TitleService)
function Analytics.Rep(player)
	local data = everyone[player]
	local a = type(data) == "table" and data.analytics
	if type(a) ~= "table" then return end
	if type(a.fs) == "table" and not a.fs["5"] then fsCheck(player, data) end
	if type(a.start) == "number" then Analytics.StartCheck(player) end
end

-- Called when a player's data has loaded.
function Analytics.Joined(player, data)
]] },
	{ [[	-- (15 Dec) the FirstSession funnel: only a brand-new save (no spurt, no rep yet)
	if analytics.fs == nil then
]], [[	-- (15 Dec) the FirstSession funnel: only a brand-new save (no spurt, no rep yet)
	fsFirst[player] = analytics.fs == nil or nil
	if analytics.fs == nil then
]] },
	{ [[		analytics.fs = if (data.growthSpurts or 0) == 0 and reps == 0 then {} else false
]], [[		analytics.fs = if (data.growthSpurts or 0) == 0 and reps == 0 then {} else false
		if analytics.fs then analytics.start = 0 end
	end
	if require(script.Parent.PlayerData).Get(player) ~= data then analytics.start, analytics.fs = nil, false -- (Offers_Off "Analytics": a frozen copy, no funnel)
]] },
	{ [[		fsJoined[player] = os.clock()
		fsStep(player, 1)
]], [[		fsJoined[player] = os.clock()
		Analytics.StartCheck(player)
		fsStep(player, 1)
]] },
	-- FirstSession: its steps come in any order, so as a funnel "1 min played" counted the first rep as done. One event now
	{ [["14. First Christmas reward", "15. 15 min played" }]], [["14. First Christmas reward", "15. 15 min played", "16. 5 min played", "17. Beat Ned" }
local fsFirst = {} -- [player] = true: this is the first visit ever (the "min played" steps)]] },
	{ [[	pcall(AnalyticsService.LogFunnelStepEvent, AnalyticsService, player, FS_FUNNEL, tostring(player.UserId), step, FS_STEPS[step])
]], [[	-- (new first minute) event "FirstSession": value = seconds since joining, fields = the moment, the group
	Analytics.EventFields(player, FS_FUNNEL, if fsJoined[player] then math.floor(os.clock() - fsJoined[player]) else 0,
		{ string.sub(FS_STEPS[step], 5), player:GetAttribute("StartGroup") or "none" })
]] },
	{ [[	local visit = fsJoined[player] and os.clock() - fsJoined[player] or 0
	if visit >= 60 then fsStep(player, 6) end
]], [[	local visit = fsFirst[player] and fsJoined[player] and os.clock() - fsJoined[player] or 0
	if visit >= 60 then fsStep(player, 6) end
	if visit >= 300 then fsStep(player, 16) end
	if (tonumber(type(data.stats) == "table" and data.stats.beatNed) or 0) >= 1 then fsStep(player, 17) end
]] },
	{ [[			if player.Parent then pcall(fsCheck, player, data) end -- (15 Dec: FirstSession funnel)
]], [[			if player.Parent then pcall(fsCheck, player, data) pcall(Analytics.StartCheck, player) end -- (15 Dec: FirstSession funnel)
]] },
	{ [[	if data.growthSpurts ~= 1 then return end
	log(player, GOAL_REACHED)]], [[	Analytics.StartCheck(player)
	if data.growthSpurts ~= 1 then return end
	log(player, GOAL_REACHED)]] },
	{ [[	local d = everyone[player]
	local a = type(d) == "table" and type(d.analytics) == "table" and d.analytics or nil
]], [[	local d = everyone[player]
	local a = type(d) == "table" and type(d.analytics) == "table" and d.analytics or nil
	if d then pcall(fsCheck, player, d) pcall(Analytics.StartCheck, player) end -- (what happened in the last 5 s)
]] },
	{ [[	fsJoined[player] = nil
]], [[	fsJoined[player] = nil
	fsFirst[player] = nil
]] },
} },
{ "Server.Milestones", {
	{ [[	pcall(function()
		Remotes.PlayerEvent:FireClient(player, "Notify", { text = (Config.Text]], [[	if require(ReplicatedStorage.Shared.Config.FirstMinute).HideCoins(data) then return end -- (paid; no coin words while the counter is away)
	pcall(function()
		Remotes.PlayerEvent:FireClient(player, "Notify", { text = (Config.Text]] },
} },
{ "Client.TutorialClient", {
	{ [[coachDialog.SetReward(Onboarding.FinishCoins or 0, "at the end")]], [[local FirstMinute = require(Shared.Config.FirstMinute) -- (the new start: the finish pays 500, Ned paid the rest)
task.spawn(function() coachDialog.SetReward(FirstMinute.FinishBonus(ClientData.Get(), Onboarding.FinishCoins) or 0, "at the end") end)]] },
	{ [[Notify.Toast(leaveWords(Onboarding.FinishedText), Onboarding.FinishCoins and ("+" .. Onboarding.FinishCoins .. " coins") or nil,]], [[Notify.Toast(leaveWords(Onboarding.FinishedText), Onboarding.FinishCoins and ("+" .. FirstMinute.FinishBonus(ClientData.Get(), Onboarding.FinishCoins) .. " coins"
			.. (if FirstMinute.Fresh(ClientData.Get()) then ", +" .. FirstMinute.Rolls .. " free trainer rolls" else "")) or nil,]] },
	{ [[	if reached and reached.gift and reached.gift.coins then
		Audio.PlayUI]], [[	if reached and reached.gift and reached.gift.coins and FirstMinute.FinishBonus(ClientData.Get()) == nil then -- (the new start has no +100 here)
		Audio.PlayUI]] },
	{ [[			local share = if okP and group then]], [[			local share = if okP and p.reps then p.reps / p.needReps elseif okP and group then]] },
} },
{ "Client.StatsClient", {
	{ [[				share = math.clamp(Muscles.Shown(math.min(math.max(spurtGoal.groups[group.id] or 0, 0), spurtGoal.required)) / spurtNeed, 0, 1)
]], [[				share = if spurtGoal.reps then spurtGoal.reps / spurtGoal.needReps -- (new first minute)
					else math.clamp(Muscles.Shown(math.min(math.max(spurtGoal.groups[group.id] or 0, 0), spurtGoal.required)) / spurtNeed, 0, 1)
]] },
	{ [[				if level < goal.required then table.insert(missing,]], [[				if level < goal.required and not goal.reps then table.insert(missing,]] },
	{ [[	if key == "growthSpurts" or key == "muscles" or key == "genetics" or key == "machines" then
]], [[	if key == "growthSpurts" or key == "muscles" or key == "genetics" or key == "machines" or (key == "stats" and path[2] == "totalReps") then
]] },
} },
{ "Client.MachineClient", {
	{ [[			hud.setAuto(if forSale then "off" else "hidden")
]], [[			-- (new first minute) no Robux button while offers wait (UIBus.CalmOffers: the first visit, the first 10 minutes)
			hud.setAuto(if forSale and not (ClientData.IsLoaded() and require(Shared.Config.FirstMinute).Fresh(ClientData.Get()) and UIBus.CalmOffers()) then "off" else "hidden")
]] },
	{ [[			local now = UIBus.InTutorial() or (UIBus.InTutorialChapter and UIBus.InTutorialChapter()) or false
			if now ~= was then]], [[			local now = tostring(UIBus.InTutorial() or (UIBus.InTutorialChapter and UIBus.InTutorialChapter()) or false) .. tostring(UIBus.CalmOffers()) .. tostring(ClientData.IsLoaded())
			if now ~= was then]] },
} },
{ "Client.ProgressClient", {
	{ [[	if key == "muscles" or key == "growthSpurts" or key == "machines" or key == "coins" or key == "alter" then refresh() end
]], [[	if key == "muscles" or key == "growthSpurts" or key == "machines" or key == "coins" or key == "alter"
		or (key == "stats" and path[2] == "totalReps") then refresh() end -- (new first minute: the first bar counts reps)
]] },
} },
{ "Client.TopBarClient", {
	{ [[local function setCoins(amount: number)
	if firstCoins then
]], [[-- (new first minute) no counter until Ned is beaten; then it appears at 0, the coins fly in and it counts up to the real number
local coinsHidden = false
local revealing = nil -- the amount the counter counts up to once the coins have landed
UIBus.CoinPill = coins.widget -- (auras: the `counter` of FX.NedLoses)
-- (while the first minute runs its own coins fly: FX.NedLoses) onCoin = UIBus.CoinCount: coin i of n landed
function UIBus.CoinCount(i: number, of: number)
	if not revealing then return end
	local share = math.clamp(i / math.max(of, 1), 0, 1)
	TweenService:Create(shownCoins, TweenInfo.new(0.15), { Value = revealing * share }):Play()
	if share >= 1 then revealing = nil end
end
local function setCoins(amount: number)
	local data = ClientData.Get()
	if data and require(Shared.Config.FirstMinute).HideCoins(data) then
		if not coinsHidden then coinsHidden = true coins:setEnabled(false) end
		return
	elseif coinsHidden then
		coinsHidden = false
		firstCoins = false
		coinTarget, revealing = amount, amount
		shownCoins.Value = 0
		coins:setLabel("0")
		coins:setEnabled(player:GetAttribute("WindowOpen") ~= true)
		if player:GetAttribute("FirstMinute") == true then
			task.delay(4, function() if revealing then UIBus.CoinCount(1, 1) end end) -- (no coins came: the number does)
			return
		end
		task.delay(0.15, function() -- (the pill has its place now)
			local camera = workspace.CurrentCamera
			local okFly, wait = pcall(Kit.CoinFly, (if camera then camera.ViewportSize else Vector2.new(800, 600)) / 2, 10)
			task.wait(if okFly then wait else 0)
			TweenService:Create(shownCoins, TweenInfo.new(0.8, Enum.EasingStyle.Quad), { Value = revealing }):Play()
			revealing = nil
		end)
		return
	elseif revealing then -- (more coins, or the same number again, while they fly)
		coinTarget, revealing = amount, amount
		return
	end
	if firstCoins then
]] },
	{ [[	coins:setEnabled(player:GetAttribute("WindowOpen") ~= true)
end
player:GetAttributeChangedSignal("WindowOpen")]], [[	coins:setEnabled(player:GetAttribute("WindowOpen") ~= true and not coinsHidden)
end
player:GetAttributeChangedSignal("WindowOpen")]] },
	{ [[		if key == "coins" or key == "muscles" or key == "growthSpurts" or key == "alter" then refresh() end
]], [[		if key == "coins" or key == "muscles" or key == "growthSpurts" or key == "alter"
			or (coinsHidden and (key == "onboarding" or (key == "stats" and path[2] == "beatNed"))) then refresh() end
]] },
} },
}

end)()
local out = {} for _, s in E do for _, p in s[2] do table.insert(out, { s[1], p[1], p[2] }) end end
shared.FM.edits.money = out
local all = "" for _, e in out do all ..= e[1] .. e[2] .. e[3] end
return #out .. " edits " .. shared.FMsum(all)

end)()))
table.insert(r, 'e_onboarding' .. ' ' .. tostring((function()
local out = (function()
-- Ned before the shop, only for a brand-new player of the new start (Config.FirstMinute.Fresh). Goes in AFTER money's patch.
-- { script, old text, new text }: every old text must be found exactly once in the live source (read from v5026).
-- A saved step number only moves forward, so the shop can't simply swap places with Ned: a second ShopBar step is added at the end.
--   today:      GrowthSpurt1 > ShopBar > BeatNed > Done          new start:  GrowthSpurt1 > BeatNed > ShopBar (2nd) > Done
return {
	{ "ReplicatedStorage.Shared.Config.Onboarding", [[		target = "Ned", name = "NOODLE NED", label = "GO TO NED", done = { type = "beatNed" } },
}]], [[		target = "Ned", name = "NOODLE NED", label = "GO TO NED", done = { type = "beatNed" } },
	{ id = "ShopBar", waitGrow = true, text = "Buy the POWER BAR at Coach Dex's shop!", onMachineText = "{LEAVE}, then go to Coach Dex's shop.",
		target = "Coach", name = "SHOP", label = "GO TO SHOP", goForge = true, done = { type = "barOwned" }, guides = { "PumpShop" } }, -- (first minute: the shop after Ned)
}
Onboarding.NedFirst = true -- (first minute: money's share counts as 0 without this)]] },
	{ "ReplicatedStorage.Shared.Config.Onboarding", [[	if step.id == "ShopBar" then Onboarding.ShopStep = index end]], [[	if step.id == "ShopBar" and not Onboarding.ShopStep then Onboarding.ShopStep = index end
	if step.id == "BeatNed" then Onboarding.NedStep = index end]] },
	{ "ReplicatedStorage.Shared.Config.Onboarding", [[function Onboarding.NextStep(current: number, spurts: number): number
]], [[function Onboarding.NextStep(current: number, spurts: number, fresh: boolean?): number
	if fresh and current == Onboarding.FirstGrowthStep and spurts >= 1 then return Onboarding.NedStep end
	if not fresh and current == Onboarding.NedStep then return Onboarding.Done end
]] },
	{ "ServerScriptService.Server.PlayerData", [[step == Onboarding.NextStep(current, data.growthSpurts or 0)]], [[step == Onboarding.NextStep(current, data.growthSpurts or 0, require(Config.FirstMinute).Fresh(data))]] },
	{ "StarterPlayer.StarterPlayerScripts.TutorialClient", [[Onboarding.NextStep(stepIndex, ClientData.Get().growthSpurts or 0)]], [[Onboarding.NextStep(stepIndex, ClientData.Get().growthSpurts or 0, require(Shared.Config.FirstMinute).Fresh(ClientData.Get()))]] },
	{ "StarterPlayer.StarterPlayerScripts.TutorialClient.Round2", [[Onboarding.NextStep(stepIndex, ClientData.Get().growthSpurts or 0)]], [[Onboarding.NextStep(stepIndex, ClientData.Get().growthSpurts or 0, require(Shared.Config.FirstMinute).Fresh(ClientData.Get()))]] },
	-- while the first minute shows its own scene (on a machine, or a scene is changing) the old tutorial draws nothing. Walked off: its arrow is back
	{ "StarterPlayer.StarterPlayerScripts.TutorialClient.Round2", [[	if step.waitGrow and growthRunning() then]], [[	local me = game:GetService("Players").LocalPlayer
	if (step.waitGrow and growthRunning()) or (me:GetAttribute("FirstMinute") == true and (onMachine or me:GetAttribute("FirstMinutePause") == true)) then]] },
	-- the old goal pill and the old GROW buttons (a second thing to tap, and the OLD growth scene): away on a machine and in the steps that have their own button
	{ "ReplicatedStorage.Shared.UI.GlowWalk", [[	local o, action, inTutorial = current()
	if STUDIO then]], [[	local first = player:GetAttribute("FirstStep")
	if player:GetAttribute("FirstMinute") == true and (lifting or player:GetAttribute("OnMachine") == true or player:GetAttribute("FirstMinutePause") == true or first == "Ready" or first == "Grow" or first == "Coins" or first == "Shop") then
		gui.Enabled, order, jokeUntil = false, nil, 0
		lead(nil, true)
		return
	end
	local o, action, inTutorial = current()
	if STUDIO then]] },
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient.Round2", [[local function growNow()
	needsModal.close()]], [[local function growNow()
	if player:GetAttribute("FirstMinute") == true then return end -- (its own GROW! does it)
	needsModal.close()]] },
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient.Round2", [[	strip.Visible = started and (not progress.maxed]], [[	strip.Visible = started and player:GetAttribute("FirstMinute") ~= true and (not progress.maxed]] },
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient.Round2", [[UIBus.TutorialChanged.Event:Connect(function() refresh() end)
]], [[UIBus.TutorialChanged.Event:Connect(function() refresh() end)
player:GetAttributeChangedSignal("FirstMinute"):Connect(function() refresh() end)
]] },
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient.Round2", [[tile.Activated:Connect(function()
]], [[tile.Activated:Connect(function()
	if player:GetAttribute("FirstMinute") == true then return end
]] },
	-- the start spot must not pull a child off the bench (a phone whose old tutorial starts late)
	{ "ServerScriptService.Server.ActionService", [[data.onboarding.tutorialStep ~= 1 or not Onboarding.StartSpot then return end]], [[data.onboarding.tutorialStep ~= 1 or not Onboarding.StartSpot or player:GetAttribute("OnMachine") == true then return end]] },
	-- no "+EXP", "x5!" or hype words in it
	{ "StarterPlayer.StarterPlayerScripts.TutorialTapsClient", [[	if not UIBus.TutorialRunning() or not machine or machine.trains == "Stamina" then return end]], [[	if not UIBus.TutorialRunning() or not machine or machine.trains == "Stamina" or game:GetService("Players").LocalPlayer:GetAttribute("FirstMinute") == true then return end]] },
	{ "StarterPlayer.StarterPlayerScripts.LiftVibeClient", [[	if type(machine) ~= "table" or type(reps) ~= "number" then return end]], [[	if type(machine) ~= "table" or type(reps) ~= "number" or player:GetAttribute("FirstMinute") == true then return end]] },
	-- daily gift, Favorite window and the rest of the queue wait until it is over
	{ "ReplicatedStorage.Shared.UI.UIBus", [[	if UIBus.InTutorial() then return true end
	local Shared = script.Parent.Parent
	local okS, LiveSwitches]], [[	if UIBus.InTutorial() or game:GetService("Players").LocalPlayer:GetAttribute("FirstMinute") == true then return true end
	local Shared = script.Parent.Parent
	local okS, LiveSwitches]] },
	-- the first growth can't be tapped away before the new body is ready (bodies: about 1.9 s from the gold glow, the figure goes at about 3.2 s).
	-- A child who just hammered GROW! goes on tapping. For everybody's Growth Spurt 1 while bodies' switch is on. After 4 s a tap shortens the look as always
	{ "ReplicatedStorage.Shared.VFX.GrowthFX", [[		tap.Activated:Connect(function() if os.clock() - startedAt >= SKIP_AFTER then skipped = true end end)]], [[		-- (read now: the server's new number can come before the tap)
		local skipAfter = if hooks.first or (GrowthSpurts.FirstGrowthSince and GrowthSpurts.FirstGrowthSince() and (ClientData.Get().growthSpurts or 0) == 0) then 4 else SKIP_AFTER
		tap.Activated:Connect(function() if os.clock() - startedAt >= skipAfter then skipped = true end end)]] },
	-- "You grew! Muscle tier 1" at a quarter of the bar: not while the body really stays the same until the first growth (bodies), in both halves of the test
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient.Round2", [[	if not character then return end
	Audio.Play2D("Grew")]], [[	if not character then return end
	if player:GetAttribute("FirstMinute") == true then return end
	local data = ClientData.Get()
	if GrowthSpurts.FirstGrowthSince and GrowthSpurts.FirstGrowthSince() and (data.growthSpurts or 0) == 0 and type(data.onboarding) == "table" and data.onboarding.size0 == true then return end
	Audio.Play2D("Grew")]] },
}
end)()
shared.FM.edits.onboarding = out
local all = "" for _, e in out do all ..= e[1] .. e[2] .. e[3] end
return #out .. " edits " .. shared.FMsum(all)

end)()))
table.insert(r, 'order' .. ' ' .. tostring((function()
shared.FM.order = { "money", "bodies", "lifting", "auras", "menus", "onboarding" }
shared.FM.new = {
{ "Shared.Config", "FirstMinute", "ModuleScript" },
{ "Server", "FirstNed", "ModuleScript" },
{ "Shared", "FirstLift", "ModuleScript" },
{ "Shared", "FirstRace", "ModuleScript" },
{ "Shared.VFX", "FirstMinuteFX", "ModuleScript" },
{ "Shared.UI.IconMenus", "First", "ModuleScript" },
{ "Shared", "FirstMinuteFlow", "ModuleScript" },
{ "Server", "FirstMinuteCore", "ModuleScript" },
{ "ServerScriptService", "FirstMinuteServer", "Script" },
{ "StarterPlayer.StarterPlayerScripts", "FirstMinuteClient", "LocalScript" },
}
return #shared.FM.new

end)()))
table.insert(r, 's_First' .. ' ' .. tostring((function()
shared.FM.src.First = [====[
-- IconMenus.First (26 Dec 2026, owner: "Yes, build it"; plan: Progress/2026-12-25 New first minute (design).md). Goes to ReplicatedStorage.Shared.UI.IconMenus.First.
-- What a new child sees in the first minute: one big LIFT that never moves, the number, the bar, GROW in the same place, the fight bar against Ned, the POWER BAR
-- card, and the other buttons one by one. It only draws and passes taps on. Reps, keys, the kept tap and the green moment are lifting's (Shared.FirstLift). Without the LocalPlayer attribute FirstMinute = true every call does nothing.
-- The buttons a player has met: the attribute FirstButtons ("Store,Muscles"), written by the server only, and what was met since (First.Met fires, onboarding saves it).
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Shared = script.Parent.Parent.Parent
local M = require(script.Parent)
local Glow = require(script.Parent.Parent.Glow)
local player = Players.LocalPlayer
local First = {}

-- px of the 844 x 390 drawing (a PC draws it 1.5 times bigger, because its drawing is 1220 wide)
local LIFT = { w = 190, h = 84, up = 18, right = 26, least = 66 } -- up, right: from the corner; least: real px high on the smallest phone
local GOLD, WHITE = M.Color.Coin, M.Color.White
local HAND = "rbxassetid://134483091426088" -- (Config.UI "hand": the finger the game already shows)
local TILES = { Store = { "Shop" }, Muscles = { "Body" }, Inventory = { "Items" }, Menu = { "More" } }

function First.On(): boolean return player:GetAttribute("FirstMinute") == true end
local met = {} -- (met on this screen; the server's FirstButtons follows)
First.Met = Instance.new("BindableEvent") -- (id)
function First.Allowed(id: string): boolean
	return not First.On() or met[id] == true or string.find("," .. (player:GetAttribute("FirstButtons") or "") .. ",", "," .. id .. ",", 1, true) ~= nil
end
local function allow(id: string)
	if First.Allowed(id) then return end
	met[id] = true
	First.Met:Fire(id)
end
local function still(): boolean return require(script.Parent.Parent.Theme).ReducedMotion() == true end
local function sound(name: string) pcall(function() require(Shared.Audio).PlayUI(name) end) end
local function go(item: Instance, seconds: number, goal, style: Enum.EasingStyle?, wait: number?)
	local tween = TweenService:Create(item, TweenInfo.new(if still() then 0 else seconds, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, if still() then 0 else wait or 0), goal)
	tween:Play()
	return tween
end

------------------------------------------------------------------------ the stage
local gui, root, screenKey, box = nil, nil, "", nil -- box: LIFT's place in the drawing { x, y, w, h, k }
-- LIFT's place: counted once per screen size and used for LIFT and GROW, sitting, standing, always
local function place(s)
	local wide, high = s.size.X - s.left - s.right, s.size.Y
	local big = if s.phone then 1 else 1.5
	big = math.max(big, LIFT.least / (LIFT.h * s.scale))
	local w, h = LIFT.w * big, LIFT.h * big
	local right = LIFT.right
	if UserInputService.TouchEnabled then
		-- (left of Roblox's jump button, which comes back when you stand up: 70 px wide on a phone, 120 on a tablet)
		local short = math.min(s.size.X, s.size.Y) * s.scale
		right = math.max(right, ((if short <= 500 then 95 else 170) + 12) / s.scale)
	end
	return { x = wide - right - w, y = high - LIFT.up - h, w = w, h = h, k = big, wide = wide, high = high }
end
local parts = {} -- { button, count, bar }: what is drawn now; `state` is what it should show, so a turned or resized screen can draw it anew
local state = { mode = nil, fn = nil, deaf = 0, good = false, count = nil, gold = false, share = nil, touched = false, race = nil, card = nil }
local draw
local function lifting(fn) -- (their module; without it LIFT is still drawn and calls what it was given)
	local module = Shared:FindFirstChild("FirstLift")
	if module then fn(require(module)) end
end
local function stage(): boolean
	if not First.On() then return false end
	if not gui then
		gui = Instance.new("ScreenGui")
		gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "FirstMinute", false, true, 23 -- (under every window)
		gui.ScreenInsets, gui.ZIndexBehavior = Enum.ScreenInsets.DeviceSafeInsets, Enum.ZIndexBehavior.Sibling
		gui.Parent = player:WaitForChild("PlayerGui")
		local function seen() gui.Enabled = First.On() and player:GetAttribute("WindowOpen") ~= true end
		for _, name in ipairs({ "FirstMinute", "WindowOpen" }) do player:GetAttributeChangedSignal(name):Connect(seen) end
		require(script.Parent.Parent.Layout).OnViewport(function() if root then draw() end end)
		seen()
	end
	return true
end

------------------------------------------------------------------------ taps
local function paused(): boolean return player:GetAttribute("FirstMinutePause") == true end -- (onboarding: a scene is changing)
local function tap()
	if state.mode == nil or not gui or not gui.Enabled or os.clock() < state.deaf or (state.mode == "lift" and paused()) then return end
	if not state.touched then
		state.touched = true
		if parts.hand then parts.hand.Visible = false end
	end
	local fn = state.fn
	if state.mode == "grow" then First.LiftAway() end -- (once)
	if fn then task.spawn(fn) end
end
First.Tap = tap -- (for the tests)
-- LIFT's keys are lifting's. GROW needs its own: E, Space and the pad's A, above theirs, only while GROW is there
local KEYS = "FirstGrow"
local function keys()
	ContextActionService:UnbindAction(KEYS)
	if state.mode ~= "grow" or not First.On() then return end
	ContextActionService:BindActionAtPriority(KEYS, function(_, input)
		if player:GetAttribute("WindowOpen") == true then return Enum.ContextActionResult.Pass end
		if input == Enum.UserInputState.Begin then tap() end
		return Enum.ContextActionResult.Sink
	end, false, 9000, Enum.KeyCode.Space, Enum.KeyCode.E, Enum.KeyCode.ButtonA)
end
player:GetAttributeChangedSignal("FirstMinute"):Connect(function() if not First.On() then First.Clear() end end)

------------------------------------------------------------------------ drawing
-- (a word's largest size is in screen px, UIScale leaves it alone: on a big PC it has to grow by hand, seen in the Shop on 26 Dec)
local function grown(holder: Instance)
	local k = Glow.Screen().scale
	if k <= 1 then return end
	for _, limit in ipairs(holder:GetDescendants()) do
		if limit:IsA("UITextSizeConstraint") then limit.MaxTextSize = math.floor(limit.MaxTextSize * k + 0.5) end
	end
end
local beat = nil -- (the button breathes)
local function button()
	if beat then beat:Cancel() beat = nil end
	if parts.button then parts.button:Destroy() end
	parts.button, parts.hand, parts.halo = nil, nil, nil
	if state.mode == nil then return end
	local grow = state.mode == "grow"
	local holder = Glow.New("Frame", { Name = "Lift", Position = UDim2.fromOffset(box.x + box.w / 2, box.y + box.h / 2), AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(box.w, box.h) }, root)
	parts.button = holder
	-- the soft light behind it: always on GROW, on LIFT in the green moment
	parts.halo = Glow.Image(holder, "soft", { Name = "Halo", ImageColor3 = if grow then GOLD else M.Color.Green, ImageTransparency = if grow or state.good then 0.1 else 1,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.6, 2.1) })
	local b, face = M.Tap(holder, if grow then "Grow" else "LiftButton", 0, 0, box.w, box.h, function() end)
	-- (it answers when the finger comes down, not when it goes up; the pad has no finger)
	;(b :: any).InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then tap() end
	end)
	M.Plate(face, if grow then "gold" else "green", box.h)
	M.Text(face, if grow then "GROW!" else "LIFT!", 46 * box.k, 0, 0, 10, nil, nil, { Name = "Word", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -16, 0, math.ceil(46 * box.k) + 1) })
	b.Selectable = true
	grown(holder)
	if not state.touched then -- (a finger beside it until the first tap; it needs no words)
		parts.hand = Glow.New("ImageLabel", { Name = "Hand", Image = HAND, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.93, 0, 0.66, 0), Size = UDim2.fromOffset(50 * box.k, 50 * box.k), ZIndex = 30000 }, holder)
	end
	if grow or not state.touched then
		local scale = Glow.New("UIScale", { Name = "Breath" }, holder)
		if not still() then
			beat = TweenService:Create(scale, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = if grow then 1.08 else 1.05 })
			beat:Play()
		end
	end
end
-- the number, top middle: yellow and with a "!" when it is a big one
local function number(pop: boolean?)
	if parts.count then parts.count:Destroy() parts.count = nil end
	if not state.count then return end
	local size = (if state.gold then 92 else 72) * box.k
	parts.count = Glow.New("Frame", { Name = "Count", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(box.wide / 2, 8), Size = UDim2.fromOffset(200 * box.k, size + 6) }, root)
	M.Text(parts.count, state.count .. (if state.gold then "!" else ""), size, 0, 0, 200 * box.k, if state.gold then GOLD else WHITE, nil, { Name = "Number" })
	grown(parts.count)
	if pop and not still() then
		local scale = Glow.New("UIScale", { Name = "Pop", Scale = 1.5 }, parts.count)
		go(scale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
	end
end
local setBar = nil
local function bar()
	if parts.bar then parts.bar:Destroy() parts.bar = nil end
	if not state.share then return end
	local h = 26 * box.k
	local from = if UserInputService.TouchEnabled then 118 / Glow.Screen().scale else 20 -- (Roblox's thumbstick ends 103 px from the left)
	local w = math.min(250 * box.k, box.x - 22 - from)
	local track, set = M.Bar(root, state.share >= 1, box.x - 22 - w, box.y + box.h - h, w, h)
	parts.bar, setBar = track, set
	set(state.share)
end
-- A STILL PORTRAIT from the game's own character: head, hair and the top of the shirt in a ViewportFrame (coordinator, 26 Dec: no upload). One copy, nothing
-- in it moves, so Roblox draws it once and keeps the picture. It stands upright, also when the character lies on the bench. false = the picture under it stays
local LIMBS = { Head = "Neck", UpperTorso = "", LeftUpperArm = "LeftShoulder", RightUpperArm = "RightShoulder" }
local MOST = 24 -- (parts: hair, muscles; a copy with more is not made)
local SEEN = { "BasePart", "DataModelMesh", "SurfaceAppearance", "Decal", "Texture", "Clothing", "BodyColors", "Humanoid", "Accessory" }
local function still3D(view: ViewportFrame, from: Model, turn: number): boolean
	local was = from.Archivable
	from.Archivable = true
	local copy = from:Clone()
	from.Archivable = was
	if not copy then return false end
	local function fail(): boolean copy:Destroy() return false end
	local torso, head = copy:FindFirstChild("UpperTorso"), copy:FindFirstChild("Head")
	if not (torso and head) then return fail() end
	-- where each kept part stands when he stands: from the joints' own rest places
	local to = { [torso] = CFrame.identity }
	for name, joint in pairs(LIMBS) do
		local part = copy:FindFirstChild(name)
		local motor = part and joint ~= "" and part:FindFirstChild(joint)
		if motor and motor:IsA("Motor6D") then to[part] = motor.C0 * motor.C1:Inverse() end
	end
	if not to[head] then return fail() end
	-- what is fixed to them (hair, muscle shapes) keeps its place on them
	local main = {}
	for part in pairs(to) do main[part] = true end
	local list = copy:GetDescendants()
	for _ = 1, 2 do -- (twice: a piece can hang on a piece)
		for _, d in ipairs(list) do
			if (d:IsA("JointInstance") and not d:IsA("Motor6D")) or d:IsA("WeldConstraint") then
				local a, b = d.Part0, d.Part1
				if a and b and (to[a] == nil) ~= (to[b] == nil) then
					local host, piece = if to[a] then a else b, if to[a] then b else a
					if piece.Parent ~= copy or not piece:FindFirstChildOfClass("Motor6D") then to[piece] = to[host] * host.CFrame:ToObjectSpace(piece.CFrame) end
				end
			end
		end
	end
	local count = 0
	for _, d in ipairs(list) do
		if d.Parent == nil then continue end
		local keep = false
		for _, class in ipairs(SEEN) do keep = keep or d:IsA(class) end
		if d:IsA("BasePart") then
			keep = to[d] ~= nil and d.Transparency < 1
			if keep then count += 1 end
		end
		if d:IsA("Decal") then d.LocalTransparencyModifier = 0 end -- (lifting hides the real Ned while his copy lifts, his face too)
		if not keep and not (d:IsA("Model") or d:IsA("Folder")) then d.Parent = nil end
	end
	if count > MOST or not head:IsDescendantOf(copy) then return fail() end
	for part, place in pairs(to) do
		if part:IsDescendantOf(copy) then
			part.Anchored, part.LocalTransparencyModifier = true, 0
			part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
			part.CFrame = place
		end
	end
	local human = copy:FindFirstChildOfClass("Humanoid")
	if human then
		human.RequiresNeck, human.BreakJointsOnDeath, human.EvaluateStateMachine = false, false, false
		human.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	-- from the hair to the chest; a tall hair makes him smaller, never cut
	local at, h = to[head].Position, head.Size.Y
	local top = at.Y + h * 0.6
	for part, place in pairs(to) do
		if not main[part] and part:IsDescendantOf(copy) and place.Position.Y > at.Y - h * 0.5 and part.Size.Y < h * 3 then
			local e = part.Size / 2
			top = math.max(top, place.Position.Y + math.abs(place.RightVector.Y) * e.X + math.abs(place.UpVector.Y) * e.Y + math.abs(place.LookVector.Y) * e.Z)
		end
	end
	local tall = (top - (at.Y - h * 1.15)) * 1.06
	local middle = Vector3.new(at.X, top + tall * 0.03 - tall / 2, at.Z)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 18
	camera.CFrame = CFrame.lookAt(middle + CFrame.Angles(0, math.rad(turn), 0) * Vector3.new(0, 0, -tall / 2 / math.tan(math.rad(9))), middle)
	camera.Parent = view
	view.CurrentCamera = camera
	view.Ambient, view.LightColor = Color3.fromRGB(150, 150, 164), Color3.fromRGB(255, 240, 222)
	view.LightDirection = (camera.CFrame.RightVector * 0.7 - Vector3.yAxis + camera.CFrame.LookVector * 0.9).Unit
	local world = Instance.new("WorldModel")
	copy.Parent = world
	world.Parent = view
	return true
end
-- the two portraits of this race: made once, kept when the screen turns, gone with the race
local heads = {} -- [name] = { view = ViewportFrame?, tried = true }
local function noHeads()
	for _, one in pairs(heads) do if one.view then one.view:Destroy() end end
	table.clear(heads)
end
local function weak(): boolean
	local ok, low = pcall(function() return require(Shared.LowEnd).IsLowEnd() end)
	return ok and low == true
end
local function portrait(name: string, face: GuiObject, turn: number)
	local one = heads[name]
	if one then
		if one.view then one.view.Parent = face end
		return
	end
	one = {}
	heads[name] = one
	if weak() then return end -- (a phone that already struggles keeps the plain pictures)
	task.spawn(function()
		for _ = 1, 20 do -- (his clothes, or he himself, may come a moment later; 5 s, then the plain picture stays)
			if heads[name] ~= one then return end
			local npcs = workspace:FindFirstChild("NPCs")
			local from = if name == "You" then player.Character else npcs and npcs:FindFirstChild("NoodleNed")
			if from and from:FindFirstChild("Head") and from:FindFirstChildOfClass("Shirt") and (name ~= "You" or player:HasAppearanceLoaded()) then
				local view = Glow.New("ViewportFrame", { Name = "Head", Size = UDim2.fromScale(1, 1) }, nil)
				local ok, made = pcall(still3D, view, from, turn)
				local now = parts.race and parts.race:FindFirstChild(name)
				if ok and made and now then
					one.view = view
					view.Parent = now:FindFirstChild("Face")
					local plain = view.Parent and view.Parent:FindFirstChild("Plain")
					if plain then plain.Visible = false end
				else
					view:Destroy()
				end
				return
			end
			task.wait(0.25)
		end
	end)
end
-- the fight bar: two faces, your gold against Ned's green, no names. Right of Roblox's own buttons, left of STOP
local setRace = nil
local GREEN = Color3.fromHex("#2FA84F") -- (his shirt)
local function side(yours: number, his: number, goal: number): number -- how much of the bar is yours; full only when you have won
	if yours >= goal then return 1 end
	return math.clamp(0.5 + 0.12 * yours / goal + 0.36 * (yours - his) / goal, 0.1, 0.94)
end
First.Share = side -- (for the tests)
local function race()
	if parts.race then
		for _, one in pairs(heads) do if one.view then one.view.Parent = nil end end -- (kept for the new drawing)
		parts.race:Destroy()
		parts.race = nil
	end
	if not state.race then noHeads() return end
	local s = Glow.Screen()
	-- (lifting's STOP begins 107 px of the drawing before the right edge on a phone, 123 on a PC, and some air)
	local from, to = math.max(s.barLeft - s.left, 0) + 10, box.wide - math.max((if s.phone then 107 else 123) + 12, 104 / s.scale)
	local w, h = math.min(to - from, 440 * box.k), 50 * math.min(box.k, 1.5)
	local holder = Glow.New("Frame", { Name = "Race", Position = UDim2.fromOffset((from + to - w) / 2, 8), Size = UDim2.fromOffset(w, h) }, root)
	parts.race = holder
	local tall = h * 0.46
	local track = Glow.New("Frame", { Name = "Track", Position = UDim2.fromOffset(h * 0.7, (h - tall) / 2), Size = UDim2.fromOffset(w - h * 1.4, tall), BackgroundTransparency = 0, BackgroundColor3 = GREEN, ClipsDescendants = true }, holder)
	Glow.New("UIStroke", { Name = "Edge", Color = Color3.fromHex("#0A0C12"), Thickness = 4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, track)
	local shade = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 0.65) })
	local mine = Glow.New("Frame", { Name = "Mine", Size = UDim2.fromScale(side(state.race[1], state.race[2], state.race[3]), 1), BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("#FFB21E") }, track)
	local dark = Glow.New("Frame", { Name = "Shade", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BackgroundColor3 = Color3.new() }, track)
	Glow.New("UIGradient", { Rotation = 90, Transparency = shade }, dark)
	Glow.New("Frame", { Name = "Front", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 6, 1, 0), BackgroundTransparency = 0, BackgroundColor3 = WHITE }, mine)
	local function plate2(name: string, at: number, color: Color3, turn: number, picture: string?)
		local plate = Glow.New("Frame", { Name = name, Position = UDim2.fromOffset(at, 0), Size = UDim2.fromOffset(h, h), BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("#0A0C12") }, holder)
		Glow.New("Frame", { Name = "Rim", Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), BackgroundTransparency = 0, BackgroundColor3 = color }, plate)
		local face = Glow.New("Frame", { Name = "Face", Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12), BackgroundTransparency = 0, BackgroundColor3 = color:Lerp(Color3.fromHex("#0A0C12"), 0.6), ClipsDescendants = true }, plate)
		if picture then Glow.New("ImageLabel", { Name = "Plain", Image = picture, Size = UDim2.fromScale(1, 1) }, face)
		else M.Icon(face, "flag", h * 0.12, h * 0.1, h * 0.54, { Name = "Plain" }) end
		portrait(name, face, turn)
		local one = heads[name]
		if one and one.view then face.Plain.Visible = false end
	end
	plate2("You", 0, Color3.fromHex("#FFB21E"), -16, "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150")
	plate2("Ned", w - h, GREEN, 16) -- (they look at each other)
	setRace = function(share: number) go(mine, 0.18, { Size = UDim2.fromScale(share, 1) }, Enum.EasingStyle.Back) end
end
-- one thing to buy: its picture, its price in coins, one BUY button. buy() says if it worked: true = the card goes, false = BUY can be tapped again
local function card()
	if parts.card then parts.card:Destroy() parts.card = nil end
	local c = state.card
	if not c then return end
	local on = Glow.Screen().scale
	local k = math.max(math.min(box.k, 1.5), 44.5 / 46 / on) -- (BUY is never under 44 px)
	local w, h = 208 * k, 176 * k
	local holder = Glow.New("Frame", { Name = "Card", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(box.wide - 26 - w / 2, math.max(66, 60 / on)), Size = UDim2.fromOffset(w, h) }, root)
	parts.card = holder
	M.Tile(holder, M.Of("Bars"), w, h, { k = k, ready = true })
	M.Icon(holder, c.art, w / 2 - 44 * k, 2 * k, 88 * k, { Name = "Picture" })
	M.Text(holder, c.name, 23 * k, 6, 88 * k, w - 12, nil, nil, { Name = "Name" })
	local b, face = M.Tap(holder, "Buy", 12 * k, 118 * k, w - 24 * k, 46 * k, function()
		if c.busy or os.clock() < state.deaf then return end
		c.busy = true
		sound("Click")
		task.spawn(function()
			local ok, bought = pcall(c.buy)
			c.busy = false
			if ok and bought == true and state.card == c then
				state.card = nil
				card()
				sound("QuestClaim")
			end
		end)
	end)
	M.Plate(face, "green", 46 * k)
	M.Text(face, "Buy", 24 * k, 12 * k, 12 * k, 56 * k, nil, nil, { Name = "Word" })
	M.Icon(face, "coins", 78 * k, 7 * k, 30 * k, { Name = "Coin" })
	M.Text(face, c.price, 24 * k, 110 * k, 12 * k, w - 24 * k - 118 * k, GOLD, Enum.TextXAlignment.Left, { Name = "Price" })
	grown(holder)
	return b
end
draw = function()
	local s = Glow.Screen()
	local key = `{s.size.X}|{s.size.Y}|{s.scale}|{s.left}|{s.right}`
	if root and key == screenKey then return end
	for _, one in pairs(heads) do if one.view then one.view.Parent = nil end end
	if root then root:Destroy() end
	screenKey, box, parts = key, place(s), {}
	root = Glow.Root(gui, s, "Stage")
	root.Size = UDim2.fromOffset(box.wide, box.high)
	button() number() bar() race() card()
end

------------------------------------------------------------------------ for the other scripts
-- LIFT, until LiftAway. Its tap is FirstLift.Lift (or fn). Calling it again draws nothing anew: nothing jumps
function First.Lift(fn: (() -> ())?)
	if not stage() then return end
	draw()
	state.fn = fn or function() lifting(function(L) L.Lift() end) end
	if state.mode ~= "lift" then state.mode = "lift" button() end
	keys()
end
-- GROW, in LIFT's place; fn runs once. The child is still tapping LIFT: those taps are lost for half a second
function First.Grow(fn: () -> ())
	if not stage() then return end
	draw()
	state.fn, state.mode, state.touched, state.deaf = fn, "grow", false, os.clock() + 0.5
	button() keys()
	if not still() then
		local scale = parts.button:FindFirstChild("Breath")
		if scale and beat then
			local breath = beat
			breath:Cancel()
			scale.Scale = 1.35
			go(scale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back).Completed:Connect(function() if beat == breath and scale.Parent then breath:Play() end end)
		end
	end
	sound("QuestClaim")
end
function First.LiftAway()
	state.mode, state.fn = nil, nil
	if root then button() end
	keys()
end
-- the green moment (lifting's attribute FirstMinuteGlow; onboarding connects it)
function First.Good(on: boolean)
	state.good = on
	if parts.halo and state.mode == "lift" then go(parts.halo, 0.08, { ImageTransparency = if on then 0.1 else 1 }) end
end
-- a new scene: taps on LIFT, GROW and BUY are lost for this long, so nobody skips it by accident. (Lifting's keys: FirstMinutePause)
function First.Hold(seconds: number) state.deaf = math.max(state.deaf, os.clock() + seconds) end
function First.Count(n: number?, big: boolean?)
	if not stage() then return end
	draw()
	state.count, state.gold = n, big == true
	number(true)
end
-- how full the first bar is, 0 to 1 (nil = no bar)
function First.Fill(share: number?)
	if not stage() then return end
	draw()
	local full = share ~= nil and share >= 1
	local new = state.share == nil or share == nil or full ~= (state.share >= 1)
	state.share = share
	if new then bar() elseif setBar then setBar(share) end
end
-- the fight against Ned: reps so far (lifting's FirstRace.Progress gives exactly these three). nil = away
function First.Race(yours: number?, his: number?, goal: number?)
	if not stage() then return end
	draw()
	local was = state.race
	state.race = if yours then { yours, his or 0, math.max(goal or 1, 1) } else nil
	if not yours or not was then race() elseif setRace then setRace(side(yours, his or 0, math.max(goal or 1, 1))) end
end
-- the one thing to buy. price = a number from the config; buy() may wait for the server and returns true when it is really bought. nil = away
function First.Card(what: { name: string, art: string, price: number, buy: () -> boolean }?)
	if not stage() then return end
	draw()
	if what and parts.shout then parts.shout:Destroy() parts.shout = nil end -- (YOU WIN! never lies on it)
	state.card = if what then { name = what.name, art = what.art, price = require(script.Parent.Parent.Kit).Format(what.price), buy = what.buy, busy = false } else nil
	state.deaf = math.max(state.deaf, os.clock() + (if what then 0.4 else 0))
	card()
	if what and parts.card and not still() then
		local scale = Glow.New("UIScale", { Name = "Pop", Scale = 0.5 }, parts.card)
		go(scale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	end
end
-- YOU WIN! and the like, big, for a moment
function First.Shout(text: string, seconds: number?)
	if not stage() then return end
	draw()
	if parts.shout then parts.shout:Destroy() end
	local size = 70 * box.k
	local w = math.min(520 * box.k, box.wide - 40)
	local holder = Glow.New("Frame", { Name = "Shout", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(box.wide / 2, 14), Size = UDim2.fromOffset(w, size + 6), ZIndex = 20000 }, root)
	parts.shout = holder
	M.Text(holder, text, size, 0, 0, w, GOLD, nil, { Name = "Words" })
	grown(holder)
	local scale = Glow.New("UIScale", { Name = "Pop", Scale = if still() then 1 else 0.4 }, holder)
	go(scale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(seconds or 1.8, function() holder:Destroy() end)
end
-- the child meets a button: it pops up big in the middle, flies to its place and is pointed at until it is tapped. done(tapped) comes exactly once
function First.Pop(id: string, done: ((boolean) -> ())?)
	local ended = false
	local function finish(tapped: boolean)
		if ended then return end
		ended = true
		if done then task.spawn(done, tapped) end
	end
	local tile = TILES[id]
	if not stage() or not tile then allow(id) finish(false) return end
	if First.Allowed(id) then finish(false) return end -- (met before)
	draw()
	state.deaf = os.clock() + 1.4 -- (nobody taps LIFT or GROW by accident while it flies)
	sound("Whoosh")
	local size = 124 * box.k
	local art = require(Shared.Config.IconArt).Button[tile[1]]
	local holder = Glow.New("Frame", { Name = "Pop" .. id, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(box.wide / 2, box.high * 0.46), Size = UDim2.fromOffset(size, size), ZIndex = 20000 }, root)
	Glow.Image(holder, "soft", { Name = "Halo", ImageColor3 = GOLD, ImageTransparency = 0.2, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(2, 2) })
	local face = Glow.New("Frame", { Name = "Face", Size = UDim2.fromScale(1, 1) }, holder)
	M.Tint(face, M.Of(id), size / 92, size, size)
	M.Icon(face, art, size * 0.1, -size * 0.12, size * 0.8)
	M.Text(face, tile[1], size * 0.26, 0, size * 0.7, size, nil, nil, { Name = "Word" })
	grown(holder)
	local scale = Glow.New("UIScale", { Name = "Pop", Scale = if still() then 1 else 0.3 }, holder)
	go(scale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	task.spawn(function()
		task.wait(0.9)
		allow(id) -- (the menu makes room for it now)
		local real, untilT = nil, os.clock() + 2
		repeat
			task.wait(0.05)
			local hud = gui.Parent:FindFirstChild("MainHud")
			real = hud and hud:FindFirstChild(id, true)
		until (real and real:IsA("GuiObject") and real.Visible and real.AbsoluteSize.X > 4) or os.clock() > untilT
		if not (real and real:IsA("GuiObject") and real.AbsoluteSize.X > 4) then holder:Destroy() finish(false) return end -- (no such tile: never stand in the way)
		local own = real:FindFirstChild("Face")
		if own then own.Visible = false end
		task.wait(0.12) -- (the menu's own layout)
		local k = Glow.Screen().scale
		local at = (real.AbsolutePosition + real.AbsoluteSize / 2 - root.AbsolutePosition) / k
		go(holder, 0.35, { Position = UDim2.fromOffset(at.X, at.Y) })
		go(scale, 0.35, { Scale = real.AbsoluteSize.X / k / size })
		task.wait(if still() then 0 else 0.36)
		if own then own.Visible = true end
		holder:Destroy()
		sound("Click")
		local Spotlight = require(script.Parent.Parent.Spotlight)
		if not real.Parent or not First.On() then finish(false) return end
		Spotlight.Point(real)
		local tapped = false
		local link = (real :: any).Activated:Once(function() tapped = true end)
		while not tapped and real.Parent and First.On() and player:GetAttribute("WindowOpen") ~= true do task.wait(0.1) end
		link:Disconnect()
		if Spotlight.Pointed() == real then Spotlight.Point(nil) end
		finish(tapped or player:GetAttribute("WindowOpen") == true)
	end)
end
-- walked off for good, or the first minute is over
function First.Clear()
	state.good = false
	state.count, state.share, state.touched, state.deaf, state.race, state.card = nil, nil, false, 0, nil, nil
	First.LiftAway()
	noHeads()
	if root then root:Destroy() end
	root, parts, screenKey = nil, {}, ""
end
return First
]====]
return shared.FMsum(shared.FM.src.First)

end)()))
table.insert(r, 's_FirstLift' .. ' ' .. tostring((function()
shared.FM.src.FirstLift = [====[
-- FirstLift (ReplicatedStorage.Shared.FirstLift), 26 Dec 2026, lifting: a new player's first reps.
-- Does something only while the server has set the player attribute FirstMinute = true (onboarding's one switch). Without it
-- every hook in MachineClient falls through and lifting is as before.
--   FirstMinute       (server, onboarding) the switch       FirstReps (server, money) reps that count, kept over a rejoin
--   FirstMinutePause  (client, onboarding) true = a scene is changing: taps do nothing
--   FirstMinuteGlow   (client, set here) true = the green moment
-- FirstLift.Landed (n, big, barPart) fires at every lockout: auras (coins, burst), menus (button pop), FirstRace.
-- FirstLift.Say("Laugh"): Ned laughs (onboarding's scene).
-- FirstLift.BindButton(button): the green glow on menus' LIFT button. FirstLift.Lift(): what the button's press calls.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local player = Players.LocalPlayer -- (nil on the server, which only uses AddPlates)

local FirstLift = {}
FirstLift.Seconds = { 1.2, 1.05, 0.93, 0.84, 0.77, 0.71, 0.67, 0.64, 0.62, 0.6 } -- tap to ready, rep 1..10, then the last
FirstLift.Notes = { 0, 2, 4, 5, 7, 9, 11, 12, 14, 16 } -- semitones: every rep one step up a major scale
FirstLift.Plates = { { rep = 4, plate = "s:10" }, { rep = 7, plate = "s:25" } } -- a pair each
FirstLift.GlowFrom = 3     -- the first rep that can be a bigger hit
FirstLift.GlowOpens = 0.7  -- share of the rep before it
FirstLift.GlowAfter = 0.35 -- seconds after that rep
FirstLift.Landed = Instance.new("BindableEvent")
-- our own computer voices from the trainer rolls, already uploaded (Marcus "Number one!", heard from "one" on; Gus "Ha ha!")
FirstLift.Voices = { One = { id = "rbxassetid://100872413525355", from = 0.4 }, Laugh = { id = "rbxassetid://117900411257967", pitch = 1.25 } }

local GREEN = Color3.fromRGB(92, 230, 110)
local session, lift, stroke, watch = nil, nil, nil, nil

local function pick(list, n) return list[math.clamp(n, 1, #list)] end
function FirstLift.On(): boolean return player ~= nil and player:GetAttribute("FirstMinute") == true end
-- a voice is extra: nothing waits for it, and if it doesn't load you just don't hear it
function FirstLift.Say(name: string)
	local voice, SoundService = FirstLift.Voices[name], game:GetService("SoundService")
	local sound = Instance.new("Sound")
	sound.Name, sound.SoundId, sound.Volume, sound.PlaybackSpeed = "First" .. name, voice.id, 1.2, voice.pitch or 1
	sound.SoundGroup = SoundService:FindFirstChild("Gameplay")
	if voice.from then sound.PlaybackRegionsEnabled, sound.PlaybackRegion = true, NumberRange.new(voice.from, 60) end
	sound.Parent = SoundService
	sound:Play()
	game:GetService("Debris"):AddItem(sound, 4)
end
-- LiftSoul calls this after it drew: a new player sees no weight, stamina, fire %, Auto, plates or CHANGE. Only Stop stays (the rep number is menus' First.Count)
function FirstLift.Calm(ui)
	local on = FirstLift.On()
	ui.root.LeftSide.Visible = not on -- (stamina, fire %, Auto, coins of the rep)
	ui.repsBox.Visible = not on
	if on then
		for _, part in ipairs({ ui.top, ui.shout, ui.small, ui.change }) do part.Visible = false end
	end
end
function FirstLift.Active(current): boolean
	return FirstLift.On() and current ~= nil and current.machine.trains ~= "Stamina"
		and require(Shared.LiftMotion).Family(current.machine.pose) ~= "None"
end
function FirstLift.Paused(): boolean return player:GetAttribute("FirstMinutePause") == true end
function FirstLift.Pitch(n: number): number return 2 ^ (pick(FirstLift.Notes, n) / 12) end
function FirstLift.Volume(n: number): number return 0.5 + 0.05 * math.clamp(n - 1, 0, 9) end
-- reps so far: the server's number after a rejoin, else what this screen has counted
local counted = 0
function FirstLift.Count(): number
	counted = math.max(counted, tonumber(player:GetAttribute("FirstReps")) or 0)
	return counted
end

-- the bar text with the plates that rep n has earned on top of the player's own
function FirstLift.AddPlates(base: string, n: number): string
	for _, p in ipairs(FirstLift.Plates) do
		if n >= p.rep then base = if base == "" then p.plate else base .. "," .. p.plate end
	end
	return base
end

-- what the bar shows when nobody has published a list for it yet (PlateClient draws the same)
function FirstLift.BarText(model, machine): string
	local text = model:GetAttribute("Loadout")
	if type(text) ~= "string" then text = model:GetAttribute("PlateLoad") end
	if type(text) == "string" then return text end
	local step = machine.tiers[model:GetAttribute("Tier") or 1] or machine.tiers[1]
	local side = require(Shared.PlateLook).Best(machine.tiers[1].weight, step.weight, step.plateTier or 0)
	local out = {}
	for _, p in ipairs(side) do table.insert(out, (if p.tier then "f" .. p.tier .. ":" else "s:") .. p.lb) end
	return table.concat(out, ",")
end

------------------------------------------------------------------------
-- One rep: moves on the very first frame, sinks, shakes halfway up, shoots up. The shake is gone by rep 4.
------------------------------------------------------------------------
local function smooth(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local LOCK = 0.82 -- share of the rep where the bar locks out
function FirstLift.Depth(state, now: number)
	local u = (now - state.start) / state.first.seconds
	local fx = state.fx or {}
	state.fx = fx
	fx.head, fx.chest, fx.strain, fx.brace = 0, 0, 0, nil
	if u >= 1 then fx.phase = "done" return 0, "done", 1, fx end
	if u >= LOCK then fx.phase = "hold" return 0, "hold", (u - LOCK) / (1 - LOCK), fx end
	local shake = state.first.shake
	local bottom, half = 0.36 - shake * 0.2, 0.48 - shake * 0.2 -- (a longer shake takes its time from the sink)
	local stick = half + shake
	local from = state.first.from
	-- a curl goes up first: the same beats, turned round, then the way down
	if state.contract then
		local top = stick + 0.1
		if u < stick then
			fx.phase = "lower"
			fx.strain = if u > half then 1 else 0
			return math.max(from, 0.5 * math.sin(math.pi / 2 * math.min(u / half, 1))), "lower", u / top, fx
		elseif u < top then
			fx.phase, fx.chest = "lower", 6
			return 0.5 + 0.5 * smooth((u - stick) / (top - stick)), "lower", u / top, fx
		end
		fx.phase = "press"
		return 1 - smooth((u - top) / (LOCK - top)), "press", (u - top) / (LOCK - top), fx
	end
	if u < bottom then
		fx.phase, fx.head = "lower", -5 * u / bottom
		return from + (1 - from) * math.sin(math.pi / 2 * u / bottom), "lower", u / bottom, fx
	end
	fx.phase = "press"
	local p = (u - bottom) / (LOCK - bottom)
	if u < half then return 1 - 0.5 * smooth((u - bottom) / (half - bottom)), "press", p, fx end
	if u < stick then
		fx.strain, fx.head = 1, 10
		return 0.5 + (if state.first.calm then 0 else 0.02 * math.sin((now - state.start) * 70)), "press", p, fx
	end
	local v = (u - stick) / (LOCK - stick)
	fx.chest = 6 * v
	return 0.5 * (1 - v) ^ 3, "press", p, fx
end

------------------------------------------------------------------------
-- Tap, glow, begin (MachineClient's tryLift / beginRep hand over to these)
------------------------------------------------------------------------
function FirstLift.Glowing(current, now: number): boolean
	local g = current.firstGlow
	return g ~= nil and now >= g.from and now <= g.to
end
function FirstLift.Tap(current, begin)
	if FirstLift.Paused() or current.racking then return end
	local now = os.clock()
	if now - (current.firstTap or -1) < 0.05 then return end -- (one press that arrives twice: LIFT and finger-anywhere)
	current.firstTap = now
	if FirstLift.Glowing(current, now) then current.firstBig = true end -- (a bonus; a tap at any other time is a plain rep)
	if current.repEnd and now < current.repEnd then current.queued = true return end
	begin()
end
function FirstLift.Begin(current, repState, tier: number)
	if FirstLift.Paused() then current.queued, current.firstBig = false, nil return end
	local LiftMotion = require(Shared.LiftMotion)
	local machine, model, now = current.machine, current.model, os.clock()
	local poses = require(Shared.Config.Poses)
	local n = FirstLift.Count() + 1
	local seconds = pick(FirstLift.Seconds, n)
	local old, from = repState[model], 0
	if old and old.setup then from = math.clamp((LiftMotion.Setup(old.pose, now - old.start)), 0, 1) end -- (no jump out of the lift-off)
	current.seq = (current.seq or 0) + 1
	local lockAt = seconds * LOCK
	repState[model] = {
		pose = machine.pose, family = LiftMotion.Family(machine.pose), contract = (poses[machine.pose] or {}).contract == true,
		start = now, lower = seconds * 0.36, press = seconds * (LOCK - 0.36), peak = 0, hold = seconds * (1 - LOCK), brace = 0,
		tier = tier or 1, shake = false, grind = false, crit = false, seq = current.seq, lockAt = lockAt,
		first = { n = n, seconds = seconds, from = from, big = current.firstBig == true, shake = math.max(0, 0.24 - 0.08 * (n - 1)),
			calm = require(Shared.UI.Theme).ReducedMotion() },
	}
	current.queued, current.firstBig, current.nextBig = false, nil, false
	current.repEnd = now + seconds
	current.firstGlow = if n + 1 >= FirstLift.GlowFrom
		then { from = now + seconds * FirstLift.GlowOpens, to = now + seconds + FirstLift.GlowAfter } else nil
	ReplicatedStorage.Remotes.MachineAction:FireServer("Lift", current.seq, nil, false, lockAt)
	if n == 1 then
		local head = player.Character and player.Character:FindFirstChild("Head")
		task.delay(seconds * 0.3, function() if head and head.Parent then require(Shared.Audio).PlayAt("Breath", head) end end)
	end
end

------------------------------------------------------------------------
-- Plates by themselves (on this screen; the server copies them for the others)
------------------------------------------------------------------------
local function takesPlates(machine): boolean return machine.plateKind == "Bar" and not machine.dumbbell end
local function plateParts(model, bar)
	local list = {}
	local folder = model:FindFirstChild("Plates")
	for _, part in ipairs(folder and folder:GetDescendants() or {}) do
		if part:IsA("BasePart") then
			local size = bar.CFrame:VectorToObjectSpace(part.CFrame:VectorToWorldSpace(part.Size))
			local x = bar.CFrame:PointToObjectSpace(part.Position).X
			if math.max(math.abs(size.Y), math.abs(size.Z)) >= 0.8 and math.abs(x) > 0.8 then table.insert(list, { part = part, x = x }) end
		end
	end
	return list
end
local function outerX(model, bar): number
	local out = 0
	for _, p in ipairs(plateParts(model, bar)) do out = math.max(out, math.abs(p.x)) end
	return out
end
local function bang(model, character)
	local Audio = require(Shared.Audio)
	local bar = model:FindFirstChild("Bar") or model.PrimaryPart
	Audio.PlayAt("GeneticsClank", bar, { volume = 1.6, spread = 0 })
	Audio.PlayAt("FloorThud", bar, { spread = 0 })
	require(Shared.VFX.LiftIron).Slam(model, character, true)
end
-- the new pair flies in from outside while the real one waits unseen, then lands with a bang
local SLIDE = 0.16
local function slam(model, character, before: number)
	local bar = model:FindFirstChild("Bar")
	if not bar or require(Shared.UI.Theme).ReducedMotion() then bang(model, character) return end
	local started, ghosts, conn = os.clock(), nil, nil
	local function finish()
		conn:Disconnect()
		for _, g in ipairs(ghosts or {}) do
			g.part.LocalTransparencyModifier = 0 -- (always given back: PlateClient keeps these parts and uses them again)
			g.ghost:Destroy()
		end
		bang(model, character)
	end
	conn = RunService.RenderStepped:Connect(function()
		local now = os.clock()
		if not bar.Parent or not session or session.model ~= model then finish() return end
		if not ghosts then
			local fresh = {}
			for _, p in ipairs(plateParts(model, bar)) do if math.abs(p.x) > before + 0.04 then table.insert(fresh, p) end end
			if #fresh == 0 then if now - started > 0.6 then finish() end return end
			ghosts, started = {}, now
			for _, p in ipairs(fresh) do
				local ghost = p.part:Clone()
				ghost.Anchored, ghost.CanCollide, ghost.CanQuery, ghost.CanTouch = true, false, false, false
				ghost.Parent = workspace.CurrentCamera
				p.part.LocalTransparencyModifier = 1
				table.insert(ghosts, { part = p.part, ghost = ghost, side = if p.x < 0 then -1 else 1 })
			end
		end
		local k = (now - started) / SLIDE
		if k >= 1 then finish() return end
		for _, g in ipairs(ghosts) do
			g.ghost.CFrame = g.part.CFrame + bar.CFrame.RightVector * (g.side * 3 * (1 - k * k))
		end
	end)
end
local function keepPlates(show: boolean)
	local s = session
	if not s or s.setting or not takesPlates(s.machine) then return end
	local text = s.model:GetAttribute("Loadout")
	if text == nil then
		if s.text then return end -- (the rack let go of the bar)
		s.own = true -- (the rack never published here: taken off again when you leave)
		text = s.shown -- (as it was when you got on: the server's PlateLoad may wear our plates by now)
	end
	if text ~= s.text then s.base = text end -- (the rack wrote its own list again: ours go back on top)
	local want = FirstLift.AddPlates(s.base, FirstLift.Count())
	if want == text then return end
	local bar = s.model:FindFirstChild("Bar")
	local before = if show and bar then outerX(s.model, bar) else 0
	s.setting, s.text = true, want
	s.model:SetAttribute("Loadout", want)
	player:SetAttribute("PlateRackLoad", want) -- (PlateClient draws at once)
	s.setting = false
	if show then slam(s.model, player.Character, before) end
end

------------------------------------------------------------------------
-- The lockout
------------------------------------------------------------------------
local push = nil
local function cameraPush(amount: number)
	local camera = workspace.CurrentCamera
	if require(Shared.UI.Theme).ReducedMotion() or not camera then return end
	if not push then push = { camera = camera, fov = camera.FieldOfView } end
	if push.tween then push.tween:Cancel() end
	local mine = push
	camera.FieldOfView = mine.fov - amount
	mine.tween = TweenService:Create(camera, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = mine.fov })
	mine.tween.Completed:Connect(function(how) if how == Enum.PlaybackState.Completed and push == mine then push = nil end end)
	mine.tween:Play()
end
function FirstLift.Land(state, model, character, bar, metal: boolean)
	local n, big = state.first.n, state.first.big
	counted = math.max(counted, n)
	local Audio = require(Shared.Audio)
	local volume = FirstLift.Volume(n)
	if metal then Audio.PlayAt("Clank", bar, { pitch = 1 + 0.03 * math.min(n - 1, 9), volume = 2 * volume, spread = 0 }) end
	Audio.Play2D("GoodLift", { pitch = FirstLift.Pitch(n), volume = volume, spread = 0 })
	if n == 1 or big then
		Audio.Play2D("BigRep", { spread = 0 })
		if n == 1 then
			Audio.Play2D("CrowdOoh", { spread = 0 })
			FirstLift.Say("One")
		end
		cameraPush(if n == 1 then 5 else 3)
		if metal then require(Shared.VFX.LiftIron).Slam(model, character, true) end
	end
	local slams = false
	for _, p in ipairs(FirstLift.Plates) do slams = slams or p.rep == n end
	keepPlates(slams)
	FirstLift.Landed:Fire(n, big, bar)
end

------------------------------------------------------------------------
-- On and off the machine
------------------------------------------------------------------------
function FirstLift.BindButton(button: GuiObject)
	if stroke then stroke:Destroy() end
	stroke = Instance.new("UIStroke")
	stroke.Name = "FirstMinuteGlow"
	stroke.Color, stroke.Thickness, stroke.Transparency = GREEN, 7, 1
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = button
end
function FirstLift.Lift() if lift and FirstLift.On() then lift() end end

local function setGlow(on: boolean)
	if (player:GetAttribute("FirstMinuteGlow") == true) ~= on then player:SetAttribute("FirstMinuteGlow", if on then true else nil) end
	if stroke and stroke.Parent then stroke.Transparency = if on then 0 else 1 end
end
local seat, plated = nil, nil -- the machine you're on; the one that wears our plates
local function stop()
	if not session then return end
	session, lift = nil, nil
	ContextActionService:UnbindAction("FirstMinuteLift")
	for _, c in ipairs(watch or {}) do c:Disconnect() end
	watch = nil
	setGlow(false)
	if push then
		if push.tween then push.tween:Cancel() end
		push.camera.FieldOfView = push.fov
		push = nil
	end
end
-- starts and stops with the switch too, not only when you get on and off
local function sync()
	local current = seat and seat.current
	if not (current and FirstLift.Active(current)) then stop() return end
	if session == current then return end
	stop()
	local tryLift = seat.tryLift
	session, lift, plated = current, tryLift, current
	current.shown = current.shown or FirstLift.BarText(current.model, current.machine)
	-- Space, E and A lift. Above LiftFramingClient's "LiftLeave" (High), which would take Space off the bench
	ContextActionService:BindActionAtPriority("FirstMinuteLift", function(_, state)
		if not session or not FirstLift.On() then return Enum.ContextActionResult.Pass end
		if state == Enum.UserInputState.Begin then tryLift() end
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value + 200, Enum.KeyCode.Space, Enum.KeyCode.E, Enum.KeyCode.ButtonA)
	watch = {
		RunService.Heartbeat:Connect(function()
			setGlow(session ~= nil and FirstLift.On() and not FirstLift.Paused() and FirstLift.Glowing(session, os.clock()))
		end),
		current.model:GetAttributeChangedSignal("Loadout"):Connect(function() if FirstLift.On() then keepPlates(false) end end),
	}
	keepPlates(false) -- (back after a rejoin at rep 5: the plates are already on)
end
if player then player:GetAttributeChangedSignal("FirstMinute"):Connect(sync) end
function FirstLift.Enter(current, tryLift)
	FirstLift.Leave()
	seat = { current = current, tryLift = tryLift }
	sync()
end
function FirstLift.Leave()
	seat = nil
	stop()
	local s = plated
	plated = nil
	if s and s.text and s.model:GetAttribute("Loadout") == s.text then s.model:SetAttribute("Loadout", if s.own then nil else s.base) end
end
return FirstLift
]====]
return shared.FMsum(shared.FM.src.FirstLift)

end)()))
table.insert(r, 's_FirstMinute' .. ' ' .. tostring((function()
shared.FM.src.FirstMinute = [====[
-- FirstMinute (after Christmas, money-system): the new first minute. Server and client read the same rules here.
--  * WHO: FirstMinute_Share (LiveConfig, Creator Hub > Configs) = 0, 50 or 100: the share of NEW players with the new start.
--    PlayerData calls Assign at join, before anything else sees the save. While it is 50 a player keeps their group for
--    good (saved: onboarding.start = "new" / "old"). 0 = everybody who hasn't grown gets the old start at their next join,
--    100 = the new one. A save that ever grew, or lifted before it got the new start, never changes.
--  * GROWTH SPURT 1 = Reps reps on any machine: stats.totalReps, which only the server raises (one per accepted rep), so
--    the weight, boosts and genes don't matter and nothing can be skipped. Growth Spurts 2 to 25 don't come through here.
--  * COINS: a brand-new player's coins come in one piece at Ned's win (NedCoins). It is the same money as before, moved:
--    Ned 250 + the bar's 25/50/75/90% 400 + the fill-the-bar gift 100 + 250 of the finish bonus (750 -> 500).
--    Real coins earned before that (a set, a milestone) are added at once and seen at Ned's win too, so the counter shows more
--    than 1,000. Until then TopBarClient keeps the coin counter away (HideCoins).
local FirstMinute = {}

FirstMinute.ShareKey = "FirstMinute_Share"
FirstMinute.Reps = 10
FirstMinute.NedReps = 8 -- (= FirstRace.Goal)
FirstMinute.NedCoins = 1000
FirstMinute.FinishCoins = 500
FirstMinute.Rolls = 3 -- (the free trainer rolls of 25 / 50 / 75%, paid at the end of the tutorial instead)

local function reps(data): number
	return type(data.stats) == "table" and tonumber(data.stats.totalReps) or 0
end

-- a save that never grew (no spurt, alter or Hall of Fame star, now or before)
function FirstMinute.NeverGrew(data): boolean
	if type(data) ~= "table" or type(data.onboarding) ~= "table" then return false end
	local fame, alter = data.fame, data.alter
	return (tonumber(data.growthSpurts) or 0) == 0 and not data.onboarding.grown
		and not (type(fame) == "table" and (tonumber(fame.stars) or 0) > 0)
		and not (type(alter) == "table" and (tonumber(alter.highest) or 0) > 0)
end

-- (first growth, 26 Dec) at join: a save without one rep, while the first growth's switch is on, keeps the stock body until Growth Spurt 1
-- (Muscles.GrowthLook). It wears that body already, so the mark never makes anybody smaller, whenever and on whatever server they began.
function FirstMinute.MarkBody(data)
	if require(script.Parent.GrowthSpurts).FirstGrowthSince and require(script.Parent.GrowthSpurts).FirstGrowthSince()
		and FirstMinute.NeverGrew(data) and reps(data) == 0 then data.onboarding.size0 = true end
end

-- 0..99, fixed for a player
function FirstMinute.Bucket(userId: number): number
	return (math.floor(userId) * 7919 + 37) % 100
end

-- the group at join. share = nil: the live number hasn't arrived (nothing is decided or saved). Returns the name for the
-- analytics: "new", "old", "off" (joined while the share was 0), "mixed" (began before or outside the split, or moved by the switch: leave them out of the comparison), "unknown", or nil (grew before)
function FirstMinute.Assign(data, userId: number, share: number?): string?
	if not FirstMinute.NeverGrew(data) then return if type(data) == "table" and type(data.onboarding) == "table" then FirstMinute.Label(data) else nil end
	local o = data.onboarding
	if not share then
		if o.start then return FirstMinute.Label(data) end
		o.startMixed = true -- (began outside the split: a later visit must not count for a group)
		return "unknown"
	end
	local brandNew = reps(data) == 0 and (tonumber(o.tutorialStep) or 100) <= 1
	if not o.start and not brandNew then o.startMixed = true end -- (a save from before this update)
	local want
	if not brandNew and o.start ~= "new" then want = "old" -- (26 Dec: a save that already lifted never gets the new start, whatever the share)
	elseif share <= 0 then want = "old"
	elseif share >= 100 then want = "new"
	elseif o.startKept then want = o.start
	else
		if o.start then o.startMixed = true end -- (began before the split was on)
		want = if FirstMinute.Bucket(userId) < share then "new" else "old"
		o.startKept = true
	end
	if o.start and o.start ~= want then o.startMixed = true end
	if not o.start and want == "new" and brandNew then o.startFresh = true end
	o.start = want
	return FirstMinute.Label(data)
end

function FirstMinute.Label(data): string?
	local o = data.onboarding
	return if o.startMixed then "mixed" elseif o.start == "old" and not o.startKept then "off" else o.start
end

-- in the new start and not grown yet: Growth Spurt 1 counts reps
function FirstMinute.Is(data): boolean
	return type(data) == "table" and type(data.onboarding) == "table" and data.onboarding.start == "new" and FirstMinute.NeverGrew(data)
end

-- a brand-new player of the new start (also after growing): coins at Ned, no 25 / 50 / 75% rewards on the first bar
function FirstMinute.Fresh(data): boolean
	local o = type(data) == "table" and data.onboarding
	return type(o) == "table" and o.start == "new" and o.startFresh == true
end

-- (server) the player attribute FirstReps = the reps that count, set at the join and after every accepted rep. It goes on after 10.
-- Only in the new start and up to Growth Spurt 1
function FirstMinute.ShowReps(player, data)
	local on = type(data) == "table" and type(data.onboarding) == "table" and data.onboarding.start == "new" and (tonumber(data.growthSpurts) or 0) <= 1
	player:SetAttribute("FirstReps", if on then reps(data) else nil)
end

-- (server) grown and Ned not beaten yet, in the new start: his race may begin
function FirstMinute.NedNext(data): boolean
	return type(data) == "table" and type(data.onboarding) == "table" and data.onboarding.start == "new"
		and (tonumber(data.growthSpurts) or 0) >= 1 and (tonumber(data.stats and data.stats.beatNed) or 0) < 1
end

-- the coin counter waits for Ned's win (never longer than Growth Spurt 2, the end of the tutorial, or onboarding's flag
-- firstOver: the first minute ended without him)
function FirstMinute.HideCoins(data): boolean
	return FirstMinute.Fresh(data) and not data.onboarding.firstOver and (tonumber(data.stats and data.stats.beatNed) or 0) < 1
		and (tonumber(data.growthSpurts) or 0) < 2 and (tonumber(data.onboarding.tutorialStep) or 100) < 100
end

function FirstMinute.Count(data): number
	return math.min(FirstMinute.Reps, reps(data))
end

-- the same table GrowthSpurts.Progress gives. `reps` / `needReps`: GrowthSpurts.Amounts reads them, so every bar shows
-- reps / 10. Every group stands at the same number, so nothing is "missing" and no muscle is named.
function FirstMinute.Progress(data, groups)
	local n, need = FirstMinute.Count(data), FirstMinute.Reps
	local out = { required = need, met = if n >= need then #groups else 0, total = #groups, groups = {}, maxed = false,
		overflowLevel = need, ready = n >= need, reps = n, needReps = need }
	for _, group in ipairs(groups) do out.groups[group.id] = n end
	return out
end

-- (client) what the finish bonus really pays, for the words on screen
function FirstMinute.FinishBonus(data, normal: number?): number?
	return if type(data) == "table" and (FirstMinute.Fresh(data) or data.onboarding.nedPaid) then FirstMinute.FinishCoins else normal
end

return FirstMinute
]====]
return shared.FMsum(shared.FM.src.FirstMinute)

end)()))
table.insert(r, 's_FirstMinuteClient' .. ' ' .. tostring((function()
shared.FM.src.FirstMinuteClient = [====[
-- THE FIRST MINUTE, CLIENT (onboarding, 26 Dec; offline). LocalScript, goes to StarterPlayerScripts.FirstMinuteClient.
-- Shows what the server's FirstStep says, with lifting's FirstLift / FirstRace, menus' First, auras' FirstMinuteFX.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
if player:GetAttribute("FirstMinute") ~= true then player:GetAttributeChangedSignal("FirstMinute"):Wait() end -- (all others: nothing is loaded)
local Shared = ReplicatedStorage:WaitForChild("Shared")
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("FirstMinute")
local First = require(Shared.UI.IconMenus.First)
local FirstLift = require(Shared.FirstLift)
local FirstRace = require(Shared.FirstRace)
local FX = require(Shared.VFX.FirstMinuteFX)
local GrowthFX = require(Shared.VFX.GrowthFX)
local ClientData = require(Shared.ClientData)
local Bars = require(Shared.Config.Bars)
local Config = require(Shared.Config.FirstMinute)
local Machines = require(Shared.Config.Machines)
local UIBus = require(Shared.UI.UIBus)

local win = nil -- what money's server says at the win in the race: { coins = really paid, total }. Nil when Ned was beaten with F: the old card shows then
local turn = 0 -- goes up with every step: a scene that is still waiting sees that it is over
local function step(): string? return player:GetAttribute("FirstStep") end
local function say(event: string, id: string?) remote:FireServer(event, id) end
local function pause(on: boolean) player:SetAttribute("FirstMinutePause", if on then true else nil) end
local function onMachine(): boolean return player:GetAttribute("OnMachine") == true end
local function reps(): number return tonumber(player:GetAttribute("FirstReps")) or 0 end
local function myBench(): Model?
	for _, m in ipairs(CollectionService:GetTagged("Machine")) do
		if m:GetAttribute("UserId") == player.UserId and m:GetAttribute("MachineId") == "FlatBench" then return m end
	end
	return nil
end
local function canLift(): boolean -- (on a treadmill the big LIFT would do nothing)
	if not onMachine() then return false end
	for _, m in ipairs(CollectionService:GetTagged("Machine")) do
		if m:GetAttribute("UserId") == player.UserId then
			local def = Machines.ById[m:GetAttribute("MachineId")]
			return def ~= nil and def.trains ~= "Stamina"
		end
	end
	return false
end
-- the server counts a rep when it begins; its scene waits until the bar is really up
local function landed()
	if not onMachine() then return end
	local up, t0 = false, os.clock()
	local link = FirstLift.Landed.Event:Connect(function() up = true end)
	while not up and os.clock() - t0 < 0.8 do task.wait() end
	link:Disconnect()
end
local function sleep(seconds: number, mine: number): boolean task.wait(seconds) return turn == mine end

-- Ned beside his bench: points at you and laughs. A copy only you see (the race makes its own afterwards)
local function nedLaughs(bench: Model, mine: number)
	local npcs = workspace:FindFirstChild("NPCs")
	local real = npcs and npcs:FindFirstChild("NoodleNed")
	local at, character = FirstRace.Bench(bench), player.Character
	local head = character and character:FindFirstChild("Head")
	if not (real and at and head) then return end
	local was = real.Archivable
	real.Archivable = true
	local ned = real:Clone()
	real.Archivable = was
	local root, hip = ned:FindFirstChild("HumanoidRootPart"), ned:FindFirstChildOfClass("Humanoid")
	if not (root and hip) then ned:Destroy() return end
	for _, x in ipairs(ned:GetDescendants()) do
		if x:IsA("ProximityPrompt") or x:IsA("BaseScript") or x:IsA("BillboardGui") then x:Destroy()
		elseif x:IsA("BasePart") then x.Anchored, x.CanCollide = false, false end
	end
	root.Anchored = true
	local exit = (at:GetPivot() * CFrame.new(require(Shared.Config.Poses).BenchPress.exit)).Position + Vector3.new(0, hip.HipHeight + root.Size.Y / 2, 0)
	ned:PivotTo(CFrame.lookAt(exit, Vector3.new(head.Position.X, exit.Y, head.Position.Z)))
	ned.Name, ned.Parent = "FirstMinuteNedLaughs", workspace
	local t0 = os.clock()
	local function turnJoint(part: string, joint: string, cf: CFrame)
		local p = ned:FindFirstChild(part)
		local j = p and p:FindFirstChild(joint)
		if j then j.Transform = cf end
	end
	local link = RunService.Stepped:Connect(function()
		local t = os.clock() - t0
		local up, shake = math.min(t / 0.25, 1), math.sin(t * 22)
		turnJoint("RightUpperArm", "RightShoulder", CFrame.Angles(math.rad(90 * up), 0, 0)) -- the arm points straight at you
		turnJoint("LeftUpperArm", "LeftShoulder", CFrame.Angles(math.rad(35 * up), 0, math.rad(-25 * up))) -- a hand at his belly
		turnJoint("UpperTorso", "Waist", CFrame.Angles(math.rad(-6 + 4 * shake), 0, 0))
		turnJoint("Head", "Neck", CFrame.Angles(math.rad(8 + 5 * shake), 0, 0))
	end)
	task.wait(0.3)
	FirstLift.Say("Laugh")
	local ends = os.clock() + 1.9
	while turn == mine and os.clock() < ends do task.wait() end
	link:Disconnect()
	ned:Destroy()
end

local function liftButton() -- LIFT is there while a child can lift
	local s = step()
	if (s == "Bench" or s == "Race" or (s == "Ned" and not myBench())) and canLift() then First.Lift() elseif s ~= "Ready" then First.LiftAway() end
end

local play = {}
function play.Bench()
	pause(false)
	First.Fill(math.min(reps() / Config.Reps, 1))
	liftButton()
end
function play.Ready(mine)
	pause(true)
	landed()
	if turn ~= mine then return end
	First.Fill(1)
	First.Grow(function() say("grow") end)
end
function play.Grow(mine)
	pause(true)
	First.LiftAway()
	First.Count(nil)
	First.Fill(nil)
	local t0 = os.clock()
	while onMachine() and os.clock() - t0 < 2 do task.wait() end
	if not sleep(0.25, mine) then return end
	GrowthFX.Play({ first = true, onGrow = function() ReplicatedStorage.Remotes.PlayerAction:FireServer("GrowthSpurt") end })
	GrowthFX.WaitDone()
	if turn == mine then say("grown") end
end
function play.Ned(mine)
	pause(true)
	First.LiftAway()
	First.Fill(nil)
	First.Count(nil)
	local bench = myBench()
	while turn == mine and not (bench and onMachine()) do -- walked off: the tutorial's arrow leads to the real Ned, or they lie down again
		pause(false) -- (free meanwhile: other machines work, and the old arrow only shows without the pause)
		liftButton()
		task.wait(0.2)
		bench = myBench()
	end
	pause(true)
	First.LiftAway()
	if turn ~= mine or not sleep(0.4, mine) then return end
	nedLaughs(bench :: Model, mine)
	if turn == mine then say("shown") end
end
function play.Race()
	local bench = myBench()
	if not bench or not FirstRace.Start(bench) then
		pause(false)
		if bench then say("noBench") end -- (not on a bench: the server sees that by itself)
		return
	end
	First.Hold(0.4)
	pause(false)
	liftButton()
end
function play.Walk()
	pause(false)
	First.LiftAway()
	First.Count(nil)
end
function play.Coins(mine)
	pause(true)
	First.LiftAway()
	landed()
	if turn ~= mine then return end
	if player:GetAttribute("OnMachine") == true then First.Shout("YOU WIN!", 1.8) end -- (with F the old win card says it)
	local npcs = workspace:FindFirstChild("NPCs")
	local ned = workspace:FindFirstChild("FirstRaceNed") or (npcs and npcs:FindFirstChild("NoodleNed"))
	task.wait(0.2) -- (the counter comes up at 0 first; the win's message is here by now too)
	if turn ~= mine then return end
	local shown = win ~= nil and FX.NedLoses(player.Character, ned, { coins = win.coins, counter = UIBus.CoinPill, onCoin = UIBus.CoinCount, done = function() if turn == mine then say("counted") end end })
	if not shown and sleep(1.8, mine) then say("counted") end
end
function play.Shop(mine)
	local bar = Bars.List[1]
	pause(onMachine()) -- still tapping from the race: for a moment a tap beside the card is no rep. After it, two reps close the card
	First.Card({ name = "Power Bar", art = "barbell", price = bar.price, buy = function(): boolean
		say("buy")
		local t0 = os.clock()
		while os.clock() - t0 < 4 do
			if Bars.Owned(ClientData.Get()) >= 1 then return true end
			task.wait(0.1)
		end
		return false
	end })
	if sleep(3, mine) then pause(false) end
end
function play.Done()
	pause(false)
	FirstRace.Stop()
	First.Card(nil)
	First.Clear()
	FX.Clear()
end

-- one broken scene must never hold the child: the taps come back, the server's limits go on, and GROW (no limit) is tried again
local show
function show()
	turn += 1
	local mine, name = turn, step() or "Done"
	if name ~= "Shop" then First.Card(nil) end
	task.spawn(function()
		local ok, err = pcall(play[name] or play.Done, mine)
		if not ok then
			warn("[FirstMinuteClient] " .. name .. ": " .. tostring(err))
			if turn == mine then pause(false) end
			if name == "Ready" and sleep(1, mine) then show() end
		end
	end)
end

FirstRace.Watch(First.Race)
ReplicatedStorage.Remotes:WaitForChild("BossBanner").OnClientEvent:Connect(function(kind, info) if kind == "NedRace" then win = info end end)
First.Met.Event:Connect(function(id) say("met", id) end)
player:GetAttributeChangedSignal("FirstMinuteGlow"):Connect(function() First.Good(player:GetAttribute("FirstMinuteGlow") == true) end)
player:GetAttributeChangedSignal("OnMachine"):Connect(liftButton)
player:GetAttributeChangedSignal("FirstReps"):Connect(function()
	if step() == "Bench" then First.Fill(math.min(reps() / Config.Reps, 1)) end
end)
FirstLift.Landed.Event:Connect(function(n, big)
	FX.Rep(player.Character, { n = n, good = big == true })
	if step() == "Bench" or (step() == "Ready" and n <= Config.Reps) then First.Count(n, big == true or n == 1) end
end)
player:GetAttributeChangedSignal("FirstStep"):Connect(show)
player:GetAttributeChangedSignal("FirstMinute"):Connect(function() if player:GetAttribute("FirstMinute") ~= true then show() end end)
task.spawn(FX.Warm)
UIBus.WaitForMenu()
task.wait(0.6) -- (the old tutorial's TutorialStart goes first: it moves a new player to the start spot, then comes the bench)
show()
say("ready")
]====]
return shared.FMsum(shared.FM.src.FirstMinuteClient)

end)()))
table.insert(r, 's_FirstMinuteCore' .. ' ' .. tostring((function()
shared.FM.src.FirstMinuteCore = [====[
--!strict
-- THE FIRST MINUTE, SERVER RULES (onboarding, 26 Dec; offline). Goes to ServerScriptService.Server.FirstMinuteCore.
-- One tick per player, 5 times a second. The server reads the save and decides; the client's messages only say "my scene is over".
-- Everything outside comes in through `d`, so test_server.luau runs the same code without Roblox:
--   d.save(p) -> Flow.Save or nil     d.bench(p) -> on a flat bench?   d.machine(p) -> on any machine?
--   d.seat(p) -> on a bench now?      d.leave(p)    d.race(p, on) = money's FirstNed.Start / Stop    d.racing(p)    d.buy(p) = the POWER BAR for coins
--   d.show(p, step)  the attributes   d.over(p) = saved: never again
local Flow = require(game:GetService("ReplicatedStorage").Shared.FirstMinuteFlow)
local Core = {}
Core.SeatFor = 5 -- seconds it tries to find a bench, then the child walks

local function enter(p, s, step: string, now: number, d)
	if step == "Ned" and s.step ~= "Race" then s.want, s.wantAt = true, nil end -- (on the bench for Ned; not when they just got off in the race)
	s.step, s.since, s.seen = step, now, false
	local save = d.save(p)
	s.from = if save then save.reps else 0
	if step == "Grow" or step == "Walk" then d.leave(p) end
	if step == "Race" then d.race(p, true) elseif step == "Walk" then d.race(p, false) end -- (before the client sees the step)
	if step == "Done" then
		if save and save.spurts >= 1 then d.over(p) end
	end
	d.show(p, step)
end

function Core.Join(p, now: number, d)
	local save = d.save(p)
	local step = if save then Flow.Start(save) else "Done"
	if step == "Done" then
		if save and save.fresh and save.spurts >= 1 and not save.over then d.over(p) end -- (else the coin counter stays away)
		return nil
	end
	local s = { t0 = now, reps0 = (save :: any).reps, tryAt = 0, step = "", since = now, from = 0, seen = false, ready = false, want = step == "Bench", wantAt = nil }
	enter(p, s, step, now, d)
	return s
end

local function go(p, s, event: string, now: number, d)
	local save = d.save(p)
	if not save then return end
	local to = Flow.Next(s.step, event, save)
	if to == s.step then return end
	enter(p, s, to, now, d)
end

-- what a client may say, and in which step. Growing, winning, the reps and buying are never taken from here
local MAY = { grow = "Ready", grown = "Grow", shown = "Ned", noBench = "Race", counted = "Coins", buy = "Shop" }
function Core.Say(p, s, event: any, now: number, d)
	if event == "ready" then s.ready = true return end
	if type(event) ~= "string" or MAY[event] ~= s.step then return end
	if event == "grown" then s.seen = true return end -- (waits for the real growth, see Tick)
	if event == "buy" then d.buy(p) return end
	if event == "shown" and not d.bench(p) then return end
	go(p, s, event, now, d)
end

function Core.Respawned(s) s.want, s.wantAt = true, nil end

function Core.Tick(p, s, now: number, d)
	local save = d.save(p)
	if not save or s.step == "Done" then return end
	-- over: grown twice, the bar bought elsewhere, too long, or a phone whose client script never came
	local done = save.reps - s.reps0
	if save.spurts > 1 or (save.bar and (s.step == "Ned" or s.step == "Race" or s.step == "Walk"))
		or done > Flow.MaxReps or now - s.t0 > Flow.MaxSeconds or (not s.ready and done >= 5) then
		enter(p, s, "Done", now, d)
		return
	end
	-- the seat: at the start, after the growth, after a respawn. Never again after the child got off by itself
	if s.want and s.ready and (s.step == "Bench" or s.step == "Ned") then
		s.wantAt = s.wantAt or now
		if d.machine(p) or now - s.wantAt > Core.SeatFor then s.want = false
		elseif now >= s.tryAt then s.tryAt = now + 1 s.want = not d.seat(p) end
	end
	local step = s.step
	if step == "Bench" then
		if save.spurts >= 1 then enter(p, s, Flow.Start(save), now, d) -- (grew some other way)
		elseif save.reps >= save.needReps then go(p, s, "full", now, d) end
	elseif step == "Ready" then
		if save.spurts >= 1 then enter(p, s, Flow.Start(save), now, d) end
	elseif step == "Grow" then
		if s.seen and save.spurts >= 1 then go(p, s, "grown", now, d) end
	elseif step == "Ned" then
		if save.ned then go(p, s, "won", now, d) return end
		if not d.bench(p) then s.since = now end
	elseif step == "Race" then
		if save.ned then go(p, s, "won", now, d) return end
		if not d.bench(p) or not d.racing(p) then go(p, s, "left", now, d) end -- (got off, also when they are on again already: money's race is over)
	elseif step == "Walk" then
		if save.ned then go(p, s, "won", now, d) end
	elseif step == "Shop" then
		if save.bar then go(p, s, "bought", now, d) return end
		if save.reps > s.from + 1 then go(p, s, "lifted", now, d) return end
	end
	local limit = Flow.Limit[s.step]
	if s.step == step and limit and now - s.since > limit then go(p, s, "timeout", now, d) end
end

return Core
]====]
return shared.FMsum(shared.FM.src.FirstMinuteCore)

end)()))
table.insert(r, 's_FirstMinuteFX' .. ' ' .. tostring((function()
shared.FM.src.FirstMinuteFX = [====[
-- FirstMinuteFX (ReplicatedStorage.Shared.VFX.FirstMinuteFX), 26 Dec 2026. Client only: how the new first minute LOOKS
-- (plan: Progress/2026-12-25 New first minute (design).md; owner: "Yes, build it"). One call per moment:
--   FX.Rep(character, { n = 1..10, coins = 12?, good = true?, left = Vector3?, right = Vector3? })   at the TOP of the lift
--   GrowthFX.Play({ first = true, onGrow = ... })            the first growth (growth_edits.luau calls FX.Before / :Reveal)
--   FX.NedLoses(character, ned, { coins = 40?, counter = GuiObject?, onCoin = f(i, of)?, done = f()? })
--   FX.Clear()                                               the player walked off for good, or the first minute is over
-- Switch: every call does nothing (returns false / nil) unless the LocalPlayer has the attribute FirstMinute = true.
-- Honest coins: they are only drawn when `coins` is a number above 0, the amount the server really paid.
-- Rules: nothing over the face (coins and sparks start at the bar's ends and go outward), no white screen, no camera shake
-- here, Reduced Motion: no spinning, no sliding, no camera move; half the pieces on a weak phone. Pictures: VFX Pack TU, by id.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local player = Players.LocalPlayer

local FX = {}
FX.Count = {} -- [moment] = times played (the checks read it)
local C = Color3.fromRGB
local GOLD, PALE, STEEL, DUST = C(255, 200, 70), C(255, 240, 200), C(196, 204, 216), C(150, 152, 160)
local TEX = { coin = 79545767470771, puff = 16867344972, streak = 11200374925, chip = 98755040853572, glint = 12386386944,
	glow = 13580351149, ring = 9973574373, star = 13030806457 }
FX.TEX = TEX
local function id(n: number): string return "rbxassetid://" .. string.format("%d", n) end
function FX.Images(): { string }
	local list = {}
	for _, n in pairs(TEX) do table.insert(list, id(n)) end
	return list
end
-- load the pictures ahead (while PLAY waits for the bench); yields
function FX.Warm()
	local list = {}
	for _, picture in ipairs(FX.Images()) do
		local d = Instance.new("Decal")
		d.Texture = picture
		table.insert(list, d)
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
end
function FX.On(): boolean return player ~= nil and player:GetAttribute("FirstMinute") == true end

local function calm(): boolean
	local ok, Theme = pcall(require, Shared.UI.Theme)
	return ok and Theme.ReducedMotion ~= nil and Theme.ReducedMotion() == true
end
local function low(): boolean
	local ok, LowEnd = pcall(require, Shared.LowEnd)
	if ok and LowEnd.IsLowEnd() then return true end
	local okQ, q = pcall(function() return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value end)
	return okQ and q > 0 and q <= 3
end

-- the layers. n = pieces per place at full strength, grid = flipbook, speed / size in studs, life in seconds (all < 1 s for reps)
FX.Layers = {
	-- both ends of the bar; Right = outward along the bar
	Rep = {
		{ tex = "puff", n = 5, grid = 4, life = { 0.4, 0.7 }, speed = { 3, 7 }, drag = 5, up = 2, spread = 40, spinAt = 180,
			size = { { 0, 0.5 }, { 0.4, 1.3 }, { 1, 1.7 } }, fade = { { 0, 0.35 }, { 0.4, 0.55 }, { 1, 1 } }, colors = { STEEL, DUST }, le = 0.1, br = 1.2 },
		{ tex = "streak", n = 9, life = { 0.18, 0.4 }, speed = { 10, 20 }, drag = 4, up = -30, spread = 38, along = true, calm = true,
			size = { { 0, 0.95 }, { 1, 0.05 } }, fade = { { 0, 0 }, { 0.6, 0.1 }, { 1, 1 } }, colors = { PALE, GOLD }, le = 1, br = 3 },
		{ tex = "chip", n = 3, grid = 8, life = { 0.4, 0.65 }, speed = { 7, 12 }, up = -45, spread = 45, spin = 300,
			size = { { 0, 0.32 }, { 0.8, 0.3 }, { 1, 0 } }, colors = { STEEL }, le = 0.2, br = 1.8 },
		{ tex = "glint", n = 1, life = { 0.22, 0.26 }, speed = { 0, 0 }, calm = true, whole = true,
			size = { { 0, 0.4 }, { 0.35, 2.4 }, { 1, 0 } }, fade = { { 0, 0.2 }, { 0.35, 0.05 }, { 1, 1 } }, colors = { PALE }, le = 1, br = 2 },
	},
	-- from the feet of the new body, along the floor and up its sides
	Grow = {
		{ tex = "puff", n = 16, grid = 4, life = { 0.7, 1.2 }, speed = { 11, 17 }, drag = 3, up = 1.5, flat = true, spinAt = 180, calm = true,
			size = { { 0, 0.8 }, { 0.4, 2.2 }, { 1, 3.2 } }, fade = { { 0, 0.4 }, { 0.4, 0.6 }, { 1, 1 } }, colors = { STEEL, DUST }, le = 0.1, br = 1.2 },
		{ tex = "streak", n = 18, life = { 0.35, 0.7 }, speed = { 16, 30 }, drag = 3, up = -6, flat = true, tilt = true, along = true,
			size = { { 0, 1.8 }, { 1, 0.05 } }, fade = { { 0, 0.1 }, { 0.5, 0.1 }, { 1, 1 } }, colors = { PALE, GOLD }, le = 1, br = 3 },
		{ tex = "chip", n = 8, grid = 8, life = { 0.6, 1 }, speed = { 12, 20 }, up = -34, flat = true, tilt = true, spin = 300,
			size = { { 0, 0.4 }, { 0.8, 0.36 }, { 1, 0 } }, colors = { STEEL, GOLD }, le = 0.3, br = 2 },
	},
	-- the second beat, close up: gold dust drifts up BEHIND the new body while the two are compared
	Rise = {
		{ tex = "glow", n = 14, life = { 1.2, 2 }, speed = { 1.2, 2.6 }, rise = true, box = true, calm = true,
			size = { { 0, 0 }, { 0.2, 0.2 }, { 1, 0 } }, fade = { { 0, 0.1 }, { 0.7, 0.2 }, { 1, 1 } }, colors = { PALE, GOLD }, le = 1, br = 2.5 },
	},
	Slump = {
		{ tex = "puff", n = 6, grid = 4, life = { 0.4, 0.7 }, speed = { 3, 6 }, drag = 4, up = 1, flat = true, spinAt = 180, calm = true,
			size = { { 0, 0.4 }, { 0.4, 1.1 }, { 1, 1.5 } }, fade = { { 0, 0.35 }, { 0.4, 0.55 }, { 1, 1 } }, colors = { STEEL, DUST }, le = 0.1, br = 1.2 },
	},
}
-- how strong rep n is: the first one is the big one, 2 to 10 start small and build up to nearly as big
function FX.Strength(n: number, good: boolean?): number
	local s = if n <= 1 then 1 else 0.3 + 0.055 * (math.min(n, 10) - 2)
	return math.min(1, s * (if good and n > 1 then 1.2 else 1))
end

local function keys(list, k: number)
	local out = {}
	for _, p in ipairs(list) do table.insert(out, NumberSequenceKeypoint.new(p[1], p[2] * k)) end
	return NumberSequence.new(out)
end
local OPEN = { { 0, 0 }, { 0.8, 0 }, { 1, 1 } }
local function emitter(L, parent: Instance, k: number): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Enabled, e.Rate = false, 0
	e.Texture = id(TEX[L.tex])
	e.LightInfluence, e.LightEmission, e.Brightness = 0, L.le or 0, L.br or 1
	e.Color = if L.colors[2] then ColorSequence.new(L.colors[1], L.colors[2]) else ColorSequence.new(L.colors[1])
	e.Size, e.Transparency = keys(L.size, k), keys(L.fade or OPEN, 1)
	e.Lifetime = NumberRange.new(L.life[1], L.life[2])
	e.Speed = NumberRange.new(L.speed[1] * k, L.speed[2] * k)
	e.Drag, e.Acceleration = L.drag or 0, Vector3.new(0, (L.up or 0) * k, 0)
	-- flat = all round along the floor; tilt = also up a little. Else a cone outward (Right)
	if L.box then e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume end
	e.EmissionDirection = if L.rise then Enum.NormalId.Top elseif L.flat then Enum.NormalId.Front else Enum.NormalId.Right
	e.SpreadAngle = if L.flat then Vector2.new(if L.tilt then 35 else 4, 180) else Vector2.new(L.spread or 0, L.spread or 0)
	if L.spinAt then e.Rotation = NumberRange.new(-L.spinAt, L.spinAt) end
	if L.spin then e.Rotation, e.RotSpeed = NumberRange.new(-180, 180), NumberRange.new(-L.spin, L.spin) end
	if L.along then e.Orientation, e.Rotation = Enum.ParticleOrientation.VelocityParallel, NumberRange.new(90) end
	if L.grid then
		e.FlipbookLayout = if L.grid == 8 then Enum.ParticleFlipbookLayout.Grid8x8 else Enum.ParticleFlipbookLayout.Grid4x4
		e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	end
	e.Parent = parent
	return e
end
local function ghostPart(name: string, cf: CFrame, size: Vector3?): Part
	local p = Instance.new("Part")
	p.Name, p.Transparency, p.Anchored = name, 1, true
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	p.Size, p.CFrame = size or Vector3.new(0.2, 0.2, 0.2), cf
	p.Parent = workspace
	return p
end
local function tween(i: Instance, t: number, props, style: Enum.EasingStyle?, dir: Enum.EasingDirection?)
	local tw = TweenService:Create(i, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
-- a picture that stands in the world (coin, star, glow). Its size is in studs, so it shrinks with distance
local function board(tex: string, studs: number, color: Color3, parent: Instance): (BillboardGui, ImageLabel)
	local b = Instance.new("BillboardGui")
	b.Name, b.Size, b.LightInfluence, b.MaxDistance = "FirstMinute_" .. tex, UDim2.fromScale(studs, studs), 0, 120
	b.ClipsDescendants = true
	local i = Instance.new("ImageLabel")
	i.BackgroundTransparency, i.Size, i.Image, i.ImageColor3 = 1, UDim2.fromScale(1, 1), id(TEX[tex]), color
	i.Parent = b
	b.Parent = parent
	return b, i
end

-- COINS. Each is one small picture that this script moves: hop off the bar, one bounce, lie on the floor until they are
-- collected. One loop for all of them, only while something moves.
local FACE = 0 -- the frame that shows the coin's face (it lies still on that one)
local coins, holder, loop = {}, nil, nil
local pending: (() -> ())? = nil -- `done` of a payout still in the air: it always comes, also when the coins are cleared
local function showFrame(i: ImageLabel, f: number)
	i.Position = UDim2.fromScale(-(f % 8), -(f // 8)) -- (the 8x8 sheet slides behind a window of one coin: right at any picture size)
end
local screen: ScreenGui? = nil
local function flight(): ScreenGui
	if screen and screen.Parent then return screen end
	local s = Instance.new("ScreenGui")
	s.Name, s.DisplayOrder, s.IgnoreGuiInset, s.ResetOnSpawn = "FirstMinuteCoins", 84, true, false
	s.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	s.Parent = player:WaitForChild("PlayerGui")
	screen = s
	return s
end
local function drop(c)
	if c.at then c.at:Destroy() end
	if c.gui then c.gui:Destroy() end
	c.gone = true
end
local function step(dt: number)
	dt = math.min(dt, 0.05)
	local moving = false
	for k = #coins, 1, -1 do
		local c = coins[k]
		if c.gone then
			table.remove(coins, k)
		elseif c.wait and c.wait > 0 then
			c.wait -= dt
			moving = true
			if c.wait <= 0 and c.board then c.board.Enabled = true end
		elseif c.mode == "hop" then
			moving = true
			c.v += Vector3.new(0, -46 * dt, 0)
			local p = c.at.Position + c.v * dt
			if p.Y <= c.floor and c.v.Y < 0 then
				p = Vector3.new(p.X, c.floor, p.Z)
				if c.bounced then
					c.mode = "lie"
					showFrame(c.img, FACE)
				else
					c.bounced = true
					c.v = Vector3.new(c.v.X * 0.45, -c.v.Y * 0.35, c.v.Z * 0.45)
				end
			end
			c.at.Position = p
		elseif c.mode == "toYou" then -- from Ned to your belt, a low arc
			moving = true
			c.t += dt / c.time
			local t = math.min(c.t, 1)
			local to = if c.goal.Parent then c.goal.Position - Vector3.new(0, 0.6, 0) else c.from
			c.at.Position = c.from:Lerp(to, t) + Vector3.new(0, math.sin(t * math.pi) * 1.1, 0)
			if t >= 1 then c.arrived(c) end
		elseif c.mode == "toCounter" then
			moving = true
			c.t += dt / c.time
			local t = math.min(c.t, 1)
			local e = t * t * (3 - 2 * t)
			local counter = c.goal
			local to = if counter.Parent then counter.AbsolutePosition + counter.AbsoluteSize / 2 + c.inset else c.from
			local p = c.from:Lerp(to, e) + c.side * math.sin(e * math.pi)
			c.gui.Position = UDim2.fromOffset(p.X, p.Y)
			local px = c.px + (c.endPx - c.px) * e
			c.gui.Size = UDim2.fromOffset(px, px)
			if t >= 1 then
				drop(c)
				c.arrived(c)
			end
		end
		if not c.gone and c.mode ~= "lie" and c.spin then
			c.frame = (c.frame + dt * 40) % 64
			showFrame(c.img, math.floor(c.frame))
		end
	end
	if not moving and loop then
		loop:Disconnect()
		loop = nil
	end
end
local function run()
	if not loop then loop = RunService.RenderStepped:Connect(step) end
end
local function coin(at: Vector3, studs: number)
	if not holder or not holder.Parent then holder = ghostPart("FirstMinuteCoins", CFrame.new()) end
	local a = Instance.new("Attachment")
	a.Position = at -- (the holder stands at 0, 0, 0)
	a.Parent = holder
	local b, img = board("coin", studs, Color3.new(1, 1, 1), a)
	b.Adornee = a
	img.Size = UDim2.fromScale(8, 8)
	showFrame(img, FACE)
	local c = { at = a, board = b, img = img, frame = math.random(0, 63), spin = not calm(), studs = studs }
	table.insert(coins, c)
	run()
	return c
end
local function floorUnder(p: Vector3, character: Model): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local hit = workspace:Raycast(p, Vector3.new(0, -30, 0), params)
	return (if hit then hit.Position.Y else p.Y - 3) + 0.3
end
-- a coin leaves the world and flies over the screen into the counter
local function toCounter(c, counter: GuiObject, wait: number, arrived)
	local camera = workspace.CurrentCamera
	local p, seen = camera:WorldToViewportPoint(c.at.Position)
	local view = camera.ViewportSize
	local px = math.clamp(c.studs * view.Y / (2 * math.tan(math.rad(camera.FieldOfView / 2)) * math.max(p.Z, 1)), 14, 60)
	if not seen then p = Vector3.new(math.clamp(p.X, 0, view.X), view.Y, 1) end -- (behind the camera: it comes in from below)
	c.at:Destroy()
	c.at, c.board = nil, nil
	local f = Instance.new("Frame")
	f.BackgroundTransparency, f.ClipsDescendants, f.AnchorPoint = 1, true, Vector2.new(0.5, 0.5)
	f.Size, f.Position = UDim2.fromOffset(px, px), UDim2.fromOffset(p.X, p.Y)
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency, img.Size, img.Image = 1, UDim2.fromScale(8, 8), id(TEX.coin)
	img.Parent = f
	f.Parent = flight()
	showFrame(img, FACE)
	local layer = counter:FindFirstAncestorWhichIsA("LayerCollector")
	local topBar = if layer and layer:IsA("ScreenGui") and not layer.IgnoreGuiInset then game:GetService("GuiService"):GetGuiInset() else Vector2.zero
	c.gui, c.img, c.mode, c.goal, c.wait, c.t, c.time = f, img, "toCounter", counter, wait, 0, 0.5
	c.from, c.px, c.endPx, c.inset, c.arrived = Vector2.new(p.X, p.Y), px, math.min(px, 26), topBar, arrived
	c.side = if calm() then Vector2.zero else Vector2.new((math.random() - 0.5) * view.X * 0.14, view.Y * 0.05)
end

-- 1. A REP -----------------------------------------------------------------------------------------------------------------
local PILE = 24 -- coins on the floor at most (half on a weak phone)
local rig = nil -- the two ends of the bar, kept for all ten reps
local function repRig(character: Model, k: number)
	if rig and rig.character == character and rig.ends[1].Parent then return rig end
	if rig then for _, p in ipairs(rig.parts) do p:Destroy() end end
	rig = { character = character, ends = {}, layers = { {}, {} }, arms = {}, parts = {} }
	for side = 1, 2 do
		local p = ghostPart("FirstMinuteBar", CFrame.new())
		rig.ends[side] = p
		table.insert(rig.parts, p)
		for i, L in ipairs(FX.Layers.Rep) do rig.layers[side][i] = emitter(L, p, k) end
		-- the arm's short glow: a real light at the elbow, so it is the skin that lights up, no picture on top of the body
		local arm = character:FindFirstChild(if side == 1 then "LeftLowerArm" else "RightLowerArm")
		if arm and arm:IsA("BasePart") then
			local light = Instance.new("PointLight")
			light.Name, light.Color, light.Range, light.Brightness, light.Shadows = "FirstMinuteArm", GOLD, 3.2 * k, 0, false
			light.Parent = arm
			rig.arms[side] = light
			table.insert(rig.parts, light)
		end
	end
	return rig
end
function FX.Rep(character: Model?, opts): boolean
	if not FX.On() or not character then return false end
	opts = opts or {}
	local l, r = character:FindFirstChild("LeftHand"), character:FindFirstChild("RightHand")
	local head = character:FindFirstChild("Head")
	if not (l and r and head) then return false end
	local n = math.max(1, tonumber(opts.n) or 1)
	local power, still, weak = FX.Strength(n, opts.good), calm(), low()
	local k = math.clamp(head.Size.Y / 1.2, 0.8, 1.4)
	-- the bar runs through both hands; without exact ends it reaches 1.5 studs past them
	local across = r.Position - l.Position
	across = if across.Magnitude > 0.5 then across.Unit else head.CFrame.RightVector
	local ends = { opts.left or l.Position - across * 1.5, opts.right or r.Position + across * 1.5 }
	local R = repRig(character, k)
	for side = 1, 2 do
		local out = if side == 1 then -across else across
		R.ends[side].CFrame = CFrame.fromMatrix(ends[side], out, if math.abs(out.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis)
		for i, L in ipairs(FX.Layers.Rep) do
			if still and not L.calm then continue end
			local e = R.layers[side][i]
			e.Size = keys(L.size, k * (0.6 + 0.4 * power))
			e:Emit(if L.whole then 1 else math.max(1, math.floor(L.n * power * (if weak then 0.5 else 1) + 0.5)))
		end
		local light = R.arms[side]
		if light then
			local up = tween(light, 0.1, { Brightness = 2.6 * power })
			up.Completed:Once(function(state)
				if state == Enum.PlaybackState.Completed then tween(light, 0.4, { Brightness = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In) end
			end)
		end
	end
	if type(opts.coins) == "number" and opts.coins > 0 then
		local want = math.min(opts.coins, if n <= 1 then 10 else 2 + math.floor(power * 4))
		local lying = 0
		for _, c in ipairs(coins) do if not c.gone then lying += 1 end end
		want = math.min(math.ceil(want * (if weak then 0.6 else 1)), (if weak then PILE / 2 else PILE) - lying)
		for i = 1, want do
			local side = 1 + i % 2
			local out = if side == 1 then -across else across
			local c = coin(ends[side] + out * 0.3, 0.75 * k)
			local fore = Vector3.yAxis:Cross(out)
			c.mode, c.floor = "hop", floorUnder(ends[side], character)
			c.v = out * (2.5 + math.random() * 4.5) + fore * ((math.random() - 0.5) * 9) + Vector3.new(0, 6 + math.random() * 8, 0)
			c.wait = (i // 2) * 0.025
		end
	end
	FX.Count.Rep = (FX.Count.Rep or 0) + 1
	return true
end

-- 2. THE FIRST GROWTH: called by GrowthFX only (hooks.first). `old` is a copy of the body from before, standing, joints on ---
local Old = {}
Old.__index = Old
function FX.Before(old: Model?)
	if not FX.On() or not old then
		if old then old:Destroy() end
		return nil
	end
	for _, d in ipairs(old:GetDescendants()) do if d:IsA("Light") then d:Destroy() end end
	local grey = old:FindFirstChild("GrowthGlow")
	if grey then grey:Destroy() end
	grey = Instance.new("Highlight")
	grey.Name, grey.DepthMode = "OldSelf", Enum.HighlightDepthMode.Occluded
	grey.FillColor, grey.FillTransparency = C(96, 98, 104), 0.35
	grey.OutlineColor, grey.OutlineTransparency = C(40, 41, 45), 0.4
	grey.Parent = old
	old.Name = "FirstMinuteOldSelf"
	-- (it waits deep under the floor and is moved up when needed: a body that is hidden and shown again can lose its shapes)
	local home = old:GetPivot()
	old:PivotTo(home + Vector3.new(0, -60, 0))
	return setmetatable({ old = old, home = home, things = { old } }, Old)
end
function Old:Destroy()
	if self.dead then return end
	self.dead = true
	for _, t in ipairs(self.things) do pcall(function() t:Destroy() end) end
end
-- s = { base = the feet (Vector3), height = studs, camera = Camera, font = Font? }. Returns how long it wants to be looked at
function Old:Reveal(s): number
	local still, weak = calm(), low()
	local k = s.height / 5
	local cam: Camera = s.camera
	local right = cam.CFrame.RightVector * Vector3.new(1, 0, 1)
	right = if right.Magnitude > 0.1 then right.Unit else Vector3.xAxis
	local toCam = cam.CFrame.Position - s.base
	toCam = (toCam * Vector3.new(1, 0, 1)).Unit
	local gap = s.height * 0.74
	local function keep(i) table.insert(self.things, i) return i end

	-- air and light going outward from the new body
	local feet = keep(ghostPart("FirstMinuteGrow", CFrame.new(s.base + Vector3.new(0, 0.5 * k, 0))))
	for _, L in ipairs(FX.Layers.Grow) do
		if still and not L.calm then continue end
		emitter(L, feet, k):Emit(math.max(1, math.floor(L.n * (if weak then 0.5 else 1) + 0.5)))
	end
	for i = 1, if weak or still then 1 else 2 do
		local ring = keep(ghostPart("FirstMinuteRing", CFrame.new(s.base + Vector3.new(0, 0.12 + i * 0.02, 0)), Vector3.new(2 * k, 0.05, 2 * k)))
		local d = Instance.new("Decal")
		d.Face, d.Texture, d.Color3, d.Transparency = Enum.NormalId.Top, id(TEX.ring), GOLD, 0
		d.Parent = ring
		task.delay((i - 1) * 0.16, function()
			if self.dead then return end
			tween(ring, 0.75, { Size = Vector3.new((13 + 4 * i) * k, 0.05, (13 + 4 * i) * k) }, Enum.EasingStyle.Quart)
			tween(d, 0.75, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end)
	end
	-- a calm gold light BEHIND the new body: comes up softly and stays, so the eye goes to the right one
	local back = keep(ghostPart("FirstMinuteBack", CFrame.new(s.base - toCam * 1.8 * k + Vector3.new(0, s.height * 0.55, 0))))
	local b, glow = board("glow", s.height * 1.7, GOLD, back)
	b.Adornee, glow.ImageTransparency = back, 1
	tween(glow, 0.25, { ImageTransparency = 0.45 })
	local lamp = Instance.new("PointLight")
	lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows = GOLD, s.height * 1.8, 0, false
	lamp.Parent = keep(ghostPart("FirstMinuteLamp", CFrame.new(s.base + (toCam * 0.7 + right * 0.5) * s.height + Vector3.new(0, s.height * 0.7, 0))))
	tween(lamp, 0.25, { Brightness = 1.8 })
	-- two glints over the shoulders, wide of the face, one after the other
	for i, side in ipairs(if still then {} else { -1, 1 }) do
		task.delay(1.1 + 0.3 * i, function()
			if self.dead then return end
			local at = keep(ghostPart("FirstMinuteGlint", CFrame.new(s.base + right * side * s.height * 0.36 + toCam * 0.6 * k + Vector3.new(0, s.height * 0.78, 0))))
			local gb, g = board("glint", 0.1, PALE, at)
			gb.Adornee = at
			tween(gb, 0.16, { Size = UDim2.fromScale(s.height * 0.34, s.height * 0.34) }, Enum.EasingStyle.Back)
			task.delay(0.2, function() if not self.dead then tween(g, 0.35, { ImageTransparency = 1 }) end end)
		end)
	end

	-- the old self steps out of the new body to the left, grey and still; the camera makes room for both
	local up = self.home.Position.Y - s.base.Y
	local face = CFrame.lookAt(Vector3.zero, toCam)
	local function place(x: number) self.old:PivotTo(CFrame.new(s.base + right * -x + Vector3.new(0, up, 0)) * face) end
	-- beat 1: wide, both whole bodies and the air on the floor. Beat 2 (0.75 s): close, from the belt up, where the muscle shows
	local wide = cam.CFrame + right * (-gap / 2)
	local lens = 2 * math.tan(math.rad(cam.FieldOfView / 2))
	local wideness = cam.ViewportSize.X / math.max(cam.ViewportSize.Y, 1)
	local far = math.max(s.height * 0.86 / lens, (gap + s.height * 0.68) / (lens * wideness)) + 0.8 * k -- (a tablet is narrow: further back)
	local middle = s.base + right * (-gap / 2) + Vector3.new(0, s.height * 0.68, 0)
	local close = CFrame.lookAt(middle + toCam * far, middle)
	if still then
		place(gap)
		cam.CFrame = close
	else
		local slide = keep(Instance.new("NumberValue"))
		place(0)
		slide.Changed:Connect(function(x) if not self.dead then place(x) end end)
		tween(slide, 0.45, { Value = gap }, Enum.EasingStyle.Quart)
		tween(cam, 0.45, { CFrame = wide }, Enum.EasingStyle.Quart)
		task.delay(0.75, function() if not self.dead then tween(cam, 0.5, { CFrame = close }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut) end end)
	end
	task.delay(if still then 0 else 0.6, function()
		if self.dead then return end
		local cloud = keep(ghostPart("FirstMinuteRise", CFrame.lookAt(s.base - toCam * 1.3 * k + Vector3.new(0, s.height * 0.5, 0), s.base + Vector3.new(0, s.height * 0.5, 0)), Vector3.new(s.height * 0.85, s.height * 0.6, 0.4)))
		for _, L in ipairs(FX.Layers.Rise) do emitter(L, cloud, k):Emit(if weak then L.n // 2 else L.n) end
	end)
	-- two signs at the belt, once the camera is close
	for i, sign in ipairs({ { "BEFORE", -gap, C(205, 208, 214), 0.55 }, { "NOW!", 0, C(255, 214, 80), 0.8 } }) do
		local at = keep(ghostPart("FirstMinuteSign", CFrame.new(s.base + right * sign[2] + toCam * 0.9 * k + Vector3.new(0, s.height * 0.36, 0))))
		local g = Instance.new("BillboardGui")
		g.Adornee, g.AlwaysOnTop, g.LightInfluence, g.Size = at, true, 0, UDim2.fromScale(2.6 * k, sign[4] * k)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency, t.Size, t.TextScaled, t.Text, t.TextColor3 = 1, UDim2.fromScale(1, 1), true, sign[1], sign[3]
		if s.font then t.FontFace = s.font end
		local line = Instance.new("UIStroke")
		line.Thickness, line.Color = 3, C(16, 16, 20)
		line.Parent = t
		local pop = Instance.new("UIScale")
		pop.Scale = if still then 1 else 0
		pop.Parent = t
		t.Parent = g
		g.Parent = at
		if not still then
			task.delay(0.95 + 0.2 * i, function() if not self.dead then tween(pop, 0.22, { Scale = 1 }, Enum.EasingStyle.Back) end end)
		end
	end
	FX.Count.Growth = (FX.Count.Growth or 0) + 1
	return if still then 2.6 else 3.4
end

-- 3. NED LOSES -------------------------------------------------------------------------------------------------------------
-- He slumps (lifting / onboarding move him): a small puff at his feet, three little stars turn over his head, coins hop out
-- of him to you, and they and the coins by the bench fly into the counter. `onCoin(i, of)` counts the number up.
function FX.NedLoses(character: Model?, ned: Model?, opts): boolean
	if not FX.On() or not character or not ned then return false end
	opts = opts or {}
	local root, head, body = character:FindFirstChild("HumanoidRootPart"), ned:FindFirstChild("Head"), ned:FindFirstChild("HumanoidRootPart")
	if not (root and head and body) then return false end
	local still, weak = calm(), low()
	local feet = ghostPart("FirstMinuteNed", CFrame.new(body.Position.X, floorUnder(body.Position, ned), body.Position.Z))
	for _, L in ipairs(FX.Layers.Slump) do emitter(L, feet, 1):Emit(if weak then 3 else L.n) end
	local stars = {}
	for i = 1, 3 do
		local a = Instance.new("Attachment")
		a.Parent = feet
		local b, img = board("star", 0.55, C(255, 214, 80), a)
		b.Adornee = a
		table.insert(stars, { a = a, img = img, turn = i / 3 * 2 * math.pi })
	end
	local t0, turn = os.clock(), nil
	turn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if t > 1.9 or not head.Parent then
			turn:Disconnect()
			feet:Destroy()
			return
		end
		for _, s in ipairs(stars) do
			local a = s.turn + (if still then 0 else t * 5)
			-- (a flat circle just over his hair, never in front of his face)
			s.a.WorldPosition = head.Position + Vector3.new(math.cos(a) * 0.95, head.Size.Y * 0.5 + 0.95, math.sin(a) * 0.95)
			s.img.ImageTransparency = math.clamp((t - 1.5) / 0.4, 0, 1)
		end
	end)

	local cleared = FX.Count.Clear
	local amount = if type(opts.coins) == "number" then opts.coins else 0
	local fromNed = if amount > 0 then math.min(amount, if weak then 7 else 12) else 0
	local lying = {}
	for _, c in ipairs(coins) do if not c.gone and (c.mode == "lie" or c.mode == "hop") then table.insert(lying, c) end end
	local total, got = fromNed + #lying, 0
	local counter: GuiObject? = opts.counter
	local function arrived()
		got += 1
		if opts.onCoin then task.spawn(opts.onCoin, got, total) end
		if got >= total and pending then
			local f = pending
			pending = nil
			task.spawn(f)
		end
	end
	if pending then task.spawn(pending) end
	pending = opts.done
	if total == 0 and pending then
		task.spawn(pending)
		pending = nil
	end
	local function send(c, wait)
		if counter and counter.Parent then toCounter(c, counter, wait, arrived) else drop(c) arrived() end
	end
	for i = 1, fromNed do
		local c = coin(body.Position + Vector3.new((math.random() - 0.5) * 1.4, 0.2, (math.random() - 0.5) * 1.4), 0.75)
		c.mode, c.from, c.goal, c.t, c.time, c.wait = "toYou", c.at.Position, root, 0, 0.42, 0.12 + i * 0.045
		c.board.Enabled = false -- (not seen until its turn: a row of waiting coins looks odd)
		c.arrived = function(x) send(x, 0) end
	end
	task.delay(0.5, function()
		if FX.Count.Clear ~= cleared then return end -- (cleared meanwhile)
		for i, c in ipairs(lying) do if c.gone then arrived() else send(c, i * 0.035) end end
		run()
	end)
	FX.Count.Ned = (FX.Count.Ned or 0) + 1
	return true
end

function FX.Clear()
	FX.Count.Clear = (FX.Count.Clear or 0) + 1
	for _, c in ipairs(coins) do if not c.gone then drop(c) end end
	table.clear(coins)
	if loop then loop:Disconnect() loop = nil end
	if holder then holder:Destroy() holder = nil end
	if screen then screen:Destroy() screen = nil end
	if rig then for _, p in ipairs(rig.parts) do p:Destroy() end rig = nil end
	if pending then
		local f = pending
		pending = nil
		task.spawn(f)
	end
end
if player then player.CharacterRemoving:Connect(FX.Clear) end -- (a new body gets a new set; the coins are paid by the server, not by these)

return FX
]====]
return shared.FMsum(shared.FM.src.FirstMinuteFX)

end)()))
table.insert(r, 's_FirstMinuteFlow' .. ' ' .. tostring((function()
shared.FM.src.FirstMinuteFlow = [====[
--!strict
-- THE FIRST MINUTE, ORDER OF THE STEPS (onboarding, 26 Dec; offline, not in the game). Goes to ReplicatedStorage.Shared.FirstMinuteFlow.
-- Only decides: where a player starts or comes back, and what comes next. No screen, no save, no Roblox call.
-- WHO gets it is money's: Config.FirstMinute.Assign / Fresh / Is (one split, one share: FirstMinute_Share).
local Flow = {}
Flow.Steps = { "Bench", "Ready", "Grow", "Ned", "Race", "Walk", "Coins", "Shop", "Done" }
-- a scene goes on by itself after this many seconds (Ned: only counted on the bench). Lifting has no limit. The shop card goes
-- after 30 s: nobody has to buy, the tutorial's own arrow to the shop stays
Flow.Limit = { Grow = 22, Ned = 6, Coins = 7, Shop = 30 } :: { [string]: number }

-- a first minute that isn't one any more ends (reps cost no stamina in it, gifts wait): this many reps or seconds in one visit
Flow.MaxReps, Flow.MaxSeconds = 60, 600

-- isNew = FirstMinute.Is(data): new start, not grown. fresh = FirstMinute.Fresh(data): brand-new player of the new start
export type Save = { isNew: boolean, fresh: boolean, spurts: number, reps: number, needReps: number, ned: boolean, bar: boolean, over: boolean? }

-- where a player starts, new or coming back
function Flow.Start(save: Save): string
	if save.over or (save.fresh and save.reps > Flow.MaxReps) then return "Done" end
	if save.spurts == 0 then
		if not save.isNew then return "Done" end
		return if save.reps >= save.needReps then "Ready" else "Bench"
	end
	-- an old save in the new start only gets the 10-rep bar and the growth. Ned pays them the old 250, so the shop would be too early
	if not save.fresh or save.spurts > 1 or save.bar then return "Done" end
	return if save.ned then "Shop" else "Ned"
end

-- what comes next. An event that doesn't belong to the step changes nothing (a late or double message)
local NEXT: { [string]: { [string]: string } } = {
	Bench = { full = "Ready" },
	Ready = { grow = "Grow" },
	Ned = { shown = "Race", timeout = "Race", won = "Coins" }, -- (won: walked to the real Ned instead)
	-- got off: Ned calls again. No free bench beside: the arrow leads to the real Ned (F, always a win). Never straight to
	-- the shop: without his 1,000 coins a new child has 0 and can't pay the POWER BAR
	Race = { won = "Coins", noBench = "Walk", left = "Ned" },
	Walk = { won = "Coins" },
	Coins = { counted = "Shop", timeout = "Shop" },
	Shop = { bought = "Done", timeout = "Done", lifted = "Done" }, -- (lifted: back on a machine without buying; SHOP stays on the screen)
}
function Flow.Next(step: string, event: string, save: Save): string
	if step == "Grow" and (event == "grown" or event == "timeout") then
		if save.spurts < 1 then return "Ready" end -- the growth never came: GROW is there again
		return if not save.fresh then "Done" elseif save.ned then "Shop" else "Ned" -- (ned: beaten with F before the growth)
	end
	local row = NEXT[step]
	return row and row[event] or step
end

return Flow
]====]
return shared.FMsum(shared.FM.src.FirstMinuteFlow)

end)()))
table.insert(r, 's_FirstMinuteServer' .. ' ' .. tostring((function()
shared.FM.src.FirstMinuteServer = [====[
-- THE FIRST MINUTE, SERVER (onboarding, 26 Dec; offline). Script, goes to ServerScriptService.FirstMinuteServer.
-- Only wires FirstMinuteCore to the game. Off for everybody while money's FirstMinute_Share is 0.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Server = script.Parent:WaitForChild("Server")
local PlayerData = require(Server.PlayerData)
local MachineService = require(Server.MachineService)
local FirstNed = require(Server.FirstNed) -- (money: counts the 8 reps, pays, marks the win)
local Analytics = require(Server.Analytics)
local Core = require(Server.FirstMinuteCore)
local Shared = ReplicatedStorage.Shared
local FirstMinute = require(Shared.Config.FirstMinute) -- (money)
local Onboarding = require(Shared.Config.Onboarding)
local Bars = require(Shared.Config.Bars)
local BUTTONS = { Store = true, Muscles = true, Inventory = true, Menu = true, Bar = true, Boosts = true }

local remote = Instance.new("RemoteEvent")
remote.Name = "FirstMinute"
remote.Parent = ReplicatedStorage:WaitForChild("Remotes")

local function stat(data, key) return type(data.stats) == "table" and tonumber(data.stats[key]) or 0 end
local function machineOf(player)
	local s = MachineService.SessionOf(player)
	return s and s.model
end
local function benches(near: Vector3)
	local all, out = {}, {}
	for _, m in ipairs(CollectionService:GetTagged("Machine")) do
		if m:IsDescendantOf(workspace) and m:GetAttribute("MachineId") == "FlatBench" then table.insert(all, m) end
	end
	for _, m in ipairs(all) do
		local at, far = m:GetPivot().Position, 1000
		for _, o in ipairs(all) do -- (Ned's: FirstRace.Reach; a gym-goer or another child may lie on it)
			if o ~= m and (o:GetPivot().Position - at).Magnitude < 30 then far = math.min(far, if o:GetAttribute("UserId") == nil and o:FindFirstChild("Occupant") == nil then 0 else 500) end
		end
		table.insert(out, { m = m, d = (at - near).Magnitude + far })
	end
	table.sort(out, function(a, b) return a.d < b.d end)
	return out
end

local d = {}
function d.save(player)
	local data = PlayerData.Get(player)
	if not data or type(data.onboarding) ~= "table" then return nil end
	return { isNew = FirstMinute.Is(data), fresh = FirstMinute.Fresh(data), spurts = tonumber(data.growthSpurts) or 0, reps = stat(data, "totalReps"),
		needReps = FirstMinute.Reps, ned = stat(data, "beatNed") >= 1, bar = Bars.Owned(data) >= 1, over = data.onboarding.firstOver == true }
end
function d.machine(player) return machineOf(player) ~= nil end
function d.bench(player)
	local m = machineOf(player)
	return m ~= nil and m:GetAttribute("MachineId") == "FlatBench"
end
function d.seat(player)
	for i, b in ipairs(benches(Onboarding.StartSpot)) do
		if i > 4 then break end
		local ok, why = MachineService.Seat(player, b.m) -- (lifting)
		if ok then return true end
		if why == "not ready" then return false end
	end
	return false
end
function d.leave(player) MachineService.LeavePlayer(player) end
function d.race(player, on)
	if not on then FirstNed.Stop(player) elseif not FirstNed.Start(player) then warn("[FirstMinuteServer] no race for " .. player.Name) end
end
function d.racing(player) return player:GetAttribute("NedReps") ~= nil end
function d.buy(player)
	local data = PlayerData.Get(player)
	if data and Bars.Owned(data) == 0 then PlayerData.BuyBar(player, Bars.List[1].id) end
end
function d.over(player) PlayerData.SetFlag(player, "firstOver", true) end
function d.show(player, step)
	player:SetAttribute("FirstStep", if step ~= "Done" then step else nil)
	player:SetAttribute("FirstMinute", if step ~= "Done" then true else nil)
	pcall(Analytics.FirstStep, player, step)
end

local states, calls = {}, {}
local function join(player, data)
	if states[player] or not player.Parent then return end
	-- before FirstMinute: the client reads it the moment the switch comes on (FirstReps is money's, set at the join too)
	player:SetAttribute("FirstButtons", if type(data.onboarding.firstButtons) == "string" then data.onboarding.firstButtons else "")
	states[player] = Core.Join(player, os.clock(), d)
	if not states[player] then player:SetAttribute("FirstButtons", nil) return end
	player.CharacterAdded:Connect(function() if states[player] then Core.Respawned(states[player]) end end)
end
-- (money's group is set in PlayerData before Loaded fires)
PlayerData.Loaded:Connect(join)
for _, player in ipairs(Players:GetPlayers()) do
	local data = PlayerData.Get(player)
	if data then task.spawn(join, player, data) end
end
Players.PlayerRemoving:Connect(function(player) states[player], calls[player] = nil, nil end)

remote.OnServerEvent:Connect(function(player, event, id)
	local s, now = states[player], os.clock()
	if not s then return end
	local c = calls[player]
	if not c or now - c.t > 1 then c = { t = now, n = 0 } calls[player] = c end
	c.n += 1
	if c.n > 10 then return end
	if event == "met" then
		local have = player:GetAttribute("FirstButtons") or ""
		if type(id) == "string" and BUTTONS[id] and not string.find("," .. have .. ",", "," .. id .. ",", 1, true) then
			have = if have == "" then id else have .. "," .. id
			player:SetAttribute("FirstButtons", have)
			PlayerData.SetFlag(player, "firstButtons", have)
		end
		return
	end
	Core.Say(player, s, event, now, d)
end)

while true do
	for player, s in pairs(states) do
		if PlayerData.Get(player) then
			local ok, err = pcall(Core.Tick, player, s, os.clock(), d)
			if not ok then -- never keep a child in a broken first minute
				warn("[FirstMinuteServer] " .. tostring(err))
				d.show(player, "Done")
				states[player] = nil
			elseif s.step == "Done" then
				states[player] = nil
			end
		end
	end
	task.wait(0.2)
end
]====]
return shared.FMsum(shared.FM.src.FirstMinuteServer)

end)()))
table.insert(r, 's_FirstNed' .. ' ' .. tostring((function()
shared.FM.src.FirstNed = [====[
-- FirstNed (ServerScriptService.Server.FirstNed): the race against Noodle Ned in the new first minute, counted on the server.
--   FirstNed.Start(player) -> true: from now on Goal accepted reps on the machine the player is on win. Call it right BEFORE the
--      client's FirstRace.Start. false: not on a machine, not grown yet, not in the new start, or Ned is beaten already.
--      Calling it again starts at 0.
--   FirstNed.Stop(player): away without a winner. Getting off ends it too: the next rep (same machine or another) stops it.
--   FirstNed.Won:Connect(function(player, coins) end): Ned is beaten for the first time, in the race or with F. The coins are in
--      the save already.
--   Player attribute NedReps: the server's count, 0 to 7; nil = no race.
--   The client hears Remotes.BossBanner "NedRace", { coins = what was really paid, total = all coins now }.
-- The client never says that it won: it can only lift, and MachineService decides what a rep is.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerData = require(script.Parent.PlayerData)
local GameEvents = require(script.Parent.GameEvents)
local FirstMinute = require(ReplicatedStorage.Shared.Config.FirstMinute)

local FirstNed = { Goal = FirstMinute.NedReps }
local won = Instance.new("BindableEvent")
FirstNed.Won = won.Event
FirstNed.Beat = nil :: ((any) -> ())? -- (BossGateServer sets it: pays, marks the win, then calls Beaten)
local races = {} -- [player] = { session, reps }

local function sessionOf(player) return require(script.Parent.MachineService).SessionOf(player) end -- (a new one every time they get on)

function FirstNed.Stop(player)
	races[player] = nil
	player:SetAttribute("NedReps", nil)
end

function FirstNed.Start(player): boolean
	FirstNed.Stop(player)
	local data = PlayerData.Get(player)
	local session = sessionOf(player)
	if not session or not FirstNed.Beat or not FirstMinute.NedNext(data) then return false end
	races[player] = { session = session, reps = 0 }
	player:SetAttribute("NedReps", 0)
	return true
end

GameEvents.On("Rep", function(player)
	local race = races[player]
	if not race then return end
	if sessionOf(player) ~= race.session or not FirstMinute.NedNext(PlayerData.Get(player)) then FirstNed.Stop(player) return end
	race.reps += 1
	if race.reps < FirstNed.Goal then player:SetAttribute("NedReps", race.reps) else FirstNed.Beat(player) end
end)
-- (BossGateServer) the first win, race or F
function FirstNed.Beaten(player, coins: number)
	FirstNed.Stop(player)
	won:Fire(player, coins)
end
Players.PlayerRemoving:Connect(function(player) races[player] = nil end)

return FirstNed
]====]
return shared.FMsum(shared.FM.src.FirstNed)

end)()))
table.insert(r, 's_FirstRace' .. ' ' .. tostring((function()
shared.FM.src.FirstRace = [====[
-- FirstRace (ReplicatedStorage.Shared.FirstRace), 26 Dec 2026, lifting: Noodle Ned lifts on the bench beside a new player and
-- loses. Only this player sees him there (a local copy), so ten new players can race at once and no bench is really taken.
--   FirstRace.Start(yourBench) -> true when he is on a bench (false: you aren't on yours, or none free near you)
--   FirstRace.Stop(): away, no winner. He also goes by himself: you get off or die before you won, the switch goes off, or 12 s
--   after you won (until then he stands there for the coins, also when you got up)
--   FirstRace.Finished fires when you win.
--   FirstRace.Watch(First.Race): all the fight bar needs. fn(yours, his, goal) now and after every rep, fn(nil) = no race, hide it
-- The server gives the prize: it counts the same Goal reps itself, never this event.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local FirstLift = require(Shared:WaitForChild("FirstLift"))

local FirstRace = {}
FirstRace.Goal = 8
FirstRace.Reach = 30 -- studs to his bench
FirstRace.NedAt = { 0.4, 1.8, 3.4, 5.4, 8, 11 } -- seconds of his reps: quick at first, then he dies
FirstRace.Finished = Instance.new("BindableEvent")
local changed = Instance.new("BindableEvent")

-- his reps: at most one ahead of you, and never the last two, so whoever keeps lifting wins, however slowly
function FirstRace.NedReps(t: number, yours: number): number
	local reps = 0
	for _, at in ipairs(FirstRace.NedAt) do if t >= at then reps += 1 end end
	return math.min(reps, yours + 1, FirstRace.Goal - 2)
end

local race = nil
function FirstRace.Watch(fn): RBXScriptConnection
	local function tell()
		if race then fn(race.yours, race.his, FirstRace.Goal) else fn(nil) end
	end
	tell()
	return changed.Event:Connect(tell)
end
local function free(model): boolean return model:GetAttribute("UserId") == nil and model:FindFirstChild("Occupant") == nil end
function FirstRace.Bench(mine: Model): Model?
	local best, near = nil, FirstRace.Reach
	for _, model in ipairs(CollectionService:GetTagged("Machine")) do
		if model ~= mine and model:IsDescendantOf(workspace) and model:GetAttribute("MachineId") == "FlatBench" and free(model) then
			local d = (model:GetPivot().Position - mine:GetPivot().Position).Magnitude
			if d < near then best, near = model, d end
		end
	end
	return best
end
local function realNed(): Model?
	local npcs = workspace:FindFirstChild("NPCs")
	return npcs and npcs:FindFirstChild("NoodleNed")
end
local hidden = {} -- [his name tag / F prompt] = was it on
local function hideReal(on: boolean)
	local ned = realNed()
	for _, d in ipairs(ned and ned:GetDescendants() or {}) do
		if d:IsA("BasePart") or d:IsA("Decal") then
			d.LocalTransparencyModifier = if on then 1 else 0
		elseif d:IsA("BillboardGui") or d:IsA("ProximityPrompt") then
			if on then
				hidden[d] = d.Enabled
				d.Enabled = false
			elseif hidden[d] ~= nil and not d.Enabled then -- (the game switched it on meanwhile: stays on)
				d.Enabled = hidden[d]
			end
		end
	end
	if not on then table.clear(hidden) end
end
local function sit(ned: Model, bench: Model)
	local def = require(Shared.Config.Machines).ById.FlatBench
	ned:PivotTo(bench:GetPivot() * require(Shared.Config.Poses)[def.pose].body)
	local marker = Instance.new("ObjectValue")
	marker.Name, marker.Value, marker.Parent = "Occupant", ned, bench -- (MachineClient poses whoever this names)
	return marker
end
local function stand(ned: Model, bench: Model)
	local hip, root = ned:FindFirstChildOfClass("Humanoid"), ned:FindFirstChild("HumanoidRootPart")
	local at = bench:GetPivot()
	local exit = at * CFrame.new(require(Shared.Config.Poses).BenchPress.exit)
	ned:PivotTo(CFrame.new(exit.Position + Vector3.new(0, hip.HipHeight + root.Size.Y / 2, 0)) * at.Rotation)
end
local function rep(bench: Model) bench:SetAttribute("Reps", (bench:GetAttribute("Reps") or 0) + 1) end
-- a player or one of the gym's own people got on his bench
local function taken(r): boolean
	if not r.bench.Parent or r.bench:GetAttribute("UserId") ~= nil then return true end
	for _, c in ipairs(r.bench:GetChildren()) do if c.Name == "Occupant" and c ~= r.marker then return true end end
	return false
end
local function onRep()
	local r = race
	if not r or r.over then return end
	r.yours += 1
	r.over = r.yours >= FirstRace.Goal
	changed:Fire()
	if not r.over then return end
	require(Shared.Audio).Play2D("RivalWin")
	-- his last rep fails, then he stands beside the bench, head down
	if r.marker and not taken(r) then
		r.bench:SetAttribute("RepFailed", true)
		rep(r.bench)
	end
	FirstRace.Finished:Fire()
	task.delay(12, function() if race == r then FirstRace.Stop() end end)
	task.delay(1.6, function()
		if race ~= r then return end
		if r.marker then
			r.bench:SetAttribute("RepFailed", nil)
			r.marker:Destroy()
			r.marker = nil
			stand(r.ned, r.bench)
		end
		r.slump = os.clock()
	end)
end
local SLUMP = { { "UpperTorso", "Waist", -28 }, { "Head", "Neck", -32 }, { "RightUpperArm", "RightShoulder", 24 }, { "LeftUpperArm", "LeftShoulder", 24 } }
function FirstRace.Start(mine: Model): boolean
	FirstRace.Stop()
	if not FirstLift.On() or mine:GetAttribute("UserId") ~= Players.LocalPlayer.UserId then return false end
	local bench, source = FirstRace.Bench(mine), realNed()
	if not bench or not source or not source:FindFirstChild("HumanoidRootPart") then return false end
	local was = source.Archivable
	source.Archivable = true
	local ned = source:Clone()
	source.Archivable = was
	for _, d in ipairs(ned:GetDescendants()) do
		if d:IsA("ProximityPrompt") or d:IsA("BaseScript") or d:IsA("BillboardGui") then d:Destroy()
		elseif d:IsA("BasePart") then d.Anchored, d.CanCollide = false, false end -- (only the root holds him, the joints pose the rest)
	end
	ned.HumanoidRootPart.Anchored = true
	ned.Name = "FirstRaceNed"
	ned.Parent = workspace
	hideReal(true)
	local r = { mine = mine, ned = ned, bench = bench, marker = sit(ned, bench), start = os.clock(), yours = 0, his = 0 }
	race = r
	r.conns = {
		FirstLift.Landed.Event:Connect(onRep),
		RunService.Stepped:Connect(function()
			local now = os.clock()
			-- (once you have won he stays for the coins, also when you get up)
			local off = not mine.Parent or mine:GetAttribute("UserId") ~= Players.LocalPlayer.UserId
			if not FirstLift.On() or (off and not r.over) then FirstRace.Stop() return end
			-- his bench got taken: he takes the next one, the score stays; none free = he stands beside it and waits for one
			if r.marker and taken(r) then
				if r.over then r.bench:SetAttribute("RepFailed", nil) end
				r.marker:Destroy()
				r.marker = nil
				if r.bench.Parent then stand(ned, r.bench) end
			end
			if r.slump then
				local k = math.min((now - r.slump) / 0.5, 1)
				for _, j in ipairs(SLUMP) do
					local part = ned:FindFirstChild(j[1])
					local joint = part and part:FindFirstChild(j[2])
					if joint then joint.Transform = CFrame.Angles(math.rad(j[3] * k), 0, 0) end
				end
				return
			end
			if r.over then return end
			if not r.marker then
				if now < (r.look or 0) then return end
				r.look = now + 0.5
				local other = FirstRace.Bench(mine)
				if not other then return end
				r.bench, r.marker = other, sit(ned, other)
			end
			local his = FirstRace.NedReps(now - r.start, r.yours)
			if his > r.his then
				r.his = his
				rep(r.bench)
				changed:Fire()
			end
		end),
	}
	changed:Fire()
	return true
end
function FirstRace.Stop()
	local r = race
	if not r then return end
	race = nil
	for _, c in ipairs(r.conns) do c:Disconnect() end
	if r.marker then
		r.bench:SetAttribute("RepFailed", nil)
		r.marker:Destroy()
	end
	r.ned:Destroy()
	hideReal(false)
	changed:Fire()
end
return FirstRace
]====]
return shared.FMsum(shared.FM.src.FirstRace)

end)()))
return table.concat(r, "\n")
