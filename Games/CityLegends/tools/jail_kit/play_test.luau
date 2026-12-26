--[[ play_test (26 Dec 2026): plays the jail and the jobs' bases by itself, for testing alone. Runs as the LocalScript ZZ_Test in
	StarterPlayerScripts (put there by setup_test.luau, taken out by tools/leave_studio.luau), so it has the game's own modules.
	In the Play, on the client:  local T = game.ReplicatedStorage._JT   T:Invoke("foot")  ("go", "door" | "roof" | "truck", just run?)  ("where")
		("say") = what happened since  ("job", id) = the same call as the menu's button  ("quit")
	On the server:  local S = game.ServerStorage._JS   S:Invoke("wanted", 2)  ("catch") = the stand-in officer beside you  ("state")  ("cash", n) ]]
local Players, RS, Run = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService")
local JD = require(RS.Shared.JailData:Clone())
local F, v = JD.Frame, Vector3.new
local player = Players.LocalPlayer
local J = { log = {}, on = false, dir = nil }
Run:BindToRenderStep("JailTestWalk", Enum.RenderPriority.Input.Value + 20, function() if J.on and J.dir then player:Move(J.dir, false) end if J.on and J.jump and J.hum then J.jump = false J.hum:ChangeState(Enum.HumanoidStateType.Jumping) end end) -- (after the game's own controls, which would stop it)
_G.J = J
local WAY = {
	door = { v(-28, 0, 107.4), v(-26.5, 0, 101.5), v(-26.5, 0, 92), v(12.5, 0, 92), v(12.5, 0, 80), v(2, 0, 71), v(-12, 0, 65), v(-12, 0, 50) },
	roof = { v(-28, 0, 107.4), v(-16, 0, 106), v(-6, 0, 112), v(-6, 0, 130), v(-10.3, 0, 137.6), v(-10.3, 5, 142.4), v(-15.4, 9.6, 144.7), v(-20.5, 14, 144.7), v(-33, 14, 140), v(-46, 14, 104), v(-52, 13, 92), v(-72, 13, 78), v(-72, 13, 57), v(-72, 0, 50) },
	truck = { v(-28, 0, 107.4), v(-16, 0, 106), v(-6, 0, 116), v(10, 0, 116), v(50, 0, 110), v(74, 0, 133), v(74, 2, 123) },
}
local JUMPS = { roof = { [6] = true, [7] = true, [8] = true, [11] = true } }
local function say(s) table.insert(J.log, string.format("%.1f %s", workspace:GetServerTimeNow() % 1000, s)) end
function J.stop() J.on = false end
function J.where()
	local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not r then return "no character" end
	local p = F:PointToObjectSpace(r.Position)
	return string.format("%s %.1f, %.1f, %.1f", JD.zone(p), p.X, p.Y, p.Z)
end
function J.go(way, blind)
	J.on = true
	task.spawn(function()
		local list, i, started, last = WAY[way], 1, os.clock(), nil
		say("start " .. way .. " " .. J.where())
		while J.on and player:GetAttribute("Lockup") and os.clock() - started < 58 do
			Run.Heartbeat:Wait()
			local c = player.Character
			local r, h = c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
			if not r or not h then continue end
			local t = workspace:GetServerTimeNow()
			local p = F:PointToObjectSpace(r.Position)
			local zone = JD.zone(p)
			if zone == "cell" and i > 2 then say("back in the cell") i = 1 end
			if zone ~= last then say(zone) last = zone end
			if zone == "cell" and t < (player:GetAttribute("CellOpen") or 0) + 0.6 then J.dir = Vector3.zero continue end
			local goal = list[i]
			local d = v(goal.X - p.X, 0, goal.Z - p.Z)
			if d.Magnitude < 1.6 then
				if i < #list then i += 1 continue end
				J.dir = Vector3.zero
				continue
			end
			local dir = d.Unit
			-- stops before a light that would touch it
			local danger = false
			if not blind then
				for _, s in { 0.1, 0.3, 0.5 } do
					local q = p + dir * 16 * s
					if zone == "yard" then danger = danger or JD.lampSees(t + s, q, -1) end
					for _, k in JD.Cams do danger = danger or JD.camSees(k, t + s, q, -0.5) end
				end
				for g, gate in JD.Gates do
					if math.abs(p.Z - gate.at.Z) < 4 and math.abs(p.X - gate.at.X) < 6 and JD.gateOpen(g, t) < 0.9 then danger = true end
				end
			end
			J.dir = if danger then Vector3.zero else F:VectorToWorldSpace(dir)
			if not danger and JUMPS[way] and JUMPS[way][i] and h.FloorMaterial ~= Enum.Material.Air and (d.Magnitude < 5.5 or i == 11 and p.X < -46.6) then J.hum, J.jump = h, true end
		end
		say(if player:GetAttribute("Lockup") then "still in: " .. J.where() else "OUT after " .. math.floor(os.clock() - started) .. " s")
		J.on, J.dir = false, nil
	end)
end

local C = player:WaitForChild("PlayerScripts"):WaitForChild("Client")
local R = RS:WaitForChild("Remotes")
for _, n in { "CrimeEvent", "PoliceEvent" } do
	local r = R:WaitForChild(n, 20)
	if r then r.OnClientEvent:Connect(function(m) if type(m) == "table" then say(n .. " " .. tostring(m.kind) .. " " .. tostring(m.how or m.level or m.way or "")) end end) end
end
for _, a in { "Lockup", "Wanted", "Bail", "CellOpen", "Officer", "Job" } do player:GetAttributeChangedSignal(a):Connect(function() say(a .. "=" .. tostring(player:GetAttribute(a))) end) end
local T = {}
function T.foot()
	player:SetAttribute("TestDrive", nil)
	if require(C.Driving).isDriving() then require(C.OnFoot).getOut() end
	for _ = 1, 80 do if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then return "on foot" end task.wait(0.1) end
	return "no character"
end
function T.go(way, blind) J.go(way, blind) return "going " .. way end
function T.where() return J.where() end
function T.say() local o = table.concat(J.log, "\n") J.log = {} return o end
function T.job(id) local JC = require(C.JobsClient) local r = JC.call("take", id) return if type(r) == "table" then "ok " .. tostring(r.ok) .. " base " .. tostring(r.base) .. " " .. tostring(r.message) else tostring(r) end
function T.quit() local JC = require(C.JobsClient) local r = JC.call("quit", JC.getState().job) return type(r) == "table" and tostring(r.ok) end
function T.drive() return tostring(require(C.Driving).isDriving()) end
local f = Instance.new("BindableFunction")
f.Name = "_JT"
f.OnInvoke = function(w, ...) local ok, r = pcall(T[w], ...) return tostring(r) end
f.Parent = RS
