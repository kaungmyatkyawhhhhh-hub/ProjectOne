--[[
	CarJobsClient (26 Dec 2026): the screen and the parked cars of the car jobs (server/CarJobs.lua decides everything that pays;
	numbers and places: shared/CarJobData.lua).
	  * the message: two cars to choose from at the top (picture in its paint, half the plate, the pay). 1 / 2 on a keyboard,
	    d-pad left / down on a controller
	  * the job's tile under the round map: what to find, the clock; on the drive the pay (it falls red with every hit and
	    climbs with every close pass). No words over the road
	  * six parked cars on the street, drawn on this player's game only: two car models in all, so a phone loads little.
	    The one you are beside shows its plate big above it
	  * the lock and the pay card are client/RobCards.lua (every robbery uses them too)
	Nothing runs while there is no job.
]]

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Cars = require(Shared:WaitForChild("Cars"))
local CarBuilder = require(Shared:WaitForChild("CarBuilder"))
local Plates = require(Shared:WaitForChild("Plates"))
local D = require(Shared:WaitForChild("CarJobData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local OnFoot = require(script.Parent:WaitForChild("OnFoot"))
local Minimap = require(script.Parent:WaitForChild("Minimap"))
local Activities = require(script.Parent:WaitForChild("Activities"))
local MarketKit = require(script.Parent:WaitForChild("MarketKit"))
local CarSkin = require(script.Parent:WaitForChild("CarSkin"))
local CustomsClient = require(script.Parent:WaitForChild("CustomsClient"))
local StreetLife = require(script.Parent:WaitForChild("YangonStreetLife"))
local RobCards = require(script.Parent:WaitForChild("RobCards"))

local CarJobsClient = {}

local player = Players.LocalPlayer
local new, tween = Pack.new, UI.kit.tween
local touch = UI.isTouch
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local call: RemoteFunction
local job: any = nil -- the server's last word on the job (kind "job")
local turn = 0 -- (goes up with every new job: what is left of the last one stops)

-- phones are drawn at 390 high, PC at 900
local function q(pc: number, ph: number): number
	return if touch then ph else pc
end

local function ask(what: string, arg: any?): any
	local ok, res = pcall(function()
		return call:InvokeServer(what, arg)
	end)
	return if ok then res else nil
end

local covered = RobCards.covered

local function paintOf(i: number): Color3
	local c = D.Paints[i].rgb
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function clock(s: number): string
	s = math.max(0, math.ceil(s))
	return string.format("%d:%02d", s // 60, s % 60)
end

-- a car's picture in its paint and what is known of its plate
local function carAndPlate(parent: any, c: any, x: number, y: number, w: number, h: number, pw: number, ph: number)
	MarketKit.carPicture(parent, c.id, x, y, w, h, paintOf(c.paint))
	local p = new("Frame", { Name = "PlateAt", BackgroundTransparency = 1, Position = UDim2.fromOffset(x + w + q(12, 5), y + (h - ph) / 2), Size = UDim2.fromOffset(pw, ph), ZIndex = 3, Parent = parent })
	Plates.draw(p, c.half .. "??")
	for _, d in p:GetDescendants() do
		if d:IsA("GuiObject") then
			d.ZIndex = 3
		end
	end
end

---------------------------------------------------------------------
-- the message
---------------------------------------------------------------------
local offerCard: any = nil
local offerKeys: RBXScriptConnection? = nil
local taking = false

local function closeOffer()
	local c = offerCard
	offerCard = nil
	if offerKeys then
		offerKeys:Disconnect()
		offerKeys = nil
	end
	if c then
		tween(c, 0.18, { Position = UDim2.new(0.5, c.Position.X.Offset, 0, -c.AbsoluteSize.Y - 20) })
		task.delay(0.2, c.Destroy, c)
	end
end

local function take(i: number)
	if taking or not offerCard then
		return
	end
	taking = true
	Audio.ui("Confirm")
	closeOffer()
	ask("take", i)
	taking = false
end

local function showOffer(msg: any)
	closeOffer()
	local hud = UI.screen():FindFirstChild("HUD", true)
	if not hud then
		return
	end
	local mid, w = Pack.mid(q(780, 454))
	local head, h = q(34, 18), q(92, 54)
	local c = Pack.scaled({ Name = "CarJobOffer", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(w, head + h), ZIndex = 20, Parent = hud })
	offerCard = c
	local title = Pack.text("PICK A CAR JOB", q(23, 13), q(6, 3.6), { TextXAlignment = LEFT, Position = UDim2.fromOffset(q(28, 0), 0), Size = UDim2.new(1, 0, 0, head), ZIndex = 20, Parent = c })
	local x, gap = q(56, 44), q(12, 6)
	local each = (w - x - 2 * gap) / 2
	for i, car in msg.cars do
		local b = Pack.piece("tile", nil, { Name = "Take" .. i, Position = UDim2.fromOffset((i - 1) * (each + gap), head), Size = UDim2.fromOffset(each, h), ZIndex = 20, Parent = c }, "ImageButton")
		local pw = q(112, 62)
		carAndPlate(b, car, q(10, 5), q(8, 5), each * 0.34, h - q(16, 10), pw, pw * 0.45)
		Pack.text(UI.formatCash(car.pay), q(26, 15), q(6, 3.6), { TextColor3 = Pack.MONEY, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(14, 8), 0, 0), Size = UDim2.new(0.4, 0, 1, 0), ZIndex = 3, Parent = b })
		if not touch then
			local key = Pack.piece("gold", 4, { Name = "Key", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(32, 32), ZIndex = 5, Parent = b })
			Pack.text(tostring(i), 18, 0, { TextColor3 = Pack.ON_GOLD, ZIndex = 6, Parent = key })
		end
		b.Activated:Connect(function()
			take(i)
		end)
	end
	local close: any = new("ImageButton", { Name = "Close", BackgroundTransparency = 1, AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0, head + h / 2), Size = UDim2.fromOffset(x, q(56, 50)), ZIndex = 20, Parent = c })
	Pack.piece("x", nil, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(q(42, 32), q(42, 32)), ZIndex = 21, Parent = close })
	close.Activated:Connect(function()
		Audio.click()
		closeOffer()
		ask("no")
	end)
	-- (its pictures first: a car's photo came a second after its card, 3 s at most)
	c.Visible = false
	local ready = false
	task.spawn(function()
		pcall(ContentProvider.PreloadAsync, ContentProvider, { c })
		ready = true
	end)
	local t0 = os.clock()
	while not ready and os.clock() - t0 < 3 do
		task.wait()
	end
	if offerCard ~= c then
		return
	end
	c.Visible = true
	offerKeys = UserInputService.InputBegan:Connect(function(input, processed)
		if processed or covered() or not c.Visible then
			return
		end
		local k = input.KeyCode
		if k == Enum.KeyCode.One or k == Enum.KeyCode.DPadLeft then
			take(1)
		elseif k == Enum.KeyCode.Two or k == Enum.KeyCode.DPadDown then -- (d-pad right calls the chauffeur)
			take(2)
		end
	end)
	-- (under the job's own bar while that shows: standing still)
	local function top(): number
		return if UI.topBarsHidden() then q(22, 8) else q(84, 46)
	end
	local y = top()
	c.Position = UDim2.new(0.5, mid, 0, -h * 2)
	tween(c, 0.25, { Position = UDim2.new(0.5, mid, 0, y) })
	Audio.ui("Open")
	-- (not under an open window, nor another card of the same place; it goes with its time)
	task.spawn(function()
		while offerCard == c do
			c.Visible = not covered() and not hud:FindFirstChild("StarterOffer") and not hud:FindFirstChild("DoublePayLink")
			title.Visible = Driving.getSpeed() < 40 -- (at speed the two cars alone: no words over the road)
			if top() ~= y then
				y = top()
				tween(c, 0.2, { Position = UDim2.new(0.5, mid, 0, y) })
			end
			if workspace:GetServerTimeNow() > msg.ends then
				closeOffer()
			end
			task.wait(0.25)
		end
	end)
end

---------------------------------------------------------------------
-- the job's tile, under the round map (the goal's words wait)
---------------------------------------------------------------------
local tile: any = nil
local tileKey = ""
local timeText: any, payText: any, payShown = nil, nil, 0
local lostTime = 0 -- (the clock stays red until then: the alarm or a wrong car took time)

local goalsWereOff = false
local function goalWaits(on: boolean)
	local stack = UI.rightStack()
	local goal = stack and stack:FindFirstChild("GoalTracker")
	if on then
		goalsWereOff = UI.hudGoalsOff -- (Settings: the player's own switch)
		UI.hudGoalsOff = true -- (GoalsClient reads it)
		if goal then
			goal.Visible = false
		end
	else
		UI.hudGoalsOff = goalsWereOff
	end
end

local function dropTile()
	if tile then
		tile:Destroy()
		tile, timeText, payText, tileKey = nil, nil, nil, ""
		goalWaits(false)
	end
end

local function showTile()
	local j = job
	local stack = UI.rightStack()
	if not j or not stack then
		return
	end
	local drive = j.phase == "drive"
	local key = if drive then "drive" else "find" .. j.car.id
	if key ~= tileKey then
		dropTile()
		tileKey = key
		goalWaits(true)
		local w, h = q(400, 198), q(100, 56)
		tile = Pack.piece("tile", nil, { Name = "CarJob", LayoutOrder = 0, Size = UDim2.fromOffset(w, h), Parent = stack })
		local say = Pack.text(if drive then "Drive it to the garage" else "Find it: " .. D.Street.name, q(21, 11.5), 0, { Name = "Say", TextXAlignment = LEFT, Position = UDim2.fromOffset(q(16, 8), q(7, 3)), Size = UDim2.new(1, -q(32, 16), 0, q(28, 16)), ZIndex = 3, Parent = tile })
		Pack.fitLine(say, function()
			return Pack.textSize(q(21, 11.5))
		end)
		local y = q(38, 20)
		local low = h - y - q(9, 5)
		timeText = Pack.text("", q(36, 19), q(8, 4.5), { Name = "Time", TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(16, 8), 0, y), Size = UDim2.fromOffset(q(110, 54), low), ZIndex = 3, Parent = tile })
		if drive then
			payText = Pack.text("", q(36, 19), q(8, 4.5), { Name = "Pay", TextColor3 = Pack.MONEY, TextXAlignment = LEFT, Position = UDim2.fromOffset(q(16, 8), y), Size = UDim2.fromOffset(q(220, 110), low), ZIndex = 3, Parent = tile })
			payShown = j.pay
			payText.Text = UI.formatCash(j.pay)
		else
			local pw = q(112, 58)
			carAndPlate(tile, j.car, q(12, 6), y, q(118, 58), low, pw, pw * 0.45)
		end
	end
	if payText and j.pay ~= payShown then
		payText.TextColor3 = if j.pay < payShown then Pack.RED else Pack.WHITE
		payText.Text = UI.formatCash(j.pay)
		tween(payText, 1.2, { TextColor3 = Pack.MONEY })
		Pack.hop(payText)
		payShown = j.pay
	end
end

---------------------------------------------------------------------
-- the parked cars
---------------------------------------------------------------------
type Stand = { model: Model, at: CFrame, id: string, plate: string, prompt: ProximityPrompt, half: number }
local stands: { [number]: Stand } = {}
local folder: Folder? = nil
local sign: any = nil -- the plate above the car you are beside
local signOn: Stand? = nil

local function lowest(model: Model): number
	local y = math.huge
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			local cf, s = p.CFrame, p.Size
			y = math.min(y, cf.Y - (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2)
		end
	end
	return y
end

local function clearCars()
	if folder then
		folder:Destroy()
	end
	folder = nil
	table.clear(stands)
	signOn = nil
	if sign then
		sign.Enabled = false
	end
end

-- the job is over: no car vanishes in front of you
local function leaveCars()
	local f, my = folder, turn
	for _, s in stands do
		s.prompt.Enabled = false
	end
	task.spawn(function()
		while f and f == folder and my == turn do
			if (workspace.CurrentCamera.CFrame.Position - D.Street.mid).Magnitude > 900 then
				clearCars()
				return
			end
			task.wait(2)
		end
	end)
end

local tryOpen: (number) -> ()

local function buildCars(list: { any })
	clearCars()
	turn += 1
	local my = turn
	local f = Instance.new("Folder")
	f.Name = "CarJobCars"
	f.Parent = workspace
	folder = f
	task.spawn(function()
		for i, c in list do
			local ok, m = pcall(CarBuilder.build, Cars.get(c.id), { anchored = true, interior = false })
			if my ~= turn then
				return
			end
			if ok and m then
				m.Name = "CarJob" .. i
				m:SetAttribute("Plate", c.plate)
				m:SetAttribute("PlateKind", "private")
				local at = D.spot(c.spot)
				local h = (m:GetAttribute("Height") :: number?) or 4
				pcall(CarSkin.apply, m, true)
				m:PivotTo(at + Vector3.new(0, h / 2, 0))
				m.Parent = f
				pcall(CustomsClient.paintCar, m, { paint = D.Paints[c.paint].rgb })
				local low = lowest(m)
				if low < math.huge then
					m:PivotTo(m:GetPivot() + Vector3.new(0, at.Y + 0.02 - low, 0))
				end
				local prompt = Instance.new("ProximityPrompt")
				prompt.Name = "CarJob"
				prompt.ActionText = "Open"
				prompt.KeyboardKeyCode = Enum.KeyCode.E
				prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
				prompt.MaxActivationDistance = D.OpenAt
				prompt.RequiresLineOfSight = false
				prompt.Triggered:Connect(function()
					tryOpen(i)
				end)
				prompt.Parent = m.PrimaryPart
				stands[i] = { model = m, at = at, id = c.id, plate = c.plate, prompt = prompt, half = ((m:GetAttribute("Length") :: number?) or 14) / 2 }
			end
			task.wait(0.35) -- (one at a time: no hitch while you drive there)
		end
	end)
end

-- the plate of the car you roll or walk past, big above it (a real one can't be read on a phone)
local function plateSign(here: Vector3)
	local best, bestD = nil :: Stand?, if Driving.isDriving() then 46 else 30
	if Driving.getSpeed() < 70 or not Driving.isDriving() then
		for _, s in stands do
			local d = (s.at.Position - here).Magnitude
			if d < bestD then
				best, bestD = s, d
			end
		end
	end
	if best == signOn then
		return
	end
	signOn = best
	if not sign then
		sign = new("BillboardGui", { Name = "CarJobPlate", ResetOnSpawn = false, AlwaysOnTop = true, LightInfluence = 0, Size = UDim2.fromOffset(q(150, 104), q(68, 47)), StudsOffsetWorldSpace = Vector3.new(0, 5.6, 0), Parent = player.PlayerGui })
	end
	sign.Enabled = best ~= nil
	if best then
		sign.Adornee = best.model.PrimaryPart
		Plates.draw(sign, best.plate)
	end
end

---------------------------------------------------------------------
-- the alarm
---------------------------------------------------------------------
local ringing = false
local function alarm()
	local s = job and job.spot and stands[job.spot]
	if ringing or not s then
		return
	end
	ringing = true
	local root = s.model.PrimaryPart :: BasePart
	local sound = Instance.new("Sound")
	sound.SoundId = Config.Sounds.Alarm
	sound.PlaybackRegionsEnabled, sound.LoopRegion = true, NumberRange.new(1, 26) -- (the file ends in 8 s of silence)
	sound.Volume = 0.7
	sound.Looped = true
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance, sound.RollOffMaxDistance = 12, 260
	sound.Parent = root
	sound:Play()
	local lamps = {}
	for _, z in { -0.5, 0.5 } do
		local a = new("Attachment", { Position = Vector3.new(0, 0, root.Size.Z * z), Parent = root })
		table.insert(lamps, new("PointLight", { Color = Color3.fromRGB(255, 150, 20), Range = 14, Brightness = 5, Shadows = false, Enabled = false, Parent = a }))
	end
	local tails = {}
	for _, d in s.model:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("TailLight") then
			table.insert(tails, { part = d, material = d.Material, clear = d.Transparency })
		end
	end
	StreetLife.scare(root.Position, 130, s.at.LookVector)
	task.spawn(function()
		local stop, on = os.clock() + 16, false
		while os.clock() < stop and s.model.Parent do
			on = not on
			for _, l in lamps do
				l.Enabled = on
			end
			for _, t in tails do
				t.part.Material = if on then Enum.Material.Neon else t.material
				t.part.Transparency = if on then 0 else t.clear
			end
			task.wait(0.4)
		end
		for _, l in lamps do
			l.Enabled = false
		end
		sound:Destroy()
		ringing = false
	end)
end

---------------------------------------------------------------------
-- the lock
---------------------------------------------------------------------
local locked = false -- the card shows this job's lock (a robbery's stays)
local function closeLock()
	if locked then
		locked = false
		RobCards.unlock()
	end
	for _, s in stands do
		s.prompt.Enabled = job ~= nil and job.phase == "find" and not s.model:GetAttribute("Tried")
	end
end

local function showLock()
	for _, s in stands do
		s.prompt.Enabled = false
	end
	local l = job.lock
	locked = true
	RobCards.lock({ k = l.k, n = 3, t0 = l.t0, zone = l.zone, half = l.half, sweep = l.sweep }, function(t: number): any
		return ask("tap", t)
	end)
end

tryOpen = function(i: number)
	if not job or job.phase ~= "find" or not OnFoot.active then
		return
	end
	if ask("open", i) == "wrong" then
		Audio.ui("Error")
		local s = stands[i]
		if s then
			s.model:SetAttribute("Tried", true)
			s.prompt.Enabled = false
		end
		UI.toast("Wrong plate: -" .. D.Wrong .. " s", Config.Theme.Warning)
	end
end

---------------------------------------------------------------------
-- the pay card
---------------------------------------------------------------------
local function payCard(m: any)
	-- (loud: the whole pay first, then what the alarm took; so the same number is never there twice)
	local rows = if m.quiet > 0 then { { "The car", m.base }, { "No alarm", m.quiet } } else { { "The car", m.base + D.Quiet }, { "Alarm", -D.Quiet } }
	if m.passes > 0 then
		table.insert(rows, { "Close passes", m.passes * D.Pass })
	end
	if m.hits > 0 then
		table.insert(rows, { "Hits", m.pay - m.base - m.quiet - m.passes * D.Pass }) -- (never below D.Floor)
	end
	if m.cash ~= m.pay then
		table.insert(rows, { "Your bonuses", m.cash - m.pay })
	end
	RobCards.pay("CAR DELIVERED", rows, m.cash)
end

---------------------------------------------------------------------
-- the server's messages, and the watch while a job is on
---------------------------------------------------------------------
-- the arrow and the map's pin (no beam, no ring on the ground: owner, 26 Dec). The pin goes a little earlier: at 40 studs
-- the map would take it away itself, with words, and this looks five times a second
local arrowTo: Vector3?, pinAt: Vector3? = nil, nil
local function lead(to: Vector3?, pin: Vector3?)
	if to ~= arrowTo then
		arrowTo = to
		Activities.guideTo = to
	end
	if pin ~= pinAt then
		pinAt = pin
		Minimap.setWaypoint(pin, true)
	end
end

local function away(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

local watching = false
local function watch()
	if watching then
		return
	end
	watching = true
	local wasIn = false -- (the street's mouth is behind you: from now on you look for yourself)
	local my = turn
	while job do
		if my ~= turn then
			my, wasIn = turn, false
		end
		local j = job
		local here = workspace.CurrentCamera.CFrame.Position
		if tile then
			tile.Visible = not covered()
			local left = j.ends - workspace:GetServerTimeNow()
			timeText.Text = clock(left)
			timeText.TextColor3 = if left < 16 or os.clock() < lostTime then Pack.RED else Pack.WHITE
		end
		if j.phase == "drive" then
			local at = D.Garage.pos
			local car = Driving.getRoot()
			local far = away(at, if car then car.Position else here)
			lead(if far < 24 then nil else at, if far < 95 then nil else at)
		else
			local way = D.Street.way
			wasIn = wasIn or away(way, here) < 170
			lead(if wasIn then nil else way, if wasIn then nil else way)
			local root = if Driving.isDriving() then Driving.getRoot() else player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			plateSign(if root then root.Position else here)
		end
		task.wait(0.2)
	end
	lead(nil, nil)
	watching = false
end

local function finish()
	job = nil
	lead(nil, nil)
	dropTile()
	closeLock()
	if sign then
		sign.Enabled = false
		signOn = nil
	end
	leaveCars()
end

-- the screen goes black for a car change; Main.client's tryAttach brings the light back once you are in. No car came: here
local paidNow = false -- (after a job: your own car is coming)
local function black(seconds: number)
	local start = os.clock()
	UI.quickSwap = true -- (Main.client's tryAttach: the streets are here already, no loading screen)
	task.delay(seconds, function()
		UI.quickSwap = false
	end)
	UI.fade(true, 0.3)
	local before = Driving.getModel()
	local stop = os.clock() + seconds
	while os.clock() < stop do
		if Driving.isDriving() and Driving.getModel() ~= before then
			return
		end
		if os.clock() - start > 1 and not job and not paidNow then
			break -- (the server took the job back)
		end
		task.wait(0.1)
	end
	UI.fade(false, 0.4)
end

local function onPush(m: any)
	if type(m) ~= "table" then
		return
	end
	if m.kind == "offer" then
		showOffer(m)
	elseif m.kind == "cars" then
		closeOffer()
		buildCars(m.cars)
	elseif m.kind == "job" then
		local loudNow = m.loud and not (job and job.loud)
		local lost = job ~= nil and m.ends < job.ends - 1
		job = m
		showTile()
		if lost and timeText then
			lostTime = os.clock() + 1.5
			Pack.hop(timeText)
		end
		if m.phase == "open" and m.lock then
			showLock()
		else
			closeLock()
		end
		if loudNow then
			alarm()
		end
		task.spawn(watch)
	elseif m.kind == "opened" then
		local s = job and job.spot and stands[job.spot]
		closeLock()
		if sign then
			sign.Enabled = false
			signOn = nil
		end
		if s then
			-- (the real one takes its place)
			for _, p in s.model:GetDescendants() do
				if p:IsA("BasePart") then
					p.CanCollide = false
				end
			end
			task.delay(0.3, s.model.Destroy, s.model)
			stands[job.spot] = nil
		end
		black(12)
	elseif m.kind == "done" then
		finish()
		if m.swap then
			paidNow = true
			black(12)
			paidNow = false
		end
		payCard(m)
	elseif m.kind == "over" then
		closeOffer()
		if job then
			finish()
			Audio.ui("Error")
			UI.toast(if m.why == "late" then "Too late: the garage is closed" else "The car job is off", Config.Theme.Warning)
		end
	end
end

function CarJobsClient.init()
	if not (Config.CarJobs and Config.CarJobs.On) or Config.activeMap() ~= "Yangon" then
		return
	end
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	call = remotes:WaitForChild("CarJobCall", 30) :: RemoteFunction
	local push = remotes:WaitForChild("CarJobPush", 30) :: RemoteEvent
	if call and push then
		push.OnClientEvent:Connect(onPush)
	end
end

return CarJobsClient
