-- the opening's tests: SKIP at every moment, fast presses, Escape, closing in the middle, a reset, an error, slow loading:
-- everything the scene borrows comes back, no car is on the stage before the container, and no word before the car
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
	-- (of the camera only where it is: the windows' glass hangs on it and sways)
	local function cf(c) local o = {} for i = 1, 12 do o[i] = ("%.6g"):format(c[i]) end return table.concat(o, ",") end
	local function picture() return R.json(T.layer()) .. R.json(glass()) .. R.json(stage()) .. cf(cam.CFrame) .. cam.FieldOfView end
	-- the frame steps, without the ones of the warm-up (two crumbs of the floor and the steel behind the window, one step)
	local function crumbs() local n = 0 for _, c in ipairs(cam:GetChildren()) do if c.Name == "Warm" then n = n + 1 end end return n end
	local function steps() return R.frameConns() - crumbs() / 2 end
	-- the world outside, in words
	local function world()
		local o = { "camera " .. cf(cam.CFrame) .. " " .. cf(cam.Focus) .. " " .. cam.CameraType.Name .. " " .. cam.FieldOfView, "hold " .. tostring(D.cameraHold) .. " " .. tostring(D.menuHold), "steps " .. steps(), "workspace" }
		for _, c in ipairs(workspace:GetChildren()) do o[#o + 1] = c.Name end
		o[#o + 1] = "light"
		for _, k in ipairs({ "Brightness", "Ambient", "OutdoorAmbient", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ExposureCompensation" }) do local v = L[k] o[#o + 1] = k .. " " .. (type(v) == "table" and ("%.4f %.4f %.4f"):format(v.R, v.G, v.B) or tostring(v)) end
		local kids = {}
		for _, c in ipairs(L:GetChildren()) do kids[#kids + 1] = c.ClassName .. " " .. (c.ClassName == "Sky" and c.Name or c.ClassName == "Atmosphere" and (c.Density .. " " .. c.Haze .. " " .. c.Glare) or tostring(c.Enabled)) end
		table.sort(kids) o[#o + 1] = table.concat(kids, ", ")
		for _, g in ipairs(R.gui:GetChildren()) do if g.Name ~= "Shot" and g.Name ~= "Coins" then o[#o + 1] = g.Name .. " " .. tostring(g.Enabled) end end
		return table.concat(o, " | ")
	end
	-- before: no window. opened: the shop's window stands on its glass (that turns the HUD off by itself)
	local before, opened, window
	R.onOpen = function(win) opened, window = world(), win end
	local function same(what)
		local now, was = world(), R.gui:FindFirstChild("Glass") and opened or before
		if now == was then check(true) return end
		local a, b, d = {}, {}, {}
		for s in was:gmatch("[^|]+") do a[#a + 1] = s end
		for s in now:gmatch("[^|]+") do b[#b + 1] = s end
		for i = 1, math.max(#a, #b) do if a[i] ~= b[i] then d[#d + 1] = tostring(a[i]) .. "->" .. tostring(b[i]) end end
		check(false, what .. ": the world is not as it was: " .. table.concat(d, " | "))
	end
	-- what stands there: "car" (loaded, in its place, nothing black over it), "ghost" (its dark shape) or nil
	local function shown()
		local s, g = stage(), glass()
		if not s or not g or g:FindFirstChild("Cover").Visible then return nil end
		local m, ghost = s:FindFirstChild("Car"), g:FindFirstChild("Ghost")
		if m and T0.carIn[m] and m.p.CFrame.Position.Y > 3790 then return "car" end
		if ghost and ghost.Visible then return "ghost" end
		return nil
	end
	local function wordsUp()
		local l = T.layer()
		if not l then return false end
		return T.button("OK") ~= nil or l:FindFirstChild("Rarity", true).Visible or l:FindFirstChild("Name", true).Visible or l:FindFirstChild("Line", true).Visible
	end
	-- run until f() is true: how long it took (nil: not in `most` seconds)
	local function till(f, most) local t = 0 while t < most do if f() then return t end R.run(R.step) t = t + R.step end return nil end
	-- in every frame of every scene: the light rules, the outside dark, the camera ours, no car before the container
	local kitIn = true
	R.onFrame = function()
		local s = stage()
		if not s then return end
		if wordsUp() and not shown() then local g = glass() check(false, ("words, and no car: %s, car wait %s, cover %s %s, model %s, carIn %s, ghost %s"):format(WHAT or "?", tostring(T0.car), tostring(g:FindFirstChild("Cover").Visible), tostring(g:FindFirstChild("Cover").BackgroundTransparency), tostring(s:FindFirstChild("Car") and s:FindFirstChild("Car").p.CFrame.Position.Y), tostring(s:FindFirstChild("Car") and T0.carIn[s:FindFirstChild("Car")]), tostring(g:FindFirstChild("Ghost") and g:FindFirstChild("Ghost").Visible))) end
		local lights, shadows, model, box = 0, 0, nil, 0
		for _, d in ipairs(s:GetDescendants()) do
			local c = d.ClassName
			if c == "SpotLight" or c == "PointLight" or c == "SurfaceLight" then lights = lights + 1 if d.Shadows then shadows = shadows + 1 end end
			if c == "Model" then model = d elseif c == "MeshPart" then box = box + 1 end
		end
		if lights > 7 or shadows > 1 then check(false, "lights " .. lights .. ", with shadows " .. shadows) end
		local door = s:FindFirstChild("DoorL")
		if model and door and door.CFrame.LookVector.Z < 0.99 and model.p.CFrame.Position.Y > 3700 and not T0.carIn[model] then check(false, "the doors open on half a car") end
		if model and not kitIn and box > 0 then check(false, "a car on the stage before the container is loaded") end
		if cam.CFrame.Position.Y < 3790 or cam.CameraType.Name ~= "Scriptable" or cam.FieldOfView ~= 30 then check(false, "somebody else has the camera") end
		if L.Brightness ~= 0 or L.ExposureCompensation ~= 0 or L:FindFirstChildOfClass("Atmosphere").Density ~= 0 then check(false, "the light of the town in the stage") end
		if (L:FindFirstChildOfClass("Sky").Name == "CrateLamps") == Low.on then check(false, "the town's sky in the stage") end
		if glass() and not glass().Enabled then check(false, "the scene's own light is off") end
		if R.gui:FindFirstChild("HUD").Enabled or not R.gui:FindFirstChild("Toasts").Enabled then check(false, "the HUD shows") end
	end
	local function close(win) win.close() R.run(0.4) check(R.gui:FindFirstChild("Glass") == nil, "the glass stays") end
	T.fresh() T.Open.preload() R.run(0.1)
	local w = T.start("Common") close(w)
	local base = steps()
	before = world()
	-- (in parts, side by side: PART "Epic 10" = SKIP, X and a reset at every moment of that one, "rest" = everything after it)
	local part = os.getenv("PART") or ""
	for _, rarity in ipairs(T.order) do
		for _, many in ipairs({ 1, 3, 10 }) do
			if part ~= "" and part ~= rarity .. " " .. many then goto next end
			local at = T.Open.times(rarity, many)
			local tag = rarity .. " x" .. many
			local win = T.start(rarity, many)
			R.run(at.stop + 2)
			local want = picture()
			local seen, closed = T.state()
			check(seen == 1, tag .. ": shown() " .. seen .. " times")
			check(closed == nil, tag .. ": closed by itself")
			check(steps() == base + 2, tag .. ": not one step") -- (the glass has one, the scene one)
			check(win.pack.back.Visible == false, tag .. ": the shop's window shows")
			check(T.button("SKIP") == nil, tag .. ": SKIP stays")
			T.button("OK").Activated:Fire()
			seen, closed = T.state()
			check(closed == "ok" and T.layer() == nil, tag .. ": OK does not close it")
			same(tag .. " after OK")
			R.run(0.05) check(win.frame.Visible and win.pack.back.Visible, tag .. ": the shop's window stays hidden")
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
					check(shown() ~= nil, tag .. ": SKIP at " .. t .. " shows empty ground")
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
			::next::
		end
	end
	if part ~= "" and part ~= "rest" then print(("%d checks, %d wrong"):format(n, bad)) return end
	-- the glints (Epic up) and the paper (Legendary up): seen in the scene, one glint after the other (under three a second), one full flash, all
	-- gone before the buttons, none with Reduced Motion or on a weak phone, and never over the words
	local fx = { Epic = { 3, 0 }, Legendary = { 3, 1 }, Mythic = { 3, 1 }, Hypercar = { 3, 1 } }
	for _, rarity in ipairs(T.order) do
		for _, how in ipairs({ "all", "calm", "low" }) do
			Low.on = how == "low"
			local at, tag = T.Open.times(rarity, 1), rarity .. " " .. how
			local win = T.start(rarity, 1, how ~= "all")
			local lit, was, most, flashes, bright, last = {}, {}, 0, 0, false, false
			for _ = 1, math.floor((at.stop - 0.04) / R.step) do
				R.run(R.step)
				local g, on = glass(), 0
				last = false
				for i, o in ipairs(g:GetChildren()) do
					if o.Name == "Glint" then
						if o.Visible and not was[o] then lit[#lit + 1] = R.now end
						was[o] = o.Visible
						last = last or o.Visible
					elseif o.Name == "Paper" and o.Visible then on = on + 1 last = true
						check(o.ZIndex < 6, tag .. ": paper over the dark foot")
					elseif o.Name == "Flash" then
						local b = o.Visible and o.BackgroundTransparency < 0.9
						if b and not bright then flashes = flashes + 1 end
						bright = b
					end
				end
				most = math.max(most, on)
			end
			local want = how == "all" and fx[rarity] or { 0, 0 }
			check(#lit == want[1], tag .. ": " .. #lit .. " glints")
			for i = 2, #lit do check(lit[i] - lit[i - 1] > 0.3, tag .. ": two glints at once") end
			check((most > 0) == (want[2] == 1) and most <= 38, tag .. ": " .. most .. " papers")
			check(not last, tag .. ": a glint or paper is still there when the buttons come")
			check(flashes == (how == "all" and 1 or 0), tag .. ": " .. flashes .. " flashes")
			R.run(8)
			check(glass():FindFirstChild("Glint") == nil and glass():FindFirstChild("Paper") == nil, tag .. ": light or paper stays")
			close(win)
		end
	end
	Low.on = false
	-- Escape: the first goes to the end, the second closes the result, the window stays
	local win = T.start("Epic", 3)
	R.run(0.5) esc()
	check(T.button("OK") ~= nil, "Escape: not at the end")
	esc() R.run(0.2) esc()
	check(T.layer() ~= nil and win.alive, "Escape pressed fast: the result is gone")
	R.run(0.5) esc() R.run(0.2)
	local _, closed = T.state()
	check(closed == "ok" and win.alive, "Escape twice: " .. tostring(closed))
	same("Escape twice")
	close(win)
	-- the buttons of the end are deaf for 0.6 s: a tap, a key and the gamepad all come as Activated, Escape comes alone
	for _, calm in ipairs({ false, true }) do
		for _, way in ipairs({ "OK", "SHOW ON MAP", "Escape" }) do
			local function press() if way == "Escape" then esc() else T.button(way).Activated:Fire() end end
			local tag = way .. (calm and " (calm)" or "")
			win = T.start("Rare", 3, calm) R.run(0.7) T.button("SKIP").Activated:Fire()
			for _ = 1, 5 do press() R.run(0.1) end
			local _, c = T.state()
			check(c == nil and T.layer() ~= nil, tag .. ": a fast press closes the result")
			R.run(0.15) press() _, c = T.state()
			check(c == (way == "SHOW ON MAP" and "map" or "ok") and T.layer() == nil, tag .. ": does nothing after 0.65 s: " .. tostring(c))
			same(tag) close(win)
		end
	end
	-- the best car: the rarest, then the one worth most, then a new one; its row is the marked one
	local rows = {}
	for _, id in ipairs(T.ids) do if (T.Cars.get(id).Rarity or "Common") == "Epic" then rows[#rows + 1] = id end end
	table.sort(rows, function(a, b) return T.Cars.get(a).Price < T.Cars.get(b).Price end)
	local cheap, dear = rows[1], rows[#rows]
	local rare
	for _, id in ipairs(T.ids) do if T.Cars.get(id).Rarity == "Rare" then rare = id end end
	check(T.Cars.get(cheap).Price < T.Cars.get(dear).Price, "no two epic cars")
	local function row(id, r, new) return { id = id, r = r, new = new, waits = new, back = new and 0 or 1000 } end
	local card, marked = K.card, nil
	K.card = function(p, x, y, w, h, v, on, look) if on then marked = p.Name end return card(p, x, y, w, h, v, on, look) end
	for _, q in ipairs({ { 4, { row(cheap, "Epic", false), row(rare, "Rare", true), row(rare, "Rare", false), row(dear, "Epic", false), row(rare, "Rare", true) } },
		{ 2, { row(cheap, "Epic", true), row(dear, "Epic", false), row(rare, "Rare", true) } },
		{ 3, { row(dear, "Epic", false), row(rare, "Rare", true), row(dear, "Epic", true) } } }) do
		marked = nil
		win = T.start("Epic", q[2]) R.run(5)
		check(marked == "Card" .. q[1], "the best car is row " .. q[1] .. ", marked: " .. tostring(marked))
		check(T.layer():FindFirstChild("Name", true):FindFirstChildOfClass("TextLabel").Text == T.Cars.get(q[2][q[1]].id).Name, "the best car's name")
		close(win)
	end
	K.card = card
	-- every word and button stays 16 px inside the safe screen (a chosen button's white ring too: 5 px)
	local function inside(what)
		local page = T.layer():FindFirstChildOfClass("CanvasGroup") or T.layer():FindFirstChildOfClass("Frame")
		local k = 1
		for _, c in ipairs(page:GetChildren()) do if c.ClassName == "UIScale" then k = c.Scale end end
		local px, py, pw, ph = 0, 0, page.Size.X.Offset, page.Size.Y.Offset
		for _, o in ipairs(page:GetChildren()) do
			if o.ClassName ~= "UIScale" and o.Visible ~= false and o.Size and o.Size.X.Offset > 0 then
				local w, h, a = o.Size.X.Offset, o.Size.Y.Offset, o.AnchorPoint or Vector2.new(0, 0)
				local x, y = o.Position.X.Offset - a.X * w, o.Position.Y.Offset - a.Y * h
				local m = math.min(x, y, pw - x - w, ph - y - h) * k
				check(m >= 16, what .. ": " .. o.Name .. " is " .. ("%.1f"):format(m) .. " px from the edge")
			end
		end
	end
	for _, many in ipairs({ 1, 3, 10 }) do win = T.start("Epic", many) R.run(0.3) inside("SKIP") R.run(6) inside("the end") close(win) end
	-- the short version (low-end mode, Reduced Motion): the closed container, the car, then the words
	for _, low in ipairs({ false, true }) do
		Low.on = low
		local tag = low and "low-end" or "calm"
		for _, wait in ipairs({ 0, 1.5, 5 }) do
			T0.car = wait
			win = T.start("Mythic", low and 3 or 1, true)
			check(T.button("SKIP") ~= nil and T.button("OK") == nil, tag .. ": the end at once")
			local boxAt = till(function() return stage():FindFirstChild("Walls") ~= nil and not glass():FindFirstChild("Cover").Visible end, 3)
			local upAt = till(wordsUp, 9)
			check(boxAt ~= nil and upAt ~= nil and boxAt + upAt > wait and boxAt + upAt < wait + 1.6, tag .. ", car " .. wait .. " s: words after " .. tostring(boxAt) .. " + " .. tostring(upAt))
			check(shown() == "car" and stage():FindFirstChild("Walls") ~= nil, tag .. ", car " .. wait .. " s: words over " .. tostring(shown()))
			if low then
				local shadows = 0
				for _, d in ipairs(stage():GetDescendants()) do if d.p.Shadows then shadows = shadows + 1 end end
				check(shadows == 0 and L.EnvironmentSpecularScale == 0, "low-end: shadows or the town's sky")
			end
			close(win) same(tag)
		end
	end
	Low.on = false T0.car = 0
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
	win = T.start("Epic", 3) R.run(0.1)
	check(T.button("OK") ~= nil and stage() == nil, "no stage: no result") R.run(0.7) T.button("OK").Activated:Fire() same("an error in the set") close(win)
	Instance.new = make
	-- a car that takes 5 s: the container knocks on, nothing is black, then the whole scene, then the words
	local at = T.Open.times("Legendary", 1)
	for _, rarity in ipairs(T.order) do
		T0.car = 5
		local a = T.Open.times(rarity, 1)
		win = T.start(rarity) R.run(a.dark + 0.3)
		local dark = till(function() return glass():FindFirstChild("Cover").Visible or wordsUp() end, 4.2 - a.dark)
		check(dark == nil and T.button("SKIP") ~= nil and stage():FindFirstChild("Walls") ~= nil, rarity .. ", car 5 s: black or words while it loads")
		local _, _, _, log = T.state()
		local knocks = 0
		for _, l in ipairs(log) do if l:find("ThudSoft") then knocks = knocks + 1 end end
		check(knocks >= 4, rarity .. ", car 5 s: it knocks " .. knocks .. " times")
		local up = till(wordsUp, 6)
		check(up ~= nil and shown() == "car", rarity .. ", car 5 s: words over " .. tostring(shown()))
		R.run(4) check(T.button("OK") ~= nil and glass():FindFirstChild("Ghost") == nil, rarity .. ", car 5 s: no end") close(win) same(rarity .. ", car 5 s")
	end
	-- a car that never comes, or whose download fails: after 6 s its dark shape, never empty ground
	for _, how in ipairs({ "never", "fails" }) do
		for _, calm in ipairs({ false, true }) do
			local tag = "the car " .. how .. (calm and " (low-end)" or "")
			Low.on = calm T0.car, T0.carFails = how == "never" and 60 or 0.5, how == "fails"
			win = T.start("Legendary", 1, calm)
			local up = till(wordsUp, 12)
			check(up ~= nil and up > 5.9 and up < 9, tag .. ": words after " .. tostring(up))
			check(shown() == "ghost" and stage():FindFirstChild("Walls") ~= nil, tag .. ": words over " .. tostring(shown()))
			R.run(4) check(T.button("OK") ~= nil and shown() == "ghost", tag .. ": no end")
			if how == "fails" then
				-- the line comes back: the car takes the place of its shape
				T0.carFails = false R.run(3) check(shown() == "car" and glass():FindFirstChild("Ghost") == nil, tag .. ": it does not ask again")
			end
			close(win) same(tag)
			-- SKIP in the waiting
			T0.carFails = how == "fails"
			for _, t in ipairs({ 0, 0.4, 3 }) do
				win = T.start("Legendary", 3, calm) R.run(t) T.button("SKIP").Activated:Fire()
				check(T.button("OK") ~= nil and shown() == "ghost", tag .. ", SKIP at " .. t .. ": " .. tostring(shown())) R.run(0.5) close(win) same(tag .. ", SKIP")
			end
		end
	end
	Low.on = false T0.car, T0.carFails = 0, false
	-- it comes after its shape: 7.5 s
	T0.car = 7.5 win = T.start("Epic", 3) R.run(7.3) check(shown() == "ghost" and wordsUp(), "car 7.5 s: no shape at 7.3 s: " .. tostring(shown())) R.run(1) check(shown() == "car" and glass():FindFirstChild("Ghost") == nil and glass():FindFirstChild("GhostLight") == nil, "car 7.5 s: the shape stays") close(win) same("car 7.5 s") T0.car = 0
	local function plainFloor() local g = stage():FindFirstChild("Ground") return g.MaterialVariant ~= "CrateWetConcrete" and g.Color.R < 0.1 end
	-- the floor's pictures load with the container's; until they are there the ground is plain and dark, and it never changes in the light
	T0.asked = {} T0.wet, T0.kit = 1.6, 1.6
	T.fresh().preload() R.run(0.05)
	check(table.concat(T0.asked, " "):find("MaterialVariant") ~= nil and table.concat(T0.asked, " "):find("MeshPart") ~= nil, "not loaded together: " .. table.concat(T0.asked, " "))
	T0.wet = 0 R.run(2) win = T.start("Common") R.run(0.1) check(stage():FindFirstChild("Ground").MaterialVariant == "CrateWetConcrete", "the floor is loaded and not wet") close(win)
	T0.wet, T0.kit = 1, 0
	T.fresh() kitIn = true win = T.start("Legendary") R.run(at.dark - 0.1)
	check(plainFloor(), "the floor before its pictures: " .. stage():FindFirstChild("Ground").Material.Name)
	R.run(3) check(stage():FindFirstChild("Ground").MaterialVariant == "CrateWetConcrete", "the floor never gets its pictures") close(win)
	T0.wet = 8 T.fresh() win = T.start("Common") R.run(6) check(plainFloor(), "a floor too early") R.run(3) check(stage():FindFirstChild("Ground").MaterialVariant == "CrateWetConcrete", "a late floor stays plain") close(win) T0.wet = 0
	-- every piece is turned back (Roblox's import turns each mesh half round)
	T.fresh().preload() R.run(0.1) win = T.start("Rare") R.run(0.2)
	for _, p in ipairs(stage():GetChildren()) do if p.ClassName == "MeshPart" then check(p.CFrame.LookVector.Z > 0.99, p.Name .. " stands as the import turned it") end end close(win)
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
			R.run(3)
			check(T.button("OK") ~= nil and stage():FindFirstChild("Walls") == nil and stage():FindFirstChild("Car") ~= nil, "no container in time: not the last picture")
			check(not glass():FindFirstChild("Cover").Visible, "no container in time: still black")
		end
		close(win) same("container " .. late .. " s")
		-- SKIP while it loads
		T.fresh() kitIn = false win = T.start("Mythic", 3) R.run(0.5) T.button("SKIP").Activated:Fire() check(T.button("OK") ~= nil, "SKIP while the container loads") R.run(0.3) kitIn = true close(win) same("SKIP while the container loads")
	end
	T.fresh() T0.kit = 0 T0.kitFails = true win = T.start("Rare") R.run(5) check(T.button("OK") ~= nil and stage():FindFirstChild("Walls") == nil and shown() == "car", "a container that fails to load") close(win) same("a container that fails")
	T0.kitFails = false T.Open.preload() R.run(0.1)
	-- a car that can't be made
	T.st.CarBuilder.build = function() error("no model") end
	win = T.start("Legendary") R.run(at.stop + 0.3) check(T.button("OK") ~= nil and shown() == "ghost", "no car: the scene never ends") close(win)
	-- no container in the place yet
	R.repl:FindFirstChild("CrateKit"):Destroy()
	win = T.start("Legendary") R.run(3) check(T.button("OK") ~= nil and shown() == "ghost", "no container: no still picture") close(win)
	same("at the end")
	R.run(13) check(crumbs() == 0, "the warm-up's crumbs stay") same("after the warm-up")
	print(("%d checks, %d wrong"):format(n, bad))
end
