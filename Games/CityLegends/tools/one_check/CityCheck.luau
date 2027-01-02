--[[ CityCheck (Myanmar City, 26 Dec 2026): the one-button check. Two tool calls, sent together; nobody has to press Play:
  1. execute_luau, Edit:
       local f = game:GetService("InsertService"):LoadAsset(ASSET):FindFirstChild("CityCheck", true)      (ASSET: city_check.py prints this line)
       return loadstring(f.Source)().Go(f.Parent, "SHORT")          (or "FULL")
  2. python tools/one_check/city_check.py          waits, runs the offline tests beside it, prints one table of PASS / FAIL
SHORT (3 min at most) = after every job. FULL (12 min at most) = before a publish.
What happens: the place is looked at as it is (store name, leftovers), then switched to a save store of its own. A new player joins, picks
a car, plays the first drive to the delivery, buys with a test receipt, opens and closes every screen with its own buttons, and the save is
written, let go and loaded again as for a leave and a join. FULL goes on with three more visits: a real second join (the save, crates, the
chauffeur, robbery, arrest, jail), one as a weak phone in Burmese, one on a PC with the turning glass windows (every screen again in both).
At the end every changed script is put back and compared.
One start and stop of a Play costs 58 s on this PC (the map is big): that is why SHORT has one visit.
It plays what players get: a feature that is on in Studio only (Config: On = ...IsStudio()) is OFF for the run, as in the live game.
To test such a feature: Go(f.Parent, "SHORT", { studio = true }). (26 Dec: every check had the guns on, the live game has them off.)
A press is real as far as the button's own code: for the run every `.Activated:Connect(` listens to the attribute CityTap instead (a
script can't make a real click). A button that is hidden, off the screen or under something else is NOT pressed: that is a fault.
A FAIL you did not expect: read the measured value first, then correct the game, or, if a player would see no fault, KNOWN / the limit here.
If a run was cut off (Studio closed): Go(f.Parent, "SHORT", { force = true }) puts everything back first; or call Off(). A second Go() while
one is running is refused: it would put the live store back under the running one.
Proof that it catches faults: Plants.luau, Go(f.Parent, "SHORT", { plant = "short" }). ]]
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local SSS = game:GetService("ServerScriptService")
local SP = game:GetService("StarterPlayer")
local LogService = game:GetService("LogService")
local HttpService = game:GetService("HttpService")

