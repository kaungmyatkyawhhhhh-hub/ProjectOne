--[[
	Activities (client)
	Time-trial races, delivery jobs and Legends chips on screen and in the world:
	  * orange rings on the road are race starts, blue rings are delivery dispatch points: stop in
	    one for a moment to begin
	  * races: 3-2-1-GO, then drive through every checkpoint (the green goal light, client/GoalLight, stands
	    on the next one); the clock and the checkpoint count are on screen; a medal by time
	  * jobs: a drop point somewhere across town against a time limit
	  * Legends chips: spinning gold chips hidden on the sidewalks; touch one (on foot or driving)
	  * racing other players (owner, 2026-10-30): stopping in a race ring joins its lobby (the ring's
	    sign shows who's waiting); it starts for everyone in it together, and with 2+ racers the
	    places share a pot. Next to another driver, U (or the RACE pill) challenges them to a duel:
	    a sprint to a junction across town
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local ActivityData = require(Shared:WaitForChild("ActivityData"))
local Ask = require(script.Parent:WaitForChild("Ask"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay")) -- (silent while an event of the bank is off)
local Driving = require(script.Parent:WaitForChild("Driving"))
local GoalLight = require(script.Parent:WaitForChild("GoalLight"))

local A = Config.Activities
local Theme = Config.Theme
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local Activities = {}

local call: RemoteFunction
local folder: Folder
local state: string = "idle" -- idle | countdown | race | job | lobby | duel
local still = 0
local race: ActivityData.Race? = nil
local cp = 1
local t0 = 0
local job: { dest: number, deadline: number, first: boolean? }? = nil
local bests: { [string]: number } = {}
local collected: { [number]: boolean } = {}
local chipParts: { [number]: BasePart } = {}
local startLabels: { [string]: TextLabel } = {}
local busy = false
-- racing other players
local lobbies: { [string]: { count: number, startsIn: number, racing: boolean } } = {}
local lobbiesAt = 0 -- os.clock() when `lobbies` came
local lobbyRace: ActivityData.Race? = nil
local lobbyStartsAt = 0
local racers = 1
local duel: { finish: Vector3, vs: string }? = nil
local duelPill: any = nil
local duelWord: any = nil
local duelTarget: Player? = nil
local askFrame: Frame? = nil

local gui: ScreenGui
local card: Frame
local cardTitle: TextLabel
local cardTime: TextLabel
local cardSub: TextLabel
local racersRow: Frame
local racersKey = ""
local bigAt: Frame -- (grows with the screen; the words pop inside it)
local big: TextLabel
local bigInk: UIStroke
local bigPop: UIScale
local arrow: ImageLabel
local arrowFar: TextLabel
Activities.guideTo = nil :: Vector3? -- (25 Dec) the new-player guide's target: the same big arrow and distance as on a run
Activities.FIRST_RANGE = 36 -- studs to the drop on a new player's first delivery (the server: 40)
local cpNow: BasePart -- (these two only with GoalLight.On = false)
local cpNext: BasePart

local function fmtTime(t: number): string
	return string.format("%d:%05.2f", math.floor(t / 60), t % 60)
end

local function part(props: { [string]: any }): BasePart
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	for k, v in props do
		(p :: any)[k] = v
	end
	p.Parent = folder
	return p
end

-- (2026-11-06) the Racing Hub's signs: only close to, or five of them fill the screen
local HUB_SIGN_RANGE = 45
local dispatchSigns: { BillboardGui } = {}
local dispatchShown = false

local function ring(pos: Vector3, color: Color3, diameter: number): BasePart
	return part({
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.3, diameter, diameter),
		CFrame = CFrame.new(pos + Vector3.new(0, 0.35, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = color,
		Material = Enum.Material.Neon,
		Transparency = 0.55,
	})
end

local function billboard(adornee: BasePart, title: string, sub: string, color: Color3): TextLabel
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(240, 64)
	bb.StudsOffset = Vector3.new(0, 9, 0)
	bb.MaxDistance = 160 -- (26 Dec) was 450: the words hung over the street and under the money panel from far off (the map and the arrow lead there)
	bb.LightInfluence = 0
	bb.Parent = adornee
	Pack.text(title, 19, 4, { TextColor3 = color, Size = UDim2.new(1, 0, 0, 30), Parent = bb }):AddTag("LangText")
	local s = Pack.text(sub, 12.5, 3, { Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 30), Parent = bb })
	s:AddTag("LangText")
	return s
end

local function buildWorld()
	folder = Instance.new("Folder")
	folder.Name = "Activities"
	folder.Parent = workspace
	for _, r in ActivityData.races do
		local p = ring(r.ring, Color3.fromRGB(255, 140, 20), 30)
		startLabels[r.id] = billboard(p, "RACE · " .. string.upper(r.name), "", Color3.new(1, 1, 1))
		local bb = p:FindFirstChildOfClass("BillboardGui")
		if bb then
			bb.MaxDistance = HUB_SIGN_RANGE
		end
	end
	for _, d in ActivityData.dispatch do
		local p = ring(d.pos - Vector3.new(0, Config.City.CurbHeight, 0), Color3.fromRGB(40, 150, 255), 24)
		p.Transparency = 1 -- (owner, 2026-11-21: "remove the delivery job blue neon circle area"): sign only
		billboard(p, "DELIVERY JOBS", d.name .. " · stop here", Pack.WHITE)
		-- (27 Nov, owner: "the delivery job beam are annoying ... make it show for only that specific job") hidden
		-- unless your job is Delivery (JobsClient calls Activities.showDispatch)
		local bb = p:FindFirstChildOfClass("BillboardGui")
		if bb then
			bb.Enabled = dispatchShown
			table.insert(dispatchSigns, bb)
		end
	end
	for k, pos in ActivityData.chips do
		local chip = part({
			Name = "LegendsChip",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.5, 3.2, 3.2),
			CFrame = CFrame.new(pos),
			Color = Color3.fromRGB(196, 146, 46),
			Material = Enum.Material.Metal, -- (26 Dec: was a plain glowing disc, from afar "a yellow ball over the road")
		})
		-- the raised middle of the coin, a lighter gold; it turns with the coin
		local face = part({
			Name = "Face",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.62, 2.5, 2.5),
			CFrame = CFrame.new(pos),
			Color = Color3.fromRGB(246, 202, 96),
			Material = Enum.Material.Metal,
			Anchored = false,
			Massless = true,
		})
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1 = chip, face
		w.Parent = face
		face.Parent = chip
		local l = Instance.new("PointLight")
		l.Color = Color3.fromRGB(255, 200, 80)
		l.Range = 10
		l.Brightness = 1.2
		l.Parent = chip
		chipParts[k] = chip
	end
	if not GoalLight.On then
		cpNow = part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(60, A.CheckpointRadius * 2, A.CheckpointRadius * 2), Color = Color3.fromRGB(255, 220, 40), Material = Enum.Material.Neon, Transparency = 1 })
		cpNext = part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(60, A.CheckpointRadius * 2, A.CheckpointRadius * 2), Color = Color3.fromRGB(255, 220, 40), Material = Enum.Material.Neon, Transparency = 1 })
	end
