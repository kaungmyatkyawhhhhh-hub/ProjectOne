--[[ GymArcCheck (GYM ARC, 26 Dec 2026): ONE Play, ONE sheet. It drives the game itself and reuses the GymArcDoctor groups.
Three calls (Studio lock taken, FreshPlayer ON, nothing is saved, nothing stays in the place):
  1. start_stop_play  is_start = true
  2. execute_luau     datamodel_type = "Server", timeout = 900:
                      return require(game.ReplicatedStorage.Tools.GymArcCheck).Go("SHORT")          (or "FULL"; it waits and returns the sheet)
  3. start_stop_play  is_start = false
Not in v5026 / v5027 yet: the next session that saves the place adds it once as a ModuleScript in ReplicatedStorage.Tools (multi_edit,
Edit) together with the vault's newer GymArcDoctor files. Never save the place only for this.
SHORT (5 min at most) = every fix. FULL (15 min at most) = before a publish.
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
Check.Limit = { SHORT = 300, FULL = 900 }
Check.MaxLines = 40
local HUD_THINGS = 8 -- words and pictures the walking HUD draws at least
local MENU_BUTTONS = 4 -- Shop, Body, Items, More
-- Doctor checks that may say SKIP: nothing to measure at that moment, by design
local MAY_REST = { CENTRE = true, GUIDE = true, TIER = true, RESTARM = true, NPCSTAGE = true, TRAINER = true, CHEST = true, BODYDRAWN = true }

-- drawn height in inches, sole to top of head without hair (5'0" = 5.16 studs, Config/Body). Added up from joint to joint, so a
-- pose, a lying body or a model that never stood in the world measures the same
local CHAIN = { { "LeftLowerLeg", "LeftAnkle", "LeftKnee" }, { "LeftUpperLeg", "LeftKnee", "LeftHip" }, { "LowerTorso", "LeftHip", "Waist" }, { "UpperTorso", "Waist", "Neck" } }
function Check.Inches(model: Instance): number?
	local function at(part: string, joint: string): (number?, BasePart?)
		local p = model:FindFirstChild(part)
		local a = p and p:FindFirstChild(joint .. "RigAttachment")
		if not (a and a:IsA("Attachment")) then return nil, nil end
		return a.Position.Y, p :: BasePart
	end
	local ankle, foot = at("LeftFoot", "LeftAnkle")
	local neck, head = at("Head", "Neck")
	if not (ankle and foot and neck and head) then return nil end
	local studs = foot.Size.Y / 2 + ankle + head.Size.Y / 2 - neck
	for _, c in ipairs(CHAIN) do
		local low, high = at(c[1], c[2]), at(c[1], c[3])
		if not (low and high) then return nil end
		studs += high - low
	end
	return studs / 5.16 * 60
end

-- faults of the live version that were looked at and are no fault for a player: counted as "known", never a FAIL
-- { Doctor check, words that must be in the line, why }
Check.Known = {
	{ "CENTRE", "LiftSoul.Screen.Go.Panel covers", "the lifting layout the owner asked for (29 Dec, plates on the right like Power Lifters): judged by picture, nothing covered" },
	{ "CENTRE", "LiftSoul.Screen.Go.Remove covers", "the lifting layout the owner asked for (29 Dec, plates on the right like Power Lifters): judged by picture, nothing covered" },
	{ "CENTRE", "LiftSoul.Screen.Go.Total covers", "the lifting layout the owner asked for (29 Dec, plates on the right like Power Lifters): judged by picture, nothing covered" },
	{ "CENTRE", "LiftSoul.Screen.Go.RepsLine covers", "the lifting layout the owner asked for (29 Dec, plates on the right like Power Lifters): judged by picture, nothing covered" },
	{ "CENTRE", "LiftSoul.Screen.Go.Beat covers", "the lifting layout the owner asked for (29 Dec, plates on the right like Power Lifters): judged by picture, nothing covered" },
	{ "SPILL", "LiftSoul.Screen.Go.AutoBox.TextLabel draws", "the lifting layout the owner asked for (29 Dec, plates on the right like Power Lifters): judged by picture, nothing covered" },
	{ "BACKUP", "", "old backup folders in ServerStorage" },
	{ "OVERLAP", "LiftSoul.Screen.TopShade", "a dark shade behind the weight, meant to lie under things" },
	{ "SPILL", "LiftSoul.Screen.TopShade", "the same shade" },
	{ "CENTRE", "LiftSoul.Screen.TopShade", "the same shade: its soft lower edge" },
	{ "OVERLAP", "LiftSoul.Screen  overlaps", "the empty frame round the whole lift screen" },
	{ "OVERLAP", "overlaps LiftSoul.Screen by", "the same frame" },
	{ "SPILL", "over LiftSoul.Screen (", "the same frame" },
	{ "CENTRE", "Blizzard.Chip", "an event's chip, there for seconds, on the phone layout inside a PC window" },
	{ "CENTRE", "LiftSoul.Screen  covers", "the empty frame round the whole lift screen" },
	{ "CENTRE", "LiftSoul.Screen.LeftSide", "9 px of a text box, no letters there" },
	{ "OVERLAP", "CalmBar.Boosts|TopTiles.Row by 6%", "a glow without a picture (explained on 26 Dec)" },
	{ "PROMPT", "TrainerPrompt|key E (want F", "live v5026: before the desk opens, its locked prompt can show E instead of F (follow-up of 26 Dec)" },
}

------------------------------------------------------------------------ the sheet (pure, tested offline)
local function cut(text: string, n: number): string
	text = string.gsub(string.gsub(text, "%s+", " "), "^ ", "")
	return if #text > n then string.sub(text, 1, n - 2) .. ".." else text
end
Check.KnownBy = {} -- [check] = how many this run
function Check.IsKnown(check: string, line: string): string?
	-- (TextFits says no while the letters fit: the measured size is rounded up, and one digit's line is higher than the digit)
	local w, h, bw, bh = string.match(line, "needs (%d+)x(%d+) px, box (%d+)x(%d+)")
	if check == "TEXTFIT" and w and tonumber(w) <= tonumber(bw) + 1 and tonumber(h) <= tonumber(bh) + 3 then return "it fits" end
	for _, k in ipairs(Check.Known) do
		local all = k[1] == check
		local said = string.gsub(line, "%s+", " ") -- (29 Dec) the Doctor writes two spaces in places: entries with one never matched
		for _, words in ipairs(string.split(k[2], "|")) do words = string.gsub(words, "%s+", " ") all = all and (words == "" or string.find(said, words, 1, true) ~= nil) end
		if all then return k[3] end
	end
	return nil
end
-- rows: { { name, status, note, fails = { text }, secs } }; info: { mode, version, secs, limit, views, clicks, flags, stopped }
function Check.Sheet(rows, info): string
	local head = { string.format("GYM ARC CHECK | %s | %d s (limit %d) | %s", info.mode, info.secs, info.limit, info.screen or "") }
	local tail, count, known, failed = {}, { PASS = 0, FAIL = 0, SKIP = 0 }, 0, 0
	for _, r in ipairs(rows) do
		count[r.status] += 1
		known += r.known or 0
		if #r.fails > 0 then failed += 1 end
	end
	local verdict = if count.FAIL > 0 then "FAIL" elseif info.only then "PASS (only these blocks)" elseif count.SKIP > 0 then "PASS, BUT NOT COMPLETE" else "PASS"
	table.insert(tail, string.format("TOTAL %s: %d pass, %d fail, %d skip | known, not counted: %s", verdict, count.PASS, count.FAIL, count.SKIP, info.known or tostring(known)))
	for _, v in ipairs(info.views or {}) do table.insert(tail, v) end
	for _, v in ipairs(info.clicks or {}) do table.insert(tail, v) end
	local room = math.max(0, Check.MaxLines - #head - #tail - #rows)
	local each = if failed > 0 then math.max(1, room // failed) else 0
	local out = head
	for _, r in ipairs(rows) do
		local again = if r.status == "FAIL" and r.name ~= "errors" then string.format(" | again: only = { \"%s\" }", r.name) else ""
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
	text = string.gsub(text, "Players%.[^.]+%.PlayerGui%.", "")
	for line in string.gmatch(text, "[^\n]+") do
		local status, check, rest = string.match(line, "^(%u+)%s+(%u+)%s+(.*)$")
		if check and check ~= "SERVERERR" and check ~= "TESTFLAGS" then
			if status == "PASS" then pass += 1
			elseif status == "SKIP" then table.insert(skips, check .. " " .. rest)
			elseif status == "FAIL" then
				if Check.IsKnown(check, line) then
					known += 1
					Check.KnownBy[check] = (Check.KnownBy[check] or 0) + 1
				else table.insert(fails, check .. " " .. rest) end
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
-- opts: { only = { block names }, limits = { [block] = seconds } }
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
	local me = script:Clone()
	me.Name, me.Parent = "GymArcCheck", holder
	local inPlace = { ReplicatedStorage:FindFirstChild("Tools"), game:GetService("ServerStorage"):FindFirstChild("Tools") }
	local function own(name: string) for _, f in pairs(inPlace) do if f:FindFirstChild(name) then return f[name] end end return nil end
	for _, name in ipairs(DOCTOR) do
		assert(own(name), "no " .. name .. " in the place's Tools folders"):Clone().Parent = holder
	end
	for _, name in ipairs({ "GymArcDoctorBodyDrawn", "GymArcDoctorBodies" }) do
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
	local t0 = os.clock()
	while sheet.Value == "" and os.clock() - t0 < Check.Limit[mode] + 60 do task.wait(0.25) end
	return if sheet.Value ~= "" then sheet.Value else "GYM ARC CHECK: no answer from the server script. Read get_console_output."
end

------------------------------------------------------------------------ 2. the server half (a real Script)
-- every main window: name on the sheet, how it opens on the client, the argument, its ScreenGui
Check.Windows = {
	{ "Shop", "bus", "OpenShop", "Store" }, { "Inventory", "bus", "OpenInventory", "Inventory", "Items" }, { "Trainers", "bus", "OpenAgency", "Trainers" },
	{ "Physique", "bus", "OpenMuscles", "MusclesScreen" }, { "Daily", "bus", "OpenQuests", "DailyQuests", "Daily" }, { "Settings", "bus", "OpenSettings", "Settings" },
	{ "Codes", "bus", "OpenCodes", "Codes" }, { "Profile", "profile", nil, nil }, { "Ranks", "bus", "OpenRanks", "Ranks" }, { "Road", "bus", "OpenRoad", nil },
	{ "Aura Roll", "bus", "OpenAuraRoll", "AuraRoll" }, { "Pump Shop", "bus", "OpenBoostShop", "PumpShop" }, { "Growth needs", "bus", "OpenNeeds", "SpurtNeeds" },
	{ "Arm ladder", "ladder", nil, "ArmLadder" }, { "Gifts", "call", "OpenGifts", nil },
}
Check.Xmas = {
	{ "Christmas", "advent", "OpenShop", "Christmas" }, { "Calendar", "advent", "OpenCalendar", "Christmas" }, { "North Star", "limited", "NorthStar", nil },
}

-- "npcs always run into some stuff, walk in place, gets stuck" (owner, 26 Dec): every NPC with legs, 5 looks a second, against what his
-- legs and his route really do. `places` = where the player stands, one after the other. Returns { per NPC }, { totals }
function Check.Watch(player: Player, seconds: number, places: { Vector3 }, block: boolean?)
	local NpcPath = require(game:GetService("ServerScriptService").Server.NpcPath)
	local AnimIds = require(ReplicatedStorage.Shared.AnimIds)
	local FLAT = Vector3.new(1, 0, 1)
	local folder = workspace.NPCs
	local all, going = {}, {} -- [npc] = the walk he is on
	local total = { march = 0, glide = 0, stuck = 0, inside = 0, pushes = 0, walks = 0, failed = 0, straight = 0, plans = 0, looks = 0, slowest = 0 }
	local walk, plan = NpcPath.Walk, NpcPath.Plan
	local planning = {}
	NpcPath.Plan = function(npc, from, target)
		planning[npc] = os.clock()
		total.plans += 1
		local a, b2 = plan(npc, from, target)
		total.slowest = math.max(total.slowest, os.clock() - planning[npc])
		planning[npc] = nil
		if a and not b2 then total.straight += 1 if all[npc] then all[npc].straight += 1 end end
		return a, b2
	end
	NpcPath.Walk = function(npc, humanoid, target, opts)
		local before = going[npc]
		local mine = { target = target, at = os.clock(), from = npc:GetPivot().Position }
		going[npc] = mine
		local ok, arrived, replaced, why = pcall(walk, npc, humanoid, target, opts)
		going[npc] = before
		local e = all[npc]
		total.walks += 1
		if e then
			e.walks += 1
			if not (ok and arrived) then
				e.failed += 1
				total.failed += 1
				local now = npc:GetPivot().Position
				e.routes[string.format("(%.0f,%.0f,%.0f)>(%.0f,%.0f,%.0f) ended %.0f away%s", mine.from.X, mine.from.Y, mine.from.Z, target.X, target.Y, target.Z, ((now - target) * FLAT).Magnitude, if ok then ", " .. tostring(why) else " ERROR " .. tostring(arrived))] = true
			end
		end
		if not ok then error(arrived, 0) end
		return arrived, replaced
	end
	for _, npc in ipairs(folder:GetChildren()) do
		local hum = npc:FindFirstChildOfClass("Humanoid")
		if npc:IsA("Model") and hum and npc:FindFirstChild("HumanoidRootPart") then
			all[npc] = { name = npc.Name, hum = hum, root = npc.HumanoidRootPart, walkId = string.match(tostring(AnimIds.For(npc).Walk or AnimIds.Walk), "%d+"), past = {}, march = 0, marchNow = 0,
				longest = 0, glide = 0, stuck = 0, inside = 0, pushes = 0, walks = 0, failed = 0, straight = 0, far = 0, why = {}, hits = {}, routes = {}, spots = {} }
		end
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	-- his trunk as a part: real shapes are compared (a box around a curved rail is no rail)
	local trunk = Instance.new("Part")
	trunk.Name, trunk.Anchored, trunk.CanCollide, trunk.CanTouch, trunk.CanQuery, trunk.Transparency = "GymArcCheckTrunk", true, false, false, false, 1
	trunk.Size = Vector3.new(2.2, 2.6, 1.4)
	trunk.Parent = workspace
	local function bump(t, key) t[key] = (t[key] or 0) + 1 end
	local STEP = 0.2
	local t0, last = os.clock(), os.clock()
	local place, inWay = 0, nil
	while os.clock() - t0 < seconds do
		task.wait(STEP)
		local now = os.clock()
		local dt = now - last
		last = now
		total.looks += 1
		local want = math.min(#places, 1 + math.floor((now - t0) / (seconds / #places)))
		if want ~= place then
			place = want
			if player.Character then player.Character:PivotTo(CFrame.new(places[place])) end
		end
		-- (somebody stands in their way: every 12 s the player goes 7 studs in front of one who walks, for 4 s)
		if block and player.Character then
			local phase = (now - t0) % 12
			if phase < 4 and not inWay then
				local best = nil
				for npc, e in pairs(all) do if going[npc] and (e.root.AssemblyLinearVelocity * FLAT).Magnitude > 5 and not NpcPath.OnStairs(e.root.Position) then best = e end end
				if best then
					inWay = best
					player.Character:PivotTo(CFrame.new(best.root.Position + (best.root.AssemblyLinearVelocity * FLAT).Unit * 7 + Vector3.new(0, 1, 0)))
				end
			elseif phase >= 4 and inWay then
				inWay = nil
				player.Character:PivotTo(CFrame.new(places[place]))
			end
		end
		local bodies = { folder }
		for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(bodies, p.Character) end end
		params.FilterDescendantsInstances = bodies
		for npc, e in pairs(all) do
			local pos = e.root.Position
			table.insert(e.past, 1, { pos = pos, at = now })
			while #e.past > 40 do table.remove(e.past) end
			if e.past[2] then e.far += math.min(((pos - e.past[2].pos) * FLAT).Magnitude, 5) end
			local legs = false
			for _, track in ipairs(e.hum.Animator:GetPlayingAnimationTracks()) do
				if track.IsPlaying and track.Speed > 0.05 and track.WeightTarget > 0.3 and string.match(track.Animation.AnimationId, "%d+") == e.walkId then legs = true end
			end
			local function moved(sec: number): number? -- the farthest he was from here in the last sec
				local far, old = 0, false
				for _, p in ipairs(e.past) do
					far = math.max(far, ((p.pos - pos) * FLAT).Magnitude)
					if now - p.at >= sec then old = true break end
				end
				return if old then far else nil
			end
			e.legsFor = if legs then (e.legsFor or 0) + dt else 0
			local trip = going[npc]
			local slow = moved(2)
			if legs and e.legsFor >= 2 and slow and slow < 1 then
				if e.marchNow == 0 then e.marchNow = 2 e.march += 2 total.march += 2 end
				e.marchNow += dt
				e.march += dt
				total.march += dt
				e.longest = math.max(e.longest, e.marchNow)
				local why = "against something"
				if planning[npc] then why = "still thinking about the way"
				elseif trip then
					local who = NpcPath.Blocker(npc, e.root, (trip.target - pos) * FLAT)
					if who then why = "waits for " .. who.Name elseif e.root.Anchored then why = "frozen" end
				else why = "has nowhere to go" end
				bump(e.why, why)
				bump(e.spots, string.format("(%.0f,%.0f)", pos.X, pos.Z))
			else
				e.marchNow = 0
			end
			-- (the other way round: he glides along with standing legs)
			if trip and not legs and not e.root.Anchored and (e.root.AssemblyLinearVelocity * FLAT).Magnitude > 3 then
				e.glideFor = (e.glideFor or 0) + dt
				if e.glideFor > 0.7 then e.glide += dt total.glide += dt end
			else e.glideFor = 0 end
			local five = moved(5)
			if trip and now - trip.at > 5 and five and five < 1.5 then e.stuck += dt total.stuck += dt end
			if trip and not e.root.Anchored and (e.root.AssemblyLinearVelocity * FLAT).Magnitude > 0.5 then
				-- the trunk, chest high: what is he in?
				trunk.CFrame = e.root.CFrame * CFrame.new(0, 0.3, 0)
				for _, part in ipairs(workspace:GetPartsInPart(trunk, params)) do
					if part.Transparency < 0.9 and part.Size.Magnitude > 0.8 and not part:IsA("Terrain") then
						e.inside += dt
						total.inside += dt
						bump(e.hits, string.gsub(part:GetFullName(), "^Workspace%.", "") .. (if part.CanCollide then "" else " (no collision)"))
						break
					end
				end
				for _, p in ipairs(Players:GetPlayers()) do
					local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					if r and ((r.Position - pos) * FLAT).Magnitude < 2 and math.abs(r.Position.Y - pos.Y) < 4 then e.pushes += dt total.pushes += dt end
				end
			end
		end
	end
	trunk:Destroy()
	NpcPath.Walk, NpcPath.Plan = walk, plan
	total.seconds = os.clock() - t0
	return all, total
end
function Check.WatchText(all, total): string
	local function top(t, n: number): string
		local list = {}
		for k, v in pairs(t) do table.insert(list, { k, if v == true then 1 else v }) end
		table.sort(list, function(a, b) return a[2] > b[2] end)
		local out = {}
		for i = 1, math.min(n, #list) do table.insert(out, list[i][1] .. (if list[i][2] > 1 then " x" .. list[i][2] else "")) end
		return table.concat(out, "; ")
	end
	local out = { string.format("%.0f s | on the spot with walking legs %.0f s | gliding %.0f s | no progress %.0f s | inside things %.0f s | in a player %.1f s | walks %d, not arrived %d | plans %d, straight lines %d, slowest %.1f s", total.seconds, total.march, total.glide,
		total.stuck, total.inside, total.pushes, total.walks, total.failed, total.plans, total.straight, total.slowest) }
	for _, e in pairs(all) do
		if e.walks > 0 or e.march > 0 then
			table.insert(out, string.format("%s: walked %.0f studs, %d walks (%d not arrived, %d straight) | on the spot %.0f s, longest %.0f: %s @ %s | gliding %.0f s | no progress %.0f s | inside %.0f s: %s | routes: %s", e.name, e.far, e.walks, e.failed,
				e.straight, e.march, e.longest, top(e.why, 3), top(e.spots, 3), e.glide, e.stuck, e.inside, top(e.hits, 3), top(e.routes, 3)))
		end
	end
	return table.concat(out, "\n")
end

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
	-- (a FAIL gets one second look 2.5 s later: a key, a hand or a machine in use can be between two states for a moment.
	-- A real fault is still there; the note says when the second look was needed)
	local function doctor(b, groups, opts, limit: number?, once: any)
		local rest = if type(once) == "function" then once else nil -- (takes out the lines that are fine)
		local start = table.clone(Check.KnownBy)
		local pass, fails, known, skips, first
		local held: { [string]: boolean }? = nil
		local function key(line: string): string return (string.gsub(line, "%d[%d%.]*", "#")) end
		-- up to 3 looks, 2.5 s apart: what passes by (an arm that swings, a key, a tip) is not a fault, a line in every look is
		for look = 1, if once == true then 1 else 3 do
			if look > 1 then task.wait(2.5) end
			local text, err = ask(limit or 30, "doctor", groups, opts or {})
			if err then
				if once == true or look == 3 then error(err, 0) end
				first = first or err
				fails = nil
				continue
			end
			Check.KnownBy = table.clone(start)
			pass, fails, known, skips = Check.ReadDoctor(text)
			if rest then fails = rest(b, fails) end
			local seen, stay = {}, {}
			for _, f in ipairs(fails) do
				seen[key(f)] = true
				if not held or held[key(f)] then table.insert(stay, f) end
			end
			fails, held = stay, seen
			if #fails == 0 then break end
			first = first or fails[1]
		end
		if first and #fails == 0 then b.note("2nd look needed: " .. cut(first, 60)) end
		b.pass(pass)
		b.row.known += known
		for _, f in ipairs(fails) do b.fail(f) end
		-- what the Doctor could not measure: fine for MAY_REST, a body far away is told, anything else is a FAIL
		local away = 0
		for _, k in ipairs(skips) do
			local check = string.match(k, "^%u+")
			if check == "BODY" and not string.find(k, player.Name, 1, true) then away += 1
			elseif not MAY_REST[check] then b.fail("not measured: " .. k) end
		end
		if away > 0 then b.away = away end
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
		if player:GetAttribute("FirstMinute") and not last then return end -- (the new start: it lies on the bench already, a reset would take it off)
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
	local Onboarding = require(ReplicatedStorage.Shared.Config.Onboarding)
	local function inTutorial(): boolean return (data().onboarding.tutorialStep or 0) < Onboarding.Done end
	-- the last two steps (buy the POWER BAR, beat Noodle Ned) end by themselves once the save has both: the client walks on.
	-- Setting the step by hand is refused by the game, and a player still in the tutorial hides switched-off prompts
	local function endTutorial(): boolean
		local d = data()
		if (tonumber(d.bar) or 0) < 1 then
			if (d.coins or 0) < 600 then PlayerData.AddCoins(player, 600) end
			PlayerData.BuyBar(player, "Iron")
		end
		if (tonumber(d.stats.beatNed) or 0) < 1 then PlayerData.SetStat(player, "beatNed", 1) end
		return waitFor(20, function() return not inTutorial() end)
	end
	local function ready(spurts: number)
		local d = data()
		if inTutorial() and not endTutorial() then error("still in the tutorial (step " .. tostring(d.onboarding.tutorialStep) .. "): this block needs a player who is through it", 0) end
		if d.growthSpurts < spurts then
			admin:Invoke("spurts", player.Name, spurts)
			task.wait(1.5)
			waitFor(8, function() return ask(3, "calm") == true end) -- (what a growth opens shows its card first)
		end
		-- Dex's tips come once the tutorial is over and shut or dim what is open: off with the game's own setting
		if d.settings.hints ~= "Off" then PlayerData.SetSettings(player, { hints = "Off", geneticsTipSeen = true, inventoryTipSeen = true }) end
		pcall(PlayerData.MarkOpenGuidesSeen, d)
		PlayerData.SetTable(player, "guides", d.guides)
	end
	-- a prompt that is off for a good reason: a machine somebody is on, and the boss whose turn it is (he stands on the stage)
	local function faces(b, when: string)
		local got = must(ask(5, "faces"))
		b.want(got.n > 0 and got.own, when .. "your own head was not found")
		for _, name in ipairs(got.blank) do b.fail(when .. "no face on " .. name .. ": the head has no picture") end
		b.pass(got.n)
	end
	local function restingPrompts(b, fails)
		local Story = require(ReplicatedStorage.Shared.Config.Story)
		local used, spare = {}, nil
		for _, m in ipairs(CollectionService:GetTagged("Machine")) do
			local o = m:FindFirstChild("Occupant")
			if m:IsDescendantOf(workspace) and ((o and o.Value) or m:GetAttribute("UserId")) then used[m.Name] = (used[m.Name] or 0) + 1 end
		end
		for _, x in ipairs(Story.Bullies) do if not spare and not Story.Beaten(data(), x.id) then spare = x.id end end
		local list = {}
		for _, f in ipairs(fails) do
			local ok = false
			if string.find(f, "Enabled false", 1, true) then
				for name, n in pairs(used) do if n > 0 and string.find(f, "." .. name .. ".", 1, true) then used[name] -= 1 ok = true break end end
				if spare and string.find(f, "NPCs." .. spare .. ".", 1, true) then ok = true end
				if player:GetAttribute("CheckOldSave") and string.find(f, ".BossPrompt", 1, true) then ok = true end -- (the save was swapped in this Play)
			end
			if ok then b.row.known += 1 Check.KnownBy.PROMPT = (Check.KnownBy.PROMPT or 0) + 1 else table.insert(list, f) end
		end
		return list
	end
	local function getOn(id: string): boolean
		set("TestEnterNear", nil)
		-- (30 Dec, one brick gym) the nearest one could stand in a club, and without the pass you are put out of it: go to the starter gym's own
		for _, m in ipairs(workspace.Gym.Machines:GetChildren()) do
			if m:GetAttribute("MachineId") == id and not m:GetAttribute("UserId") then root().CFrame = m:GetPivot() + Vector3.new(0, 4, 0) task.wait(0.3) break end
		end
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
		if grips and ok then doctor(b, { "grips" }, { seconds = 2 }, 8) end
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
			if w[2] == "advent" then task.delay(0.2, function() ReplicatedStorage.Remotes.Advent:FireClient(player, w[3]) end) end -- (its own way in: a server message)
			local got, err = ask(12, "window", w[2], w[3], w[4], w[5])
			task.wait(0.05)
			local bad = err or (got and got.why)
			if not bad and errorCount() > e0 then bad = "script error while it opened or closed: " .. order[#order].text end
			if bad then b.fail(w[1] .. ": " .. bad) else good += 1 b.pass() end
			if bad then ask(6, "reset") end
		end
		b.note(good .. " of " .. #list .. " windows open, draw, have an X and close")
	end

	------------------------------------------------------------------ the blocks: { name, time limit, in SHORT, fn }
	local B = {}
	table.insert(B, { "start", 50, true, function(b)
		b.want(waitFor(30, function() return player:GetAttribute("DataLoaded") end), "the save is not loaded after 30 s")
		assert(not PlayerData.IsPersistent(player), "this is a REAL save: stopped")
		must(ask(25, "play"))
		b.want(player.Character ~= nil and root() ~= nil, "no character after PLAY")
		-- (28 Dec) a new player's first look: from above, down at the first bench. It never ran, the menu still held the camera
		if inTutorial() and reps() == 0 and (data().onboarding.tutorialStep or 0) <= 1 and not player:GetAttribute("FirstMinute") then
			local look = must(ask(5, "firstLook"))
			b.want(look.down < -0.6, string.format("the first camera doesn't look down at the first bench: look y %.2f | want under -0.60", look.down))
			-- (28 Dec) the first arrow pointed left, beside the bench: from the spawn and three more spots it leads to the bench or is not there
			local home, bad = root().CFrame, {}
			-- (the last five are far away, east and west: there the strip may go round things, but it must end at the bench)
			local spots = { { 0, 0 }, { 0, 6 }, { 6, 5 }, { -7, 4 }, { 48, -21 }, { 38, 5 }, { -27, 4 }, { -32, -21 }, { 27, -2 } }
			for i, d in ipairs(spots) do
				if i > 1 then player.Character:PivotTo(home + Vector3.new(d[1], 0, d[2])) task.wait(1.6) end
				local a = must(ask(12, "trail"))
				if not a.outline then table.insert(bad, i .. ": no bench is outlined")
				elseif a.through ~= "" then table.insert(bad, i .. ": it runs through the " .. a.through)
				elseif i > 4 and (a.pieces == 0 or a.gap > 5) then table.insert(bad, string.format("%d: %d pieces, ends %.1f studs from the bench", i, a.pieces, a.gap))
				elseif i <= 4 and a.pieces > 0 and a.angle > 35 then table.insert(bad, string.format("%d: %d degrees off", i, a.angle)) end
			end
			player.Character:PivotTo(home)
			task.wait(1)
			b.want(#bad == 0, "the first floor arrow doesn't lead to the bench (spot " .. table.concat(bad, ", ") .. ") | want 35 degrees or less or no arrow, from far away an end within 5 studs")
		end
		b.note("in the gym " .. math.floor(workspace.DistributedGameTime) .. " s after Play started")
	end })
	-- (28 Dec) graphics level 1: four painted light layers on each other made the floor white
	table.insert(B, { "phonefloor", 70, false, function(b)
		-- (29 Dec) a phone is BOTH flags (the low flag alone is a slow PC, which keeps the PC floor: failed every FULL run).
		-- Off, on, off, on: a graphics change in the middle of a game must not bring the old floor back
		local before, mobile = workspace:GetAttribute("TestLowEnd"), workspace:GetAttribute("TestMobile")
		for _ = 1, 2 do
			set("TestLowEnd", false) set("TestMobile", false)
			task.wait(7)
			set("TestMobile", true) set("TestLowEnd", true)
			task.wait(9)
		end
		local got = ask(6, "floorLayers")
		set("TestLowEnd", before)
		task.wait(7)
		set("TestMobile", mobile)
		must(got)
		b.want(got.phone and got.floors > 8, string.format("phone look %s, floor pieces found %d | want true, over 8", tostring(got.phone), got.floors))
		b.want(got.dark >= 80, string.format("the floor is too dark on a phone: %s is %d of 255 | want 80 or more (black on the owner's phone at 51)", got.darkName, got.dark))
		b.want(got.tiles == 0, got.tiles .. " painted light pictures show on a phone | want 0")
		-- (28 Dec) from graphics 5 up the real lamps shone on top of the painted light: floor brightness 31 -> 120
		b.want(got.lamps > 40 and got.lampLight <= 0.08, string.format("%d hall lamps still shine at %.2f on average over the painted floor | want over 40 lamps (one brick gym since 30 Dec), 0.08 or less", got.lamps, got.lampLight))
		b.note(string.format("%d floor pieces, darkest %d, %d pictures, lamps %.2f", got.floors, got.dark, got.tiles, got.lampLight))
		task.wait(5)
	end })
	-- (28 Dec, owner: "i think npcs max height should be 6'6 too") sole to top of head; statues left out
	table.insert(B, { "heights", 40, true, function(b)
		local Server = game:GetService("ServerScriptService").Server
		local Npc, Trainers = require(Server.NpcService), require(ReplicatedStorage.Shared.Config.Trainers)
		local cap = require(ReplicatedStorage.Shared.Config.GrowthSpurts).MaxHeightInches
		local seen, tallest, who = 0, 0, "nobody"
		local function look(name: string, model: Instance, times: number?)
			local inches = Check.Inches(model)
			if not inches then return end
			inches *= times or 1
			seen += 1
			if inches > tallest then tallest, who = inches, name end
			b.want(inches <= cap + 0.5, string.format("%s stands %.1f inches tall | want %d or less", name, inches, cap))
		end
		for _, h in ipairs(workspace:GetDescendants()) do
			local m = h:IsA("Humanoid") and h.Parent
			if m and m:IsA("Model") and not Players:GetPlayerFromCharacter(m) and m.Name ~= "FrostTitanStatue" then look(m.Name, m) end
		end
		local shown = game:GetService("ServerStorage"):WaitForChild("TrainerModels", 20)
		waitFor(20, function() return shown ~= nil and #shown:GetChildren() >= #Trainers.List end)
		b.want(shown ~= nil and #shown:GetChildren() >= #Trainers.List, "not every trainer has a model to measure")
		for _, m in ipairs(if shown then shown:GetChildren() else {}) do
			local last = #Trainers.Stages
			look(m.Name .. " fully evolved", m, if Trainers.StageScale then Trainers.StageScale(m.Name, last) else 1 + Trainers.FollowerScalePerStage * (last - 1))
		end
		-- a list that asks for a giant still gets 6'6": both ways an NPC gets a size
		local made = Npc.Build({ name = "HeightTest", scale = { height = 1.9, width = 1, depth = 1, head = 1 } }, CFrame.new(0, -300, 0))
		made.Parent = workspace
		look("an NPC built at 9'6\"", made)
		Npc.ApplyBody(made, 1.9, 1)
		look("an NPC resized to 9'6\"", made)
		made:Destroy()
		b.want(seen >= 20, "only " .. seen .. " people measured | want 20 or more")
		b.note(string.format("%d people, tallest %s %.1f inches", seen, who, tallest))
	end })
	-- the new first minute (26 Dec). Workspace.TestStart = "new" before Play: played to its end with the real LIFT / GROW! code. Else: nothing of it may show
	table.insert(B, { "newstart", 110, true, function(b)
		if not ReplicatedStorage.Shared:FindFirstChild("FirstMinuteFlow") then return b.skip("not in this version") end
		local o = data().onboarding
		local f = must(ask(4, "first"))
		if o.start ~= "new" then
			b.want(not f.on and not f.step and not f.button and not f.card, string.format("the old start, but the new first minute runs: step %s, button %s, card %s", tostring(f.step), tostring(f.button), tostring(f.card)))
			return b.note("old start: nothing of the new first minute is there")
		end
		if reps() > 0 or data().growthSpurts > 0 then return b.skip("not a new player any more: needs a new Play") end
		must(ask(4, "firstWatch"))
		local t0 = os.clock()
		local function on(step: string?, limit: number): boolean
			b.at = step or "the end"
			return b.want(waitFor(limit, function() return player:GetAttribute("FirstStep") == step end), string.format("%s: not there after %d s, it is at %s", step or "the end", limit, tostring(player:GetAttribute("FirstStep")))) == true
		end
		local function button(name: string, limit: number)
			local got
			b.want(waitFor(limit, function() got = ask(3, "first") return got and got.button == name end), string.format("%s: the button is %s after %d s | want %s", b.at, tostring(got and got.button), limit, name))
		end
		local function tapOn(step: string, limit: number)
			local n, at, slow, where = reps(), os.clock(), 0, 0
			waitFor(limit, function()
				ask(3, "firstTap")
				task.wait(if step == "Race" then 0.9 else 0.3) -- (a child's pace: hammering hid 3.6 s of dead LIFT! after the 95 lb record)
				local now = reps()
				if player:GetAttribute("FirstStep") == step then
					if os.clock() - at > slow then slow, where = os.clock() - at, now end
					if now ~= n then n, at = now, os.clock() end
				end
				return player:GetAttribute("FirstStep") ~= step
			end)
			-- (one rep takes 0.5 to 1 s; with a longer gap a child thinks the button is broken)
			b.want(slow < 2.2, string.format("%s: tapping all the time, but %.1f s without a rep after rep %d | want under 2.2", step, slow, where))
		end
		if not on("Bench", 6) then return end
		b.want(waitFor(6, function() return player:GetAttribute("OnMachine") == true end), "not on the bench 6 s after PLAY")
		button("LiftButton", 3)
		tapOn("Bench", 35)
		if not on("Ready", 1) then return end
		b.want(reps() >= 10 and reps() <= 12, "GROW! after " .. reps() .. " reps | want 10")
		button("Grow", 3)
		task.wait(0.6)
		must(ask(3, "firstTap"))
		b.want(waitFor(20, function() ask(3, "firstTap") return data().growthSpurts == 1 end), "not grown 20 s after GROW!")
		if not on("Ned", 20) then return end
		if (tonumber(ReplicatedStorage.Shared.Config.GrowthSpurts:GetAttribute("FirstGrowth")) or 0) > 0 then
			b.want(waitFor(4, function() return ((ask(3, "first") or {}).size or 0) >= 6 end), "the body after the first growth: size " .. tostring((ask(3, "first") or {}).size) .. " | want 6") -- (only the client knows the size)
		end
		if not on("Race", 14) then return end
		button("LiftButton", 3)
		tapOn("Race", 35)
		if not on("Coins", 1) then return end
		b.want((tonumber(data().stats.beatNed) or 0) >= 1 and (data().coins or 0) >= 1000, "Ned beaten, but coins " .. tostring(data().coins) .. " | want 1000 or more")
		if not on("Shop", 12) then return end
		b.want(waitFor(3, function() return (ask(3, "first") or {}).card == true end), "no POWER BAR card")
		ask(3, "firstSay", "buy")
		b.want(waitFor(5, function() return (tonumber(data().bar) or 0) >= 1 end), "the POWER BAR is not in the save 5 s after the buy")
		on(nil, 5)
		b.want(waitFor(1.5, function() return player:GetAttribute("OnMachine") ~= true end), "it is over, but the child still lies there: no LIFT and the whole old lift screen at once")
		local seen = ask(4, "firstWatch", true) or { bad = { "the watcher did not answer" } }
		for _, x in ipairs(seen.bad) do b.fail(x) end
		b.want(player:GetAttribute("FirstMinute") == nil, "it is over, but the player still has FirstMinute")
		b.want(waitFor(10, function() return string.find(string.lower(ask(3, "firstNext") or ""), "to train", 1, true) ~= nil end), "10 s after it nothing says what to do next (Tap here to train ...)")
		b.want(endTutorial(), "the tutorial does not end after it (step " .. tostring(data().onboarding.tutorialStep) .. ")")
		b.note(string.format("bench, 10 reps, growth, Ned, coins, POWER BAR, end in %d s; %d looks for Robux and two things to tap", os.clock() - t0, seen.n or 0))
	end })
	table.insert(B, { "firstmin", 100, true, function(b)
		if data().onboarding.start == "new" then return b.skip("the new start: see newstart") end
		if data().growthSpurts > 0 or reps() > 0 then return b.skip("not a new player any more: needs a new Play") end
		local t0, step0, last = os.clock(), data().onboarding.tutorialStep or 0, 99
		for i, s in ipairs(require(ReplicatedStorage.Shared.Config.Onboarding).Steps) do if s.id == "GrowthSpurt1" then last = i end end
		for _, s in ipairs({ { "FlatBench", 5 }, { "SquatRack", 3 }, { "CrunchBench", 3 }, { "PullUpBar", 3 } }) do
			local before = data().onboarding.tutorialStep or 0
			lift(b, s[1], s[2], 22)
			b.want(waitFor(4, function() local step = data().onboarding.tutorialStep or 0 return step > before or step >= last end),
				string.format("tutorial stays at step %d after %d reps on %s", before, s[2], s[1]))
		end
		reset()
		b.at = "walking"
		local steps = must(ask(12, "walk"))
		b.want(steps >= 4, string.format("cannot walk after getting off the machine: %.1f studs in 1.5 s, all four ways | want 4", steps))
		b.at = "first growth"
		admin:Invoke("muscle", player.Name, "all", 1e9) -- (cut to this Growth Spurt's cap = what the first growth asks for)
		task.wait(0.3)
		local h0 = root() and root().Size.Y or 0
		must(ask(5, "grow"))
		b.want(waitFor(12, function() return data().growthSpurts == 1 end), "Growth Spurt 1 not given 12 s after GROW")
		b.want(waitFor(10, function() return ask(3, "calm") == true end), "the camera or the screen is still held 10 s after the growth")
		b.at = "the end of the tutorial"
		b.want(endTutorial(), "bar bought and Ned beaten, but the tutorial stays at step " .. tostring(data().onboarding.tutorialStep) .. " for 20 s")
		b.note(string.format("%d reps on 4 machines, walked off, first growth, tutorial step %d to its end (bar and Ned given by the server), %d s", b.reps or 0, step0, os.clock() - t0))
	end })
	table.insert(B, { "machines", 20, true, function(b)
		waitFor(6, function() return #CollectionService:GetTagged("Machine") >= 100 end)
		doctor(b, { "machines" }, {}, 5)
		b.note(must(ask(5, "machines")))
	end })
	table.insert(B, { "people", 40, true, function(b)
		ready(1)
		doctor(b, { "bodies", "bodydrawn", "npcstage", "headless", "clothes", "outfit", "trainer" }, {}, 35)
		faces(b, "")
		b.note(b.row.passes .. " body, head, face, clothes and trainer checks" .. (if b.away then ", " .. b.away .. " bodies not drawn from here" else ""))
	end })
	table.insert(B, { "prompts", 25, true, function(b)
		ready(1)
		doctor(b, { "prompts", "guide" }, {}, 20, restingPrompts)
		b.note(b.row.passes .. " prompt, key and lock checks at Growth Spurt " .. data().growthSpurts)
	end })
	table.insert(B, { "hud", 40, true, function(b)
		ready(9) -- (every menu button is open by then)
		local up
		if not b.want(waitFor(20, function() up = ask(3, "hud") return up and up.n >= HUD_THINGS and not up.dim end),
			string.format("the walking HUD is not free on the screen 20 s after everything was closed: %s things drawn (want %d), in front: %s, a tip dims the screen: %s", tostring(up and up.n), HUD_THINGS, tostring(up and up.on), tostring(up and up.dim))) then return end
		for _, lifting in ipairs({ false, true }) do
			if lifting then b.want(getOn("FlatBench"), "FlatBench: not on it") task.wait(1.2) end
			for _, size in ipairs({ false, PHONE, SMALL }) do
				local label = (if size then size.X .. "x" .. size.Y else "this window") .. (if lifting then ", on the bench" else ", walking")
				b.at = label
				set("TestPhoneSize", if size then size else nil)
				task.wait(0.8)
				doctor(b, { "ui" }, { uiLabel = label })
				local seen
				waitFor(4, function() seen = must(ask(5, "hud")) return seen.menu >= MENU_BUTTONS and #seen.off == 0 end)
				for _, x in ipairs(seen.off) do b.fail(label .. ": " .. x .. " is off the screen") end
				if not lifting then b.want(seen.menu >= MENU_BUTTONS, string.format("%s: %d menu buttons on the screen | want %d (Shop, Body, Items, More)", label, seen.menu, MENU_BUTTONS)) end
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
		if require(ReplicatedStorage.Shared.Config.Advent).PassOnly then return b.skip("Christmas is the pass only (30 Dec): no shop, no calendar, no North Star") end
		ready(9)
		-- (27 Dec) the North Star offer ends: while it runs its page must open, after its end "no" is the right answer
		local item = require(ReplicatedStorage.Shared.Config.Limiteds).ByKey.NorthStar
		if not (item and item.endsAt and os.time() >= item.endsAt) then return windows(b, Check.Xmas) end
		windows(b, { Check.Xmas[1], Check.Xmas[2] })
		b.at = "North Star"
		b.want(waitFor(10, function() return ReplicatedStorage:GetAttribute("Limited_NorthStar_State") == "ended" end), "North Star: its time is over, but the state isn't \"ended\"")
		if not b.want(not must(ask(4, "offerPage")).open, "North Star: the offer is over, but its page still opens") then ask(6, "reset") end
		b.note("2 of 2 windows; the North Star offer is over and says no")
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
			faces(b, "")
			for i = before + 1, #b.row.fails do b.row.fails[i] = "GS" .. n .. " " .. b.row.fails[i] end
		end
		b.note("body, head and clothes at Growth Spurt 1, 5, 13, 19, 25")
	end })
	table.insert(B, { "reps", 110, false, function(b)
		ready(9)
		for _, id in ipairs({ "FlatBench", "SquatRack", "Deadlift", "OverheadPress", "LegPress" }) do lift(b, id, 3, 15, true) end
		local n = b.reps or 0
		local c0 = data().coins or 0
		lift(b, "FlatBench", 11, 45)
		b.want(waitFor(3, function() return (data().coins or 0) > c0 end), string.format("a finished set (10 reps) pays no coins: %d before, %d after %d reps on FlatBench", c0, data().coins or 0, (b.reps or 0) - n))
		b.note(n .. " reps on 5 machines: counted, EXP paid, hands on the bar; one whole set: +" .. (data().coins or 0) - c0 .. " coins")
	end })
	table.insert(B, { "bosses", 60, false, function(b)
		ready(1)
		if player:GetAttribute("CheckOldSave") then return b.skip("the old-save block has swapped the save in this Play: needs a new Play") end
		-- (the boss whose turn it is has his own copy on the stage for this player, so the one that walks about is hidden)
		local Story = require(ReplicatedStorage.Shared.Config.Story)
		local function real(fails, when: string)
			local spare = nil
			for _, x in ipairs(Story.Bullies) do if not Story.Beaten(data(), x.id) then spare = x.id break end end
			local list = {}
			for _, f in ipairs(fails) do
				if spare and string.find(f, "NPCs." .. spare, 1, true) and (string.find(f, "body HIDDEN", 1, true) or string.find(f, "MaxDistance 0.00", 1, true)) then b.row.known += 1
				else table.insert(list, when .. f) end
			end
			return list
		end
		for try = 1, 3 do -- (a boss who is in a scene has his body or name put away for a moment)
			b.row.fails = {}
			b.row.fails = real(select(2, doctor(b, { "bosses" }, {}, 20, true)), "")
			if #b.row.fails == 0 then break end
			task.wait(3)
		end
		set("TestStoryBeat", "Benny")
		task.wait(14)
		local tries, fails = 0, nil
		repeat
			local text = must(ask(20, "doctor", { "bosses" }, {}))
			fails = real(select(2, Check.ReadDoctor(text)), "after Benny is beaten: ")
			tries += 1
			if #fails > 0 then task.wait(4) end
		until #fails == 0 or tries == 3
		for _, f in ipairs(fails) do b.fail(f) end
		b.note("the 6 bosses, their locks, Benny after you beat him")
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
		player:SetAttribute("CheckOldSave", true)
		local ok = waitFor(15, function() local d = data() return d ~= nil and d ~= before and d.dataVersion == 3 end)
		for _, name in ipairs({ "TestHallOfFame", "TestStars", "TestDataVersion", "TestQuiet" }) do set(name, nil) end
		if not b.want(ok, "an old save did not load to version 3 in 15 s") then return end
		assert(not PlayerData.IsPersistent(player), "REAL save after the load: stopped")
		local Alters = require(ReplicatedStorage.Shared.Config.Alters)
		PlayerData.GrantVariant(player, "Zombie")
		PlayerData.SetTable(player, "giftCredits", { VIP = 1 })
		local hook = game:GetService("ServerStorage"):FindFirstChild("LimitedTest")
		if hook then hook:Invoke("grant", player, "NorthStar") end
		pcall(PlayerData.MakeLegend, player) -- (the Hall of Fame service does this once, at the join: this save came later)
		waitFor(12, function() local d = data() return type(d.runCards) == "table" and d.runCards.sunset == true and (d.coins or 0) >= 475000 end)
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
		faces(b, "after the load: ")
		b.note("version 0 to 3: stars, size, skin, gift, limited, coins, the body after it")
	end })
	------------------------------------------------------------------ (26 Dec, three owner reports)
	-- where `at` stands on the floor: the spot for the player's root
	local function standOn(x: number, z: number, y: number?): CFrame
		local r, h = root(), player.Character:FindFirstChildOfClass("Humanoid")
		local p = RaycastParams.new()
		p.FilterDescendantsInstances = { player.Character }
		p.RespectCanCollide = true
		local hit = workspace:Raycast(Vector3.new(x, y or 8, z), Vector3.new(0, -40, 0), p)
		return CFrame.new(x, (if hit then hit.Position.Y else 0) + r.Size.Y / 2 + h.HipHeight + 0.3, z)
	end
	-- "how do i take off this ugly skin", "i dont see gingerbread": the worn skin is the first card in Items, and its button takes it off at once
	table.insert(B, { "skins", 150, true, function(b)
		ready(3)
		local x = if type(data().xmas) == "table" then table.clone(data().xmas) else {}
		x.unlocks = if type(x.unlocks) == "table" then table.clone(x.unlocks) else {}
		x.unlocks.Gingerbread, x.unlocks.FrostTitan = true, true
		PlayerData.SetTable(player, "xmas", x)
		local Alters = require(ReplicatedStorage.Shared.Config.Alters)
		local alter = table.clone(data().alter or {})
		alter.highest, alter.equipped, alter.variant = math.max(tonumber(alter.highest) or 0, 15), 0, nil
		PlayerData.SetTable(player, "alter", alter)
		local highest = alter.highest
		require(game:GetService("ServerScriptService").Server.BodyService).Rebuild(player)
		task.wait(1)
		-- the four saves there are: a Christmas skin over an old Body Alter, only the alter, only a Christmas skin, nothing. One tap = your own body
		for _, case in ipairs({ { "Gingerbread over Gold", 15, "Gingerbread" }, { "Gold", 15 }, { "Frost Titan", 0, "FrostTitan" }, { "nothing on", 0 } }) do
			b.at = case[1]
			do -- (28 Dec, owner: only the real skins) Gold in an old save: never on you, never on the page, and still in the save afterwards
				local old = table.clone(data().alter or {})
				old.equipped, old.variant = case[2], nil
				old.variants = table.clone(old.variants or {})
				old.variants.Inferno, old.variants.Frostbite = true, true
				PlayerData.SetTable(player, "alter", old)
				require(game:GetService("ServerScriptService").Server.BodyService).Rebuild(player)
				task.wait(1)
			end
			local got = must(ask(95, "skin", case[2], case[3], Alters.List[15].id))
			for _, f in ipairs(got.fails) do b.fail(case[1] .. ": " .. f) end
			b.pass(got.passes)
			local d = data().alter or {}
			b.want(d.variant == nil, case[1] .. ": the save still wears " .. tostring(d.variant) .. " (it is back after a rejoin)")
			b.want((tonumber(d.equipped) or 0) == case[2], case[1] .. ": the old look in the save was changed to " .. tostring(d.equipped))
			b.want(d.highest == highest and Alters.OwnsSkin(data(), 15) and Alters.OwnsVariant(data(), "Gingerbread"), case[1] .. ": a skin you own is lost")
			b.want(player:GetAttribute("Alter") == nil, case[1] .. ": the server still puts it on (attribute Alter)")
			if got.off then b.note(string.format("%s off in %.1f s", case[1], got.off)) end
		end
		-- the body is made again from the save (as at a join): still your own
		player:LoadCharacter()
		waitFor(8, function() return player.Character and player.Character:FindFirstChild("UpperTorso") end)
		task.wait(3)
		b.want(player:GetAttribute("Alter") == nil, "a new body from the same save wears a skin again")
		waitFor(12, function() return ask(3, "calm") == true end)
	end })
	-- "also i can skate in gym": the map itself is measured (a roof over the spot and 6 studs all round it = a building), so a rebuilt map FAILs here
	table.insert(B, { "skate", 45, true, function(b)
		ready(1)
		local Town = require(ReplicatedStorage.Shared.Config.Town)
		local p = RaycastParams.new()
		p.FilterDescendantsInstances = { workspace.NPCs, player.Character }
		local function roof(x: number, z: number): boolean
			local from, left = Vector3.new(x, 3.5, z), 55
			for _ = 1, 6 do
				local hit = workspace:Raycast(from, Vector3.new(0, left, 0), p)
				if not hit then return false end
				if hit.Instance.Transparency < 0.9 then return true end
				left -= hit.Position.Y - from.Y + 0.05
				from = hit.Position + Vector3.new(0, 0.05, 0)
			end
			return false
		end
		local under, inside, bad = {}, 0, {}
		for x = -168, 192, 6 do
			for z = -120, 252, 6 do under[x .. "," .. z] = roof(x, z) end
			if x % 60 == 0 then task.wait() end
		end
		for x = -162, 186, 6 do
			for z = -114, 246, 6 do
				local all = true
				for dx = -6, 6, 6 do for dz = -6, 6, 6 do all = all and under[(x + dx) .. "," .. (z + dz)] end end
				if all then
					inside += 1
					if Town.IsOutdoors(Vector3.new(x, 4, z)) then table.insert(bad, x .. "," .. z) end
				end
			end
		end
		b.want(inside > 350, "only " .. inside .. " spots under a roof found: this check does not see the buildings any more")
		if #bad > 0 then b.fail(#bad .. " of " .. inside .. " spots inside a building allow skating (x,z): " .. table.concat(bad, "  ", 1, math.min(8, #bad))) else b.pass(inside) end
		local OUT = { { "under the canopy", 0, 23 }, { "street", 0, 45 }, { "street west", -120, 45 }, { "street east", 120, 45 }, { "beside the gym", -170, 8 }, { "plaza", 0, 75 }, { "Hall of Fame steps", 0, 95 },
			{ "west car park", -135, 119 }, { "east car park", 155, 119 }, { "skate park", -120, 210 }, { "court", 100, 200 }, { "beach", 0, 215 }, { "beach west", -60, 230 }, { "east side", 185, 60 } }
		for _, o in ipairs(OUT) do b.want(Town.IsOutdoors(Vector3.new(o[2], 4, o[3])), "outside, but no skating: " .. o[1] .. " (" .. o[2] .. ", " .. o[3] .. ")") end
		-- in through a door: the board goes; and it does not start in there
		for _, d in ipairs({ { "gym", 0, 34, 0, 6 }, { "Pump Shop", -52, 119, -72, 119 }, { "Hall of Fame", 0, 88, 0, 110 }, { "clothes shop", 82, 46, 82, 60 } }) do
			b.at = d[1]
			player.Character:PivotTo(standOn(d[2], d[3]))
			task.wait(0.4)
			ask(3, "skate", true)
			if not b.want(waitFor(2, function() return player:GetAttribute("Skating") == true end), d[1] .. ": no board in front of its door") then continue end
			player.Character:PivotTo(standOn(d[4], d[5]))
			b.want(waitFor(1.5, function() return player:GetAttribute("Skating") ~= true end), d[1] .. ": still on the board 1.5 s after riding in")
			ask(3, "skate", true)
			task.wait(0.4)
			b.want(player:GetAttribute("Skating") ~= true, d[1] .. ": the board starts inside")
			ask(3, "skate", false)
		end
		b.note(string.format("%d spots under roofs, %d outside, in through 4 doors", inside, #OUT))
	end })
	-- "Coral Deck and Black Tank Top have no picture": a card in Items without one. The rank page: the bar and the words say the same numbers.
	-- The Physique window: your own body in it. Your own outline: faint, and not drawn through things
	table.insert(B, { "bag", 60, true, function(b)
		ready(3)
		local Cosmetics, Body = require(ReplicatedStorage.Shared.Config.Cosmetics), require(ReplicatedStorage.Shared.Config.Body)
		local c = table.clone(data().cosmetics or {})
		c.owned = table.clone(c.owned or {})
		for _, item in ipairs(Cosmetics.Items) do c.owned[item.id] = c.owned[item.id] or true end
		for _, x in ipairs(Body.ShortsColors) do c.owned["Shorts_" .. x.id] = true end
		for _, x in ipairs(Body.Tops) do c.owned["Top_" .. x.id] = true end
		local before = data().cosmetics
		PlayerData.SetTable(player, "cosmetics", c)
		local held = { LiftRank = player:GetAttribute("LiftRank"), LiftTotal = player:GetAttribute("LiftTotal") }
		player:SetAttribute("LiftRank", 11) -- GOLIATH, reached with an old, lower total
		player:SetAttribute("LiftTotal", 3274)
		task.wait(1)
		local got, err = ask(45, "bag")
		PlayerData.SetTable(player, "cosmetics", before)
		for key in pairs({ LiftRank = 1, LiftTotal = 1 }) do player:SetAttribute(key, held[key]) end
		must(got, err)
		for _, f in ipairs(got.fails) do b.fail(f) end
		b.pass(got.passes)
		b.note(got.note)
	end })
	-- "npcs stand inside each other": two beaten bosses on one spot have to part, also with nobody near (they are parked then, and you walk up to
	-- them like that)
	table.insert(B, { "apart", 90, false, function(b)
		ready(1)
		local bosses = {}
		player.Character:PivotTo(standOn(0, 215))
		waitFor(40, function() -- (far from everybody: whoever is off his machine is parked)
			bosses = {}
			for _, m in ipairs(workspace.NPCs:GetChildren()) do
				local r = m:GetAttribute("BossRoam") and m:FindFirstChild("HumanoidRootPart")
				if r and r.Anchored and not m:GetAttribute("OnMachine") and not m:FindFirstChildOfClass("Humanoid").SeatPart then table.insert(bosses, m) end
			end
			return #bosses >= 4
		end)
		table.sort(bosses, function(x, y) return x.Name < y.Name end)
		if not b.want(#bosses >= 4, "only " .. #bosses .. " bosses stand free in 40 s") then return end
		local pairs2 = { { bosses[1], bosses[2] }, { bosses[3], bosses[4] } }
		local home = {}
		for i, two in ipairs(pairs2) do
			local at = standOn(if i == 1 then 0 else -30, 0)
			for _, m in ipairs(two) do
				home[m] = m:GetPivot()
				m.HumanoidRootPart.AssemblyLinearVelocity = Vector3.new(-8, 0, 0) -- (parked in mid-step he keeps that speed: the first fix took him for somebody walking past)
				m:PivotTo(CFrame.new(at.X, m.HumanoidRootPart.Position.Y, at.Z))
			end
		end
		local function gap(two): number
			local d = two[1].HumanoidRootPart.Position - two[2].HumanoidRootPart.Position
			return Vector3.new(d.X, 0, d.Z).Magnitude
		end
		local t0, seen = os.clock(), {}
		waitFor(20, function()
			for i, two in ipairs(pairs2) do if not seen[i] and gap(two) >= 4.4 then seen[i] = os.clock() - t0 end end
			return seen[1] and seen[2]
		end)
		for i, two in ipairs(pairs2) do b.want(seen[i], string.format("%s and %s still stand in each other after 20 s (%.1f studs)", two[1].Name, two[2].Name, gap(two))) end
		if seen[1] and seen[2] then b.note(string.format("two on one spot part in %.0f and %.0f s", seen[1], seen[2])) end
		for m, cf in pairs(home) do if not (seen[1] and seen[2]) then m:PivotTo(cf) end end
	end })
	-- "npcs always run into some stuff, walk in place, gets stuck": nobody's legs may walk while he stands, nobody may get stuck
	-- (27 Dec, owner: "This is bad") what is worn fits the body: the North Star dragon close beside the head, never before the face,
	-- his star on the back, and a belt that goes round the back too (the lower back's depth measured on the body's meshes)
	table.insert(B, { "wear", 60, false, function(b)
		ready(1)
		local Limited = require(game:GetService("ServerScriptService").Server.LimitedService)
		local Cosmetics = require(game:GetService("ServerScriptService").Server.CosmeticService)
		local had = player:GetAttribute("Limited_NorthStar") ~= nil
		if not had then Limited.AdminGive(player, "NorthStar") end
		pcall(Cosmetics.Grant, player, "BeltRed", true)
		for _, size in ipairs({ { 0, 1 }, { 12, 1.3 }, { 25, 1.73 } }) do
			b.at = "Growth Spurt " .. size[1]
			admin:Invoke("spurts", player.Name, size[1])
			task.wait(5)
			local g = must(ask(6, "wear"))
			for _ = 1, 8 do if g.belt then break end task.wait(1) g = must(ask(6, "wear")) end -- (after a new body the dragon is built again)
			b.want(not g.bareTop, string.format("size %d: no shirt seen from above, the shoulders are bare", size[1]))
			b.want(g.belt and g.belt >= size[2], string.format("size %d: the belt's back reaches %s, the lower back %.2f: it sinks in", size[1], tostring(g.belt), size[2]))
			b.want(not g.dragon and not g.star and #g.things == 0, string.format("size %d: North Star still wears solid things: %s", size[1], if #g.things > 0 then table.concat(g.things, ", ") else "dragon or star"))
			b.note(string.format("%d: belt %.2f", size[1], g.belt or -1))
		end
		if not had then Limited.AdminTake(player, "NorthStar") end
	end })
	-- (27 Dec) an offer that ends leaves nothing behind: no stand, no page, no card for who doesn't own it; a new one brings the stand back
	table.insert(B, { "offer", 60, false, function(b)
		local Limiteds = require(ReplicatedStorage.Shared.Config.Limiteds)
		local gym, old = workspace.Gym, {}
		for _, item in ipairs(Limiteds.List) do old[item] = item.endsAt end
		local function ends(inSeconds: number)
			local t = os.time() + inSeconds
			for item in pairs(old) do item.endsAt = t end
			must(ask(4, "offerEnds", t))
		end
		local function standIs(on: boolean): boolean
			return waitFor(14, function() return (gym:FindFirstChild("NorthStarStand") ~= nil) == on and (gym:FindFirstChild("NorthStarStandV6") ~= nil) == on end)
		end
		ends(3600)
		b.want(standIs(true), "an offer runs, but its stand isn't there")
		must(ask(4, "offerPage"))
		ends(-5)
		b.want(standIs(false), "the offer is over, but its stand is still there")
		b.want(waitFor(30, function() return ReplicatedStorage:GetAttribute("Limited_NorthStar_State") == "ended" end), "the state isn't \"ended\" 30 s after the end")
		task.wait(1)
		local g = must(ask(8, "offerLeft"))
		b.want(not g.open, "the page of the offer is still open after its end")
		b.want(not g.opens, "the page of the offer can still be opened after its end")
		b.want(player:GetAttribute("Limited_NorthStar") ~= nil or #g.cards == 0, "still in the shop: " .. table.concat(g.cards, ", "))
		for item, t in pairs(old) do item.endsAt = t end
		ask(4, "offerEnds", nil)
	end })
	-- (27 Dec, owner "Yes, build them") the calm auras are light only: nothing solid, nothing on the floor, half while lifting, gone in first
	-- person, the white line round you off, and a moment on the big rep. Then the ABSOLUTE ZERO offer: nothing of it shows while it is off
	table.insert(B, { "calm", 150, false, function(b)
		ready(1)
		for _, look in ipairs({ "north_star", "absolute_zero", "whiteout" }) do
			b.at = look
			local g = must(ask(20, "calmLight", look))
			b.want(g.light > 10, look .. ": no light round the body (" .. g.why .. ")")
			b.want(g.solid == "", look .. ": solid things worn: " .. g.solid)
			b.want(g.floor == "", look .. ": light on the floor or cards in the air: " .. g.floor)
			b.want(g.line >= 0.8, string.format("%s: the white line round you still shows (%.2f clear)", look, g.line))
			b.want(g.lift > 0.4 and g.lift < 0.6, string.format("%s: %.2f of the light while lifting | about half", look, g.lift))
			b.want(g.first == 0, string.format("%s: %.0f lights a second in first person | none", look, g.first))
			b.want(g.moment, look .. ": no moment on the big rep")
			b.want(g.reps == "", look .. ": its lift effects put things on the floor or round you: " .. g.reps)
			b.note(string.format("%s %.0f a second", look, g.light))
		end
		b.at = "offer off"
		local Limiteds = require(ReplicatedStorage.Shared.Config.Limiteds)
		local az, wo = Limiteds.ByKey.AbsoluteZero, Limiteds.ByKey.Whiteout
		b.want(az and wo, "ABSOLUTE ZERO or WHITEOUT is not in Config.Limiteds")
		if not (az and wo) then return end
		local gym = workspace.Gym
		local off = az.startsAt == math.huge
		if off then
			local g = must(ask(8, "azLeft"))
			b.want(not g.opens and #g.cards == 0, "the offer is off, but it shows: " .. table.concat(g.cards, ", "))
			b.want(ReplicatedStorage:GetAttribute("Limited_AbsoluteZero_State") == "off", "the offer is off, but its state is " .. tostring(ReplicatedStorage:GetAttribute("Limited_AbsoluteZero_State")))
		end
		-- on for a moment, on this test server only
		b.at = "offer on"
		local was = { az.startsAt, az.endsAt }
		for _, item in ipairs({ az, wo }) do item.startsAt, item.endsAt = os.time() - 5, os.time() + 3600 end
		must(ask(4, "azOn", true))
		b.want(waitFor(14, function() return gym:FindFirstChild("NorthStarStandV6") ~= nil end), "the offer runs, but its stand isn't there")
		b.want(waitFor(14, function() return ReplicatedStorage:GetAttribute("Limited_AbsoluteZero_State") == "on" end), "the offer runs, but its state isn't \"on\"")
		local p = must(ask(45, "azPage", not off))
		-- (a stand that was away when you joined stays undressed; in a real server the offer runs from the first second: set AbsoluteZeroStart in Edit to test it)
		if off then b.note("stand's body not looked at (the offer was off at the start)") else
			b.want(p.stand == "absolute_zero", "the stand's body wears " .. tostring(p.stand))
			b.want(p.standLight, "the stand's body has no light")
		end
		b.want(p.cards == "AbsoluteZero, Whiteout", "the page sells: " .. p.cards)
		b.want(p.live, "your picture on the page has no light round it")
		b.want(p.title, "the page's name isn't ABSOLUTE ZERO")
		-- owned: worn, its perks count, and the bag has it
		local Limited = require(game:GetService("ServerScriptService").Server.LimitedService)
		local had, stamina = player:GetAttribute("Aura"), player:GetAttribute("MaxStamina")
		if Limited.AdminGive(player, "AbsoluteZero") then
			b.want(waitFor(4, function() return player.Character and player.Character:GetAttribute("EquippedAura") == "absolute_zero" end), "bought, but not worn")
			b.want(require(ReplicatedStorage.Shared.Config.Auras).Perk("AbsoluteZero", "maxStamina") == 0.6, "its stamina perk is missing")
			b.note("max stamina " .. tostring(stamina) .. " -> " .. tostring(player:GetAttribute("MaxStamina")))
			Limited.AdminTake(player, "AbsoluteZero")
		end
		for _, item in ipairs({ az, wo }) do item.startsAt, item.endsAt = was[1], was[2] end
		must(ask(4, "azOn", false))
		b.want(not off or waitFor(20, function() return gym:FindFirstChild("NorthStarStandV6") == nil end), "the offer is off again, but its stand is still there")
	end })
	table.insert(B, { "roam", 150, false, function(b)
		ready(1)
		local places = { standOn(-20, -30).Position, standOn(60, -50).Position, standOn(-110, -30).Position }
		local all, total = Check.Watch(player, 100, places, true)
		-- the ways themselves: from the hall to every machine on the main floor, never through a machine
		local NpcPath = require(game:GetService("ServerScriptService").Server.NpcPath)
		local machines, boxes, walker = {}, {}, workspace.NPCs:FindFirstChild("Dante")
		for _, model in ipairs(game:GetService("CollectionService"):GetTagged("Machine")) do
			local cf, size = model:GetBoundingBox()
			if size.X < 40 and size.Z < 40 then table.insert(boxes, { cf = cf, half = size / 2, model = model }) end
			if (model:FindFirstAncestor("Gym") or model:FindFirstAncestor("ProGym")) and not model:GetAttribute("Members") then table.insert(machines, model) end
		end
		local points, through, noWay = 0, 0, 0
		local hit: { [string]: boolean } = {}
		for i = 1, #machines, 3 do
			local goal = machines[i]:GetPivot() * CFrame.new(0, 0, 6)
			local way = NpcPath.Plan(walker, Vector3.new(0, 3.6, -20), goal.Position)
			if not way then noWay += 1 end
			for j = 1, #(way or {}) do
				if ((way[j] - goal.Position) * Vector3.new(1, 0, 1)).Magnitude < 10 then break end -- (the goal itself may be beside the next machine)
				points += 1
				for _, box in ipairs(boxes) do
					local q = box.cf:PointToObjectSpace(way[j])
					if math.abs(q.X) < box.half.X and math.abs(q.Z) < box.half.Z and math.abs(q.Y) < box.half.Y + 2 then through += 1 hit[box.model.Name .. " on the way to " .. machines[i].Name] = true break end
				end
			end
		end
		b.want(points > 50 and through / math.max(points, 1) < 0.01, (function() local t = {} for k in pairs(hit) do table.insert(t, k) end return string.format("ways go through machines: %d of %d points: %s", through, points, table.concat(t, ", ")) end)())
		b.want(noWay <= 2, noWay .. " machines without a way")
		b.want(total.walks >= 8, "only " .. total.walks .. " walks in 100 s: nobody walks")
		for _, e in pairs(all) do
			b.want(e.march < 0.5, string.format("%s: legs walk on the spot for %.0f s", e.name, e.march))
			b.want(e.glide < 0.5, string.format("%s: glides along on standing legs for %.0f s", e.name, e.glide))
			b.want(e.stuck < 0.5, string.format("%s: on his way without getting anywhere for %.0f s", e.name, e.stuck))
		end
		b.note(string.format("%d walks in 100 s, %d not arrived, inside things %.0f s; ways: %d of %d points in a machine, %d without a way", total.walks, total.failed, total.inside, through, points, noWay))
	end })
	-- every icon name has a real picture, and none of the old ones was drawn in this whole run
	table.insert(B, { "icons", 80, true, function(b)
		local Art = require(ReplicatedStorage.Shared.Config.IconArt)
		local names = 0
		for _, set in ipairs({ Art.Pack, Art.Own }) do for name in pairs(set) do
			names += 1
			local real = Art.Real[Art.As[name] or name]
			b.want(real ~= nil and real ~= "", "no real picture for the icon " .. name)
		end end
		local got = must(ask(12, "icons"))
		for _, line in ipairs(got.bad) do b.fail(line) end
		b.note(string.format("%d icon names have their real picture, %d pictures drawn in this run", names, got.count))
		-- (27 Dec, owner "Yes, build it": 103 boxes, one picture for many things) the Items window with everything owned: each card its own picture, at most 32
		-- boxes, all skins at once on a phone; and a bought tank top's coins come back once
		ready(3)
		local C, held, tags = ReplicatedStorage.Shared.Config, {}, {}
		local function fill(key: string, change)
			held[key] = data()[key] or {}
			local t = table.clone(held[key])
			change(t)
			PlayerData.SetTable(player, key, t)
		end
		fill("cosmetics", function(t)
			t.owned = table.clone(t.owned or {})
			for _, item in ipairs(require(C.Cosmetics).Items) do t.owned[item.id] = t.owned[item.id] or true end
			for _, x in ipairs(require(C.Body).ShortsColors) do t.owned["Shorts_" .. x.id] = true end
			for _, x in ipairs(require(C.Body).Tops) do t.owned["Top_" .. x.id] = true end
		end)
		fill("xmas", function(t)
			t.unlocks, t.off = table.clone(t.unlocks or {}), { SantaHat = true, BlizzardCrown = true, FrostScarf = true, BlizzardBoard = true }
			for _, item in ipairs(require(C.Seasonal).Items) do t.unlocks[item.id] = true end
			t.unlocks.Gingerbread, t.unlocks.FrostTitan = true, true
		end)
		fill("alter", function(t) t.highest, t.variants = 30, {} for _, v in ipairs(require(C.Alters).Variants) do t.variants[v.id] = true end end)
		fill("olympian", function(t) t.earned = true end)
		fill("items", function(t) for _, item in ipairs(require(C.Boosts).Items) do t[item.id] = 3 end end)
		for _, l in ipairs(require(C.Limiteds).List) do
			local n = "Limited_" .. l.key
			if player:GetAttribute(n) == nil then table.insert(tags, n) player:SetAttribute(n, 7) end
		end
		task.wait(1)
		local good, why = pcall(function()
			for _, size in ipairs({ false, Vector2.new(844, 390) }) do
				set("TestPhoneSize", if size then size else nil)
				task.wait(0.6)
				local w = must(ask(25, "itemsWindow"))
				for _, line in ipairs(w.bad) do b.fail((if size then "phone: " else "PC: ") .. line) end
				b.pass(w.good)
				b.note(string.format("%s: %d boxes, %d skins", if size then "phone" else "PC", w.boxes, w.skins))
			end
		end)
		set("TestPhoneSize", nil)
		local one = {}
		for _, aura in ipairs(require(C.Auras).List) do
			b.want(not one[aura.Icon], aura.name .. " and " .. tostring(one[aura.Icon]) .. " have the same picture")
			one[aura.Icon] = aura.name
		end
		for key, t in pairs(held) do PlayerData.SetTable(player, key, t) end
		for _, n in ipairs(tags) do player:SetAttribute(n, nil) end
		if not good then error(why, 0) end
		local back = require(game:GetService("ServerScriptService").Server.CosmeticService).RefundTops
		if b.want(back, "bought tank tops: no coins back") then
			local before, was = data().cosmetics or {}, data().coins
			local t = table.clone(before)
			t.owned, t.tops27 = table.clone(t.owned or {}), nil
			for id in pairs(t.owned) do if string.find(id, "^Top_") then t.owned[id] = nil end end
			t.owned.Top_TankRed, t.owned.Top_TankGold = true, true
			PlayerData.SetTable(player, "cosmetics", t)
			back(player)
			back(player) -- (a second join)
			local got2 = data().coins - was
			b.want(got2 >= 2500 and got2 < 3000, "a red (1,000) and a gold (1,500) top bought: " .. got2 .. " coins came back")
			b.want(data().cosmetics.tops27 == true, "the save has no flag: the coins would come again")
			b.want(must(ask(35, "gift", "coins back!")), "the coins came back without a word: no line on the screen")
			PlayerData.SetTable(player, "cosmetics", before)
			PlayerData.AddCoins(player, -got2, "AdminCheck")
		end
	end })
	-- (27 Dec, owner: "Yes, use it") every spoken line comes in the one speech box with his name, never in a bubble over a head
	table.insert(B, { "speech", 60, true, function(b)
		local function one(who: string, text: string, beside: Model?, send: () -> ())
			if beside then player.Character:PivotTo(beside:GetPivot() * CFrame.new(4, 0, -7)) task.wait(0.5) end
			send()
			local got = must(ask(18, "speech", text)) -- (a story talk may come first)
			b.want(got.seen, who .. ": his line is not in the speech box")
			b.want(not got.seen or #got.name > 1, who .. ": the speech box has no name")
			b.want(not got.seen or got.face, who .. ": the speech box has no face")
			b.want(got.old == nil, who .. ": still talks in the old bubble " .. tostring(got.old))
		end
		local npcs, Remotes = workspace.NPCs, ReplicatedStorage:WaitForChild("Remotes")
		b.want(must(ask(4, "copies")) == 0, "a picture of Coach Dex carries his tag: the game takes it for the real one")
		one("Coach Dex", "Check line one, champ.", nil, function() Remotes.PlayerEvent:FireClient(player, "CoachSays", { text = "Check line one, champ." }) end)
		one("Noodle Ned", "Check line two, champ.", npcs:FindFirstChild("NoodleNed"), function() Remotes.BossBanner:FireClient(player, "Say", { line = "Check line two, champ." }) end)
		one("a rival", "Check line three, champ.", npcs:FindFirstChild("Dante"), function() Remotes.Rival:FireClient(player, "Say", { id = "Dante", line = "Check line three, champ." }) end)
	end })
	table.insert(B, { "place", 30, true, function(b)
		local text = Doctor.Run()
		local pass, fails, known = Check.ReadDoctor(text)
		b.pass(pass)
		b.row.known += known
		for _, f in ipairs(fails) do b.fail(f) end
		for _, f in ipairs(flags) do if f ~= "Workspace.FreshPlayer" then b.fail("test flag left ON in the place: " .. f) end end
		b.note(pass .. " server checks + test flags (FreshPlayer: OFF before a publish)")
		for line in string.gmatch(text, "[^\n]+") do
			local what = string.match(line, "^WARN%s+INSTANCES%s+%S+%s+(.*)$")
			if what then b.note("WARN: " .. what) end
		end
	end })

	local limit = Check.Limit[mode]
	local extra = if params.limits then params.limits else {}
	pcall(Doctor.Watch)
	for _, x in ipairs(B) do
		local name, blockLimit, short, fn = x[1], extra[x[1]] or x[2], x[3], x[4]
		local wanted = if only then table.find(only, name) ~= nil else (short or mode == "FULL")
		-- (one block in a new Play: the tutorial has to be over for it)
		if only and (name == "start" or name == (if data() and data().onboarding.start == "new" then "newstart" else "firstmin")) and not wanted then
			wanted = player:GetAttribute("DataLoaded") ~= true or data() == nil or (inTutorial() and reps() == 0)
		end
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
			table.insert(views, "  7 a rep: TestEnterNear FlatBench + TestPhoneSize 844,390, own camera   8 Christmas: TestUIBus OpenShop:Bundles, own camera")
		end
		table.insert(clicks, "CLICK (user_mouse_input): 1 TestEnterNear FlatBench, one tap mid-screen = stats.totalReps + 1   2 Shop X closes it   3 Items, SKINS: a skin with a lock, Go to Shop, X = your own body is back (attribute Alter as before)" .. (if mode == "FULL" then "   3 Shop, Boosts, DNA, Chances" else ""))
	end
	local screen = ask(3, "screen")
	for _, c in ipairs(conns) do c:Disconnect() end
	local kinds = {}
	for check, n in pairs(Check.KnownBy) do table.insert(kinds, check .. " " .. n) end
	table.sort(kinds)
	local text = Check.Sheet(rows, { mode = mode, secs = math.floor(os.clock() - started + 0.5), limit = limit, screen = screen, views = views, clicks = clicks, only = only, known = if #kinds > 0 then table.concat(kinds, ", ") else "0" })
	local all = {}
	for _, x in ipairs(rows) do for _, f in ipairs(x.fails) do table.insert(all, x.name .. " - " .. f) end end
	holder:SetAttribute("AllFails", string.sub(table.concat(all, "\n"), 1, 20000)) -- (every failing line, uncut)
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
	-- (a tester who is in the group gets the welcome trainer on every fresh save: a full-screen card that waits for a real tap.
	-- It asks for its turn here, so it stays in the queue for the rest of this Play)
	if not player:GetAttribute("CheckHoldsGift") then
		player:SetAttribute("CheckHoldsGift", true)
		local claim = UIBus.ClaimMoment
		UIBus.ClaimMoment = function(name, ...) if name == "TrainerRoll" then return coroutine.yield() end return claim(name, ...) end
	end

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
		if up and up:IsA("ScreenGui") then -- (60: the bar on top that a full-screen gui also covers)
			local v = camera.ViewportSize
			local at, size = up.AbsolutePosition, up.AbsoluteSize -- (29 Dec) a gui with ScreenInsets None reaches past the safe area the camera size is
			return c.X >= math.min(0, at.X) and c.X <= math.max(v.X, at.X + size.X) and c.Y >= math.min(-60, at.Y) and c.Y <= math.max(v.Y, at.Y + size.Y)
		end
		return true
	end
	local function short(x: Instance): string return (string.gsub(x:GetFullName(), "^Players%.[^.]+%.PlayerGui%.", "")) end
	-- an open window draws in its own ScreenGui, or tilted on a plate in front of the camera (IconMenus.Tilt: PlayerGui.MenuPlate)
	local function pieces(s: Instance): { GuiObject }
		local list = drawn(s)
		for _, g in ipairs(gui:GetChildren()) do if g.Name == "MenuPlate" and g:IsA("SurfaceGui") then drawn(g, list) end end
		return list
	end
	local function kitOpen(): { [Instance]: boolean }
		local set = {}
		for _, g in ipairs(gui:GetChildren()) do if g:IsA("ScreenGui") and g.Enabled and g:GetAttribute("KitWindow") == true then set[g] = true end end
		return set
	end
	local function limited() return require(Shared.UI.LimitedShop) end
	local function shut()
		UIBus.CloseAllPanels()
		pcall(function() if limited().IsOpen() then limited().Close() end end)
		-- (a few windows are not on that list: opening another one shuts them, one menu at a time)
		if waitFor(0.5, function() return player:GetAttribute("WindowOpen") ~= true end) then return end
		UIBus.OpenSettings:Fire()
		task.wait(0.2)
		UIBus.CloseAllPanels()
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
	function do_.firstLook() return { down = camera.CFrame.LookVector.Y } end
	-- the gold trail on the floor: how far its nearest piece points away from the outlined machine (degrees)
	function do_.trail()
		local mark, folder = camera:FindFirstChild("GuideOutline"), camera:FindFirstChild("GuidePath")
		local machine = mark and mark.Enabled and mark.Adornee
		local got = { outline = machine ~= nil, pieces = 0, angle = 0, gap = 99, through = "" }
		local me = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not (machine and folder and me) then return got end
		local best, flat = math.huge, Vector3.new(1, 0, 1)
		local goal = machine:GetBoundingBox().Position
		local solid = {} -- the solid parts of the other machines (not of one you stand at)
		for _, m in ipairs(game:GetService("CollectionService"):GetTagged("Machine")) do
			if m == machine or not m:IsDescendantOf(workspace) or ((m:GetPivot().Position - me.Position) * flat).Magnitude < 4 then continue end
			for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then table.insert(solid, { p, m }) end end
		end
		for _, d in ipairs(folder.Ribbon:GetChildren()) do
			if not (d:IsA("Beam") and d.Enabled) then continue end
			got.pieces += 1
			local from, to = d.Attachment0.WorldPosition, d.Attachment1.WorldPosition
			if got.gap == 99 then got.gap = ((to - goal) * flat).Magnitude end -- (the first piece is the end of the strip: they are laid from the machine back)
			for _, x in ipairs(solid) do
				if ((x[1].Position - to) * flat).Magnitude > 9 then continue end
				for k = 0, 8 do
					local q = from:Lerp(to, k / 8)
					local at = x[1].CFrame:PointToObjectSpace(Vector3.new(q.X, x[1].Position.Y, q.Z))
					if math.abs(at.X) < x[1].Size.X / 2 and math.abs(at.Z) < x[1].Size.Z / 2 and math.abs(at.Y) < x[1].Size.Y / 2 then got.through = tostring(x[2]:GetAttribute("MachineId")) end
				end
			end
			local way, want, near = (to - from) * flat, (goal - from) * flat, ((from - me.Position) * flat).Magnitude
			if near < best and way.Magnitude > 0.05 then best, got.angle = near, math.floor(math.deg(way:Angle(want)) + 0.5) end
		end
		return got
	end
	function do_.floorLayers()
		local got = { phone = game:GetService("Lighting"):GetAttribute("PhoneGrade") == true, tiles = 0, pools = 0, wash = 1, warm = 1, warmName = "", lamps = 0, lampLight = 0 }
		for _, name in ipairs({ "Gym", "ProGym" }) do
			for _, l in ipairs(workspace[name]:GetDescendants()) do
				if l:IsA("Light") and l.Enabled and not l:FindFirstAncestor("ArmRoom") and not l:FindFirstAncestor("Xmas") then got.lamps += 1 got.lampLight += l.Brightness end
			end
		end
		got.lampLight /= math.max(got.lamps, 1)
		-- (29 Dec, black floor on a real phone) the floor must be readable by its own colour: no picture, no lamp needed
		got.floors, got.dark, got.darkName = 0, 255, ""
		for _, d in ipairs(workspace:GetDescendants()) do
			if d:IsA("BasePart") and (d.MaterialVariant == "GA_TrainingRubber" or d.MaterialVariant == "GA_GymRubberTile") and d.Size.Y < 2 and d.Size.X * d.Size.Z > 40 then
				got.floors += 1
				local v = math.floor(math.max(d.Color.R, d.Color.G, d.Color.B) * 255 + 0.5)
				if v < got.dark then got.dark, got.darkName = v, d.Name end
			elseif d:IsA("Decal") and d.Name == "Bake" and d.Transparency < 1 then got.tiles += 1 end
		end
		return got
	end
	function do_.calm()
		return workspace.CurrentCamera.CameraType == Enum.CameraType.Custom and not UIBus.MomentOn()
	end
	-- what the walking HUD draws right now: an empty screen would pass every overlap check
	function do_.hud()
		local n, on, off, menu = 0, {}, {}, 0
		for _, g in ipairs(gui:GetChildren()) do
			if not (g:IsA("ScreenGui") and g.Enabled) then continue end
			if table.find({ "MainHud", "HudBottom", "RightColumn", "Hotbar", "TopTiles", "TopBar", "CalmBar", "NovStamina" }, g.Name) then
				for _, x in ipairs(drawn(g)) do if inside(x) then n += 1 elseif #off < 6 then table.insert(off, short(x)) end end
				local bar = g.Name == "MainHud" and g:FindFirstChild("MenuBar", true)
				for _, x in ipairs(if bar then bar:GetChildren() else {}) do
					if x:IsA("GuiObject") and x.Visible and #drawn(x) > 0 and inside(x) then menu += 1 end
				end
			elseif g.DisplayOrder > 22 and #on < 3 and #drawn(g) > 3 then table.insert(on, g.Name) end
		end
		local dim = gui:FindFirstChild("SpotlightDim") -- (a tip's arrow with the rest of the screen dark: up to 15 s)
		return { n = n, dim = dim ~= nil and dim.Enabled, on = table.concat(on, ", "), off = off, menu = menu }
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
	-- the new first minute: what asks for a tap now
	local function firstNow()
		local g = gui:FindFirstChild("FirstMinute")
		local open = g ~= nil and g.Enabled
		local lift = open and g:FindFirstChild("LiftButton", true) or nil
		local pill = gui:FindFirstChild("GoalPill")
		return { on = player:GetAttribute("FirstMinute") == true, size = player:GetAttribute("BodySizeOn"), step = player:GetAttribute("FirstStep"), card = open and g:FindFirstChild("Card", true) ~= nil,
			button = if lift then "LiftButton" elseif open and g:FindFirstChild("Grow", true) then "Grow" else nil, pill = pill ~= nil and pill.Enabled and #drawn(pill) > 0 }
	end
	function do_.first() return firstNow() end
	function do_.firstTap() require(Shared.UI.IconMenus.First).Tap() return true end
	function do_.firstSay(what: string) Remotes.FirstMinute:FireServer(what) return true end
	local function shownAll(x: Instance): boolean
		while x and x ~= gui do
			if x:IsA("GuiObject") and not x.Visible or x:IsA("CanvasGroup") and x.GroupTransparency > 0.9 or x:IsA("LayerCollector") and not x.Enabled then return false end
			x = x.Parent
		end
		return x == gui
	end
	-- what a child sees on a 16:9 phone, also when this window is wider: 1 = the edge
	local function across(at: Vector3): number
		local p = camera.CFrame:PointToObjectSpace(at)
		return if p.Z > -0.5 then 9 else math.max(math.abs(p.X / (-p.Z * math.tan(math.rad(camera.FieldOfView / 2)) * 16 / 9)), math.abs(p.Y / (-p.Z * math.tan(math.rad(camera.FieldOfView / 2)))))
	end
	local function look(step: string, seated: boolean, bad, w)
		w.on = if seated and camera.CameraType ~= Enum.CameraType.Scriptable then (w.on or os.clock()) else nil
		if not w.on or os.clock() - w.on < 1.6 then return end -- (the camera's turn after sitting down)
		local me = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not me then return end
		if step == "Bench" and (camera.CFrame.Position - me.Position).Magnitude > 10 then bad(string.format("Bench: the camera is %d studs away | want at most 10", (camera.CFrame.Position - me.Position).Magnitude)) end
		for _, m in ipairs(workspace.NPCs:GetChildren()) do
			local r, h = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChild("Head")
			if r and h and r.CFrame.UpVector.Y > 0.7 and (r.Position - me.Position).Magnitude < 14 and h.LocalTransparencyModifier < 0.6 and across(h.Position) < 1 then
				w.near = w.near or {}
				w.near[m.Name] = (w.near[m.Name] or 0) + 1
				if w.near[m.Name] == 4 then bad(tostring(step) .. ": " .. m.Name .. " stands in the picture") end
			end
		end
		local ned = workspace:FindFirstChild("FirstMinuteNedLaughs") or workspace:FindFirstChild("FirstRaceNed")
		if ned and ned:FindFirstChild("Head") and step ~= "Shop" and across(ned.Head.Position) > 0.95 then w.off = (w.off or 0) + 1 if w.off == 6 then bad(step .. ": Ned's face is off a phone's screen") end end
		if step == "Race" then
			local face = gui:FindFirstChild("FirstMinute") and gui.FirstMinute:FindFirstChild("Race", true)
			w.race = (w.race or 0) + 1
			if w.race == 14 and not (face and face:FindFirstChild("Ned") and face.Ned.Face:FindFirstChild("Head")) then bad("Race: no face of Ned on the bar") end
		end
		local card = gui:FindFirstChild("Tutorial") and gui.Tutorial:FindFirstChild("RepCard", true)
		if card and shownAll(card) then bad(step .. ": the old rep card") end
		local new = gui:FindFirstChild("UnlockBanner")
		if new and new.Enabled then bad(step .. ": the NEW banner lies over it") end
		if step == "Shop" and not (gui.FirstMinute:FindFirstChild("Purse", true)) then bad("Shop: no coins to be seen") end
	end
	local looker = nil
	function do_.firstNext(): string
		local screen = player.PlayerGui:FindFirstChild("CalmLine")
		for _, x in ipairs(screen and screen:GetDescendants() or {}) do if x:IsA("TextLabel") and #x.Text > 3 then return x.Text end end
		return ""
	end
	function do_.firstWatch(stop: boolean?)
		if stop then
			local w = looker
			looker = nil
			return w and { n = w.n, bad = w.bad }
		end
		local w = { n = 0, bad = {}, said = {} }
		looker = w
		local function bad(text: string) if not w.said[text] then w.said[text] = true table.insert(w.bad, text) end end
		task.spawn(function()
			while looker == w do
				local f = firstNow()
				if f.on then
					w.n += 1
					local asks = {}
					if f.button then table.insert(asks, f.button) end
					if f.card then table.insert(asks, "Card") end
					if f.pill then table.insert(asks, "the old goal pill") end
					local seated = player:GetAttribute("OnMachine") == true
					if w.n % 3 == 0 and (seated or table.find({ "Ready", "Grow", "Coins", "Shop" }, f.step)) then
						for _, s in ipairs(gui:GetChildren()) do -- (anything else that takes a tap; STOP may stay)
							if not s:IsA("ScreenGui") or not s.Enabled or s.Name == "FirstMinute" or s.Name == "TouchGui" then continue end
							for _, x in ipairs(s:GetDescendants()) do
								if x:IsA("GuiButton") and x.Active and x.AbsoluteSize.X >= 40 and x.AbsoluteSize.Y >= 28 and x.AbsoluteSize.X < camera.ViewportSize.X * 0.6 and x.Name ~= "Stop" and shownAll(x) and inside(x) then table.insert(asks, short(x)) end
							end
						end
					end
					if #asks > 1 then bad(tostring(f.step) .. ": two things to tap: " .. table.concat(asks, " + ")) end
					look(f.step, seated, bad, w)
					if w.n % 3 == 0 then
						for _, s in ipairs(gui:GetChildren()) do
							for _, x in ipairs(if s:IsA("ScreenGui") and s.Enabled then drawn(s) else {}) do
								local text = if x:IsA("TextLabel") or x:IsA("TextButton") then x.Text else ""
								if (string.find(text, "R$", 1, true) or string.find(text, "\u{E002}", 1, true) or string.find(string.lower(text), "robux", 1, true)) and inside(x) then bad(tostring(f.step) .. ": a Robux offer: " .. short(x)) end
							end
						end
					end
				end
				task.wait(0.15)
			end
		end)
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
	-- walks 1.5 s, up to four ways (a wall may stand in one): the most studs
	function do_.walk()
		local c = player.Character
		local r, h = c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
		local best = 0
		for _, way in ipairs(if r and h then { r.CFrame.LookVector, -r.CFrame.LookVector, r.CFrame.RightVector, -r.CFrame.RightVector } else {}) do
			local from = r.Position
			h:MoveTo(from + way * 12)
			task.wait(1.5)
			best = math.max(best, ((r.Position - from) * Vector3.new(1, 0, 1)).Magnitude)
			if best >= 4 then break end
		end
		if r and h then h:MoveTo(r.Position) end
		return best
	end
	function do_.wear()
		local c = player.Character
		local torso, low, head = c.UpperTorso, c.LowerTorso, c.Head
		local out: any = { bareTop = torso.Color == head.Color }
		local belt = c:FindFirstChild("GearBelt", true)
		local ring = belt and belt:FindFirstChild("Belt_Leather")
		if ring then out.belt = (low.CFrame:PointToObjectSpace(ring.Position).Z + ring.Size.Z / 2) / (low.Size.Z / 2) end
		local function nearest(name: string): BasePart?
			local best, dist = nil, 12
			for _, folder in ipairs({ "DragonFX", "AuraLocal" }) do
				for _, p in ipairs(workspace:FindFirstChild(folder) and workspace[folder]:GetDescendants() or {}) do
					if p.Name == name and p:IsA("BasePart") and (p.Position - torso.Position).Magnitude < dist then best, dist = p, (p.Position - torso.Position).Magnitude end
				end
			end
			return best
		end
		local dragon, star = nearest("Head"), nearest("NSC_StarMain")
		if dragon then
			local p = torso.CFrame:PointToObjectSpace(dragon.Position) - torso.CFrame:PointToObjectSpace(head.Position)
			out.dragon = Vector3.new(math.abs(p.X), p.Y, p.Z)
		end
		if star then out.star = torso.CFrame:PointToObjectSpace(star.Position).Z - torso.Size.Z / 2 end
		out.things = {} -- (every solid thing the aura folders hold near you)
		for _, folder in ipairs({ "DragonFX", "AuraLocal" }) do
			for _, p in ipairs(workspace:FindFirstChild(folder) and workspace[folder]:GetDescendants() or {}) do
				if p:IsA("BasePart") and p.Transparency < 1 and (p.Position - torso.Position).Magnitude < 12 and #out.things < 8 then table.insert(out.things, p.Name) end
			end
		end
		return out
	end
	local offerOld = nil
	function do_.offerEnds(t: number?)
		local Limiteds = require(ReplicatedStorage.Shared.Config.Limiteds)
		if not offerOld then offerOld = {} for _, item in ipairs(Limiteds.List) do offerOld[item] = item.endsAt end end
		for item, was in pairs(offerOld) do item.endsAt = t or was end
		return true
	end
	function do_.offerPage() return { open = require(ReplicatedStorage.Shared.UI.LimitedShop).Open("NorthStar") } end
	function do_.offerLeft()
		local Shop = require(ReplicatedStorage.Shared.UI.LimitedShop)
		local out = { open = Shop.IsOpen(), opens = Shop.Open("NorthStar") == true, cards = {} }
		if out.open or out.opens then Shop.Close() end
		require(ReplicatedStorage.Shared.UI.UIBus).OpenShop:Fire("Auras")
		task.wait(1.5)
		for _, d in ipairs(player.PlayerGui:GetDescendants()) do
			if not (d:IsA("GuiObject") and d.Name == "Aura_NorthStar") then continue end
			local up: any, seen = d, true
			while up and up ~= player.PlayerGui do
				if (up:IsA("GuiObject") and not up.Visible) or (up:IsA("LayerCollector") and not up.Enabled) then seen = false end
				up = up.Parent
			end
			if seen then table.insert(out.cards, d:GetFullName()) end
		end
		require(ReplicatedStorage.Shared.UI.UIBus).CloseAllPanels()
		return out
	end
	-- (27 Dec) the calm auras: what is really round the body
	function do_.calmLight(look: string)
		local c = player.Character
		local root, folder = c.HumanoidRootPart, workspace:FindFirstChild("AuraLocal")
		local function near(p) return p:IsA("BasePart") and (p.Position - root.Position).Magnitude < 14 end
		local function rate(): number
			local sum = 0
			for _, at in ipairs({ c, folder }) do for _, e in ipairs(at:GetDescendants()) do
				if e:IsA("ParticleEmitter") and e.Name == "CalmLight" and near(e.Parent) then sum += e.Rate end
			end end
			return sum
		end
		player:SetAttribute("AuraPreview", look)
		task.wait(2)
		folder = workspace:FindFirstChild("AuraLocal")
		local out = { light = rate(), line = 1 }
		do
			local okC, C = pcall(function() return require(ReplicatedStorage.Shared.VFX.CalmAura) end)
			local h = okC and C.Of(c)
			out.why = string.format("camera %.1f from the head, %s", (workspace.CurrentCamera.CFrame.Position - c.Head.Position).Magnitude, if h then "light built, hidden " .. tostring(h._hidden) .. ", lod " .. h._lod .. ", body see-through " .. c.UpperTorso.LocalTransparencyModifier else "no light built")
		end
		local solid, floor = {}, {}
		for _, at in ipairs({ c:FindFirstChild("NorthStarDragon", true) or Instance.new("Folder"), folder }) do for _, d in ipairs(at:GetDescendants()) do
			if d:IsA("BasePart") and near(d) and d.Transparency < 0.95 then solid[d.Name] = true end
			local p = d:FindFirstAncestorWhichIsA("BasePart")
			if p and near(p) and (d:IsA("LayerCollector") or d:IsA("Light") or d:IsA("Beam") or d:IsA("Trail")) and (d :: any).Enabled then floor[d.Name] = true end
		end end
		local function list(t) local l = {} for k in pairs(t) do table.insert(l, k) end table.sort(l) return table.concat(l, ", ", 1, math.min(#l, 6)) end
		out.solid, out.floor = list(solid), list(floor)
		local h = c:FindFirstChild("PlayerOutline")
		if h and h.Enabled then out.line = h.OutlineTransparency end
		local ok, Calm = pcall(function() return require(ReplicatedStorage.Shared.VFX.CalmAura) end)
		local rig = ok and Calm.Of(c) or nil
		local before = rig and rig.moments or 0
		-- a rep, a CRITICAL and a set's end with its own lift kit (27 Dec: a second checker found North Star's gold rings and its glowing crack on the floor)
		out.reps = ""
		local kit = ({ north_star = "NorthStar", absolute_zero = "AbsoluteZero" })[look]
		if kit then
			local made = {}
			local c2 = workspace.DescendantAdded:Connect(function(d)
				local home = workspace:FindFirstChild("LiftVFX")
				if home and d:IsA("BasePart") and d:IsDescendantOf(home) then made[d.Name] = true end
			end)
			require(ReplicatedStorage.Shared.VFX.LiftFX).Preview(c, kit, true, false)
			task.wait(4)
			c2:Disconnect()
			out.reps = list(made)
		end
		before = rig and rig.moments or 0
		local riding = player:GetAttribute("OnMachine")
		player:SetAttribute("OnMachine", true) -- (from the first second on the machine: PumpMeter only comes with the first rep)
		task.wait(0.6)
		out.lift = rate() / math.max(out.light, 1)
		player:SetAttribute("PumpMeter", 1)
		task.wait(0.8)
		out.moment = rig ~= nil and rig.moments > before
		player:SetAttribute("PumpMeter", nil)
		player:SetAttribute("OnMachine", riding)
		local mode = player.CameraMode
		player.CameraMode = Enum.CameraMode.LockFirstPerson
		local t2 = os.clock() -- (a scene at the end of the tutorial may hold the camera for some seconds)
		repeat task.wait(0.2) until (workspace.CurrentCamera.CFrame.Position - c.Head.Position).Magnitude < 1.5 or os.clock() - t2 > 9
		task.wait(0.6)
		out.first = rate()
		player.CameraMode = mode
		local zoom = player.CameraMinZoomDistance
		player.CameraMinZoomDistance = 12
		local t1 = os.clock()
		repeat task.wait(0.2) until (workspace.CurrentCamera.CFrame.Position - c.Head.Position).Magnitude > 8 or os.clock() - t1 > 9
		player.CameraMinZoomDistance = zoom
		player:SetAttribute("AuraPreview", nil)
		return out
	end
	local azOld = nil
	function do_.azOn(on: boolean)
		local Limiteds = require(ReplicatedStorage.Shared.Config.Limiteds)
		for _, key in ipairs({ "AbsoluteZero", "Whiteout" }) do
			local item = Limiteds.ByKey[key]
			azOld = azOld or { item.startsAt, item.endsAt }
			if on then item.startsAt, item.endsAt = os.time() - 5, os.time() + 3600 else item.startsAt, item.endsAt = azOld[1], azOld[2] end
		end
		return true
	end
	function do_.azLeft()
		local Shop, UIBus = require(ReplicatedStorage.Shared.UI.LimitedShop), require(ReplicatedStorage.Shared.UI.UIBus)
		local out = { opens = Shop.Open("AbsoluteZero") == true, cards = {} }
		if out.opens then Shop.Close() end
		UIBus.OpenShop:Fire("Auras")
		task.wait(1.5)
		for _, d in ipairs(player.PlayerGui:GetDescendants()) do
			local names = d:IsA("GuiObject") and (d.Name == "Aura_AbsoluteZero" or d.Name == "Aura_Whiteout") or d:IsA("TextLabel") and (string.find(string.lower(d.Text), "absolute zero") or string.find(string.lower(d.Text), "whiteout"))
			local up: any, seen = d, names and true or false
			while seen and up and up ~= player.PlayerGui do
				if (up:IsA("GuiObject") and not up.Visible) or (up:IsA("LayerCollector") and not up.Enabled) then seen = false end
				up = up.Parent
			end
			if seen then table.insert(out.cards, d:GetFullName()) end
		end
		UIBus.CloseAllPanels()
		return out
	end
	function do_.azPage(dressed: boolean)
		local Shop = require(ReplicatedStorage.Shared.UI.LimitedShop)
		local out = { cards = "", live = false, title = false }
		local stand = workspace.Gym:WaitForChild("NorthStarStand", 10)
		for _ = 1, if dressed then 34 else 0 do if stand and stand:GetAttribute("EquippedAura") == "absolute_zero" then break end task.wait(1) end
		out.stand = stand and stand:GetAttribute("EquippedAura")
		task.wait(1)
		out.standLight = stand ~= nil and stand:FindFirstChild("CalmLight", true) ~= nil
		if Shop.Open("AbsoluteZero") then
			task.wait(4)
			local names = {}
			for _, d in ipairs(player.PlayerGui:GetDescendants()) do
				if d.Name == "Offers" and d:IsA("Frame") then for _, card in ipairs(d:GetChildren()) do if require(ReplicatedStorage.Shared.Config.Limiteds).ByKey[card.Name] then table.insert(names, card.Name) end end end
				if d.Name == "CalmPicture" then out.live = true end
				if d:IsA("TextLabel") and d.Name == "Title" and string.lower(d.Text) == "absolute zero" then out.title = true end
			end
			table.sort(names)
			out.cards = table.concat(names, ", ")
			Shop.Close()
		end
		return out
	end
	function do_.faces()
		local got = { n = 0, own = false, blank = {} }
		for _, h in ipairs(workspace:GetDescendants()) do
			local head = h:IsA("Humanoid") and h.Parent and h.Parent:FindFirstChild("Head")
			if not (head and head:IsA("MeshPart")) or string.find(h.Parent.Name, "Statue", 1, true) then continue end
			got.n += 1
			if h.Parent == player.Character then got.own = true end
			local decal = head:FindFirstChildWhichIsA("Decal")
			if head.TextureID == "" and not (decal and decal.Texture ~= "") and not head:FindFirstChildOfClass("SurfaceAppearance") then
				table.insert(got.blank, if h.Parent == player.Character then "you" else h.Parent.Name)
			end
		end
		return got
	end
	-- what one thing really shows: its box, cut by every box that cuts it
	local function cutBox(x: GuiObject): (Vector2, Vector2)
		local a, z = x.AbsolutePosition, x.AbsolutePosition + x.AbsoluteSize
		local up = x.Parent
		while up and up:IsA("GuiObject") do
			if up.ClipsDescendants then a, z = a:Max(up.AbsolutePosition), z:Min(up.AbsolutePosition + up.AbsoluteSize) end
			up = up.Parent
		end
		return a, z
	end
	local function boxes(top: GuiObject, alone: boolean): { { Vector2 } }
		local list, all = {}, if alone then {} else top:GetDescendants()
		table.insert(all, top)
		for _, x in ipairs(all) do
			if not x:IsA("GuiObject") or not x.Visible then continue end
			local paints = x.BackgroundTransparency < 0.95 or ((x:IsA("ImageLabel") or x:IsA("ImageButton")) and x.Image ~= "" and x.ImageTransparency < 0.95)
				or ((x:IsA("TextLabel") or x:IsA("TextButton")) and x.Text ~= "" and x.TextTransparency < 0.95)
			if paints then table.insert(list, { cutBox(x) }) end
		end
		return list
	end
	-- the Doctor measures OVERLAP and SPILL without that cut: such a line goes when the parts you can see do not touch
	local function seenOverlaps(text: string): string
		local at
		local out = {}
		for _, line in ipairs(string.split(text, "\n")) do
			local a, b = string.match(line, "^FAIL%s+OVERLAP%s+(.-)%s+overlaps (.-) by %d+%%")
			local spill = false
			if not a then a, b = string.match(line, "^FAIL%s+SPILL%s+(.-)%s+draws outside its block and over (.-) %(%d+ px%)") spill = a ~= nil end
			if a then
				if not at then
					at = {}
					for _, x in ipairs(gui:GetDescendants()) do
						if x:IsA("GuiObject") then local n = x:GetFullName() at[n] = at[n] or {} table.insert(at[n], x) end
					end
				end
				local touch = not (at[a] and at[b])
				for _, x in ipairs(at[a] or {}) do
					for _, y in ipairs(at[b] or {}) do
						local small = math.min(x.AbsoluteSize.X * x.AbsoluteSize.Y, y.AbsoluteSize.X * y.AbsoluteSize.Y)
						for _, p in ipairs(boxes(x, spill)) do
							for _, q in ipairs(boxes(y, false)) do
								local d = p[2]:Min(q[2]) - p[1]:Max(q[1])
								if d.X > 0 and d.Y > 0 and d.X * d.Y > math.max(16, 0.06 * small) then touch = true end
							end
						end
					end
				end
				if not touch then continue end
			end
			table.insert(out, line)
		end
		return table.concat(out, "\n")
	end
	local machinesText = ""
	function do_.machines() return machinesText end
	function do_.doctor(groups, opts)
		opts.only = groups
		local text = require(holder.GymArcDoctorClient).Run(opts)
		if groups[1] == "ui" then text = seenOverlaps(text) end
		if groups[1] == "machines" then machinesText = string.match(text, "(%d+ of %d+ answer, %d+ dead, %d+ busy)") or "" end
		return text
	end

	local openers = {}
	function openers.bus(name, arg) assert(UIBus[name], "no UIBus." .. name) UIBus[name]:Fire(arg) end
	function openers.call(name)
		assert(waitFor(8, function() return UIBus[name] end), "no UIBus." .. name) -- (the Christmas script looks every 5 s whether its event is on)
		UIBus[name]()
	end
	function openers.advent() end -- (the server half sends the message)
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
				return if s and s.Enabled and #pieces(s) >= 5 then s else nil
			end
			for s in pairs(kitOpen()) do if not before[s] and #pieces(s) >= 5 then return s end end
			return nil
		end)
		if not g then
			local s = screen and gui:FindFirstChild(screen)
			return { why = "not open 3 s after it was asked for" .. (if s then string.format(" (Enabled %s, %d things drawn, want 5)", tostring(s.Enabled), #pieces(s)) else "") .. ", in front: " .. do_.hud().on }
		end
		task.wait(0.3)
		local n = 0
		for _, x in ipairs(pieces(g)) do if inside(x) then n += 1 end end
		if n < 5 then return { why = "open, but only " .. n .. " things on the screen" } end
		-- its X: there, on the screen, big enough for a thumb, and it takes a press (the press itself is a CLICK for a person)
		-- (looked for up to 2 s, also on the plate a tilted menu is drawn on)
		local why
		local x = waitFor(2, function()
			why = "no X"
			local all = g:GetDescendants()
			for _, p in ipairs(gui:GetChildren()) do if p.Name == "MenuPlate" then for _, d in ipairs(p:GetDescendants()) do table.insert(all, d) end end end
			for _, b in ipairs(all) do
				if not (b.Name == "Close" and b:IsA("GuiButton")) then continue end
				local up = b
				while up:IsA("GuiObject") and up.Visible do up = up.Parent end
				if up:IsA("GuiObject") then why = "its X is hidden"
				elseif not (b.Active and b.Interactable) then why = "its X does not take a press"
				elseif not inside(b) then why = "its X is off the screen"
				elseif math.min(b.AbsoluteSize.X, b.AbsoluteSize.Y) < 24 then why = "its X is only " .. math.floor(b.AbsoluteSize.X) .. " px"
				else return b end
			end
			return nil
		end)
		shut()
		if not x then return { why = "you cannot close it: " .. why } end
		if not waitFor(2, function() return not g.Enabled or #pieces(g) == 0 end) then return { why = "does not close (" .. g.Name .. ")" } end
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
			local store = waitFor(3, function() local s = gui:FindFirstChild("Store") return if s and s.Enabled and #pieces(s) >= 5 then s else nil end)
			if not store then bad("Shop " .. tab .. ": does not open") continue end
			task.wait(0.5)
			local jobs = 0
			local all = store:GetDescendants()
			for _, g in ipairs(gui:GetChildren()) do if g.Name == "MenuPlate" then for _, x in ipairs(g:GetDescendants()) do table.insert(all, x) end end end
			for _, buy in ipairs(all) do
				if buy.Name ~= "Buy" or not buy:IsA("GuiObject") then continue end
				local card, key = buy.Parent, nil
				while card and card ~= gui and not key do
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
		for _, w in ipairs({ { "Trainers", "OpenRoll", 8 }, { "AuraRoll", "OpenAuraRoll", 4 } }) do
			UIBus[w[2]]:Fire()
			local s = waitFor(3, function() local x = gui:FindFirstChild(w[1]) return if x and x.Enabled and #pieces(x) >= 5 then x else nil end)
			if not s then bad(w[1] .. ": does not open") continue end
			task.wait(0.8)
			local seen, sum, hidden = 0, 0, 0
			local odds = s:FindFirstChild("Odds", true) or s
			for _, x in ipairs(if odds == s then pieces(s) else drawn(odds)) do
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

	-- a thing by its name that is really on the screen (the old windows still lie hidden behind the new ones, with the same names)
	local function shown(name: string): Instance?
		for _, d in ipairs(gui:GetDescendants()) do
			if d.Name == name and d:IsA("GuiObject") then
				local up: Instance? = d
				while up and up:IsA("GuiObject") and up.Visible do up = up.Parent end
				if up and up:IsA("LayerCollector") and up.Enabled then return d end
			end
		end
		return nil
	end
	-- one skin on, the Items window, off again. The body before it = the body after it, part by part
	local BODY = { "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot", "Head" }
	local function lookOf(): { [string]: string }
		local out = {}
		for _, name in ipairs(BODY) do
			local p = player.Character and player.Character:FindFirstChild(name)
			if p then
				local sa = p:FindFirstChildOfClass("SurfaceAppearance")
				out[name] = table.concat({ p.MeshId, p.TextureID, p.Color:ToHex(), if sa then sa.Name else "-" }, " ")
			end
		end
		return out
	end
	local function differs(a, b): string?
		for name, v in pairs(a) do if b[name] ~= v then return name .. ": was " .. v .. ", is " .. tostring(b[name]) end end
		return nil
	end
	function do_.skin(alter: number, id: string?, alterId: string)
		local fails, passes = {}, 0
		local function want(ok, text: string) if ok then passes += 1 else table.insert(fails, text) end return ok end
		-- (block "oldsave" leaves a skin on: "before" has to be the body without one)
		want(waitFor(10, function() for _, v in pairs(lookOf()) do if string.find(v, "Alter_", 1, true) then return false end end return true end), "with nothing worn there is still a skin on the body")
		local before = lookOf()
		waitFor(12, function() task.wait(1.6) local now = lookOf() local same = differs(before, now) == nil before = now return same end)
		local any = id ~= nil
		if alter > 0 then -- (an old look: the server says no, your body stays)
			Remotes.PlayerAction:FireServer("EquipAlter", alter)
			task.wait(2)
			want(player:GetAttribute("Alter") == nil and differs(before, lookOf()) == nil, "an old look (number " .. alter .. ") still goes on")
		end
		if id then task.wait(0.6) Remotes.PlayerAction:FireServer("EquipVariant", id) end
		if any and not want(waitFor(12, function() return player:GetAttribute("Alter") ~= nil and (not id or player:GetAttribute("Alter") == "Alter_" .. id) and differs(before, lookOf()) ~= nil end), "not on the body 12 s after Wear") then return { fails = fails, passes = passes } end
		local key = if id then "skin:" .. id else nil
		task.wait(1)
		UIBus.OpenInventory:Fire("Skins") -- (27 Dec: the skins have their own page in the Items window)
		local find = shown
		local function says(top: Instance?, word: string): boolean
			for _, x in ipairs(if top then drawn(top) else {}) do if (x:IsA("TextLabel") or x:IsA("TextButton")) and string.lower(x.Text) == string.lower(word) then return true end end
			return false
		end
		if want(waitFor(4, function() return find("SkinYou") and (not key or find(key)) end), "the SKINS page does not show it") then
			task.wait(0.5)
			want(not find("alter:" .. alterId), "the old look " .. alterId .. " is on the SKINS page")
			if not any then
				want(waitFor(3, function() return says(find("SkinYou"), "Tap a skin!") end) and not says(find("SkinYou"), "Take off"), "with nothing on: the page says you wear a skin")
				shut()
				return { fails = fails, passes = passes }
			end
			-- (the page may still be sliding in, and is drawn again when the skin's pictures come)
			want(waitFor(3, function() return says(find("SkinYou"), "Take off") end), "no Take off button under you")
			want((find(key) :: Instance):FindFirstChild("Chosen", true), "the skin you wear has no gold ring")
			-- (28 Dec, the separate checker: the picture stayed one skin behind) from one skin to the next, the picture of you follows
			local function pictured(): string?
				local live = find("SkinYou") and (find("SkinYou") :: Instance):FindFirstChild("Live", true)
				for _, x in ipairs(if live then live:GetDescendants() else {}) do if x:GetAttribute("Skin") then return x:GetAttribute("Skin") end end
				return nil
			end
			if id == "Gingerbread" then
				local Ready = require(ReplicatedStorage.Shared.SkinReady) :: any
				Ready.LetGo("Alter_Inferno") -- (not loaded, like the first time you tap it)
				Ready.LetGo("Alter_Frostbite")
				for _, next in ipairs({ "Inferno", "Frostbite" }) do
					Remotes.PlayerAction:FireServer("EquipVariant", next)
					want(waitFor(28, function() return pictured() == "Alter_" .. next end), "you put on " .. next .. ", the picture of you still wears " .. tostring(pictured()))
				end
			end
			want(waitFor(5, function() local chip = (find(key) :: Instance):FindFirstChild("Chip", true) return chip and chip.Image ~= "" and chip.IsLoaded end), "its square has no picture")
		end
		local t0 = os.clock()
		Remotes.PlayerAction:FireServer("EquipVariant", nil) -- (what the button sends; the press itself is a CLICK for a person)
		local off = want(waitFor(3, function() return differs(before, lookOf()) == nil end), "3 s after Take off the body is not the old one: " .. tostring(differs(before, lookOf())))
		local took = os.clock() - t0
		task.wait(0.4)
		want(waitFor(3, function() return says(find("SkinYou"), "Tap a skin!") end), "after Take off the page still says you wear it")
		shut()
		return { fails = fails, passes = passes, off = if off then took else nil }
	end
	-- "u forgot this icon" (owner, 27 Dec): every picture drawn since this check began, on the screen, on signs and boards (the bill of block icons)
	do -- (its own names: other blocks have a `shown` too)
	local drawn: { [string]: string } = {}
	local function shown(g: Instance?): boolean
		while g and g ~= game do
			if g:IsA("GuiObject") and not g.Visible or g:IsA("CanvasGroup") and g.GroupTransparency > 0.95 then return false end
			if g:IsA("LayerCollector") then return g.Enabled end
			g = g.Parent
		end
		return false
	end
	local function gather(from: Instance)
		for i, d in ipairs(from:GetDescendants()) do
			if i % 1500 == 0 then task.wait() end
			if (d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.ImageTransparency < 0.95 and d.AbsoluteSize.X >= 8 then
				local id = string.match(d.Image, "%d%d%d%d%d+")
				if id and not drawn[id] and shown(d) then drawn[id] = string.sub(d:GetFullName(), -70) end
			end
		end
	end
	task.spawn(function()
		local n = 0
		while holder.Parent and not holder:GetAttribute("Stop") do
			pcall(gather, game:GetService("Players").LocalPlayer.PlayerGui)
			if n % 8 == 0 then pcall(gather, workspace) end
			n += 1
			task.wait(1)
		end
	end)
	function do_.icons()
		pcall(gather, workspace)
		local Art = require(game:GetService("ReplicatedStorage").Shared.Config.IconArt)
		local new, old, bad, count = {}, {}, {}, 0
		for _, set in ipairs({ Art.Real, Art.Shape }) do for _, id in pairs(set) do new[string.match(tostring(id), "%d+") or ""] = true end end
		for _, set in ipairs({ Art.Pack, Art.Own }) do for name, id in pairs(set) do old[string.match(tostring(id), "%d+") or ""] = name end end
		for id, name in pairs(Art.Old2New()) do old[id] = old[id] or name end
		for id, path in pairs(drawn) do
			count += 1
			if old[id] and not new[id] and not string.find(path, "PlayerGui.Settings", 1, true) and not string.find(path, "Body.Grid.codes.Icon", 1, true) and not string.find(path, "LiftSoul.Screen.LeftSide.PumpFlame", 1, true) and not string.find(path, ".Me.Fire", 1, true) then table.insert(bad, "old picture (" .. old[id] .. ") " .. id .. " at " .. path) end -- (Settings: its gold line icons are meant)
		end
		return { bad = bad, count = count }
	end
	end
	function do_.gift(text: string): boolean -- (28 Dec: the one line for a gift at the join)
		return waitFor(30, function()
			local band = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Notifications") -- (made when the first line comes)
			local label = band and band:FindFirstChild("Text", true)
			return label ~= nil and label.Parent.Visible and string.find(string.lower(label.Text), text, 1, true) ~= nil -- (the next-step pointer goes first)
		end) == true
	end
	function do_.copies(): number
		local n = 0
		for _, m in ipairs(game:GetService("CollectionService"):GetTagged("Coach")) do if not m:IsDescendantOf(workspace) then n += 1 end end
		return n
	end
	function do_.speech(text: string)
		local gui, out = game:GetService("Players").LocalPlayer.PlayerGui, { seen = false, name = "", old = nil }
		local t = os.clock()
		while os.clock() - t < 14 and not out.seen do
			local panel = gui:FindFirstChild("StoryCaption") and gui.StoryCaption:FindFirstChild("Panel", true)
			local words, who = {}, ""
			for i = 1, 3 do local l = panel and panel.Visible and panel:FindFirstChild("Line" .. i) if l then table.insert(words, l.Text) end end
			if table.concat(words, " ") == text then out.seen, out.name, out.face = true, if panel:FindFirstChild("Who") then panel.Who.Text else "", panel:FindFirstChild("Face") ~= nil end
			for _, home in ipairs({ gui, workspace }) do for _, g in ipairs(home:GetDescendants()) do
				if g:IsA("BillboardGui") and g.Enabled and (string.find(g.Name, "Bubble") or g.Name == "CoachSpeech") then
					for _, l in ipairs(g:GetDescendants()) do if l:IsA("TextLabel") and l.Text == text then out.old = g.Name end end
				end
			end end
			if out.old then break end
			task.wait(0.2)
		end
		return out
	end
	function do_.skate(on: boolean) Remotes.PlayerAction:FireServer("Skate", on) return true end
	-- the cards of the Items window, the rank page, the Physique window, your outline
	function do_.itemsWindow()
		local bad, good, boxes, skins = {}, 0, 0, 0
		for _, tab in ipairs({ "Items", "Auras" }) do
			UIBus.OpenInventory:Fire(tab)
			if not waitFor(4, function() local g = shown("Grid") return g and #g:GetChildren() > 0 end) then table.insert(bad, tab .. ": no cards") continue end
			task.wait(0.8)
			local seen, n, none, twice = {}, 0, {}, {}
			local grid, live = waitFor(3, function() return shown("Grid") end) :: any, {}
			if not grid then table.insert(bad, tab .. ": the page is gone again") continue end -- (28 Dec: a 3D piece is there only while its card is on the screen)
			for y = 0, grid.AbsoluteCanvasSize.Y, math.max(60, grid.AbsoluteSize.Y * 0.5) do
				grid.CanvasPosition = Vector2.new(0, y)
				task.wait(0.4) -- (29 Dec) a live 3D card came after 0.1 s: the Frost Scarf read as "no picture"
				for _, v in ipairs(grid:GetDescendants()) do
					if v.Name == "Icon" and v:IsA("ViewportFrame") and v:FindFirstChildWhichIsA("BasePart", true) then
						while v.Parent ~= grid do v = v.Parent :: any end
						live[v.Name] = true
					end
				end
			end
			for _, card in ipairs(grid:GetChildren()) do
				if not card:IsA("GuiObject") then continue end
				n += 1
				local sign = nil
				for _, x in ipairs(card:GetDescendants()) do
					if x.Name ~= "Icon" or not x.Parent or x.Parent.Name ~= "Face" then continue end
					if x:IsA("ImageLabel") and x.Image ~= "" and x.AbsoluteSize.X > 60 then sign = x.Image elseif x:IsA("ViewportFrame") and x:FindFirstChildWhichIsA("BasePart", true) then sign = "live " .. card.Name end
				end
				if live[card.Name] then sign = "live " .. card.Name end
				if not sign then table.insert(none, card.Name) elseif seen[sign] then table.insert(twice, card.Name .. " = " .. seen[sign]) else good += 1 seen[sign] = card.Name end
			end
			if tab == "Items" then
				boxes = n
				if n > 32 then table.insert(bad, "the Bag has " .. n .. " boxes, 32 is the most") else good += 1 end
			end
			if #none > 0 then table.insert(bad, tab .. ": " .. #none .. " cards without a picture: " .. table.concat(none, ", ", 1, math.min(5, #none))) end
			if #twice > 0 then table.insert(bad, tab .. ": " .. #twice .. " cards share a picture: " .. table.concat(twice, ", ", 1, math.min(5, #twice))) end
		end
		-- (28 Dec) a running boost: the page is not made again every second, and it stays where you scrolled it
		do
			local me = game:GetService("Players").LocalPlayer
			UIBus.OpenInventory:Fire("Items")
			local grid = nil :: any
			waitFor(6, function()
				grid = shown("Grid")
				for _, x in ipairs(if grid then grid:GetChildren() else {}) do if string.find(x.Name, "^boost:") then return true end end
				return false
			end)
			task.wait(0.8)
			grid = shown("Grid") :: any
			local top, runs = nil, nil -- (the first box is the picked one)
			for _, x in ipairs(if grid then grid:GetChildren() else {}) do
				if x:IsA("GuiObject") and (not top or x.AbsolutePosition.Y * 9 + x.AbsolutePosition.X < top.AbsolutePosition.Y * 9 + top.AbsolutePosition.X) then top = x end
			end
			local id = top and string.match(top.Name, "^boost:(.+)$")
			if id then runs = if id == "Shake" then "ShakeEnds" else "Item_" .. id end
			local old = runs and me:GetAttribute(runs)
			if runs then
				me:SetAttribute(runs, workspace:GetServerTimeNow() + 300)
				task.wait(1.5)
				grid = shown("Grid") :: any
				grid.CanvasPosition = Vector2.new(0, 200)
				task.wait(2.5)
				local now = shown("Grid") :: any
				if not now or now.CanvasPosition.Y < 150 then table.insert(bad, "with a boost running the Bag jumps back to the top") else good += 1 end
				me:SetAttribute(runs, old)
			else table.insert(bad, "no food in the first box of the Bag: " .. (if top then top.Name else "no box")) end
		end
		-- (28 Dec: a picture of you without a head) you are a whole person in every frame of the page
		local whole, headless, firstSeen, opened = 0, 0, nil, os.clock()
		local watch = game:GetService("RunService").RenderStepped:Connect(function()
			local card = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("SkinYou", true) -- (on a PC the open window hangs on PlayerGui.MenuPlate, not in Inventory)
			local live = card and card:FindFirstChild("Live", true)
			local world = live and live:FindFirstChildOfClass("WorldModel")
			local model = world and world:FindFirstChildOfClass("Model")
			if not model then return end
			local head = model:FindFirstChild("Head")
			if head and head:IsA("BasePart") and head.Transparency < 0.5 and head.Size.Y > 0.3 then whole += 1 firstSeen = firstSeen or os.clock() - opened else headless += 1 end
		end)
		UIBus.OpenInventory:Fire("Skins")
		local you = waitFor(4, function() return shown("SkinYou") end)
		waitFor(3, function() return whole > 30 end)
		watch:Disconnect()
		if headless > 0 or whole == 0 then table.insert(bad, "the SKINS page: " .. headless .. " frames with a you without a head, " .. whole .. " whole") else good += 1 end
		if firstSeen and firstSeen > 0.6 then table.insert(bad, string.format("the SKINS page shows you only after %.2f s", firstSeen)) end
		if you then
			task.wait(0.5)
			local stage = (shown("SkinYou") :: any).Parent
			local low, high, pieces, blank = stage.AbsolutePosition, stage.AbsolutePosition + stage.AbsoluteSize, {}, 0
			for _, chip in ipairs(stage:GetDescendants()) do
				if chip.Name ~= "Chip" then continue end
				local a, z = chip.AbsolutePosition, chip.AbsolutePosition + chip.AbsoluteSize
				local plate = chip.Parent and chip.Parent:FindFirstChild("Fill") -- (behind the card's own plate nobody sees it)
				if chip.Image == "" or pieces[tostring(chip.ImageRectOffset)] or plate and plate.ZIndex > chip.ZIndex then blank += 1 end
				pieces[tostring(chip.ImageRectOffset)] = true
				if a.X >= low.X - 1 and a.Y >= low.Y - 1 and z.X <= high.X + 1 and z.Y <= high.Y + 1 and chip.AbsoluteSize.X >= 40 then skins += 1 end
			end
			if blank > 0 then table.insert(bad, blank .. " skin squares without a picture of their own") end
			local Alters, all = require(ReplicatedStorage.Shared.Config.Alters), 0
			-- (28 Dec, owner: "there is suppose to be only the robux paid and limited and exclusive skins") the 9 real ones, none of the 25 old looks
			local real = {}
			for _, v in ipairs(Alters.Variants) do real["skin:" .. v.id] = true all += 1 end
			local cards, strange = {}, {}
			for _, x in ipairs(stage:GetDescendants()) do
				if x:IsA("GuiButton") and (string.find(x.Name, "^skin:") or string.find(x.Name, "^alter:")) then
					if real[x.Name] and not cards[x.Name] then cards[x.Name] = true else table.insert(strange, x.Name) end
				end
			end
			if #strange > 0 then table.insert(bad, #strange .. " skins that should not be there: " .. table.concat(strange, ", ", 1, math.min(4, #strange))) else good += 1 end
			for name in pairs(real) do if not cards[name] then table.insert(bad, name .. " is owned and not on the page") end end
			if skins ~= all then table.insert(bad, "skins on the screen at once: " .. skins .. " of " .. all) else good += 1 end
		else table.insert(bad, "no page with all skins") end
		-- (28 Dec, owner: "most players will be playing on low end devices with like 1gb of ram free") nothing of the window may stay when it is shut
		local gui = game:GetService("Players").LocalPlayer.PlayerGui.Inventory
		local open = #gui:GetDescendants()
		shut()
		waitFor(3, function() return #gui:GetDescendants() < 100 end)
		local left = #gui:GetDescendants()
		if left >= 100 then table.insert(bad, "shut, the Items window still keeps " .. left .. " GUI things (at most 100)") else good += 1 end
		if open > 1500 then table.insert(bad, "open, the Items window has " .. open .. " GUI things (at most 1500)") else good += 1 end
		return { bad = bad, good = good, boxes = boxes, skins = skins }
	end
	function do_.bag()
		local fails, passes, n = {}, 0, 0
		local function want(ok, text: string) if ok then passes += 1 else table.insert(fails, text) end return ok end
		local find = shown
		for _, tab in ipairs({ "Items", "Auras", "Bars", "Ranks" }) do
			UIBus.OpenInventory:Fire(tab)
			if not want(waitFor(4, function() local g = find("Grid") return g and #g:GetChildren() > 1 end), tab .. ": no cards") then continue end
			task.wait(0.8)
			local empty = {}
			for _, card in ipairs((find("Grid") :: Instance):GetChildren()) do
				if not card:IsA("GuiObject") then continue end
				n += 1
				local art = nil
				for _, x in ipairs(card:GetDescendants()) do if x:IsA("ImageLabel") and x.Name == "Icon" and x.Parent and x.Parent.Name == "Face" and x.Image ~= "" and x.AbsoluteSize.X > 60 or x:IsA("ViewportFrame") and x.Name == "Icon" and x:FindFirstChildWhichIsA("BasePart", true) then art = x end end -- (a kit icon in a tile, not on the Face, is a dark line drawing: nobody sees it on steel)
				if art then passes += 1 else table.insert(empty, card.Name) end
			end
			if #empty > 0 then table.insert(fails, tab .. ": " .. #empty .. " cards without a picture: " .. table.concat(empty, ", ", 1, math.min(6, #empty))) end
		end
		-- (the rank page is open) GOLIATH with a total under GOLIATH's: no "Lift 4,659", and the bar = 3,274 of 6,300
		local picked = find("Picked")
		local words = {}
		for _, x in ipairs(if picked then drawn(picked) else {}) do if x:IsA("TextLabel") then table.insert(words, x.Text) end end
		local all = table.concat(words, " | ")
		want(not string.find(all, "^Lift [%d,]+") and not string.find(all, "| Lift [%d,]+"), "the page asks you to lift for a rank you have: " .. all)
		want(string.find(all, "3,274", 1, true) and string.find(all, "6,300", 1, true), "your total or the next rank's is not there: " .. all)
		local share = picked and picked:FindFirstChild("Share", true)
		local full = if share and share.Visible then share.Size.X.Scale else 0
		want(math.abs(full - 3274 / 6300) < 0.03, string.format("the bar is %.0f %% full, the numbers beside it say %.0f %%", full * 100, 3274 / 63))
		shut()
		task.wait(0.4)
		UIBus.OpenMuscles:Fire()
		local body = waitFor(4, function()
			local you = find("YourBody")
			if not you or #drawn(you.Parent) == 0 then return nil end
			local model = you:FindFirstChildWhichIsA("Model", true)
			return (you:IsA("ImageLabel") and you.IsLoaded) or (model and model:FindFirstChild("Head", true) and model:FindFirstChild("UpperTorso", true))
		end)
		want(body, "Physique: your own body is not in the picture")
		want(not find("BigIcon"), "Physique: a dumbbell stands where your body belongs")
		shut()
		want(waitFor(2, function() return not find("YourBody") end), "Physique: the body stays behind when the window is shut")
		local tier = player:GetAttribute("GlowTier")
		player:SetAttribute("GlowTier", #require(ReplicatedStorage.Shared.Config.MuscleTiers).List) -- (the strongest Body Glow: red)
		task.wait(0.8)
		local line = player.Character and player.Character:FindFirstChild("PlayerOutline")
		player:SetAttribute("GlowTier", tier)
		want(line and line.OutlineTransparency >= 0.75 and line.DepthMode == Enum.HighlightDepthMode.Occluded, "a hard line in your Body Glow colour round your own body: " .. (if line then string.format("transparency %.2f, %s", line.OutlineTransparency, line.DepthMode.Name) else "none"))
		return { fails = fails, passes = passes, note = n .. " cards, the rank page, Physique, your outline" }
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
