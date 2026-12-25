--[[ GymArcCheck (GYM ARC, 26 Dec 2026): ONE Play, ONE sheet. It drives the game itself and reuses the GymArcDoctor groups.
Three calls (Studio lock taken, FreshPlayer ON, nothing is saved, nothing stays in the place):
  1. start_stop_play  is_start = true
  2. execute_luau     datamodel_type = "Server", timeout = 900, code = the short start code in Brain/Skills/verify-gymarc/SKILL.md
                      (it reads this file and the Doctor from the vault on GitHub, runs, waits, and returns the sheet)
  3. start_stop_play  is_start = false
SHORT (3 min at most) = every fix. FULL (12 min at most) = before a publish.
Again after a planted fault, in the same Play: the same call with { only = { "windows" } } (block names = the sheet's first column).
How it is built: Go() runs in execute_luau and only builds; ServerMain() is a real Script and ClientMain() a real client script,
so both share the game's own modules. Every block has a time limit; a block that hangs or errors is a FAIL and the rest goes on.
A FAIL you did not expect: read the measured value first, then calibrate HERE (KNOWN list or the limit), never in the game. ]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local CollectionService = game:GetService("CollectionService")

local Check = {}
local HOLDER = "GymArcCheckRun"
local DOCTOR = { "GymArcDoctor", "GymArcDoctorClient", "GymArcDoctorBosses", "GymArcDoctorOutfit" }
local PHONE, SMALL = Vector2.new(844, 390), Vector2.new(568, 320)
Check.Limit = { SHORT = 180, FULL = 720 }
Check.MaxLines = 40

-- faults of the live version that were looked at and are no fault for a player: counted as "known", never a FAIL
-- { Doctor check, words that must be in the line, why }
Check.Known = {
	{ "BACKUP", "", "old backup folders in ServerStorage" },
}

------------------------------------------------------------------------ the sheet (pure, tested offline)
local function cut(text: string, n: number): string
	text = string.gsub(string.gsub(text, "%s+", " "), "^ ", "")
	return if #text > n then string.sub(text, 1, n - 2) .. ".." else text
end
function Check.IsKnown(check: string, line: string): string?
	for _, k in ipairs(Check.Known) do if k[1] == check and string.find(line, k[2], 1, true) then return k[3] end end
	return nil
end
-- rows: { { name, status, note, fails = { text }, secs } }; info: { mode, version, secs, limit, views, clicks, flags, stopped }
function Check.Sheet(rows, info): string
	local head = { string.format("GYM ARC CHECK | %s | place v%s | %d s (limit %d) | %s", info.mode, tostring(info.version), info.secs, info.limit, info.screen or "") }
	local tail, count, known, failed = {}, { PASS = 0, FAIL = 0, SKIP = 0 }, 0, 0
	for _, r in ipairs(rows) do
		count[r.status] += 1
		known += r.known or 0
		if #r.fails > 0 then failed += 1 end
	end
	local verdict = if count.FAIL > 0 then "FAIL" elseif info.only then "PASS (only these blocks)" elseif count.SKIP > 0 then "PASS, BUT NOT COMPLETE" else "PASS"
	table.insert(tail, string.format("TOTAL %s: %d pass, %d fail, %d skip | %d known, not counted", verdict, count.PASS, count.FAIL, count.SKIP, known))
	for _, v in ipairs(info.views or {}) do table.insert(tail, v) end
	for _, v in ipairs(info.clicks or {}) do table.insert(tail, v) end
	local room = math.max(0, Check.MaxLines - #head - #tail - #rows)
	local each = if failed > 0 then math.max(1, room // failed) else 0
	local out = head
	for _, r in ipairs(rows) do
		local again = if r.status == "FAIL" then string.format(" | again: only = { \"%s\" }", r.name) else ""
		table.insert(out, string.format("%-4s %-10s %3ds  %s%s", r.status, r.name, r.secs or 0, cut(r.note or "", 150), again))
		local n = #r.fails
		local show = if n > each then math.max(0, each - 1) else n
		if room <= 0 then show = 0 end
		for i = 1, show do table.insert(out, "     - " .. cut(r.fails[i], 230)) room -= 1 end
		if n > show and room > 0 then table.insert(out, "     - and " .. (n - show) .. " more") room -= 1 end
	end
	for _, l in ipairs(tail) do table.insert(out, l) end
	return table.concat(out, "\n")
end
-- the Doctor's text -> passes, fails, known. Its own SERVERERR line is left out (this runner counts script errors itself)
function Check.ReadDoctor(text: string)
	local pass, fails, known, skips = 0, {}, 0, {}
	for line in string.gmatch(text, "[^\n]+") do
		local status, check, rest = string.match(line, "^(%u+)%s+(%u+)%s+(.*)$")
		if check and check ~= "SERVERERR" and check ~= "TESTFLAGS" then
			if status == "PASS" then pass += 1
			elseif status == "SKIP" then table.insert(skips, check .. " " .. rest)
			elseif status == "FAIL" then
				if Check.IsKnown(check, line) then known += 1 else table.insert(fails, check .. " " .. (string.gsub(rest, "Players%.[^.]+%.PlayerGui%.", ""))) end
			end
		end
	end
	return pass, fails, known, skips
end
-- run fn(b) for at most `limit` seconds; b.fail / b.skip / b.note fill the row. A hang or an error is a FAIL, never a stop
function Check.Block(name: string, limit: number, fn, clock)
	clock = clock or os.clock
	local row = { name = name, status = "PASS", note = "", fails = {}, known = 0, passes = 0 }
	local b = { row = row }
	function b.fail(text: string) table.insert(row.fails, text) end
	function b.skip(why: string) row.status, row.note = "SKIP", why end
	function b.note(text: string) row.note = if row.note == "" then text else row.note .. ", " .. text end
	function b.pass(n: number?) row.passes += n or 1 end
	function b.want(ok: any, text: string) if ok then row.passes += 1 else table.insert(row.fails, text) end return ok end
	local done, t0 = false, clock()
	local thread = task.spawn(function()
		local ok, err = xpcall(fn, function(e) return tostring(e) end, b)
		if not ok then b.fail("the block stopped with an error: " .. tostring(err)) end
		done = true
	end)
	while not done and clock() - t0 < limit do task.wait(0.05) end
	if not done then
		pcall(task.cancel, thread)
		b.fail(string.format("hung: not done after %d s%s", limit, if b.at then " (at: " .. b.at .. ")" else ""))
	end
	row.secs = math.floor(clock() - t0 + 0.5)
	if #row.fails > 0 then row.status = "FAIL" end
	return row
end

------------------------------------------------------------------------ 1. execute_luau: build, start, wait
-- opts: { source = this file's text, base = the folder's address, only = { block names }, version = text }
function Check.Go(mode: string, opts)
	opts = opts or {}
	assert(Check.Limit[mode], "SHORT or FULL")
	assert(RunService:IsRunning() and RunService:IsServer(), "start Play first, then run this on the Server")
	assert(workspace:GetAttribute("FreshPlayer") == true, "FreshPlayer is off: this would play on a real save")
	local old = ReplicatedStorage:FindFirstChild(HOLDER)
	if old then
		old:SetAttribute("Stop", true)
		task.wait(0.3)
		old:Destroy()
	end
	local holder = Instance.new("Folder")
	holder.Name = HOLDER
	local function module(name: string, source: string)
		local m = Instance.new("ModuleScript")
		m.Name, m.Source, m.Parent = name, source, holder
	end
	module("GymArcCheck", opts.source)
	local got, left = {}, #DOCTOR
	for _, name in ipairs(DOCTOR) do
		task.spawn(function()
			local ok, text = pcall(HttpService.GetAsync, HttpService, opts.base .. name .. ".luau")
			got[name], left = if ok then text else nil, left - 1
		end)
	end
	local t0 = os.clock()
	while left > 0 and os.clock() - t0 < 20 do task.wait() end
	local inPlace = { ReplicatedStorage:FindFirstChild("Tools"), game:GetService("ServerStorage"):FindFirstChild("Tools") }
	local function own(name: string) for _, f in pairs(inPlace) do if f:FindFirstChild(name) then return f[name] end end return nil end
	for _, name in ipairs(DOCTOR) do
		if got[name] then module(name, got[name]) elseif own(name) then own(name):Clone().Parent = holder else error("no " .. name) end
	end
	for _, name in ipairs({ "GymArcDoctorBodyDrawn", "GymArcDoctorBodies" }) do -- (these two live in the place only)
		if own(name) then own(name):Clone().Parent = holder end
	end
	local sheet = Instance.new("StringValue")
	sheet.Name, sheet.Parent = "Sheet", holder
	for _, name in ipairs({ "Ask", "Answer", "Errors" }) do
		local r = Instance.new("RemoteEvent")
		r.Name, r.Parent = name, holder
	end
	holder:SetAttribute("Params", HttpService:JSONEncode({ mode = mode, only = opts.only, limits = opts.limits }))
	local client = Instance.new("Script")
	client.Name, client.RunContext = "GymArcCheckClient", Enum.RunContext.Client
	client.Source = "require(script.Parent:WaitForChild(\"GymArcCheck\")).ClientMain(script.Parent)"
	client.Parent = holder
	holder.Parent = ReplicatedStorage
	local server = Instance.new("Script")
	server.Name = "GymArcCheckServer"
	server.Source = "local h = game:GetService(\"ReplicatedStorage\"):WaitForChild(\"" .. HOLDER .. "\") require(h.GymArcCheck).ServerMain(h) script:Destroy()"
	server.Parent = game:GetService("ServerScriptService")
	t0 = os.clock()
	while sheet.Value == "" and os.clock() - t0 < Check.Limit[mode] + 60 do task.wait(0.25) end
	return if sheet.Value ~= "" then sheet.Value else "GYM ARC CHECK: no answer from the server script. Read get_console_output."
end

------------------------------------------------------------------------ 2. the server half (a real Script)
-- every main window: name on the sheet, how it opens on the client, the argument, its ScreenGui
Check.Windows = {
	{ "Shop", "bus", "OpenShop", "Store" }, { "Inventory", "bus", "OpenInventory", "Inventory", "Items" }, { "Trainers", "bus", "OpenAgency", "Trainers" },
	{ "Physique", "bus", "OpenMuscles", "MusclesScreen" }, { "Daily", "bus", "OpenQuests", "DailyQuests", "Daily" }, { "Settings", "bus", "OpenSettings", "Settings" },
	{ "Codes", "bus", "OpenCodes", "Codes" }, { "Profile", "profile", nil, nil }, { "Ranks", "bus", "OpenRanks", "Ranks" }, { "Road", "bus", "OpenRoad", "Road" },
	{ "Aura Roll", "bus", "OpenAuraRoll", "AuraRoll" }, { "Pump Shop", "bus", "OpenBoostShop", "PumpShop" }, { "Growth needs", "bus", "OpenNeeds", "SpurtNeeds" },
	{ "Arm ladder", "ladder", nil, "ArmLadder" }, { "Gifts", "call", "OpenGifts", nil },
}
Check.Xmas = {
	{ "Christmas", "call", "OpenChristmas", "Christmas" }, { "Presents", "call", "OpenPresents", "Christmas" }, { "North Star", "limited", "NorthStar", nil },
}

function Check.ServerMain(holder)
	local params = HttpService:JSONDecode(holder:GetAttribute("Params"))
	local mode, only = params.mode, params.only
	local started = os.clock()
	local Doctor = require(holder.GymArcDoctor)
	local admin = game:GetService("ServerStorage"):WaitForChild("Admin", 10)
	local PlayerData = require(game:GetService("ServerScriptService").Server.PlayerData)
	local Machines = require(ReplicatedStorage.Shared.Config.Machines)
	local player = Players:GetPlayers()[1] or Players.PlayerAdded:Wait()
	local rows, now = {}, "start"

	-- the flags the PLACE has on, before this runner sets any
	local flags = {}
	for _, s in ipairs({ workspace, ReplicatedStorage }) do
		for name, v in pairs(s:GetAttributes()) do
			if v ~= false and v ~= "" and (string.match(name, "^Test%u") or name == "RecordingMode" or name == "ReplayTutorial" or name == "NpcRoamingOff") then table.insert(flags, s.Name .. "." .. name) end
		end
	end

	-- script errors on both sides, with the block they came in. A repeat only counts up
	local errors, order = {}, {}
	local function noteError(side: string, text: string)
		if not string.find(text, ":%d+:") or string.find(text, "GymArcDoctor", 1, true) or string.find(text, "GymArcCheck", 1, true) then return end
		local key = side .. string.gsub(text, "%d+%.%d+", "#")
		if errors[key] then errors[key].n += 1 return end
		errors[key] = { side = side, text = text, n = 1, at = now }
		table.insert(order, errors[key])
	end
	local function errorCount(): number
		local n = 0
		for _, e in ipairs(order) do n += e.n end
		return n
	end
	if not only then
		for _, e in ipairs(LogService:GetLogHistory()) do if e.messageType == Enum.MessageType.MessageError then noteError("server", e.message) end end
	end
	local conns = {
		LogService.MessageOut:Connect(function(text, kind) if kind == Enum.MessageType.MessageError then noteError("server", text) end end),
		holder.Errors.OnServerEvent:Connect(function(_, text) noteError("client", tostring(text)) end),
	}

	-- ask the client half; nil, "why" when it does not answer in time
	local waiting, nextId = {}, 0
	table.insert(conns, holder.Answer.OnServerEvent:Connect(function(_, id, ok, value) waiting[id] = { ok, value } end))
	local function ask(limit: number, what: string, ...): (any, string?)
		nextId += 1
		local id, t0 = nextId, os.clock()
		waiting[id] = false
		holder.Ask:FireClient(player, id, what, ...)
		while waiting[id] == false and os.clock() - t0 < limit do task.wait() end
		local got = waiting[id]
		waiting[id] = nil
		if not got then return nil, "the client did not answer \"" .. what .. "\" in " .. limit .. " s" end
		if not got[1] then return nil, tostring(got[2]) end
		return got[2], nil
	end
	local function must(value, err) if err then error(err, 0) end return value end
	local function doctor(b, groups, opts, limit: number?)
		local text = must(ask(limit or 30, "doctor", groups, opts or {}))
		local pass, fails, known, skips = Check.ReadDoctor(text)
		b.pass(pass)
		b.row.known += known
		for _, f in ipairs(fails) do b.fail(f) end
		return pass, fails, skips
	end
	local function waitFor(limit: number, fn): boolean
		local t0 = os.clock()
		while os.clock() - t0 < limit do
			if fn() then return true end
			task.wait(0.1)
		end
		return fn() and true or false
	end
	local function data() return PlayerData.Get(player) end
	local function root(): BasePart? return player.Character and player.Character:FindFirstChild("HumanoidRootPart") end
	local function set(name: string, value: any) workspace:SetAttribute(name, value) end

	-- between blocks: windows shut, off the machine, own camera, every attribute this runner uses cleared
	local function reset(last: boolean?)
		for _, name in ipairs({ "TestUIBus", "TestOpenPanel", "TestPhoneSize", "TestStoryBeat" }) do set(name, nil) end
		if player:GetAttribute("OnMachine") then
			set("TestEnterNear", nil)
			set("TestEnterNear", "")
			waitFor(3, function() return not player:GetAttribute("OnMachine") end)
		end
		set("TestEnterNear", nil)
		ask(6, "reset", last)
	end
	-- the state the later blocks start from: in the game, tutorial over, at least `spurts` Growth Spurts, no guide cards waiting
	local function ready(spurts: number)
		local d = data()
		local Onboarding = require(ReplicatedStorage.Shared.Config.Onboarding)
		if (d.onboarding.tutorialStep or 0) < Onboarding.Done then pcall(PlayerData.SetTutorialStep, player, Onboarding.Done) end
		if d.growthSpurts < spurts then
			admin:Invoke("spurts", player.Name, spurts)
			task.wait(1.5)
		end
		pcall(PlayerData.MarkOpenGuidesSeen, d)
	end
	local function getOn(id: string): boolean
		set("TestEnterNear", nil)
		set("TestEnterNear", id)
		return waitFor(5, function() return player:GetAttribute("OnMachine") ~= nil and player:GetAttribute("OnMachine") ~= false end)
	end
	local function reps(): number return (data().stats and data().stats.totalReps) or 0 end
	local function totalExp(id: string): number
		local Muscles = require(ReplicatedStorage.Shared.Config.Muscles)
		local m = data().muscles[Machines.ById[id].muscles[1].id]
		return Muscles.CumXp(m.level) + (m.xp or 0)
	end
	-- `n` real reps on machine `id`: the client's own rep code lifts (Auto Rep), the server must count and pay every one
	local function lift(b, id: string, n: number, limit: number, grips: boolean?)
		b.at = id
		if not b.want(getOn(id), id .. ": not on it 5 s after getting on (workspace.TestEnterNear = \"" .. id .. "\")") then return end
		pcall(PlayerData.SetStamina, player, PlayerData.GetMaxStamina(player))
		local r0, x0, e0 = reps(), totalExp(id), errorCount()
		ask(4, "auto", true)
		local ok = waitFor(limit, function() return reps() - r0 >= n end)
		if grips and ok then doctor(b, { "grips" }, { seconds = 2 }) end
		local seen = ask(4, "reps", id)
		ask(4, "auto", false)
		task.wait(0.2)
		b.want(ok, string.format("%s: the server counted %d reps in %d s | want %d", id, reps() - r0, limit, n))
		if ok then b.want(totalExp(id) > x0, id .. ": reps counted, but the trained muscle got no EXP on the server") end
		if ok and seen then b.want(seen.reps >= n and seen.reps <= reps(), string.format("%s: the client's save shows %s reps, the server %d", id, tostring(seen.reps), reps())) end
		b.want(errorCount() == e0, id .. ": " .. errorCount() - e0 .. " script error(s) during the reps (see errors)")
		b.reps = (b.reps or 0) + reps() - r0
	end
	local function windows(b, list)
		local good = 0
		for _, w in ipairs(list) do
			b.at = w[1]
			local e0 = errorCount()
			local got, err = ask(12, "window", w[2], w[3], w[4], w[5])
			task.wait(0.05)
			local bad = err or (got and got.why)
			if not bad and errorCount() > e0 then bad = "script error while it opened or closed: " .. order[#order].text end
			if bad then b.fail(w[1] .. ": " .. bad) else good += 1 b.pass() end
			if bad then ask(6, "reset") end
		end
		b.note(good .. " of " .. #list .. " open, draw and close")
	end

	------------------------------------------------------------------ the blocks: { name, time limit, in SHORT, fn }
	local B = {}
	table.insert(B, { "start", 50, true, function(b)
		b.want(waitFor(30, function() return player:GetAttribute("DataLoaded") end), "the save is not loaded after 30 s")
		assert(not PlayerData.IsPersistent(player), "this is a REAL save: stopped")
		must(ask(25, "play"))
		b.want(player.Character ~= nil and root() ~= nil, "no character after PLAY")
		b.note("new player in the gym " .. math.floor(workspace.DistributedGameTime) .. " s after Play started")
	end })
	table.insert(B, { "firstmin", 100, true, function(b)
		if data().growthSpurts > 0 or reps() > 0 then return b.skip("not a new player any more: needs a new Play") end
		local t0, step0 = os.clock(), data().onboarding.tutorialStep or 0
		for _, s in ipairs({ { "FlatBench", 5 }, { "SquatRack", 3 }, { "CrunchBench", 3 }, { "PullUpBar", 3 } }) do
			local before = data().onboarding.tutorialStep or 0
			lift(b, s[1], s[2], 22)
			b.want(waitFor(4, function() return (data().onboarding.tutorialStep or 0) > before end),
				string.format("tutorial stays at step %d after %d reps on %s", before, s[2], s[1]))
		end
		reset()
		b.at = "first growth"
		admin:Invoke("muscle", player.Name, "all", 1e9) -- (cut to this Growth Spurt's cap = what the first growth asks for)
		task.wait(0.3)
		local h0 = root() and root().Size.Y or 0
		must(ask(5, "grow"))
		b.want(waitFor(12, function() return data().growthSpurts == 1 end), "Growth Spurt 1 not given 12 s after GROW")
		b.want(waitFor(10, function() return ask(3, "calm") == true end), "the camera or the screen is still held 10 s after the growth")
		b.note(string.format("%d reps on 4 machines, step %d to %d, first growth, %d s", b.reps or 0, step0, data().onboarding.tutorialStep or 0, os.clock() - t0))
	end })
	table.insert(B, { "machines", 20, true, function(b)
		waitFor(6, function() return #CollectionService:GetTagged("Machine") >= 100 end)
		local pass, fails = doctor(b, { "machines" })
		if #fails > 0 then -- (one that is just being let go answers a moment later; a dead one never does)
			b.row.fails = {}
			task.wait(2)
			pass, fails = doctor(b, { "machines" })
		end
		b.note(must(ask(5, "machines")))
	end })
	table.insert(B, { "people", 40, true, function(b)
		ready(1)
		doctor(b, { "bodies", "bodydrawn", "npcstage", "headless", "clothes", "outfit", "trainer" }, {}, 35)
		b.note(b.row.passes .. " body, head, clothes and trainer checks")
	end })
	table.insert(B, { "prompts", 25, true, function(b)
		ready(1)
		doctor(b, { "prompts", "guide" }, {}, 20)
		b.note(b.row.passes .. " prompt, key and lock checks at Growth Spurt " .. data().growthSpurts)
	end })
	table.insert(B, { "hud", 40, true, function(b)
		ready(1)
		for _, lifting in ipairs({ false, true }) do
			if lifting then b.want(getOn("FlatBench"), "FlatBench: not on it") task.wait(1.2) end
			for _, size in ipairs({ false, PHONE, SMALL }) do
				local label = (if size then size.X .. "x" .. size.Y else "this window") .. (if lifting then ", on the bench" else ", walking")
				b.at = label
				set("TestPhoneSize", if size then size else nil)
				task.wait(0.8)
				doctor(b, { "ui" }, { uiLabel = label })
			end
			set("TestPhoneSize", nil)
		end
		doctor(b, { "offline" })
		b.note("walking and on the bench, each on this window, 844x390, 568x320")
	end })
	table.insert(B, { "windows", 80, true, function(b)
		ready(9)
		windows(b, Check.Windows)
	end })
	table.insert(B, { "christmas", 40, false, function(b)
		ready(9)
		windows(b, Check.Xmas)
	end })
	table.insert(B, { "shop", 90, false, function(b)
		ready(9)
		for _, size in ipairs({ PHONE, SMALL, false }) do
			local label = if size then size.X .. "x" .. size.Y else "this window"
			b.at = label
			set("TestPhoneSize", if size then size else nil)
			task.wait(0.6)
			local got = must(ask(28, "shop", label))
			for _, f in ipairs(got.fails) do b.fail(f) end
			b.pass(got.passes)
			b.note(label .. ": " .. got.prices .. " prices, " .. got.chances .. " chances")
		end
	end })
	table.insert(B, { "growth", 80, false, function(b)
		for _, n in ipairs({ 1, 5, 13, 19, 25 }) do
			b.at = "Growth Spurt " .. n
			admin:Invoke("spurts", player.Name, n)
			b.want(waitFor(3, function() return data().growthSpurts == n end), "Growth Spurt " .. n .. " not set")
			task.wait(3)
			local before = #b.row.fails
			doctor(b, { "bodies", "bodydrawn", "outfit" }, {}, 20)
			for i = before + 1, #b.row.fails do b.row.fails[i] = "GS" .. n .. " " .. b.row.fails[i] end
		end
		b.note("body, head and clothes at Growth Spurt 1, 5, 13, 19, 25")
	end })
	table.insert(B, { "reps", 110, false, function(b)
		ready(9)
		for _, id in ipairs({ "FlatBench", "SquatRack", "Deadlift", "BicepCurl", "LegPress" }) do lift(b, id, 3, 15, true) end
		b.note((b.reps or 0) .. " reps on 5 machines: counted, paid, hands on the bar")
	end })
	table.insert(B, { "bosses", 60, false, function(b)
		ready(1)
		doctor(b, { "bosses" })
		set("TestStoryBeat", "Benny")
		task.wait(14)
		local tries, fails = 0, nil
		repeat
			local text = must(ask(20, "doctor", { "bosses" }, {}))
			_, fails = Check.ReadDoctor(text)
			tries += 1
			if #fails > 0 then task.wait(4) end
		until #fails == 0 or tries == 3
		for _, f in ipairs(fails) do b.fail("after Benny is beaten: " .. f) end
		b.note("6 bosses there, locks right, Benny beaten says hi")
	end })
	table.insert(B, { "armwrestle", 60, false, function(b)
		ready(1)
		local seat
		for _, t in ipairs(CollectionService:GetTagged("ArmWrestleTable")) do
			if not t:IsDescendantOf(workspace) or t:FindFirstAncestor("ProGym") or t:GetAttribute("Stage") == true then continue end
			local s1, s2 = t:FindFirstChild("Stool1", true), t:FindFirstChild("Stool2", true)
			if s1 and s2 and s1:IsA("Seat") and s2:IsA("Seat") and not s1.Occupant and not s2.Occupant and not s1.Disabled and not s2.Disabled then seat = { t, s1 } break end
		end
		if not b.want(seat, "no free arm wrestling table") then return end
		local d = data()
		local won0 = HttpService:JSONEncode(d.armLadder or d.arm or {})
		player.Character:PivotTo(seat[2].CFrame + Vector3.new(0, 3, 0))
		seat[2]:Sit(player.Character:FindFirstChildOfClass("Humanoid"))
		b.want(waitFor(4, function() return seat[2].Occupant ~= nil end), "did not sit down at the table")
		local got = must(ask(45, "arm"))
		for _, f in ipairs(got.fails) do b.fail(f) end
		b.pass(3)
		b.note("sat down, " .. got.note)
	end })
	table.insert(B, { "lighting", 20, false, function(b)
		local r = root()
		if r then r.CFrame = CFrame.new(-20, 4, -70) end
		task.wait(3)
		doctor(b, { "lighting" })
		b.note(b.row.passes .. " rooms and the fill")
	end })
	table.insert(B, { "oldsave", 60, false, function(b)
		-- the game's own load path once more, on temporary data that says it is an old save (version 0, Legend, 2 stars)
		local before = data()
		for name, v in pairs({ TestHallOfFame = true, TestStars = 2, TestDataVersion = 0, TestQuiet = true }) do set(name, v) end
		task.spawn(PlayerData.Start)
		local ok = waitFor(15, function() local d = data() return d ~= nil and d ~= before and d.dataVersion == 3 end)
		for _, name in ipairs({ "TestHallOfFame", "TestStars", "TestDataVersion", "TestQuiet" }) do set(name, nil) end
		if not b.want(ok, "an old save did not load to version 3 in 15 s") then return end
		assert(not PlayerData.IsPersistent(player), "REAL save after the load: stopped")
		local Alters = require(ReplicatedStorage.Shared.Config.Alters)
		PlayerData.GrantVariant(player, "Zombie")
		PlayerData.SetTable(player, "giftCredits", { VIP = 1 })
		local hook = game:GetService("ServerStorage"):FindFirstChild("LimitedTest")
		if hook then hook:Invoke("grant", player, "NorthStar") end
		task.wait(1)
		local d = data()
		b.want(type(d.fame) == "table" and d.fame.baseStars == 2, "2 earned stars: got " .. tostring(type(d.fame) == "table" and d.fame.baseStars))
		b.want(d.growthSpurts == 25, "Growth Spurt 25: got " .. tostring(d.growthSpurts))
		b.want(type(d.runCards) == "table" and d.runCards.sunset == true, "waiting picks are not paid in coins")
		b.want(Alters.OwnsVariant(d, "Zombie"), "a skin (Zombie) is lost")
		b.want(type(d.giftCredits) == "table" and d.giftCredits.VIP == 1, "a saved VIP gift is lost")
		b.want(type(d.limiteds) == "table" and type(d.limiteds.NorthStar) == "table" and d.limiteds.NorthStar.serial ~= nil, "the North Star copy is lost")
		b.want((d.coins or 0) >= 475000, "475,000 coins or more: got " .. tostring(d.coins))
		for key, value in pairs(d) do ReplicatedStorage.Remotes.DataChanged:FireClient(player, { key }, value) end
		player:LoadCharacter()
		task.wait(4)
		doctor(b, { "bodies", "bodydrawn" }, {}, 20)
		b.note("version 0 to 3: stars, size, skin, gift, limited, coins kept; body right after it")
	end })
	table.insert(B, { "place", 30, true, function(b)
		local text = Doctor.Run()
		local pass, fails, known = Check.ReadDoctor(text)
		b.pass(pass)
		b.row.known += known
		for _, f in ipairs(fails) do b.fail(f) end
		for _, f in ipairs(flags) do if f ~= "Workspace.FreshPlayer" then b.fail("test flag left ON in the place: " .. f) end end
		b.note(pass .. " server checks, no test flag on but FreshPlayer (OFF before a publish)")
	end })

	local limit = Check.Limit[mode]
	local extra = if params.limits then params.limits else {}
	pcall(Doctor.Watch)
	for _, x in ipairs(B) do
		local name, blockLimit, short, fn = x[1], extra[x[1]] or x[2], x[3], x[4]
		local wanted = if only then table.find(only, name) ~= nil else (short or mode == "FULL")
		if not wanted then continue end
		if holder:GetAttribute("Stop") then break end
		now = name
		if os.clock() - started > limit - 5 and not only then
			table.insert(rows, { name = name, status = "SKIP", note = "no time left: the blocks before it took too long", fails = {} })
			continue
		end
		local row = Check.Block(name, blockLimit, fn)
		table.insert(rows, row)
		pcall(reset)
		holder:SetAttribute("At", name) -- (how far it is, for somebody who looks in)
	end
	now = "end"
	pcall(reset, true)
	task.wait(0.3)
	local row = { name = "errors", status = "PASS", note = "", fails = {}, secs = 0 }
	local sides = { server = 0, client = 0 }
	for _, e in ipairs(order) do
		sides[e.side] += e.n
		table.insert(row.fails, string.format("%s, in block %s, %dx: %s", e.side, e.at, e.n, e.text))
	end
	row.status = if #order > 0 then "FAIL" else "PASS"
	row.note = string.format("script errors: server %d, client %d", sides.server, sides.client)
	table.insert(rows, row)

	local views, clicks, r = {}, {}, root()
	if not only and r then
		local function at(v: Vector3): string return string.format("%d,%d,%d", math.round(v.X), math.round(v.Y), math.round(v.Z)) end
		local p, f, s = r.Position, r.CFrame.LookVector, r.CFrame.RightVector
		table.insert(views, "LOOK (screen_capture, Client): camera / look at / workspace attributes to set first on the Server")
		table.insert(views, string.format("  1 body front %s / %s   2 body side %s / %s", at(p + f * 9 + Vector3.new(0, 1, 0)), at(p), at(p + s * 9), at(p)))
		table.insert(views, "  3 hall -20,14,-20 / -20,4,-100   4 HUD own camera / TestPhoneSize 844,390")
		if mode == "FULL" then
			table.insert(views, "  5 Shop own camera / TestPhoneSize 844,390 + TestUIBus OpenShop:Boosts   6 Trainers 568,320 + TestUIBus OpenAgency")
			table.insert(views, "  7 a rep: TestEnterNear FlatBench, own camera   8 Christmas: TestUIBus OpenShop:Bundles, own camera")
		end
		table.insert(clicks, "CLICK (user_mouse_input): 1 TestEnterNear FlatBench, one tap mid-screen = stats.totalReps + 1   2 Shop X closes it" .. (if mode == "FULL" then "   3 Shop, Boosts, DNA, Chances" else ""))
	end
	for _, c in ipairs(conns) do c:Disconnect() end
	local screen = ask(3, "screen")
	local text = Check.Sheet(rows, { mode = mode, version = game.PlaceVersion, secs = math.floor(os.clock() - started + 0.5), limit = limit, screen = screen, views = views, clicks = clicks, only = only })
	holder.Sheet.Value = text
	holder:SetAttribute("Stop", true)
end

------------------------------------------------------------------------ 3. the client half (a real client script)
function Check.ClientMain(holder)
	local player = Players.LocalPlayer
	local gui = player:WaitForChild("PlayerGui")
	local Shared = ReplicatedStorage:WaitForChild("Shared")
	local Remotes = ReplicatedStorage:WaitForChild("Remotes")
	local params = HttpService:JSONDecode(holder:GetAttribute("Params"))
	local UIBus = require(Shared.UI.UIBus)
	local camera = workspace.CurrentCamera
	local do_ = {}

	local function send(text: string) holder.Errors:FireServer(string.sub(text, 1, 400)) end
	if not params.only then
		for _, e in ipairs(LogService:GetLogHistory()) do if e.messageType == Enum.MessageType.MessageError then send(e.message) end end
	end
	local watch = LogService.MessageOut:Connect(function(text, kind) if kind == Enum.MessageType.MessageError then send(text) end end)
	local function waitFor(limit: number, fn): any
		local t0 = os.clock()
		while os.clock() - t0 < limit do
			local got = fn()
			if got then return got end
			task.wait(0.05)
		end
		return fn()
	end
	-- the pieces of `top` that draw something on the screen now (words or pictures)
	local function drawn(top: Instance, list: { GuiObject }?): { GuiObject }
		list = list or {}
		for _, x in ipairs(top:GetChildren()) do
			if x:IsA("GuiObject") then
				if not x.Visible or (x:IsA("CanvasGroup") and x.GroupTransparency > 0.9) then continue end
				local word = (x:IsA("TextLabel") or x:IsA("TextButton")) and x.Text ~= "" and x.TextTransparency < 0.9
				local art = (x:IsA("ImageLabel") or x:IsA("ImageButton")) and x.Image ~= "" and x.ImageTransparency < 0.9
				if (word or art) and x.AbsoluteSize.X > 2 and x.AbsoluteSize.Y > 2 then table.insert(list, x) end
			end
			drawn(x, list)
		end
		return list
	end
	local function inside(x: GuiObject): boolean -- the middle of it is on the screen and in every box that cuts it (a list may scroll up and down)
		local c = x.AbsolutePosition + x.AbsoluteSize / 2
		local up = x.Parent
		while up and up:IsA("GuiObject") do
			if up.ClipsDescendants then
				local p, s = up.AbsolutePosition, up.AbsoluteSize
				if c.X < p.X or c.X > p.X + s.X then return false end
				if not up:IsA("ScrollingFrame") and up:FindFirstAncestorWhichIsA("ScrollingFrame") == nil and (c.Y < p.Y or c.Y > p.Y + s.Y) then return false end
			end
			up = up.Parent
		end
		return true
	end
	local function short(x: Instance): string return (string.gsub(x:GetFullName(), "^Players%.[^.]+%.PlayerGui%.", "")) end
	local function kitOpen(): { [Instance]: boolean }
		local set = {}
		for _, g in ipairs(gui:GetChildren()) do if g:IsA("ScreenGui") and g.Enabled and g:GetAttribute("KitWindow") == true then set[g] = true end end
		return set
	end
	local function limited() return require(Shared.UI.LimitedShop) end
	local function shut()
		UIBus.CloseAllPanels()
		pcall(function() if limited().IsOpen() then limited().Close() end end)
	end

	function do_.screen() return string.format("window %dx%d", camera.ViewportSize.X, camera.ViewportSize.Y) end
	function do_.play()
		if player:GetAttribute("MenuPlayed") == true then return true end
		assert(waitFor(15, function() return player:GetAttribute("AutoPlay") ~= nil end), "the title never got ready (no AutoPlay)")
		task.wait(1)
		if player:GetAttribute("MenuPlayed") ~= true then player:SetAttribute("PlayPressed", true) end -- (what the PLAY button does)
		assert(waitFor(9, function() return player:GetAttribute("MenuPlayed") == true end), "not in the game 9 s after PLAY")
		task.wait(2)
		return true
	end
	function do_.calm()
		return workspace.CurrentCamera.CameraType == Enum.CameraType.Custom and not UIBus.MomentOn()
	end
	function do_.reset(last: boolean?)
		player:SetAttribute("AutoLiftOn", nil)
		if last then player:SetAttribute("Pass_AutoLift", nil) end
		shut()
		waitFor(1.5, function() return player:GetAttribute("WindowOpen") ~= true and do_.calm() end)
		if workspace.CurrentCamera.CameraType ~= Enum.CameraType.Custom and not UIBus.MomentOn() then workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end
		return true
	end
	function do_.auto(on: boolean)
		player:SetAttribute("Pass_AutoLift", true)
		player:SetAttribute("AutoLiftOn", on)
		return true
	end
	function do_.reps()
		local d = require(Shared.ClientData).Get()
		return { reps = (d.stats and d.stats.totalReps) or 0 }
	end
	function do_.grow()
		task.spawn(function() require(Shared.VFX.GrowthFX).Play({ onGrow = function() Remotes.PlayerAction:FireServer("GrowthSpurt") end }) end)
		return true
	end
	local machinesText = ""
	function do_.machines() return machinesText end
	function do_.doctor(groups, opts)
		opts.only = groups
		local text = require(holder.GymArcDoctorClient).Run(opts)
		if groups[1] == "machines" then machinesText = string.match(text, "(%d+ of %d+ answer, %d+ dead, %d+ busy)") or "" end
		return text
	end

	local openers = {}
	function openers.bus(name, arg) assert(UIBus[name], "no UIBus." .. name) UIBus[name]:Fire(arg) end
	function openers.call(name) assert(UIBus[name], "no UIBus." .. name) UIBus[name]() end
	function openers.profile() UIBus.OpenProfile:Fire(player.UserId) end
	function openers.limited(key) assert(limited().Open(key), "LimitedShop.Open said no") end
	function openers.ladder()
		local s = player.PlayerScripts:FindFirstChild("ArmLadderClient", true)
		assert(s and s:FindFirstChild("OpenArmLadder"), "no OpenArmLadder"):Fire()
	end
	-- open -> on the screen with something drawn -> shut again. nil = good, else why not
	function do_.window(how: string, name: string?, screen: string?, arg: string?)
		local before = kitOpen()
		local ok, err = pcall(openers[how], name, arg)
		if not ok then return { why = "opening threw: " .. tostring(err) } end
		local g = waitFor(3, function()
			if screen then
				local s = gui:FindFirstChild(screen)
				return if s and s.Enabled and #drawn(s) >= 5 then s else nil
			end
			for s in pairs(kitOpen()) do if not before[s] and #drawn(s) >= 5 then return s end end
			return nil
		end)
		if not g then
			local s = screen and gui:FindFirstChild(screen)
			return { why = "not open 3 s after it was asked for" .. (if s then string.format(" (Enabled %s, %d things drawn, want 5)", tostring(s.Enabled), #drawn(s)) else "") }
		end
		task.wait(0.3)
		local n = 0
		for _, x in ipairs(drawn(g)) do if inside(x) then n += 1 end end
		if n < 5 then return { why = "open, but only " .. n .. " things on the screen" } end
		shut()
		if not waitFor(2, function() return not g.Enabled or #drawn(g) == 0 end) then return { why = "does not close (" .. g.Name .. ")" } end
		return { screen = g.Name }
	end

	-- prices against Roblox's own answer, chances against 100 %
	local asked = {}
	local function realPrice(key: string): number?
		if asked[key] ~= nil then return asked[key] or nil end
		local M = require(Shared.Config.Monetization)
		local pass, product = M.PassByKey and M.PassByKey[key], M.ProductByKey and M.ProductByKey[key]
		local item = pass or product
		if not item or not item.id then return nil end
		local ok, info = pcall(function()
			return game:GetService("MarketplaceService"):GetProductInfo(item.id, if pass then Enum.InfoType.GamePass else Enum.InfoType.Product)
		end)
		asked[key] = if ok and info and type(info.PriceInRobux) == "number" then info.PriceInRobux else false
		return asked[key] or nil
	end
	function do_.shop(label: string)
		local fails, passes, prices, chances = {}, 0, 0, 0
		local function bad(text: string) table.insert(fails, label .. " " .. text) end
		for _, tab in ipairs({ "Passes", "Boosts", "Bundles", "Auras" }) do
			UIBus.OpenShop:Fire(tab)
			local store = waitFor(3, function() local s = gui:FindFirstChild("Store") return if s and s.Enabled and #drawn(s) >= 5 then s else nil end)
			if not store then bad("Shop " .. tab .. ": does not open") continue end
			task.wait(0.5)
			local jobs = 0
			for _, buy in ipairs(store:GetDescendants()) do
				if buy.Name ~= "Buy" or not buy:IsA("GuiObject") then continue end
				local card, key = buy.Parent, nil
				while card and card ~= store and not key do
					local M = require(Shared.Config.Monetization)
					if (M.PassByKey and M.PassByKey[card.Name]) or (M.ProductByKey and M.ProductByKey[card.Name]) then key = card.Name end
					card = card.Parent
				end
				local word = nil
				for _, x in ipairs(drawn(buy)) do if x:IsA("TextLabel") or x:IsA("TextButton") then word = x break end end
				if not key or not word then continue end
				jobs += 1
				task.spawn(function()
					local want = realPrice(key)
					local digits = string.gsub(word.Text, "[^%d]", "")
					if want and digits ~= "" then
						prices += 1
						if tonumber(digits) ~= want then bad(string.format("Shop %s: %s shows \"%s\" | Roblox's price is %d", tab, key, word.Text, want)) else passes += 1 end
					elseif want and digits == "" and string.lower(word.Text) ~= "buy" and not string.find(word.Text, "%.%.%.") then
						bad(string.format("Shop %s: %s shows \"%s\" | no price", tab, key, word.Text))
					end
					if not word.TextScaled and not word.TextFits then bad(string.format("Shop %s: the price of %s does not fit its button", tab, key)) end
					jobs -= 1
				end)
			end
			waitFor(6, function() return jobs == 0 end)
		end
		shut()
		task.wait(0.4)
		for _, w in ipairs({ { "Trainers", "OpenAgency", 8 }, { "AuraRoll", "OpenAuraRoll", 4 } }) do
			UIBus[w[2]]:Fire()
			local s = waitFor(3, function() local x = gui:FindFirstChild(w[1]) return if x and x.Enabled and #drawn(x) >= 5 then x else nil end)
			if not s then bad(w[1] .. ": does not open") continue end
			task.wait(0.8)
			local seen, sum, hidden = 0, 0, 0
			local odds = s:FindFirstChild("Odds", true) or s
			for _, x in ipairs(drawn(odds)) do
				local number = (x:IsA("TextLabel") or x:IsA("TextButton")) and string.match(x.Text, "^([%d%.]+)%%")
				if not number then continue end
				seen += 1
				sum += tonumber(number) or 0
				if not inside(x) or x.AbsoluteSize.Y < 7 then hidden += 1 end
			end
			chances += seen
			if seen < w[3] then bad(string.format("%s: %d chances to read | want %d or more", w[1], seen, w[3])) else passes += 1 end
			if hidden > 0 then bad(string.format("%s: %d of %d chances are cut off or too small", w[1], hidden, seen)) end
			if w[1] == "Trainers" and seen >= w[3] and math.abs(sum - 100) > 0.6 then bad(string.format("Trainers: the chances add up to %.2f %% | want 100", sum)) end
			shut()
			task.wait(0.4)
		end
		return { fails = fails, passes = passes, prices = prices, chances = chances }
	end

	function do_.arm()
		local remote = Remotes:WaitForChild("ArmWrestle")
		local fails, states, result = {}, {}, nil
		local c = remote.OnClientEvent:Connect(function(kind, info)
			if kind ~= "State" or type(info) ~= "table" then return end
			states[info.state] = true
			if info.state == "result" then result = info end
		end)
		task.wait(1)
		remote:FireServer("Npc", "Ladder1")
		if not waitFor(14, function() return states.live end) then table.insert(fails, "the match never starts after picking the first opponent") end
		local screen = gui:FindFirstChild("ArmWrestle")
		if states.live and not (screen and screen.Enabled and #drawn(screen) > 0) then table.insert(fails, "the match runs, but nothing is drawn (ArmWrestle)") end
		local t0, taps = os.clock(), 0
		while states.live and not result and os.clock() - t0 < 25 do
			remote:FireServer("Tap")
			taps += 1
			task.wait(0.13)
		end
		c:Disconnect()
		if states.live and not result then table.insert(fails, "no result after 25 s and " .. taps .. " taps") end
		if result and not result.won then table.insert(fails, "lost against the first opponent with " .. taps .. " taps") end
		task.wait(2)
		remote:FireServer("Leave")
		local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if h then h.Sit = false h:ChangeState(Enum.HumanoidStateType.Jumping) end
		task.wait(1)
		if h and h.SeatPart then table.insert(fails, "still on the stool after leaving") end
		return { fails = fails, note = "match " .. (if result then (if result.won then "won" else "lost") else "not finished") .. " with " .. taps .. " taps, left the table" }
	end

	local asks = holder.Ask.OnClientEvent:Connect(function(id: number, what: string, ...)
		local ok, value = pcall(do_[what] or function() error("no such question: " .. what) end, ...)
		holder.Answer:FireServer(id, ok, value)
	end)
	holder.AttributeChanged:Connect(function()
		if holder:GetAttribute("Stop") then asks:Disconnect() watch:Disconnect() end
	end)
end

return Check
