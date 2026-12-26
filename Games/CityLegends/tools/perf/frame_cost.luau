--[[ (26 Dec 2026) What does one picture cost, and who pays? Run with execute_luau on the CLIENT, in a Play of the one-button
check with { hold = seconds } (its own save store). Set SPOT and PART below. PART "sum" = the whole picture, day and night;
"who" = the picture again without one group at a time (the difference is what the group costs); "small" = parts in view that are
smaller than 2 pixels on a phone, by group; "kit" = the building kit by kind of piece (first letters of its name). Numbers are triangles / draw calls without shadows. Roblox: about 800,000 and 600
is where most devices hold 60 frames per second.
The streaming point must already stand at the spot: workspace.StreamFocus part on the SERVER, then wait 30 s. ]]
local SPOT, PART = "P1", "sum"
local SPOTS = {
	P1 = { Vector3.new(34623.1, 40.9, 27512.6), Vector3.new(0.133, 0.011, -0.991) }, -- Kabar Aye by Myanmar Plaza
	Sule = { Vector3.new(36091.6, 33.3, 43529.4), Vector3.new(0.03, 0, -1) }, -- Sule Pagoda Road
	Flyover = { Vector3.new(29168.8, 73.6, 35511.2), Vector3.new(0.272, 0.039, 0.962) }, -- May Ni Gone
}
local Scene = game:GetService("SceneAnalysisService")
local cam = workspace.CurrentCamera
local p, d = SPOTS[SPOT][1], SPOTS[SPOT][2]
local at = CFrame.lookAt(p - d * 22 + Vector3.new(0, 9, 0), p + d * 40 + Vector3.new(0, 3, 0))
local hold = game:GetService("RunService").PreRender:Connect(function() cam.CFrame = at cam.FieldOfView = 70 end)
local out = { SPOT .. " " .. PART .. " lowend=" .. tostring(game.Players.LocalPlayer:GetAttribute("LowEnd")) .. " screen " .. tostring(cam.ViewportSize) }

local function cost(): (number, number, { [string]: { number } })
	local r = Scene:GetTriangleCompositionAsync()
	local t, dc, by = 0, 0, {}
	for _, c in r.Children do
		by[c.Name] = { c.Sizes.Triangles, c.Sizes.Drawcalls }
		if c.Name ~= "Shadows" then t += c.Sizes.Triangles dc += c.Sizes.Drawcalls end
	end
	return t, dc, by
end
local function mean(n: number): (number, number, any)
	local t, dc, by = 0, 0, nil
	for _ = 1, n do local a, b, c = cost() t += a dc += b by = c task.wait(0.15) end
	return t / n, dc / n, by
end
-- what the frame takes right now (ms), from the engine's own counters: whole frame, render on the processor, on the graphics chip
local Stats = game:GetService("Stats") :: any
local function times(sec: number): string
	local n, a = 0, {}
	local names = { "FrameTime", "HeartbeatTime", "PhysicsStepTime", "RenderCPUFrameTime", "RenderGPUFrameTime", "SceneDrawcallCount", "SceneTriangleCount", "ShadowsDrawcallCount", "ShadowsTriangleCount", "UI2DDrawcallCount", "UI3DDrawcallCount" }
	local t0 = os.clock()
	while os.clock() - t0 < sec do
		n += 1
		for _, q in names do
			local ok, v = pcall(function() return Stats[q] end)
			if ok and type(v) == "number" then a[q] = (a[q] or 0) + v end
		end
		task.wait()
	end
	local s = { string.format("fps %.0f", n / (os.clock() - t0)) }
	for _, q in names do
		if a[q] then
			local v = a[q] / n
			table.insert(s, q .. " " .. (if q:find("Time") then string.format("%.2f ms", if v < 1 then v * 1000 else v) else string.format("%.0f", v)))
		end
	end
	return table.concat(s, ", ")
end
local function k(n: number): string return string.format("%.0fk", n / 1000) end

-- the groups: name -> list of instances
local groups = {}
local function put(name: string, inst: Instance?) if inst then groups[name] = groups[name] or {} table.insert(groups[name], inst) end end
local Y = workspace:FindFirstChild("Yangon1to1")
if Y then
	for _, c in Y:GetChildren() do
		if c.Name == "Roads" then for _, r in c:GetChildren() do put("Roads." .. r.Name, r) end
		elseif c.Name == "Buildings" then for _, r in c:GetChildren() do put("Buildings." .. r.Name, r) end
		else put(c.Name, c) end
	end
end
for _, c in workspace:GetChildren() do
	if c ~= Y and c ~= cam and not c:IsA("Terrain") and (c:IsA("BasePart") or c:FindFirstChildWhichIsA("BasePart", true)) then put("ws." .. c.Name, c) end
