--[[ (26 Dec 2026) THE LAG TEST: what does the game cost at four places, and what would each cost give back?
In a Play (a test save store; take the Studio turn first), two short calls with execute_luau:
  1. Server:	return require(PATH).server()	-- PATH: the module "WhatIf" out of the CityCheckKit asset, see the note
	local f = game:GetService("InsertService"):LoadAsset(75536435379607):FindFirstChild("WhatIf", true) return require(f).server()
  2. Client:	return require(game.ReplicatedStorage:WaitForChild("_WhatIf")).go({ places = { "Start", "P1" }, phone = true })
	opts: places (default all four), phone (true = low-end mode, false = normal), tests ({} = only the plain numbers, a list of
	numbers = those tests, "all"), tag (a word for the first line), hour (22). About 8 s a place + 4.5 s a test: split long lists.
Pictures: .stay("Start", { 16, 17 }) holds the camera there with those costs switched off; .stay("Start") = with everything;
.leave() puts it all back.
Driving: .drive({ phone = true }) flies the camera down the street at 100 mph for 18 s and lists every slow frame with what came
into the world in it; .hiccup({ phone = true }) does the same, stops at the first slow frame and says what the engine did in it.
Both: from (studs down the street, 0), sec, ms (what counts as slow, 40). New bodies are only made once: compare fresh Plays.
One thing at a time is off for about 2 s, measured against the frames before and after it.
A PC hides what a phone feels: on a phone draw calls and triangles count, not this PC's milliseconds.
TWO TRAPS (26 Dec 2026):
- Studio runs at graphics level 21; a cheap phone at 3 to 8. At 21 the ground of the whole map is drawn (2,440 draws, 1.1M triangles),
  at 1 to 12 not at all. Measure and look at settings().Rendering.QualityLevel = Level03 and Level08, and put Level21 back after.
- The tests here HIDE parts (LocalTransparencyModifier). That breaks the engine's batches and can ADD draw calls, so "hidden" can look
  dearer than "shown". To weigh a big group, take it out on the client (Parent = nil) and compare. ]]
local WhatIf = {}

