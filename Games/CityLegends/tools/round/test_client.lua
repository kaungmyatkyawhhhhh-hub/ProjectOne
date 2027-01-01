-- test_client.lua: the client's part of the start on a fake clock, see test_round.py. The real RoundClient, SidePage and RobClient, and
-- requestDrive and menuApi.side cut out of Main.client; the rest is stand-ins. arg: 1 = folder of converted files, 2 = roblox.lua
local DIR = arg[1]
local R = dofile(arg[2])
local bad, checks = 0, 0
local function check(ok, what) checks = checks + 1 if not ok then bad = bad + 1 print("FAIL  " .. what) end end
warn = function(...) check(false, "a warning: " .. table.concat({ ... }, " ")) end
local me = R.player
local V = Vector3.new
local silent = setmetatable({}, { __index = function() return function() end end })

local W = {} -- what the player sees
local mods
local function fresh()
	for k in pairs(me.p._attr) do me:SetAttribute(k, nil) end
	me.p._asig = {}
	for k in pairs(workspace.p._attr) do workspace:SetAttribute(k, nil) end
	local w = { black = false, driving = false, foot = false, menu = false, opens = {}, bands = {}, sounds = {}, toasts = {}, sent = {}, hud = false, orbit = true, menus = 0, at = V(35546, 36, 27792) }
	W = w -- (the loops of the player before keep their own)
	workspace.CurrentCamera.p.CFrame = setmetatable({}, { __index = function(_, k) return k == "Position" and w.at or nil end })
	mods = {
		UI = { isTouch = true, modalOpen = false, firstDrive = false, screen = function() return R.gui end, fade = function(on) w.black = on end, toast = function(s) table.insert(w.toasts, s) end, popup = function() end, formatCash = tostring, showHud = function(on) w.hud = on end, showLoading = function() w.loading = true end, hideLoading = function() w.loading = false end, setNewDriver = function(on) w.quiet = on w.quiets = (w.quiets or 0) + 1 end },
		Audio = { play = function(k) table.insert(w.sounds, k) return Instance.new("Sound") end, ui = function(k) table.insert(w.sounds, "UI" .. k) end },
		SoundPlay = { has = function() return false end, play = function() end },
		TopRow = { add = function() end },
		PackKit = { isUp = function() return false end, new = function() end, text = function() end, band = function(_, words, small) table.insert(w.bands, { words, small, R.now }) end, WHITE = Color3.new(1, 1, 1) },
		Driving = { isDriving = function() return w.driving end, loadHold = false },
		OnFoot = { active = false }, HandGames = silent, RobCards = { pay = function(_, _, _, step) w.next = step end },
		JailClient = { getReady = function() end },
		Activities = { getTarget = function() return w.target end }, ShopItems = { ART = {} },
		Minimap = { setWaypoint = function(p) w.pin = p end, getWaypoint = function() return w.pin end },
		MainMenu = { isOpen = function() return w.menu end, open = function(start) w.menu = true mods.UI.modalOpen = true table.insert(w.opens, start and "start" or "game") end, show = function(what) table.insert(w.opens, what) end, close = function() w.menu = false mods.UI.modalOpen = false end },
	}
	function require(name)
		if mods[name] ~= nil then return mods[name] end
		local f = assert(io.open(DIR .. "/" .. name .. ".lua"), "no " .. tostring(name))
		mods[name] = assert(load(f:read("a"), "@" .. name .. ".lua"))()
		f:close()
		return mods[name]
	end
	require("Config").activeMap = function() return "Yangon" end
end
local function start() require("RoundClient").init() R.run(0.6) end
local CD
local function placeOf(pin) for _, l in ipairs({ CD.Atms, CD.Places }) do for _, p in ipairs(l) do if pin and p.pos.X == pin.X and p.pos.Z == pin.Z then return p.id end end end end

