-- test_toprow.lua (1 Jan 2027): run by test_toprow.py inside tools/map/map_scene.lua. Every plate and line is the real one, built by its own module.
return function(S)
	local R, me = S.R, S.R.player
	local bad, n, said = 0, 0, {}
	local function check(ok, what) n = n + 1 if not ok then bad = bad + 1 if not said[what] then said[what] = true print("WRONG " .. what) end end end
	local x = R.expose
	x.Police = "Police._t = function() buildHud() local r for _, c in ipairs(bustBar.Parent:GetChildren()) do if c:FindFirstChild('Star1') or c.Name == 'Stars' then r = c end end return r, chaseLabel, bustBar, banner end"
	x.JailClient = "JailClient._t = buildCard"
	x.ChallengesClient = "ChallengesClient._t = function() buildHud() return driftFrame, popup, popAt end"
	x.TrolleyClient = "TrolleyClient._t = build"
	local Pack, UI, Top = require("PackKit"), require("UI"), require("TopRow")
	local V, k = workspace.CurrentCamera.ViewportSize, Pack.scaleNow()
	-- the sums alone
	local a = { { top = 10, high = 20, fixed = true }, { top = 0, high = 15 }, { top = 0, high = 5 }, { top = 90, high = 20 } }
	Top.stack(a, 2, 100)
	check(a[1].y == 10 and a[2].y == 32 and a[3].y == 0 and a[4].y == nil, "the sums: under the plate, over it when it fits, waits past the limit")
	-- the real ones
	local any = setmetatable({}, { __index = function(t) return function() return t end end })
	for _, name in ipairs({ "MaterialService", "ContextActionService", "CollectionService", "ProximityPromptService", "TextChatService", "StarterGui", "SoundService" }) do R.services[name] = R.services[name] or any end
	local none = setmetatable({}, { __index = function(_, k) if k:sub(1, 2) == "on" then return nil end return function() end end }) -- (they don't stand at the top)
	for _, name in ipairs({ "OnFoot", "HandGames", "PrisonBits", "SoundPlay", "Weather" }) do R.stubs[name] = none end
	R.stubs.Police = nil
	local _, chase, catch, banner = require("Police")._t()
	local row = banner.Parent:FindFirstChild("Stars", true) or catch.Parent:GetChildren()[1]
	local lockup = require("JailClient")._t()
	local drift, popup, popAt = require("ChallengesClient")._t()
	local C = require("Config") C.Robberies.Hum, C.Robberies.RedPack = true, true
	R.remote("BankEvent") R.remote("HumPush") R.remote("RedPackPush") R.remote("TrolleyPush") R.remote("TrolleyCall")
	require("HumClient").init()
	require("BankClient").init()
	require("TrolleyClient")._t()
	local function find(name) return assert(R.gui:FindFirstChild(name, true), "no " .. name) end
	local loot, hum, trolley, blocks = find("BankHUD"):FindFirstChild("Loot", true), find("HumTitle"), find("TrolleyTitle"), find("TrolleyBlocks")
	require("RobCards").pay("ATM", { { "CASH", 1000 }, { "STREAK", 200 }, { "VIP", 300 } }, 1500, { words = "NEXT", go = function() end })
	local pay = find("PayCard")
	local clock = Pack.scaled({ Name = "Head", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.03), Size = UDim2.fromOffset(S.PHONE and 460 or 1000, S.PHONE and 70 or 132), Parent = UI.screen() }) -- (client/SedonaClient begin)
	Top.add("Clock", clock)
	local band = Pack.band(UI.screen(), "LEVEL 7!", "+$5,000", "grey", S.PHONE and 0.42 or 0.34, 1e6)
	Top.add("Band", band)
	local toastAt = find("Toasts"):FindFirstChild("Toast", true) local toast = toastAt:FindFirstChildOfClass("TextLabel")
	local title = hum:FindFirstChild("Title")
	title.Text, toast.Text, chase.Text = "WALK, DON'T RUN. THE FLOOR LISTENS", "The bank was robbed a moment ago: come back later", "0:42"
	toast.TextTransparency = 0
	trolley.Visible = false
	local function box(f, high) return f.AbsolutePosition.Y - UI.screen().AbsolutePosition.Y, high or f.AbsoluteSize.Y end
	local movers = { { "Clock", clock, clock }, { "Title", hum, title }, { "Blocks", blocks, blocks }, { "Banner", banner, banner }, { "Band", band, band }, { "Result", popAt, popup }, { "Drift", drift, drift }, { "Toast", toastAt, toast } }
	local plates = { stars = row, clock = chase, catch = catch, loot = loot, lockup = lockup, pay = pay }
	local states = { {}, { "stars", "clock", "catch" }, { "loot" }, { "stars", "clock", "catch", "loot" }, { "stars", "loot" }, { "lockup" }, { "pay" } }
	local body = Instance.new("Model")
	local home, waits = {}, {}
	popAt.Visible = true
	local function look(state, mask, foot)
		me.p.Character = foot and body or false
		for _, f in pairs(plates) do f.Visible = false end
		for _, p in ipairs(state) do plates[p].Visible = true end
		for i, m in ipairs(movers) do m[3].Visible = mask & (1 << (i - 1)) ~= 0 end
		Top.step()
		local list = {}
		for _, p in ipairs(state) do local y, h = box(plates[p]) list[#list + 1] = { p, y, h, true } end
		local shown = 0
		for i, m in ipairs(movers) do if m[3].Visible then
			local y, h = box(m[2], m[1] == "Toast" and toast.TextBounds.Y or nil)
			if y < -500 then waits[m[1]] = (waits[m[1]] or 0) + 1 check(Top.waits(m[1]), m[1] .. " waits and says so") else
				shown = shown + 1
				list[#list + 1] = { m[1], y, h }
				check(y + h <= V.Y * Top.LIMIT + 1, m[1] .. " is down on the road")
				check(y >= 0, m[1] .. " is above the screen")
			end
		end end
		for i, p in ipairs(list) do for j = 1, i - 1 do local q = list[j]
			if not (p[4] and q[4]) then check(p[2] >= q[2] + q[3] - 1 or q[2] >= p[2] + p[3] - 1, string.format("%s (%d+%d) on %s (%d+%d)", p[1], p[2], p[3], q[1], q[2], q[3])) end
		end end
		return shown, list
	end
	local looks = 0
	for _, foot in ipairs({ false, true }) do for _, st in ipairs(states) do for mask = 0, 2 ^ #movers - 1 do look(st, math.floor(mask), foot) looks = looks + 1 end end end
	-- alone: at its own place; alone with any plates: never lost
	for i, m in ipairs(movers) do
		local _, l = look({}, 1 << (i - 1), true) home[i] = l[1][2]
		for s, st in ipairs(states) do for _, foot in ipairs({ false, true }) do
			local need = not ((m[1] == "Title" or m[1] == "Blocks" or m[1] == "Clock") and not foot) -- (those are only on foot)
			if need and st[1] ~= "pay" then check(look(st, 1 << (i - 1), foot) == 1, m[1] .. " finds no room, plates " .. s .. (foot and " on foot" or " driving")) end
		end end
		look({}, 1 << (i - 1), true) check(math.abs(box(m[2]) - home[i]) < 1, m[1] .. " comes back to its place")
	end
	check(math.abs(home[4] - (S.PHONE and 100 or 190) * k) < 2 and math.abs(home[2] - V.Y * 0.23) < 2 and math.abs(home[8] - (S.PHONE and 108 or 196) * k) < 2, "their own places: " .. table.concat(home, " "))
	-- the owner's picture: LOOT over WALK, DON'T RUN
	local _, l = look({ "stars", "clock", "catch", "loot" }, 2, true)
	local ty, ly, lh = l[5][2], box(loot)
	check(ty >= ly + lh, "the floor's words stand under the LOOT plate")
	check(Top.covers(V.X / 2, ty + 2, 4, 4) and not Top.covers(V.X / 2, V.Y * 0.9, 4, 4), "covers: knows what is there")
	for s2, st in ipairs(states) do if st[1] ~= "pay" then local m = look(st, 2, true) check(m == 1, "what to do now is never held back, plates " .. s2) m = look(st, 2 + 8 + 128, true) check(m >= 2, "...nor with news and a toast") check(not Top.waits("Title"), "the words wait") end end
	local s = {} for k2, v in pairs(waits) do s[#s + 1] = k2 .. " " .. v end table.sort(s)
	print("  " .. looks .. " combinations; waited: " .. table.concat(s, ", "))

	---------------- the pictures over open robberies
	for _, f in pairs(plates) do f.Visible = false end for _, m in ipairs(movers) do m[3].Visible = false end
	Top.step()
	pay:Destroy() -- (its own clock shows it again)
	local RS, MS = require("RobSigns"), require("MapSigns")
	check(RS.strength(0.5, 0.3, 300, false) == 1 and RS.strength(0.5, 0.3, 100, false) == 0 and RS.strength(0.1, 0.3, 300, false) == 0 and RS.strength(0.5, 0.7, 300, false) == 0 and RS.strength(0.5, 0.3, 120, true) == 1, "strong in the middle, gone at the door, at the edges and down on the road")
	local list = { { id = "rob:bank", icon = "bank", name = "CB Bank", kind = "bank", rob = "open", at = Vector3.new(0, 0, 300) }, { id = "rob:atm1", icon = "atm", name = "ATM", kind = "atm", rob = "open", at = Vector3.new(0, 0, 250) }, { id = "rob:sedona", icon = "hotel", name = "Sedona Hotel", kind = "drop", rob = "closed", at = Vector3.new(0, 0, 260) }, { id = "rob:gems", icon = "gem", name = "Gems Museum", kind = "museum", rob = "busy", at = Vector3.new(0, 0, 500) } }
	MS.list = function() return table.clone(list) end -- (the maps sort theirs)
	local cam = workspace.CurrentCamera
	local cf = { Position = Vector3.new(0, 0, 0) } cam.p.CFrame = setmetatable(cf, { __index = function() return Vector3.new(0, 0, 1) end })
	local px = { bank = { 0.5, 0.05 }, gems = { 0.4, 0.3 } }
	cam.p.WorldToViewportPoint = function(_, v) local q = v.Z < 600 and px.bank or px.gems if px.at then q = px.at(v) end return Vector3.new(q[1] * V.X, q[2] * V.Y, q[3] or 100), true end
	for _, k2 in ipairs({ "Guide", "WorkJob", "Lockup", "Loot", "InTrolley", "Officer" }) do me:SetAttribute(k2, nil) end
	px.at = function(v) return px.now and px.now(v) or { 0.5, 0.05 } end
	UI.modalOpen = false
	RS.init() R.run(2)
	local function signs() local t = {} for _, d in ipairs(UI.screen():GetChildren()) do if d.Name == "RobSign" and d.Visible then t[#t + 1] = d end end return t end
	local function nameOf(d) return d:FindFirstChild("Place").Text end
	local t = signs()
	check(#t == 1 and nameOf(t[1]) == "CB Bank", "two at one place: only the nearer one, no ATM, nothing closed: " .. #t)
	if t[1] then
		local y = t[1].AbsolutePosition.Y - UI.screen().AbsolutePosition.Y
		check(y >= 0 and y + t[1].AbsoluteSize.Y * 1.5 < V.Y * 0.35, "a roof above the view: it stays on the screen, y " .. y)
		check(t[1].AbsoluteSize.X < V.X * 0.06, "small")
		local words = 0 for _, d in ipairs(t[1]:GetDescendants()) do if d.ClassName == "TextLabel" and d.Visible and d.Text ~= "" then words = words + 1 end end
		check(words == 1, "the name once, no other word: " .. words)
	end
	px.now = function(v) return { v.X < 0 and 0.38 or 0.6, 0.3 } end
	list[4].at = Vector3.new(-30, 0, 500) require("HeatData") R.run(1)
	local function gone(what) R.run(1.5) check(#signs() == 0, what .. ": " .. #signs()) end
	me:SetAttribute("Loot", 500) gone("with a bag: gone") me:SetAttribute("Loot", nil)
	me:SetAttribute("WorkJob", "taxi") gone("on a job: gone") me:SetAttribute("WorkJob", nil)
	R.run(1.5) check(#signs() >= 1, "back again")
	px.now = function() return { 0.5, 0.3, -5 } end R.run(0.1) check(#signs() == 0, "behind you: gone at once")
	px.now = function() return { 0.5, 0.3 } end R.run(1.5) check(#signs() == 1, "in front again")
	for i = 1, 3 do list[i].at = Vector3.new(0, 0, 90) end list[4].at = Vector3.new(0, 0, 95) gone("at the door: gone")
	list[1].at = Vector3.new(0, 0, 300) R.run(1.5) check(#signs() == 1, "driving away from it: there again, " .. #signs() .. (signs()[1] and nameOf(signs()[1]) or ""))
	banner.Visible = true gone("under the big words: gone") banner.Visible = false
	me:SetAttribute("Officer", true) gone("the police don't see open ones") me:SetAttribute("Officer", nil)
	-- the truck: over it, where it is now
	local tx = 100
	list = { { id = "rob:truck", icon = "truck", name = "Cash truck", kind = "truck", rob = "open", at = Vector3.new(0, 0, 300), live = function() return tx and Vector3.new(tx, 0, 300) or nil end } }
	px.now = function(v) return { 0.3 + v.X / 1000, 0.3 } end
	R.run(1.5) t = signs() local x0 = t[1] and t[1].AbsolutePosition.X
	tx = 200 R.run(0.1) t = signs() check(t[1] and math.abs(t[1].AbsolutePosition.X - x0 - V.X * 0.1) < 2, "it drives with the truck, every frame")
	tx = nil R.run(0.1) check(#signs() == 0, "the truck is gone: so is its picture")
	print(bad == 0 and "ALL GOOD " .. n or "FAILED " .. bad .. " of " .. n)
	os.exit(bad == 0 and 0 or 1)
end
