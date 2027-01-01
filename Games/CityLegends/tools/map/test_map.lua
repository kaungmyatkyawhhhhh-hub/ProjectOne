-- test_map.lua (1 Jan 2027): run by test_map.py inside map_scene.lua (the real map page and round map on the fake Roblox).
-- Signs: how many, none on another, none under a button, big enough. Route: set, drawn, shorter behind you, found again, arrival.
return function(S)
	local R, gui, push, Mini = S.R, S.gui, S.push, S.Mini
	local bad, n = 0, 0
	local function check(ok, what) n = n + 1 if not ok then bad = bad + 1 print("WRONG " .. what) end end
	local GAP, ART = S.PHONE and 46 or 60, S.PHONE and 36 or 50
	local function signs()
		local list, marks = {}, {}
		for _, d in ipairs(gui():GetDescendants()) do
			if d.Name == "Touch" and d.Visible then list[#list + 1] = d end
			if d.Name == "Sign" and d.Visible and d.Parent.Name == "Symbols" then marks[#marks + 1] = d end
		end
		return list, marks
	end
	local function look(what, most)
		local list, marks = signs()
		local pane = S.has("Pane")
		local w, h = pane.Size.X.Offset, pane.Size.Y.Offset
		local hits = 0
		for i, a in ipairs(list) do
			local x, y = a.Position.X.Offset, a.Position.Y.Offset
			if x < ART / 2 or y < ART / 2 or x > w - ART / 2 or y > h - ART / 2 then hits = hits + 1 end
			for j = 1, i - 1 do
				local b = list[j].Position
				if math.abs(b.X.Offset - x) < GAP - 0.01 and math.abs(b.Y.Offset - y) < GAP - 0.01 then hits = hits + 1 end
			end
			for _, name in ipairs({ "Zoom1", "Zoom2", "Zoom3", "Filter", "Card" }) do
				local b = pane:FindFirstChild(name)
				if b and b.Visible then
					local bx, by = b.Position.X.Scale * w + b.Position.X.Offset - b.AnchorPoint.X * b.Size.X.Offset, b.Position.Y.Scale * h + b.Position.Y.Offset - b.AnchorPoint.Y * b.Size.Y.Offset
					if x + ART / 2 > bx and y + ART / 2 > by and x - ART / 2 < bx + b.Size.X.Offset and y - ART / 2 < by + b.Size.Y.Offset then hits = hits + 1 end
				end
			end
			if a.Size.X.Offset < 44 then hits = hits + 1 end
		end
		local names = {}
		for _, d in ipairs(gui():GetDescendants()) do if d.Name == "Name" and d.Visible and d.Parent.Name == "Symbols" then names[#names + 1] = d end end
		print(string.format("  %-34s %2d signs, %d names, scale %.3f, %d on each other", what, #list, #names, S.has("Zoom").Scale, hits))
		check(hits == 0, what .. ": signs on each other")
		check(#list == #marks, what .. ": a touch for each sign")
		if most then check(#list <= most, what .. ": " .. #list .. " signs, at most " .. most) check(#names == 0, what .. ": no names zoomed out") end
	end
	R.run(1.5)
	local D = require("Driving")
	S.openMap() R.run(1)
	check(S.Main.mapOpen() and not S.Main.isOpen() and not D.menuHold and not require("UI").modalOpen, "the car keeps driving behind the map")
	check(R.gui:FindFirstChild("Minimap").Enabled ~= false and require("UI").screen().Enabled ~= false, "the driving screen stays")
	Mini.onOpen = function() S.Main.map() end -- (as Main.client)
	Mini.onOpen() R.run(0.2) check(not S.Main.mapOpen() and not rawget(D, "mapHas"), "one touch shuts it") Mini.onOpen() R.run(1) check(S.Main.mapOpen() and D.mapHas, "one touch opens it")
	do -- the window leaves the road, the arrows and the pedals free
		local f = S.has("Window") local k = S.has("Fit").Scale
		local x1, y1 = f.Position.X.Offset + f.Size.X.Offset * k, f.Position.Y.Offset + f.Size.Y.Offset * k
		check(x1 < R.width * 0.45, "the middle of the road is free: " .. x1 .. " of " .. R.width)
		if S.PHONE then check(y1 <= R.height - 92 * k, "the arrows are free: " .. y1 .. " of " .. R.height) end
	end
	-- zoomed out every robbery is there, or joined to one that is; zoomed in from there you are still in the middle
	do
		local MS = require("MapSigns") local lay, now = MS.lay, nil
		MS.lay = function(l, o) now = { l, lay(l, o) } return now[2] end
		for z = 1, 4 do
			R.run(0.6)
			local there = {}
			for _, a in ipairs(now[2]) do there[a.s.id] = true for _, u in ipairs(a.under) do there[u.id] = true end end
			for _, q in ipairs(now[1]) do if q.rob and q.main then check(there[q.id], "zoomed out: " .. q.id .. " is on the map, zoom " .. z) end end
			push("Zoom2")
		end
		for _ = 1, 9 do push("Zoom1") end
		local you, pane = S.has("You"), S.has("Pane")
		check(you.Visible and math.abs(you.Position.X.Offset - pane.Size.X.Offset / 2) < 12 and math.abs(you.Position.Y.Offset - pane.Size.Y.Offset / 2) < 12, "zoomed in from far out: you are in the middle")
		MS.lay = lay
	end
	-- hideout and gun store: two signs at every zoom, each with its own touch
	local function kinds()
		local t = {}
		for _, a in ipairs(S.layNow) do t[a.s.kind or a.s.id] = a end
		return t
	end
	local lay = require("MapSigns").lay
	require("MapSigns").lay = function(l, o) local r = lay(l, o) S.layNow = r return r end
	S.car.Position = Vector3.new(38690, 40, 29760) S.shutMap() S.openMap() R.run(0.5)
	for z = 1, 12 do
		local t = kinds()
		check(t.base and t.guns, "hideout and gun store both stand there, zoom " .. z .. " " .. tostring(t.base ~= nil) .. tostring(t.guns ~= nil))
		push("Zoom1")
	end
	look("in, the yard")
	for _ = 1, 20 do push("Zoom2") end
	require("MapSigns").lay = lay
	S.car.Position = Vector3.new(34600, 40, 27450) push("Zoom3")
	look("out", 12)
	for _, g in ipairs({ "fuel", "atm", "mall", "cars", "sight" }) do push("Show_" .. g) look("out, " .. g) push("Show_" .. g) end
	look("out again", 12)
	local places = { { "you", 34600, 27450 }, { "Sule", 35900, 44100 }, { "Insein Road", 28000, 30000 } }
	for _, p in ipairs(places) do
		S.car.Position = Vector3.new(p[2], 40, p[3])
		push("Zoom3")
		for _ = 1, 5 do push("Zoom1") end look("middle, " .. p[1])
		for _ = 1, 4 do push("Zoom1") end look("in, " .. p[1])
		for _ = 1, 20 do push("Zoom2") end
	end
	S.car.Position = Vector3.new(34600, 40, 27450)
	-- every sign opens: touched until its card stands there
	local function byId(x, z)
		local k, o = S.has("Zoom").Scale, S.has("MapDrawing").Position
		x, z = x * k + o.X.Offset, z * k + o.Y.Offset
		local best, bd
		for _, b in ipairs((signs())) do
			local d = math.abs(b.Position.X.Offset - x) + math.abs(b.Position.Y.Offset - z)
			if not bd or d < bd then best, bd = b, d end
		end
		return best
	end
	byId(35247, 18346).Activated:Fire() R.run(0.5)
	byId(35247, 18346).Activated:Fire() R.run(0.5)
	check(S.has("Card").Visible, "a touch opens the card")
	check(tostring(S.has("State").Text):find("7"), "a closed robbery says when: " .. tostring(S.has("State").Text))
	-- the way
	push("Route") R.run(1)
	local RL = require("RouteLine")
	local left = RL.left()
	check(left and left > 9000, "a way to the museum: " .. tostring(left))
	local line = 0
	for _, d in ipairs(S.has("Way"):GetChildren()) do if d.Visible then line = line + 1 end end
	check(line >= 4, "the line on the big map: " .. line)
	-- drive along it: the line gets shorter, no new search; then a wrong turn: a new one; then there
	local r = RL.route()
	local searches = RL.searches
	local X, Z, L = {}, {}, r.n
	for i = 1, r.n do X[i], Z[i] = r.x[i], r.z[i] end
	local was, worse, t = left, 0, 0
	local function drive(upTo)
		for i = 1, upTo do
			local ax, az, bx, bz = X[i], Z[i], X[i + 1], Z[i + 1]
			local d = math.sqrt((bx - ax) ^ 2 + (bz - az) ^ 2)
			for s = 0, d, 25 do
				S.car.Position = Vector3.new(ax + (bx - ax) * s / d, 40, az + (bz - az) * s / d)
				S.car.CFrame.LookVector = Vector3.new((bx - ax) / d, 0, (bz - az) / d)
				R.run(0.1)
				local now = RL.left()
				if not now or now > was + 30 then worse = worse + 1 end
				was = now or was
			end
		end
	end
	drive(math.floor(L / 2))
	check(worse == 0, "driving along it the distance only gets less: " .. worse)
	check(RL.searches == searches, "no new search on the way: " .. RL.searches - searches)
	S.car.Position = S.car.Position + Vector3.new(700, 0, 500)
	R.run(5)
	check(RL.searches == searches + 1, "off the way: one new search: " .. RL.searches - searches)
	r = RL.route()
	check(r and math.abs(r.x[1] - S.car.Position.X) + math.abs(r.z[1] - S.car.Position.Z) < 1000, "it starts where he is now")
	S.car.Position = Mini.getWaypoint() + Vector3.new(10, 0, 0)
	R.run(1)
	check(Mini.getWaypoint() == nil and RL.left() == nil, "there: waypoint and line gone")
	-- a race shows its gates, no way
	S.setGoal(nil)
	-- the round map
	S.shutMap() R.run(1)
	S.openMap() R.run(0.5) D.loadHold = true R.run(0.3) check(not S.Main.mapOpen(), "a loading screen takes the map away") D.loadHold = false
	S.openMap() R.run(0.5) S.Main.open(false) R.run(0.3) check(not S.Main.mapOpen() and D.menuHold, "the menu takes its place and holds the car") S.openMap() R.run(1) check(S.Main.mapOpen() and not D.menuHold and not S.Main.isOpen(), "from the menu to the map: the car is free") S.shutMap() R.run(0.5)
	for _, d in ipairs(R.gui:FindFirstChild("Minimap"):GetDescendants()) do if d.Name == "Way" and d.Visible then check(false, "a line left on the round map") break end end
	-- the jobs: pictures, a name, the pay; a touch opens one; TAKE JOB asks the server
	local Main = S.Main
	Main.open(false) Main.show("JOBS") R.run(1)
	local shelf = S.has("Shelf")
	local cards = 0
	for _, c in ipairs(shelf:GetChildren()) do
		if c:FindFirstChild("Title") then
			cards = cards + 1
			local words = 0
			for _, d in ipairs(c:GetDescendants()) do if d:IsA("TextLabel") and d.Visible and d.Text ~= "" then words = words + 1 end end
			check(words == 2, c.Name .. ": a name and the pay, nothing else: " .. words)
			check(c:FindFirstChild("Photo", true) or c:FindFirstChild("Drawing", true), c.Name .. ": a picture")
		end
	end
	check(cards == #require("Config").Jobs.List, "a card for every job: " .. cards)
	shelf:FindFirstChild("cafe").Activated:Fire() R.run(0.6)
	S.has("Take").Activated:Fire() R.run(0.6)
	check(S_JOB == "cafe" and Main.isOpen() and S.has("One"), "TAKE JOB asks for it; refused: the page stays")
	S.has("Back").Activated:Fire() R.run(0.6)
	check(S.has("Shelf").Visible and not S.has("One"), "back to the shelf")
	Main.close() R.run(1)
	for id in pairs({ police = 1, taxi = 1, delivery = 1, cafe = 1, epc = 1, fire = 1, janitor = 1, dealer = 1, valet = 1 }) do check(require("JobPlace").at(id), id .. " has a place") end
	-- the menu that opens and shows nothing: made impossible
	local MP, Pages = require("RouteLine"), require("MenuPages")
	local function hud() local h = R.gui:FindFirstChild("CityLegendsUI") return h and h.Enabled ~= false end
	local keep = MP.big
	MP.big = function() error("test: broken") end
	S.openMap() R.run(2)
	check(not Main.mapOpen() and not Main.isOpen() and hud(), "a broken map doesn't stay as an empty window")
	R.run(1)
	MP.big = keep
	local front = Pages.front
	Pages.front = function() error("test: broken") end
	Main.open(false) R.run(2)
	check(not Main.isOpen() and hud(), "a broken front page: the menu closes, the HUD is back")
	Pages.front = front
	local times = 0
	Pages.front = function(...) times = times + 1 if times == 1 then error("test: broken once") end return front(...) end
	Main.open(false) R.run(2)
	check(Main.isOpen() and times == 2, "broken once: built again")
	Main.close() R.run(1)
	Pages.front = function(...) local f, a = front(...) f.Visible = false return f, a end
	Main.open(false) R.run(3)
	check(not Main.isOpen() and hud(), "there but never in sight: closed after a moment")
	Pages.front = front
	Main.open(false) Main.open(false) Main.show("MAP") R.run(3)
	check(Main.mapOpen() and S.has("Pane") ~= nil, "the menu opened twice, then the map: it stands")
	S.shutMap() R.run(1)
	do -- (1 Jan 2027) the cash truck drives: its picture on both maps and the pin on it go along; robbed or gone: the pin goes
		local MS, TP = require("MapSigns"), require("TruckPath")
		S.car.Position = Vector3.new(34600, 40, 27450)
		local tx, was = 34860, TP.now
		TP.now = function() if tx then return Vector3.new(tx, 30, 27450), Vector3.new(1, 0, 0), 52, 900 end end
		local function sign() for _, q in ipairs(MS.list()) do if q.id == "rob:truck" then return q end end end
		local q = sign()
		check(q and q.at.X == 34860 and q.live and q.live().X == 34860, "the truck's sign is where it drives, not where the server last saw it")
		S.openMap() R.run(1)
		for _ = 1, 4 do push("Zoom1") end
		local function onMap() for _, d in ipairs(gui():GetDescendants()) do if d.Name == "Sign" and d.Visible and d.Parent.Name == "Symbols" then local pic = d:FindFirstChild("Drawing") local ok = pic and pic.ImageRectOffset local want = Instance.new("ImageLabel") require("MapIcons").set(want, q.icon) if ok and want.ImageRectOffset.X == ok.X and want.ImageRectOffset.Y == ok.Y then return d.Position.X.Offset end end end end
		local x0 = onMap() check(x0 ~= nil, "the truck is on the map")
		tx = 34890 R.run(0.3) local x1 = onMap() check(x0 and x1 and x1 > x0 + 1, "it drives on the open map: " .. tostring(x0) .. " to " .. tostring(x1))
		S.shutMap() R.run(0.5)
		Mini.setWaypoint(q.to or q.at, false, q.live)
		tx = 35400 R.run(0.1)
		local p = Mini.getWaypoint() check(p and p.X == 35400, "a pin on the truck drives with it")
		local goal = Mini.goal() check(goal and goal.X == 35400, "...the line too")
		tx = 34610 R.run(0.5) check(Mini.getWaypoint() ~= nil, "right behind it: the pin stays, it is no place to arrive at")
		workspace:SetAttribute("TruckOpen", 5) R.run(0.3) check(Mini.getWaypoint() == nil, "the truck is robbed: no pin") workspace:SetAttribute("TruckOpen", nil)
		Mini.setWaypoint(q.to or q.at, false, q.live) tx = nil R.run(0.3) check(Mini.getWaypoint() == nil, "the truck is gone: no pin")
		Mini.setWaypoint(Vector3.new(35000, 30, 27000)) R.run(0.3) check(Mini.getWaypoint() and Mini.getWaypoint().X == 35000, "a pin on a place stays where it is")
		Mini.setWaypoint(nil) TP.now = was
	end
	print(bad == 0 and "ALL GOOD " .. n or "FAILED " .. bad .. " of " .. n)
	os.exit(bad == 0 and 0 or 1)
end