local function run(SPOT, ONLY, TAG, STAY)
	local SPOTS = {
		Start = { Vector3.new(34731.7, 55.9, 26566.8), Vector3.new(0.121, 0.01, -0.993) },
		P1 = { Vector3.new(34623.1, 49.9, 27534.4), Vector3.new(0.133, -0.1, -0.991) }, -- Kabar Aye by Myanmar Plaza
		Sule = { Vector3.new(36091, 42, 43551), Vector3.new(0.03, -0.08, -1) },
		Flyover = { Vector3.new(29162.8, 82, 35490), Vector3.new(0.272, -0.06, 0.962) },
	}
	local note = ""
	local cam = workspace.CurrentCamera
	local RS = game:GetService("RunService")
	local Stats = game:GetService("Stats")
	local Lighting = game:GetService("Lighting")
	local at = SPOT and CFrame.lookAt(SPOTS[SPOT][1], SPOTS[SPOT][1] + SPOTS[SPOT][2])
	local hold = at and RS.PreRender:Connect(function() cam.CFrame = at cam.FieldOfView = 70 end)
	local NAMES = { "FrameTime", "RenderCPUFrameTime", "RenderGPUFrameTime", "SceneDrawcallCount", "SceneTriangleCount", "ShadowsDrawcallCount", "UI2DDrawcallCount" }
	local function read(sec)
		local a, n, t0 = table.create(#NAMES, 0), 0, os.clock()
		while os.clock() - t0 < sec do RS.PreRender:Wait() n += 1 for i, q in NAMES do a[i] += Stats[q] end end
		for i in a do a[i] /= n if i <= 3 then a[i] *= 1000 end end
		return a
	end
	local function parts(root, f)
		local l = {}
		if root then for i, q in root:GetDescendants() do if i % 30000 == 0 then task.wait() end if q:IsA("BasePart") and f(q) then table.insert(l, q) end end end
		return l
	end
	local function cast(l) for _, q in l do q.CastShadow = false end return function() for _, q in l do q.CastShadow = true end end end
	local function hide(l)
		local was = {}
		for i, q in l do was[i] = q.LocalTransparencyModifier q.LocalTransparencyModifier = 1 end
		return function() for i, q in l do q.LocalTransparencyModifier = was[i] end end
	end
	local function back(list) return function() for _, e in list do e.Enabled = true end end end
	local function casts(q) return q.CastShadow and q.Transparency < 1 end
	local function seen(q) return q.Transparency < 1 and q.LocalTransparencyModifier < 1 end
	local Y = workspace:FindFirstChild("Yangon1to1")
	local kit = workspace:FindFirstChild("YgnKitNear")
	local gui = game.Players.LocalPlayer.PlayerGui
	local tests = {
		{ "the clock runs", function() local h = workspace:GetAttribute("PreviewHour") workspace:SetAttribute("PreviewHour", nil) return function() workspace:SetAttribute("PreviewHour", h) end end },
		{ "no sun shadows", function() local g = Lighting.GlobalShadows Lighting.GlobalShadows = false return function() Lighting.GlobalShadows = g end end },
		{ "kit casts no shadow", function() return cast(parts(kit, casts)) end },
		{ "shells cast no shadow", function() return cast(parts(Y.Buildings, casts)) end },
		{ "landmarks cast no shadow", function() return cast(parts(Y.Landmarks, casts)) end },
		{ "lamps cast no shadow", function() local l = {} for _, d in workspace:GetDescendants() do if d:IsA("SpotLight") and d.Shadows then table.insert(l, d) end end note = #l .. " lamps" local c = RS.PreRender:Connect(function() for _, d in l do d.Shadows = false end end) return function() c:Disconnect() end end },
		{ "no GUIs in the world", function() local l = {} for _, d in workspace:GetDescendants() do if (d:IsA("SurfaceGui") or d:IsA("BillboardGui")) and d.Enabled then d.Enabled = false table.insert(l, d) end end note = #l .. " guis" return back(l) end },
		{ "no screen GUIs", function() local l = {} for _, d in gui:GetChildren() do if d:IsA("ScreenGui") and d.Enabled then d.Enabled = false table.insert(l, d) end end return back(l) end },
		{ "kit hidden", function() return hide(parts(kit, seen)) end },
		{ "shells hidden", function() return hide(parts(Y.Buildings, seen)) end },
		{ "roads hidden", function() return hide(parts(Y.Roads, seen)) end },
		{ "landmarks hidden", function() return hide(parts(Y.Landmarks, seen)) end },
		{ "trees hidden", function() return hide(parts(Y:FindFirstChild("Green"), seen)) end },
		{ "traffic hidden", function() return hide(parts(workspace:FindFirstChild("Traffic"), seen)) end },
		{ "people hidden", function() return hide(parts(workspace:FindFirstChild("YangonStreetLife"), seen)) end },
		{ "window frames past 450 hidden", function() local c = cam.CFrame.Position local l = parts(kit, function(q) return q.Name:sub(1, 3) == "KGR" and (q.Position - c).Magnitude > 450 end) note = #l .. " parts" return hide(l) end },
		{ "small far parts hidden (phone)", function()
			local c, px = cam.CFrame.Position, 0.75 * 2 * math.tan(math.rad(35)) / 375
			local l = parts(workspace, function(q) return q.Anchored and q.Material ~= Enum.Material.Neon and seen(q) and q.Size.Magnitude < (q.Position - c).Magnitude * px end)
			note = #l .. " parts"
			return hide(l)
		end },
		{ "clouds off", function() local c = workspace.Terrain:FindFirstChildOfClass("Clouds") local e = c and c.Enabled if c then c.Enabled = false end return function() if c then c.Enabled = e end end end },
		{ "post effects off", function() local l = {} for _, e in Lighting:GetChildren() do if e:IsA("PostEffect") and e.Enabled then e.Enabled = false table.insert(l, e) note ..= e.ClassName .. " " end end return back(l) end },
		{ "water off", function() local t = workspace.Terrain local a, b = t.WaterReflectance, t.WaterTransparency t.WaterReflectance, t.WaterTransparency = 0, 1 return function() t.WaterReflectance, t.WaterTransparency = a, b end end },
		{ "nothing but the ground", function() return hide(parts(workspace, seen)) end },
	}
	if STAY then
		local undo = {}
		for _, i in STAY do table.insert(undo, tests[i][2]()) end
		return function() for _, u in undo do u() end if hold then hold:Disconnect() end end
	end
	local out = {}
	local ok, err = pcall(function()
		-- loaded: the number of map parts stands still for 2 s
		local last, still, t0 = -1, 0, os.clock()
		while os.clock() - t0 < 20 and still < 2 do
			local n = #kit:GetDescendants() + #Y:GetDescendants()
			still = if math.abs(n - last) < 30 then still + 1 else 0
			last = n
			task.wait(1)
		end
		local a = read(2)
		table.insert(out, string.format("%s %s | lowend %s, clock %.1f, %d map parts | frame %.1f ms, processor %.1f, graphics %.1f | %d draws, %.2fM triangles, %d shadow draws, %d screen draws | %s",
			tostring(TAG), tostring(SPOT), tostring(game.Players.LocalPlayer:GetAttribute("LowEnd")), Lighting.ClockTime, last, a[1], a[2], a[3], a[4], a[5] / 1e6, a[6], a[7], tostring(cam.ViewportSize)))
		for i, t in tests do
			if ONLY and not table.find(ONLY, i) then continue end
			note = ""
			local undo = t[2]()
			task.wait(0.6)
			local good, b = pcall(read, 1.8)
			undo()
			task.wait(0.6)
			local c = read(1.4)
			if good then
				local m = {}
				for k in a do m[k] = (a[k] + c[k]) / 2 end
				table.insert(out, string.format("%-32s gives back: processor %5.2f  graphics %5.2f  draws %5d  triangles %6dk  shadow draws %5d  %s", t[1], m[2] - b[2], m[3] - b[3], m[4] - b[4], (m[5] - b[5]) / 1000, m[6] - b[6], note))
			end
			a = c
		end
	end)
	if hold then hold:Disconnect() end
	if not ok then table.insert(out, "ERROR " .. tostring(err)) end
	return table.concat(out, "\n")
end

local SPOT_AT = { Start = Vector3.new(34731, 56, 26566), P1 = Vector3.new(34623, 50, 27534), Sule = Vector3.new(36091, 42, 43551), Flyover = Vector3.new(29163, 82, 35490) }
local undo = nil

function WhatIf.server()
	local copy = script:Clone()
	copy.Name = "_WhatIf"
	copy.Parent = game.ReplicatedStorage
	local move = Instance.new("RemoteFunction")
	move.Name = "_WhatIfMove"
	move.Parent = game.ReplicatedStorage
	move.OnServerInvoke = function(_, at)
		for _, p in workspace:WaitForChild("StreamFocus", 20):GetChildren() do
			if p:IsA("BasePart") then p.CFrame = CFrame.new(at) end
		end
		return true
	end
	return "ready for the client call"
end

local function goTo(place, o)
	local me = game.Players.LocalPlayer
	if o.phone ~= nil then me:SetAttribute("TestLowEnd", o.phone) end
	workspace:SetAttribute("PreviewHour", o.hour or 22)
	game.ReplicatedStorage:WaitForChild("_WhatIfMove", 10):InvokeServer(SPOT_AT[place])
end

function WhatIf.go(o)
	WhatIf.leave()
	local out = {}
	for _, place in o.places or { "Start", "P1", "Sule", "Flyover" } do
		goTo(place, o)
		table.insert(out, run(place, if o.tests == "all" then nil else o.tests or {}, o.tag or "now"))
	end
	return table.concat(out, "\n")
end

function WhatIf.stay(place, off, o)
	WhatIf.leave()
	goTo(place, o or {})
	local free = run(place, nil, nil, {}) -- (only the camera, while the place loads)
	task.wait(if o and o.wait then o.wait else 6)
	free()
	undo = run(place, nil, nil, off or {})
	return "holding " .. place
end

-- the camera down the start street at 100 mph; each frame's length goes to `each`, which returns true to stop
local DIR = Vector3.new(0.121, 0, -0.993)
local function fly(o, each)
	local RS, cam = game:GetService("RunService"), workspace.CurrentCamera
	local from = SPOT_AT.Start + DIR * (o.from or 0)
	WhatIf.leave()
	goTo("Start", o)
	local move = game.ReplicatedStorage._WhatIfMove
	move:InvokeServer(from)
	local t0, flying = os.clock(), false
	local pos = from
	local c = RS.PreRender:Connect(function()
		if flying then pos = from + DIR * 128 * (os.clock() - t0) end
		cam.CFrame = CFrame.lookAt(pos, pos + DIR) cam.FieldOfView = 70
	end)
	task.wait(o.wait or 8) -- (the place loads)
	local who, going = {}, true
	local c2 = workspace.DescendantAdded:Connect(function(d)
		local x = d
		while x.Parent and x.Parent ~= workspace do x = x.Parent end
		who[x.Name] = (who[x.Name] or 0) + 1
	end)
	task.spawn(function() while going do move:InvokeServer(pos) task.wait(0.2) end end)
	t0, flying = os.clock(), true
	local last = t0
	while os.clock() - t0 < (o.sec or 18) do
		RS.Heartbeat:Wait()
		local now = os.clock()
		if each((now - last) * 1000, now - t0, who) then break end
		last = os.clock()
		table.clear(who)
	end
	going = false
	c:Disconnect() c2:Disconnect()
end
local function list(who)
	local l = {}
	for k, v in who do if v > 5 then table.insert(l, k .. " " .. v) end end
	return if #l > 0 then table.concat(l, ", ") else "nothing new"
end

function WhatIf.drive(o)
	local times, slow, sum = {}, {}, 0
	fly(o, function(ms, t, who)
		table.insert(times, ms)
		sum += ms
		if ms > (o.ms or 40) then table.insert(slow, string.format("%.1f s: %d ms (%s)", t, ms, list(who))) end
		return false
	end)
	table.sort(times)
	local n = #times
	return string.format("%s, %s, 100 mph: %d frames, average %.1f ms, half under %.1f, 1 in 20 over %.1f, 1 in 100 over %.1f, worst %d; slow frames %d\n%s",
		o.tag or "now", if o.phone then "phone" else "normal", n, sum / n, times[n // 2], times[math.floor(n * 0.95)], times[math.floor(n * 0.99)], times[n], #slow, table.concat(slow, "\n"))
end

function WhatIf.hiccup(o)
	local LibMP = require("@rbx/LibMP")
	LibMP.Control:SetFrameLimit(60)
	LibMP.Control:EnableProfiler(true)
	LibMP.Control:EnableCapture(true)
	local buf, head = nil, "no slow frame"
	fly(o, function(ms, t, who)
		if t > 2 and ms > (o.ms or 40) then
			head = string.format("%.1f s: %d ms (%s)", t, ms, list(who))
			buf = LibMP.Control:CaptureToBufferSync()
			return true
		end
		return false
	end)
	LibMP.Control:EnableCapture(false)
	if not buf then return head end
	local session = LibMP.Session.OpenFromBuffer(buf)
	local cpu = session:FetchGlobalDesc().TickToMsCpu
	local best, bf = 0, nil
	for f = session:GetFrameIdMin(), session:GetFrameIdMax() do
		local d = session:FetchFrameDesc(f)
		local ms = if d then (d.TickEndCpu - d.TickStartCpu) * cpu else 0
		if ms > best then best, bf = ms, f end
	end
	if not bf then return head .. ": no frames in the recording" end
	local iter = session:CreateLogIterator()
	iter:Configure({ SkipEvents = true, EmitThreadFrameEnd = true })
	local st = iter:GetState()
	iter:RewindTo(bf, bf)
	local sums, count, n = {}, {}, 0
	while iter:Step() do
		n += 1
		if n > 120000 then break end
		if not st:IsThreadFrameEnd() and st:IsExit() and not st:IsGpuThread() and not st:ThreadStackIsUnderflowed() and not st:ThreadStackWasOverflowed() then
			local el = iter:GetCurrentThreadStackElement(st:ThreadStackDepth())
			if el then
				local k = st:ThreadId() * 100000 + st:TimerId()
				sums[k] = (sums[k] or 0) + (st:Timestamp() - el:EnterTimestamp()) * cpu
				count[k] = (count[k] or 0) + 1
			end
		end
	end
	local l = {}
	for k, v in sums do
		local name = session:FetchTimerDesc(k % 100000).TimerName
		if v > 2 and name ~= "Sleep" and not name:find("^Thread %(") and not name:find("^TS::") then
			table.insert(l, { v, string.format("[%s] %s %.0f ms (%d)", session:FetchThreadDesc(k // 100000).ThreadName, name, v, count[k]) })
		end
	end
	table.sort(l, function(x, y) return x[1] > y[1] end)
	local out = {}
	for i = 1, math.min(30, #l) do out[i] = l[i][2] end
	iter:Dispose() session:Dispose()
	return string.format("%s; in the recording %.0f ms:\n%s", head, best, table.concat(out, ", "))
end

function WhatIf.leave()
	if undo then undo() undo = nil end
end

return WhatIf
