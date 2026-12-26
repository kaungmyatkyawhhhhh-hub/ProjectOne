--[[
	CarJobsClient (26 Dec 2026): the screen and the parked cars of the car jobs (server/CarJobs.lua decides everything that pays;
	numbers and places: shared/CarJobData.lua).
	  * the message: two cars to choose from at the top (picture in its paint, half the plate, the pay). 1 / 2 on a keyboard,
	    d-pad left / down on a controller
	  * the job's tile under the round map: what to find, the clock; on the drive the pay (it falls red with every hit and
	    climbs with every close pass). No words over the road
	  * six parked cars on the street, drawn on this player's game only: two car models in all, so a phone loads little.
	    The one you are beside shows its plate big above it
	  * the lock: a marker runs along a bar, tap while it is on the green. One big button, E or X
	  * the pay card at the garage
	Nothing runs while there is no job.
]]

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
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

local CarJobsClient = {}

local player = Players.LocalPlayer
local new, tween = Pack.new, UI.kit.tween
local touch = UI.isTouch
local MINUS = Color3.fromRGB(255, 142, 132) -- (Pack.RED is too dark for small words)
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

local function covered(): boolean
	return UI.modalOpen or Pack.isUp() or UI.firstDrive == true or player.PlayerGui:FindFirstChild("PhotoMode") ~= nil
