-- test_menu.lua: the real menu (MainMenu, MenuPages, SidePage, PackKit) from the loading screen to the tap, see test_round.py. It borrows
-- tools/ui_pack/preview.lua (the real modules on the fake Roblox) and puts its own scenes in. arg: 1 = converted files, 2 = preview.lua, 3 = a folder
local bad, checks = 0, 0
local function check(ok, what) checks = checks + 1 if not ok then bad = bad + 1 print("FAIL  " .. what) end end
local real = dofile
arg = { [0] = arg[2], arg[1], arg[3], "nothing" }

local function scenes(R)
	local st, me = R.stubs, R.player
	for _, n in ipairs({ "GoalsCall", "RewardsCall", "RewardCall", "JobCall", "OfferCall", "GiftCall", "ChallengeBoard" }) do R.remote(n, function() return {} end) end
	local Config = require("Config")
	Config.activeMap = function() return "Yangon" end
	st.LowEnd = { on = false, mode = "Auto", changed = function() end, setMode = function() end, applyWorld = function() end }
	st.DayCycle = { hour = function() return 17.3 end, holdMenu = function() end }
	st.Weather = { isRaining = function() return false end }
	st.CarUpgrades = { isOpen = function() return false end }
	st.TravelSpots = { list = function() return {} end, INFO = {} }
	st.IsleLayout = { lots = function() return {} end }
	st.SoundPlay = { has = function() return false end, play = function() end }
	local heard = {}
	st.Audio.play = function(k) heard[#heard + 1] = k return Instance.new("Sound") end
	local UI = require("UI")
	UI.init()
	UI.showHud(true)
	local Main = require("MainMenu")
	local save, did = nil, {}
	local settings = {}
	Main.init({ getData = function() return save end, refresh = function() end, drive = function(id) did[#did + 1] = "drive " .. id end, travel = function() end, claim = function(id) save.Claimed, save.Selected = true, id did[#did + 1] = "claim " .. id return { ok = true } end,
		settings = settings, saveSettings = function() end, openGoals = function() end, openPhoto = function() end, side = function(s, quiet) did[#did + 1] = "side " .. s .. (quiet and " (told)" or "") end })
	local function gui() return R.gui:FindFirstChild("MainMenu") end
	local function has(name) return gui():FindFirstChild(name, true) end
	local function push(name) local b = has(name) check(b, "a button " .. name) if b then b.Activated:Fire() R.run(0.8) end end
	local function key(k) R.services.UserInputService.InputBegan:Fire({ KeyCode = k, UserInputType = Enum.UserInputType.Keyboard }, false) R.run(0.4) end
	local function begin(claimed, lang, on)
		Main.close()
		R.run(0.5)
		Config.SideStart = on
		save, settings.Lang, did, heard = { Owned = { nisun_gtr = true }, Selected = "nisun_gtr", Claimed = claimed, Cash = 5000 }, lang, {}, {}
		Main.open(true)
		R.run(1)
	end
	local function sides() return has("police") and has("out") and has("drive") end

	begin(false, nil, true)
	check(has("en") and not sides(), "new: the language first")
	push("en")
	check(sides() and not has("en"), "new: then the sides")
	key(Enum.KeyCode.Backspace) key(Enum.KeyCode.Escape)
	check(sides(), "new: no way round it")
	for _, b in ipairs({ "out", "police" }) do
		local c = has(b)
		check(c.AbsoluteSize.X > 200 and c.AbsoluteSize.Y > 150, b .. ": a big card on a small phone, " .. math.floor(c.AbsoluteSize.X) .. " x " .. math.floor(c.AbsoluteSize.Y))
	end
	check(has("drive").AbsoluteSize.Y >= 44, "just drive: high enough for a thumb, " .. math.floor(has("drive").AbsoluteSize.Y))
	local big = 0
	for _, d in ipairs(gui():GetDescendants()) do if d:IsA("TextLabel") and d.TextSize > big then big = d.TextSize end end
	check(big <= 60, "no words over 60 px, got " .. big)
	local out = has("out")
	out.Activated:Fire() out.Activated:Fire() has("police").Activated:Fire()
	R.run(1)
	check(#did == 1 and did[1] == "side out" and #heard == 1, "new, break out: one tap counts once, one sound, no car pick: " .. table.concat(did, ", "))

	begin(false, "en", true)
	push("police")
	check(#did == 1 and did[1] == "side police", "new, police: " .. table.concat(did, ", "))
	begin(false, "en", true)
	push("drive")
	check(did[1] == "side drive (told)" and has("nisun_350z"), "new, just drive: told the server, then the pick of three")
	push("nisun_350z")
	check(did[2] == "claim nisun_350z" and did[3] == "drive nisun_350z" and not Main.isOpen(), "new, just drive: one tap and he drives")

	begin(true, "en", true)
	check(has("DRIVE") and not sides(), "returning: the menu he knows")
	push("DRIVE")
	check(sides() and has("Close"), "returning: DRIVE opens the sides, with an X")
	push("Close")
	check(not sides() and has("DRIVE"), "returning: the X goes back to the menu")
	push("DRIVE") push("drive")
	check(did[1] == "side drive (told)" and did[2] == "drive nisun_gtr" and not Main.isOpen(), "returning, just drive: his car as before")
	begin(true, "en", true)
	push("DRIVE") push("out")
	check(#did == 1 and did[1] == "side out", "returning, break out")

	-- in the game: Menu > More > Change side; DRIVE goes back to driving
	R.driving = true
	Main.close() Main.open(false) R.run(0.6)
	push("More") push("Change side")
	check(sides() and has("Pick").Parent.Name == "drive", "in the game: the side he plays is marked")
	push("drive")
	check(#did == 1 and not Main.isOpen(), "in the game: his own side = back to the road, nothing asked")
	Main.open(false) R.run(0.6)
	push("More") push("Change side") push("Close")
	check(has("Chauffeur"), "in the game: the X goes back to MORE")
	push("Change side") push("police")
	check(did[2] == "side police", "in the game: to the police")
	Main.close() Main.open(false) R.run(0.6)
	push("DRIVE")
	check(not Main.isOpen() and #did == 2, "in the game: DRIVE closes the menu")
	R.driving = false

	begin(false, nil, false)
	push("en")
	check(has("nisun_350z") and not sides(), "switch off, new: language, then the pick of three")
	begin(true, "en", false)
	push("More")
	check(not has("Change side") and has("Chauffeur"), "switch off: MORE as before")
	push("Close") push("DRIVE")
	check(#did == 1 and did[1] == "drive nisun_gtr", "switch off, returning: DRIVE drives")
	print(string.format("menu: %d checks, %d wrong", checks, bad))
	os.exit(bad == 0 and 0 or 1)
end
dofile = function(p) if p:find("scenes%.lua$") then return scenes end return real(p) end
real(arg[0])
