--[[ (26 Dec 2026) The lag drive of what_if.luau, but it says WHICH part of the map came into the world in a slow frame (three names
	deep), counts what the phone holds at the start, and gives the numbers of each stretch apart.
	Play, test store: first the server call of what_if.luau (it makes ReplicatedStorage._WhatIfMove), then this file with execute_luau,
	Client. O on top changes it: O = { phone = true, sec = 36, cut = 18, from = 0, hour = 22, ms = 40 }
	First looks whether the PC can measure at all: standing still a frame must be about 17 to 20 ms, or Studio is too full (27 Dec: 30 GB).
	36 s = 4,600 studs: past the rewards hall. Compare only the first drive of fresh Plays.
	Most a group could ever give back (27 Dec): take it out in the Play before the client call, on the Server:
	workspace.Yangon1to1.Roads.Collide.Parent = game.ServerStorage (or Buildings.Shell). Only the camera flies, so nothing falls.
	No shorter freezes without it = joining or thinning that group is wasted work. ]]
O = O or {}
local SEC, CUT, SLOW = O.sec or 36, O.cut or 18, O.ms or 40
local START, DIR = Vector3.new(34731, 56, 26566), Vector3.new(0.121, 0, -0.993)
local RS, cam, me = game:GetService("RunService"), workspace.CurrentCamera, game.Players.LocalPlayer
me:SetAttribute("TestLowEnd", O.phone ~= false)
workspace:SetAttribute("PreviewHour", O.hour or 22)
local move = game.ReplicatedStorage:WaitForChild("_WhatIfMove", 10)
local from = START + DIR * (O.from or 0)
local pos, t0, flying = from, os.clock(), false
move:InvokeServer(from)
local c = RS.PreRender:Connect(function()
	if flying then pos = from + DIR * 128 * (os.clock() - t0) end
	cam.CFrame = CFrame.lookAt(pos, pos + DIR)
	cam.FieldOfView = 70
end)
-- loaded: the number of things stands still for 2 s
local last, still, w0 = -1, 0, os.clock()
while os.clock() - w0 < 30 and still < 2 do
	local n = #workspace:GetDescendants()
	still = if math.abs(n - last) < 30 then still + 1 else 0
	last = n
	task.wait(1)
end
local s0, sn, sw = os.clock(), 0, 0
local sb = s0
while os.clock() - s0 < 3 do
	RS.Heartbeat:Wait()
	sn += 1
	sw = math.max(sw, os.clock() - sb)
	sb = os.clock()
end
local parts, hold = 0, {}
for _, d in workspace:GetDescendants() do
	if d:IsA("BasePart") then parts += 1 end
end
for _, k in workspace:GetChildren() do
	local n = #k:GetDescendants()
	if n > 1500 then table.insert(hold, k.Name .. " " .. n) end
end
local out = { string.format("standing still %.1f ms a frame, worst %d; Studio uses %d MB", 3000 / sn, sw * 1000, game:GetService("Stats"):GetTotalMemoryUsageMb()), string.format("at the start the phone holds %d things, %d parts (loaded in %.0f s): %s", last, parts, os.clock() - w0, table.concat(hold, ", ")) }

local who, all, going = {}, {}, true
local c2 = workspace.DescendantAdded:Connect(function(d)
	local names, x = {}, d
	while x and x ~= workspace do
		table.insert(names, x.Name)
		x = x.Parent
	end
	local n = #names
	local k = names[n] or "?"
	for i = n - 1, math.max(n - 3, 1), -1 do k ..= "." .. names[i] end
	who[k] = (who[k] or 0) + 1
end)
task.spawn(function() while going do move:InvokeServer(pos) task.wait(0.2) end end)
local stretch = {}
t0, flying = os.clock(), true
local before = t0
while os.clock() - t0 < SEC do
	RS.Heartbeat:Wait()
	local now = os.clock()
	local ms, t = (now - before) * 1000, now - t0
	local s = t // CUT + 1
	local S = stretch[s] or { times = {}, slow = {}, with = {}, sum = 0, came = 0 }
	stretch[s] = S
	table.insert(S.times, ms)
	S.sum += ms
	local l = {}
	for k, v in who do
		all[k] = (all[k] or 0) + v
		S.came += v
		if v > 5 then table.insert(l, { v, k .. " " .. v }) end
	end
	if ms > SLOW then
		table.sort(l, function(a, b) return a[1] > b[1] end)
		local text = {}
		for i = 1, math.min(#l, 6) do text[i] = l[i][2] end
		table.insert(S.slow, { ms, string.format("%.1f s: %d ms (%s)", t, ms, if #text > 0 then table.concat(text, ", ") else "nothing new") })
		local seen = {}
		for _, e in l do
			local k = string.match(e[2], "^[^%.]+%.?[^%.]*") or e[2]
			if string.sub(k, 1, 10) == "YgnKitNear" then k = "YgnKitNear" end
			if not seen[k] then seen[k] = true S.with[k] = (S.with[k] or 0) + 1 end
		end
		if #l == 0 then S.with["nothing new"] = (S.with["nothing new"] or 0) + 1 end
	end
	table.clear(who)
	before = os.clock()
end
going = false
c:Disconnect() c2:Disconnect()
for i, S in stretch do
	table.sort(S.times)
	local n = #S.times
	if n > 20 then
		table.sort(S.slow, function(a, b) return a[1] > b[1] end)
		local worst, with = {}, {}
		for j = 1, math.min(#S.slow, 8) do worst[j] = S.slow[j][2] end
		for k, v in S.with do table.insert(with, k .. " " .. v) end
		table.insert(out, string.format("%d to %d s: %d frames, average %.1f ms, half under %.1f, 1 in 20 over %.1f, 1 in 100 over %.1f, worst %d; slow frames %d; %d things came; in the slow frames: %s\n  %s",
			(i - 1) * CUT, i * CUT, n, S.sum / n, S.times[n // 2], S.times[math.floor(n * 0.95)], S.times[math.floor(n * 0.99)], S.times[n], #S.slow, S.came, table.concat(with, ", "), table.concat(worst, "\n  ")))
	end
end
local l = {}
for k, v in all do table.insert(l, { v, k .. " " .. v }) end
table.sort(l, function(a, b) return a[1] > b[1] end)
local top = {}
for i = 1, math.min(#l, 14) do top[i] = l[i][2] end
table.insert(out, "came most on the whole drive: " .. table.concat(top, ", "))
return table.concat(out, "\n")