---------------------------------------------------------------------
-- the next goal
---------------------------------------------------------------------
fresh()
CD = require("CrimeData")
start()
W.driving = true
R.run(5)
check(#W.bands == 0, "a civilian: nobody tells him to rob")
me:SetAttribute("Side", "drive")
me:SetAttribute("Guide", 1)
R.run(5)
check(#W.bands == 0, "his first drive: quiet")
me:SetAttribute("Guide", nil)
R.run(8)
check(#W.bands == 0, "his first pay: its card stands alone")
me:SetAttribute("Lockup", 5)
W.driving, mods.OnFoot.active = false, true
R.run(5)
me:SetAttribute("Lockup", nil)
me:SetAttribute("PickCar", true)
W.black = true
R.run(3)
check(W.menu and W.opens[1] == "game" and W.opens[2] == "CLAIM" and #W.opens == 2 and not W.black, "out without a car: the pick of three opens once, over the street")
check(#W.bands == 0, "no goal while he picks")
check(W.quiet == true and W.quiets == 1, "his first car: the extra buttons are away")
me:SetAttribute("Lockup", 5)
R.run(1)
check(not W.menu, "caught while he picks: the pick goes")
check(W.quiet == false and W.quiets == 2, "caught: the extra buttons are back")
me:SetAttribute("Lockup", nil)
R.run(3)
check(W.menu and #W.opens == 4, "out again: the pick is back")
check(W.quiet == false and W.quiets == 2, "the clean first drive comes once in a visit")
mods.MainMenu.close()
me:SetAttribute("PickCar", nil)
W.driving, mods.OnFoot.active = true, false
W.at = CD.Places[1].pos + V(100, 0, 0) -- (beside the bank)
local t0 = R.now
R.run(6)
check(#W.bands == 1 and W.bands[1][1] == "ROB THE ATM" and string.sub(placeOf(W.pin) or "", 1, 3) == "atm", "a new player: the way to a cash machine, even beside the bank")
check(W.bands[1] and W.bands[1][3] - t0 >= 1.5 and W.bands[1][3] - t0 <= 4 and #W.sounds == 1, "one band and one sound, about 2 s after he sits in the car")
check(mods.Activities.guideTo == W.pin, "the big arrow shows the same way")
W.at = W.pin
R.run(2)
check(W.pin == nil and mods.Activities.guideTo == nil, "there: pin and arrow go")
W.at = W.at + V(600, 0, 0)
R.run(30)
check(#W.bands == 1, "he drives past: quiet for a while")
R.run(15)
check(#W.bands == 2 and W.pin, "then the next one by itself")
workspace:SetAttribute("Rob_" .. placeOf(W.pin), 999)
local was = W.pin
R.run(45)
check(W.pin and W.pin ~= was, "somebody robbed it first: another one")
me:SetAttribute("Loot", 1500)
R.run(2)
check(W.pin == nil, "with a bag: the pin goes, the drop-off has the arrow")
local n = #W.bands
R.run(60)
check(#W.bands == n, "with a bag: no new goal")
me:SetAttribute("Loot", nil)
local lines = { bag = 1500, crash = 0, shot = 0, late = 0, extra = 0, streak = 1, ends = 5 }
mods.RobClient.paid(1500, lines)
R.run(8)
check(#W.bands == n and W.next, "paid: the card with NEXT stands alone")
R.run(6)
check(#W.bands == n + 1 and W.pin, "NEXT not tapped: the next one by itself")
me:SetAttribute("Loot", 900)
R.run(2)
me:SetAttribute("Loot", nil)
mods.RobClient.paid(900, lines)
W.next.go()
n = #W.bands
R.run(20)
check(#W.bands == n and W.pin, "NEXT tapped: that one, no second word about it")
W.pin = V(1, 2, 3)
R.run(120)
check(W.pin == V(1, 2, 3) or (W.pin and W.pin.X == 1), "his own pin stays")
check(#W.bands == n, "his own pin: we stay quiet")

-- the very first visit: his cell comes in while he reads the language page
for _, c in ipairs({ { true, 1, true, 1 }, { true, 3, true, 0 }, { true, 1, false, 0 }, { false, 1, true, 0 } }) do
	fresh()
	local n = 0
	mods.JailClient = { getReady = function() n = n + 1 end }
	require("Config").FirstCell = c[1]
	W.menu = c[3]
	start()
	me:SetAttribute("Guide", c[2])
	R.run(1)
	check(n == c[4], string.format("the cell is made ready: switch %s, step %d, start menu %s: %d times, got %d", tostring(c[1]), c[2], tostring(c[3]), c[4], n))
	-- ...and after it the goal, like for everybody new
	me:SetAttribute("Guide", nil)
	me:SetAttribute("Side", "first")
	me:SetAttribute("Lockup", 5)
	W.menu = false
	R.run(5)
	me:SetAttribute("Lockup", nil)
	W.driving = true
	W.at = CD.Places[1].pos + V(100, 0, 0)
	R.run(16)
	check(#W.bands == 1 and W.bands[1][1] == "ROB THE ATM", "first visit, out and in his car: the way to a cash machine")
end

-- a returning player: the bank only when it is less than half the way
for _, c in ipairs({ { 300, "bank", "ROB THE BANK" }, { 0, "atm", "ROB THE ATM", CD.Atms[1].pos + V(500, 0, 0) } }) do
	fresh()
	start()
	me:SetAttribute("Side", "drive")
	me:SetAttribute("Lockup", 5)
	R.run(1)
	W.at = c[4] or CD.Places[1].pos + V(c[1], 0, 0)
	W.driving = true
	me:SetAttribute("Lockup", nil)
	R.run(4)
	check(string.sub(placeOf(W.pin) or "", 1, #c[2]) == c[2] and W.bands[1][1] == c[3], "returning, near the " .. c[2] .. ": " .. c[3])
end
-- the police, a race, the first drive
for _, c in ipairs({ { "Officer", 1 }, { "Guide", 2 } }) do
	fresh()
	start()
	me:SetAttribute("Lockup", 5)
	R.run(1)
	me:SetAttribute("Lockup", nil)
	me:SetAttribute(c[1], c[2])
	W.driving = true
	R.run(20)
	check(#W.bands == 0, c[1] .. ": no goal")
end
-- he robs the one he was sent to: the next word was due while the bag is still on him (and the same for a job, a race, a window)
for _, c in ipairs({ { "a bag", function(on) me:SetAttribute("Loot", on and 900 or nil) end }, { "a delivery", function(on) W.target = on and {} or nil end }, { "a window open", function(on) mods.UI.modalOpen = on end } }) do
	fresh()
	start()
	me:SetAttribute("Side", "drive")
	me:SetAttribute("Lockup", 5)
	R.run(1)
	W.driving = true
	me:SetAttribute("Lockup", nil)
	R.run(4)
	W.at = W.pin
	R.run(2)
	check(#W.bands == 1 and W.pin == nil, c[1] .. ": he got to the first one")
	c[2](true)
	R.run(60)
	check(#W.bands == 1 and W.pin == nil, c[1] .. ": quiet while it lasts")
	c[2](false)
	R.run(3)
	check(#W.bands == 2, c[1] .. ": over, the next one comes")
end
-- the police side
fresh()
start()
me:SetAttribute("Officer", 1)
me:SetAttribute("Side", "police")
W.driving = true
R.run(4)
check(#W.bands == 0, "police: no word before there is a patrol point")
W.pin = V(36000, 36, 27000)
R.run(1.2)
check(#W.bands == 1 and W.bands[1][1] == "CITY POLICE" and mods.Activities.guideTo == W.pin, "police: one word and the big arrow to the first patrol point")
W.pin = V(34000, 36, 27000) -- (paid: the next point)
R.run(20)
check(#W.bands == 1 and mods.Activities.guideTo == nil, "police: the next points without a word")
-- all robbed a moment ago
fresh()
start()
me:SetAttribute("Side", "drive")
for _, l in ipairs({ CD.Atms, CD.Places }) do for _, p in ipairs(l) do workspace:SetAttribute("Rob_" .. p.id, 99) end end
W.driving = true
me:SetAttribute("Lockup", 5) me:SetAttribute("Lockup", nil)
R.run(10)
check(#W.bands == 0, "everything robbed: no word")
workspace:SetAttribute("Rob_atm5", nil)
R.run(20)
check(placeOf(W.pin) == "atm5", "...until one is open again")
-- the switch
fresh()
require("Config").SideStart = false
start()
me:SetAttribute("Side", "drive") me:SetAttribute("PickCar", true) me:SetAttribute("Lockup", 5) me:SetAttribute("Lockup", nil)
W.driving = true
R.run(20)
check(#W.bands == 0 and #W.opens == 0 and mods.RobClient.onPaid == nil, "switch off: nothing")

---------------------------------------------------------------------
-- a side is tapped: Main.client's own code
---------------------------------------------------------------------
local cars, api, state
local function game(answer, claimed)
	fresh()
	cars = Instance.new("Folder")
	for _, r in ipairs(R.remotes:GetChildren()) do r.p.Parent = nil end
	R.remotes.p._kids = {}
	R.remote("RoundCall", function(side) table.insert(W.sent, side) task.wait(0.1) if type(answer) == "function" then return answer() end return answer end)
	W.menu = true
	local E = { player = me, Driving = mods.Driving, OnFoot = mods.OnFoot, UI = mods.UI, MainMenu = mods.MainMenu, remotes = R.remotes, Config = require("Config"), playerCars = cars, data = { Selected = "nisun_gtr", Claimed = claimed },
		SpawnCar = { FireServer = function(_, id) table.insert(W.sent, "car " .. id) end }, showMenu = function() W.menus = W.menus + 1 mods.MainMenu.open(true) end, stopOrbit = function() W.orbit = false end }
	local seated
	E.tryAttach = function() seated() W.driving = true W.black = false W.hud = true end
	api, state, seated = require("Glue")(E)
	W.attach = E.tryAttach
end
local function car(job) local c = Instance.new("Model") c.Name = me.Name c:SetAttribute("JobCar", job) c.Parent = cars return c end

game({ ok = true, go = "car" })
task.spawn(api.side, "police")
R.run(1)
check(state() and W.black and #W.sent == 1, "police: waits for the patrol car, asks for no other")
car("police")
W.attach()
R.run(20)
check(W.driving and not W.black and W.menus == 0 and #W.toasts == 0, "police: in the car, no error 15 s later")
game(function() car("police") W.attach() return { ok = true, go = "car" } end)
task.spawn(api.side, "police")
R.run(20)
check(W.driving and not W.black and not state() and #W.toasts == 0, "police: the car was there before the answer: not black again")
game({ ok = true, go = "car" })
task.spawn(api.side, "police")
R.run(20)
check(not W.black and W.menus == 1 and #W.toasts == 1, "police, but no car comes: a word and the start menu")

game({ ok = true, go = "cell" })
task.spawn(api.side, "first")
R.run(1)
check(not W.menu and W.black and not W.orbit and not W.hud, "first visit: the menu goes, black, the menu's camera stops")
R.run(2)
mods.OnFoot.active, W.black = true, false -- (JailClient)
R.run(0.5)
check(W.hud and W.menus == 0 and select(2, state()) and #W.sent == 1, "first visit: on his feet, the screen with the walking thumb is up")
game({ ok = true, go = "cell" })
task.spawn(api.side, "first")
R.run(2)
check(not W.loading, "first visit: 2 s of black, no loading screen yet")
R.run(18)
check(W.loading and W.menus == 0, "first visit on a slow line: the loading screen after 3 s, not the start menu")
mods.OnFoot.active = true
R.run(0.5)
check(not W.loading and W.hud and W.menus == 0, "the avatar came after 20 s: the loading screen goes, he is in his cell")
game({ ok = true, go = "cell" })
task.spawn(api.side, "first")
R.run(45)
check(W.menus == 1 and not W.black and not W.loading, "first visit, but no cell comes: the start menu again, never black for good")
game({ ok = true, go = "drive" }, false)
task.spawn(api.side, "first")
R.run(2)
check(W.menus == 1 and not W.black and W.opens[#W.opens] == "CLAIM", "first visit without a prison: the pick of three")

game({ ok = false, message = "Not while the police want you" })
W.driving = true
task.spawn(api.side, "police")
R.run(1)
check(W.toasts[1] == "Not while the police want you" and not W.black and W.menus == 0, "refused in the game: he is told and drives on")
game(function() error("no answer") end)
task.spawn(pcall, api.side, "police")
R.run(12)

game({ ok = true, go = "drive" })
api.side("drive", true)
R.run(1)
check(W.sent[1] == "drive" and #W.sent == 1 and W.menu and not W.black, "civilian on the start screen: only told, the old start does the rest")
game({ ok = true, go = "drive" })
W.driving = true
task.spawn(api.side, "drive")
R.run(1)
check(not W.black and #W.sent == 1, "civilian in the game: on he goes")
print(string.format("client: %d checks, %d wrong", checks, bad))
os.exit(bad == 0 and 0 or 1)
