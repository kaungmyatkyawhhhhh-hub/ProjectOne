-- test_dots.lua: see test_dots.py. The real server, client, round map and kit in one state; the packets go through a pretend wire.
-- arg: 1 = folder of converted files (shared, client, server), 2 = roblox.lua
local DIR = arg[1]
local R = dofile(arg[2])
local bad, checks = 0, 0
local function check(ok, what) checks = checks + 1 if not ok then bad = bad + 1 print("FAIL  " .. what) end return ok end
warn = function(...) check(false, "a warning: " .. table.concat({ ... }, " ")) end
local V = Vector3.new
buffer = {
	create = function(n) local t = { n = n } for i = 0, n - 1 do t[i] = 0 end return t end,
	len = function(b) return b.n end,
	readu8 = function(b, i) assert(i >= 0 and i < b.n, "read outside") return b[i] end,
	writeu8 = function(b, i, v) assert(i >= 0 and i < b.n and v >= 0 and v < 256 and v == math.floor(v), "byte " .. tostring(v)) b[i] = math.floor(v) end,
	readu16 = function(b, i) return buffer.readu8(b, i) + buffer.readu8(b, i + 1) * 256 end,
	writeu16 = function(b, i, v) assert(v >= 0 and v < 65536 and v == math.floor(v), "short " .. tostring(v)) v = math.floor(v) buffer.writeu8(b, i, v % 256) buffer.writeu8(b, i + 1, v // 256) end,
}
local me = R.player
me.p.IsFriendsWithAsync = function(_, id) return id == 77 end
local made = 0
local realNew = Instance.new
Instance.new = function(...) made = made + 1 local o = realNew(...) o.p.IsLoaded = true return o end

local walls = function() return false end -- (is there something that way? (from, direction))
local list, S, mods, serverMods
local function load_(dir, name, req)
	local f = assert(io.open(DIR .. "/" .. dir .. "/" .. name .. ".lua"), "no " .. name)
	local text = f:read("a")
	f:close()
	local keep = require
	require = req
	local m = assert(load(text, "@" .. dir .. "/" .. name))()
	require = keep
	return m
end
local silent = setmetatable({}, { __index = function() return function() return nil end end })

local guid = 0
local function player(name, id)
	guid = guid + 1
	local p = name == me.Name and me or realNew("Player")
	p.p.Name, p.p.DisplayName, p.p.UserId, p.p.Character = name, name, id or guid + 100, false
	return p
end
local function body(at, look, speed)
	local root = { Position = at, CFrame = { LookVector = look or V(0, 0, -1) }, AssemblyLinearVelocity = V(speed or 0, 0, 0), Parent = true }
	return root
end
local function onFoot(p, at) S.cars[p] = nil local r = body(at) p.p.Character = { FindFirstChild = function(_, n) return n == "HumanoidRootPart" and r or nil end, r = r } return r end
local function inCar(p, at, speed) p.p.Character = false local r = body(at, nil, speed) S.cars[p] = { PrimaryPart = r } return r end

-- one server with `me` on it. o = { on = the switch }
local Players
local function server(o)
	o = o or {}
	for k in pairs(me.p._attr) do me:SetAttribute(k, nil) end
	me.p._asig, me.p.Parent = {}, nil
	list = {}
	local here = list
	Players = { p = { ClassName = "Players" }, LocalPlayer = me, PlayerAdded = R.signal(), PlayerRemoving = R.signal(), GetPlayers = function() return { table.unpack(here) } end }
	R.services.Players = Players
	S = { cars = {}, sent = {}, bytes = {}, packets = 0, hello = {}, lose = false, way = nil }
	local s = S
	workspace.p.Raycast = function(_, from, d) return walls(from, d) and { Distance = 1 } or nil end
	workspace.p._kids = {}
	local cars = realNew("Folder")
	cars.Name = "PlayerCars"
	-- the wire
	local fromServer, fromClient = { Dots = R.signal(), DotsOpen = R.signal() }, { DotsOpen = R.signal() }
	local function send(name)
		return function(_, to, b)
			s.packets = s.packets + 1
			s.bytes[to] = (s.bytes[to] or 0) + buffer.len(b)
			s.last = b
			if to == me and not s.lose then fromServer[name]:Fire(b) end
		end
	end
	local ctx = { playerCars = cars, getCar = function(p) return s.cars[p] end, remote = function(_, name) return { FireClient = send(name), OnServerEvent = fromClient[name] } end }
	serverMods = {}
	local function sreq(name)
		serverMods[name] = serverMods[name] or load_(name == "PlayerDots" and "server" or "shared", name, sreq)
		return serverMods[name]
	end
	local Config = sreq("Config")
	Config.activeMap = function() return "Yangon" end
	Config.PlayerDots = { On = o.on ~= false }
	sreq("PlayerDots").init(ctx)
	S.say = function(p, open) fromClient.DotsOpen:Fire(p, open) end
	-- the client
	R.gui.p._kids = {}
	S.at, S.look = V(35000, 36, 31000), V(0, 0, -1)
	workspace.CurrentCamera.p.CFrame = setmetatable({}, { __index = function(_, k) return k == "Position" and s.at or k == "LookVector" and s.look or nil end })
	local UI = { isTouch = true, toast = function() end, distText = tostring }
	mods = {
		Config = Config, UI = UI, Cars = { ById = { ae86 = { Name = "Apex AE86" } } }, CityLayout = silent, IsleLayout = silent, WestLayout = { places = function() return {} end }, ActivityData = silent,
		Driving = { getModel = function() return { PrimaryPart = { Position = s.at, CFrame = { LookVector = s.look } } } end, getSpeed = function() return 0 end },
		Police = { getUnitPositions = function() s.oldCops = true return {} end, getWanted = function() return me:GetAttribute("Wanted") or 0 end },
		Activities = { getLive = function() return {} end, getTarget = function() return nil end, getGoal = function() return nil end }, MapSigns = { list = function() return {} end, make = silent.x, paint = silent.x }, RouteLine = { start = silent.x, left = function() return nil end }, GoalLight = { On = true, COLOR = Color3.new(0, 1, 0), set = function() end, clear = function() end },
		Audio = { click = function() end, ui = function() end }, JailData = { On = false }, ChallengeData = { points = function() return {} end },
	}
	local function creq(name)
		if mods[name] == nil then
			local shared = io.open(DIR .. "/shared/" .. name .. ".lua")
			if shared then shared:close() end
			mods[name] = load_(shared and "shared" or "client", name, creq)
		end
		return mods[name]
	end
	require = creq
	local remotes = R.remotes
	remotes.p._kids = {}
	for _, n in ipairs({ "Dots", "DotsOpen" }) do
		if o.on ~= false then
			local r = realNew("RemoteEvent")
			r.p.Name, r.p.OnClientEvent = n, fromServer[n]
			r.p.FireServer = function(_, open) table.insert(s.hello, open) fromClient[n]:Fire(me, open) end
			r.Parent = remotes
		end
	end
	local hud = realNew("ScreenGui")
	hud.Name, hud.Parent = "CityLegendsUI", R.gui
	local frame = realNew("Frame")
	frame.Name, frame.Parent = "HUD", hud
	S.hud = frame
	mods.Minimap = nil
	S.map = creq("Minimap")
	return S
end
local function join(p) p.p.Parent = nil p.p.Parent = Players list[#list + 1] = p Players.PlayerAdded:Fire(p) return p end
local function leave(p) table.remove(list, table.find(list, p)) p.p.Parent = nil S.cars[p] = nil Players.PlayerRemoving:Fire(p) end
local function client()
	S.map.start()
	mods.PlayerDots = mods.PlayerDots or load_("client", "PlayerDots", require)
	mods.PlayerDots.init()
	S.layer = R.gui:FindFirstChild("Minimap"):FindFirstChild("Blips", true)
end
local function marks(parent) local t = {} for _, k in ipairs(parent:GetChildren()) do if k.Name == "Dot" then t[#t + 1] = k end end return t end
local function shown(parent) local t = {} for _, k in ipairs(marks(parent)) do if k.Visible then t[#t + 1] = k end end return t end
local function from(mark) return math.sqrt(mark.Position.X.Offset ^ 2 + mark.Position.Y.Offset ^ 2) end
local function color(mark) local c = mark:FindFirstChild("Sign").ImageColor3 return c.R > 0.99 and c.G > 0.99 and c.B > 0.99 and "white" or c.B > 0.9 and "blue" or c.G > 0.5 and "orange" or "red" end

---------------------------------------------------------------------
-- the packet
---------------------------------------------------------------------
server()
local D = require("DotData")
local rng, wrong = math.random, 0
for n = 0, 300 do
	local sent = {}
	for i = 1, rng(0, 40) do
		sent[i] = { slot = rng(1, 255), x = rng(-3000, 55554), z = rng(-3000, 48704), h = rng(0, 255), side = rng(0, 3), stars = rng(0, 5), foot = rng() < 0.5, inside = rng() < 0.5, gone = rng() < 0.5 }
		sent[i].flags = D.flags(sent[i].side, sent[i].stars, sent[i].foot, sent[i].inside, sent[i].gone)
	end
	local b, i = D.pack(n, sent), 0
	if D.number(b) ~= n % 256 or buffer.len(b) ~= 1 + 7 * #sent then wrong = wrong + 1 end
	D.unpack(b, function(slot, x, z, h, side, stars, foot, inside, gone)
		i = i + 1
		local s = sent[i]
		if slot ~= s.slot or x ~= s.x or z ~= s.z or h ~= s.h or side ~= s.side or stars ~= s.stars or foot ~= s.foot or inside ~= s.inside or gone ~= s.gone then wrong = wrong + 1 end
	end)
	if i ~= #sent then wrong = wrong + 1 end
end
check(wrong == 0, "packing and unpacking: " .. wrong .. " wrong")
for a = -180, 540, 7 do
	local back = D.degrees(D.heading(V(math.sin(math.rad(a)), 0, -math.cos(math.rad(a)))))
	check(math.abs((back - a + 180) % 360 - 180) < 0.8, "heading " .. a .. " came back as " .. back)
end

---------------------------------------------------------------------
-- alone: no traffic, nothing on the maps
---------------------------------------------------------------------
server()
join(me)
client()
local root = inCar(me, V(35000, 36, 31000), 100)
for i = 1, 60 do root.Position = root.Position + V(100, 0, 0) R.run(1) end
S.say(me, true)
R.run(10)
check(S.packets == 0 and #marks(S.layer) == 0, "one player: nothing is sent, no dot")
check(#S.hello == 1 and S.hello[1] == false, "the client says hello once")
check(S.map.dots ~= nil, "the round map is told about the dots")
S.say(me, false)

---------------------------------------------------------------------
-- two: how often, and when it stops
---------------------------------------------------------------------
local a = join(player("Aung", 77))
local ra = inCar(a, V(35100, 36, 31000), 100)
R.run(3)
check(#shown(S.layer) == 1 and color(shown(S.layer)[1]) == "white", "a second player joins: one white dot")
check(shown(S.layer)[1]:FindFirstChild("Friend").Visible, "a friend has the gold edge")
R.run(5)
S.packets = 0
R.run(30)
check(S.packets == 0, "both stand still: nothing is sent, got " .. S.packets)
local function drive(seconds, step) for _ = 1, seconds * 10 do ra.Position = ra.Position + V(step / 10, 0, 0) R.run(0.1) end end
drive(3, 1)
S.packets = 0
ra.Position = V(35100, 36, 31000)
drive(20, 20)
check(S.packets >= 19 and S.packets <= 21, "he drives, my big map is closed: once a second, got " .. S.packets .. " in 20 s")
S.say(me, true)
R.run(1)
S.packets = 0
drive(20, 20)
check(S.packets >= 39 and S.packets <= 41, "my big map is open: twice a second, got " .. S.packets .. " in 20 s")
S.say(me, false)
R.run(4)
S.packets = 0
root.Position = root.Position + V(300, 0, 0)
R.run(5)
check(S.packets == 0, "only I move: I am not told about myself, got " .. S.packets)
for _ = 1, 50 do S.say(me, true) S.say(me, false) end
check(S.packets <= 1, "a client that shouts: no more than one whole list a second, got " .. S.packets)
S.say(me, "x") S.say(me, nil) S.say(me, {})

---------------------------------------------------------------------
-- the glide: 100 studs a second, seen every frame
---------------------------------------------------------------------
server()
join(me) inCar(me, S.at)
client()
S.map.setVisible(true)
a = join(player("Aung"))
ra = inCar(a, V(35000, 36, 30300), 100) -- (700 away: out of the way of the real body)
R.run(3)
local dot
local function dots1() for i = 1, 40 do local n, v = debug.getupvalue(S.map.dots, i) if n == "dots" then return v end end end
dot = dots1()[a]
check(dot ~= nil, "his dot is there")
local worst, back, late = 0, 0, 0
local was = dot.sx
for i = 1, 300 do
	ra.Position = ra.Position + V(10, 0, 0)
	R.run(0.1)
	if i > 30 then
		worst, back, late = math.max(worst, dot.sx - was), math.min(back, dot.sx - was), math.max(late, ra.Position.X - dot.sx)
	end
	was = dot.sx
end
check(worst < 20 and back >= 0, string.format("no jumping: at 10 studs a frame the dot moves %.1f to %.1f", back, worst))
check(late < 260, string.format("never more than 2.6 s behind: %.0f studs", late))
R.run(4)
check(math.abs(dot.sx - ra.Position.X) < 2, "he stops: the dot is on him")
ra.Position = V(40000, 36, 40000)
R.run(1.2)
check(math.abs(dot.sx - 40000) < 2 and math.abs(dot.sz - 40000) < 2, "a fast travel is not a glide over the city")
-- close by: his real body, not the message
S.at = V(40000, 36, 40100)
local rf = onFoot(a, V(40010, 36, 40000))
R.run(3)
rf.Position = V(40020, 36, 40000)
R.run(0.4)
check(math.abs(dot.sx - 40020) < 3, "close by the dot is where his body is, before the next message")

---------------------------------------------------------------------
-- the colours, fair play
---------------------------------------------------------------------
local function side() R.run(1.2) return dot.side == 0 and "free" or dot.side == 1 and "police" or dot.side == 2 and "wanted" or "prison" end
local function set(t) for _, k in ipairs({ "Officer", "Wanted", "Lockup", "Loot" }) do a:SetAttribute(k, t[k]) end end
for _, c in ipairs({ { {}, "free", "white" }, { { Officer = 2 }, "police", "blue" }, { { Wanted = 3, Loot = 900 }, "wanted", "red" }, { { Wanted = 1 }, "wanted", "red" }, { { Wanted = 0, Loot = 900 }, "free", "white" }, { { Loot = 900 }, "free", "white" }, { { Lockup = 99 }, "prison", "orange" }, { { Lockup = 99, Wanted = 2 }, "prison", "orange" } }) do
	set(c[1])
	check(side() == c[2] and color(shown(S.layer)[1]) == c[3], "colour of " .. c[2] .. "/" .. c[3] .. " is " .. dot.side .. " " .. color(shown(S.layer)[1]))
end
set({ Wanted = 4 })
R.run(1.2)
check(dot.stars == 4, "his stars come with it")
-- into a shop: a roof and three walls
set({})
walls = function(_, d) return d.Y > 0 or d.X ~= 0 or d.Z > 0 end
rf.Position = V(40060, 36, 40000)
R.run(3)
check(dot.inside and math.abs(dot.sx - 40020) < 3, "indoors: the dot stays where he went in, also when his body is close")
walls = function(_, d) return d.Y > 0 or d.X > 0 end
rf.Position = V(40064, 36, 40000)
R.run(3)
check(not dot.inside and math.abs(dot.sx - 40064) < 3, "under a flyover (a roof, one wall) he is outside")
walls = function() return true end
set({ Lockup = 99 })
rf.Position = V(40100, 36, 40000)
R.run(3)
check(not dot.inside and math.abs(dot.sx - 40100) < 3, "the prison is no secret")
walls = function() return false end
set({})
a.p.Character = false
R.run(3)
check(not dot.gone, "between two cars he stays")
R.run(5)
check(dot.gone and #shown(S.layer) == 0, "no car and no body for 5 s: the dot goes")
ra = inCar(a, V(40050, 36, 40000))
R.run(2)
check(#shown(S.layer) == 1, "...and comes back")

---------------------------------------------------------------------
-- the rim of the round map
---------------------------------------------------------------------
ra.Position = V(43000, 36, 40000)
local radius = R.gui:FindFirstChild("Minimap"):FindFirstChild("Holder").Size.X.Offset / 2 - 8
for _, c in ipairs({ { "nobody", {}, { Officer = 1 }, false }, { "wanted", { Wanted = 2 }, { Officer = 1 }, true }, { "wanted", { Wanted = 2 }, { Wanted = 2 }, false }, { "wanted", { Wanted = 2 }, {}, false }, { "police", { Officer = 1 }, { Wanted = 1 }, true }, { "police", { Officer = 1 }, { Officer = 1 }, false }, { "police", { Officer = 1 }, { Lockup = 9 }, false }, { "police", { Officer = 1 }, { Loot = 5 }, false } }) do
	me:SetAttribute("Officer", c[2].Officer) me:SetAttribute("Wanted", c[2].Wanted)
	set(c[3])
	R.run(2.5)
	local s = shown(S.layer)
	check(#s == (c[4] and 1 or 0) and (not c[4] or math.abs(from(s[1]) - radius) < 1), "far away, me " .. c[1] .. ", him " .. (next(c[3]) or "free") .. ": on the rim = " .. tostring(c[4]))
end
check(not S.oldCops, "the old police marks are off")
check(#S.map.liveEvents() == 0, "no second mark for a wanted player")

---------------------------------------------------------------------
-- hidden: no work
---------------------------------------------------------------------
set({})
me:SetAttribute("Officer", nil)
ra.Position = V(40050, 36, 40000)
R.run(3)
S.hud.Visible = false
R.run(0.2)
local seen = dot.seen
ra.Position = V(40090, 36, 40000)
R.run(5)
check(dot.seen == seen, "no map on the screen: no dot is worked on")
S.hud.Visible = true
R.run(0.5)
check(math.abs(dot.sx - 40090) < 3, "it shows again: the dot is right at once")

---------------------------------------------------------------------
-- the big map: made as MainMenu makes it
---------------------------------------------------------------------
local pane, map, scale
local function open()
	pane = realNew("Frame") pane.Name, pane.Size, pane.Parent = "Pane", UDim2.fromOffset(440, 260), R.gui
	map = realNew("Frame") map.Name, map.Size, map.Parent = "MapDrawing", UDim2.fromOffset(0, 0), pane
	scale = realNew("UIScale") scale.Name, scale.Parent = "Zoom", map
	pcall(S.map.drawWhole, map)
	R.run(0.1)
	scale.Scale = 0.1
	map.Position = UDim2.fromOffset(-40000 * 0.1 + 220, -40000 * 0.1 + 130)
end
S.hello = {}
open()
R.run(1)
local layer = pane:FindFirstChild("Players")
check(S.hello[1] == true, "the big map tells the server that it is open")
check(#shown(layer) == 1, "a dot (no list of colours since 1 Jan 2027: a touch says who it is)")
local m = shown(layer)[1]
check(math.abs(m.Position.X.Offset - 229) < 0.6 and math.abs(m.Position.Y.Offset - 130) < 0.6, "the dot is at his place")
ra.CFrame = { LookVector = V(1, 0, 0) }
R.run(2)
local arrow = m:FindFirstChild("Heading")
check(math.abs(arrow.Rotation - 90) < 3 and arrow.Position.X.Offset > 10, "the arrow shows where he looks")
check(pane:FindFirstChild("Who") == nil or not pane:FindFirstChild("Who").Visible, "a phone: no name before a tap")
-- (the card and FOLLOW: his dot is tapped through the kit's own drag)
local P = mods.PackKit
local moved, stop
local realDrag = P.drag
map:Destroy() pane:Destroy()
R.run(0.2)
check(S.hello[#S.hello] == false, "closed: the server is told")
P.drag = function(_, mv, st) moved, stop = mv, st end
open()
R.run(1)
layer = pane:FindFirstChild("Players")
local function press(x, y) moved(Vector2.new(x, y), true) stop() R.run(0.2) end
local at = shown(layer)[1].Position
press(at.X.Offset + 12, at.Y.Offset + 10)
local card = pane:FindFirstChild("Who")
check(card and card.Visible and card:FindFirstChild("PlayerName").Text == "Aung" and card:FindFirstChild("Side").Text == "Civilian", "a tap beside the dot: his name and side")
if card then
	check(card:FindFirstChild("Follow").Visible, "...and FOLLOW")
	card:FindFirstChild("Follow").Activated:Fire()
	R.run(0.2)
	local pin = S.map.getWaypoint()
	check(pin and math.abs(pin.X - 40090) < 3 and math.abs(mods.Activities.guideTo.X - pin.X) < 10 and S.map.tiedTo() ~= nil, "FOLLOW: the pin and the big arrow")
	ra.Position = V(40300, 36, 40000)
	R.run(1.5)
	check(math.abs(S.map.getWaypoint().X - 40300) < 3 and math.abs(mods.Activities.guideTo.X - 40300) < 10, "they go with him")
	check(card:FindFirstChild("Follow"):FindFirstChild("Word").Text == "STOP", "the button now says STOP")
	press(20, 240)
	check(not card.Visible, "a tap beside everything: the card goes")
	S.map.setWaypoint(V(1, 0, 1), true)
	ra.Position = V(40350, 36, 40000)
	R.run(1.5)
	check(S.map.getWaypoint().X == 1 and mods.Activities.guideTo == nil, "another pin of my own: following ends, my pin stays")
end
set({ Wanted = 3 })
R.run(1)
at = shown(layer)[1].Position
press(at.X.Offset, at.Y.Offset)
local stars = 0
for _, k in ipairs(card:GetChildren()) do if k.Name == "Star" and k.Visible then stars = stars + 1 end end
check(card.Visible and stars == 3 and card:FindFirstChild("Side").Text == "Criminal", "a wanted player: his stars on the card, got " .. stars)
card:FindFirstChild("Follow").Activated:Fire()
R.run(0.5)
check(S.map.getWaypoint() and S.map.getWaypoint().X > 40000, "following again")
local slot = a:GetAttribute("Dot")
leave(a)
R.run(1)
check(#shown(layer) == 0 and #shown(S.layer) == 0 and not card.Visible, "he leaves: dot and card go")
check(S.map.getWaypoint() == nil and mods.Activities.guideTo == nil, "...and the pin with him")

---------------------------------------------------------------------
-- a late packet, a long quiet
---------------------------------------------------------------------
a = join(player("Hla"))
ra = inCar(a, V(40100, 36, 40000))
R.run(2)
check(a:GetAttribute("Dot") ~= slot and #shown(layer) == 1, "the next one gets another number and a dot")
dot = dots1()[a]
local old = D.pack(D.number(S.last) + 256 - 3, { { slot = a:GetAttribute("Dot"), x = 1, z = 1, h = 0, flags = 0 } })
R.remotes:FindFirstChild("Dots").OnClientEvent:Fire(old)
check(dot.x ~= 1, "a packet that comes late is thrown away")
R.run(75)
ra.Position = V(40180, 36, 40000)
R.run(2.5)
check(math.abs(dot.sx - 40180) < 2, "after a quiet minute the next one counts")

---------------------------------------------------------------------
-- 30 and 40 players
---------------------------------------------------------------------
local cars = { [a] = ra }
local function fill(n) while #list < n do local p = join(player("P" .. #list)) cars[p] = inCar(p, V(40000 + (#list % 7) * 200, 36, 40000 + #list * 40), 150) end end
local function go(seconds) for _ = 1, seconds do for _, r in pairs(cars) do r.Position = r.Position + V(30, 0, 7) end R.run(1) end end
fill(30)
go(4)
for _, c in ipairs({ { false, 230 }, { true, 450 } }) do
	S.say(me, c[1])
	go(2)
	S.bytes[me] = 0
	go(20)
	local per = S.bytes[me] / 20
	print(string.format("30 players who all drive, big map %s: %.0f bytes a second for one player", c[1] and "open" or "closed", per))
	check(per > 0 and per <= c[2], "bytes a second: " .. per)
end
fill(45)
go(5)
S.bytes[me] = 0
go(20)
print(string.format("45 players (40 dots), big map open: %.0f bytes a second", S.bytes[me] / 20))
check(S.bytes[me] / 20 < 700, "45 players: " .. S.bytes[me] / 20)
local n = 0
for _ in pairs(dots1()) do n = n + 1 end
check(n <= 40 and n >= 39 and #marks(layer) <= 40 and #marks(S.layer) <= 40, "never more than 40 dots, got " .. n)
made = 0
go(20)
check(made == 0, "20 s with 40 players on both maps: nothing new is made, got " .. made)
local before, before2 = #marks(layer), #marks(S.layer)
for i = 1, 20 do leave(list[#list]) end
R.run(1)
fill(40)
go(4)
check(#marks(layer) <= 40 and #marks(S.layer) <= 40 and #marks(layer) >= before - 1, "twenty leave, others join: the marks are used again (" .. #marks(layer) .. ", " .. #marks(S.layer) .. ")")
P.drag = realDrag

-- the switch
server({ on = false })
join(me) inCar(me, S.at)
client()
a = join(player("Off")) ra = inCar(a, S.at)
a:SetAttribute("Wanted", 2)
R.run(130)
check(S.packets == 0 and S.map.dots == nil and #marks(S.layer) == 0 and S.oldCops, "switched off: nothing is sent, the old marks are back")

print(string.format("dots: %d checks, %d wrong", checks, bad))
os.exit(bad == 0 and 0 or 1)