local Check = {}
Check.VERSION = "21"
Check.LIMIT = { SHORT = 180, FULL = 720 }
local LIVE = "CityLegends_v1"
local STORE_LINE = 'PlayerData.storeName = "' .. LIVE .. '"'
local ONLY_STUDIO, AS_LIVE = '= game:GetService("RunService"):IsStudio()', "= false" -- (1 Jan 2027: every switch, not only the guns': the new ATM robbery was tested, not the one players have)
local OLD_TAP, NEW_TAP = ".Activated:Connect(", ':GetAttributeChangedSignal("CityTap"):Connect('
local KEEP, WIRE = "_CityKeep", "_CityWire"

-- looked at and no fault for a player. { row, words that must all be in the line (| between them), why }
Check.KNOWN = {} :: { { string } }

local function known(row: string, line: string): boolean
	for _, k in Check.KNOWN do
		if k[1] == row then
			local all = true
			for _, w in string.split(k[2], "|") do all = all and string.find(line, w, 1, true) ~= nil end
			if all then return true end
		end
	end
	return false
end

-- one row of the table. fn(b): b.want(ok, words) / b.fail(words) / b.note(words). A hang or an error is a FAIL and the rest goes on
function Check.block(name: string, limit: number, fn)
	local row = { name = name, status = "PASS", note = "", fails = {}, secs = 0, checks = 0 }
	local b = { row = row, limit = limit }
	function b.fail(text: string) if not known(name, text) and #row.fails < 40 then table.insert(row.fails, string.sub(text, 1, 260)) end end
	function b.want(ok: any, text: string) row.checks += 1 if not ok then b.fail(text) end return ok end
	function b.note(text: string) row.note = if row.note == "" then text else row.note .. ", " .. text end
	local done, t0 = false, os.clock()
	local thread = task.spawn(function()
		local ok, err = pcall(fn, b)
		if not ok then b.fail("stopped: " .. tostring(err)) end
		done = true
	end)
	while not done and os.clock() - t0 < limit do task.wait(0.05) end
	if not done then
		pcall(task.cancel, thread)
		b.fail("hung: not done after " .. limit .. " s" .. (if b.at then " (at " .. b.at .. ")" else ""))
	end
	row.secs = math.floor(os.clock() - t0 + 0.5)
	if #row.fails > 0 then row.status = "FAIL" end
	return row
end

------------------------------------------------------------------------ Edit
local function sides() return { client = SP.StarterPlayerScripts.Client, server = SSS.Server, shared = RS.Shared } end
local function scripts()
	local o = {}
	for side, r in sides() do
		for _, d in r:GetDescendants() do
			if d:IsA("LuaSourceContainer") then
				local p, x = d.Name, d.Parent
				while x ~= r do p, x = x.Name .. "/" .. p, x.Parent end
				table.insert(o, { name = side .. "/" .. p, s = d })
			end
		end
	end
	table.sort(o, function(a, b) return a.name < b.name end)
	return o
end
Check.scripts = scripts
local function find(name: string)
	for _, e in scripts() do if e.name == name then return e.s end end
	return nil
end
local function say(what: string, text: string) print("[CityCheck] " .. what .. " " .. text) end
local function sayRow(row)
	for i, f in row.fails do if #f > 120 then row.fails[i] = (f:sub(1, 120):gsub("[\128-\255]+$", "")) end end -- (Studio's log cuts a line at 1,000 letters)
	if #row.fails > 6 then row.fails = { table.unpack(row.fails, 1, 6) } end
	say("ROW", HttpService:JSONEncode(row))
end

-- what must be true of the place before a save or a publish
local MAY_STAND = { CustomsBay = true, MeetSpot = true }
local MAY_NAME = { _ServerTmp = true }
function Check.place(b)
	local pd = SSS.Server.PlayerData.Source
	b.want(string.find(pd, STORE_LINE, 1, true), "the save store is not " .. LIVE .. ": " .. tostring(string.match(pd, "PlayerData%.storeName = [^\n]*")))
	b.want(string.find(RS.Shared.Config.Source, "StudioUnlockAll = true", 1, true), "Config: StudioUnlockAll is not true (left from a test)")
	b.want(HttpService.HttpEnabled == false, "HttpEnabled is on")
	for k, v in workspace:GetAttributes() do b.want(MAY_STAND[k], "workspace attribute left: " .. k .. " = " .. tostring(v)) end
	for _, r in { workspace, RS, SS, SSS, game:GetService("ReplicatedFirst"), SP.StarterPlayerScripts, game:GetService("StarterGui"), game:GetService("Lighting") } do
		for _, d in r:GetChildren() do b.want(string.sub(d.Name, 1, 1) ~= "_" or MAY_NAME[d.Name], "left from a test: " .. d:GetFullName()) end
	end
	-- (1 Jan 2027) old map pieces kept for an undo make the place too big to save
	for _, d in SS:GetChildren() do
		b.want(not (string.find(d.Name, "Old%d*$") or string.find(d.Name, "Hold%d*$") or string.find(d.Name, "Holding$")), "old pieces left in ServerStorage: " .. d.Name)
	end
	for _, d in game:GetService("MaterialService"):GetDescendants() do
		if d:IsA("MaterialVariant") then b.want(not string.find(d.Name, "^Tw?_"), "test material left: " .. d.Name) end
	end
	local L = game:GetService("Lighting")
	b.want(math.abs(L.ClockTime - 14) < 0.02, "Lighting.ClockTime is " .. L.ClockTime .. ", not 14")
	b.want(L.GlobalShadows, "GlobalShadows is off")
	b.want(workspace.StreamingEnabled and workspace.StreamingTargetRadius == 2048, "streaming radius is " .. workspace.StreamingTargetRadius .. ", not 2048")
	for _, e in scripts() do
		local n = #e.s.Source
		b.want(n < 199000, e.name .. " has " .. n .. " letters: Studio refuses 200,000")
		if string.find(e.s.Source, "CityLegends_test", 1, true) or string.find(e.s.Source, "CityLegends_check", 1, true) or string.find(e.s.Source, '"CityTap"', 1, true) or string.find(e.s.Source, '"CLtest_', 1, true) then b.fail("test code left in " .. e.name) end
	end
end

local function ck(text: string): (number, number)
	local s, h = string.gsub(text, "\r\n", "\n"), 0
	for k = 1, #s, 64 do
		for _, c in { string.byte(s, k, k + 63) } do h = (h * 31 + c) % 2147483647 end
	end
	return #s, h
end
local function sums()
	local line = {}
	for i, e in scripts() do
		local n, h = ck(e.s.Source)
		table.insert(line, e.name .. " " .. n .. " " .. h)
		if #line == 12 then say("SUMS", table.concat(line, ";")) line = {} end
		if i % 20 == 0 then task.wait() end
	end
	if #line > 0 then say("SUMS", table.concat(line, ";")) end
end

-- a script's first text is kept in the place (not only in memory: a crash must not lose it)
local function keep(e): Instance
	local f = SS:FindFirstChild(KEEP) or Instance.new("Folder")
	f.Name = KEEP
	f.Parent = SS
	for _, c in f:GetChildren() do if c:GetAttribute("Path") == e.name then return c end end
	local c = Instance.new("ModuleScript")
	c.Name = string.gsub(e.name, "/", ".")
	c:SetAttribute("Path", e.name)
	c.Source = e.s.Source
	c.Parent = f
	return c
end
local function swap(e, old: string, new: string): number
	local parts = string.split(e.s.Source, old)
	if #parts < 2 then return 0 end
	local c = keep(e)
	e.s.Source = table.concat(parts, new)
	c:SetAttribute("Test", select(2, ck(e.s.Source)))
	return #parts - 1
end

-- everything as it was: how many scripts were put back, and which were left alone because someone else changed them meanwhile
function Check.Off(): (number, { string })
	local f, back, left = SS:FindFirstChild(KEEP), 0, {}
	for _, c in f and f:GetChildren() or {} do
		local s = find(c:GetAttribute("Path"))
		if not s then table.insert(left, c:GetAttribute("Path") .. " is gone")
		elseif s.Source ~= c.Source then
			if select(2, ck(s.Source)) == c:GetAttribute("Test") then
				s.Source = c.Source
				assert(s.Source == c.Source, "could not put back " .. c.Name)
				back += 1
			else -- (their work stays, the test's own words go out)
				local t = table.concat(string.split(s.Source, NEW_TAP), OLD_TAP)
				t = table.concat(string.split(t, '"CLtest_'), '"CL_')
				t = string.gsub(t, 'PlayerData%.storeName = if [^\n]-else "' .. LIVE .. '"', function() return STORE_LINE end)
				if c:GetAttribute("Path") == "shared/Config" then t = string.gsub(t, "StudioUnlockAll = false", "StudioUnlockAll = true") end
				s.Source = t
				table.insert(left, c:GetAttribute("Path") .. " was changed by someone during the check: their text stays, only the test's words are out. Compare it with src/")
			end
		end
	end
	for _, o in { f or false, RS:FindFirstChild(WIRE) or false, RS:FindFirstChild("_CityCheck") or false, RS:FindFirstChild("_PlayKit") or false,
		SSS:FindFirstChild("_CityCheckServer") or false, SP.StarterPlayerScripts:FindFirstChild("_CityCheckClient") or false } do
		if o then o:Destroy() end
	end
	for _, k in { "FlatUi", "PreviewPhone", "TestLowEnd", "PreviewRain", "TestCop", "CityGo", "FirstCellOff" } do workspace:SetAttribute(k, nil) end
	return back, left
end

-- kit: the folder this module came in (CityCheck, PlayKit, Plants). opts.plant = a list of Plants.luau, or one plant's name
function Check.Go(kit: Folder, mode: string, opts: any): string
	opts = opts or {}
	assert(Check.LIMIT[mode], "SHORT or FULL")
	assert(game:GetService("RunService"):IsEdit(), "stop the Play first")
	local going = SS:FindFirstChild(KEEP)
	if going and os.time() < (going:GetAttribute("Until") or 0) and not opts.force then
		return "NOT started: a check is still going (or was cut off: then { force = true })"
	end
	local id, cut = os.time(), going ~= nil
	local left = if cut then select(2, Check.Off()) else {}
	local lock = Instance.new("Folder")
	lock.Name = KEEP
	lock:SetAttribute("Until", id + Check.LIMIT[mode] + 200)
	lock.Parent = SS
	task.spawn(function()
		say("BEGIN", id .. " " .. mode .. " v" .. Check.VERSION .. (if opts.plant then " planted=" .. tostring(opts.plant) else ""))
		local ok, err = pcall(function() Check.run(kit, mode, opts, id, cut, left) end)
		if not ok then
			sayRow({ name = "check", status = "FAIL", note = "", secs = 0, checks = 1, fails = { "the check itself stopped: " .. tostring(err) } })
			local fine, why = pcall(Check.Off)
			if not fine then sayRow({ name = "put back", status = "FAIL", note = "", secs = 0, checks = 1, fails = { tostring(why) } }) end
		end
		say("END", tostring(id))
	end)
	return "started " .. id
end

function Check.run(kit: Folder, mode: string, opts: any, id: number, cut: boolean, left: { string })
	local STS = game:GetService("StudioTestService")
	-- the faults on purpose. A place fault goes in before the look at the place
	local plants = {}
	if opts.plant then
		local P = loadstring((kit:FindFirstChild("Plants") :: ModuleScript).Source)()
		for _, name in P.lists[opts.plant] or { opts.plant } do
			local f = assert(P.faults[name], "no fault named " .. name)
			table.insert(plants, f)
			say("PLANT", HttpService:JSONEncode({ name = name, row = f.row, says = f.says }))
		end
	end
	for _, p in plants do if p.place then p.place() end end
	sayRow(Check.block("place", 30, function(b)
		if cut then b.note("a run that was cut off is put back") end
		for _, l in left do b.fail(l) end
		MAY_NAME[KEEP] = true -- (this run's own lock)
		Check.place(b)
		MAY_NAME[KEEP] = nil
		-- (2 Jan: building The Central's outside again had put the painted shop windows back before its real rooms)
		local central = workspace:FindFirstChild("Central31", true)
		if central then
			for name, id in { GLA = "120488207803616", SGN = "97647909410716" } do
				local m = central:FindFirstChild(name)
				b.want(m and string.find(m.MeshId, id, 1, true), "The Central: " .. name .. " is the closed shell, its rooms can't be seen from the street")
			end
		end
		-- (2 Jan: the copy with opening doors had lost pictures in nine cars: bare white plastic in the SVJ's cabin)
		local CM = game.ReplicatedStorage.CarModels
		for _, twin in CM:GetChildren() do
			local base = CM:FindFirstChild((string.gsub(twin.Name, "@doors$", "")))
			if not base or base == twin then continue end
			local wears = {}
			for _, d in base:GetDescendants() do if d:IsA("MeshPart") and d.TextureID ~= "" and d.MaterialVariant == "" then wears[d.Name] = true end end
			for _, d in twin:GetDescendants() do
				if d:IsA("MeshPart") and wears[d.Name] and d.TextureID == "" and d.MaterialVariant == "" and not string.find(d.Name, "SeeThrough") and not d:FindFirstChildOfClass("SurfaceAppearance") then
					local hex = d.Color:ToHex()
					b.want(hex ~= "ffffff" and hex ~= "a3a2a5", twin.Name .. "." .. d.Name .. " lost its picture")
				end
			end
		end
	end))
	for _, p in plants do if p.undo then p.undo() end end
	local before = {}
	for _, e in scripts() do before[e.name] = e.s.Source end
	sums()

	-- test mode
	local all, store = scripts(), "CityLegends_check_" .. id
	for _, e in all do
		-- (only in Studio: published by accident, the game would still use the real saves)
		if e.name == "server/PlayerData" then assert(swap(e, STORE_LINE, 'PlayerData.storeName = if game:GetService("RunService"):IsStudio() then "' .. store .. '" else "' .. LIVE .. '"') == 1, "no store line in PlayerData") end
		if e.name == "server/Challenges" then assert(swap(e, '"CL_', '"CLtest_') > 0, "no leaderboard names in Challenges") end
		if e.name == "shared/Config" then
			assert(swap(e, "StudioUnlockAll = true", "StudioUnlockAll = false") == 1, "no StudioUnlockAll in Config")
			if not opts.studio then say("LIVE", swap(e, ONLY_STUDIO, AS_LIVE) .. " Studio-only features off") end
		end
	end
	for _, p in plants do
		if p.script then
			local e = nil
			for _, x in all do if x.name == p.script then e = x end end
			assert(e and swap(e, p.old, p.new) > 0, "the planted fault finds no place in " .. p.script)
		end
	end
	for _, e in all do if string.sub(e.name, 1, 7) == "client/" then swap(e, OLD_TAP, NEW_TAP) end end
	workspace:SetAttribute("FlatUi", true)
	workspace:SetAttribute("PreviewPhone", true)
	workspace:SetAttribute("PreviewRain", false)
	local wire = Instance.new("Folder")
	wire.Name = WIRE
	for _, n in { "Ask", "Answer", "Errors" } do
		local r = Instance.new("RemoteEvent")
		r.Name, r.Parent = n, wire
	end
	Instance.new("BindableFunction", wire).Name = "Local"
	wire.Parent = RS
	for name, from in { _CityCheck = "CityCheck", _PlayKit = "PlayKit" } do
		local m = Instance.new("ModuleScript")
		m.Name, m.Source, m.Parent = name, (kit:FindFirstChild(from) :: ModuleScript).Source, RS
	end
	local sv = Instance.new("Script")
	sv.Name, sv.Source, sv.Parent = "_CityCheckServer", 'require(game:GetService("ReplicatedStorage"):WaitForChild("_CityCheck")).Server()', SSS
	local cl = Instance.new("LocalScript")
	cl.Name, cl.Source, cl.Parent = "_CityCheckClient", 'require(game:GetService("ReplicatedStorage"):WaitForChild("_CityCheck")).Client()', SP.StarterPlayerScripts

	local started = os.clock()
	local function play(n: number, args: any): any
		args.city, args.run, args.mode, args.only, args.hold = true, n, mode, opts.only, opts.hold
		args.limit = if opts.hold then opts.hold else math.max(20, (if mode == "SHORT" then 210 else Check.LIMIT.FULL - 20) - (os.clock() - started)) -- (210: a slow PC needs up to 70 s for the player's side alone)
		assert(string.find(SSS.Server.PlayerData.Source, store, 1, true), "the test store is gone from PlayerData: no Play on the real saves")
		local got, ok, err = nil, false, nil
		for _ = 1, 10 do
			ok, err = pcall(function() got = STS:ExecutePlayModeAsync(args) end)
			if ok then break end
			task.wait(1)
		end
		if type(got) ~= "table" then
			sayRow({ name = "visit " .. n, status = "FAIL", note = "", secs = 0, checks = 1, fails = { "the Play gave no answer: " .. tostring(if ok then "it was stopped by hand" else err) } })
			return nil
		end
		for _, row in got.rows do sayRow(row) end
		task.wait(0.5)
		return got
	end
	workspace:SetAttribute("FirstCellOff", true) -- (27 Dec: a first visit starts in the prison cell; this check drives. The cell has its own test, tools/round)
	local first = play(1, {})
	if first and mode == "FULL" then
		local second = play(2, { want = first.want })
		workspace:SetAttribute("TestLowEnd", true)
		workspace:SetAttribute("FlatUi", nil) -- (the turning glass, as players have it)
		play(3, { want = second and second.want })
		for _, k in { "TestLowEnd", "PreviewPhone" } do workspace:SetAttribute(k, nil) end
		play(4, {})
	end

	sayRow(Check.block("put back", 40, function(b)
		local back, left = Check.Off()
		b.note(back .. " scripts")
		for _, l in left do b.fail(l) end
		local n = 0
		local twice = {}
		for _, e in scripts() do
			b.want(not twice[e.name], "two scripts with the name " .. e.name .. ": delete the one that is not in src/")
			twice[e.name] = true
		end
		for _, e in scripts() do
			n += 1
			b.want(before[e.name] == e.s.Source, e.name .. " is not as it was before the check")
		end
		for name in before do n -= 1 end
		b.want(n == 0, "scripts appeared or went away")
		Check.place(b)
	end))
end

------------------------------------------------------------------------ both sides, in the Play
local function waitFor(limit: number, fn): any
	local t0 = os.clock()
	while os.clock() - t0 < limit do
		local got = fn()
		if got then return got end
		task.wait(0.05)
	end
	return fn()
end
-- a line in the Output that means something broke: a script error, or a part of the game that says it failed
local function broke(text: string, kind: Enum.MessageType): boolean
	if string.find(text, "_CityCheck", 1, true) and not string.find(text, "Client.", 1, true) then return kind == Enum.MessageType.MessageError end
	if kind == Enum.MessageType.MessageError then return string.find(text, ":%d+:") ~= nil end
	return kind == Enum.MessageType.MessageWarning and string.find(text, "^%[C%a+%]") ~= nil and (string.find(text, "failed", 1, true) ~= nil or string.find(text, ":%d+:") ~= nil)
end

------------------------------------------------------------------------ the server half
function Check.Server()
	local STS = game:GetService("StudioTestService")
	local args = STS:GetTestArgs()
	if type(args) ~= "table" or not args.city then return end -- (a Play started by hand)
	local wire = RS:WaitForChild(WIRE)
	local started, rows, now = os.clock(), {}, "start"
	local errors, order = {}, {}
	local function note(side: string, text: string)
		local key = side .. string.gsub(text, "%d+%.%d+", "#")
		if errors[key] then errors[key].n += 1 return end
		errors[key] = { side = side, text = string.gsub(text, "%s+", " "), n = 1, at = now }
		table.insert(order, errors[key])
	end
	for _, e in LogService:GetLogHistory() do
		if e.timestamp >= os.time() - workspace.DistributedGameTime - 4 and broke(e.message, e.messageType) then note("server", e.message) end
	end
	LogService.MessageOut:Connect(function(text, kind) if broke(text, kind) then note("server", text) end end)
	wire.Errors.OnServerEvent:Connect(function(_, text) note("client", tostring(text)) end)
	local want, over = nil, false
	local function finish()
		if over then return end
		over = true
		table.insert(rows, Check.block("errors " .. args.run, 5, function(b)
			b.row.checks = 1
			for _, e in order do b.fail(string.format("%s, at %s, %dx: %s", e.side, e.at, e.n, e.text)) end
		end))
		STS:EndTest({ rows = rows, want = want })
	end
	task.delay(args.limit, function()
		if over then return end
		table.insert(rows, { name = "time " .. args.run, status = "FAIL", note = "", secs = math.floor(os.clock() - started), checks = 1, fails = { "out of time at: " .. now } })
		finish()
	end)

	local answers, nextId = {}, 0
	wire.Answer.OnServerEvent:Connect(function(_, id, ok, value) answers[id] = { ok, value } end)
	local player: Player = nil :: any
	-- the client half does something and answers; no answer in time or an error there = an error here
	local function ask(limit: number, what: string, ...): any
		nextId += 1
		local id, t0 = nextId, os.clock()
		wire.Ask:FireClient(player, id, what, ...)
		while not answers[id] and os.clock() - t0 < limit do task.wait() end
		local got = answers[id]
		if not got then error("no answer to \"" .. what .. "\" in " .. limit .. " s", 0) end
		if not got[1] then error(tostring(got[2]), 0) end
		return got[2]
	end
	local function block(name: string, limit: number, fn)
		if over or (args.only and not table.find(args.only, name)) then return end
		now = name
		local row = Check.block(name, limit, fn)
		if not over then table.insert(rows, row) end
		return row
	end
	local PlayerData = require(SSS.Server.PlayerData) :: any
	local function data() return PlayerData.get(player) end
	local function list(set) local o = {} for k, v in set do if v then table.insert(o, tostring(k)) end end table.sort(o) return table.concat(o, ",") end
	-- everything in the save, flat: { ["Settings.Lang"] = "en", ... }
	local MOVES = { LastSeen = true, Away = true, IsNew = true, Loaded = true, DriveSeconds = true, FreeFill = true, FreeService = true }
	local function snapshot(): { [string]: string }
		local o = {}
		local function walk(path: string, v: any)
			if type(v) == "table" then for k, x in v do walk(path .. "." .. tostring(k), x) end
			elseif type(v) == "number" then o[path] = string.format("%.6g", v)
			elseif type(v) == "string" or type(v) == "boolean" then o[path] = tostring(v) end
		end
		for k, v in data() do if not MOVES[k] then walk(k, v) end end
		return o
	end
	-- one of everything a player can own, so that a lost field shows (this store is thrown away)
	local function fill()
		local d, Cars, Config = data(), require(RS.Shared.Cars) :: any, require(RS.Shared.Config) :: any
		local id = nil
		for _, c in Cars.List do if not d.Owned[c.Id] then id = c.Id break end end
		d.Owned[id], d.CarLevels[id], d.CarXP[id], d.CarCP[id] = true, 3, 20, 2
		d.Penthouses[Config.Towers.List[1].id] = true
		local Parts, Stats = require(RS.Shared.PartData).Parts, require(RS.Shared.CarStats) :: any
		local names = {}
		for pid in Parts do if Stats.partAllowed(id, pid) then table.insert(names, pid) end end
		table.sort(names)
		d.CarParts[id], d.PartBag[names[2]] = { [Parts[names[1]].slot] = names[1] }, { 2 }
		local house = next(Config.Houses.ById)
		d.Houses[house], d.HouseExtraBays[house] = true, 1
		d.Trailers[Config.Towing.Trailer.Id] = true
		d.Chauffeur[next(Config.Chauffeur.Fleet)] = true
		local gold = Config.Luxe.Items[1]
		d.Luxe = { vip = 0, items = { [gold.id] = true }, worn = { [gold.slot] = gold.id } }
		for _, k in { "Customs", "Crates", "Plates", "Market" } do d[k].CityCheck = { n = 7 } end
	end
	-- "text\n" lines the client found wrong
	local function take(b, faults: any) for _, f in faults or {} do b.fail(f) end end

	block("load " .. args.run, 130, function(b)
		b.at = "waiting for the player"
		player = Players:GetPlayers()[1] or Players.PlayerAdded:Wait()
		b.at = "waiting for the save"
		b.want(waitFor(20, function() local d = data() return d and d.Loaded end), "the save never loaded")
		b.at = "waiting for the main menu"
		local r = ask(110, "load")
		if not b.want(r.up, "the main menu never came") then return end
		-- (from the moment the player's own side began: before it Studio loads that side, 5 to 70 s, only the PC)
		b.note(string.format("menu after %.0f s", r.mine))
		b.want(r.mine < 25, string.format("the main menu came after %.0f s (limit 25)", r.mine))
		b.want((r.first == true) == (args.run == 1), if args.run == 1 then "a new player is not asked for the language" else "a player who comes back is asked for the language again")
	end)
	if not player or not data() then return finish() end

	-- away: after a real leave and join the game may already have given something (a goal, play time): more is fine, less is a loss
	local function compare(b, was, away: boolean?)
		local got, n = snapshot(), 0
		-- (points with a fraction are saved rounded down: less than 1 is not a loss)
		local RUNS = { ["Rewards.PlaySecs"] = true } -- (a clock: it runs on between the two looks)
		local function same(x, y, k)
			local g, v = tonumber(x), tonumber(y)
			-- (27 Dec: a level reached while joining starts the points of the next level at 0 again: only fine when the level did go up)
			if away and k == "XP" and (tonumber(got.Level) or 0) > (tonumber(was.Level) or 0) then return g ~= nil and g >= 0 end
			return x == y or (g and v and (math.abs(g - v) < 1 or ((away or RUNS[k]) and g > v)))
		end
		for k, v in was do n += 1 b.want(same(got[k], v, k), string.format("%s was %s, after the rejoin %s", k, v, tostring(got[k]))) end
		if away then b.want((tonumber(got.Cash) or 0) - (tonumber(was.Cash) or 0) <= 40000, string.format("cash was %s, after the rejoin %s: too much more", was.Cash, got.Cash)) end -- (1 Jan: 20,000 -> 40,000: the goals "second car" and "three cars" pay 25,000, and "fill" gives the cars)
		for k, v in got do b.want(away or was[k] ~= nil or tostring(v) == "false", string.format("%s was not there, after the rejoin %s", k, v)) end
		b.want(n > 30, "only " .. n .. " values in the save: nothing to compare")
		local d = data()
		b.note(string.format("%d values, $%d, level %d", n, d.Cash, d.Level))
	end
	local function screens(b)
		local r = ask(b.limit - 3, "screens", args.run == 3)
		b.row.checks += r.n
		b.note(r.ok .. " of " .. r.n .. " open and close")
		say("SEEN", r.seen)
		take(b, r.faults)
	end
	if args.run == 1 then
		block("first drive", 100, function(b)
			-- (what the delivery itself pays: level-ups and goals pay too, at the same moment)
			local paid, addCash = 0, PlayerData.addCash
			PlayerData.addCash = function(p, n, ...)
				if n > 0 and string.find(debug.info(2, "s"), "Activities", 1, true) then paid += n end
				return addCash(p, n, ...)
			end
			b.at = "language and first car"
			local r = ask(45, "newPlayer", "en")
			b.want(data().Claimed ~= false and next(data().Owned), "the first car is not in the save")
			b.want(r.secs < 20, string.format("the first car was on the road %.0f s after the tap (limit 20)", r.secs))
			b.note(string.format("car %.0f s after the tap", r.secs))
			b.at = "driving"
			r = ask(60, "firstDrive")
			b.want(r.guide, string.format("no first delivery after %d s of GAS (stopped at step %s, %d mph)", r.secs, tostring(r.step), r.mph or 0))
			PlayerData.addCash = addCash
			b.want(paid > 0, "the first delivery paid nothing")
			b.want((tonumber(data().Activities.guide) or 0) >= 4, "the save says the first drive is not over (step " .. tostring(data().Activities.guide) .. ")")
			b.note(string.format("delivered in %d s, paid $%d", r.secs, paid))
		end)
		block("buy", 25, function(b)
			local pack = require(RS.Shared.Shop).Cash[1]
			local hook = SS:WaitForChild("StoreTestReceipt", 5) :: BindableFunction
			local function buy(id) return hook:Invoke({ PlayerId = player.UserId, PurchaseId = id, ProductId = pack.id }) end
			local c0 = data().Cash
			local a = buy("citycheck1")
			local c1 = data().Cash
			b.want(a == "PurchaseGranted" and math.abs(c1 - c0 - pack.cash) < 100, -- (a coin or two can come in meanwhile)
				 string.format("a $%d pack gave $%d (%s)", pack.cash, c1 - c0, tostring(a)))
			local again = buy("citycheck1")
			b.want(data().Cash - c1 < 100 and again == "PurchaseGranted", string.format("the same receipt again gave $%d more (%s)", data().Cash - c1, tostring(again)))
			b.want(hook:Invoke({ PlayerId = player.UserId, PurchaseId = "citycheck2", ProductId = 1 }) == "NotProcessedYet", "an unknown product counts as paid out")
			b.note("$" .. pack.cash .. " once")
		end)
		if args.hold then
			now = "held"
			waitFor(args.hold, function() return workspace:GetAttribute("CityGo") end)
		end
		block("hud", 25, function(b)
			local r = ask(22, "hud")
			b.row.checks += r.n
			b.note("4 buttons, " .. r.n .. " words and buttons looked at")
			take(b, r.faults)
		end)
		block("screens", 75, screens)
		block("sound", 50, function(b)
			local r = ask(45, "sound")
			b.row.checks = r.n
			b.note(r.n .. " sounds")
			for _, line in r.notes do b.note(line) end
			take(b, r.faults)
		end)
		if args.mode == "SHORT" then block("save", 25, function(b)
			fill()
			task.wait(5.6) -- (1 Jan: Goals looks every 5 s and pays for the house and the second car just given: noted too early, the pay looked like a fault)
			local was = snapshot()
			PlayerData.release(player)
			b.want(data() == nil, "the save was not let go")
			b.want(PlayerData.load(player) and data() and data().Loaded, "the save did not load again")
			compare(b, was)
		end) end
		if args.mode == "FULL" then block("fill", 10, function(b) fill() b.note("one of everything for the rejoin") end) end
	elseif args.want then
		block("save " .. args.run, 10, function(b) compare(b, args.want, true) end)
	end
	if args.run >= 2 then
		block(if args.run == 2 then "drive" elseif args.run == 3 then "weak phone" else "pc", 45, function(b)
			local r = ask(40, "drive")
			b.want(r.secs, "no driving screen after DRIVE: " .. tostring(r.why))
			b.note(string.format("on the road %.0f s after DRIVE", r.secs or 0))
			b.want(r.low == (args.run == 3), if args.run == 3 then "the low-end mode did not switch on" else "the low-end mode is on by itself")
			take(b, r.faults)
		end)
		if args.run == 2 then Check.Full(block, ask, data, player, waitFor) end
		if args.run >= 3 then block(if args.run == 3 then "screens my" else "screens pc", 110, screens) end
	end
	now = "leaving"
	if data() then want = snapshot() end
	finish()
end

-- FULL only: crates, robbery and police with a stand-in officer
function Check.Full(block, ask, data, player: Player, wait)
	block("crates", 70, function(b)
		local Rules = require(RS.Shared.CrateRules)
		local price = Rules.Cash.Basic.price
		local PlayerData = require(SSS.Server.PlayerData) :: any
		PlayerData.addCash(player, price + 5000, false)
		-- (27 Dec: a goal reached at the join paid $2,400 in the same second: wait until the cash has stood still for 3 s)
		local cash, still, t0 = data().Cash, os.clock(), os.clock()
		while os.clock() - still < 3 and os.clock() - t0 < 12 do
			task.wait(0.2)
			if data().Cash ~= cash then cash, still = data().Cash, os.clock() end
		end
		local had = #((data().Crates or {}).Pending or {})
		local r = ask(60, "crate", "$" .. string.gsub(tostring(price), "(%d)(%d%d%d)$", "%1,%2")) -- (never "1x": one of those costs Robux)
		for _, f in r.faults do b.fail(f) end
		local spent = cash - data().Cash
		-- (a new car waits at the airport; a car he already has pays 30% back instead)
		local waits = #data().Crates.Pending == had + 1
		b.want(if waits then spent == price else spent <= price, string.format("a $%d crate took $%d", price, spent))
		b.want(waits or spent < price, "no car waits at the airport after the crate, and no money came back for a double")
		b.want(data().Crates.Unseen == nil, "the crate still counts as not seen: it would open again")
		b.note(if waits then "1 Basic crate, a new car waits" else "1 Basic crate, a double: $" .. (price - spent) .. " back")
	end)
	block("chauffeur", 30, function(b)
		ask(12, "onFoot")
		for _, f in ask(16, "chauffeur") do b.fail(f) end
		b.row.checks = 1
		b.note("opens and closes on foot")
	end)
	block("guns", 45, function(b)
		if not (require(RS.Shared.Config) :: any).Guns.On then b.note("switched off") return end
		local shop = workspace:FindFirstChild("GunStore", true) -- (the prompt is called that too: the shop's own, or on the old crate)
		if not b.want(shop, "no gun store by the drop-off") then return end
		local prompt = if (shop :: any):IsA("ProximityPrompt") then shop else (shop :: any):FindFirstChild("GunStore", true)
		if not b.want(prompt, "the gun store's counter has no button") then return end
		local desk = (prompt :: any).Parent :: BasePart
		local built = desk.Name == "Counter"
		b.at = "getting out of the car"
		ask(12, "onFoot")
		if not b.want(wait(6, function() return player.Character and player.Character:FindFirstChild("HumanoidRootPart") end), "no character on foot") then return end
		local at = desk.CFrame * Vector3.new(0, if built then 0 else 3, if built then -4 else -7)
		pcall(function() player:RequestStreamAroundAsync(at, 8) end)
		player.Character:PivotTo(CFrame.new(at))
		task.wait(0.6)
		b.want(ask(15, "hold", if built then "GunStore" else "GunCrate", "GunStore") == true, "the gun store has no button")
		b.want(wait(4, function() return player:GetAttribute("HasGun") == true end), "the gun store gave no gun")
		b.want(wait(3, function() return player.Character:FindFirstChildOfClass("Tool") end), "no gun in the hand")
		b.want(player.Backpack:FindFirstChildOfClass("Tool") or player.Character:FindFirstChildOfClass("Tool"), "nothing in Roblox's item bar")
		b.note("the free gun is in the hand")
	end)
	block("robbery", 95, function(b)
		local atms = workspace:WaitForChild("StreetAtms", 5)
		local box = atms and atms:FindFirstChild("Box", true) :: BasePart?
		if not b.want(box, "no ATM on the street") then return end
		b.at = "getting out of the car"
		ask(12, "onFoot")
		local root = wait(6, function() return player.Character and player.Character:FindFirstChild("HumanoidRootPart") end)
		if not b.want(root, "no character on foot") then return end
		local at = (box :: BasePart).CFrame * Vector3.new(0, 0, -5)
		pcall(function() player:RequestStreamAroundAsync(at, 8) end)
		player.Character:PivotTo(CFrame.lookAt(at, Vector3.new(box.Position.X, at.Y, box.Position.Z)))
		b.at = "holding the ATM's button"
		-- (1 Jan 2027: players have the red pack now: the loud button, the notes fly out and some land on him; the alarm is the star)
		local before = data().Cash
		local held = ask(25, "hold", (box :: BasePart).Parent.Name, if (box :: BasePart):FindFirstChild("RipAtm") then "RipAtm" else "RobAtm")
		b.want(held == true, "the ATM's button: " .. tostring(held))
		-- (1 Jan 2027: the owner wanted an ATM's money at once as cash, no bag)
		-- the notes fly out and land up to a few steps away: he walks for them, as a player does (standing still he sometimes got none)
		-- (a loud one throws them 7 to 32 studs out and 36 to each side: a zigzag at 24 studs/s over the near half, under the server's limit)
		local began = os.clock()
		b.want(wait(18, function()
			local run = (os.clock() - began) * 24
			local lane, along = run // 36, run % 36
			local x = if lane % 2 == 0 then along - 18 else 18 - along
			local foot = (box :: BasePart).CFrame * Vector3.new(x, 0, -8 - (lane % 4) * 5)
			player.Character:PivotTo(CFrame.new(foot.X, player.Character:GetPivot().Y, foot.Z))
			return data().Cash > before
		end), "the ATM gave no cash")
		b.want((tonumber(player:GetAttribute("Wanted")) or 0) > 0, "no star after a robbery")
		b.want((tonumber(player:GetAttribute("Loot")) or 0) == 0, "the ATM's money is in a bag again")
		b.note("cash $" .. tostring(data().Cash - before))
		b.at = "the officer"
		workspace:SetAttribute("TestCop", root.Position)
		-- (2 Jan 2027, owner: near is no arrest any more, only the handcuffs)
		local near = wait(5, function() return player:GetAttribute("Lockup") ~= nil end)
		b.want(not near, "an officer who only stands near arrested him")
		workspace:SetAttribute("TestCuff", true)
		local jailed = near or wait(6, function() return player:GetAttribute("Lockup") ~= nil end)
		workspace:SetAttribute("TestCuff", nil)
		workspace:SetAttribute("TestCop", nil)
		if not b.want(jailed, "the handcuffs shut, and he is not arrested") then return end
		b.want((tonumber(player:GetAttribute("Wanted")) or 0) == 0, "still wanted after the arrest")
		b.at = "bail"
		local bail, cash = tonumber(player:GetAttribute("Bail")) or 0, data().Cash
		-- (31 Dec: the card comes once the cell has loaded, 13 s at most: it gave up after 9 and called that a broken bail)
		local since = os.clock()
		local paid, watching = false, true
		task.spawn(function()
			local last = data().Cash
			while watching do
				local new = data().Cash
				if last - new == bail then paid = true end
				last = new
				task.wait()
			end
		end)
		local said = ask(26, "bail")
		local took = os.clock() - since
		b.note(string.format("the bail button came after %.1f s", took))
		b.want(took < 14, string.format("%.1f s of black screen before the bail button", took))
		b.want(said == true, "BAIL: " .. tostring(said))
		b.want(wait(5, function() return player:GetAttribute("Lockup") == nil end), "BAIL does not let him out")
		-- (2 Jan 2027: the goal "Rob an ATM" may pay out while the bail card loads: what counts is one step down of exactly the bail)
		b.want(paid, string.format("bail says $%d and took $%d", bail, cash - data().Cash))
		task.wait(0.1)
		watching = false
		b.note("arrested, bail $" .. bail)
		b.at = "back on the road"
		b.want(wait(20, function()
			if player.Character then return false end -- (no body = at the wheel)
			for _, car in workspace.PlayerCars:GetChildren() do if car:GetAttribute("Owner") == player.UserId then return true end end
			return false
		end), "no car of his own on the street after the lockup")
		for _, f in ask(20, "settle") do b.fail(f) end
	end)
end

------------------------------------------------------------------------ the client half
-- every main screen: the buttons that lead there from the driving screen, the least number of words and pictures on it (about 60%
-- of what stood there on 26 Dec), and a message that is a right answer too
Check.SCREENS = {
	{ "Cars", { "Cars" }, 25 },
	{ "Jobs", { "Jobs" }, 40 },
	{ "Shop", { "Shop" }, 100 },
	{ "Menu", { "Menu" }, 25 },
	{ "Map", { "Menu", "Map" }, 90 },
	{ "Goals", { "Menu", "Goals" }, 90 }, -- (1 Jan 2027: only the rows in sight are drawn)
	{ "Houses", { "Menu", "HOUSES" }, 25 },
	{ "Settings", { "Menu", "Settings" }, 50 },
	{ "More", { "Menu", "More" }, 38 },
	{ "Dealer", { "Menu", "More", "Dealer" }, 65 },
	{ "Rewards", { "Menu", "More", "Rewards" }, 50 },
	{ "Streak", { "Menu", "More", "Daily Streak" }, 35 },
	{ "Chauffeur", { "Menu", "More", "Chauffeur" }, 0, "Get out of your car to call a chauffeur" }, -- (in the car: only this message)
	{ "Leaderboard", { "Menu", "More", "Leaderboard" }, 18 }, -- (the test boards are empty)
	{ "Plates", { "Menu", "More", "Number plates" }, 17 },
	{ "Photo", { "Menu", "More", "Cinematic" }, 14 },
	{ "Crates", { "Shop", "Crates" }, 100 },
}

function Check.Client()
	local started = os.clock()
	local player = Players.LocalPlayer
	local gui = player:WaitForChild("PlayerGui")
	local wire = RS:WaitForChild(WIRE)
	local lost, noSounds = {}, false -- the sounds Audio.lua gave up on: lost[id] = { why, names }
	local function heard(text: string, kind: Enum.MessageType)
		if broke(text, kind) then wire.Errors:FireServer(string.sub(text, 1, 400)) end
		local name, id, why = string.match(text, "sound (%S+) %((%S+)%) did not load %((%a+)%)")
		if name then
			lost[id] = lost[id] or { why = why, names = {} }
			if not table.find(lost[id].names, name) then table.insert(lost[id].names, name) end
		end
		noSounds = noSounds or string.find(text, "could not preload sounds", 1, true) ~= nil
	end
	for _, e in LogService:GetLogHistory() do
		if e.timestamp >= os.time() - workspace.DistributedGameTime - 4 then heard(e.message, e.messageType) end
	end
	LogService.MessageOut:Connect(heard)
	local K = require(RS:WaitForChild("_PlayKit")) :: any
	local game_ = player:WaitForChild("PlayerScripts"):WaitForChild("Client")
	local function mod(name: string): any return require(game_:WaitForChild(name)) end
	local do_ = {}
	local SKIP = { HudWarm = true, Freecam = true, CapShow = true, Chat = true, BubbleChat = true }

	-- the buttons on the screen now: { button, words }
	local function buttons()
		local o = {}
		for _, d in gui:GetDescendants() do
			if d:IsA("GuiButton") and d.AbsoluteSize.X > 1 and K.shown(d) then table.insert(o, d) end
		end
		return o
	end
	local function says(b: Instance, words: string): boolean
		if b.Name == words then return true end
		if b:IsA("TextButton") and (b.Text == words or b:GetAttribute("En") == words) then return true end
		for _, t in b:GetDescendants() do if t:IsA("TextLabel") and (t.Text == words or t:GetAttribute("En") == words) then return true end end
		return false
	end
	-- why a finger could not press it (nil: it can): its middle is off the screen, or another button lies over it
	local function blocked(b: GuiButton): string?
		local c = b.AbsolutePosition + b.AbsoluteSize / 2
		local host = b:FindFirstAncestorOfClass("ScreenGui")
		if not host then return nil end -- (on the turning glass: Roblox can't say what lies there)
		local phone = host and host:FindFirstChild("PhonePreview")
		local p, s = host.AbsolutePosition, host.AbsoluteSize -- (never the top bar's height read once: it is 0 while the game starts)
		if phone and b:IsDescendantOf(phone) then p, s = phone.AbsolutePosition, phone.AbsoluteSize end
		if c.X < p.X or c.Y < p.Y or c.X > p.X + s.X or c.Y > p.Y + s.Y then return "it is off the screen" end
		for _, o in gui:GetGuiObjectsAtPosition(c.X, c.Y) do
			if o == b or o:IsDescendantOf(b) then return nil end
			if o.Active and not b:IsDescendantOf(o) then return "it lies under " .. o.Name end
		end
		return "a finger can't reach it (cut off by its frame)"
	end
	local function press(words: string, limit: number?): (string?, Instance?)
		local best, last = nil, nil
		waitFor(limit or 3, function()
			K.phone()
			best = nil
			for _, b in buttons() do
				if says(b, words) and (not best or b.Name == words or b.AbsoluteSize.X * b.AbsoluteSize.Y < best.AbsoluteSize.X * best.AbsoluteSize.Y) then best = b end
			end
			if best then last = blocked(best) end
			return best ~= nil and last == nil
		end)
		if not best then return "no button " .. words .. (if last then " (it was there: " .. last .. ")" else ""), nil end
		local why = blocked(best)
		if why then return words .. ": " .. why, best end
		best:SetAttribute("CityTap", os.clock())
		return nil, best
	end
	do_.press = function(words) return press(words) or "ok" end
	do_.names = function()
		local o = {}
		for _, b in buttons() do table.insert(o, b.Name .. (if blocked(b) then " (" .. blocked(b) .. ")" else "")) end
		return table.concat(o, " | ") .. "\nopen: " .. K.open()
	end

	-- words and pictures drawn on the screen now, per ScreenGui
	local function drawn(): number
		local n = 0
		for _, g in gui:GetChildren() do
			if g:IsA("LayerCollector") and g.Enabled and not SKIP[g.Name] then
				for _, d in g:GetDescendants() do
					if ((d:IsA("TextLabel") and d.Text ~= "" and d.TextTransparency < 0.9) or (d:IsA("ImageLabel") and d.ImageTransparency < 0.9)) and d.AbsoluteSize.X > 2 and K.shown(d) then n += 1 end
				end
			end
		end
		return n
	end
	local function look(): { [string]: boolean }
		local o = {}
		for _, g in gui:GetChildren() do
			if g:IsA("ScreenGui") and g.Enabled and not SKIP[g.Name] then
				local said = K.bad(g.Name)
				if said ~= "nothing bad" and not string.find(said, "^no screen") then for _, line in string.split(said, "; ") do
					if (tonumber(string.match(line, "^TINY ([%d%.]+)")) or 0) < 8 then o[g.Name .. " " .. line] = true end
				end end
			end
		end
		return o
	end
	-- looked at twice: a word that is just growing or sliding in is not a fault
	local function wrong(): { [string]: boolean }
		local o = look()
		if next(o) == nil then return o end
		task.wait(0.8)
		local again = look()
		local same = {}
		for line in again do same[string.gsub(line, "%d", "#")] = true end -- (a clock that runs is still the same word)
		for line in o do if not same[string.gsub(line, "%d", "#")] then o[line] = nil end end
		return o
	end
	local Menu = nil
	local function reads(words: string): boolean
		for _, d in gui:GetDescendants() do if d:IsA("TextLabel") and string.find(d.Text .. "|" .. tostring(d:GetAttribute("En")), words, 1, true) and K.shown(d) then return true end end
		return false
	end
	local function closes()
		local n = 0
		for _, b in buttons() do if b.Name == "Close" and (K.guiOf(b) or b).Name ~= "ActivitiesHUD" then n += 1 end end
		return n
	end
	local function calm(): boolean
		Menu = Menu or mod("MainMenu")
		return not Menu.isOpen() and closes() == 0 and not mod("PhotoMode").isOpen()
	end
	-- shut everything as a player does: the X on top, EXIT, or DRIVE on the menu itself. Returns what stayed open
	local function shut(): string?
		for _ = 1, 6 do
			if calm() then return nil end
			if mod("PhotoMode").isOpen() then mod("PhotoMode").close() task.wait(0.4) continue end -- (2 Jan: the film's buttons fade, its EXIT is not always there)
			local before = closes()
			K.shut()
			local x = game:GetService("GuiService").SelectedObject
			game:GetService("GuiService").SelectedObject = nil
			if x then
				waitFor(1.5, function() return blocked(x) == nil end)
				local why = blocked(x)
				if why then return "its X: " .. why end
				x:SetAttribute("CityTap", os.clock())
				if not waitFor(2, function() return calm() or closes() ~= before or not (x.Parent and K.shown(x)) end) then return "its X does not close it" end
			else
				if press("EXIT", 0.2) and press("DRIVE", 0.2) then return "nothing on it closes it" end
				waitFor(2, calm)
			end
			task.wait(0.1)
		end
		return if calm() then nil else "it does not close"
	end

	function do_.load()
		local m = gui:WaitForChild("MainMenu", 45)
		if not m or not waitFor(45, function() return m.Enabled end) then return {} end
		local t0 = os.clock()
		task.wait(0.6)
		K.phone()
		local asks = waitFor(1.5, function() for _, b in buttons() do if b.Name == "my" then return true end end end) == true
		return { up = true, first = asks, mine = t0 - started }
	end
	-- the sounds that did not load, each tried once more (a slow line is not a lost sound). One that is not ours is a note, no fault:
	-- Studio may be refused a sound that the game may play
	function do_.sound()
		mod("Audio").waitReady(20)
		local ids, n, again, notes, faults, done = {}, 0, {}, {}, {}, false
		for _, v in require(RS.Shared.Config).Sounds do
			local list = if type(v) == "table" then v else { v }
			for _, id in list do
				if type(id) == "string" and id ~= "" and not ids[id] then ids[id] = true n += 1 end
			end
		end
		if noSounds then table.insert(faults, "could not preload sounds: only the built-in ones play") end
		for id in lost do
			local s = Instance.new("Sound")
			s.SoundId = id
			table.insert(again, s)
		end
		task.spawn(function()
			pcall(function() game:GetService("ContentProvider"):PreloadAsync(again, function(id, status) if lost[id] then lost[id].why = status.Name end end) end)
			done = true
		end)
		waitFor(12, function() return done end)
		for id, l in lost do
			local names = table.concat(l.names, "+")
			if l.why == "Success" then table.insert(notes, names .. " loaded only the second time") continue end
			local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(tonumber(string.match(id, "%d+")) or 0) end)
			local other = ok and info.Creator and info.Creator.CreatorTargetId ~= game.CreatorId
			if other then table.insert(notes, "not ours, did not load in Studio: " .. names)
			else table.insert(faults, string.format("%s did not load twice (%s, %s): the built-in sound plays", names, l.why, id)) end
		end
		return { n = n, notes = notes, faults = faults }
	end
	function do_.newPlayer(lang: string)
		local why = press(lang, 5)
		if why then error("language: " .. why, 0) end
		-- (27 Dec) CHOOSE YOUR SIDE: this row drives (the prison has a row of its own)
		if waitFor(5, function() for _, b in buttons() do if b.Name == "drive" then return b end end end) then
			task.wait(0.5)
			why = press("drive", 3)
			if why then error("choose your side: " .. why, 0) end
		end
		local ids = {}
		for _, c in require(RS.Shared.Config).Menu.StarterChoices do table.insert(ids, c.id) if c.fallback then table.insert(ids, c.fallback) end end
		local card = waitFor(6, function() for _, b in buttons() do if table.find(ids, b.Name) then return b end end end)
		if not card then error("no first cars to pick from", 0) end
		task.wait(0.5)
		why = press(card.Name, 2)
		if why then error("first car: " .. why, 0) end
		local t0 = os.clock()
		if not waitFor(30, function()
			local td = gui:FindFirstChild("TouchDrive")
			local b = td and td:FindFirstChild("GAS", true)
			return b and K.shown(b) and not mod("UI").loadingWaiting()
		end) then error("the first car never came out", 0) end
		return { secs = os.clock() - t0 }
	end
	local function car()
		local f = workspace:FindFirstChild("PlayerCars")
		for _, c in f and f:GetChildren() or {} do if c:GetAttribute("Owner") == player.UserId then return c end end
		return nil
	end
	-- GAS and nothing else has to end in a delivery (the tutorial promises it)
	function do_.firstDrive()
		local pad = (gui :: any).TouchDrive:FindFirstChild("GAS", true)
		task.wait(0.6)
		local t0, top = os.clock(), 0
		pad:SetAttribute("TestPress", true)
		local ok = waitFor(50, function()
			local c = car()
			local root = c and (c.PrimaryPart or c:FindFirstChildWhichIsA("BasePart"))
			if root then top = math.max(top, root.AssemblyLinearVelocity.Magnitude) end
			return (tonumber(player:GetAttribute("Guide")) or 99) >= 4
		end)
		pad:SetAttribute("TestPress", false)
		local brake = (gui :: any).TouchDrive:FindFirstChild("BRAKE", true)
		if brake then
			brake:SetAttribute("TestPress", true)
			task.wait(1)
			brake:SetAttribute("TestPress", false)
		end
		return { guide = ok == true, step = player:GetAttribute("Guide"), secs = math.floor(os.clock() - t0), mph = math.floor(top / 1.6) }
	end
	-- the driving screen: the four buttons can be pressed, nothing is cut or off the screen
	local HUD = { Cars = "CarsButton", Jobs = "JobsButton", Shop = "ShopButton", Menu = "MenuButton" }
	function do_.hud()
		local faults = {}
		waitFor(12, function() return calm() and not mod("UI").loadingWaiting() and drawn() > 6 end)
		K.phone()
		task.wait(0.3)
		for word, name in HUD do
			local found = nil
			for _, b in buttons() do if b.Name == name then found = b end end
			if not found then table.insert(faults, "no " .. word .. " button on the driving screen")
			elseif blocked(found) then table.insert(faults, word .. ": " .. blocked(found)) end
		end
		for line in wrong() do table.insert(faults, line) end
		return { n = drawn(), faults = faults }
	end
	-- the menu's DRIVE, then the driving screen
	function do_.drive()
		local faults = {}
		for line in wrong() do table.insert(faults, "main menu: " .. line) end
		local why = press("DRIVE", 6)
		if why then return { why = why, faults = faults } end
		if waitFor(4, function() for _, b in buttons() do if b.Name == "drive" then return b end end end) then -- (27 Dec: CHOOSE YOUR SIDE)
			task.wait(0.5)
			for line in wrong() do table.insert(faults, "choose your side: " .. line) end
			why = press("drive", 3)
			if why then return { why = why, faults = faults } end
		end
		local t0 = os.clock()
		if not waitFor(30, function()
			for _, b in buttons() do if b.Name == "MenuButton" then return not mod("UI").loadingWaiting() end end
		end) then return { why = "no Menu button after 30 s", faults = faults } end
		local secs = os.clock() - t0
		task.wait(1.5)
		for _, line in do_.hud().faults do table.insert(faults, "driving screen: " .. line) end
		return { secs = secs, faults = faults, low = mod("LowEnd").on == true }
	end
	function do_.screens(burmese: boolean)
		local faults, seen, n, ok = {}, {}, 0, 0
		if burmese then
			player:SetAttribute("TestLang", "my")
			task.wait(1.5)
		end
		local always = wrong() -- (what the driving screen itself has wrong is told once: in its own row, in Burmese here)
		if burmese then for line in always do table.insert(faults, "driving screen: " .. line) end end
		for _, s in Check.SCREENS do
			n += 1
			local bad, told = nil, false
			local hud = drawn()
			for i, step in s[2] do
				local had = closes()
				local why, b = press(HUD[step] or step, 3)
				bad = why
				if bad then break end
				-- (open = a window more, or the button that was pressed is gone or covered)
				if not waitFor(4, function()
					told = s[4] ~= nil and reads(s[4])
					return told or (not calm() and (closes() > had or not (b.Parent and K.shown(b) and blocked(b) == nil)))
				end) then bad = step .. " opens nothing" break end
				task.wait(if i == #s[2] then 0.7 else 0.15)
			end
			if not bad and not told then
				K.phone()
				task.wait(0.1)
				local now = drawn()
				for _, b in buttons() do if b.Name == "MenuButton" then now = math.max(0, now - hud) break end end -- (the driving screen is still behind it)
				table.insert(seen, s[1] .. " " .. now)
				if now < s[3] then bad = "half empty: " .. now .. " words and pictures, " .. s[3] .. " or more belong there" end
				for line in wrong() do if not always[line] then table.insert(faults, s[1] .. ": " .. line) end end
				if burmese and not bad then
					local my = false
					for _, d in gui:GetDescendants() do
						if d:IsA("TextLabel") and string.find(d.Text, "\225[\128-\130]") and K.shown(d) then my = true break end
					end
					if not my then bad = "no Burmese on it" end
				end
			end
			local stuck = shut()
			bad = bad or stuck
			if bad then table.insert(faults, s[1] .. ": " .. bad) else ok += 1 end
			if stuck then Menu.close() end
			task.wait(0.15)
		end
		return { n = n, ok = ok, faults = faults, seen = table.concat(seen, ", ") }
	end
	function do_.settle()
		waitFor(12, function() return calm() and not mod("UI").loadingWaiting() end)
		task.wait(1)
		local stuck = shut()
		return if stuck then { "after it: " .. stuck } else {}
	end
	function do_.chauffeur()
		local o = {}
		for _, w in { "MenuButton", "More", "Chauffeur" } do
			local why = press(w, 4)
			if why then return { why } end
			task.wait(0.3)
		end
		if not waitFor(3, function() return closes() > 0 end) then table.insert(o, "nothing opens after Chauffeur") end
		local stuck = shut()
		if stuck then table.insert(o, stuck) end
		return o
	end
	function do_.onFoot()
		if mod("Driving").isDriving() then mod("OnFoot").getOut() end
		return waitFor(8, function() return not mod("Driving").isDriving() end) == true
	end
	-- (26 Dec: robberies are hand games now, client/HandGames: Config.Robberies.Locks)
	local lock: any = nil
	task.spawn(function()
		local push = RS:WaitForChild("Remotes"):WaitForChild("RobPush", 60) :: RemoteEvent?
		if push then push.OnClientEvent:Connect(function(m: any) if type(m) == "table" and (m.kind == "lock" or (m.kind == "unlock" and lock and not lock.p)) then lock = m end end) end
	end)
	-- the ATM throws its notes: one red pack (that is the alarm and the star), and every good note
	local function crack(): any
		if not waitFor(4, function() return lock end) then return "no hand game came" end
		local l, caught, red = lock, 0, nil :: any
		local call = RS.Remotes.RobCall :: RemoteFunction
		if not l.p then -- (the older game: three taps in the green. The first one beside it: alarm and star)
			local last, missed, mark = nil, false, (require(RS.Shared.RobData) :: any).mark
			local over = os.clock() + 20
			while lock.kind == "lock" and os.clock() < over do
				local t = lock
				if t.t0 ~= last then
					last = t.t0
					local now = 0
					waitFor(5, function()
						now = workspace:GetServerTimeNow()
						local off = math.abs(mark(now, t.t0, t.sweep) - t.zone)
						return now > t.t0 + 0.15 and (if missed then off < t.half * 0.5 else off > t.half + 0.15)
					end)
					local said = call:InvokeServer("tap", now)
					if said ~= (if missed then "good" else "miss") then return "tap " .. tostring(t.k) .. (if missed then " in the green" else " beside it") .. " said " .. tostring(said) end
					missed = true
				end
				task.wait()
			end
			return if lock.kind == "unlock" then true else "the taps never end"
		end
		local shown = false
		for i, n in l.p.notes do
			if not n.red or red == nil then
				local at = l.t0 + n.t + 0.4
				waitFor(4, function() return workspace:GetServerTimeNow() >= at end)
				shown = shown or mod("UI").screen():FindFirstChild("HandGame") ~= nil
				local said = call:InvokeServer("hand", { i = i, t = workspace:GetServerTimeNow() })
				if n.red then red = said elseif said == "good" then caught += 1 end
			end
		end
		if red ~= "miss" then return "a red pack said " .. tostring(red) end
		if caught < 10 then return "only " .. caught .. " notes counted" end
		if not shown then return "the hand game has no screen" end
		if not waitFor(5, function() return not mod("UI").screen():FindFirstChild("HandGame") and workspace.CurrentCamera.CameraType == Enum.CameraType.Custom end) then return "the hand game stays open" end
		return true
	end
	function do_.hold(model: string, name: string)
		lock = nil
		local prompt = waitFor(10, function()
			local m = workspace:FindFirstChild("StreetAtms") and workspace.StreetAtms:FindFirstChild(model) or workspace:FindFirstChild(model, model == "GunStore")
			return m and m:FindFirstChild(name, true)
		end)
		if not prompt then return "it is not there" end
		local root = (player.Character :: any).HumanoidRootPart.Position
		workspace.CurrentCamera.CFrame = CFrame.lookAt(root + (root - prompt.Parent.Position).Unit * 10 + Vector3.new(0, 4, 0), prompt.Parent.Position) -- (it only shows when the camera sees it)
		task.wait(1)
		prompt:InputHoldBegin()
		task.wait(prompt.HoldDuration + 0.4)
		prompt:InputHoldEnd()
		if name == "RobAtm" and prompt.HoldDuration == 0 then return crack() end
		return true
	end
	function do_.bail()
		return press("Bail", 20) or true
	end
	function do_.crate(price: string)
		local faults = {}
		local function step(words: string, limit: number?): boolean
			local why = press(words, limit)
			if why then table.insert(faults, why) end
			return why == nil
		end
		if step("ShopButton") and task.wait(0.8) and step("Crates", 4) then
			task.wait(1)
			if step(price, 4) and step("SKIP", 12) then
				task.wait(1.5)
				step("OK", 6)
				task.wait(0.5)
			end
		end
		local stuck = shut()
		if stuck then table.insert(faults, "after the crate: " .. stuck) end
		return { faults = faults, car = "opened" }
	end

	wire.Ask.OnClientEvent:Connect(function(id: number, what: string, ...)
		local ok, value = pcall(do_[what] or function() error("the client half has no " .. what) end, ...)
		wire.Answer:FireServer(id, ok, value)
	end)
	-- by hand, with { hold = seconds }: execute_luau on the Client: game.ReplicatedStorage._CityWire.Local:Invoke("press", "MenuButton")
	wire.Local.OnInvoke = function(what: string, ...) return do_[what](...) end
end

return Check
