-- test_windows.lua: who owns "a window is open", with the real client modules on the fake Roblox of preview.lua. Started by test_windows.py.
-- arg: 1 = converted modules, 2 = preview.lua, 3 = a folder. A piece cut out of a big script lies beside the modules (Cut*.lua)
local bad, checks = 0, 0
local function check(ok, what) checks = checks + 1 if not ok then bad = bad + 1 end print((ok and "ok    " or "FAIL  ") .. what) end
local real = dofile
arg = { [0] = arg[2], arg[1], arg[3], "nothing" }

local function scenes(R)
	local st, me = R.stubs, R.player
	for _, n in ipairs({ "GoalsCall", "RewardsCall", "RewardCall", "JobCall", "OfferCall", "GiftCall", "ChallengeBoard", "TrackPush", "CrateCall" }) do R.remote(n, function() return {} end) end
	require("Config").activeMap = function() return "Yangon" end
	st.LowEnd = { on = false, mode = "Auto", changed = function() end, setMode = function() end, applyWorld = function() end, level = function() return "Medium" end, levelChanged = function() end, picked = function() return "Auto" end }
	st.DayCycle = { hour = function() return 17.3 end, holdMenu = function() end }
	st.Weather = { isRaining = function() return false end }
	st.CarUpgrades = { isOpen = function() return false end }
	st.TravelSpots = { list = function() return {} end, INFO = {} }
	st.IsleLayout = { lots = function() return {} end }
	st.SoundPlay = { has = function() return false end, play = function() end }
	st.PartArt = setmetatable({}, { __index = function() return "ui_part" end })
	local keys = R.services.UserInputService.InputBegan
	local function key(k) keys:Fire({ KeyCode = Enum.KeyCode[k], UserInputType = Enum.UserInputType.Keyboard }, false) end
	local UI = require("UI")
	UI.init()
	UI.showHud(true)
	UI.setCash(1000, true)
	local Driving = st.Driving

	-- the state itself
	local W = require("Windows")
	local told = 0
	local copy = W.changed
	W.changed = function(...) told = told + 1 copy(...) end
	local a, b, c = W.hold("a"), W.hold("b"), W.cover("c")
	check(UI.modalOpen and UI.overlayOpen and told == 2, "two windows and a cover: UI has both, told only when it changes")
	a() a()
	check(UI.modalOpen, "one lets go twice: the other still holds")
	b(0.1) c()
	check(UI.modalOpen and not UI.overlayOpen, "a late letting go: still open at once ...")
	b()
	check(UI.modalOpen, "... and a second call doesn't make it earlier")
	R.run(0.2)
	check(not UI.modalOpen and not W.isOpen() and not W.isCovered(), "... open no more 0.1 s later")
	local late = W.hold("x") late(0.1)
	local new = W.hold("x")
	R.run(0.3)
	check(UI.modalOpen, "closed and opened again within the 0.1 s: open") new()
	check(not UI.modalOpen, "all gone")
	W.changed = copy

	-- money
	check(UI.formatCash(-500) == "-$500" and UI.formatCash(1234567.9) == "$1,234,567" and UI.formatCash(0) == "$0" and UI.formatCash(999) == "$999" and UI.formatCash(1000) == "$1,000", "money: " .. UI.formatCash(-500) .. " " .. UI.formatCash(1234567.9))

	-- asking
	local Ask = require("Ask")
	local fake = function(f) return { InvokeServer = function(_, ...) return f(...) end } end
	check(Ask.any(nil) == nil and Ask.any(fake(function() error("x") end)) == nil and Ask.any(fake(function(p, q) return p + q end), 2, 3) == 5 and Ask.any(fake(function() return false end)) == false, "Ask.any: nil on failure, else the answer")
	check(Ask.table(fake(function() return "no" end)) == nil and Ask.table(fake(function() return { 1 } end))[1] == 1, "Ask.table: only a table")

	-- the menu, the Night Market over it, the "to go" card over that, and the Starter Pack is paid (bug 1)
	local Menu = require("MainMenu")
	local save = { Owned = { nisun_gtr = true }, Selected = "nisun_gtr", Claimed = true, Cash = 1000 }
	Menu.init({ getData = function() return save end, refresh = function() end, drive = function() end, travel = function() end, claim = function() return { ok = true } end, settings = { Lang = "en" }, saveSettings = function() end, openGoals = function() end, openPhoto = function() end, side = function() end })
	Menu.open(false) R.run(1) Menu.open(false) R.run(1)
	check(UI.modalOpen, "the menu holds")
	Menu.close() R.run(0.05)
	check(UI.modalOpen, "closed: the keys come back later") R.run(0.1)
	check(not UI.modalOpen, "opened twice, closed once: nothing left")
	local K, Short = require("MarketKit"), require("ShortCash")
	Menu.open(false)
	R.run(0.5)
	local menuGui = R.gui:FindFirstChild("MainMenu")
	local function market() return K.window({ name = "ImportNight", title = "NIGHT MARKET", accent = "purple", icon = "bag", foot = { "", "" }, under = menuGui, still = Menu.isOpen }) end
	local win = market()
	check(UI.modalOpen and UI.overlayOpen and menuGui.Enabled == false, "the market lies over the menu")
	Short.preview({ kind = "Car", item = "toyoka_ae86", name = "Apex AE86", price = 110000, car = "toyoka_ae86" }, false)
	win.close() -- (the pack is paid: the market goes first)
	R.run(0.1)
	Short.close() -- (and the card 0.1 s later)
	R.run(0.2)
	check(not UI.overlayOpen and Menu.isOpen() and UI.modalOpen and not K.covered, "bug 1: the menu's keys are alive after the Starter Pack")
	key("Backspace") R.run(0.3)
	check(not Menu.isOpen() and not UI.modalOpen, "bug 1: Backspace closes the menu")
	-- the menu closes under the market
	Menu.open(false) R.run(1) win = market()
	Menu.close() R.run(0.3)
	check(UI.modalOpen, "the menu closes under the market: the market still holds")
	win.close() R.run(0.3)
	check(not UI.modalOpen and not UI.overlayOpen and menuGui.Enabled == false, "then everything is free")
	-- one key, two windows
	Menu.open(false) R.run(1) win = market()
	key("Backspace") R.run(0.3)
	check(not win.alive and Menu.isOpen(), "one Backspace closes the market, not the menu under it")
	Menu.close() R.run(0.3)

	-- the pump: a late answer (bug 4)
	R.expose.CareClient = "CareClient.drawFuel = drawFuel CareClient.setCall = function(r) call = r end"
	st.OnFoot = {}
	local Care = require("CareClient")
	local st0 = { ok = true, name = "Car", cash = 90000, f = 0.2, tank = 60, fill = 80, electric = false, freeFill = false }
	local n = 0
	R.remote("CareCall", function(what) if what == "fill" then n = n + 1 return { ok = true, paid = 80 } end return st0 end)
	Care.setCall(R.remotes:FindFirstChild("CareCall"))
	Care.drawFuel(st0)
	check(UI.modalOpen and Driving.inputEnabled == false, "the pump holds")
	local fill
	for _, d in ipairs(R.gui:FindFirstChild("CareScreen"):GetDescendants()) do if d:IsA("GuiButton") and d.p.Activated then for _, l in ipairs(d:GetDescendants()) do if l:IsA("TextLabel") and tostring(l.Text):upper():find("FILL UP") then fill = d end end if tostring(d.Text or ""):upper():find("FILL UP") then fill = d end end end
	assert(fill, "no FILL UP")
	fill.Activated:Fire()
	key("Backspace")
	check(not UI.modalOpen and R.gui:FindFirstChild("CareScreen") == nil, "left while it fills")
	Menu.open(false)
	Driving.inputEnabled = false
	R.run(20)
	check(n == 1 and UI.modalOpen and Menu.isOpen() and Driving.inputEnabled == false, "bug 4: the late answer leaves the menu alone")
	Driving.inputEnabled = true
	Menu.close() R.run(0.3)
	Care.drawFuel(st0) fill = nil key("Backspace") Care.drawFuel(st0)
	check(UI.modalOpen, "opened again") key("Backspace") check(not UI.modalOpen, "and left again")

	-- MY CARS while driving: one Backspace (bug 3). driveKey is Driving's own, cut out
	local Cars = require("CarsPage")
	local resets, menus = 0, 0
	Driving.reset = function() resets = resets + 1 end
	local driveKey = require("CutDriveKey")({ UI = UI, Driving = Driving, script = script })
	local function garage() Cars.show({ Cash = 5000, Owned = { "nisun_gtr", "toyoka_ae86" }, Selected = "nisun_gtr" }, { drive = function() end, close = function() menus = menus + 1 end }) end
	for _, order in ipairs({ "before", "after" }) do
		local wire
		if order == "before" then wire = keys:Connect(function(i) driveKey(i.KeyCode) end) end
		garage()
		check(UI.isGarageOpen() and not UI.modalOpen, "MY CARS open")
		if order == "after" then wire = keys:Connect(function(i) driveKey(i.KeyCode) end) end
		resets = 0
		key("Backspace")
		check(resets == 0 and R.gui:FindFirstChild("MyCars", true) == nil and menus == (order == "before" and 1 or 2), "bug 3: Backspace closes MY CARS and the car stays (driving hears it " .. order .. ")")
		R.run(0.2)
		check(not UI.isGarageOpen(), "0.1 s later the keys are back")
		key("Backspace")
		check(resets == 1, "and Backspace on the road still resets")
		wire:Disconnect()
	end
	-- the pump and the market on the road: the press that closes them is no RESET either
	for _, order in ipairs({ "before", "after" }) do
		for _, w in ipairs({ { "the pump", function() Care.drawFuel(st0) end }, { "the market", function() K.window({ name = "ImportNight", title = "NIGHT MARKET", accent = "purple", icon = "bag", foot = { "", "" } }) end } }) do
			R.run(0.5)
			local wire
			if order == "before" then wire = keys:Connect(function(i) driveKey(i.KeyCode) end) end
			w[2]()
			if order == "after" then wire = keys:Connect(function(i) driveKey(i.KeyCode) end) end
			resets = 0
			key("Backspace")
			check(resets == 0 and not UI.modalOpen, "Backspace closes " .. w[1] .. " and the car stays (driving hears it " .. order .. ")")
			R.run(0.3) key("Backspace")
			check(resets == 1, "and the next one resets")
			wire:Disconnect()
		end
	end
	garage() key("Backspace") garage() R.run(0.3)
	check(UI.isGarageOpen(), "closed and opened again within the 0.1 s: open")
	Cars.close() check(not UI.isGarageOpen(), "Cars.close: free at once") Cars.close()
	local Pack = require("PackKit")
	local g = Instance.new("ScreenGui") g.Name = "Goals" g.Parent = R.gui
	local goals = Pack.open(g, "GOALS", function() end)
	resets = 0
	driveKey(Enum.KeyCode.Backspace)
	check(Pack.isUp() and resets == 0, "bug 3: Backspace behind GOALS doesn't reset either")
	g:Destroy()
	driveKey(Enum.KeyCode.Backspace)
	check(resets == 1, "GOALS gone: it does")

	-- PERFORMANCE PARTS opened from Customs, and the car goes away (bug 2). Workshop.open / close and Customs' frame, cut out
	for _, first in ipairs({ "car", "workshop" }) do
		Driving.cameraHold, Driving.menuHold, Driving.workshopOpen, Driving.inputEnabled = false, false, false, true
		local C = require("CutCustoms")({ Driving = Driving, UI = UI, Windows = W })
		local S = require("CutWorkshop")({ Driving = Driving, UI = UI, Windows = W, R = R, player = me })
		C.open()
		S.open("nisun_gtr")
		check(UI.modalOpen and Driving.workshopOpen and Driving.cameraHold, "the workshop over Customs")
		if first == "car" then C.car.Parent = nil end
		C.frame(0.1)
		check(UI.modalOpen and Driving.cameraHold, "the frame under the workshop changes nothing")
		S.close() R.run(0.3)
		if first == "workshop" then
			C.frame(0.1)
			check(UI.modalOpen and Driving.cameraHold and not Driving.inputEnabled, "back in Customs: it still holds")
			C.car.Parent = nil
		end
		C.frame(0.1) R.run(0.3)
		check(not UI.modalOpen and not Driving.cameraHold and Driving.inputEnabled and not Driving.menuHold, "bug 2: the car is gone (" .. first .. " first): driving is free again")
	end
	check(not W.isOpen() and not W.isCovered(), "nobody holds anything at the end")

	-- the start: the profile that never comes, comes late, comes in time (Main.client's own lines, cut out)
	for _, k in ipairs({ { "in time", 3, 0 }, { "late", 200, 90 }, { "never", nil, 90 }, { "failed", 3, 0, true } }) do
		local E = { now = R.now, got = { Cash = 777, Level = 9, Selected = "b", Settings = { Units = "kmh", Lang = "my" } } }
		local L = require("CutData")
		local out
		task.spawn(function() out = L({ UI = UI, Config = require("Config"), arrive = k[2], answer = not k[4] and E.got or nil }) out.at = R.now end)
		R.run(k[3] + 5)
		check(out and math.abs(out.at - E.now - (k[3] == 0 and k[2] or k[3])) < 0.5, "start, " .. k[1] .. ": on after " .. (out and string.format("%.0f s", out.at - E.now) or "?"))
		if out then
			out.settings.Units = out.settings.Units or "mph"
			if k[1] ~= "in time" then check(out.data().Selected ~= "b" and out.data().Cash == require("Config").Economy.StartingCash, "  with the starting values") end
			R.run(130)
			if k[1] == "late" then check(out.data().Cash == 777 and out.settings.Lang == "my" and out.settings.Units == "mph" and UI.getCash() == 777, "  then the real ones; what he changed meanwhile stays") end
		end
	end

	print(checks .. " checks, " .. bad .. " wrong")
	os.exit(bad == 0 and 0 or 1)
end

dofile = function(p)
	if tostring(p):find("scenes%.lua$") then return scenes end
	return real(p)
end
real(arg[0])
