-- the opening's tests: SKIP at every moment, fast presses, Escape, closing in the middle, a reset, an error, slow loading:
-- everything the scene borrows comes back, and no car is on the stage before the container
return function(R, T)
	local K, bad, n = T.K, 0, 0
	local function check(ok, what) n = n + 1 if not ok then bad = bad + 1 if bad < 5 then print("FAIL " .. what:sub(1, 400)) end if bad >= 40 then print(("%d checks, %d wrong (stopped)"):format(n, bad)) os.exit(1) end end end
	local esc = function() R.services.UserInputService.InputBegan:Fire({ KeyCode = Enum.KeyCode.Escape }, false) end
	local Low = require("LowEnd")
	Low.on = false
	local cam, L, D = workspace.CurrentCamera, R.services.Lighting, T.st.Driving
	local function stage() return workspace:FindFirstChild("CrateStage") end
	local function glass() return R.gui:FindFirstChild("CrateLight") end
	-- the picture that stands there (what was destroyed is gone from it)
	local function picture() local c = glass():FindFirstChild("Cover") if not c.Visible then c.BackgroundTransparency = 0 end return R.json(T.layer()) .. R.json(glass()) .. R.json(stage()) .. R.json(cam) end
	-- the world outside, in words
	local function cf(c) local o = {} for i = 1, 12 do o[i] = ("%.6g"):format(c[i]) end return table.concat(o, ",") end
	local function world()
		local o = { "camera " .. cf(cam.CFrame) .. " " .. cf(cam.Focus) .. " " .. cam.CameraType.Name .. " " .. cam.FieldOfView, "hold " .. tostring(D.cameraHold) .. " " .. tostring(D.menuHold), "steps " .. R.frameConns(), "workspace" }
		for _, c in ipairs(workspace:GetChildren()) do o[#o + 1] = c.Name end
		o[#o + 1] = "light"
		for _, k in ipairs({ "Brightness", "Ambient", "OutdoorAmbient", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ExposureCompensation" }) do local v = L[k] o[#o + 1] = k .. " " .. (type(v) == "table" and ("%.4f %.4f %.4f"):format(v.R, v.G, v.B) or tostring(v)) end
		local kids = {}
		for _, c in ipairs(L:GetChildren()) do kids[#kids + 1] = c.ClassName .. " " .. (c.ClassName == "Sky" and c.Name or c.ClassName == "Atmosphere" and (c.Density .. " " .. c.Haze .. " " .. c.Glare) or tostring(c.Enabled)) end
		table.sort(kids) o[#o + 1] = table.concat(kids, ", ")
		for _, g in ipairs(R.gui:GetChildren()) do if g.Name ~= "Shot" then o[#o + 1] = g.Name .. " " .. tostring(g.Enabled) end end
		return table.concat(o, " | ")
	end
	local before
	local function same(what) local now = world() check(now == before, what .. ": the world is not as it was\n   " .. before .. "\n   " .. now) end
	-- in every frame of every scene: the light rules, the outside dark, the camera ours, no car before the container
	local kitIn = true
	R.onFrame = function()
		local s = stage()
		if not s then return end
		local lights, shadows, model, box = 0, 0, nil, 0
		for _, d in ipairs(s:GetDescendants()) do
			local c = d.ClassName
			if c == "SpotLight" or c == "PointLight" or c == "SurfaceLight" then lights = lights + 1 if d.Shadows then shadows = shadows + 1 end end
			if c == "Model" then model = d elseif c == "MeshPart" then box = box + 1 end
		end
		if lights > 7 or shadows > 1 then check(false, "lights " .. lights .. ", with shadows " .. shadows) end
		if model and not kitIn and box > 0 then check(false, "a car on the stage before the container is loaded") end
		if cam.CFrame.Position.Y < 3790 or cam.CameraType.Name ~= "Scriptable" or cam.FieldOfView ~= 30 then check(false, "somebody else has the camera") end
		if L.Brightness ~= 0 or L.ExposureCompensation ~= 0 or L:FindFirstChildOfClass("Atmosphere").Density ~= 0 then check(false, "the light of the town in the stage") end
		if (L:FindFirstChildOfClass("Sky").Name == "CrateLamps") == Low.on then check(false, "the town's sky in the stage") end
		if R.gui:FindFirstChild("HUD").Enabled or not R.gui:FindFirstChild("Toasts").Enabled then check(false, "the HUD shows") end
	end
	local function close(win) win.close() R.run(0.4) end
	T.fresh() T.Open.preload() R.run(0.1)
	local w = T.start("Common") close(w)
	local base = R.frameConns()
	before = world()
	for _, rarity in ipairs(T.order) do
		for _, many in ipairs({ false, true }) do
			local at = T.Open.times(rarity, many)
			local tag = rarity .. (many and " x5" or "")
			local win = T.start(rarity, many)
			R.run(at.stop + 2)
			local want = picture()
			local seen, closed = T.state()
			check(seen == 1, tag .. ": shown() " .. seen .. " times")
			check(closed == nil, tag .. ": closed by itself")
			check(R.frameConns() == base + 1, tag .. ": not one step")
			check(T.button("SKIP") == nil, tag .. ": SKIP stays")
			T.button("OK").Activated:Fire()
			seen, closed = T.state()
			check(closed == "ok" and T.layer() == nil, tag .. ": OK does not close it")
			same(tag .. " after OK")
			check(win.frame.Visible, tag .. ": the shop's window stays hidden")
			close(win)
			check(R.gui:FindFirstChild("Shot") == nil, tag .. ": the window stays")
			local t = 0
			while t < at.stop do
				-- SKIP at t (pressed twice in the same frame)
				win = T.start(rarity, many)
				R.run(t)
				local b = T.button("SKIP")
				check(b ~= nil, tag .. ": no SKIP at " .. t)
				if b then
					local press = b.Activated press:Fire() press:Fire()
					check(T.layer() ~= nil, tag .. ": two presses at " .. t .. " closed the result")
					check(T.button("OK") ~= nil, tag .. ": SKIP at " .. t .. " did not work at once")
					seen, closed = T.state()
					check(seen == 1 and closed == nil, tag .. ": SKIP at " .. t .. ": shown " .. seen)
					R.run(2)
					check(picture() == want, tag .. ": SKIP at " .. t .. " ends in another picture")
					T.button("OK").Activated:Fire()
					same(tag .. ", SKIP at " .. t .. ", OK")
				end
				close(win)
				-- the window closed at t (the X's own way, a menu that goes away)
				win = T.start(rarity, many)
				R.run(t)
				win.close()
				same(tag .. " closed at " .. t)
				R.run(1.5)
				same(tag .. " closed at " .. t .. ", later")
				check(R.gui:FindFirstChild("Shot") == nil, tag .. ": closed at " .. t .. " leaves the gui")
				-- the player resets at t
				win = T.start(rarity, many)
				R.run(t)
				R.player.CharacterRemoving:Fire()
				same(tag .. " reset at " .. t)
				seen = T.state()
				check(t >= at.reveal or seen == 0, tag .. ": a reset before the car counts as seen")
				check(not win.alive, tag .. ": a reset leaves the window")
				R.run(1.5)
				t = t + 0.23
			end
		end
	end
	-- Escape: the first goes to the end, the second closes the result, the window stays
	local win = T.start("Epic", true)
	R.run(0.5) esc()
	check(T.button("OK") ~= nil, "Escape: not at the end")
	esc() R.run(0.2)
	local _, closed = T.state()
	check(closed == "ok" and win.alive, "Escape twice: " .. tostring(closed))
	same("Escape twice")
	close(win)
	-- the map button
	win = T.start("Rare") R.run(5) T.button("SHOW ON MAP").Activated:Fire()
	_, closed = T.state() check(closed == "map", "the map button: " .. tostring(closed)) close(win)
	-- standing still
	win = T.start("Mythic", false, true)
	check(T.button("OK") ~= nil and T.button("SKIP") == nil, "calm: not at the end at once")
	R.run(1) check(glass():FindFirstChild("Cover").Visible == false and stage():FindFirstChild("Car") ~= nil, "calm: the picture never comes") close(win) same("calm")
	Low.on = true
	win = T.start("Mythic", true, true) R.run(1)
	local shadows = 0
	for _, d in ipairs(stage():GetDescendants()) do if d.p.Shadows then shadows = shadows + 1 end end
	check(shadows == 0 and L.EnvironmentSpecularScale == 0 and T.button("OK") ~= nil, "low-end: shadows or the town's sky") close(win) same("low-end")
	Low.on = false
	-- an error: in the middle of the scene, in the last picture, while the set is made
	local real = T.st.Audio
	for _, name in ipairs({ "whoosh", "boom" }) do
		local was = rawget(real, name)
		rawset(real, name, function() error("test: " .. name) end)
		win = T.start("Legendary") R.run(4)
		check(T.button("OK") ~= nil and T.layer().BackgroundTransparency == 0, name .. " fails: no result on black")
		check(stage() == nil and cam.CameraType.Name == "Custom" and D.cameraHold == false, name .. " fails: the camera stays")
		T.button("OK").Activated:Fire() same("an error in " .. name) close(win)
		rawset(real, name, was)
	end
	local make = Instance.new
	Instance.new = function(c, p) if c == "PointLight" then error("test: no light") end return make(c, p) end
	win = T.start("Epic", true) R.run(0.1)
	check(T.button("OK") ~= nil and stage() == nil, "no stage: no result") T.button("OK").Activated:Fire() same("an error in the set") close(win)
	Instance.new = make
	-- a car that never loads: the dark waits a second, the scene goes on, the car comes after a few seconds
	T0.car = 60
	local at = T.Open.times("Legendary", false)
	win = T.start("Legendary") R.run(at.stop + 0.9) check(T.button("SKIP") ~= nil, "slow car: the dark did not wait")
	check(glass():FindFirstChild("Cover").Visible or stage():FindFirstChild("Car") ~= nil, "slow car: an empty stage shows")
	R.run(0.4) check(T.button("OK") ~= nil, "slow car: the scene never ends")
	R.run(3) check(stage():FindFirstChild("Car") ~= nil and not glass():FindFirstChild("Cover").Visible, "slow car: it never comes") close(win) same("slow car")
	win = T.start("Legendary") R.run(0.3) T.button("SKIP").Activated:Fire() R.run(0.1)
	check(glass():FindFirstChild("Cover").Visible and glass():FindFirstChild("Cover").BackgroundTransparency == 0, "slow car, SKIP: not black before the car") close(win)
	T0.car = 0
	-- the container is late: black and still, then the scene; too late: black, then the last picture without it
	for _, late in ipairs({ 1.2, 60 }) do
		T.fresh() T0.kit = late kitIn = false
		win = T.start("Legendary") R.run(1)
		check(stage() ~= nil and stage():FindFirstChild("Car") == nil, "container " .. late .. " s: a car is there first")
		check(T.button("SKIP") ~= nil, "container " .. late .. " s: no SKIP")
		local lit = 0
		for _, d in ipairs(stage():GetDescendants()) do if d.ClassName:find("Light$") and d.Enabled then lit = lit + 1 end end
		check(lit == 0, "container " .. late .. " s: light before it is there")
		kitIn = late < 5
		R.run(0.4)
		if late < 5 then
			check(T.button("SKIP") ~= nil and stage():FindFirstChild("Walls") ~= nil, "late container: the scene did not start")
			R.run(T.Open.times("Legendary").stop + 0.5) check(T.button("OK") ~= nil, "late container: no end")
		else
			R.run(1.5)
			check(T.button("OK") ~= nil and stage():FindFirstChild("Walls") == nil and stage():FindFirstChild("Car") ~= nil, "no container in time: not the last picture")
			check(not glass():FindFirstChild("Cover").Visible, "no container in time: still black")
		end
		close(win) same("container " .. late .. " s")
		-- SKIP while it loads
		T.fresh() kitIn = false win = T.start("Mythic", true) R.run(0.5) T.button("SKIP").Activated:Fire() check(T.button("OK") ~= nil, "SKIP while the container loads") R.run(0.3) kitIn = true close(win) same("SKIP while the container loads")
	end
	T.fresh() T0.kit = 0 T0.kitFails = true win = T.start("Rare") R.run(3) check(T.button("OK") ~= nil and stage():FindFirstChild("Walls") == nil, "a container that fails to load") close(win) same("a container that fails")
	T0.kitFails = false T.Open.preload() R.run(0.1)
	-- a car that can't be made
	T.st.CarBuilder.build = function() error("no model") end
	win = T.start("Legendary") R.run(at.stop + 0.3) check(T.button("OK") ~= nil and not glass():FindFirstChild("Cover").Visible, "no car: the scene never ends") close(win)
	-- no container in the place yet
	R.repl:FindFirstChild("CrateKit"):Destroy()
	win = T.start("Legendary") check(T.button("OK") ~= nil, "no container: no still picture") R.run(1) close(win)
	same("at the end")
	print(("%d checks, %d wrong"):format(n, bad))
end
