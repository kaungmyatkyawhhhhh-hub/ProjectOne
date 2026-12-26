-- scenes.lua: the moments preview.lua draws
return function(R, page, PHONE)
	local me = R.player
	me:SetAttribute("StoreUnseen", 2)
	local answers = {
		goals = { done = 12, total = 33, next = { text = "Get a medal at a speed trap", have = 0, need = 1, cash = 1200 }, path = {}, tasks = {}, streak = { day = 3, readyIn = 0, rewards = { 4000, 8000, 12000, 16000, 20000, 25000, "car" } } },
		rewards = { ready = 2, gifts = { nextPlayIn = 200 }, daily = { day = 3, rewards = { "$1,000", "$2,000", "$3,000", "$4,000", "$5,000", "$6,000", "FREE CAR" }, readyIn = 0 } },
	}
	answers.goals.tasksIn = 30000
	answers.goals.tasks = {
		{ id = "miles", text = "Drive 10 miles", have = 4, need = 10, cash = 5000, xp = 150 },
		{ id = "traps", text = "Get 3 speed trap medals", have = 1, need = 3, cash = 6000, xp = 150 },
		{ id = "races", text = "Finish 2 races", have = 2, need = 2, cash = 6000, xp = 150, done = true },
	}
	-- (photos that have no Roblox id yet: our own files)
	local menuArt = require("ShopItems").ART
	for k, f in pairs({ garage = "garage_space", blueprints = "blueprints", house_keys = "house_keys", for_sale = "for_sale", trophy = "trophy", speed_camera = "speed_camera", odometer = "odometer" }) do
		if not menuArt[k] or k == "garage" and menuArt[k] == "rbxassetid://85966217791168" then menuArt[k] = "shop:" .. f end
	end
	R.remote("GoalsCall", function() return answers.goals end)
	R.remote("RewardsCall", function() return answers.rewards end)
	R.remote("RewardCall", function() return answers.rewards end)
	local job = { job = "taxi", rank = 2, title = "Driver", into = 40, span = 100, onDuty = true, payIn = 95, paycheck = 2400, jobs = {} }
	R.remote("JobCall", function() return job end)
	R.remote("OfferCall", function() return {} end)
	R.remote("GuideCall", function() return {} end)
	for _, n in ipairs({ "GoalsPush", "RewardsPush", "RewardPush", "JobPush", "OfferPush", "GuidePush" }) do R.remote(n) end
	local Config = require("Config")
	Config.activeMap = function() return "Yangon" end
	local UI = require("UI")
	-- (the map is drawn by Minimap.lua from the real city: here a plain disc at its place)
	local Pack = require("PackKit")
	local mm = Instance.new("ScreenGui")
	mm.Name, mm.IgnoreGuiInset, mm.DisplayOrder = "Minimap", true, 9
	mm.Parent = R.gui
	UI.init()
	local mk = Pack.scaleNow()
	local map = PHONE and { size = 96 * mk, right = 14 * mk, top = 14 * mk } or { size = 218 * mk, right = 36 * mk, top = 36 * mk } -- (Minimap.lua layout)
	mm:SetAttribute("Bottom", map.top + map.size)
	local disc = Pack.new("Frame", { Name = "Disc", BackgroundColor3 = Color3.fromRGB(16, 20, 28), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -map.right, 0, map.top), Size = UDim2.fromOffset(map.size, map.size), Parent = mm })
	Pack.new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = disc })
	Pack.piece("rim", nil, { Size = UDim2.fromScale(1, 1), Parent = disc })
	UI.showHud(true)
	UI.setCash(50011100, true)
	UI.setProgress(61, 610, 1000)
	UI.setStreak(3, "$12,000", 0)
	UI.setOnFoot(false)
	UI.setSpeedoCar(7.6, false)
	UI.setIndicators({ ignition = true, engine = true, manual = false, park = false, tc = true, lights = true })
	UI.setCameraLabel("Chase")
	local ok, Goals = pcall(require, "GoalsClient")
	if ok then Goals.init() else print("goals: " .. tostring(Goals)) end
	local ok2, Rew = pcall(require, "RewardsClient")
	if ok2 then Rew.init() else print("rewards: " .. tostring(Rew)) end
	local ok3, Jobs = pcall(require, "JobsClient")
	if ok3 then Jobs.init() else print("jobs: " .. tostring(Jobs)) end
	UI.setFuel(0.7, false)
	UI.setCarHud({ letter = "R", pi = 874, level = 7, xp = 30, need = 100 })
	UI.setAction("GET OUT", "F")
	local function speed(mph, gear, rpm, t) for _ = 1, math.floor(t / 0.1) do UI.setSpeed(mph, mph / 200, gear, rpm, false, false) R.run(0.1) end end
	-- parked
	R.driving = true
	speed(0, "N", 0.1, 2)
	page("parked")
	-- driving
	speed(72, "4", 0.52 * 9 / 7.6, 2)
	page("driving")
	if UI.showNitroButton then UI.showNitroButton(true) end
	if UI.showShiftPaddles then UI.showShiftPaddles(true) end
	UI.setFuel(0.12, false)
	UI.setCruise(60, false)
	UI.setCheckEngine(1)
	UI.setBlink(true, true)
	UI.setCombo(4)
	for _ = 1, 10 do UI.setSpeed(148, 0.7, "6", 1.02, false, true) R.run(0.1) end
	page("busy")
	UI.setFuel(0.7, false)
	UI.setCruise(nil)
	UI.setCheckEngine(0)
	UI.setBlink(false, false)
	UI.showShiftPaddles(false)
	-- on foot
	R.driving = false
	UI.setOnFoot(true)
	UI.setAction("GET IN", "F")
	R.run(5)
	page("foot")
	-- a job with the shift question, then the offers
	job.ask = true
	R.push("JobPush", { kind = "state", state = job })
	R.run(1)
	page("shift")
	job.ask = false
	R.push("JobPush", { kind = "state", state = job })
	R.run(1)
	R.expose.ShopItems = "ShopItems.t = add"
	local ok4, Offers = pcall(require, "OffersClient")
	if ok4 then
		Offers.showStarter()
		R.run(1)
		page("starter")
		local c = UI.screen():FindFirstChild("HUD"):FindFirstChild("StarterOffer")
		if c then c:Destroy() end
	else print("offers: " .. tostring(Offers)) end
	UI.toast("Radio off", Color3.fromRGB(255, 201, 63))
	UI.popup("CLOSE PASS", 1200, Color3.fromRGB(98, 232, 146))
	R.run(0.4)
	page("toast")
	R.run(4)
	-- guns and robberies (26 Dec): the crate, the gun's tile with FIRE, the lock's card, the pay card
	do
		local keep, page0, foot = R.stubs.Driving, UI.setOnFoot, nil
		R.expose.GunsClient = "GunsClient.t = { crate = crate, show = function(id, car) build() paintTile() tile.Parent.Visible = not car fireHolder.Visible = true placeFire() tilePic.Image = G.Guns[id].icon or '' tileWord.Text = '9' end, hide = function() tile.Parent:Destroy() fireHolder:Destroy() end }"
		R.stubs.OnFoot = R.stubs.OnFoot or R.stubs.Traffic
		local okC, Cards = pcall(require, "RobCards")
		local okN, Guns = pcall(require, "GunsClient")
		if not okC or not okN then print("guns: " .. tostring(Cards) .. " " .. tostring(Guns)) else
			local function try(name, fn) local ok, why = pcall(fn) if not ok then print("guns " .. name .. ": " .. tostring(why)) end R.run(0.9) page(name) end
			UI.setOnFoot(true)
			UI.setAction("GET IN", "F")
			try("gun_foot", function() Guns.t.show("kite") end)
			pcall(Guns.t.hide)
			-- (26 Dec, night) the hand games, each in the middle of it
			do
				local H, clock = require("HandData"), 0
				local before = workspace.p.GetServerTimeNow
				workspace.p.GetServerTimeNow = function() return clock end
				R.expose.HandGames = "HandGames.t = function(dt) frame(dt) return g end HandGames.off = close"
				local okH, Hand = pcall(require, "HandGames")
				local call = { InvokeServer = function() return "good" end }
				local ch = { FindFirstChildOfClass = function() return { Health = 100, MoveDirection = Vector3.new(0, 0, 0) } end, FindFirstChild = function() return { Position = Vector3.new(0, 3, 8) } end, GetDescendants = function() return {} end }
				local was = R.player.p.Character
				R.player.p.Character = ch
				local function hand(what, k, narrow, at, fn)
					local row = H.Kinds[what]
					local p = H.new(what, Random.new(), k, narrow, 3)
					clock = 0
					Hand.start({ what = what, game = row.game, k = k, n = row.steps, t0 = 0, p = p, at = Vector3.new(0, 3, 0) }, call)
					local g
					for i = 1, math.floor(at * 30) do clock = i / 30 g = Hand.t(1 / 30) if fn then fn(g, clock, i) end end
					g = Hand.t(0) or g
				end
				if not okH then print("hands: " .. tostring(Hand)) else
					try("hand_catch", function() hand("atm", 1, 1, 4.2, function(g, t) if t < 2.6 then for i, n in ipairs(g.p.notes) do if not n.red and not g.gone[i] and g.notes[i] and t > n.t + 0.5 then g.game.take(g, i) end end end end) end)
					pcall(Hand.off)
					try("hand_dial", function() hand("vault", 2, 1, 1.5, function(g, t, i) g.game.down(g, Vector2.new(math.sin(-math.rad(i * g.p.turn / 44)) * 90, -math.cos(math.rad(i * g.p.turn / 44)) * 90) + g.off) end) end)
					pcall(Hand.off)
					try("hand_grab", function() hand("cart", 1, 1, 0.9, function(g, t, i) if i % 4 == 0 then g.game.down(g) end if t > 0.8 then g.p.looks = { { 0.3, 9 } } end end) end)
					pcall(Hand.off)
					try("hand_scoop", function() hand("scoop", 1, 1, 0.5, function(g, t, i) if i % 5 == 0 then g.game.down(g) end end) end)
					pcall(Hand.off)
					try("hand_cut", function() hand("case", 1, 0.7, 1, function(g, t, i) local a = i * 7 local s = math.rad(g.p.from + g.p.dir * a) g.game.down(g, g.off + Vector2.new(math.sin(s), -math.cos(s)) * (H.radius(g.p, a) * g.R)) end) end)
					pcall(Hand.off)
					try("hand_dome", function() hand("dome", 1, 1, 0.4) end)
					pcall(Hand.off)
				end
				workspace.p.GetServerTimeNow, R.player.p.Character = before, was
			end
			UI.setOnFoot(false)
			UI.setAction("GET OUT", "F")
			R.driving = true try("gun_car", function() Guns.t.show("monsoon", true) end) R.driving = false
			pcall(Guns.t.hide)
			try("gun_paid", function() Cards.pay("BAG DELIVERED", { { "The bag", 8200 }, { "Crashes", -410 }, { "Police hits", -300 }, { "Too slow", -250 }, { "Streak x1.2", 1448 } }, 8688, { words = "NEXT x1.3: ATM, Kabar Aye Pagoda Road", go = function() end }) end)
			local card = UI.screen():FindFirstChild("PayCard")
			if card then card:Destroy() end
			UI.setOnFoot(true)
			try("gun_crate", function() Guns.t.crate({ own = { kite = true } }) end)
			for _, c in ipairs(UI.screen():GetChildren()) do if c:FindFirstChild("Take", true) then c:Destroy() end end
			UI.setOnFoot(false)
		end
	end
	-- the run card and the big count, the guide's hint, the stars and the catch bar
	R.stubs.Activities, R.stubs.Police, R.stubs.MainMenu = nil, nil, R.stubs.Traffic
	R.stubs.MainMenu.isOpen = function() return false end
	R.expose.Activities = "Activities.t = function(a, b, c) buildHud() cardTitle.Text, cardTime.Text, cardSub.Text = a, b, c showCard() flashBig('GO!', Color3.fromRGB(98, 232, 146), 1) end"
	R.expose.Police = "Police.t = function(n) buildHud() setStars(n, false) bustBar.Visible = true local _, f = next(bustFills) f[1].Visible = true f[2].Size = UDim2.fromScale(0.4, 1) bustText.Text = 'BUSTED IN 3' chaseLabel.Text = '0:42' chaseLabel.Visible = true end"
	R.expose.Guide = "Guide.t = function(text, low) show(text, Vector3.new(0, 0, 100), nil, low) end"
	R.driving = true
	UI.setOnFoot(false)
	UI.setAction("GET OUT", "F")
	speed(0, "N", 0.1, 2)
	local ok5, Guide = pcall(require, "Guide")
	if ok5 then ok5, Guide = pcall(function() Guide.t("test") return Guide end) end -- (26 Dec: the Guide has no `show` any more)
	if ok5 then Guide.t("Drive to the green beam to pick up a parcel (420 m)") R.run(0.5) page("guide") else print("guide: " .. tostring(Guide)) end
	speed(72, "4", 0.52 * 9 / 7.6, 2)
	if ok5 then Guide.t("Deliver the parcel to Myanmar Plaza (1.2 km)") end
	local ok6, Act = pcall(require, "Activities")
	if ok6 then Act.t("DELIVERY · Myanmar Plaza", "1:24.36", "$2,450 on time") else print("activities: " .. tostring(Act)) end
	R.run(0.2)
	page("run")
	if ok6 then R.gui:FindFirstChild("ActivitiesHUD").Enabled = false end
	if ok5 then UI.screen():FindFirstChild("GuideHint").Visible = false end
	local ok7, Pol = pcall(require, "Police")
	if ok7 then UI.chaseOn = true Pol.t(3) R.run(0.2) page("stars") R.gui:FindFirstChild("PoliceHUD").Enabled = false else print("police: " .. tostring(Pol)) end
	UI.chaseOn = false
	R.driving = false
	-- the main menu: its front, every window, the shop with and without car pictures
	local hud = UI.screen()
	local st = R.stubs
	st.MainMenu = nil
	st.LowEnd = { on = false, mode = "Auto", changed = function() end, setMode = function() end, applyWorld = function() end }
	st.DayCycle = { hour = function() return 17.3 end, holdMenu = function() end }
	st.Weather = { isRaining = function() return false end }
	st.WorldFx = { defaultQuality = function() return "Medium" end, setQuality = function() end, qualityScale = function() return 1 end }
	st.CarUpgrades = { isOpen = function() return false end }
	st.CrateShopUI = { allowed = function() return true end, open = function() print("   crates") end }
	st.CrateOpening = { preload = function() end }
	st.HousingClient = { openMenu = function() end, openCatalog = function() end }
	st.Minimap = { drawWhole = function() end, sharpen = function() end, fitScale = function() return 0.02 end, isVisible = function() return true end, setVisible = function() end, setCorner = function() end, setWaypoint = function() end, exploredPct = function() return 12 end, getWaypoint = function() end, liveEvents = function() return {} end, on = true, corner = true }
	local spots = {}
	for i, s in ipairs({ { "dealership", "Rider Auto" }, { "customs", "Optima Werkz" }, { "bank", "CB Bank" }, { "hotel", "Novotel Yangon Max" }, { "race", "Kabar Aye Sprint" }, { "delivery", "Delivery dispatch" }, { "fuel", "Fuel station" }, { "gems", "Gem Museum" } }) do
		spots[i] = { id = s[1], name = s[2], icon = s[1], info = "Buy new cars, test drive them", cf = { Position = Vector3.new(34500 + math.sin(i * 2.3) * 1500, 10, 31000 + math.cos(i * 1.7) * 900) } }
	end
	st.TravelSpots = { list = function() return spots end, INFO = { home = "Your own house" } }
	st.IsleLayout = { lots = function() return {} end }
	st.Audio.setMusicLevel, st.Audio.setSfxLevel = function() end, function() end
	st.Driving.cameraMode, st.Driving.getModel, st.Driving.units = "Chase", function() return nil end, "mph"
	st.Driving.camFx.speed = 1
	R.services.Lighting.ClockTime = 17.3
	R.price = function(id) return ({ [2094087139] = 399, [2094033148] = 299, [2094591074] = 249, [3733093451] = 149, [3733093637] = 99 })[id] end
	R.remote("TrackPush", function() end)
	R.remote("OfferCall", function() return true end)
	R.remote("GiftCall", function() return { ok = true } end)
	R.remote("ChallengeBoard", function()
		local t = { speed = {}, drift = {}, mine = { speed = 187, drift = 3200, air = 2.4 } }
		for i = 1, 10 do t.speed[i] = { name = "Player_" .. i * 317, value = 260 - i * 7 } t.drift[i] = { name = "DriftKing" .. i, value = 9000 - i * 420 } end
		return t
	end)
	-- (the job photos before they have an id)
	local art = require("ShopItems").ART
	for k, f in pairs({ job_delivery = "job_delivery", job_taxi = "job_taxi", job_police = "job_police", job_tea = "job_tea", menu_garage = "menu_garage", menu_house = "menu_house", crate = "wheel_crate" }) do
		if art[k] == "" then art[k] = "shop:" .. f end
	end
	local Main = require("MainMenu")
	local save = { Owned = { "kio_ev6", "nisun_gtr" }, Selected = "nisun_gtr", Claimed = true, Cash = 50011100 }
	Main.init({ getData = function() return save end, refresh = function() end, drive = function(id) print("   drive " .. tostring(id)) end, travel = function() return { ok = false, message = "Lose the police first" } end, claim = function() return { ok = true } end, settings = {}, saveSettings = function() end, openGoals = function() end, openPhoto = function() end, openCars = function() print("   cars") end })
	-- (test doors: press a button of the open menu by its path)
	local function menuGui() return R.gui:FindFirstChild("MainMenu") end
	local function push(name) local b = assert(menuGui():FindFirstChild(name, true), "no button " .. name) b.Activated:Fire() R.run(0.6) return b end
	if ok then
		Goals.open("daily") R.run(1.2) page("goals_daily")
		Goals.open() R.run(0.6) -- (again = shut)
	end
	UI.setBadge("Shop", 3)
	Main.open(false)
	R.run(1)
	page("menu_front")
	assert(not hud.Enabled, "the HUD stays on under the menu")
	push("More") page("menu_more")
	push("Leaderboard") page("menu_board")
	push("Close") assert(menuGui():FindFirstChild("Chauffeur", true), "the board's X goes back to MORE")
	push("Close") assert(menuGui():FindFirstChild("DRIVE", true).Parent.Parent.Visible, "MORE's X goes to the front")
	push("JOBS") page("menu_jobs")
	R.services.UserInputService.InputBegan:Fire({ KeyCode = Enum.KeyCode.E, UserInputType = Enum.UserInputType.Keyboard }, false)
	R.run(0.6) page("menu_houses")
	push("Close")
	push("Map") page("menu_map") menuGui():FindFirstChild("Symbols", true):GetChildren()[4].Activated:Fire() R.run(0.4) page("menu_place")
	push("Close")
	push("Settings") page("menu_set1")
	for i, c in ipairs({ "GRAPHICS", "WEATHER", "CAMERA", "DRIVING", "SOUND" }) do push(c) page("menu_set" .. i + 1) end
	push("Close")
	push("SHOP") R.run(1) page("menu_shop")
	push("Close")
	-- everything on sale (ids of our own, Robux as planned), slid along; then some of it owned; a gift
	local Items, Goods = require("ShopItems"), require("Shop")
	local goodsOf -- (the shop's own list, read out of ShopItems.of)
	for i = 1, 10 do
		local name, v = debug.getupvalue(Items.of, i)
		if name == "items" then goodsOf = v end
	end
	local n, plan = 0, { cash1 = 49, cash2 = 149, cash3 = 399, cash4 = 799, cash5 = 1699, boost = 25, passes3 = 699, launch = 399, gift_cash2x = 399, gift_doublepay = 199, gift_vip = 249 }
	local real = R.price
	local paid = { [2094087139] = 399, [2094033148] = 249, [2094591074] = 199, [3733093451] = 49, [3733093637] = 49 }
	R.price = function(id) return paid[id] or real(id) end
	local names = { boost = "2x Cash, 1 hour", passes3 = "ALL 3 PASSES", launch = "LAUNCH EDITION", gift_cash2x = "2x Cash", gift_doublepay = "Double Pay", gift_vip = "VIP" }
	local cashOf = {}
	for _, p in ipairs(Goods.Cash) do cashOf[p.key] = p.cash end
	for key, price in pairs(plan) do
		n = n + 1
		paid[n] = price
		goodsOf[key] = { key = key, id = n, kind = "Product", name = names[key] or "", cash = cashOf[key], pass = key:sub(1, 5) == "gift_" and Items.PASS[key:sub(6)] or nil }
	end
	Goods.Launch.id = 99
	for _, p in ipairs(Goods.Cash) do p.id = 200 end
	for k, f in pairs({ starter = "starter3", cash2x = "cash2x", doublepay = "doublepay", vip = "vip", passes3 = "passes3", launch = "launch", boost = "boost", cash1 = "cash_4", cash2 = "cash_13", cash3 = "cash_38", cash4 = "cash_80", cash5 = "cash_180" }) do
		require("MenuShop").ART[k] = "shop:" .. f
	end
	push("SHOP") R.run(1) page("menu_shopall")
	local function slid(to, name)
		local b = menuGui():FindFirstChild("Tab_" .. to, true)
		if b then b.Activated:Fire() R.run(0.6) page(name) else print("no tab " .. to) end
	end
	slid("CARS", "menu_shopcars") slid("CASH", "menu_shopcash") slid("EXTRAS", "menu_shopextras")
	push("Gift_cash2x") page("menu_gift")
	push("Close")
	local alone = R.services.Players.GetPlayers
	R.services.Players.GetPlayers = function()
		local list = { me }
		for i, n in ipairs({ "MinKhant", "su_su99", "TheRealKoAung2015", "Thiri", "zaw", "NayLinnOoGaming", "Phyo", "kyaw_kyaw", "Hnin" }) do table.insert(list, { UserId = 100 + i, DisplayName = n, Name = n }) end
		return list
	end
	push("Gift_cash2x") R.run(0.6) page("menu_giftlist")
	R.services.Players.GetPlayers = alone
	push("Close") assert(menuGui():FindFirstChild("Tab_CASH", true), "the gift window's X goes back to the shop")
	push("Close")
	me:SetAttribute("Vip", true)
	me:SetAttribute("BayRoom", true)
	push("SHOP") R.run(1) page("menu_shopvip")
	push("Close")
	-- BUY without the cash for it: the first time, then with the Robux way beside it (a pack; the Starter Pack; a garage space)
	local okS, Short = pcall(require, "ShortCash")
	if okS then
		local realCash = UI.getCash
		UI.getCash = function() return 60000 end
		local wish = { kind = "Car", item = "toyoka_ae86", name = "Apex AE86", price = 110000, car = "toyoka_ae86" }
		Short.preview(wish, false) R.run(1) page("menu_shopshort1") Short.close() R.run(0.4)
		Short.preview(wish, true) R.run(1) page("menu_shopshort2") Short.close() R.run(0.4)
		Short.preview({ kind = "Part", item = "engine", name = "ENGINE", price = 150000, icon = "block" }, true) R.run(1) page("menu_shopshort3") Short.close() R.run(0.4)
		me:SetAttribute("BayRoom", true)
		Short.preview({ kind = "House", item = "bay", name = "GARAGE 2 → 3", price = 90000, sign = "garage", instead = "garage" }, true) R.run(1) page("menu_shopshort4") Short.close() R.run(0.4)
		UI.getCash = realCash
	else print("short: " .. tostring(Short)) end
	me:SetAttribute("Cash2x", true) me:SetAttribute("DoublePay", true) me:SetAttribute("StarterPack", true) me:SetAttribute("Launch", true)
	push("SHOP") R.run(1) page("menu_shopowned")
	push("Close")
	me:SetAttribute("Cash2x", nil) me:SetAttribute("DoublePay", nil) me:SetAttribute("StarterPack", nil) me:SetAttribute("Launch", nil)
	push("DRIVE")
	assert(not Main.isOpen() and hud.Enabled and #menuGui():GetChildren()[1]:GetChildren() == 0, "closed: nothing left")
	Main.open(false) Main.show("STORE") R.run(0.6)
	push("Close") assert(not Main.isOpen(), "the shop from the HUD's tile closes the menu")
	-- the crates, the odds, what a crate gave, the dealer's Night Market
	local realShop = st.CrateShopUI
	st.CrateShopUI = nil
	st.CrateOpening = nil
	st.Audio.whoosh = function() end
	local crateState = { ok = true, cash = 24500000, pity = { Premium = { Legendary = 3 } }, waiting = {}, spot = Vector3.new(0, 0, 0), sky = { left = {}, full = { Epic = true } } }
	crateState.pity.Skyfreight = { Legendary = 4, Hypercar = 31 }
	for id, c in pairs(require("Cars").ById) do local r = c.Rarity if require("SkyfreightRules").odds[r] and c.Source == "Import" then crateState.sky.left[r] = crateState.sky.left[r] or {} table.insert(crateState.sky.left[r], id) end end
	local ten = {}
	for r, list in pairs(crateState.sky.left) do table.sort(list) for i = 1, math.min(3, #list) do ten[#ten + 1] = { id = list[i], r = r, new = i ~= 2, back = i == 2 and 1225000 or nil } end end
	table.sort(ten, function(a, b) return a.id < b.id end)
	while #ten > 10 do table.remove(ten) end
	R.remote("CrateCall", function(what, a)
		if what == "seen" then crateState.unseen = nil
		elseif what == "open" and a.count == 10 then crateState.unseen = { crate = "Premium", list = ten } return { ok = true, state = crateState }
		elseif what == "open" then crateState.unseen = { crate = "Premium", list = { { id = "nisun_gtr", r = "Epic", new = true }, { id = "toyoka_ae86", r = "Common", new = false, back = 33000 } } } return { ok = true, state = crateState } end
		return crateState
	end)
	R.remote("CratePush") R.remote("NightPush")
	UI.setCash(24500000, true)
	local Crates = require("CrateShopUI")
	Crates.open(nil)
	R.run(1) page("market_crates")
	local function word(gui, w)
		for _, d in ipairs(R.gui:FindFirstChild(gui):GetDescendants()) do if d.ClassName == "TextLabel" and d.Text == w then return d.Parent end end
		error("no " .. w)
	end
	word("ImportCrates", "%").Activated:Fire() R.run(1) page("market_odds")
	R.services.UserInputService.InputBegan:Fire({ KeyCode = Enum.KeyCode.Escape }, false) R.run(0.2)
	local K = require("MarketKit")
	K.calm = function() return true end
	word("ImportCrates", "$750,000").Activated:Fire() R.run(1) page("market_result")
	R.services.UserInputService.InputBegan:Fire({ KeyCode = Enum.KeyCode.Escape }, false) R.run(0.3)
	word("ImportCrates", "$7.5M").Activated:Fire() R.run(1) page("market_ten")
	R.services.UserInputService.InputBegan:Fire({ KeyCode = Enum.KeyCode.Escape }, false) R.run(0.3)
	R.services.UserInputService.InputBegan:Fire({ KeyCode = Enum.KeyCode.Escape }, false) R.run(0.3)
	assert(not Crates.isOpen(), "the crates did not close")
	st.PartArt = setmetatable({}, { __index = function() return "ui_part" end })
	local nightState = { ok = true, cash = 24500000, block = 1, n = 1, ends = workspace:GetServerTimeNow() + 8045, plateReady = true, offers = {
		car = { id = "nisun_gtr", price = 414000, old = 460000, left = 1 }, plate = { id = "8F-8899", price = 279000, old = 310000, left = 1 },
		wheels = { id = "wheels_forged", price = 85500, old = 95000, left = 0 }, part = { id = "ecu_flame", price = 225000, old = 250000, left = 2 } } }
	local PD = require("PartData")
	if not PD.Parts.wheels_forged then for id, d in pairs(PD.Parts) do if d.slot == "wheels" then nightState.offers.wheels.id = id elseif d.slot == "ecu" then nightState.offers.part.id = id end end end
	R.remote("NightCall", function() return nightState end)
	local okN, whyN = pcall(function() require("NightMarketUI").open(nil) end)
	if not okN then print("night: " .. tostring(whyN)) end
	R.run(1.2) page("market_night")
	R.services.UserInputService.InputBegan:Fire({ KeyCode = Enum.KeyCode.Escape }, false) R.run(0.3)
	st.CrateShopUI = realShop
	-- a new player
	save = { Owned = {}, Claimed = false, Cash = 0 }
	UI.showHud(false)
	Main.open(true)
	R.run(1)
	page("menu_claim")
	push("nisun_350z") page("menu_claimed")
	push("Close") page("menu_newfront")
	Main.close()
	-- MY CARS with its way to the dealer (the car itself is not drawn: no 3D here)
	UI.showHud(false)
	UI.onUpgrade = function() end
	UI.carInfo = function(id) return { level = id == "nisun_gtr" and 7 or 2, cp = id == "nisun_gtr" and 3 or 0, parts = {} } end
	local okG, whyG = pcall(UI.openGarage, { Cash = 50011100, Owned = { "kio_ev6", "nisun_gtr", "toyoka_ae86", "lambrini_svj", "nisun_350z", "bnw_m5_e60", "bugotti_chiron_supersport", "bentz_g63" }, Selected = "nisun_gtr", Level = 61 }, { buyCars = function() end, close = function() end })
	if not okG then print("garage: " .. tostring(whyG)) end
	R.run(0.6) page("menu_garage")
	if os.getenv("GAMELANG") == "my" then
		-- (whole sentences the pages join from pieces: each must come out in Burmese)
		local tr = require("Strings").tr
		for _, s in ipairs({ "$100 a minute + pay per task", "$200 a minute at the post", "$200 a minute (Double Pay)", "You quit: Taxi", "Tea Shop: follow the gold waypoint to Shwe Lahpet Tea Shop, Inya Lake. You're paid while you stand at your post", "Taxi: you're on the job. Tap GET TAXI for your vehicle", "Delivery: you're on the job. Follow the gold ring", "TAXI: only you can drive it. It goes when you quit", "2 owned: Villa, Loft", "None yet  ·  open the catalogue", "Low tier  ·  Inya Lake\nLot 4", "You own the Horizon Z33: pick another", "2x Cash: you own it", "Waypoint: CB Bank (on your map)", "Drive your car out first", "Can't travel right now", "Try again", "Catch wanted players: red stars on the map", "Couldn't get you home", "2.3 km away", "Lose the police first" }) do
			if tr(s) == s then print("   no Burmese: " .. s) end
		end
	end
end
