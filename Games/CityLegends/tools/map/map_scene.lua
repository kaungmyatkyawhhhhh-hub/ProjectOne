-- map_scene.lua (1 Jan 2027): the real map page and the real round map on the fake Roblox, for tools/ui_pack/preview.py (screen names "map_...").
--   python tools/ui_pack/preview.py <out folder> map phone en          SRC=<older src> in front: the before picture
return function(R, page, PHONE)
	local st, me = R.stubs, R.player
	dofile((arg[0]:gsub("ui_pack[/\\]preview%.lua$", "jobs/cframe.lua"))) -- (a real CFrame)
	R.services.Lighting.ClockTime = 21
	st.Minimap = nil
	st.ActivityData = { dispatch = { { name = "Parcel Depot", pos = Vector3.new(34750, 40, 27600) } }, races = {}, raceById = {}, corner = function() return Vector3.new() end }
	for _, n in ipairs({ "GoalsCall", "RewardsCall", "RewardCall", "OfferCall", "GiftCall", "ChallengeBoard", "GuideCall" }) do R.remote(n, function() return {} end) end
	local Config = require("Config")
	Config.Guns.On = os.getenv("GUNS") ~= "0"
	Config.activeMap = function() return "Yangon" end
	Config.mapAt = function() return "Yangon1to1" end
	local city = Instance.new("Folder") city.Name = "Yangon1to1" city.Parent = workspace
	local now = 1000
	workspace.GetServerTimeNow = function() return now end
	local car = { Position = Vector3.new(34600, 40, 27450), CFrame = CFrame.new(34600, 40, 27450) }
	car.CFrame.LookVector = Vector3.new(0, 0, -1)
	st.Driving = setmetatable({ isDriving = function() return true end, getModel = function() return { PrimaryPart = car, Name = "car", GetAttribute = function() end, GetPivot = function() return car.CFrame end } end, getRoot = function() return car end, getSpeed = function() return 20 end, menuHold = false, keys = {}, camFx = {} }, { __index = function() return function() end end })
	local goal
	st.Activities = setmetatable({ getTarget = function() return goal end, getLive = function() return {} end, getGoal = function() return goal end }, { __index = function(_, k) if k ~= "guideTo" then return function() end end end })
	st.GoalLight = { On = true, COLOR = Color3.fromRGB(61, 255, 143), set = function() end, clear = function() end }
	st.DayCycle = { hour = function() return 21 end, holdMenu = function() end }
	st.Weather = { isRaining = function() return false end }
	st.Police = { getUnitPositions = function() return {} end, getWanted = function() return 0 end }
	-- what can be robbed (server/RobStates)
	local folder = Instance.new("Folder") folder.Name = "RobStates"
	local function rob(id, state, x, y, z, name, kind, opens)
		local c = Instance.new("Configuration") c.Name = id
		for k, v in pairs({ State = state, Spot = Vector3.new(x, y, z), Name = name, Kind = kind, OpensAt = opens }) do c:SetAttribute(k, v) end
		c.Parent = folder
	end
	rob("bank", "open", 38843.75, 20, 45133.71, "bank.name", "bank")
	rob("gems", "closed", 35247, 72, 18346, "robs.gems", "museum", now + 400)
	rob("sedona", "busy", 34873.4, 49, 26840.1, "sedona.name", "drop")
	rob("central", "open", 35000.6, 49, 25082.8, "trolley.place", "bank")
	rob("truck", "open", 37000, 30, 33000, "truck.name", "truck")
	local crime = require("CrimeData")
	for i, a in ipairs(crime.Atms) do rob(a.id, i % 3 == 0 and "closed" or "open", a.pos.X, a.pos.Y, a.pos.Z, "robs.atm", "atm", i % 3 == 0 and now + 200 or nil) end
	folder.Parent = R.repl
	local job = { job = "taxi", rank = 2, title = "City Driver", into = 40, span = 100, onDuty = true, payIn = 95, paycheck = 130, ranks = { taxi = 2, police = 1 } }
	R.remote("JobCall", function() return job end) R.remote("JobPush")
	local UI = require("UI")
	UI.init() UI.showHud(true)
	local Mini = require("Minimap")
	Mini.start()
	local okJ, JC = pcall(require, "JobsClient")
	if okJ then JC.init() else print("jobs", JC) end
	me:SetAttribute("HouseLot", nil)
	local Main = require("MainMenu")
	local save = { Owned = { nisun_gtr = true }, Selected = "nisun_gtr", Claimed = true, Cash = 50000 }
	Main.init({ getData = function() return save end, refresh = function() end, drive = function() end, travel = function() return { ok = false, message = "Lose the police first" } end, claim = function() return {} end, settings = { Lang = "en" }, saveSettings = function() end, openGoals = function() end, openPhoto = function() end, side = function() end, job = function(id) S_JOB = id return { ok = false, message = "Lose the police first" } end })
	local function gui() return R.gui:FindFirstChild("MapWindow") or R.gui:FindFirstChild("MainMenu") end -- (the map is a window of its own, over the driving screen)
	local function has(n) return gui():FindFirstChild(n, true) end
	local function push(n) local b = has(n) if not b then print("no button " .. n) return end b.Activated:Fire() R.run(0.6) end
	-- (Chrome leaves out parts of a sheet 40,000 px wide before it shrinks it: the picture gets the map already small)
	local shoot = page
	function page(name)
		local map = gui() and R.gui:FindFirstChild("MapDrawing", true)
		if not map then return shoot(name) end
		local z, was = map:FindFirstChild("Zoom"), {}
		local k = z.Scale
		for _, d in ipairs(map:GetDescendants()) do
			if d:IsA("GuiObject") then
				was[d] = { d.Position, d.Size }
				local a, b = d.Position, d.Size
				d.Position, d.Size = UDim2.new(a.X.Scale, a.X.Offset * k, a.Y.Scale, a.Y.Offset * k), UDim2.new(b.X.Scale, b.X.Offset * k, b.Y.Scale, b.Y.Offset * k)
			end
		end
		z.Scale = 1
		shoot(name)
		z.Scale = k
		for d, o in pairs(was) do d.Position, d.Size = o[1], o[2] end
	end
	local function openMap() Main.map(true) end
	local function shutMap() if Main.mapOpen() then Main.map() end end
	local S = { openMap = openMap, shutMap = shutMap, R = R, page = page, gui = gui, has = has, push = push, Main = Main, Mini = Mini, folder = folder, car = car, PHONE = PHONE, setGoal = function(p) goal = p end, clock = function(t) now = t end }
	if arg[4] then return dofile(arg[4])(S) end -- (a test that wants all this)
	R.run(1.5)
	page("map_0drive")
	openMap()
	R.run(1)
	page("map_1open")
	local okS, MS = pcall(require, "MapSigns")
	if okS and type(MS) == "table" and rawget(MS, "lay") then -- (the calm map, 1 Jan 2027)
		local function touch(x, y) -- the sign nearest to a place of the world
			local best, bd
			for _, b in ipairs(gui():GetDescendants()) do
				if b.Name == "Touch" and b.Visible then
					local p = b.Position
					local d = math.abs(p.X.Offset - x) + math.abs(p.Y.Offset - y)
					if not bd or d < bd then best, bd = b, d end
				end
			end
			best.Activated:Fire() R.run(0.6)
		end
		S.touch = touch
		push("Show_mall") page("map_2malls") push("Show_mall")
		push("Zoom3") for _ = 1, 4 do push("Zoom1") end
		page("map_3near")
		for _ = 1, 9 do push("Zoom2") end
		local z = has("Zoom").Scale
		local o = has("MapDrawing").Position
		touch(38843 * z + o.X.Offset, 45133 * z + o.Y.Offset)
		push("Route")
		R.run(1)
		page("map_4route")
	else
		for _ = 1, 9 do push("Zoom2") end
		page("map_2far")
		for _ = 1, 14 do push("Zoom1") end
		page("map_3near")
		Mini.setWaypoint(Vector3.new(38843.75, 20, 45133.71))
		R.run(1)
		for _ = 1, 9 do push("Zoom2") end
		page("map_4route")
	end
	local card = has("Card")
	if card then -- (the hideout and the gun store: next to each other)
		has("Shut").Activated:Fire()
		car.Position = Vector3.new(38640, 40, 29800)
		for _ = 1, 9 do push("Zoom2") end push("Zoom3") for _ = 1, 5 do push("Zoom1") end
		page("map_4yard")
		car.Position = Vector3.new(34600, 40, 27450)
	end
	shutMap()
	R.run(1)
	page("map_5driveroute")
	Main.open(false) Main.show("JOBS")
	R.run(1)
	page("map_6jobs")
	local shelf = has("Shelf")
	if shelf then
		shelf:FindFirstChild("cafe").Activated:Fire() R.run(0.6)
		page("map_7job")
	end
end