end

local function buildHud()
	gui = Instance.new("ScreenGui")
	gui.Name = "ActivitiesHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 11
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	-- (24 Dec) outlined words under the round map, right-aligned like the goal it stands in for: what, the time, what counts
	local touch = UI.isTouch
	card = Pack.scaled({
		Name = "RunCard", -- (GoalsClient hides its tracker while this shows: same spot)
		AnchorPoint = Vector2.new(1, 0),
		Position = if touch then UDim2.new(1, -14, 0, 117) else UDim2.new(1, -36, 0, 268),
		Size = if touch then UDim2.fromOffset(230, 62) else UDim2.fromOffset(440, 120),
		Visible = false,
		Parent = gui,
	})
	local function lbl(y: number, h: number, size: number, outline: number, color: Color3): TextLabel
		return Pack.text("", size, outline, { TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, h), Parent = card })
	end
	cardTitle = lbl(0, if touch then 16 else 28, if touch then 12.5 else 22, if touch then 3.6 else 6, Pack.WHITE)
	cardTime = lbl(if touch then 15 else 27, if touch then 28 else 54, if touch then 25 else 48, if touch then 5 else 9, Pack.WHITE)
	cardSub = lbl(if touch then 44 else 82, if touch then 16 else 28, if touch then 12 else 21, if touch then 3.6 else 6, Pack.WHITE)
	-- (2026-11-03) in a race lobby: each racer's car class badge, under the card's text
	racersRow = Instance.new("Frame")
	racersRow.Name = "Racers"
	racersRow.BackgroundTransparency = 1
	racersRow.Position = UDim2.new(0, 0, 1, if touch then 2 else 6)
	racersRow.Size = UDim2.new(1, 0, 0, if touch then 20 else 34)
	racersRow.Visible = false
	racersRow.Parent = card
	local rl = Instance.new("UIListLayout")
	rl.FillDirection = Enum.FillDirection.Horizontal
	rl.HorizontalAlignment = Enum.HorizontalAlignment.Right
	rl.Padding = UDim.new(0, 6)
	rl.Wraps = true
	rl.Parent = racersRow
	-- closeable (owner, 2026-10-23): hides the card; the run carries on (the arrow still points)
	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.BackgroundTransparency = 1
	close.Text = ""
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, if touch then -94 else -190, 0, if touch then 4 else 22)
	close.Size = if touch then UDim2.fromOffset(50, 50) else UDim2.fromOffset(56, 56)
	close.Parent = card
	-- (25 Dec: a dark "put away" button; the red X read as "cancel the job")
	local face = Pack.piece("tile", nil, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = if touch then UDim2.fromOffset(32, 32) else UDim2.fromOffset(44, 44), Parent = close })
	Pack.icon("up", if touch then 17 else 24, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 3, Parent = face })
	close.Activated:Connect(function()
		Audio.click()
		card.Visible = false
		if state == "job" then
			UI.toast("The delivery goes on: follow the arrow") -- (the third judge took the X for "cancel the job")
		end
	end)
	-- 3, 2, 1, GO, 1ST OF 4 ...: the kit's outlined words
	bigAt = Pack.scaled({ Name = "Big", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.35), Size = if touch then UDim2.fromOffset(420, 90) else UDim2.fromOffset(900, 190), Parent = gui })
	big = Pack.text("", if touch then 56 else 118, if touch then 10 else 20, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = bigAt })
	bigInk = big:FindFirstChildOfClass("UIStroke") :: UIStroke
	bigPop = Instance.new("UIScale")
	bigPop.Parent = big
	-- the way to the next point: the kit's arrow, in the goal light's green on a dark one a little bigger (seen on a white sky too)
	local size = if touch then 32 else 54
	arrow = Pack.icon("up", size * 1.34, { Name = "Way", AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = Pack.INK, ImageTransparency = 0.25, Visible = false, Parent = gui })
	Pack.icon("up", size, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = if GoalLight.On then GoalLight.COLOR else Pack.WHITE, ZIndex = 2, Parent = arrow })
	-- how far it is, under the arrow (25 Dec: a white triangle alone said nothing)
	arrowFar = Pack.text("", if touch then 14 else 24, if touch then 4 else 7, { Name = "Far", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(if touch then 120 else 200, if touch then 18 else 30), Visible = false, Parent = gui })
	arrow:GetPropertyChangedSignal("Visible"):Connect(function()
		arrowFar.Visible = arrow.Visible
	end)
