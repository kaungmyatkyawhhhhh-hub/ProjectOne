-- first_drive_test.luau (25 Dec 2026): plays and logs a new player's first drive (client/Guide) in a Studio Play test.
-- Edit: _G.testOn() _G.freshOn() workspace FlatUi = true (tools/ui_pack/test_switches.luau). Play. Then paste this on the
-- CLIENT with MODE set, pick a car, wait ~25 s, and read _G.rec.say().
--   MODE "gas"    holds GAS, nothing else: must end in "Guide=4" with no "crash"
--   MODE "play"   does what lights up (gas, steers right for 0.35 s, brakes)
--   MODE "wild"   gas, and steers left and right all the time
--   MODE "stop"   gas for 4 s, 5 s nothing, then gas again
-- It presses the phone's buttons (workspace PreviewPhone = true, set in Edit): on the PC layout use real keys.
-- 14 s after the first delivery the next parcel starts by itself (Guide goes from 4 to nil). Slow phone: a busy loop of
-- 0.058 s in RenderStepped while Guide == 3 gives about 12 fps.
local MODE, WAIT = "gas", 1
local p = game.Players.LocalPlayer
local FD = require(game.ReplicatedStorage.Shared.FirstDrive)
local R = { t0 = os.clock(), rows = {}, ev = {}, mode = MODE }
_G.rec = R
local function now() return os.clock() - R.t0 end
local function ev(s) table.insert(R.ev, string.format("%.2f %s", now(), s)) end
R.ev_ = ev
game.ReplicatedStorage.Remotes.Earned.OnClientEvent:Connect(function(i)
	if type(i) == "table" then ev("EARNED " .. tostring(i.kind) .. " " .. tostring(i.label) .. " " .. tostring(i.amount) .. " x" .. tostring(i.combo)) end
end)
for _, a in { "Guide", "GuideSkipped" } do
	p:GetAttributeChangedSignal(a):Connect(function() ev(a .. "=" .. tostring(p:GetAttribute(a))) end)
end
local function press(name, on)
	local td = p.PlayerGui:FindFirstChild("TouchDrive")
	local b = td and td:FindFirstChild(name, true)
	if b and b:GetAttribute("TestPress") ~= on then b:SetAttribute("TestPress", on) end
end
R.press = press
local function car()
	local f = workspace:FindFirstChild("PlayerCars")
	for _, c in f and f:GetChildren() or {} do if c:GetAttribute("Owner") == p.UserId then return c end end
end
local last, lastWords, lastV, steerTill, sawSteer = 0, "", nil, nil, false
R.conn = game:GetService("RunService").Heartbeat:Connect(function()
	local c = car()
	local root = c and (c.PrimaryPart or c:FindFirstChildWhichIsA("BasePart"))
	local words, extra = {}, {}
	for _, n in { "TouchDrive", "CityLegendsUI" } do
		local g = p.PlayerGui:FindFirstChild(n)
		for _, d in g and g:GetDescendants() or {} do
			if d.Name == "TeachWord" then table.insert(words, d:GetAttribute("En") or d.Text)
			elseif d.Name == "NextGoal" or d.Name == "Band" then table.insert(extra, d.Name) end
		end
	end
	local w = table.concat(words, "+") .. (if #extra > 0 then " [" .. table.concat(extra, ",") .. "]" else "")
	if w ~= lastWords then lastWords = w ev("shows: " .. w) end
	local says = table.concat(words, "+")
	if not R.gasAt and says ~= "" then R.gasAt = now() + WAIT end
	if R.gasAt and now() > R.gasAt and not R.done then
		local t = now() - R.gasAt
		if not R.pressed then R.pressed = true ev("GAS DOWN") end
		if (p:GetAttribute("Guide") or 99) >= 4 then
			R.done = true
			press("GAS", false) press("BRAKE", false) press("SteerLeft", false) press("SteerRight", false)
			ev("hands off")
		else
			local gas, brake, left, right = true, false, false, false
			if MODE == "stop" and t > 4 and t < 9 then gas = false end
			if MODE == "wild" then left, right = t % 1.6 < 0.5, t % 1.6 > 0.8 and t % 1.6 < 1.3 end
			if MODE == "play" then
				if says == "STEER" and not sawSteer then sawSteer = true steerTill = now() + 0.95 end
				right = steerTill ~= nil and now() < steerTill and now() > steerTill - 0.35
				if says == "BRAKE" then gas, brake = false, true end
			end
			press("GAS", gas) press("BRAKE", brake) press("SteerLeft", left) press("SteerRight", right)
		end
	end
	-- (26 Dec) every car passed, paid or not: a PASS with no EARNED, or two EARNED for one PASS, is a fault
	if root and R.pressed and not R.done then
		R.prev = R.prev or {}
		for _, m in workspace.Traffic:GetChildren() do
			local pr = m:IsA("Model") and m.PrimaryPart
			if pr then
				local rel = root.CFrame:PointToObjectSpace(pr.Position)
				local was = R.prev[m]
				R.prev[m] = -rel.Z
				if was and was > 0 and rel.Z >= 0 and math.abs(rel.X) < 16 then ev(string.format("PASS %s lat %.1f", m.Name, rel.X)) end
			end
		end
	end
	if root and now() - last > 0.25 and R.pressed and #R.rows < 200 then
		last = now()
		local d, lat = FD.project(root.Position)
		local v = root.AssemblyLinearVelocity.Magnitude
		table.insert(R.rows, string.format("%.1f d%.0f l%.1f v%.0f", now(), d, lat, v))
		lastV = v
	end
end)
function R.say()
	return string.format("%s now %.1f\n", MODE, now()) .. table.concat(R.ev, "\n") .. "\n" .. table.concat(R.rows, "; ") .. "\n" .. (_G.K and _G.K.wrong() or "")
end
return "recording " .. MODE