end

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
			table.insert(tails, { part = d, material = d.Material })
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
local lockCard: any = nil
local lockStop: { RBXScriptConnection } = {}
local green: any, marker: any, tries = nil, nil, {} :: { any }
local pillsOff: any = nil -- (the GET IN button of your own car: it waits while the lock is open)
local stillAt: number? = nil -- (tapped: the marker stands where it was until the server's answer)

local function closeLock()
	for _, c in lockStop do
		c:Disconnect()
	end
	table.clear(lockStop)
	if lockCard then
		lockCard:Destroy()
		lockCard = nil
	end
	if pillsOff then
		pillsOff.Visible = true
		pillsOff = nil
	end
	stillAt = nil
	for _, s in stands do
		s.prompt.Enabled = job ~= nil and job.phase == "find" and not s.model:GetAttribute("Tried")
	end
end

local function place(at: number)
	marker.Position = UDim2.fromScale(at, 0.5)
end

local function tap()
	local j = job
	local l = j and j.lock
	local t = workspace:GetServerTimeNow()
	if not lockCard or not l or stillAt or t < l.t0 then
		return
	end
	local at = D.mark(t, l.t0, l.sweep)
	stillAt = at
	place(at)
	local good = math.abs(at - l.zone) <= l.half + D.Slack
	if good then
		Audio.ui("Confirm", 0.9 + l.k * 0.12)
		tries[l.k].Size = UDim2.fromScale(1, 1)
	else
		Audio.ui("Error")
		Pack.hop(lockCard:FindFirstChild("Face")) -- (not the card itself: its scale is the screen's)
	end
	marker.ImageColor3 = if good then Pack.MONEY else Pack.RED
	task.spawn(function()
		local res = ask("tap", t)
		if not res and lockCard then
			stillAt = nil -- (it didn't count: the marker runs on)
			marker.ImageColor3 = Pack.WHITE
		end
	end)
end

local function showLock()
	local l = job.lock
	if not lockCard then
		for _, s in stands do
			s.prompt.Enabled = false
		end
		local pills = player.PlayerGui:FindFirstChild("Pills", true)
		if pills and pills.Visible then
			pills.Visible = false
			pillsOff = pills
		end
		local w, h = q(620, 344), q(188, 112)
		lockCard = Pack.scaled({ Name = "CarJobLock", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -q(60, 14)), Size = UDim2.fromOffset(w, h), Parent = UI.screen() })
		local face = Pack.piece("tile", nil, { Name = "Face", Size = UDim2.fromScale(1, 1), Parent = lockCard }, "ImageButton")
		local side = q(22, 12)
		table.clear(tries)
		for i = 1, 3 do
			local gap = q(10, 6)
			local each = (w - 2 * side - 2 * gap) / 3
			local _, fill = Pack.bar({ Accent = "green", Position = UDim2.fromOffset(side + (i - 1) * (each + gap), q(18, 10)), Size = UDim2.fromOffset(each, q(10, 6)), ZIndex = 2, Parent = face })
			fill.ZIndex = 3
			tries[i] = fill
		end
		local bar, fill = Pack.bar({ Accent = "green", Position = UDim2.fromOffset(side, q(48, 27)), Size = UDim2.new(1, -2 * side, 0, q(38, 24)), ZIndex = 2, Parent = face })
		fill.ZIndex = 3
		green = fill
		marker = Pack.icon("down", q(58, 34), { Name = "Marker", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 5, Parent = bar })
		local b = Pack.button("green", "NOW!", q(34, 20), { Name = "Tap", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -q(16, 8)), Size = UDim2.new(1, -2 * side, 0, q(72, 44)), ZIndex = 3, Parent = face })
		if not touch then
			local key = Pack.piece("gold", 4, { Name = "Key", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Size = UDim2.fromOffset(48, 48), ZIndex = 5, Parent = b })
			Pack.text(if UserInputService.GamepadEnabled and not UserInputService.KeyboardEnabled then "X" else "E", 26, 0, { TextColor3 = Pack.ON_GOLD, ZIndex = 6, Parent = key })
		end
		-- (the press itself, not the let-go: the moment counts. The whole card is the target)
		for _, o in { face, b } do
			table.insert(lockStop, o.InputBegan:Connect(function(input: InputObject)
				if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
					tap()
				end
			end))
		end
		table.insert(lockStop, UserInputService.InputBegan:Connect(function(input, processed)
			if (input.KeyCode == Enum.KeyCode.E and not processed) or input.KeyCode == Enum.KeyCode.ButtonX then
				tap()
			end
		end))
		table.insert(lockStop, RunService.RenderStepped:Connect(function()
			local now = job and job.lock
			if now and not stillAt then
				place(D.mark(workspace:GetServerTimeNow(), now.t0, now.sweep))
			end
		end))
	end
	for i, fill in tries do
		fill.Size = UDim2.fromScale(if i < l.k then 1 else 0, 1)
	end
	green.Position = UDim2.fromScale(l.zone - l.half, 0)
	green.Size = UDim2.fromScale(l.half * 2, 1)
	marker.ImageColor3 = Pack.WHITE
	stillAt = nil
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
-- (under the police stars while they count)
local function payTop(): number
	return if ((player:GetAttribute("Wanted") :: number?) or 0) > 0 then q(170, 66) else q(120, 10)
end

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
	local mid, w = Pack.mid(q(520, 300))
	local line, head = q(38, 19), q(70, 36)
	local c = Pack.scaled({ Name = "CarJobPay", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, mid, 0, payTop()), Size = UDim2.fromOffset(w, head + #rows * line + q(14, 8)), Parent = UI.screen() })
	local face = Pack.card(Pack.LOOK.green, { Name = "Face", Size = UDim2.fromScale(1, 1), Parent = c }, "TextButton")
	local side = q(24, 14)
	local function word(words: string, y: number, h: number, size: number, out: number, color: Color3, align: any): any
		return Pack.text(words, size, out, { TextColor3 = color, TextXAlignment = align, Position = UDim2.fromOffset(side, y), Size = UDim2.new(1, -2 * side, 0, h), ZIndex = 3, Parent = face })
	end
	word("CAR DELIVERED", q(8, 4), head - q(12, 6), q(26, 14.5), q(6, 3.6), Pack.WHITE, LEFT)
	local total = word("", q(8, 4), head - q(12, 6), q(40, 21), q(8, 4.5), Pack.MONEY, RIGHT)
	for i, r in rows do
		local y = head + (i - 1) * line
		word(r[1], y, line, q(22, 12), 0, Pack.WHITE, LEFT)
		word((if r[2] < 0 then "-" else "+") .. UI.formatCash(math.abs(r[2])), y, line, q(22, 12), 0, if r[2] < 0 then MINUS else Pack.WHITE, RIGHT)
	end
	-- (counted up once)
	task.spawn(function()
		local t0 = os.clock()
		while c.Parent do
			local k = math.min(1, (os.clock() - t0) / 0.8)
			total.Text = UI.formatCash(math.floor(m.cash * k))
			if k >= 1 then
				break
			end
			task.wait()
		end
	end)
	Audio.ui("Cash")
	local function gone()
		if c.Parent then
			c:Destroy()
		end
	end
	face.Activated:Connect(gone)
	task.spawn(function()
		local stop = os.clock() + 7
		while c.Parent and os.clock() < stop do
			c.Visible = not covered()
			c.Position = UDim2.new(0.5, mid, 0, payTop())
			if Driving.isDriving() and Driving.getSpeed() > 40 then
				break -- (you are off again: nothing over the road)
			end
			task.wait(0.25)
		end
		gone()
	end)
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
