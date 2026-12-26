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

	-- the car jobs (client/CarJobsClient.lua): the message, the tile, the lock, the pay card
	do
		local Cfg = require("Config")
		Cfg.CarJobs = { On = true }
		R.stubs.YangonStreetLife = R.stubs.Traffic
		R.stubs.OnFoot = R.stubs.Traffic
		R.remote("CarJobCall", function(what) return what ~= "no" and "good" or true end)
		R.remote("CarJobPush")
		R.stubs.Driving = setmetatable({ getSpeed = function() return 0 end, getModel = function() return nil end, isDriving = function() return R.driving end, getRoot = function() return nil end }, { __index = R.stubs.Driving })
		local CJ = require("CarJobsClient")
		CJ.init()
		local a = { id = "bnw_330i_g20", paint = 1, half = "5T-16", pay = 2200 }
		local b = { id = "nisun_r34", paint = 4, half = "8K-90", pay = 2800 }
		local t = function() return workspace:GetServerTimeNow() end
		R.driving = true UI.setOnFoot(false) UI.setAction("GET OUT", "F") speed(0, "N", 0.1, 1)
		R.push("CarJobPush", { kind = "offer", cars = { a, b }, ends = t() + 45 }) R.run(1) page("carjob1_offer")
		R.push("CarJobPush", { kind = "cars", cars = {} })
		R.push("CarJobPush", { kind = "job", phase = "find", ends = t() + 104, car = a, pay = 2500 }) R.run(1) speed(58, "3", 0.6, 1) page("carjob2_find")
		R.driving = false UI.setOnFoot(true) UI.setAction("GET IN", "F")
		R.push("CarJobPush", { kind = "job", phase = "open", ends = t() + 70, car = a, pay = 2500, spot = 1, lock = { k = 2, t0 = t() - 0.45, zone = 0.72, half = 0.115, sweep = 1.15 } }) R.run(0.3) page("carjob3_lock")
		R.driving = true UI.setOnFoot(false) UI.setAction("GET OUT", "F")
		R.push("CarJobPush", { kind = "job", phase = "drive", ends = t() + 41, car = a, pay = 2500, spot = 1 }) speed(74, "4", 0.6, 1) page("carjob4_drive")
		R.push("CarJobPush", { kind = "done", swap = false, base = 2200, quiet = 300, hits = 2, passes = 3, pay = 2380, cash = 2856 }) speed(0, "N", 0.1, 1) R.run(1) page("carjob5_paid")
	end
end