end

local bigTurn = 0
local function flashBig(text: string, color: Color3, seconds: number)
	bigTurn += 1
	local turn = bigTurn -- (not the words: LangUI turns them into Burmese, and "DELIVER" stayed up for good)
	big.Text = text
	big.TextColor3 = color
	big.TextTransparency = 0
	bigInk.Transparency = 0
	bigPop.Scale = 1.25
	TweenService:Create(bigPop, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	task.delay(seconds, function()
		if turn == bigTurn then
			TweenService:Create(big, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
			TweenService:Create(bigInk, TweenInfo.new(0.3), { Transparency = 1 }):Play()
		end
	end)
end

local function pointArrow(at: Vector3?)
	if not at then
		arrow.Visible = false
		return
	end
	local here = camera.CFrame.Position
	local look = camera.CFrame.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z)
	local to = Vector3.new(at.X - here.X, 0, at.Z - here.Z)
	if flatLook.Magnitude < 0.01 or to.Magnitude < 1 then
		arrow.Visible = false
		return
	end
	local far = UI.distText(to.Magnitude)
	if arrowFar.Text ~= far then
		arrowFar.Text = far
	end
	flatLook, to = flatLook.Unit, to.Unit
	local ang = math.atan2(flatLook:Cross(to).Y, flatLook:Dot(to))
	arrow.Visible = big.Text == "" or big.TextTransparency > 0.5 -- (it goes round the place of the big words: they go first)
	arrow.Rotation = -math.deg(ang)
	-- (lower while the guide's pill is up: a parked car's pill reaches down to 0.3)
	local mid, ring = 0.42, 0.18
	if Activities.guideTo then
		mid, ring = 0.48, 0.11
	end
	arrow.Position = UDim2.new(0.5 + math.sin(-ang) * 0.12, 0, mid - math.cos(ang) * ring, 0)
	arrowFar.Position = arrow.Position + UDim2.fromOffset(0, if UI.isTouch then 32 else 54)
end

local function refreshLabels()
	for _, r in ActivityData.races do
		local b = bests[r.id]
		local label = startLabels[r.id]
		local l = lobbies[r.id]
		if label then
			if l and l.racing then
				label.Text = "RACING NOW · " .. l.count .. (if l.count == 1 then " racer" else " racers")
			elseif l then
				label.Text = l.count .. " waiting · starts in " .. math.max(0, math.ceil(l.startsIn - (os.clock() - lobbiesAt))) .. " · stop here to join"
			else
				label.Text = (if b then "Best " .. fmtTime(b) .. " · " else "") .. "Gold " .. fmtTime(r.gold) .. " · stop here"
			end
		end
	end
	for k, chip in chipParts do
		chip.Transparency = if collected[k] then 1 else 0
		local face = chip:FindFirstChild("Face")
		if face and face:IsA("BasePart") then
			face.Transparency = chip.Transparency
		end
		local l = chip:FindFirstChildOfClass("PointLight")
		if l then
			l.Enabled = not collected[k]
		end
	end
end

-- where a delivery or a duel ends: the goal light, or with its switch off the old wide column
local function showGoal(pos: Vector3, color: Color3, transparency: number)
	if GoalLight.On then
		GoalLight.set("run", pos)
		return
	end
	cpNow.CFrame = CFrame.new(pos + Vector3.new(0, 30, 0)) * CFrame.Angles(0, 0, math.rad(90))
	cpNow.Color = color
	cpNow.Transparency = transparency
end

local function showCheckpoints()
	local r = race
	if GoalLight.On then
		-- (only the next gate: a second column for the one after it was a second goal; the arrow turns to it at once)
		local gate = r and r.checkpoints[cp]
		if gate then
			GoalLight.set("run", gate)
		else
			GoalLight.clear("run")
		end
		return
	end
	if not r then
		cpNow.Transparency = 1
		cpNext.Transparency = 1
		return
	end
	local function place(p: BasePart, k: number, transparency: number)
		local pos = r.checkpoints[k]
		if pos then
			p.CFrame = CFrame.new(pos + Vector3.new(0, 30, 0)) * CFrame.Angles(0, 0, math.rad(90))
			p.Color = Color3.fromRGB(255, 220, 40)
			p.Transparency = transparency
		else
			p.Transparency = 1
		end
	end
	place(cpNow, cp, 0.72)
	place(cpNext, cp + 1, 0.9)
end

local gridHold = false -- (the car is held on the start line until GO)
local function endRun()
	Driving.nitroBlocked = false
	if gridHold then
		gridHold = false
		Driving.loadHold = false
	end
	state = "idle"
	race = nil
	job = nil
	duel = nil
	lobbyRace = nil
	racers = 1
	card.Visible = false
	racersRow.Visible = false
	racersKey = ""
	arrow.Visible = false
	showCheckpoints()
end

local function cancel(reason: string)
	if state == "idle" then
		return
	end
	local quiet = job ~= nil and job.first -- (25 Dec: the first delivery starts again by itself, client/Guide)
	endRun()
	task.spawn(function()
		pcall(function()
			call:InvokeServer("cancel")
		end)
	end)
	if not quiet then
		UI.toast(reason, Theme.Warning)
	end
end

-- the race / delivery words sit under the minimap (top right), where the goal was
local function showCard()
	local map = player.PlayerGui:FindFirstChild("Minimap")
	local bottom = if map then map:GetAttribute("Bottom") else nil
	if type(bottom) == "number" then
		card.Position = UDim2.new(1, card.Position.X.Offset, 0, bottom + (if UI.isTouch then 5 else 12) * Pack.scaleNow())
	end
	card.Visible = true
end

-- 3-2-1-GO, the last beat on the server's start time
local function countdown(t0in: number, onGo: () -> ())
	local goAt = os.clock() + t0in
	task.spawn(function()
		for k, n in { "3", "2", "1" } do
			if state ~= "countdown" then
				return
			end
			flashBig(n, Color3.new(1, 1, 1), 0.7)
			Audio.play("tick", 0.6, 1)
			local beat = goAt - (3 - k)
			task.wait(math.max(0, beat - os.clock() - 1 + 0.001))
		end
		task.wait(math.max(0, goAt - os.clock()))
		if state ~= "countdown" then
			return
		end
		flashBig("GO!", Theme.Money, 0.8)
		Audio.play("tick", 0.8, 1.6)
		t0 = os.clock()
		onGo()
	end)
end

-- sits the car on the start line, once the road there has reached this game
local function toStartLine(cf: CFrame): boolean
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local cars = workspace:FindFirstChild("PlayerCars")
	rp.FilterDescendantsInstances = { cars :: any, workspace.CurrentCamera }
	rp.RespectCanCollide = true
	rp.IgnoreWater = true
	local deadline = os.clock() + 4
	repeat
		local hit = workspace:Raycast(cf.Position + Vector3.new(0, 40, 0), Vector3.new(0, -120, 0), rp)
		if hit and hit.Position.Y > cf.Position.Y - 8 then
			local at = CFrame.new(hit.Position) * cf.Rotation
			Driving.teleport(at)
			require(script.Parent:WaitForChild("Traffic")).clearAround(at.Position, 60)
			return true
		end
		task.wait(0.15)
	until os.clock() > deadline
	return false
end

local function startRace(r: ActivityData.Race, t0in: number, count: number, grid: CFrame?)
	state = "countdown"
	race = r
	cp = 1
	racers = count
	showCard()
	cardTitle.Text = (if count >= 2 then "RACE · " .. count .. " RACERS · " else "RACE · ") .. string.upper(r.name)
	cardTime.Text = fmtTime(0)
	cardSub.Text = `Gold {fmtTime(r.gold)} · Silver {fmtTime(r.silver)}`
	-- (2026-11-06) some races are run without nitrous
	Driving.nitroBlocked = Config.Activities.NoNitrous[r.id] == true
	if Driving.nitroBlocked then
		cardSub.Text ..= " · No nitrous"
	end
	showCheckpoints()
	local function go()
		countdown(3, function()
			if gridHold then
				gridHold = false
				Driving.loadHold = false
			end
			state = "race"
		end)
	end
	if not grid then
		go()
		return
	end
	-- from the Racing Hub to the race's start line, the car held there until GO
	local goAt = os.clock() + t0in
	task.spawn(function()
		UI.fade(true, 0.25)
		task.wait(0.3)
		gridHold = true
		Driving.loadHold = true
		local there = toStartLine(grid)
		UI.fade(false, 0.4)
		if state ~= "countdown" or race ~= r then
			return
		end
		if not there then
			cancel("Couldn't reach the start line, try again")
			return
		end
		task.wait(math.max(0, goAt - 3 - os.clock()))
		if state == "countdown" and race == r then
			go()
		end
	end)
end

-- stopped in a race ring: join its lobby and wait for the start
local function joinLobby(r: ActivityData.Race)
	busy = true
	task.spawn(function()
		local ok, res = pcall(function()
			return call:InvokeServer("raceJoin", r.id)
		end)
		busy = false
		if not (ok and type(res) == "table" and res.ok) then
			UI.toast(if ok and type(res) == "table" and res.message then res.message else "Couldn't join the race", Theme.Warning)
			return
		end
		state = "lobby"
		lobbyRace = r
		lobbyStartsAt = os.clock() + (tonumber(res.startsIn) or A.LobbySeconds)
		showCard()
		cardTitle.Text = "RACE · " .. string.upper(r.name)
		cardTime.TextColor3 = Color3.new(1, 1, 1)
		Audio.play("tick", 0.6, 1.2)
	end)
end

local function leaveLobby(reason: string?)
	if state ~= "lobby" then
		return
	end
	endRun()
	task.spawn(function()
		pcall(function()
			call:InvokeServer("raceLeave")
		end)
	end)
	if reason then
		UI.toast(reason, Theme.Warning)
	end
end

local function finishRace()
	local r = race :: ActivityData.Race
	local t = os.clock() - t0
	state = "idle"
	busy = true
	task.spawn(function()
		local ok, res = pcall(function()
			return call:InvokeServer("raceFinish", t)
		end)
		busy = false
		endRun()
		if ok and type(res) == "table" and res.ok then
			bests[r.id] = res.best
			refreshLabels()
			local color = if res.medal == "Gold" then Color3.fromRGB(255, 205, 60) elseif res.medal == "Silver" then Color3.fromRGB(210, 215, 225) elseif res.medal == "Bronze" then Color3.fromRGB(205, 130, 70) else Color3.new(1, 1, 1)
			if type(res.place) == "number" and (tonumber(res.racers) or 1) >= 2 then
				-- a race against players: the place first
				local suffix = ({ "ST", "ND", "RD" })[res.place] or "TH"
				flashBig(res.place .. suffix .. " OF " .. res.racers, if res.place == 1 then Pack.MONEY else Color3.new(1, 1, 1), 3)
				if (tonumber(res.classRacers) or 2) >= 2 and res.classRacers ~= res.racers then -- (the pot is shared inside each class)
					UI.toast("Class " .. tostring(res.class) .. ": place " .. tostring(res.classPlace) .. " of " .. tostring(res.classRacers))
				end
				UI.popup(string.upper(res.medal) .. " · " .. fmtTime(res.time) .. (if res.friend then "  · FRIEND BONUS" else ""), res.cash, Theme.Money)
			else
				flashBig(string.upper(res.medal), color, 3)
				UI.popup(fmtTime(res.time) .. (if res.newBest then "  NEW BEST" else ""), res.cash, Theme.Money)
			end
			Audio.cutUp(4, "RACE")
		else
			UI.toast(if ok and type(res) == "table" and res.message then res.message else "Race not counted", Theme.Warning)
		end
	end)
end

-- which: the dispatch point's number, or "first" = a new player's parcel, already in the car (no card, no clock), or
-- "next" = the one after it, with the card and the clock
local function startJob(which: any)
	local first = which == "first"
	state = "countdown"
	busy = true
	task.spawn(function()
		local ok, res = pcall(function()
			return call:InvokeServer("jobStart", which)
		end)
		busy = false
		if not (ok and type(res) == "table" and res.ok) then
			if not duel then -- (a duel can start while the server answers)
				state = "idle"
			end
			if type(which) == "number" then
				UI.toast(if ok and type(res) == "table" and res.message then res.message else "No job right now", Theme.Warning)
			end
			return
		end
		job = { dest = res.dest, deadline = os.clock() + res.limit, first = first }
		state = "job"
		if first and not UI.firstDrive then
			cancel("") -- (26 Dec: SKIP came while the server was answering)
			return
		end
		local drop = ActivityData.dropPoints[res.dest]
		if not first then
			showCard()
		end
		cardTitle.Text = "DELIVERY"
		cardSub.Text = "Drop at " .. drop.name
		showGoal(drop.pos, Color3.fromRGB(60, 160, 255), 0.72)
		if not first then
			SoundPlay.play("ParcelUp", 1)
			flashBig("DELIVER", Pack.WHITE, 1.2)
		end
	end)
end
-- (25 Dec) client/Guide: true once the parcel is on its way
function Activities.startFirst(): boolean
	if state == "idle" and not busy and call then
		startJob("first")
	end
	return state == "job"
end

-- (26 Dec) client/Guide, after the first delivery: the next parcel; waits for the server's answer (true = it is on)
function Activities.startNext(): boolean
	if state ~= "idle" or busy or not call then
		return false
	end
	startJob("next")
	while busy do
		task.wait()
	end
	return state == "job"
end

-- SKIP, or out of the car: the parcel goes back (it ran on unseen, and kept races, duels and fast travel shut)
function Activities.cancelFirst()
	if state == "job" and job and job.first then
		cancel("")
	end
end

local function finishJob()
	state = "idle"
	busy = true
	task.spawn(function()
		local ok, res
		for try = 1, 5 do -- (25 Dec) on a slow connection the server's car is still on its way to the ring: ask again
			ok, res = pcall(function()
				return call:InvokeServer("jobFinish")
			end)
			if not ok or type(res) ~= "table" or res.ok or res.message ~= "Not at the drop point" or try == 5 then
				break
			end
			task.wait(0.5)
		end
		busy = false
		endRun()
		if ok and type(res) == "table" and res.ok then
			if res.late then
				UI.toast("Too late: no pay this time", Theme.Warning)
			else
				UI.popup("DELIVERED", res.cash, Theme.Money)
				if not SoundPlay.play("Delivered", 1) then
					Audio.cutUp(3, "JOB")
				end
			end
		else
			UI.toast(if ok and type(res) == "table" and res.message then res.message else "Delivery not counted", Theme.Warning)
		end
	end)
end

---------------------------------------------------------------------
-- Duels
---------------------------------------------------------------------
local function startDuel(finish: Vector3, vs: string, t0in: number, pot: number)
	if askFrame then
		askFrame:Destroy()
		askFrame = nil
	end
	state = "countdown"
	duel = { finish = finish, vs = vs }
	showCard()
	cardTitle.Text = "DUEL · VS " .. string.upper(vs)
	cardTime.Text = fmtTime(0)
	cardSub.Text = "First to the green column wins " .. UI.formatCash(pot) -- (green with the switch off too)
	showGoal(finish, GoalLight.COLOR, 0.6)
	countdown(t0in, function()
		state = "duel"
	end)
end

local function finishDuel()
	state = "idle"
	busy = true
	task.spawn(function()
		local ok, res = pcall(function()
			return call:InvokeServer("duelFinish")
		end)
		busy = false
		endRun()
		if ok and type(res) == "table" and res.ok then
			if res.place == 1 then
				flashBig("YOU WIN", Pack.MONEY, 3)
				UI.popup("DUEL WON · " .. fmtTime(res.time), res.cash, Theme.Money)
				Audio.cutUp(10, "DUEL")
			else
				flashBig("2ND", Color3.new(1, 1, 1), 2.5)
				SoundPlay.play("Lost", 1)
				UI.popup("DUEL · " .. fmtTime(res.time), res.cash, Theme.Money)
			end
		end
	end)
end

-- someone challenged you: ACCEPT or NO (it goes after a few seconds)
local function showAsk(from: string, seconds: number)
	if askFrame then
		askFrame:Destroy()
	end
	-- (24 Dec) the kit's tile and buttons; the driver's own name, never cut; a line that runs out with the time
	local touch = UI.isTouch
	local mid, w = Pack.mid(if touch then 300 else 560)
	local h, btn = if touch then 100 else 186, if touch then 38 else 68
	local f: any = Pack.scaled({ Name = "DuelCard", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, mid, 0, if touch then 10 else 190), Size = UDim2.fromOffset(w, h), ZIndex = 30, Parent = gui }) -- (a phone: the free place between the tiles and the map)
	askFrame = f
	Pack.strip({ Size = UDim2.fromScale(1, 1), ZIndex = 30, Active = true, Parent = f })
	local function words(t: string, y: number, high: number, size: number, outline: number, color: Color3)
		local l = Pack.text(t, size, outline, { TextColor3 = color, Position = UDim2.fromOffset(12, y), Size = UDim2.new(1, -24, 0, high), ZIndex = 31, Parent = f })
		Pack.fitLine(l, function()
			return Pack.textSize(size)
		end, 9)
	end
	words("RACE CHALLENGE", if touch then 6 else 14, if touch then 16 else 30, if touch then 12 else 22, 0, Color3.fromRGB(200, 205, 218))
	words(string.upper(from), if touch then 21 else 42, if touch then 24 else 44, if touch then 19 else 36, if touch then 4 else 7, Pack.WHITE)
	local pad = if touch then 8 else 16
	local _, left = Pack.bar({ Position = UDim2.fromOffset(pad, if touch then 46 else 88), Size = UDim2.new(1, -pad * 2, 0, if touch then 3 else 5), ZIndex = 31, Parent = f })
	left.ZIndex = 32
	left.Size = UDim2.fromScale(1, 1)
	TweenService:Create(left, TweenInfo.new(seconds, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) }):Play()
	local yes = Pack.button("green", "ACCEPT", if touch then 17 else 32, { Name = "Accept", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, pad, 1, -pad), Size = UDim2.new(0.5, -pad * 1.5, 0, btn), ZIndex = 31, Parent = f })
	local no = Pack.button("red", "NO", if touch then 17 else 32, { Name = "No", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -pad, 1, -pad), Size = UDim2.new(0.5, -pad * 1.5, 0, btn), ZIndex = 31, Parent = f })
	yes.Activated:Connect(Audio.click)
	no.Activated:Connect(Audio.click)
	local function answer(v: boolean)
		if askFrame ~= f then
			return
		end
		f:Destroy()
		askFrame = nil
		task.spawn(function()
			local ok, res = pcall(function()
				return call:InvokeServer("duelAnswer", v)
			end)
			if v and not (ok and type(res) == "table" and res.ok) then
				UI.toast(if ok and type(res) == "table" and res.message then res.message else "The race couldn't start", Theme.Warning)
			end
		end)
	end
	yes.Activated:Connect(function()
		answer(true)
	end)
	no.Activated:Connect(function()
		answer(false)
	end)
	Audio.play("tick", 0.8, 1.4)
	task.delay(seconds, function()
		if askFrame == f then
			f:Destroy()
			askFrame = nil
		end
	end)
