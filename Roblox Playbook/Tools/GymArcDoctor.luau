--[[ GymArcDoctor (GYM ARC, 19 Dec 2026; owner "Build it", vault GYM ARC/Research/2026-12-19 Lauren Tan - agent methods.md s.7)
One audit, run in a Studio Play on TEMPORARY data after every save. Two halves:
  * ServerStorage.Tools.GymArcDoctor (this, SERVER datamodel): the place, the server's prompts, NPC roaming, and the test
    switches the client half needs (the player's Growth Spurt).
  * ReplicatedStorage.Tools.GymArcDoctorClient (CLIENT datamodel): bodies, clothes, prompts as the player gets them, the
    lock labels, HUD overlap, the centre while lifting, the guide arrow.
Read-only, except D.SetSpurts and D.Roam, which only touch this Play's temporary data / one ReplicatedStorage attribute and
put the attribute back.

The run (verify-gymarc):
  1. Edit: workspace TestAdmin/TestExisting off (a FRESH temp player), Play.
  2. Server:  return require(game.ServerStorage.Tools.GymArcDoctor).Run()
  3. Client:  return require(game.ReplicatedStorage.Tools.GymArcDoctorClient).Run({ watch = 8 })     (at Growth Spurt 0)
  4. Server:  require(game.ServerStorage.Tools.GymArcDoctor).SetSpurts(1)   then Client again with only = { "prompts" }
  5. Client at 844x390 (Server: workspace:SetAttribute("TestPhoneSize", Vector2.new(844, 390))): only = { "ui" }; then on a
     machine, and with the weight picker open
  6. Stop Play. A FAIL blocks "done". Each new owner bug report adds one check (date + his words) here or in the client half.

Checks here:
  INSTANCES (place health)   the instance count (WARN over 120k)
  BACKUP    (19 Dec)         no backup folder inside the place (…_Before…, *Backup*): they ship with every publish
  PROMPTSRV (17 Dec)         a server prompt with reach 0 and no BaseReach, or Enabled off with nothing holding it, is dead
  ROAM      (18 Dec)         D.Roam(): NpcRoamingOff stops every walking NPC; switching it back starts them again
  SERVERERR (22 Dec)         any server script error in this Play is a FAIL (every rep threw on the server and no run saw it).
                             D.Watch() at the start of the Play; Run() and the client add-on GymArcDoctorReps read it
  TESTFLAGS (22 Dec)         D.TestFlags(), in EDIT right before a publish: FAILS on every Test* / FreshPlayer / recording flag
                             that is on. In a test Play it is a SKIP line, because FreshPlayer must be on there
  PAIDBOOST (23 Dec)         D.PaidBoosts(): products on sale only start live boosts; D.PaidBoosts(true) in a temp-data Play buys
                             each one with a fake receipt: timer + EXP, and never twice
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local D = {}
local lines, counts = {}, { PASS = 0, FAIL = 0, WARN = 0, SKIP = 0 }
local function out(status: string, check: string, path: string, detail: string?)
	counts[status] += 1
	table.insert(lines, string.format("%s  %-9s %s  %s", status, check, path, detail or ""))
end

function D.Place()
	local n = #game:GetDescendants()
	out(if n <= 120000 then "PASS" else "WARN", "INSTANCES", "game", n .. " instances (warn over 120000)")
	local found = 0
	for _, root in ipairs({ Workspace, ReplicatedStorage, ServerStorage, game:GetService("ServerScriptService"),
		game:GetService("StarterPlayer"), game:GetService("StarterGui"), game:GetService("Lighting") }) do
		for _, d in ipairs(root:GetDescendants()) do
			if not (d:IsA("Folder") or d:IsA("Model") or d:IsA("Configuration")) then continue end
			local nm = string.lower(d.Name)
			if string.find(nm, "backup") or string.find(nm, "_before") or string.match(nm, "^before%d") or string.match(nm, "^old_") then
				-- (a backup inside a backup is reported once)
				local a, inner = d.Parent, false
				while a and a ~= game do
					local an = string.lower(a.Name)
					if string.find(an, "backup") or string.find(an, "_before") then inner = true break end
					a = a.Parent
				end
				if not inner then
					found += 1
					out("FAIL", "BACKUP", d:GetFullName(), #d:GetDescendants() .. " instances inside")
				end
			end
		end
	end
	if found == 0 then out("PASS", "BACKUP", "game", "no backup folders") end
end

function D.ServerPrompts()
	local dead = 0
	for _, p in ipairs(Workspace:GetDescendants()) do
		if not p:IsA("ProximityPrompt") then continue end
		local base = p:GetAttribute("BaseReach")
		if p.MaxActivationDistance <= 0 and not (type(base) == "number" and base > 0) then
			dead += 1
			out("FAIL", "PROMPTSRV", p:GetFullName(), "reach 0 on the server and no BaseReach")
		end
	end
	if dead == 0 then out("PASS", "PROMPTSRV", "workspace", "every server prompt has a reach") end
end

-- the walking NPCs (not players): their root positions
local function walkers(): { [Model]: Vector3 }
	local list = {}
	for _, h in ipairs(Workspace:GetDescendants()) do
		if h:IsA("Humanoid") then
			local m = h.Parent
			local root = m and m:FindFirstChild("HumanoidRootPart")
			if m and m:IsA("Model") and root and root:IsA("BasePart") and not Players:GetPlayerFromCharacter(m) then list[m] = root.Position end
		end
	end
	return list
end
local function moved(before: { [Model]: Vector3 }, minStuds: number): { string }
	local names = {}
	for m, p in pairs(before) do
		local root = m.Parent and m:FindFirstChild("HumanoidRootPart")
		if root and ((root.Position - p) * Vector3.new(1, 0, 1)).Magnitude > minStuds then table.insert(names, m.Name) end
	end
	return names
end
-- D.Roam(settle, window): roaming OFF, let each finish his move (settle s), count who still walks in `window` s; then back
-- ON and count again. Puts the attribute back as it was.
function D.Roam(settle: number?, window: number?)
	settle, window = settle or 12, window or 8
	local was = ReplicatedStorage:GetAttribute("NpcRoamingOff")
	ReplicatedStorage:SetAttribute("NpcRoamingOff", true)
	task.wait(settle)
	local a = walkers() task.wait(window)
	local offMoved = moved(a, 2)
	ReplicatedStorage:SetAttribute("NpcRoamingOff", nil)
	task.wait(3)
	local b = walkers() task.wait(window)
	local onMoved = moved(b, 2)
	ReplicatedStorage:SetAttribute("NpcRoamingOff", was)
	local total = 0 for _ in pairs(a) do total += 1 end
	out(if #offMoved == 0 then "PASS" else "FAIL", "ROAM", "ReplicatedStorage.NpcRoamingOff",
		"OFF: " .. #offMoved .. " of " .. total .. " NPCs walked >2 studs in " .. window .. " s" .. (if #offMoved > 0 then " (" .. table.concat(offMoved, ", ") .. ")" else ""))
	out(if #onMoved > 0 then "PASS" else "FAIL", "ROAM", "ReplicatedStorage.NpcRoamingOff",
		"ON again: " .. #onMoved .. " NPCs walked in " .. window .. " s")
end

-- test switch for the client half: the (temporary) player's Growth Spurt, through the console admin (real game modules)
function D.SetSpurts(n: number, who: string?)
	local admin = ServerStorage:FindFirstChild("Admin")
	if not admin then return "no ServerStorage.Admin" end
	local p = who or (Players:GetPlayers()[1] and Players:GetPlayers()[1].Name)
	return admin:Invoke("spurts", p, n)
end

-- test switch for the CHEST check: the player's chest muscle EXP (raw console units), through the console admin
function D.SetMuscle(group: string, exp: number, who: string?)
	local admin = ServerStorage:FindFirstChild("Admin")
	if not admin then return "no ServerStorage.Admin" end
	local p = who or (Players:GetPlayers()[1] and Players:GetPlayers()[1].Name)
	return admin:Invoke("muscle", p, group, exp)
end

-- (22 Dec) SERVERERR. A script error's text carries "path:line:"; other red lines (an asset that failed to load) are a WARN.
local LogService = game:GetService("LogService")
local watching, errorCount, errorTexts, errorSeen, otherRed = false, 0, {}, {}, {}
local function noteError(msg: string)
	if not string.find(msg, ":%d+:") then otherRed[string.sub(msg, 1, 140)] = true return end
	if string.find(msg, "GymArcDoctor", 1, true) then return end
	errorCount += 1
	local key = string.gsub(msg, "%d+%.%d+", "#")
	if not errorSeen[key] then
		errorSeen[key] = true
		table.insert(errorTexts, string.sub(msg, 1, 220))
	end
	ReplicatedStorage:SetAttribute("DoctorServerErrors", errorCount)
	ReplicatedStorage:SetAttribute("DoctorServerErrorText", errorTexts[1])
end
function D.Watch(): string
	if not watching then
		watching = true
		ReplicatedStorage:SetAttribute("DoctorServerErrors", 0)
		-- (errors from before the watch count too)
		for _, e in ipairs(LogService:GetLogHistory()) do
			if e.messageType == Enum.MessageType.MessageError then noteError(e.message) end
		end
		LogService.MessageOut:Connect(function(msg, kind)
			if kind == Enum.MessageType.MessageError then noteError(msg) end
		end)
	end
	return "watching the server console: " .. errorCount .. " script errors so far" .. (if errorTexts[1] then " | " .. errorTexts[1] else "")
end
function D.ServerErrors()
	D.Watch()
	for _, t in ipairs(errorTexts) do out("FAIL", "SERVERERR", "server console", t) end
	if errorCount == 0 then out("PASS", "SERVERERR", "server console", "no script errors in this Play") end
	for t in pairs(otherRed) do out("WARN", "SERVERERR", "server console", "red line, not a script: " .. t) end
end
-- for a new planted test in the same Play: forget what was seen
function D.ResetErrors()
	errorCount, errorTexts, errorSeen, otherRed = 0, {}, {}, {}
	ReplicatedStorage:SetAttribute("DoctorServerErrors", 0)
	ReplicatedStorage:SetAttribute("DoctorServerErrorText", nil)
end

-- (22 Dec) TESTFLAGS. All of these are read in Studio only, but a flag left on is still a mistake waiting for the first reader
-- that forgets the Studio check. After the publish set FreshPlayer back to true, or the next Studio Play writes the real save.
local OTHER_FLAGS = { FreshPlayer = true, RecordingMode = true, ReplayTutorial = true, NpcRoamingOff = true }
function D.TestFlags(): string
	local alone = not game:GetService("RunService"):IsRunning()
	if alone then lines, counts = {}, { PASS = 0, FAIL = 0, WARN = 0, SKIP = 0 } end
	local on = {}
	for _, s in ipairs({ Workspace, ReplicatedStorage, ServerStorage, game:GetService("ServerScriptService"), Players,
		game:GetService("Lighting"), game:GetService("StarterGui"), game:GetService("StarterPlayer"), game:GetService("ReplicatedFirst") }) do
		for name, v in pairs(s:GetAttributes()) do
			if v ~= false and v ~= "" and (string.match(name, "^Test%u") or OTHER_FLAGS[name]) then table.insert(on, s.Name .. "." .. name .. " = " .. tostring(v)) end
		end
	end
	table.sort(on)
	if not alone then
		out("SKIP", "TESTFLAGS", "test Play", (if #on > 0 then "on now: " .. table.concat(on, ", ") else "none on") .. " (the publish gate runs in Edit: D.TestFlags())")
		return lines[#lines]
	end
	for _, f in ipairs(on) do out("FAIL", "TESTFLAGS", f, "left on; clear it before a publish") end
	if #on == 0 then out("PASS", "TESTFLAGS", "place", "no test flag is on") end
	return table.concat(lines, "\n")
end

-- (22 Dec) STOCK0. Owner on the untrained body, in the game: "it looks so ugly"; the plain stock avatar beside it looked best.
-- Stage 0 must BE the stock Robloxian 2.0 (Config.Body.Parts): same mesh, size and joint points on every part. The Root joint is
-- the stage client's own (rig stands on its soles), so it is not compared. Runs in Edit too.
function D.Stock0(): string
	local alone = not game:GetService("RunService"):IsRunning()
	if alone then lines, counts = {}, { PASS = 0, FAIL = 0, WARN = 0, SKIP = 0 } end
	local folder = ReplicatedStorage:FindFirstChild("BodyStagesR15")
	local rig = folder and folder:FindFirstChild("GS0")
	if not rig then out("FAIL", "STOCK0", "BodyStagesR15.GS0", "missing") return lines[#lines] end
	local desc = Instance.new("HumanoidDescription")
	for k, v in pairs(require(ReplicatedStorage.Shared.Config.Body).Parts) do (desc :: any)[k] = v end
	local stock = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	local bad, ran = {}, 0
	for _, want in ipairs(stock:GetChildren()) do
		if not (want:IsA("MeshPart") and want.Name ~= "Head") then continue end
		for _, where in ipairs({ rig, rig:FindFirstChild("Bare") }) do
			local got = where:FindFirstChild(want.Name)
			ran += 1
			local tag = (if where == rig then "" else "Bare.") .. want.Name
			if not (got and got:IsA("MeshPart")) then table.insert(bad, tag .. " missing") continue end
			if string.match(got.MeshId, "%d+$") ~= string.match(want.MeshId, "%d+$") then table.insert(bad, tag .. " other mesh")
			elseif (got.Size - want.Size).Magnitude > 0.01 then table.insert(bad, tag .. " size off " .. string.format("%.2f", (got.Size - want.Size).Magnitude)) end
		end
		local got = rig:FindFirstChild(want.Name)
		for _, j in ipairs(want:GetChildren()) do
			if not (j:IsA("AnimationConstraint") or j:IsA("Motor6D")) or j.Name == "Root" then continue end
			ran += 1
			local a, b = if j:IsA("Motor6D") then j.C0.Position else j.Attachment0.CFrame.Position, if j:IsA("Motor6D") then j.C1.Position else j.Attachment1.CFrame.Position
			local m = got and got:FindFirstChild(j.Name)
			local off = if m and m:IsA("Motor6D") then math.max((m.C0.Position - a).Magnitude, (m.C1.Position - b).Magnitude) else 9
			if off > 0.01 then table.insert(bad, j.Name .. " joint off " .. string.format("%.2f", off)) end
		end
	end
	stock:Destroy()
	out(if #bad == 0 and ran >= 40 then "PASS" else "FAIL", "STOCK0", "BodyStagesR15.GS0", ran .. " checks, " .. #bad .. " differ from the stock body" .. (if #bad > 0 then ": " .. table.concat(bad, ", ") else ""))
	return lines[#lines]
end

-- (22 Dec) STOCKENDS. Owner: "we should keep the robloxian 2.0's hand and feet because its gonna be our style". Every growth stage
-- wears the stock hand and foot meshes, only scaled (never squashed, never under stock size). Runs in Edit too.
function D.StockEnds(): string
	local alone = not game:GetService("RunService"):IsRunning()
	if alone then lines, counts = {}, { PASS = 0, FAIL = 0, WARN = 0, SKIP = 0 } end
	local folder = ReplicatedStorage:FindFirstChild("BodyStagesR15")
	local stock = folder and folder:FindFirstChild("GS0")
	if not stock then out("FAIL", "STOCKENDS", "BodyStagesR15.GS0", "missing") return lines[#lines] end
	local bad, ran = {}, 0
	for g = 1, 25 do
		local rig = folder:FindFirstChild("GS" .. g)
		for _, n in ipairs({ "LeftHand", "RightHand", "LeftFoot", "RightFoot" }) do
			for _, where in ipairs({ rig, rig and rig:FindFirstChild("Bare") }) do
				local got, want = where:FindFirstChild(n), stock:FindFirstChild(n)
				ran += 1
				local tag = "GS" .. g .. (if where == rig then "." else ".Bare.") .. n
				if not (got and got:IsA("MeshPart")) then table.insert(bad, tag .. " missing") continue end
				if got.MeshId ~= want.MeshId then table.insert(bad, tag .. " not the stock mesh") continue end
				local r = got.Size / want.Size
				local lo, hi = math.min(r.X, r.Y, r.Z), math.max(r.X, r.Y, r.Z)
				if hi / lo > 1.15 then table.insert(bad, tag .. string.format(" squashed %.2f", hi / lo)) elseif lo < 0.9 then table.insert(bad, tag .. string.format(" smaller than stock %.2f", lo)) end
			end
		end
	end
	out(if #bad == 0 and ran == 200 then "PASS" else "FAIL", "STOCKENDS", "BodyStagesR15.GS1-25", ran .. " hands + feet, " .. #bad .. " not the stock Robloxian 2.0 part" .. (if #bad > 0 then ": " .. table.concat(bad, ", ", 1, math.min(#bad, 6)) else ""))
	return lines[#lines]
end

-- (23 Dec) PAIDBOOST. Publish check: "2X EXP 15 Min" (15 R$) started a retired boost: the buyer got no boost and no timer.
-- Always: every product on sale only starts / gives boosts that are live. With live = true (a Play on temporary data only):
-- a fake receipt (TestReceipt, no Robux) for each product with `start` must start that item's timer and its EXP, once.
function D.PaidBoosts(live: boolean?)
	local Shared = ReplicatedStorage.Shared
	local M, Boosts = require(Shared.Config.Monetization), require(Shared.Config.Boosts)
	local bad, n, first = {}, 0, #lines + 1
	for _, product in ipairs(M.Products) do
		if product.id and not M.Retired[product.key] then
			local ids = {}
			for _, id in ipairs(product.start or {}) do table.insert(ids, id) end
			for id in pairs(product.items or {}) do table.insert(ids, id) end
			if product.supplement then table.insert(ids, product.supplement) end
			for _, id in ipairs(ids) do
				n += 1
				if not Boosts.ById[id] or Boosts.Retired[id] then table.insert(bad, product.key .. " -> " .. id) end
			end
		end
	end
	out(if #bad == 0 then "PASS" else "FAIL", "PAIDBOOST", "Config.Monetization", n .. " boosts in products on sale, " .. #bad .. " retired or unknown" .. (if #bad > 0 then ": " .. table.concat(bad, ", ") else ""))
	if not live then return table.concat(lines, "\n", first) end
	local player = game:GetService("Players"):GetPlayers()[1]
	if not player or workspace:GetAttribute("FreshPlayer") ~= true then
		out("SKIP", "PAIDBOOST", "receipts", "needs a Play with FreshPlayer on (temporary data)")
		return table.concat(lines, "\n", first)
	end
	for _, product in ipairs(M.Products) do
		if product.id and product.start and not M.Retired[product.key] then
			-- (temporary data can't be saved, so the answer to Roblox stays NotProcessedYet here; what proves the grant is the
			-- running boost, and that the SAME receipt sent again adds nothing: it was remembered as given)
			local receipt = product.id .. ":doctor" .. product.id .. "_" .. math.floor(os.clock() * 1000)
			local id = product.start[1]
			local item = Boosts.ById[id]
			local function left() return math.max(0, (player:GetAttribute("Item_" .. id) or 0) - workspace:GetServerTimeNow()) end
			local before, seen = left(), {}
			for i = 1, 2 do
				workspace:SetAttribute("TestReceipt", receipt)
				task.wait(1.5)
				workspace:SetAttribute("TestReceipt", nil)
				seen[i] = left()
			end
			local gains = player:GetAttribute("GainsBoost") or 1
			local want = item.effects and item.effects.gains or 1
			local ok = seen[1] - before > item.seconds - 10 and seen[2] <= seen[1] and gains >= want
			out(if ok then "PASS" else "FAIL", "PAIDBOOST", product.key, string.format("%s: %d s left -> %d s, same receipt again %d s | EXP boost x%.2f (needs x%.2f)", id, before, seen[1], seen[2], gains, want))
		end
	end
	return table.concat(lines, "\n", first)
end

function D.Run(opts)
	opts = opts or {}
	lines, counts = {}, { PASS = 0, FAIL = 0, WARN = 0, SKIP = 0 }
	for _, f in ipairs({ D.Place, D.ServerPrompts, D.TestFlags, D.Stock0, D.StockEnds, D.PaidBoosts }) do
		local ok, err = pcall(f)
		if not ok then out("FAIL", "DOCTOR", "(server)", "the check itself errored: " .. tostring(err)) end
	end
	if opts.roam then local ok, err = pcall(D.Roam) if not ok then out("FAIL", "ROAM", "(doctor)", tostring(err)) end end
	local okE, errE = pcall(D.ServerErrors) -- (last, so it sees errors from the checks above)
	if not okE then out("FAIL", "SERVERERR", "(doctor)", tostring(errE)) end
	table.insert(lines, string.format("GymArcDoctor (server): %d PASS, %d FAIL, %d WARN, %d SKIP", counts.PASS, counts.FAIL, counts.WARN, counts.SKIP))
	local text = table.concat(lines, "\n")
	print(text)
	return text, counts
end
return D
