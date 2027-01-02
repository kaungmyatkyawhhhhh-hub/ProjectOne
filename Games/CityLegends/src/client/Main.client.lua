--[[
	CITY LEGENDS - client entry point
	loading (over the whole map) -> main menu (orbiting city camera) -> garage -> drive
	(the intro film is off since 2026-10-30, owner: "remove the intro")
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- (21 Nov, owner: "make the loading screen ingame load fast") each startup phase's time since this script
-- started, printed with the menu: "startup phases: requires 0.4, sounds 0.4, ..."
local startT0 = os.clock()
local phaseLog: { string } = {}
local function phase(name: string)
	table.insert(phaseLog, string.format("%s %.2f", name, os.clock() - startT0))
end

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local UI = require(script.Parent:WaitForChild("UI"))
local Traffic = require(script.Parent:WaitForChild("Traffic"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local WorldFx = require(script.Parent:WaitForChild("WorldFx"))
local CarSkin = require(script.Parent:WaitForChild("CarSkin"))
local BuildingSkin = require(script.Parent:WaitForChild("BuildingSkin"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Weather = require(script.Parent:WaitForChild("Weather"))
local OnFoot = require(script.Parent:WaitForChild("OnFoot"))
local Police = require(script.Parent:WaitForChild("Police"))
local BankClient = require(script.Parent:WaitForChild("BankClient"))
local Activities = require(script.Parent:WaitForChild("Activities"))
local Pedestrians = require(script.Parent:WaitForChild("Pedestrians"))
local HouseClient = require(script.Parent:WaitForChild("HouseClient"))
local ChauffeurClient = require(script.Parent:WaitForChild("ChauffeurClient"))

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- (24 Dec audit) a part of the start that the game can live without: an error in it is reported and the rest goes on
-- (it used to leave the loading screen up for ever)
local function try(name: string, fn: () -> ())
	local fine, why = pcall(fn)
	if not fine then
		warn("[CityLegends] startup: " .. name .. " failed:", why)
	end
end
local function mod(name: string): any
	return require(script.Parent:WaitForChild(name)) :: any
end
try("UIStyle", function() mod("UIStyle").init() end) -- one studio finish for every screen
try("LangUI", function() mod("LangUI").init() end) -- (19 Nov) every screen in the player's language (Strings)
UI.init()

-- the loading screen films the Monaco city (the Riviera) in slow cinematic shots, like the main menu
-- (owner, 2026-11-02: "switch the loading screen to those city cinematic photos like the start
-- menu", "by the city i meant the monaco city"). The player stands in the old city while loading, so
-- the Riviera's streets aren't streamed in yet: the shots are wide ones from the sea and the hills,
-- filmed on the far-city stand-in (ReplicatedStorage.RivieraFar: every building, its lit windows,
-- the ground, the roads and the lamps, always on every client). A short dip to black between
-- shots; the menu camera takes over when loading is done. Without the Riviera: the old city.
UI.setLoadingCinematic(true)
UI.setLoadingHold(true) -- (owner, 2026-11-21: "i am stuck in black screen after skipping loading": SKIP can't bare the view before the menu exists)
try("Render37 skies", function() mod("Render37").skies() end)
try("DayCycle", function() mod("DayCycle").start() end) -- (early: the loading shots get the game's light)
try("LookFx", function() mod("LookFx").start() end)
local loadingShotsConn: RBXScriptConnection? = nil
local function stopLoadingShots()
	if loadingShotsConn then
		loadingShotsConn:Disconnect()
		loadingShotsConn = nil
	end
end
do
	-- { from, look at, drift per second, field of view }
	local shots = {}
	local far = if workspace:FindFirstChild("Riviera") and not workspace:FindFirstChild("Yangon") then ReplicatedStorage:WaitForChild("RivieraFar", 3) else nil
	local ready: { (() -> boolean)? } = {} -- (Yangon: a shot is cut to only once its ground has streamed in)
	if Config.activeMap() == "Yangon" then
		-- (owner, 19 Nov: "the scenes are inside of the buildings") the 1:1 shots live in Shared.MenuShots:
		-- the server checks each one in open air at start and the server streams their spots in for us
		local MenuShots = require(Shared:WaitForChild("MenuShots"))
		local function fill()
			table.clear(shots)
			table.clear(ready)
			for _, s in MenuShots.good() do
				table.insert(shots, { s.from, s.at, s.drift, s.fov })
				table.insert(ready, function()
					return MenuShots.streamed(s)
				end)
			end
		end
		fill() -- (the fallback until the server's check is in: a first player in a fresh server)
		workspace:GetAttributeChangedSignal("MenuShots"):Connect(fill)
	elseif workspace:FindFirstChild("Riviera") and far then
		far.Parent = workspace -- (WorldFx's far-city switch picks it up from here later)
		shots = {
			-- (all from far off: the stand-in is made to be seen from a distance)
			{ Vector3.new(14600, 120, 2800), Vector3.new(14300, 50, 700), Vector3.new(-14, 0, 0), 58 }, -- from the sea
			{ Vector3.new(12600, 90, 2600), Vector3.new(13800, 40, 800), Vector3.new(12, 0, -3), 56 }, -- the harbour from the water
			{ Vector3.new(16800, 300, 2400), Vector3.new(14200, 30, 800), Vector3.new(-10, 0, 0), 60 }, -- high over the bay
			{ Vector3.new(11400, 420, -650), Vector3.new(14300, 0, 800), Vector3.new(10, 0, 4), 62 }, -- from above the summit
		}
	else
		local span = Config.City.HalfExtent * 1.7
		shots = {
			{ Vector3.new(-span * 0.42, 20, 5), Vector3.new(0, 10, 5), Vector3.new(16, 0, 0), 58 },
			{ Vector3.new(span * 0.42, 26, -4), Vector3.new(0, 10, 0), Vector3.new(-18, 0, 0), 55 },
		}
	end
	local SHOT = 4.6
	local t0 = os.clock()
	local lastShot = 0
	local at = 1 -- the shot on screen
	camera.CameraType = Enum.CameraType.Scriptable
	loadingShotsConn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		local k = math.floor(t / SHOT)
		local shotT = t - k * SHOT
		if k ~= lastShot then
			lastShot = k
			-- the next shot whose spot has streamed in (the first, by the spawn, always has)
			for n = 1, #shots do
				local i = (at + n - 1) % #shots + 1
				if not ready[i] or (ready[i] :: () -> boolean)() or n == #shots then
					at = i
					break
				end
			end
			-- (a quick dip to black between shots, under the title)
			task.spawn(function()
				UI.fade(true, 0.01)
				UI.fade(false, 0.45)
			end)
		end
		local shot = shots[at] or shots[1]
		local drift = shot[3] * shotT
		camera.CFrame = CFrame.lookAt(shot[1] + drift, shot[2] + drift)
		camera.FieldOfView = shot[4]
	end)
end
phase("requires")
UI.showLoading("Loading sounds...")
Audio.musicKeyBlocked = Driving.isDriving -- in a car M is the gearbox
Audio.CarRadio.driving = function(): Instance? -- the car you sit in: its radio is clear and always as loud
	local seat = OnFoot.seat()
	return Driving.getModel() or (if seat then seat.Parent else nil)
end
try("Audio", Audio.init) -- test-loads the Creator Store sounds (falls back to built-in ones)
phase("sounds")
UI.showLoading("Building the city...")

-- (24 Dec, Play: 20 s after joining the buttons were bare words, people came as loose hands and feet and the own car as
-- four wheels: the city's pictures and meshes stood ahead of them in the queue) what stands right in front of the player
-- is asked for first; it has to load anyway
local function loadFirst(what: string, things: { any })
	pcall(game:GetService("ContentProvider").PreloadAsync, game:GetService("ContentProvider"), things)
	print(string.format("[CityLegends] loaded first: %s at %.1f s", what, time()))
end
-- (a preloaded picture still waits its turn to be drawn, 25 s behind the city; one that is on screen doesn't. So the
-- HUD's sheets stand in a corner, 4 px and as good as invisible, until the HUD itself shows them)
local warm: ScreenGui? = Instance.new("ScreenGui")
do
	local g = warm :: ScreenGui
	g.Name = "HudWarm"
	g.ResetOnSpawn = false
	g.DisplayOrder = 1000
	local n = 0
	local sheets = table.clone(require(script.Parent:WaitForChild("PackKit")).IDS)
	for key, id in require(script.Parent:WaitForChild("MenuShop")).ART do -- (the shop's pictures came a minute late)
		sheets[key] = id
	end
	for _, id in sheets do
		local i = Instance.new("ImageLabel")
		i.BackgroundTransparency = 1
		i.ImageTransparency = 0.98
		i.Image = id
		i.Size = UDim2.fromOffset(4, 4)
		i.Position = UDim2.fromOffset(n * 4, 0)
		i.Parent = g
		n += 1
	end
	g.Parent = player:WaitForChild("PlayerGui")
end
task.spawn(loadFirst, "people", { ReplicatedStorage:FindFirstChild("PedKit") })

local pendingAttach = false
local toCell = false -- on the way to the first cell (menuApi.side)
-- (27 Nov, owner: terrain "in like the roblox optimizing state" when lagging) the terrain's own MaterialVariants
-- (MaterialService base overrides: road beds Asphalt / Concrete, Slate, Limestone) load behind the loading screen,
-- so the ground never waits on them later and shows plain stand-in colours
task.spawn(function()
	local MS = game:GetService("MaterialService")
	local maps = {}
	for _, name in { "Asphalt", "Concrete", "Grass", "Ground", "LeafyGrass", "Mud", "Pavement", "Sand", "Slate", "Limestone", "Rock" } do
		local ok, vname = pcall(MS.GetBaseMaterialOverride, MS, Enum.Material[name])
		local v = ok and vname ~= "" and vname ~= name and MS:FindFirstChild(vname, true)
		if v and v:IsA("MaterialVariant") then
			table.insert(maps, v) -- (game scripts can't read ColorMap: PreloadAsync loads the instance's own maps)
		end
	end
	if #maps > 0 then
		pcall(game:GetService("ContentProvider").PreloadAsync, game:GetService("ContentProvider"), maps)
	end
end)
-- (28 Nov, lag cuts) small props, trim and flat pieces stop casting shadows on this screen
pcall(function()
	require(script.Parent:WaitForChild("ShadowTrim")).start()
end)
local attaching = false -- (the watchdog waits while a car is being put on)
local showMenu: () -> ()
local MainMenu: any = nil
-- Watchdog (19 Nov, owner: "the loading screen sometimes doesnt load in and i get stuck with no GUI
-- after pressing skip / waiting a while"): once nothing is loading or on its way, there must be
-- something to use on screen: the HUD, the main menu or a full screen (garage, dealer, customs,
-- workshop; photo mode hides everything on purpose). Nothing for 6 s: the black fade goes and the HUD
-- (in a car or on foot) or the main menu comes back.
-- (owner, 2026-11-21: "i am stuck in black screen after skipping loading") started here, before the long
-- waits, so it covers startup too: until the menu can open, a bare view gets the loading screen back
task.spawn(function()
	local Guard = require(Shared:WaitForChild("StartupGuard"))
	local idle = 0
	while true do
		task.wait(1)
		local hud = UI.screen():FindFirstChild("HUD", true) :: Frame? -- (true: the phone preview moves it one frame down)
		local action = Guard.watch({
			startup = UI.loadingHeld(),
			loading = UI.loadingVisible(),
			busy = pendingAttach or attaching or toCell,
			gui = (hud ~= nil and hud.Visible) or (MainMenu ~= nil and MainMenu.isOpen()) or UI.isGarageOpen() or not UI.screen().Enabled or UI.screen():FindFirstChild("HandGame") ~= nil or UI.screen():FindFirstChild("SedonaDrop") ~= nil,
			inGame = Driving.isDriving() or (OnFoot.active and player.Character ~= nil),
		})
		idle = if action == "ok" then 0 else idle + 1
		if action ~= "ok" and idle >= Guard.After[action] then
			idle = 0
			warn("[CityLegends] watchdog: no GUI for " .. Guard.After[action] .. " s, showing the " .. action)
			if action == "loading" then
				UI.showLoading("Still loading the city...")
			else
				task.spawn(UI.fade, false, 0.3)
				if action == "hud" then
					UI.showHud(true)
				else
					showMenu()
				end
			end
		end
	end
end)

local remotes = ReplicatedStorage:WaitForChild("Remotes")
-- (19 Nov, owner: "stuck with no GUI after pressing skip") a remote the server never made (one of its
-- systems failed at start) used to hold this script forever, before the main menu: wait 10 s at
-- most, report it, and go on with a stand-in that never fires
local function remote(name: string, className: string): any
	local r = remotes:WaitForChild(name, 10)
	if not r then
		warn("[CityLegends] startup: remote " .. name .. " missing after 10 s, going on without it")
		r = Instance.new(className)
		r.Name = name
	end
	return r
end
local GetData = remotes:WaitForChild("GetData") :: RemoteFunction
local BuyCar = remotes:WaitForChild("BuyCar") :: RemoteFunction
local SpawnCar = remotes:WaitForChild("SpawnCar") :: RemoteEvent
local Progress = remotes:WaitForChild("Progress") :: RemoteEvent
local ClaimDaily = remotes:WaitForChild("ClaimDaily") :: RemoteFunction

phase("remotes")
-- (21 Nov) the profile is asked for now and picked up after the world setup below (it waits on the DataStore load)
local dataAsked: any, dataIn = nil, false
task.spawn(function()
	local ok, got = pcall(GetData.InvokeServer, GetData)
	dataAsked = if ok then got else nil
	if not ok then
		warn("[CityLegends] GetData failed:", got)
	end
	dataIn = true
	-- (24 Dec) your own car's body loads while the menu is up
	-- (26 Dec) and its own recordings
	if ok and type(got) == "table" and got.Claimed ~= false then
		task.spawn(Audio.loadCar, got.Selected)
	end
	local models = ReplicatedStorage:FindFirstChild("CarModels", true)
	if not (models and ok and type(got) == "table") then
		return
	end
	-- (25 Dec: a new player tapped a car and then looked at the loading screen for 15 s, and the car came out half white)
	-- no car yet: the three they choose from
	local ids: { any } = { got.Selected }
	if got.Claimed == false then
		table.clear(ids)
		for _, choice in Config.Menu.StarterChoices do
			table.insert(ids, choice.id)
		end
	end
	local bodies = {}
	for _, id in ids do
		local name = type(id) == "string" and require(Shared:WaitForChild("Cars")).modelOf(id)
		local body = name and (((Config :: any).Doors and (Config :: any).Doors[name] == true and models:FindFirstChild(name .. "@doors", true)) or models:FindFirstChild(name, true))
		if body then
			table.insert(bodies, body)
		end
	end
	loadFirst(if #ids > 1 then "the cars to choose from" else "own car", bodies)
end)
try("Driving", Driving.init)
try("OnFoot", OnFoot.init)

-- wait for the server to finish building the city
local city = workspace:WaitForChild("City", 60)
local readyBy = os.clock() + 60
while city and not city:GetAttribute("Ready") and os.clock() < readyBy do
	task.wait(0.2)
end
phase("city")
if not city then
	warn("[CityLegends] no City in Workspace after 60 s, going on without it")
end
-- Loading the map (owner, 2026-11-03: "add a loading screen to finish loading the map so that
-- players dont need to play with loading map and lag"): with streaming on, the map round the
-- player arrives over a few seconds. The loading screen stays up (the car held) until parts have
-- stopped arriving for a moment, then the game starts. SKIP (after 5 s, Playbook) still works.
local streamedIn = 0
-- (21 Nov) the start waits only for the part of the map the menu camera looks at (parts arriving within NEAR_R of
-- nearAt): the whole streaming radius took ~7 s in Studio Play (8,000 parts), the menu's view is in well before
local NEAR_R = 800
local nearAt: Vector3? = nil
local streamedNear = 0
for _, root in { workspace:FindFirstChild("Riviera"), Config.mapRoot(), city } do
	if root then
		root.DescendantAdded:Connect(function(d)
			if d:IsA("BasePart") then
				streamedIn += 1
				local at = nearAt
				if at and (d.Position - at).Magnitude < NEAR_R then
					streamedNear += 1
				end
			end
		end)
	end
end
local MAP_QUIET_PARTS = 6 -- at most this many parts arriving per quarter second...
local MAP_QUIET_TIME = 1 -- ...for this long counts as loaded after a jump (was 1.5 behind a fixed 1 s wait)
local MAP_QUIET_STAY = 0.5 -- (21 Nov) no jump (the start, under the menu's own streamed spot): this long
local MAP_MAX_WAIT = 30
-- (21 Nov) a spot within this of where the camera just was is no jump: its terrain is already drawn up close
local JUMP_FAR = 600
-- (21 Nov, owner: "the map loading is bugged and sometimes it dont fully load") after a jump the terrain's data
-- is in within ~1 s, but its fine meshes are drawn seconds later: until then a coarse terrain sheet lies 15+ studs
-- over the roads (only kerbs and tall things show). Studio Play on a PC: covered at 1.5 s, clear by ~3.5 s, while the
-- parts go quiet at ~2.6 s. So a jump keeps the screen up a little longer; phones mesh terrain slower.
-- (21 Nov, "make the loading screen ingame load fast") the terrain time now runs from the jump itself, alongside the
-- parts wait (it used to start only after the parts went quiet: 1.5 / 4 s on top), and a spot near where the camera
-- just was is no jump at all (the menu orbits 420+ studs up, so the first car out still counts as one). The values
-- are from the jump: PC 4 s = the measured "clear at 3.5-4 s" (the old end was 4.1 s); phones = the old 2.6 s parts
-- wait + its 4 s guess. (Terrain graphics memory never settles soon after a jump: no usable "meshes done" signal.)
-- (1 Jan 2027, "takes so long") PC 3.5 = the measured "clear at 3.5-4 s"; phones 4.5 (was 6.5, always a guess)
local TERRAIN_SETTLE = 3.5
local TERRAIN_SETTLE_PHONE = 4.5 -- shortcut: a guess (not measured on a phone), tune from a phone test
-- (24 Nov, first-5 test: the first car out waited 6.5 s on phones, 4 s on PC, though its streets went quiet in
-- 1.5 s) the start screen's map wait already streamed everything within NEAR_R of the menu orbit's centre, and the
-- orbit looks down on it: a car coming out there, straight from the start screen, is no jump
local menuAt: Vector3? = nil
-- is `to` far from where the camera is now (call before moving the car or the camera there)
local function isJump(to: Vector3): boolean
	local m = menuAt
	if m and Vector3.new(to.X - m.X, 0, to.Z - m.Z).Magnitude < NEAR_R then
		return false
	end
	return (to - camera.CFrame.Position).Magnitude > JUMP_FAR
end
local function waitForMap(status: string, jumped: boolean?, near: Vector3?)
	if not workspace.StreamingEnabled or not Config.activeMap() then
		return
	end
	UI.showLoading(status)
	local t0 = os.clock()
	-- (1 Jan 2027) the streets: away as soon as the road is here (client/MapReady). Only the menu's first wait counts parts
	if near and near ~= menuAt then
		local MapReady = require(script.Parent:WaitForChild("MapReady"))
		local settle = if not jumped then 0 elseif UI.isTouch or require(script.Parent:WaitForChild("LowEnd")).on then TERRAIN_SETTLE_PHONE else TERRAIN_SETTLE
		local ignore: { Instance } = { workspace:FindFirstChild("PlayerCars") :: any, player.Character :: any, camera }
		local look = MapReady.at(near, workspace:FindFirstChild("Yangon1to1"), ignore)
		local now = look()
		while (player.GameplayPaused or not MapReady.enough(now, os.clock() - t0, settle)) and os.clock() - t0 < MAP_MAX_WAIT and UI.loadingWaiting() do
			task.wait(0.1)
			now = look()
		end
		print(string.format("[CityLegends] map wait '%s'%s: ground %s, %d parts, road meshes %s, total %.2fs", status, if jumped then " (jump)" else "", tostring(now.ground), now.parts, now.meshes, os.clock() - t0))
		return
	end
	local parts0 = streamedIn
	nearAt = near
	streamedNear = 0
	local function arrived(): number
		return if near then streamedNear else streamedIn
	end
	local settleBy = 0
	if jumped then
		local phone = UI.isTouch or require(script.Parent:WaitForChild("LowEnd")).on
		settleBy = t0 + (if phone then TERRAIN_SETTLE_PHONE else TERRAIN_SETTLE)
		task.wait(0.5) -- (streaming round the new spot gets going)
	end
	local need = if jumped then MAP_QUIET_TIME else MAP_QUIET_STAY
	local last, quiet = arrived(), 0
	local tQuiet = nil
	while os.clock() - t0 < MAP_MAX_WAIT and UI.loadingWaiting() do
		task.wait(0.25)
		local added = arrived() - last
		last = arrived()
		if added <= MAP_QUIET_PARTS and not player.GameplayPaused then
			quiet += 0.25
			-- (a quiet spot must also have its city in: 300 parts within 400 studs, MenuShots' own test; 24 Dec: the street
			-- waits look round their own spot too, they waited 21-30 s for the whole 4,096-stud radius; a bridge or a park
			-- may never have 300 parts, so away from the menu 8 s is enough)
			if quiet >= need and (not near or (near ~= menuAt and os.clock() - t0 > 8) or #workspace:GetPartBoundsInRadius(near, 400) >= 300) then
				tQuiet = tQuiet or os.clock() - t0
				if os.clock() >= settleBy then
					break
				end
			end
		else
			quiet = 0
			tQuiet = nil
		end
	end
	nearAt = nil
	print(string.format("[CityLegends] map wait '%s'%s: parts quiet %.2fs (%d parts, %s), total %.2fs", status, if jumped then " (jump)" else "", tQuiet or -1, streamedIn - parts0, if near then streamedNear .. " near" else "all", os.clock() - t0))
end

UI.showLoading("Shaping the cars...")
UI.showLoading("Starting engines...")
-- (21 Nov) the old 1 s "let the world finish replicating" wait is gone: the City's Ready flag is in by now, and the
-- map round the menu is waited for in waitForMap

---------------------------------------------------------------------
-- World effects: lights, searchlights, billboards, monorail
---------------------------------------------------------------------
if city then
	UI.showLoading("Painting the skyline...")
	-- a failed skin must never stop the start (2026-10-31: a locked Texture property did, and
	-- players were left with no menu and no character)
	local skinned, err = pcall(BuildingSkin.apply, city)
	if not skinned then
		warn("[CityLegends] BuildingSkin failed:", err)
	end
	-- our own far stand-ins for streamed-out buildings (Roblox's showed as black shapes)
	phase("skin")
	try("Standins", function() mod("Standins").init(city) end)
	phase("standins")
end
-- knockable street lights, trees and traffic poles (scanned before the LOD system hides far ones)
try("Knockables", function() mod("Knockables").init() end)
phase("knock")
try("WorldFx", WorldFx.start)
phase("worldfx")
try("Weather", Weather.init) -- rain cycle (rare showers, starts clear), wet roads, mist, rain sound
-- (the day / night cycle runs since the loading screen: morning, day, sunset, night)
phase("world")
-- (21 Nov) the map round the menu settles while the profile is still on its way (it used to wait after the steps)
menuAt = if Config.activeMap() == "Yangon" then require(Shared:WaitForChild("MenuShots")).orbit().centre else nil
waitForMap("Loading the map...", false, menuAt)
phase("map")

---------------------------------------------------------------------
-- Data
---------------------------------------------------------------------
-- (31 Dec) at most 90 s (the server answers within 60): the loading screen stayed up for ever when it never did
local dataBy = os.clock() + 90
while not dataIn and os.clock() < dataBy do
	task.wait()
end
local dataLate = not dataIn
local data = dataAsked
phase("data")
if not data then
	local first = (require(Shared:WaitForChild("Cars")) :: any).StarterId
	data = { Cash = Config.Economy.StartingCash, Owned = { first }, Selected = first }
end
UI.setCash(data.Cash, true)
UI.setProgress(tonumber(data.Level) or 1, tonumber(data.XP) or 0, tonumber(data.XPNeed) or Config.xpForLevel(tonumber(data.Level) or 1))
if type(data.DailyIn) == "number" then
	UI.setDaily(data.DailyIn)
end

-- settings kept with the profile: speed units (HUD + clusters) and the gearbox
local settings = if type(data.Settings) == "table" then data.Settings else {}
if dataLate then
	warn("[CityLegends] startup: no profile after 90 s, going on without it")
	-- (it may still come: then the real numbers, and the next save of the settings keeps his own)
	task.spawn(function()
		while not dataIn do
			task.wait(0.5)
		end
		local got = dataAsked
		if type(got) ~= "table" then
			return
		end
		data = got
		UI.setCash(got.Cash, true)
		UI.setProgress(tonumber(got.Level) or 1, tonumber(got.XP) or 0, tonumber(got.XPNeed) or Config.xpForLevel(tonumber(got.Level) or 1))
		for k, v in (if type(got.Settings) == "table" then got.Settings else {}) :: any do
			if settings[k] == nil then
				settings[k] = v
			end
		end
	end)
end
-- (2026-11-19) low-end mode, decided before traffic / pedestrians start so their counts follow it
try("LowEnd", function() mod("LowEnd").init(settings) end)
try("Strings", function() (require(Shared:WaitForChild("Strings")) :: any).setLang(settings.Lang or "auto") end) -- (19 Nov) Settings > Language
local SaveSettings = remote("SaveSettings", "RemoteEvent") :: RemoteEvent
Driving.setUnits(if settings.Units == "kmh" then "kmh" else "mph")
Driving.setGearbox(if settings.Gearbox == "Manual" then "Manual" else "Auto")
UI.setGearboxLabel(Driving.gearbox)
UI.onUnitsChanged = function(units: string)
	settings.Units = units
	Driving.setUnits(units)
	SaveSettings:FireServer(settings)
end
UI.onGearboxChanged = function(mode: string)
	settings.Gearbox = mode
	Driving.setGearbox(mode)
	SaveSettings:FireServer(settings)
end
Driving.onGearboxChanged = function(mode: string) -- Q / E switched to manual
	settings.Gearbox = mode
	UI.setGearboxLabel(mode)
	SaveSettings:FireServer(settings)
end
-- Settings > Camera. A player with Reduced Motion on starts with shake and head movement off
-- (Playbook); what they pick is saved with the profile
do
	local calm = game:GetService("GuiService").ReducedMotionEnabled
	local saved = if type(settings.CamFx) == "table" then settings.CamFx else {}
	Driving.setCamFx({
		shake = if type(saved.shake) == "number" then saved.shake elseif calm then 0 else 1,
		head = if type(saved.head) == "number" then saved.head elseif calm then 0 else 1,
		blur = if type(saved.blur) == "boolean" then saved.blur else true,
		fov = if type(saved.fov) == "number" then saved.fov else nil,
	})
	UI.setCamFx(Driving.camFx)
	UI.onCamFxChanged = function(fx)
		Driving.setCamFx(fx)
		settings.CamFx = table.clone(Driving.camFx)
		SaveSettings:FireServer(settings)
	end
end

-- XP / level updates pushed by the server
Progress.OnClientEvent:Connect(function(info)
	if type(info) ~= "table" then
		return
	end
	local level = tonumber(info.level) or 1
	-- only cut-ups flash "+N XP"; driving XP trickles in quietly
	local gained = if info.source == "cut" then tonumber(info.gained) else nil
	UI.setProgress(level, tonumber(info.xp) or 0, tonumber(info.need) or Config.xpForLevel(level), gained)
	data.Level = level
	-- (28 Dec, owner: "remove the LEVEL up popup") the bar and the cash go up quietly
end)

-- daily gift (the server checks the 24h timer and pays it)
UI.onDailyClaim = function()
	local ok, result = pcall(function()
		return ClaimDaily:InvokeServer()
	end)
	if not ok or type(result) ~= "table" then
		UI.toast("Could not claim the gift, try again", Config.Theme.Danger)
		return
	end
	if type(result.readyIn) == "number" then
		UI.setDaily(result.readyIn)
	end
	if result.ok then
		-- the daily streak (Goals): day 1..6 cash, day 7 a free car
		if type(result.car) == "string" then
			UI.popup("DAY 7: FREE CAR", 0, Config.Theme.Accent2)
			UI.toast("Day " .. tostring(result.day) .. " streak: the " .. result.car .. " is yours! It's in your CARS", Config.Theme.Accent2)
		else
			UI.popup("DAY " .. tostring(result.day) .. " STREAK", tonumber(result.amount) or 0, Config.Theme.Accent2)
		end
	else
		UI.toast(tostring(result.message or "Your streak isn't ready yet"), Config.Theme.Warning)
	end
end

local function bindCash()
	local stats = player:WaitForChild("leaderstats", 30)
	local cash = stats and stats:WaitForChild("Cash", 10)
	if cash and cash:IsA("IntValue") then
		UI.setCash(cash.Value)
		cash.Changed:Connect(function(v)
			UI.setCash(v)
			data.Cash = v
		end)
	end
end
task.spawn(bindCash)

---------------------------------------------------------------------
-- Traffic (runs for the rest of the session)
---------------------------------------------------------------------
local function focusPoint(): Vector3?
	local root = Driving.getRoot()
	if root then
		return root.Position
	end
	return camera.CFrame.Position
end

RunService.Heartbeat:Connect(function(dt)
	Traffic.update(dt)
end)

---------------------------------------------------------------------
-- Menu camera: slow fly-through down the main avenue over the traffic
-- (the avenue is an open corridor, so the camera never clips a tower)
---------------------------------------------------------------------
local orbitConn: RBXScriptConnection? = nil
local function startOrbit()
	if orbitConn then
		return
	end
	camera.CameraType = Enum.CameraType.Scriptable
	local travel = 0
	local span = Config.City.HalfExtent * 1.7
	orbitConn = RunService.RenderStepped:Connect(function(dt: number)
		if Driving.cameraHold then
			return -- (another screen has the shot: the workshop, opened from the menu)
		end
		-- Studio previews (Claude's lighting screenshots): a test script parks the menu camera
		local preview = workspace:GetAttribute("PreviewCam")
		if typeof(preview) == "CFrame" and RunService:IsStudio() then
			camera.CFrame = preview
			camera.Focus = preview * CFrame.new(0, 0, -40)
			camera.FieldOfView = 70
			return
		end
		if Config.activeMap() == "Yangon" then
			-- Yangon: a slow circle round Myanmar Plaza, where players start (the server streams it in:
			-- MenuFocus). (19 Nov) The old 150-stud circle ran through the 1:1 Myanmar Centre: the circle is
			-- Shared.MenuShots' ORBIT, checked in open air by the server (a higher one if it fails)
			travel += dt
			local MS = require(Shared:WaitForChild("MenuShots"))
			local o = MS.orbit()
			local pos, centre = MS.orbitAt(o, travel * (math.pi * 2 / o.period))
			camera.CFrame = CFrame.lookAt(pos + Vector3.new(0, math.sin(travel / 9) * 6, 0), centre)
			camera.FieldOfView = 55
			mod("DayCycle").menuAir = os.clock() -- (clear air for the skyline)
			return
		end
		if workspace:FindFirstChild("Riviera") then
			-- Monaco (owner, 2026-11-02: "switch it to monaco now"): a slow circle over the harbour
			-- basin (clear of every building up to 120 studs round it), looking across the water to the
			-- far shore as it turns: the harbour front, the Old Rock, the town on the hill; the server
			-- streams the Riviera in round the menu (StreamFocus)
			travel += dt
			local a = travel * (math.pi * 2 / 160)
			local centre = Vector3.new(13700, 0, 700)
			local off = Vector3.new(math.cos(a), 0, math.sin(a))
			local pos = centre + off * 105 + Vector3.new(0, 82 + math.sin(travel / 9) * 6, 0)
			local across = -(off + Vector3.new(-off.Z, 0, off.X) * 0.35).Unit
			camera.CFrame = CFrame.lookAt(pos, pos + across * 420 + Vector3.new(0, -55, 0))
			camera.FieldOfView = 64
			return
		end
		travel = (travel + dt * 22) % span
		local x = -span / 2 + travel
		local sway = math.sin(travel / 90) * 6
		local pos = Vector3.new(x, 46 + math.sin(travel / 140) * 8, sway)
		camera.CFrame = CFrame.lookAt(pos, Vector3.new(x + 140, 12, sway * 0.3))
		camera.FieldOfView = 62
	end)
end
local function stopOrbit()
	menuAt = nil -- (from here on the streets round the menu can stream out again)
	if orbitConn then
		orbitConn:Disconnect()
		orbitConn = nil
	end
end

phase("settings")
stopLoadingShots()
startOrbit()
UI.showLoading("Filling the streets with traffic...")
UI.fade(false, 0.01)
phase("fade")
-- each step runs on its own and is timed: one that errors or hangs is reported in the Output and
-- the rest still start (a crash in one of them used to leave the loading screen up for good)
local stepTimes = {}
local function startStep(name: string, fn: () -> ())
	local t0 = os.clock()
	local done, ok, err = false, true, nil
	task.spawn(function()
		ok, err = pcall(fn)
		done = true
	end)
	while not done and os.clock() - t0 < 8 do
		task.wait()
	end
	local took = os.clock() - t0
	table.insert(stepTimes, string.format("%s %.2fs", name, took))
	if not done then
		warn(string.format("[CityLegends] startup: %s still busy after %.1f s, going on", name, took))
	elseif not ok then
		warn(string.format("[CityLegends] startup: %s failed: %s", name, tostring(err)))
	end
end
startStep("Traffic", function()
	-- (owner, 2026-11-21: "put more traffic": CarCount 28 -> 46; the low-end 0.5 keeps its 14 cars, TrafficMix.LowEndCars)
	local q = WorldFx.qualityScale()
	local lowCars = require(Shared:WaitForChild("TrafficMix")).LowEndCars
	-- (21 Nov, "make the loading screen load fast") the cars are put out a few a frame behind the menu: placing them
	-- held the start 0.4-2.5 s in Studio Play (a frame every 10 cars at loading-time frame rates)
	task.spawn(function()
		local t0 = os.clock()
		local ok, err = pcall(Traffic.start, if q <= 0.5 then lowCars else math.floor(Config.Traffic.CarCount * math.min(q, 1)), focusPoint)
		if ok then
			print(string.format("[CityLegends] startup: Traffic cars out in %.2fs (in the background)", os.clock() - t0))
		else
			warn("[CityLegends] startup: Traffic failed: " .. tostring(err))
		end
	end)
	-- a phone found low-end after the start drops to the low-end count too (Play test 21 Nov: it kept 46)
	require(script.Parent:WaitForChild("LowEnd")).levelChanged(function()
		local now = WorldFx.qualityScale()
		Traffic.trim(if now < 0.4 then math.floor(lowCars * 0.6) elseif now <= 0.5 then lowCars else math.floor(Config.Traffic.CarCount * math.min(now, 1)))
	end)
end)
startStep("Police", Police.init)
startStep("FireLights", function()
	require(script.Parent:WaitForChild("FireLights")).init() -- (2 Jan 2027) the fire cars' beacons and siren
end)
startStep("FireLadder", function()
	require(script.Parent:WaitForChild("FireLadder")).init() -- (2 Jan 2027) the ladder truck's ladder at a fire
end)
startStep("Crime", function()
	require(script.Parent:WaitForChild("CrimeClient")).init() -- (24 Dec) the lockup, ATMs, robbery calls
end)
startStep("CarJobs", function()
	require(script.Parent:WaitForChild("CarJobsClient")).init() -- (26 Dec) the car jobs' message, parked cars, lock and pay card
end)
startStep("Rob", function()
	require(script.Parent:WaitForChild("RobClient")).init() -- (26 Dec) every robbery's lock, losses and pay card
end)
startStep("Base", function()
	require(script.Parent:WaitForChild("BaseClient")).init() -- (1 Jan 2027) the criminal base, shared/BaseData.On
end)
startStep("Sedona", function()
	require(script.Parent:WaitForChild("LightsOutClient")).init() -- (31 Dec) the bank without power, Config.Robberies.LightsOut
	require(script.Parent:WaitForChild("TrolleyClient")).init() -- (1 Jan 2027) the CB Bank in The Central, Config.Robberies.Trolley
	require(script.Parent:WaitForChild("RedPackClient")).init() -- (1 Jan) the ATMs, Config.Robberies.RedPack
	require(script.Parent:WaitForChild("HumClient")).init() -- (1 Jan) the Gems Museum, Config.Robberies.Hum
	require(script.Parent:WaitForChild("LedRing")).start() -- The Central's round screen
	require(script.Parent:WaitForChild("SedonaClient")).init() -- (30 Dec) the robbery on the rope, Config.Robberies.Sedona
end)
startStep("Heat", function()
	require(script.Parent:WaitForChild("HeatClient")).init() -- (1 Jan) street cameras, signs over the robberies, the price on a head
end)
startStep("Guns", function()
	require(script.Parent:WaitForChild("GunsClient")).init() -- (26 Dec) the two guns
end)
startStep("Poses", function()
	local Poses = require(script.Parent:WaitForChild("Poses")) -- (1 Jan 2027) hands that press, hold, grab, carry
	Poses.low = require(script.Parent:WaitForChild("LowEnd")).on == true
	Poses.init()
	require(script.Parent:WaitForChild("PumpHand")).init() -- (1 Jan) somebody else fills his car
	require(script.Parent:WaitForChild("TaxiGuest")).init() -- (1 Jan) somebody else's taxi guest
end)
startStep("Punch", function()
	require(script.Parent:WaitForChild("Punch")).init() -- (27 Dec) the fist: F, the pad, the phone button
end)
startStep("Truck", function()
	require(script.Parent:WaitForChild("TruckClient")).init() -- (26 Dec) the cash truck and its bags
end)
startStep("Bank", BankClient.init)
startStep("Activities", Activities.init)
startStep("Pedestrians", function()
	Pedestrians.start(WorldFx.qualityScale())
end)
startStep("YangonStreetLife", function()
	require(script.Parent:WaitForChild("YangonStreetLife")).start(WorldFx.qualityScale) -- parked cars and people (Yangon only)
end)
startStep("Look27", function()
	require(script.Parent:WaitForChild("Look27")).apply() -- (26 Dec) clear near air, tighter glow, dark patches under people
end)
startStep("Render37", function()
	require(script.Parent:WaitForChild("Render37")).start(mod("Traffic"), mod("Driving"), mod("DayCycle")) -- (2 Jan 2027) patches under poles, clean wires, lamps on a wet road
end)
startStep("PedHits", function()
	require(script.Parent:WaitForChild("PedHits")).start() -- (26 Nov) cars knock walkers over (ragdolls)
end)
startStep("YangonSignals", function()
	require(script.Parent:WaitForChild("YangonSignals")).start() -- (21 Nov) traffic light poles at the junctions
end)
startStep("YangonMedians", function()
	require(script.Parent:WaitForChild("YangonMedians")).start() -- (21 Nov) the planted middle strip of Pyay Road / Kabar Aye
end)
startStep("YangonRoadside", function()
	require(script.Parent:WaitForChild("YangonRoadside")).start(WorldFx.qualityScale) -- (25 Nov) power poles and overhead wires
end)
startStep("LivingMap", function()
	require(script.Parent:WaitForChild("LivingMap")).start(WorldFx.qualityScale) -- (26 Dec) birds, leaves, wind, night sound
end)
startStep("RoadWear", function()
	require(script.Parent:WaitForChild("RoadWear")).start()
end)
startStep("Knock", function()
	require(script.Parent:WaitForChild("Knock")).init() -- (27 Dec) cars knock lamps, poles, signs and trees over, only to look at
end)
startStep("Chauffeur", ChauffeurClient.init)
startStep("Luxe", function()
	require(script.Parent:WaitForChild("LuxeClient")).init() -- the gem shop and VIP cards, smash-and-grab messages
	-- (18 Nov) the VIP pass's chat tag (the server sets the speaker's "Vip" attribute: Store.lua)
	local TextChatService = game:GetService("TextChatService")
	TextChatService.OnIncomingMessage = function(message: TextChatMessage)
		local props = Instance.new("TextChatMessageProperties")
		local src = message.TextSource
		local who = src and Players:GetPlayerByUserId(src.UserId)
		if who and who:GetAttribute("Vip") == true then
			props.PrefixText = '<font color="#FFD66E">[VIP]</font> ' .. message.PrefixText
		end
		return props
	end
	-- (26 Dec) the open chat lay over CARS, JOBS, SHOP and MENU and took their taps. Phones: it opens in the empty space
	-- under them, between the cash and the steering. PC: Roblox's own place (the column leaves no room), closed at
	-- the start (its icon or "/" opens it; MENU stays free then).
	-- Only on the driving screen, never over a menu
	local window = TextChatService:WaitForChild("ChatWindowConfiguration", 5) :: ChatWindowConfiguration?
	local bar = TextChatService:WaitForChild("ChatInputBarConfiguration", 5) :: ChatInputBarConfiguration?
	if window and bar then
		if UI.isTouch then
			window.VerticalAlignment = Enum.VerticalAlignment.Center
		else
			local StarterGui = game:GetService("StarterGui")
			task.spawn(function()
				for _ = 1, 40 do -- (Roblox's chat may not be there yet)
					if pcall(StarterGui.SetCore, StarterGui, "ChatActive", false) then
						break
					end
					task.wait(0.25)
				end
			end)
		end
		local hud = UI.screen()
		local Pack = require(script.Parent:WaitForChild("PackKit"))
		task.spawn(function()
			while true do
				local on = hud.Enabled and not UI.isGarageOpen() and not Pack.isUp() and not UI.fireInCar
				if window.Enabled ~= on then
					window.Enabled = on
					bar.Enabled = on
				end
				task.wait(0.25)
			end
		end)
	end
end)
startStep("Minimap", function()
	require(script.Parent:WaitForChild("Minimap")).start() -- round minimap, top right (N toggles)
end)
startStep("KeyList", function() -- (2 Jan 2027) the keys of the car on the right edge, keyboards only
	require(script.Parent:WaitForChild("KeyList")).start({ info = (Driving :: any).keyInfo, hidden = function()
		return settings.HideKeys == true
	end, mapLow = function()
		return (require(script.Parent:WaitForChild("Minimap")) :: any).getCorner() == "BottomRight"
	end })
end)
startStep("RoadLine", function() -- (1 Jan 2027) the way to go as arrows on the road
	require(script.Parent:WaitForChild("RoadLine")).start({ driving = Driving.getRoot, small = UI.isTouch })
end)
startStep("FarRoad", function() -- (1 Jan 2027) a plain road far ahead, under the real one, until that one has come
	require(script.Parent:WaitForChild("FarRoad")).start({ driving = Driving.getRoot, small = UI.isTouch, wet = function()
		return (Driving :: any).wet or 0
	end })
end)
startStep("PlayerDots", function()
	require(script.Parent:WaitForChild("PlayerDots")).init() -- (27 Dec) the other players on the round map and the big map
end)
startStep("WalkFloor", function()
	-- (1 Jan 2027) pavements that carry a wheel, only round the player
	task.spawn(function()
		local map = workspace:WaitForChild("Yangon1to1", 60)
		local roads = map and map:WaitForChild("Roads", 60)
		if roads then
			require(script.Parent:WaitForChild("WalkFloor")).start(roads)
		end
	end)
end)
startStep("CabinLife", function()
	require(script.Parent:WaitForChild("CabinLife")).init() -- (1 Jan 2027) the passenger's view, the rear screens, the bounce key, the line of light
end)
startStep("Rewards", function()
	require(script.Parent:WaitForChild("RewardsClient")).init() -- Legends Rewards: the REWARDS pill, the rewards screen, the wheels
end)
startStep("PhotoMode", function()
	require(script.Parent:WaitForChild("PhotoMode")).init()
end)
startStep("Goals", function()
	require(script.Parent:WaitForChild("GoalsClient")).init()
end)
startStep("Places", function()
	require(script.Parent:WaitForChild("PlacesClient")).init() -- (1 Jan 2027) the shop fronts of the malls
end)
startStep("Work", function()
	require(script.Parent:WaitForChild("WorkClient")).init() -- (1 Jan 2027) the hands-on jobs: cafe, electrician, firefighter, cleaner, car dealer
end)
startStep("Crew", function()
	require(script.Parent:WaitForChild("CrewClient")).init() -- (2 Jan 2027) the radio of your department
end)
startStep("RankStrip", function()
	require(script.Parent:WaitForChild("RankStrip")).init() -- (2 Jan 2027) your callsign and rank at work
end)
startStep("EmergencySwitch", function()
	require(script.Parent:WaitForChild("EmergencySwitch")).init() -- (2 Jan 2027) the red switch on a police or fire car's dash
end)
startStep("Jobs", function()
	require(script.Parent:WaitForChild("JobsClient")).init() -- the Job Center screen, the job bar, job targets (2026-11-18)
end)
startStep("Offers", function()
	require(script.Parent:WaitForChild("OffersClient")).init() -- (19 Nov) Starter Pack card, Double Pay link, store measuring
end)
startStep("Guide", function()
	require(script.Parent:WaitForChild("Guide")).init() -- (24 Nov) the new-player guide: one-line hints, the arrow, the next goal
end)
startStep("Housing", function()
	require(script.Parent:WaitForChild("HousingClient")).init() -- Legends Realty, claiming lots, the house menu
end)
startStep("Challenges", function()
	require(script.Parent:WaitForChild("ChallengesClient")).init() -- drifts, speed traps, jumps, leaderboard (B)
end)
startStep("Trailers", function()
	require(script.Parent:WaitForChild("TrailerClient")).init()
end)
startStep("Doors", function()
	require(script.Parent:WaitForChild("CarDoors")).init() -- (2026-11-08) scissor doors (Config.Doors)
end)
startStep("Care", function()
	require(script.Parent:WaitForChild("CareClient")).init()
	require(script.Parent:WaitForChild("DamageFx")).init()
end)
print("[CityLegends] startup: " .. table.concat(stepTimes, ", "))
phase("steps")
-- (owner, 2026-11-21: the loading screen now stays up until the main menu opens, at the end of this script)

---------------------------------------------------------------------
-- Spawning / garage
---------------------------------------------------------------------
-- (2026-11-04) is this my car, to get straight into? Asked for here, or brought out by the server on
-- its own (a test drive starting or ending). SpawnedAt is when it came out, so a car of yours
-- streaming back in later doesn't pull you into it
local function driveNow(model: Instance): boolean
	if model:GetAttribute("Owner") ~= player.UserId then
		return false
	end
	local at = model:GetAttribute("SpawnedAt")
	return pendingAttach or (type(at) == "number" and workspace:GetServerTimeNow() - at < 20)
end
-- (after loading; the cars need it, so keep asking, with a warning each time it's late)
local playerCars = workspace:WaitForChild("PlayerCars", 30) :: Folder?
while not playerCars do
	warn("[CityLegends] no PlayerCars folder in Workspace yet")
	playerCars = workspace:WaitForChild("PlayerCars", 30) :: Folder?
end

-- a car arrives in pieces: wait for all of them (the server counts them), or the body goes on
-- before the wheel joints are there and the car drives on without wheels
local function waitWhole(model: Instance)
	model:WaitForChild("Chassis", 5)
	local pieces = model:GetAttribute("Pieces")
	local deadline = os.clock() + 8
	while type(pieces) == "number" and #model:GetDescendants() < pieces and os.clock() < deadline do
		task.wait(0.05)
	end
	task.wait()
end

-- every player's car gets the smooth body locally
local function skinPlayerCar(model: Instance)
	if model:IsA("Model") then
		waitWhole(model)
		local okSkin, errSkin = pcall(CarSkin.apply, model, false)
		if not okSkin then
			warn("[CityLegends] car skin failed:", errSkin)
		end
	end
end
for _, existing in playerCars:GetChildren() do
	task.spawn(skinPlayerCar, existing)
end
playerCars.ChildAdded:Connect(function(model)
	if not driveNow(model) then
		skinPlayerCar(model)
	end
end)

local BODY_MAX_WAIT = 15 -- (24 Dec: was 6; a slow line showed four wheels; it is ~1 s as a rule) s after the car came out: then it is shown with whatever has loaded
local arrivedYet = false
local driveAskedAt = 0 -- (os.clock of the last drive request: the spawn's load time is printed)
local function tryAttach(model: Instance)
	if model:IsA("Model") and driveNow(model) then
		pendingAttach = false
		attaching = true
		local tArrived = os.clock()
		local jumped = isJump(model:GetPivot().Position)
		waitWhole(model)
		local okSkin, errSkin = pcall(CarSkin.apply, model, false)
		if not okSkin then
			warn("[CityLegends] car skin failed:", errSkin)
		end
		-- (24 Dec) the body's meshes load during the wait for the streets: no more car that is four wheels for 3 s
		local bodyIn = false
		task.spawn(function()
			loadFirst("the car that came out", { model })
			bodyIn = true
		end)
		stopOrbit()
		OnFoot.reset()
		Traffic.clearAround(model:GetPivot().Position, 35)
		Audio.waitReady(5) -- (the sound check runs in the background since 21 Nov: the engine's id comes from it)
		local okAttach, errAttach = pcall(Driving.attach, model)
		if not okAttach then
			attaching = false
			warn("[CityLegends] getting into the car failed:", errAttach)
			UI.hideLoading()
			UI.fade(false, 0.3)
			UI.toast("Could not get into the car, try again", Config.Theme.Danger)
			return -- (the watchdog brings the menu back)
		end
		-- (the streets round the car finish loading behind the loading screen, the car held)
		Driving.loadHold = true
		local quick = UI.quickSwap and not jumped -- (26 Dec: a car job's car change on the spot, behind a short black: CarJobsClient)
		if not quick then
			waitForMap("Loading the streets...", jumped, model:GetPivot().Position)
		end
		while not bodyIn and os.clock() - tArrived < (if quick then 1 else BODY_MAX_WAIT) and (quick or UI.loadingWaiting()) do
			task.wait(0.05)
		end
		Driving.loadHold = false
		-- (the first car of a visit: you start on foot in the casino's garden)
		if not arrivedYet then
			arrivedYet = true
			if not player:GetAttribute("TestDrive") then
				OnFoot.arrive()
			end
		end
		UI.hideLoading()
		print(string.format("[CityLegends] car spawn: asked -> car %.2fs, car -> driving %.2fs", tArrived - driveAskedAt, os.clock() - tArrived))
		UI.showHud(true)
		if warm then
			task.delay(5, warm.Destroy, warm)
			warm = nil
		end
		attaching = false
		UI.setCameraLabel(Driving.cameraMode)
		UI.fade(false, 0.5)
		remote("TrackPush", "RemoteEvent"):FireServer("driving", os.clock() - driveAskedAt) -- (Track counts a visit's first)
	end
end
playerCars.ChildAdded:Connect(tryAttach)

-- stealFrom: a parked car in a tower garage (Parking): the server swaps it for a drivable one
local driveRequest = 0
-- asked: the server brings one already (27 Dec: the patrol car, menuApi.side)
local function requestDrive(id: string, stealFrom: Model?, asked: boolean?)
	if player:GetAttribute("Lockup") then
		UI.toast("You're in the lockup", Config.Theme.Warning)
		return
	end
	driveRequest += 1
	local my = driveRequest
	pendingAttach = true
	driveAskedAt = os.clock()
	-- (21 Nov) asked first, then the fade: the server's spawn runs while the screen goes black
	if stealFrom then
		(remotes:WaitForChild("StealCar") :: RemoteEvent):FireServer(stealFrom)
	elseif not asked then
		data.Selected = id
		SpawnCar:FireServer(id)
		-- (1 Jan 2027) its body's meshes and pictures come while the server brings the car, not after
		task.spawn(function()
			local models = ReplicatedStorage:FindFirstChild("CarModels", true)
			local name = id ~= "" and require(Shared:WaitForChild("Cars")).modelOf(id)
			local body = models and name and (models:FindFirstChild(name .. "@doors", true) or models:FindFirstChild(name, true))
			if body then
				loadFirst("the car asked for", { body })
			end
		end)
	end
	UI.fade(true, 0.3)
	-- safety: if the car is already there (rare race) attach to it
	task.delay(0.5, function()
		if pendingAttach then
			local existing = playerCars:FindFirstChild(player.Name)
			if existing and (not asked or existing:GetAttribute("JobCar")) then
				tryAttach(existing)
			end
		end
	end)
	-- (2026-11-04) longer than the server's streaming wait (6 s, Main.server's spawnFor): this used to
	-- give up first on a slow phone. With no car and no avatar there's nothing left on screen to try
	-- again with, so the menu comes back
	task.delay(15, function()
		if pendingAttach and my == driveRequest then
			pendingAttach = false
			if player:GetAttribute("PickCar") then
				return -- (27 Dec: no car yet, the pick of three is up: client/RoundClient)
			end
			UI.fade(false, 0.3)
			UI.toast("Could not spawn the car, try again", Config.Theme.Danger)
			if not Driving.isDriving() and not player.Character then
				showMenu()
			end
		end
	end)
end

-- the towers' garages: parked cars get their real bodies, and a finished "Steal" hold drives one off
task.spawn(function() -- (not waited for: without the folder every player stood 30 s before the menu)
	local parkedFolder = workspace:WaitForChild("ParkedCars", 60)
	if not parkedFolder then
		return
	end
	local function skinParked(model: Instance)
		if model:IsA("Model") then
			task.delay(1, function()
				if model.Parent then
					pcall(CarSkin.apply, model, false, true)
				end
			end)
		end
	end
	for _, m in parkedFolder:GetChildren() do
		skinParked(m)
	end
	parkedFolder.ChildAdded:Connect(skinParked)
	-- the parked cars' bodies are only drawn near you (they're down in the towers' basements;
	-- 24 full car models drawn from across the city cost frames: owner 2026-10-24, optimise)
	task.spawn(function()
		local stored: { [Model]: Instance } = {}
		while true do
			task.wait(0.5)
			local cam = workspace.CurrentCamera.CFrame.Position
			for _, m in parkedFolder:GetChildren() do
				if m:IsA("Model") then
					local near = (m:GetPivot().Position - cam).Magnitude < 320
					local skin = m:FindFirstChild("Skin")
					if not near and skin then
						stored[m] = skin
						skin.Parent = nil
					elseif near and not skin and stored[m] then
						stored[m].Parent = m
						stored[m] = nil
					end
				end
			end
			for m in stored do
				if not m.Parent then
					stored[m] = nil
				end
			end
		end
	end)
end)
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt: ProximityPrompt)
	if prompt.Name ~= "StealCar" or not OnFoot.active then
		return
	end
	local model = prompt:FindFirstAncestorOfClass("Model")
	local id = if model then model:GetAttribute("CarId") else nil
	if model and type(id) == "string" then
		requestDrive(id, model)
	end
end)

-- the Novotel Yangon Max: the valet takes your car at the bay and brings it back to the door
startStep("Hotel", function()
	require(script.Parent:WaitForChild("HotelClient")).init(requestDrive)
end)
startStep("Customs", function()
	require(script.Parent:WaitForChild("CustomsClient")).init() -- Optima Werkz (after the hotel: it chains the drive action)
end)
-- car levels, Car Points and the parts screen (2026-11-03; the garage's UPGRADE, the HUD strip)
startStep("Plates", function()
	require(script.Parent:WaitForChild("PlateClient")).init() -- (2026-11-19) Myanmar number plates, the Plate Office
end)
startStep("CarUpgrades", function()
	require(script.Parent:WaitForChild("CarUpgrades")).init()
end)
startStep("Workshop", function()
	require(script.Parent:WaitForChild("Workshop")).init() -- the parts screen, its room and the Part Shop (2026-11-06)
end)

-- island houses: a bay car's "Drive" spawns it on the driveway (the server picks the spot)
task.spawn(HouseClient.init, function(id: string)
	mod("CarsPage").close()
	requestDrive(id)
end)

-- Rider Auto, the dealership: its prompts open the buy screen, and cars leave by its bay
local DealerOpen = remote("DealerOpen", "RemoteEvent") :: RemoteEvent
local DealerCall = remote("DealerCall", "RemoteFunction") :: RemoteFunction

-- (1 Jan 2027, owner: "opening guis ... takes time") MY CARS and the dealer open with what we know and ask the server behind them.
-- -> true when it has other cars than we showed
local function askData(): boolean
	local was = data
	local ok, fresh = pcall(GetData.InvokeServer, GetData)
	if not ok or type(fresh) ~= "table" then
		return false
	end
	data = fresh
	if fresh.Selected ~= was.Selected or #(fresh.Owned or {}) ~= #(was.Owned or {}) then
		return true
	end
	for _, id in fresh.Owned or {} do -- (its order is another one every time)
		if not table.find(was.Owned, id) then
			return true
		end
	end
	return false
end

-- MY CARS: from the HUD (CARS, G) or the start screen
local function openGarage(fromMenu: boolean)
	local callbacks: any = {
		drive = function(id: string)
			requestDrive(id)
		end,
		close = function()
			if fromMenu and not Driving.isDriving() and not OnFoot.active then
				showMenu()
			end
		end,
		-- (24 Dec) the HUD has no DEALER button any more: MY CARS leads there. Not from the start screen: the
		-- dealer menu needs you in the world to come back to
		jobs = function() -- (the TEAM CARS tab, without a team)
			UI.onJobsButton()
		end,
		buyCars = if Driving.isDriving() or OnFoot.active
			then function(id: string?)
				if UI.onDealerButton then
					(UI.onDealerButton :: any)(id)
				end
			end
			else nil,
	}
	mod("CarsPage").show(data, callbacks)
	local page = UI.garageFrame
	task.spawn(function()
		if askData() and page and UI.garageFrame == page and page.Parent then
			mod("CarsPage").show(data, callbacks, true)
		end
	end)
end

-- a brand level up (Brands): what it gives
do
	local HttpService = game:GetService("HttpService")
	local function read(): { [string]: number }
		local raw = player:GetAttribute("BrandLevels")
		local ok, t = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		return if ok and type(t) == "table" then t else {}
	end
	local known = read()
	player:GetAttributeChangedSignal("BrandLevels"):Connect(function()
		local now = read()
		for brand, lvl in now do
			if type(lvl) == "number" and lvl > (tonumber(known[brand]) or 1) then
				local off = math.floor((1 - Config.brandCustomsMult(lvl)) * 100 + 0.5)
				UI.popup(brand .. " BRAND LV " .. lvl, 0, Config.Theme.Accent2)
				UI.toast(off .. "% off at Optima Werkz", Config.Theme.Accent2)
			end
		end
		known = now
	end)
end

-- a test drive's time running out: a word at 1 minute, 30 and 10 seconds, and when it's over
task.spawn(function()
	local said: { [number]: boolean } = {}
	local lastEnds: number? = nil
	while true do
		task.wait(0.5)
		local model = Driving.getModel()
		local ends = if model then model:GetAttribute("TestEnds") else nil
		if type(ends) == "number" then
			if ends ~= lastEnds then
				lastEnds = ends
				table.clear(said)
			end
			local left = ends - workspace:GetServerTimeNow()
			for _, mark in { 60, 30, 10 } do
				if left <= mark and left > mark - 2 and not said[mark] then
					said[mark] = true
					UI.toast("Test drive: " .. mark .. " seconds left", Config.Theme.Accent2)
				end
			end
			if left <= 0 and not said[0] then
				said[0] = true
				UI.toast("Test drive over: back in your own car", Config.Theme.Accent2)
			end
		end
	end
end)

-- the dealer menu (owner, 2026-10-31: like Midnight Racing's, DealerMenu)
local DealerMenu = require(script.Parent:WaitForChild("DealerMenu"))
local function openDealer(carId: any)
	if DealerMenu.isOpen() or UI.isGarageOpen() then
		return
	end
	DealerMenu.open(data, {
		buy = function(id: string, colour: number?)
			local result = BuyCar:InvokeServer(id, colour)
			if result and result.data then
				data = result.data
			end
			if result and result.ok then
				require(script.Parent:WaitForChild("SoundPlay")).play("Keys", 1)
			end
			return result or { ok = false, message = "Server did not respond" }
		end,
		testDrive = function(id: string)
			-- (the server starts it at the drive-out bay itself; driveNow gets you in)
			local ok, result = pcall(function()
				return (remotes:WaitForChild("TestDrive") :: RemoteFunction):InvokeServer(id)
			end)
			if ok and type(result) == "table" then
				return result
			end
			return { ok = false, message = "Server did not respond" }
		end,
		drive = function(id: string)
			-- out of the dealership's drive-out bay
			pcall(function()
				DealerCall:InvokeServer("door")
			end)
			requestDrive(id)
		end,
	}, if type(carId) == "string" then carId else nil)
	task.spawn(function()
		if askData() then
			DealerMenu.fresh(data)
		end
	end)
end
DealerOpen.OnClientEvent:Connect(openDealer)
startStep("Showrooms", function()
	require(script.Parent:WaitForChild("ShowroomCars")).init(openDealer)
end)
-- (19 Nov, owner: easy to find) the HUD's DEALER button: the same screen from anywhere (buying and
-- test drives are allowed away from the showroom; the server still checks them)
UI.onDealerButton = function(id: any)
	openDealer(if type(id) == "string" then id else nil) -- (a car: MY CARS' empty place leads to it)
end

-- the main menu (owner, 2026-11-02: big tiles, CAMPAIGN / CARS / STORE): the start screen, and
-- from the HUD's MENU button (it replaced SETTINGS) while you play
MainMenu = require(script.Parent:WaitForChild("MainMenu"))
local FastTravel = remote("FastTravel", "RemoteFunction") :: RemoteFunction
local ClaimStarter = remote("ClaimStarter", "RemoteFunction") :: RemoteFunction
local menuApi = {
	getData = function()
		return data
	end,
	refresh = function()
		local fresh = GetData:InvokeServer()
		if fresh then
			data = fresh
		end
		return data
	end,
	drive = function(id: string)
		requestDrive(id)
	end,
	-- fast travel (the server checks it and says where): the car, or you on foot, onto the spot;
	-- from the start screen your car comes out there
	travel = function(spotId: string)
		local ok, result = pcall(function()
			return FastTravel:InvokeServer(spotId)
		end)
		if not ok or type(result) ~= "table" then
			return { ok = false, message = "The server didn't answer, try again" }
		end
		if not result.ok or typeof(result.cf) ~= "CFrame" then
			return result
		end
		local cf: CFrame = result.cf
		MainMenu.close()
		-- the ground there has to have reached this game first (streaming): wait for it, then sit
		-- the car or you on it
		local function ground(): RaycastResult?
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			rp.FilterDescendantsInstances = { playerCars, player.Character :: any, workspace.CurrentCamera }
			-- (only solid ground: the far-city stand-in's ground is there before the real one streams in)
			rp.RespectCanCollide = true
			rp.IgnoreWater = true
			return workspace:Raycast(cf.Position + Vector3.new(0, 40, 0), Vector3.new(0, -120, 0), rp)
		end
		local function settle(): boolean
			local deadline = os.clock() + 12 -- (1 Jan 2027: was 6, after up to 8 on the server; the server answers at once now)
			local hit = ground()
			while not hit and os.clock() < deadline do
				task.wait(0.1)
				hit = ground()
			end
			-- (ground far under the spot: it's over water or a drop; don't put anyone there)
			if hit and hit.Position.Y > cf.Position.Y - 8 then
				cf = CFrame.new(hit.Position) * cf.Rotation
				return true
			end
			return false
		end
		if Driving.isDriving() then
			UI.fade(true, 0.25) -- (it returns once black: the extra 0.3 s wait after it is gone, 21 Nov)
			if not settle() then
				UI.fade(false, 0.3)
				UI.toast("Can't put the car there right now, try again", Config.Theme.Danger)
				return result
			end
			local jumped = isJump(cf.Position)
			Driving.teleport(cf)
			Traffic.clearAround(cf.Position, 35)
			Driving.loadHold = true
			waitForMap("Loading the streets...", jumped, cf.Position)
			Driving.loadHold = false
			UI.hideLoading()
			UI.fade(false, 0.4)
		elseif OnFoot.active and player.Character then
			UI.fade(true, 0.25) -- (it returns once black: the extra 0.3 s wait after it is gone, 21 Nov)
			if settle() and player.Character then
				local jumped = isJump(cf.Position)
				player.Character:PivotTo(cf + Vector3.new(0, 3, 0))
				waitForMap("Loading the streets...", jumped, cf.Position)
				UI.hideLoading()
			else
				UI.toast("Can't put you there right now, try again", Config.Theme.Danger)
				task.wait(0.5)
			end
			UI.fade(false, 0.4)
		elseif result.spawn and data.Selected then
			requestDrive(data.Selected)
		end
		return result
	end,
	claim = function(id: string)
		local ok, result = pcall(function()
			return ClaimStarter:InvokeServer(id)
		end)
		if not ok or type(result) ~= "table" then
			return { ok = false, message = "The server didn't answer, try again" }
		end
		if result.ok and type(result.data) == "table" then
			data = result.data
			require(script.Parent:WaitForChild("SoundPlay")).play("Keys", 1)
		end
		return result
	end,
	-- (27 Dec) the side tapped on CHOOSE YOUR SIDE (server/Round.lua says what comes next). quiet: only tell the server
	side = function(which: string, quiet: boolean?)
		local function ask(): any
			local ok, r = pcall(function()
				return (remotes:WaitForChild("RoundCall", 10) :: RemoteFunction):InvokeServer(which)
			end)
			return if ok and type(r) == "table" then r else { ok = false, message = "The server didn't answer, try again" }
		end
		if quiet then
			task.spawn(ask)
			return
		end
		local start = not Driving.isDriving() and not OnFoot.active
		MainMenu.close()
		task.spawn(UI.fade, true, 0.25)
		local r = ask()
		if not r.ok then
			UI.fade(false, 0.3)
			UI.toast(tostring(r.message or "Try again"), Config.Theme.Warning)
			if start then
				showMenu()
			end
		elseif r.go == "car" then
			local car = playerCars:FindFirstChild(player.Name)
			if not (car and car:GetAttribute("JobCar")) then -- (it can be here before the answer: tryAttach has it then)
				requestDrive("", nil, true)
			end
		elseif r.go == "cell" then
			-- (client/JailClient puts you on your feet in there and takes the black away)
			arrivedYet = true
			stopOrbit()
			-- (27 Dec, seen in a Play on a slow line: his avatar took half a minute, and after 6 s the watchdog put the start menu
			-- over the cell) up to 40 s, and after 3 s the loading screen instead of plain black
			toCell = true
			local since, shown = os.clock(), false
			while not OnFoot.active and os.clock() - since < 40 do
				if not shown and os.clock() - since > 3 then
					shown = true
					UI.showLoading("Loading the streets...")
				end
				task.wait(0.1)
			end
			toCell = false
			if shown then
				UI.hideLoading()
			end
			if OnFoot.active then
				UI.showHud(true)
			elseif not Driving.isDriving() then
				UI.fade(false, 0.3)
				showMenu()
			end
		elseif not start then
			UI.fade(false, 0.3)
		elseif data.Claimed ~= false then
			requestDrive(data.Selected)
		else
			UI.fade(false, 0.3)
			showMenu()
			task.defer(MainMenu.show, "CLAIM") -- (after the page the start menu opens by itself)
		end
	end,
	-- (1 Jan 2027) a job taken on the JOBS page: the server brings you to its place (server/JobTravel.lua), behind a short black.
	-- Returns the server's answer; refused = nothing happened, the page stays
	job = function(id: string): any
		local start = not Driving.isDriving() and not OnFoot.active
		local was, wasCar = player.Character, playerCars:FindFirstChild(player.Name)
		local wasAt = camera.CFrame.Position
		task.spawn(UI.fade, true, 0.25)
		local ok, r = pcall(function()
			return FastTravel:InvokeServer("job:" .. id)
		end)
		if not ok or type(r) ~= "table" then
			r = { ok = false, message = "The server didn't answer, try again" }
		end
		if not r.ok or not r.base then
			UI.fade(false, 0.3)
			return r
		end
		MainMenu.close()
		if r.foot then
			arrivedYet = true
			if start then
				stopOrbit()
			end
			-- (the server stands you up at the post: wait for that body, then for the place round it)
			local since = os.clock()
			local there = false
			while not there and os.clock() - since < 12 do
				task.wait(0.1)
				local char = player.Character
				local root = char and (char :: Model):FindFirstChild("HumanoidRootPart") :: BasePart?
				there = OnFoot.active and root ~= nil and (char ~= was or typeof(r.at) ~= "Vector3" or (root.Position - r.at).Magnitude < 60)
			end
			if there then
				waitForMap("Loading the streets...", start or typeof(r.at) ~= "Vector3" or (r.at - wasAt).Magnitude > JUMP_FAR, r.at) -- (a job round the corner is no jump)
				UI.hideLoading()
				UI.showHud(true)
			elseif not Driving.isDriving() and not OnFoot.active then
				showMenu()
			end
			UI.fade(false, 0.4)
		else
			local car = playerCars:FindFirstChild(player.Name)
			if not car or car == wasCar then
				requestDrive("", nil, true) -- (it takes the black away)
			end
		end
		return r
	end,
	settings = settings,
	saveSettings = function()
		SaveSettings:FireServer(settings)
	end,
	openGoals = function()
		if UI.onGoalsButton then
			UI.onGoalsButton()
		end
	end,
	openMarket = function()
		require(script.Parent:WaitForChild("MarketUI")).open()
	end,
	openPhoto = function()
		if UI.onPhotoButton then
			UI.onPhotoButton()
		end
	end,
	-- (owner, 26 Nov: "in the main menu, make the cars tab same with the side button cars tab in game")
	openCars = function()
		MainMenu.close()
		openGarage(true)
	end,
}
MainMenu.init(menuApi)
;(require(script.Parent:WaitForChild("RobClient")) :: any).travel = menuApi.travel -- (27 Dec) NEXT on the pay card, Config.Robberies.Jump
MainMenu.applySettings(settings)

-- Studio test hook (Claude's driving tests): player attribute TestCar = a car id drives it out
if RunService:IsStudio() then
	player:GetAttributeChangedSignal("TestCar"):Connect(function()
		local id = player:GetAttribute("TestCar")
		if type(id) == "string" and id ~= "" then
			if MainMenu.isOpen and MainMenu.isOpen() then
				MainMenu.close()
			end
			requestDrive(id)
		end
	end)
	-- TestTravel = a fast travel spot id (TravelSpots): the menu's fast travel, timed in the Output ("map wait")
	player:GetAttributeChangedSignal("TestTravel"):Connect(function()
		local id = player:GetAttribute("TestTravel")
		if type(id) == "string" and id ~= "" then
			player:SetAttribute("TestTravel", nil)
			local t0 = os.clock()
			local result = menuApi.travel(id)
			print(string.format("[CityLegends] fast travel %s: %.2fs (%s)", id, os.clock() - t0, tostring(result and result.ok)))
		end
	end)
end

startStep("ShopLight", function()
	require(script.Parent:WaitForChild("ShopLight")).init(WorldFx.lampsAreLit) -- (31 Dec) open shops light the pavement
end)

startStep("Round", function()
	require(script.Parent:WaitForChild("RoundClient")).init() -- (27 Dec) the first car after the prison, the next robbery
end)

if settings.HideKeys then
	UI.toggleControls(false)
end
UI.onMenuButton = MainMenu.toggle
-- (19 Nov) the HUD's SHOP button: the same as the cash pill's +
UI.onShopButton = function()
	UI.onCashPlus()
end
UI.onCashPlus = function(tab: string?)
	if not MainMenu.isOpen() then
		MainMenu.open(false)
	end
	MainMenu.show("STORE", tab)
end
-- (19 Nov, owner: jobs like Southwest Florida) the HUD's JOBS icon, the job bar and the Job Center kiosk
UI.onJobsButton = function()
	if not MainMenu.isOpen() then
		MainMenu.open(false)
	end
	MainMenu.show("JOBS")
end
-- (24 Dec) a tap on the minimap: the big map. (1 Jan 2027) you drive on behind it; the same tap shuts it
mod("Minimap").onOpen = function()
	if not MainMenu.isOpen() then
		MainMenu.map()
	end
end
local boardOpen = false
UI.onLeaderboard = function()
	if not MainMenu.isOpen() then
		MainMenu.open(false)
		MainMenu.show("LEADERBOARD")
		boardOpen = true
	elseif boardOpen then -- (1 Jan: the same key closes it again; it used to hold the car)
		MainMenu.close()
		boardOpen = false
	end
end

showMenu = function()
	UI.showHud(false)
	-- (the server streams the menu's part of the map in again: the Riviera)
	pcall(function()
		(remotes:WaitForChild("MenuFocus", 5) :: RemoteEvent):FireServer()
	end)
	startOrbit()
	MainMenu.open(true)
end

local function toggleGarage()
	if UI.isGarageOpen() then
		mod("CarsPage").close()
	else
		openGarage(false)
	end
end
UI.onGarageButton = toggleGarage
UI.onCameraButton = function()
	Driving.toggleCamera()
end

-- the car stock market (K or the MARKET button)
if Config.Market.Enabled then
	local MarketUI = require(script.Parent:WaitForChild("MarketUI"))
	startStep("Market", MarketUI.init)
	UI.onMarketButton = MarketUI.toggle
end

-- put your car away (owner, 2026-10-23: "add a function to despawn car"): out of it first if
-- you're in it, then the server removes it; G brings one back from the garage
local despawnRemote = remote("DespawnCar", "RemoteEvent") :: RemoteEvent
local function despawnCar()
	if Driving.isDriving() then
		OnFoot.getOut()
		if Driving.isDriving() then
			return -- couldn't get out (too fast): OnFoot said why
		end
	end
	if not OnFoot.active then
		return
	end
	despawnRemote:FireServer()
	UI.toast("Car put away · G for the garage", Config.Theme.Accent)
end
UI.onDespawnButton = despawnCar

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.G and (Driving.isDriving() or OnFoot.active) then
		toggleGarage()
	elseif input.KeyCode == Enum.KeyCode.Delete then
		despawnCar()
	end
end)

-- (1 Jan 2027) DRIVE with a job on foot kept from last time: the server stands you at its place, no car comes
OnFoot.onStood = function()
	if not pendingAttach then
		return -- (the JOBS page waits for it itself)
	end
	pendingAttach = false
	driveRequest += 1
	arrivedYet = true
	stopOrbit()
	local char = player.Character
	waitForMap("Loading the streets...", true, if char then char:GetPivot().Position else nil)
	UI.hideLoading()
	UI.showHud(true)
	UI.fade(false, 0.4)
end

-- (19 Nov) back from the idle rejoin at a job post (server/Jobs.lua stood you at your post, on duty):
-- no start menu, the on-foot HUD
local function rejoinedAtPost()
	arrivedYet = true
	MainMenu.close()
	stopOrbit()
	OnFoot.footMode()
	UI.hideLoading()
	UI.showHud(true)
	UI.fade(false, 0.3)
	UI.toast("Back at your post: still on duty", Config.Theme.Accent2)
end
player:GetAttributeChangedSignal("JobRejoined"):Connect(function()
	if player:GetAttribute("JobRejoined") then
		task.spawn(rejoinedAtPost)
	end
end)
-- startup is over (owner, 2026-11-21): SKIP hides the loading screen again; the menu opens under it first, so
-- there is never a bare view in between (the watchdog started near the top of this script)
UI.setLoadingHold(false)
if player:GetAttribute("JobRejoined") then
	task.spawn(rejoinedAtPost)
else
	showMenu()
	UI.hideLoading()
end
phase("menu")
print("[CityLegends] startup phases: " .. table.concat(phaseLog, ", "))
remote("TrackPush", "RemoteEvent"):FireServer("loaded", os.clock() - startT0)