end

-- the nearest other driver close enough to challenge (nil: none)
local function nearestDriver(pos: Vector3): Player?
	local cars = workspace:FindFirstChild("PlayerCars")
	local best: Player? = nil
	local bestD = A.DuelRange
	for _, car in (if cars then cars:GetChildren() else {}) do
		local uid = car:GetAttribute("Owner")
		if car:IsA("Model") and type(uid) == "number" and uid ~= player.UserId and not car:GetAttribute("Stolen") then
			local d = (car:GetPivot().Position - pos).Magnitude
			local owner = Players:GetPlayerByUserId(uid)
			if d < bestD and owner and owner.Character == nil then
				best, bestD = owner, d
			end
		end
	end
	return best
end

local function challenge()
	local target = duelTarget
	if not target or state ~= "idle" or busy then
		return
	end
	busy = true
	task.spawn(function()
		local ok, res = pcall(function()
			return call:InvokeServer("duelAsk", target.UserId)
		end)
		busy = false
		if ok and type(res) == "table" and res.ok then
			UI.toast("Challenge sent to " .. target.DisplayName, Color3.fromRGB(255, 170, 60))
		else
			UI.toast(if ok and type(res) == "table" and res.message then res.message else "Couldn't send the challenge", Theme.Warning)
		end
	end)
