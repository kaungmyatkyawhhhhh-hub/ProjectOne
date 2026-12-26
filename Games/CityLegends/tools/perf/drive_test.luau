--[[ Drive test and pictures (26 Dec 2026), for roads, bridges and anything built beside them. In a running Play, Client, after the menu's
	DRIVE (PlayKit: K.start("en"), K.pick("DRIVE", "MainMenu"), key Return). Test store on (tools/perf/test_store.luau).
	1. run this file once: it makes _G.D
	2. _G.D.drive({ { 33880, 56.6, 22641, "s1" }, ... }, seconds)    starts the car at each spot and keeps it straight
	   A test car keeps its own heading (about south to north), so choose roads that run that way: D.heading() tells it.
	   Per spot: kick = jump in up-down speed (over 5 = a bump), stop = speed lost at once (over 20 = it hit something), upright
	   (under 0.95 = tilted), falls (under -15 = it fell). hit = what stood in front of it when it stopped.
	3. _G.D.look(Vector3 from, Vector3 to, hour)    then screen_capture, Client. Parks the car behind the camera, waits until it is loaded.
	4. _G.D.done()    gives camera and screens back ]]
local p = game.Players.LocalPlayer
local RS = game:GetService("RunService")
local D = {}
_G.D = D

local function car()
	local c = workspace.PlayerCars:FindFirstChild(p.Name) or workspace.PlayerCars:GetChildren()[1]
	assert(c, "no car yet: press DRIVE first")
	return c, c.PrimaryPart or c:FindFirstChildWhichIsA("BasePart", true)
end
local function set(gas, brake, steer)
	p:SetAttribute("TestDrive", true)
	p:SetAttribute("TestThrottle", gas) p:SetAttribute("TestBrake", brake) p:SetAttribute("TestSteer", steer)
end
local function hold(c, root, at, sec)
	local t = os.clock()
	while os.clock() - t < sec do
		c:PivotTo(at)
		root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
		RS.Heartbeat:Wait()
	end
end
local function flat(v) return Vector3.new(v.X, 0, v.Z) end

function D.heading()
	local v = car():GetPivot().LookVector
	return string.format("%.3f, %.3f", v.X, v.Z)
end

function D.drive(spots, sec)
	local c, root = car()
	local want = flat(c:GetPivot().LookVector).Unit
	local rp = RaycastParams.new()
	rp.RespectCanCollide = true
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { c, workspace.CurrentCamera }
	local out, faults = {}, 0
	for _, q in spots do
		local pos = Vector3.new(q[1], q[2] + 3, q[3])
		set(0, 0, 0)
		pcall(function() p:RequestStreamAroundAsync(pos) end)
		hold(c, root, CFrame.lookAt(pos, pos + want), 5)
		task.wait(0.8)
		local L, t = {}, os.clock()
		while os.clock() - t < (sec or 5) do
			RS.Heartbeat:Wait()
			local v = c:GetPivot().LookVector
			local off = math.atan2(want.X * v.Z - want.Z * v.X, want:Dot(flat(v)))
			set(1, 0, if root.AssemblyLinearVelocity.Magnitude > 2 then math.clamp(-off * 4, -1, 1) else 0)
			table.insert(L, { root.AssemblyLinearVelocity, c:GetPivot() })
		end
		set(0, 1, 0)
		local kick, stop, up, falls, stopAt = 0, 0, 1, 0, nil
		for i = 4, #L do
			local a, b = L[i - 3], L[i]
			kick = math.max(kick, math.abs(b[1].Y - a[1].Y))
			local lost = flat(a[1]).Magnitude - flat(b[1]).Magnitude
			if lost > stop then stop, stopAt = lost, b[2] end
			up, falls = math.min(up, b[2].UpVector.Y), math.min(falls, b[1].Y)
		end
		local hit = stop > 20 and workspace:Raycast(stopAt.Position - want * 4, want * 24, rp)
		local bad = kick > 5 or up < 0.95 or falls < -15 or (stop > 20 and not hit)
		if bad then faults += 1 end
		table.insert(out, string.format("%s %s: kick %.1f, stop %.1f, upright %.3f, falls %.1f, end %.0f studs/s, went %.0f%s", if bad then "LOOK" else "ok  ",
			tostring(q[4] or #out + 1), kick, stop, up, falls, flat(L[#L][1]).Magnitude, (L[#L][2].Position - pos).Magnitude,
			if hit then ", hit " .. string.sub(hit.Instance:GetFullName(), -50) else (if stop > 20 then ", stopped by nothing solid (a traffic car?)" else "")))
		task.wait(0.5)
	end
	set(0, 0, 0)
	return faults .. " to look at, of " .. #spots .. "\n" .. table.concat(out, "\n")
end

local held, shown = nil, {}
function D.look(from, to, hour)
	local c, root = car()
	for _, g in p.PlayerGui:GetChildren() do if g:IsA("LayerCollector") and g.Enabled then shown[g] = true g.Enabled = false end end
	if hour then workspace:SetAttribute("PreviewHour", hour) end
	local at = CFrame.lookAt(from, to)
	if held then held:Disconnect() end
	held = RS.PreRender:Connect(function() workspace.CurrentCamera.CFrame, workspace.CurrentCamera.FieldOfView = at, 70 end)
	pcall(function() p:RequestStreamAroundAsync(from) end)
	hold(c, root, CFrame.new(from - at.LookVector * 26), 8)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { c, workspace.CurrentCamera }
	local under = workspace:Raycast(from, Vector3.new(0, -60, 0), rp)
	return string.format("clock %.1f, %s", game.Lighting.ClockTime, if under then string.format("%.1f studs over %s", from.Y - under.Position.Y, under.Instance.Name) else "NOTHING under the camera: it is under the ground")
end
function D.done()
	if held then held:Disconnect() held = nil end
	for g in shown do if g.Parent then g.Enabled = true end end
	table.clear(shown)
	set(0, 0, 0)
	p:SetAttribute("TestDrive", nil)
	return "camera and screens are back"
end
return "ready: _G.D.drive, .look, .done. Heading " .. D.heading()