end

local ok, err = pcall(function()
	task.wait(1)
	if PART == "sum" then
		for _, hour in { 12, 22 } do
			workspace:SetAttribute("PreviewHour", hour)
			task.wait(4)
			local t, dc, by = mean(6)
			local s = {}
			for n, v in by do table.insert(s, n .. " " .. k(v[1]) .. "/" .. v[2]) end
			table.sort(s)
			table.insert(out, hour .. ":00  " .. times(4))
			table.insert(out, hour .. ":00  " .. k(t) .. " triangles, " .. math.round(dc) .. " draws  |  " .. table.concat(s, "  "))
		end
	elseif PART == "kit" then
		local kinds = {}
		for i, q in workspace.YgnKitNear:GetDescendants() do
			if i % 20000 == 0 then task.wait() end
			if q:IsA("BasePart") then
				local n = (if q:IsA("MeshPart") then "" else "part ") .. (q.Name:match("^(%a+)_") or q.Name:match("^%a+") or "?")
				kinds[n] = kinds[n] or {}
				table.insert(kinds[n], q)
			end
		end
		local order = {}
		for n, l in kinds do table.insert(order, { n, l }) end
		table.sort(order, function(a, b) return #a[2] > #b[2] end)
		local rows = {}
		for i, e in order do
			if i > 22 then break end
			local t0, d0 = mean(2)
			for _, q in e[2] do q.LocalTransparencyModifier = 1 end
			task.wait(0.7)
			local t1, d1 = mean(2)
			for _, q in e[2] do q.LocalTransparencyModifier = 0 end
			task.wait(0.7)
			table.insert(rows, { e[1], t0 - t1, d0 - d1, #e[2] })
		end
		table.sort(rows, function(a, b) return a[3] > b[3] end)
		for _, r in rows do table.insert(out, string.format("%-22s %6d parts %7s tris %5d draws", r[1], r[4], k(r[2]), math.round(r[3]))) end
	elseif PART == "who" then
		local box = Instance.new("Folder")
		box.Parent = game:GetService("ReplicatedStorage")
		local rows = {}
		for name, list in groups do
			local t0, d0 = mean(3)
			local homes = {}
			for i, inst in list do homes[i] = inst.Parent inst.Parent = box end
			task.wait(0.5)
			local t1, d1 = mean(3)
			for i, inst in list do inst.Parent = homes[i] end
			task.wait(0.5)
			table.insert(rows, { name, t0 - t1, d0 - d1 })
		end
		table.sort(rows, function(a, b) return a[3] > b[3] end)
		for _, r in rows do table.insert(out, string.format("%-34s %7s tris %5d draws", r[1], k(r[2]), math.round(r[3]))) end
	else
		-- a phone 667 x 375 points high: FOV 70 up and down
		local px = 375 / (2 * math.tan(math.rad(35)))
		local rows = {}
		for name, list in groups do
			local all, seen, tiny, tiny1, kinds, tinyKinds = 0, 0, 0, 0, {}, {}
			for _, inst in list do
				for _, q in inst:GetDescendants() do
					if q:IsA("BasePart") then
						all += 1
						if q.Transparency < 1 and q.LocalTransparencyModifier < 1 then
							local v, on = cam:WorldToViewportPoint(q.Position)
							if on or (v.Z > 0 and v.Z < q.Size.Magnitude) then
								seen += 1
								local s = q.Size
								local mid = math.max(math.min(s.X, s.Y), math.min(math.max(s.X, s.Y), s.Z)) -- (the middle side: a pole counts by its width)
								local big = math.max(s.X, s.Y, s.Z)
								local z = math.max(v.Z, 1)
								local key = (if q:IsA("MeshPart") then q.MeshId .. q.TextureID else q.ClassName) .. q.Material.Name .. q.MaterialVariant .. (if q.Transparency > 0 then "t" else "")
								kinds[key] = true
								if big / z * px < 2 or mid / z * px < 0.5 then tiny += 1 tinyKinds[key] = true end
								if big / z * px < 1 then tiny1 += 1 end
							end
						end
					end
				end
			end
			local kc, tk = 0, 0
			for _ in kinds do kc += 1 end
			for _ in tinyKinds do tk += 1 end
			if seen > 0 then table.insert(rows, { name, all, seen, tiny, tiny1, kc, tk }) end
		end
		table.sort(rows, function(a, b) return a[3] > b[3] end)
		for _, r in rows do table.insert(out, string.format("%-34s parts %6d in view %6d under 2px %6d under 1px %6d kinds %4d (small ones %d)", table.unpack(r))) end
	end
end)
hold:Disconnect()
if not ok then table.insert(out, "ERROR " .. tostring(err)) end
return table.concat(out, "\n")