end

local function buildDuelPill()
	-- (24 Dec) a small dark button with the flag, at the left edge between the level bar and the steering arrows: in the
	-- middle it lay over your own car and the road (a PC: between the four tiles and CONTROLS)
	local touch = UI.isTouch
	local at = Pack.scaled({
		Name = "DuelAt",
		AnchorPoint = Vector2.new(0, 1),
		Position = if touch then UDim2.new(0, 14, 1, -98) else UDim2.new(0, 36, 1, -240),
		Size = if touch then UDim2.fromOffset(196, 38) else UDim2.fromOffset(400, 64),
		Parent = gui,
	})
	local b: any, word: any = Pack.button("dark", "", if touch then 13 else 22, { Name = "Duel", Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 12, Parent = at })
	local side = if touch then 36 else 62
	Pack.icon("flag", side * 0.56, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, side / 2, 0.47, 0), ZIndex = 13, Parent = b })
	-- (two lines: a long name keeps its size)
	Pack.text(if touch then "RACE" else "U   RACE", if touch then 10.5 else 17, 0, { TextColor3 = Color3.fromRGB(200, 205, 218), TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(side, if touch then 3 else 6), Size = UDim2.new(1, -side - 8, 0, if touch then 14 else 22), ZIndex = 13, Parent = b })
	word.Position = UDim2.fromOffset(side, if touch then 16 else 28)
	word.Size = UDim2.new(1, -side - 8, 0, if touch then 18 else 30)
	word.TextXAlignment = Enum.TextXAlignment.Left
	word.TextTruncate = Enum.TextTruncate.AtEnd
	Pack.fitLine(word, function()
		return Pack.textSize(if touch then 13 else 22)
	end, 9.5)
	b.Activated:Connect(challenge)
	duelPill, duelWord = b, word
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.U and b.Visible and not UI.emergencyCar then
			challenge()
		end
	end)
