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

function D.Run(opts)
	opts = opts or {}
	lines, counts = {}, { PASS = 0, FAIL = 0, WARN = 0, SKIP = 0 }
	for _, f in ipairs({ D.Place, D.ServerPrompts }) do
		local ok, err = pcall(f)
		if not ok then out("FAIL", "DOCTOR", "(server)", "the check itself errored: " .. tostring(err)) end
	end
	if opts.roam then local ok, err = pcall(D.Roam) if not ok then out("FAIL", "ROAM", "(doctor)", tostring(err)) end end
	table.insert(lines, string.format("GymArcDoctor (server): %d PASS, %d FAIL, %d WARN, %d SKIP", counts.PASS, counts.FAIL, counts.WARN, counts.SKIP))
	local text = table.concat(lines, "\n")
	print(text)
	return text, counts
end
return D
