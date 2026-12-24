-- scenes.lua: the moments preview.lua draws
return function(R, page, PHONE)
	local me = R.player
	me:SetAttribute("StoreUnseen", 2)
	local answers = {
		goals = { done = 12, total = 33, next = { text = "Get a medal at a speed trap", have = 0, need = 1, cash = 1200 }, path = {}, tasks = {}, streak = { day = 3, readyIn = 0, rewards = { 4000, 8000, 12000, 16000, 20000, 25000, "car" } } },
		rewards = { ready = 2, gifts = { nextPlayIn = 200 }, daily = { day = 3, rewards = { "$1,000", "$2,000", "$3,000", "$4,000", "$5,000", "$6,000", "FREE CAR" }, readyIn = 0 } },
	}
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
	-- the engine is off
	UI.startPrompt(true)
	speed(0, "N", 0, 1)
	page("start")
	UI.startPrompt(false)
	speed(0, "N", 0.1, 1)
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
	-- the run card and the big count, the guide's hint, the stars and the catch bar
	R.stubs.Activities, R.stubs.Police, R.stubs.MainMenu = nil, nil, R.stubs.Traffic
	R.stubs.MainMenu.isOpen = function() return false end
	R.expose.Activities = "Activities.t = function(a, b, c) buildHud() cardTitle.Text, cardTime.Text, cardSub.Text = a, b, c showCard() flashBig('GO!', Color3.fromRGB(98, 232, 146), 1) end"
	R.expose.Police = "Police.t = function(n) buildHud() setStars(n, false) bustBar.Visible = true bustFill.Size = UDim2.fromScale(0.4, 1) bustText.Text = 'BUSTED IN 3' chaseLabel.Text = '0:42' chaseLabel.Visible = true end"
	R.expose.Guide = "Guide.t = function(text, low) show(text, Vector3.new(0, 0, 100), nil, low) end"
	R.driving = true
	UI.setOnFoot(false)
	UI.setAction("GET OUT", "F")
	speed(0, "N", 0.1, 2)
	local ok5, Guide = pcall(require, "Guide")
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
	if R.menuScenes then R.menuScenes(UI) end
end