end

local function myPos(): (Vector3?, number)
	local root = Driving.getRoot()
	if root then
		return root.Position, Driving.getSpeed()
	end
	local character = player.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	if hrp then
		return hrp.Position, hrp.AssemblyLinearVelocity.Magnitude
	end
	return nil, 0
end

local chipCooldown = 0
local function update(dt: number)
	-- the dispatches' signs: only for the Delivery job, and not while you carry a parcel (they lay under the way arrow)
	local signs = dispatchShown and state ~= "job" and not Driving.menuHold -- (26 Dec) not behind the main menu: it lay under your car's name
	for _, bb in dispatchSigns do
		if bb.Enabled ~= signs then
			bb.Enabled = signs
		end
	end
	local pos, speed = myPos()
	-- chips spin; touch one to collect it
	-- (2026-11-06, FPS: only the ones you can see: all 25 moved every frame, the whole map over)
	local spin = os.clock() * 2
	local camAt = workspace.CurrentCamera.CFrame.Position
	for k, chip in chipParts do
		if not collected[k] then
			local base = ActivityData.chips[k]
			if (base - camAt).Magnitude < 240 then
				chip.CFrame = CFrame.new(base + Vector3.new(0, math.sin(spin + k) * 0.4, 0)) * CFrame.Angles(0, spin + k, 0)
			end
		end
	end
	chipCooldown = math.max(0, chipCooldown - dt)
	if pos and chipCooldown <= 0 then
		for k, base in ActivityData.chips do
			if not collected[k] and (base - pos).Magnitude < 9 then
				chipCooldown = 1
				collected[k] = true
				refreshLabels()
				task.spawn(function()
					local ok, res = pcall(function()
						return call:InvokeServer("chip", k)
					end)
					if ok and type(res) == "table" and res.ok then
						UI.popup(`LEGENDS CHIP {res.count}/{res.total}`, res.cash, Theme.Money)
						Audio.cutUp(2, "CHIP")
					elseif not (ok and type(res) == "table" and res.have) then
						-- (2026-11-04) not paid: the chip stays in the world, to be picked up again
						collected[k] = nil
						refreshLabels()
					end
				end)
				break
			end
		end
	end

	local wanted = (player:GetAttribute("Wanted") :: number?) or 0
	local driving = Driving.isDriving()
	-- the duel pill: another driver close by, you free to race
	if duelPill then
		local who = if state == "idle" and driving and wanted == 0 and pos and not busy and not UI.firstDrive then nearestDriver(pos) else nil
		duelTarget = who
		duelPill.Visible = who ~= nil
		if who then
			duelWord.Text = string.upper(who.DisplayName)
		end
	end
	if state == "lobby" then
		local r = lobbyRace
		if not (r and driving and pos) or wanted > 0 then
			leaveLobby("You left the race lobby")
			return
		end
		if Vector3.new(pos.X - r.ring.X, 0, pos.Z - r.ring.Z).Magnitude > 28 then
			leaveLobby("You drove out of the race ring")
			return
		end
		local l = lobbies[r.id]
		local count = if l then l.count else 1
		cardTime.Text = fmtTime(math.max(0, lobbyStartsAt - os.clock()))
		cardSub.Text = (if count >= 2 then count .. " racers" else "Waiting for racers") .. " · stay in the ring"
		-- the racers' class badges (rebuilt only when they change)
		local classes = if l and type(l.classes) == "table" then l.classes else {}
		local key = ""
		for _, c in classes do
			key ..= tostring(c[1]) .. tostring(c[2]) .. ","
		end
		if key ~= racersKey then
			racersKey = key
			for _, ch in racersRow:GetChildren() do
				if ch:IsA("GuiObject") then
					ch:Destroy()
				end
			end
			for i, c in classes do
				local _, set = Pack.classBadge(if UI.isTouch then 18 else 32, { LayoutOrder = i, Parent = racersRow })
				set(tostring(c[1]), tonumber(c[2]) or 0, Config.CarClasses.Colors[tostring(c[1])])
			end
			racersRow.Visible = #classes > 0
		end
		return
	end
	if state == "idle" then
		pointArrow(if pos and driving then Activities.guideTo else nil)
		if not (pos and driving and wanted == 0 and speed < 5 and not busy) then
			still = 0
			return
		end
		-- stopped in a start ring or a dispatch ring
		local found: ActivityData.Race? = nil
		for _, r in ActivityData.races do
			if Vector3.new(pos.X - r.ring.X, 0, pos.Z - r.ring.Z).Magnitude < 15 then
				found = r
			end
		end
		local dispatch: number? = nil
		for k, d in ActivityData.dispatch do
			if Vector3.new(pos.X - d.pos.X, 0, pos.Z - d.pos.Z).Magnitude < 13 then
				dispatch = k
			end
		end
		if found or dispatch then
			still += dt
			if still > 1.2 then
				still = 0
				if found then
					joinLobby(found)
				elseif dispatch then
					startJob(dispatch)
				end
			end
		else
			still = 0
		end
		return
	end
	if not driving then
		cancel("You left the car")
		return
	end
	if wanted > 0 then
		cancel("The police are after you")
		return
	end
	local mode: string = state
	if mode == "race" and race and pos then
		local r = race
		local t = os.clock() - t0
		cardTime.Text = fmtTime(t)
		cardSub.Text = `CP {cp - 1}/{#r.checkpoints} · Gold {fmtTime(r.gold)}` -- (how many race: it is in the title)
		local target = r.checkpoints[cp]
		pointArrow(target)
		if target and Vector3.new(pos.X - target.X, 0, pos.Z - target.Z).Magnitude < A.CheckpointRadius then
			cp += 1
			Audio.play("tick", 0.7, 1.3)
			if cp > #r.checkpoints then
				finishRace()
				return
			end
			showCheckpoints()
		end
		if t > r.bronze * 3 then
			cancel("Race timed out")
		end
	elseif mode == "duel" and duel and pos then
		local d = duel
		cardTime.Text = fmtTime(os.clock() - t0)
		pointArrow(d.finish)
		if Vector3.new(pos.X - d.finish.X, 0, pos.Z - d.finish.Z).Magnitude < A.CheckpointRadius * 1.5 then
			finishDuel()
			return
		end
	elseif mode == "job" and job and pos then
		local drop = ActivityData.dropPoints[job.dest]
		local left = job.deadline - os.clock()
		cardTime.Text = fmtTime(math.max(0, left))
		cardTime.TextColor3 = if left < 15 then Theme.Danger else Color3.new(1, 1, 1)
		pointArrow(if job.first then nil else drop.pos)
		if Vector3.new(pos.X - drop.pos.X, 0, pos.Z - drop.pos.Z).Magnitude < (if job.first then Activities.FIRST_RANGE else 24) and speed < 10 then
			finishJob()
		elseif left < -10 and not job.first then
			cancel("Delivery failed: out of time")
		end
	end
