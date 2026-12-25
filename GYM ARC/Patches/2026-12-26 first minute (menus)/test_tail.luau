-- the tail of the test: test.sh puts it behind the pretend Roblox of the icon menus' draw.luau. Prints FAIL lines and writes the screens as JSON (look.py draws them)
GlowUI.Switch.IconWalk = true
local bound, watch, attr = nil, {}, {}
local me = { UserId = 1 }
function me.GetAttribute(_, k) return attr[k] end
function me.SetAttribute(_, k, v) attr[k] = v if watch[k] then watch[k].fire() end end
function me.GetAttributeChangedSignal(_, k) watch[k] = watch[k] or signal() return watch[k] end
function me.WaitForChild() return playerGui end
services.Players = { LocalPlayer = me }
services.ContextActionService = { UnbindAction = function() bound = nil end, BindActionAtPriority = function(_, _, fn) bound = fn end }
local function touch(on) services.UserInputService.TouchEnabled = on end
fakeTask.spawn = function(fn, ...) fn(...) end
local now = 1000
local spot = nil
node("Spotlight", ui, { Point = function(o) spot = o end, Pointed = function() return spot end })
local calls = 0
function Shared.FindFirstChild(self, k) return rawget(self, k) end
node("FirstLift", Shared, { Lift = function() calls += 1 end })
local pointer = node("First", menus, nil, process.args[5])
local realReq = req
local First
do
	local src = fs.readFile(process.args[5]):gsub("real%.AbsoluteSize", "ZERO") -- (Lune has no layout)
	local env = { script = pointer, require = realReq, game = fakeGame, task = setmetatable({ spawn = function(fn, ...) return coroutine.wrap(fn)(...) end, wait = function(t) now += t or 0.03 return t end, delay = function() end, defer = function(fn) fn() end }, {}),
		os = { clock = function() return now end }, ZERO = V2.new(0, 0) }
	env.pcall = pcall
	for _, k in { "Instance", "UDim2", "UDim", "Vector2", "Color3", "Rect", "ColorSequence", "NumberSequence", "NumberSequenceKeypoint" } do env[k] = roblox[k] end
	env.Instance = { new = function(c, parent) -- (Lune's BindableEvent cannot fire)
		if c ~= "BindableEvent" then return roblox.Instance.new(c, parent) end
		local e = signal()
		return { Event = e, Fire = function(_, ...) e.fire(...) end }
	end }
	env.TweenInfo = { new = function() return {} end }
	env.Enum = roblox.Enum
	services.TweenService.Create = function(_, item, _, goal) local done = signal() return { Play = function() for k, v in goal do pcall(function() item[k] = v end) end done.fire() end, Cancel = function() end, Completed = done } end
	First = luau.load(src, { environment = env, injectGlobals = true })()
end
Layout.OnViewport = function() end

-- off: nothing at all
local taps = 0
First.Lift(function() taps += 1 end) First.Count(1, true) First.Fill(0.5) First.Shout("X") First.Grow(function() end)
say(playerGui:FindFirstChild("FirstMinute") == nil, "off, and it still made a screen")
say(First.Allowed("Store"), "off, and SHOP is not allowed")

attr.FirstMinute, attr.OnMachine = true, true
local SCREENS = { { "a06", 757, 360, 52, 0, true }, { "small", 568, 320, 0, 0, true }, { "iphone7", 667, 375, 0, 0, true }, { "iphone14", 844, 390, 47, 47, true }, { "wide", 932, 430, 59, 59, true }, { "tablet", 1024, 768, 0, 0, true }, { "pcsmall", 739, 596, 0, 0, false }, { "pc", 1920, 1080, 0, 0, false } }
for _, v in SCREENS do
	local name = v[1]
	view = { size = V2.new(v[2], v[3]), left = v[4], right = v[5], bar = 208, barBottom = 58 }
	touch(v[6])
	local wide, high = v[2] - v[4] - v[5], v[3]
	local where = {}
	local function shot(what)
		local gui = playerGui:FindFirstChild("FirstMinute")
		local list = boxes(gui)
		for _, b in list do
			local leaf = b.path:match("[^/]+$")
			if leaf == "LiftButton" or leaf == "Grow" then where[what] = b end
			if b.text and leaf ~= "Deep" then
				say(b.x >= -1 and b.x + b.w <= wide + 1 and b.y >= -1 and b.y + b.h <= high + 1, name .. " " .. what .. ": '" .. b.text .. "' leaves the screen")
			end
			if leaf == "Number" or leaf == "Words" then say(b.y + b.h < high * 0.5, name .. " " .. what .. ": the number comes down to the face") end
			if leaf == "Race" then say(b.x > (if v[6] then 208 else 104) - v[4] and b.x + b.w < wide - 85 and b.w >= 200, name .. ": the fight bar " .. math.floor(b.x) .. ".." .. math.floor(b.x + b.w)) end
			if leaf == "Card" then say(b.y > 56 and b.y + b.h < where.lift.y, name .. ": the card lies on LIFT or the top row") end
			if leaf == "Buy" then say(b.w >= 44 and b.h >= 43.5, name .. ": BUY is small " .. math.floor(b.h)) end
			if leaf == "Bar" and where[what] then say(b.x + b.w < where[what].x and b.x > 112, name .. ": the bar is under LIFT or the thumbstick " .. math.floor(b.x) .. ".." .. math.floor(b.x + b.w)) end
		end
		fs.writeFile(out .. "/" .. what .. "_" .. name .. ".json", serde.encode("json", { w = wide, h = high, old = false, items = list }))
	end
	First.Clear()
	attr.FirstButtons = nil
	taps = 0
	calls = 0
	First.Lift()
	shot("lift")
	local function halo() return playerGui:FindFirstChild("FirstMinute"):FindFirstChild("Halo", true).ImageTransparency end
	say(halo() == 1, name .. ": LIFT glows all the time") First.Good(true) say(halo() < 0.2, name .. ": no green moment on LIFT") First.Good(false) say(halo() == 1, name .. ": the green moment stays")
	First.Hold(1) First.Tap() say(calls == 0, name .. ": a tap in Hold lifts") now += 1.1
	First.Tap() say(calls == 1, name .. ": a tap does not lift")
	attr.FirstMinutePause = true First.Tap() say(calls == 1, name .. ": a tap in a pause lifts") attr.FirstMinutePause = nil
	attr.WindowOpen = true me:SetAttribute("WindowOpen", true) First.Tap() say(calls == 1, name .. ": LIFT under a window works") me:SetAttribute("WindowOpen", nil)
	say(bound == nil, name .. ": LIFT takes keys, they are lifting's")
	First.Lift(function() taps += 1 end)
	First.Count(1, true) First.Fill(0.1) shot("one")
	First.Count(9, true) First.Fill(0.9) shot("nine")
	local grown = 0
	First.Fill(1)
	First.Grow(function() grown += 1 end)
	shot("grow")
	First.Tap() say(grown == 0, name .. ": the last LIFT tap already grows") now += 0.6
	bound(nil, roblox.Enum.UserInputState.Begin) First.Tap() say(grown == 1 and taps == 0 and bound == nil, name .. ": GROW runs " .. grown .. " times")
	First.Lift(function() taps += 1 end) First.Count(nil) First.Fill(nil) First.Race(0, 0, 8) shot("race") First.Race(5, 5, 8) shot("race2") First.Race(nil) First.Shout("YOU WIN!") shot("win")
	local bought = 0
	First.LiftAway()
	First.Card({ name = "Power Bar", art = "barbell", price = 600, buy = function() bought += 1 return bought == 2 end }) shot("card")
	local function buy() local b = playerGui:FindFirstChild("FirstMinute"):FindFirstChild("Buy", true) if b then signalOf(b, "Activated").fire() end return b end
	buy() say(bought == 0, name .. ": BUY works before the card is seen") now += 0.6
	buy() say(bought == 1 and playerGui:FindFirstChild("FirstMinute"):FindFirstChild("Card", true) ~= nil, name .. ": a failed buy takes the card away")
	buy() say(bought == 2 and playerGui:FindFirstChild("FirstMinute"):FindFirstChild("Card", true) == nil, name .. ": bought, and the card stays")
	local a = where.lift
	for what, b in where do say(math.abs(a.x - b.x) + math.abs(a.y - b.y) + math.abs(a.w - b.w) + math.abs(a.h - b.h) < 0.6, name .. ": the button moves (" .. what .. ")") end
	say(a.h >= 65.5 and a.w >= 145, name .. ": LIFT is small: " .. math.floor(a.w) .. " x " .. math.floor(a.h))
	-- Roblox's own buttons, counted from the safe area
	local short = math.min(v[2], v[3])
	local jump = if short <= 500 then { wide - 95, high - 90, 70 } else { wide - 170, high - 210, 120 }
	if v[6] then
		say(a.x + a.w <= jump[1], name .. ": LIFT lies on the jump button")
		say(a.x > 206, name .. ": LIFT lies on the thumbstick")
	end
	print(("%-9s LIFT %3d x %3d px at %4d, %3d of %4d x %4d"):format(name, a.w, a.h, a.x, a.y, wide, high))
end

-- the fight bar tells the truth: full only when you have won, your rep always moves it to you, his always to him
for yours = 0, 7 do for his = 0, math.min(yours + 1, 6) do
	say(First.Share(yours, his, 8) < 0.95, "the bar is full at " .. yours .. " : " .. his)
	say(First.Share(yours + 1, his, 8) > First.Share(yours, his, 8), "your rep does not move the bar at " .. yours .. " : " .. his)
	say(First.Share(yours, his + 1, 8) < First.Share(yours, his, 8), "his rep does not move the bar at " .. yours .. " : " .. his)
end end
say(First.Share(8, 6, 8) == 1, "won, and the bar is not full")
-- a button pops up
do
	local hud = roblox.Instance.new("ScreenGui") hud.Name, hud.Parent = "MainHud", playerGui
	local tile = roblox.Instance.new("TextButton") tile.Name, tile.Visible, tile.Parent = "Store", false, hud
	local got = {}
	local met = {}
	First.Met.Event:Connect(function(id) table.insert(met, id) end)
	First.Pop("Store", function(t) table.insert(got, t) end) -- (its place never comes: after 2 s it gives up and lets the game go on)
	say(#got == 1 and got[1] == false, "a missing tile: done " .. #got .. " times")
	say(First.Allowed("Store") and not First.Allowed("Menu"), "FirstButtons is wrong: " .. tostring(attr.FirstButtons))
	say(attr.FirstButtons == nil, "FirstButtons is the server's, menus wrote it")
	attr.FirstButtons = "Muscles" say(First.Allowed("Muscles"), "what the server saved is not let in")
	First.Pop("Store", function(t) table.insert(got, t) end)
	say(#got == 2, "a button met before pops again")
	First.Pop("Bar", function(t) table.insert(got, t) end)
	say(#got == 3 and First.Allowed("Bar"), "Bar is not let in")
	say(table.concat(met, ",") == "Store,Bar", "First.Met said " .. table.concat(met, ","))
end
me:SetAttribute("FirstMinute", false)
say(playerGui:FindFirstChild("FirstMinute"):FindFirstChild("Stage") == nil, "switched off, and LIFT is still there")
print(if fails == 0 then "ALL OK" else fails .. " FAILS")
