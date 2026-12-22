--[[ GymArcDoctorReps (GYM ARC, 22 Dec 2026): the Reps.Pay check, CLIENT add-on of GymArcDoctor.
Why: on 22 Dec PlayerData.HoldStaminaRegen was missing. Every rep threw on the SERVER and paid nothing, while the client went
on counting reps, so every earlier run looked fine. This row compares three things for one set on one machine:
  * the reps the player's own screen counted (the "N Reps" label),
  * the reps the SERVER paid (its DataChanged updates of the trained muscle),
  * the server's own data before and after (Remotes.GetData): total EXP and the trained muscle must both rise.
It also fails on any server script error since the server half's D.Watch() (attribute DoctorServerErrors).

Use, in a Play on temp data, once per machine (3 machines: a barbell, a dumbbell or cable, a leg one):
  Server: require(game.ServerStorage.Tools.GymArcDoctor).Watch()          once per Play
  Client: get on the machine (E), then  R.Start()                         R = require(this module)
  Client: 10 or more real rep clicks (user_mouse_input)
  Client: return R.Finish({ reps = 10 })
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local R = {}
local run = nil

local function serverData()
	local ok, data = pcall(function() return ReplicatedStorage.Remotes.GetData:InvokeServer() end)
	return if ok and type(data) == "table" and type(data.muscles) == "table" then data else nil
end
local function muscleTotal(Muscles, m)
	local t = m.xp or 0
	for level = m.level - 1, 0, -1 do
		local ok, need = pcall(Muscles.XpToNext, level)
		if ok and type(need) == "number" then t += need end
	end
	return t
end
local function repLabel()
	for _, d in ipairs(Players.LocalPlayer.PlayerGui:GetDescendants()) do
		if d:IsA("TextLabel") and string.match(d.Text, "^%d+ Reps?$") then
			local shown, p = true, d
			while p and not p:IsA("PlayerGui") do
				if (p:IsA("GuiObject") and not p.Visible) or (p:IsA("ScreenGui") and not p.Enabled) then shown = false break end
				p = p.Parent
			end
			if shown then return d end
		end
	end
	return nil
end
local function nearestMachine()
	local root = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local best, dist = nil, math.huge
	for _, m in ipairs(game:GetService("CollectionService"):GetTagged("Machine")) do
		if root and m:IsA("Model") and m:GetAttribute("MachineId") then
			local d = (m:GetPivot().Position - root.Position).Magnitude
			if d < dist then best, dist = m, d end
		end
	end
	return best
end

function R.Start()
	if run then for _, c in ipairs(run.conns) do c:Disconnect() end run = nil end
	if not Players.LocalPlayer:GetAttribute("OnMachine") then return "not on a machine" end
	local model = nearestMachine()
	local Config = ReplicatedStorage.Shared.Config
	local machine = model and require(Config.Machines).ById[model:GetAttribute("MachineId")]
	if not machine then return "no machine found" end
	local before = serverData()
	if not before then return "GetData gave nothing" end
	local label = repLabel()
	run = { id = machine.id, muscle = machine.muscles[1].id, before = before, counted = 0, paid = 0, refused = {}, conns = {}, label = label ~= nil }
	local mine = run
	if label then
		local last = tonumber(string.match(label.Text, "%d+")) or 0
		table.insert(run.conns, label:GetPropertyChangedSignal("Text"):Connect(function()
			local n = tonumber(string.match(label.Text, "^(%d+) Rep"))
			if not n then return end
			if n > last then mine.counted += n - last end
			last = n
		end))
	end
	table.insert(run.conns, ReplicatedStorage.Remotes.DataChanged.OnClientEvent:Connect(function(path)
		if type(path) == "table" and path[1] == "muscles" and path[2] == mine.muscle then mine.paid += 1 end
	end))
	table.insert(run.conns, ReplicatedStorage.Remotes.RepResult.OnClientEvent:Connect(function(r)
		if type(r) ~= "table" then return end
		for _, k in ipairs({ "noStamina", "tooHeavy", "maxRest" }) do if r[k] then mine.refused[k] = (mine.refused[k] or 0) + 1 end end
	end))
	return "started on " .. run.id .. " (trains " .. run.muscle .. "), rep label " .. (if label then "'" .. label.Text .. "'" else "NOT FOUND")
end

function R.Finish(opts)
	opts = opts or {}
	local want = opts.reps or 10
	if not run then return "FAIL  REPSPAY   (doctor)  Finish without Start" end
	task.wait(2.5) -- (the last rep's answer)
	local r = run
	run = nil
	for _, c in ipairs(r.conns) do c:Disconnect() end
	local after = serverData()
	local lines, fails = {}, 0
	local function out(ok, status, detail)
		if not ok then fails += 1 end
		table.insert(lines, string.format("%s  %-9s %s  %s", if ok then "PASS" else (status or "FAIL"), "REPSPAY", r.id, detail))
	end
	if not after then return "FAIL  REPSPAY   " .. r.id .. "  GetData gave nothing after the set" end
	local Muscles = require(ReplicatedStorage.Shared.Config.Muscles)
	local function total(d) local t = 0 for _, m in pairs(d.muscles) do t += muscleTotal(Muscles, m) end return t end
	local e0, e1 = total(r.before), total(after)
	local m0, m1 = muscleTotal(Muscles, r.before.muscles[r.muscle]), muscleTotal(Muscles, after.muscles[r.muscle])
	local refusedText = ""
	local refused = 0
	for k, n in pairs(r.refused) do refused += n refusedText ..= " " .. k .. "=" .. n end
	out(r.counted >= want, "FAIL", string.format("the screen counted %d reps (want %d)%s", r.counted, want, if r.label then "" else ", rep label not found"))
	-- (a refused rep pays nothing by design; one rep may still be in the air)
	out(r.paid >= math.min(r.counted, want) - refused - 1 and r.paid > 0, "FAIL", string.format("the server paid %d of %d counted reps%s", r.paid, r.counted, refusedText))
	out(e1 > e0, "FAIL", string.format("server EXP, all muscles: %.2f -> %.2f", e0, e1))
	out(m1 > m0, "FAIL", string.format("server %s: %.2f -> %.2f", r.muscle, m0, m1))
	local errs = ReplicatedStorage:GetAttribute("DoctorServerErrors")
	if errs == nil then
		out(false, "FAIL", "the server watch is off: run GymArcDoctor.Watch() on the server first")
	else
		out(errs == 0, "FAIL", errs .. " server script errors" .. (if errs > 0 then ": " .. tostring(ReplicatedStorage:GetAttribute("DoctorServerErrorText")) else ""))
	end
	table.insert(lines, string.format("GymArcDoctorReps %s: %d PASS, %d FAIL", r.id, #lines - fails, fails))
	local text = table.concat(lines, "\n")
	print(text)
	return text, fails
end
return R