end

-- the race lobbies waiting or racing now (the minimap's live markers)
function Activities.getLive(): { { pos: Vector3, racing: boolean, count: number } }
	local list = {}
	for id, l in lobbies do
		local r = ActivityData.raceById[id]
		if r then
			table.insert(list, { pos = r.ring, racing = l.racing, count = l.count })
		end
	end
	return list
end

-- where the current race checkpoint or delivery drop is (the minimap's target blip)
function Activities.getTarget(): Vector3?
	if state == "race" and race then
		return race.checkpoints[cp]
	elseif (state == "duel" or state == "countdown") and duel then
		return duel.finish
	elseif state == "job" and job then
		return ActivityData.dropPoints[job.dest].pos
	end
	return nil
end

-- the same, only when it is a delivery's: a place to find a way to. A race has its gates (client/RouteLine)
function Activities.getGoal(): Vector3?
	return if state ~= "race" then Activities.getTarget() else nil
end
-- (1 Jan 2027) the race you drive now: its whole way lies on the road and on the maps (client/RouteLine, client/RoadLine)
function Activities.getRace(): any
	return if state == "race" or state == "countdown" then race else nil
end

function Activities.init()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	call = Ask.remote("ActivityCall")
	if not call then
		return
	end
	buildWorld()
	buildHud()
	buildDuelPill()
	local push = remotes:WaitForChild("RacePush", 30) :: RemoteEvent?
	if push then
		push.OnClientEvent:Connect(function(msg: any)
			if type(msg) ~= "table" then
				return
			end
			if msg.kind == "lobbies" and type(msg.list) == "table" then
				-- a new race forming: say so (unless it's yours)
				for id, l in msg.list do
					local r = ActivityData.raceById[id]
					local was = lobbies[id]
					if r and (not was or was.racing) and not l.racing and lobbyRace ~= r and state == "idle" then
						UI.toast("RACE FORMING · " .. string.upper(r.name) .. " · " .. math.ceil(l.startsIn) .. " s to join (orange R on the map)", Color3.fromRGB(255, 170, 60))
					end
				end
				lobbies = msg.list
				lobbiesAt = os.clock()
				refreshLabels()
			elseif msg.kind == "go" then
				local r = ActivityData.raceById[msg.id]
				if r and (state == "lobby" or state == "idle") then
					startRace(r, tonumber(msg.t0in) or 3, tonumber(msg.racers) or 1, if typeof(msg.grid) == "CFrame" then msg.grid else nil)
				end
			elseif msg.kind == "finished" then
				local suffix = ({ "st", "nd", "rd" })[msg.place] or "th"
				UI.toast(tostring(msg.name) .. " finished " .. tostring(msg.place) .. suffix, Color3.fromRGB(255, 170, 60))
			elseif msg.kind == "duelAsk" then
				showAsk(tostring(msg.from), tonumber(msg.seconds) or A.DuelAskSeconds)
			elseif msg.kind == "duelNo" then
				UI.toast(tostring(msg.name) .. " said no", Theme.SubText)
			elseif msg.kind == "duelGo" and typeof(msg.finish) == "Vector3" then
				startDuel(msg.finish, tostring(msg.vs), tonumber(msg.t0in) or 3, tonumber(msg.pot) or A.DuelPot)
			elseif msg.kind == "duelLost" then
				UI.toast(tostring(msg.name) .. " won the duel: finish for second place", Theme.Warning)
			elseif msg.kind == "duelEnd" then
				if duel then
					endRun()
					UI.toast("The duel timed out", Theme.Warning)
				end
			end
		end)
	end
	-- the lobby countdowns on the ring signs tick down
	task.spawn(function()
		while true do
			task.wait(1)
			if next(lobbies) then
				refreshLabels()
			end
		end
	end)
	task.spawn(function()
		local ok, res = pcall(function()
			return call:InvokeServer("state")
		end)
		if ok and type(res) == "table" then
			if type(res.races) == "table" then
				for id, t in res.races do
					if type(t) == "number" then
						bests[id] = t
					end
				end
			end
			if type(res.chips) == "table" then
				for _, k in res.chips do
					collected[k] = true
				end
			end
		end
		refreshLabels()
	end)
	refreshLabels()
	RunService.Heartbeat:Connect(function(dt)
		update(dt)
		-- (24 Dec) this card stands where the HUD's stack under the map is: the goal, the daily streak and the rewards wait
		local under = UI.rightStack()
		local hide = card.Visible or UI.fireOnFoot -- (26 Dec: the gift rows end under the FIRE button)
		if under and under.Visible == hide then
			under.Visible = not hide
		end
		-- (24 Dec) this screen lies over the windows: all of it steps aside while one is open (another player's race
		-- question too: it runs out by itself)
		gui.Enabled = not (UI.modalOpen or Pack.isUp()) and player.PlayerGui:FindFirstChild("PhotoMode") == nil
	end)
end

-- (27 Nov) the dispatch rings' DELIVERY JOBS signs show only while your job is Delivery
function Activities.showDispatch(on: boolean)
	dispatchShown = on
end

return Activities
