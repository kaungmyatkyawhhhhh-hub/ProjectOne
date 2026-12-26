--[[
	Guide (client; owner, 25 Dec 2026: "Redesign the tutorial to be interactive and fun instead of relying on boring
	instructions. Teach players through actual gameplay ... Make the player's first interaction with the main gameplay
	mechanic incredibly satisfying"; vault "City Legends/2026-12-25 First minute - playable tutorial.md")
	A new player's first drive, about 20 seconds, on the stretch of road in shared/FirstDrive. Nothing to read: the button
	to press lights up, and pressing it does something good at once. Only the money, the dial and the buttons it teaches
	are on the screen (UI.setFirstDrive).
	  GAS      a boosted launch, the parcel is already in the car
	  passes   one car on the right, one on the left: each comes close by itself, so every pass pays
	  thread   two cars with you between them, in slow motion: the big moment
	  ◀ ▶      a slow car in your own lane: steer round it (it gets out of the way if you don't)
	  BRAKE    at the drop (it brakes by itself if you don't): DELIVERED
	Holding GAS alone is enough to finish. Afterwards: the full screen, and one line with the next goal.
	The cars are the street's own traffic, moved by moveCar (Traffic's `staged`). server/Guide keeps the step (player
	attribute "Guide": 1 pick a car, 2 car out, 3 driving, 4 delivered, none = done); SKIP ends it for good.
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local ActivityData = require(Shared:WaitForChild("ActivityData"))
local FirstDrive = require(Shared:WaitForChild("FirstDrive"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Driving = require(script.Parent:WaitForChild("Driving")) :: any
local Traffic = require(script.Parent:WaitForChild("Traffic")) :: any
local Activities = require(script.Parent:WaitForChild("Activities")) :: any
local MainMenu = require(script.Parent:WaitForChild("MainMenu")) :: any
local GoalsClient = require(script.Parent:WaitForChild("GoalsClient")) :: any
local RewardFx = require(script.Parent:WaitForChild("RewardFx")) :: any
local FirstCustomer = require(script.Parent:WaitForChild("FirstCustomer")) :: any

local player = Players.LocalPlayer
local Guide = {}

local DONE = 99
local LANE = FirstDrive.LANE
local EDGE = 12.2 -- a car's middle never goes further out than this (the outer lane's own middle is LANE)
local CRUISE = Config.mphToSps(62) -- studs/s: the guided top speed; LAST after the slow car
local LAST = Config.mphToSps(74)
local GOAL_SECONDS = 7

-- the show, from where the car starts: studs ahead, side (-1 left, 1 right, 0 your own lane), how close it comes
local SHOW = {
	{ kind = "one", at = 115, side = 1, close = 1.8 },
	{ kind = "one", at = 240, side = -1, close = 1.5 },
	{ kind = "pair", at = 365, side = -1, close = 1.1 },
	{ kind = "pair", at = 365, side = 1, close = 1.1 },
	{ kind = "slow", at = 525, side = 0, close = 1.6 },
}

local call: RemoteFunction? = nil
local function ask(what: string, arg: any?): any
	if not call then
		return nil
	end
	local ok, res = pcall(function()
		return (call :: RemoteFunction):InvokeServer(what, arg)
	end)
	return if ok then res else nil
end

local function step(): number
	return if player:GetAttribute("GuideSkipped") then DONE else tonumber(player:GetAttribute("Guide")) or DONE
end

local asked: { [number]: boolean } = {}
local function report(n: number)
	if not asked[n] then
		asked[n] = true
		task.spawn(function()
			for _ = 1, 8 do
				if ask("step", n) ~= nil then
					return
				end
				task.wait(0.4) -- (the server's 0.2 s limit, or the save isn't loaded yet)
			end
			asked[n] = nil
		end)
	end
end

---------------------------------------------------------------------
-- The drive
---------------------------------------------------------------------
type Car = { npc: any, kind: string, side: number, close: number, d: number, lat: number, lane: number, v: number, latV: number, honked: boolean?, sided: boolean? }
local run: any = nil -- the drive that is on now
local dropD = 0 -- the drop, along the path
local dropAt: Vector3? = nil

-- another player's car in that lane, close ahead or beside (their cars are solid)
local function laneTaken(lat: number): boolean
	for _, o in run.others do
		if math.abs(o.lat - lat) < 6 and o.d > run.d - 22 and o.d < run.d + 110 then
			return true
		end
	end
	return false
end

local function release(c: Car)
	local i = table.find(run.cars, c)
	if i then
		table.remove(run.cars, i)
	end
	Traffic.unstage(c.npc)
end

-- one car of the show, every frame in place of its own driving (dt is already slow in slow motion)
local function moveCar(c: Car, dt: number)
	local r = run
	local gap = c.d - r.d
	local clear = r.half + c.npc.width / 2
	-- along: it waits, pulls away as you come, and never gets away from you
	local want = if r.on and gap < 175 then (if c.kind == "slow" then 15 else 21) else 0
	c.v += math.clamp(want - c.v, -14 * dt, 9 * dt)
	c.d += c.v * dt
	-- across: near you it keeps to its side of your car, a hand's width away
	local target, rate = c.lane, 8
	if r.on and gap < 135 and gap > -14 then
		local off = c.lat - r.lat
		if c.kind == "slow" then
			if gap > 100 and not r.steered then
				-- (it stands in YOUR lane, whichever that is)
				c.lane = math.clamp(math.round(r.lat / LANE), -1, 1) * LANE
				target, rate = c.lane, 12
			elseif math.abs(off) > clear * 0.75 and not c.honked then
				c.side = math.sign(off)
				target = r.lat + c.side * (clear + c.close)
				if gap > 60 then
					target = c.lane + math.clamp(target - c.lane, -4, 4)
				else
					rate = 22 -- (you swerve back at it: it makes room)
				end
			elseif gap < 80 then
				-- nobody steered: it gets out of the way itself (at 60 mph this is one second before it)
				if not c.honked then
					c.honked = true
					c.side = if r.lat > 2 then -1 else 1
					Audio.play("HornCar", 0.5, 1.05, c.npc.root)
				end
				-- (you steer after all: it goes the other way)
				local lead = r.lat + r.latV * 0.4 - c.lane
				if gap > 30 and math.abs(lead) > 3 then
					c.side = -math.sign(lead)
				end
				target, rate = r.lat + c.side * (clear + c.close), 22
			end
		else
			if not c.sided then
				c.sided = true
				-- you are in an outer lane: no room on its far side, so it takes the other one
				if math.abs(r.lat) > 5 and math.sign(r.lat) == c.side then
					c.side = -c.side
					if c.kind == "pair" then
						c.close = 60 -- (the second of the pair is there already: this one only drives along)
					end
				end
			end
			target = r.lat + c.side * (clear + c.close)
		end
		if math.abs(c.lat - r.lat) < clear + 0.5 and gap < 40 then
			rate = 24 -- (never into you)
		end
	end
	target = math.clamp(target, -EDGE, EDGE)
	local side = math.clamp((target - c.lat) * (if rate > 15 then 7 else 3), -rate, rate)
	c.latV += math.clamp(side - c.latV, -90 * dt, 90 * dt)
	c.lat += c.latV * dt
	local at, dir = FirstDrive.at(c.d)
	local right = Vector3.new(dir.X, 0, dir.Z).Unit:Cross(Vector3.yAxis)
	local npc = c.npc
	npc.pos = at + right * c.lat
	npc.fwd = if c.v > 4 then (dir * c.v + right * math.clamp(c.latV, -c.v * 0.2, c.v * 0.2)).Unit else dir
	npc.speed = c.v
	if gap < -48 or c.d > FirstDrive.LENGTH - 30 then
		task.defer(function()
			if run == r and table.find(r.cars, c) then
				release(c)
			end
		end)
	end
end

-- what the car gets: your own input, helped where a first-timer needs it
local function hands(s: any, _dt: number, throttle: number, brake: number, steer: number, hand: boolean): (number, number, number, boolean)
	local r = run
	if not r then
		return throttle, brake, steer, hand
	end
	local d, lat, dir = FirstDrive.project(s.root.Position)
	local fwd = s.root.CFrame.LookVector
	fwd = Vector3.new(fwd.X, 0, fwd.Z).Unit
	local right = Vector3.new(dir.X, 0, dir.Z).Unit:Cross(Vector3.yAxis)
	local v = s.vel:Dot(fwd)
	r.latV = s.vel:Dot(right)
	r.d, r.lat, r.v, r.half, r.state = d, lat, v, s.width / 2, s
	r.along = fwd:Dot(dir)
	if Driving.menuHold or Driving.loadHold or UI.isGarageOpen() then
		s.guideBoost = false
		return throttle, brake, steer, hand
	end
	r.gas, r.brake, r.turn = throttle, brake, steer
	if throttle > 0.3 and not r.on and r.shown then
		r.on, r.t0 = true, os.clock()
	end
	if math.abs(steer) > 0.3 then
		if r.slow and r.slow.d - d < 230 and not (r.pair and r.pair.d > d - 8) then
			r.steered = true
		end
	end
	s.guideBoost = r.on and throttle > 0.3 and v < r.top - 4 and not r.stopping
	-- the drop: it stops by itself when you don't
	local left = dropD - d
	-- (each car's own brakes; under 20 frames a second the car's time runs behind the road, so it needs more room)
	local full = math.clamp(if s.axle then s.brakeAxle * s.brakeK * 0.9 else 31, 16, 60) / r.lag
	r.stopIn = v * v / (1.7 * full) + v * 0.12 + 8
	if r.on and v > 3 and left < r.stopIn and left > -24 then
		r.stopping = true
	elseif r.stopping and math.abs(left) > 24 and v < 3 then
		r.stopping = false -- (stopped short of it: on you go)
	end
	if r.stopping and (left < 10 or v < 4) then
		s.guideBoost = false
		throttle = 0
		if v > 4 then
			brake = 1
		else
			brake, hand = 0, true
		end
	elseif r.stopping or (r.on and brake > 0.3 and not r.slow and left > 0 and left < 320) then
		-- (26 Dec) your own BRAKE too: one even stop that ends on the drop, however early you press
		local room = math.max(left - 8, 1)
		r.curve = r.curve or math.max(v * v / room, 20)
		local over = v - math.sqrt(r.curve * room) -- (faster than that stop has it here)
		s.guideBoost = false
		throttle = math.clamp(-over / 8, 0, 0.6)
		brake = if throttle > 0 then 0 else math.clamp(r.curve / 2 / full + over / 8, 0, 1)
	elseif r.on then
		r.curve = nil
		throttle = math.min(throttle, math.clamp((r.top - v) / 5, 0.12, 1))
	end
	-- the arrows move the car across the road for as long as they are held, never over the kerb or the median (and near the
	-- pair never out of the middle: the big moment must happen to everybody). Thumb off: it keeps to the nearest lane (to
	-- the middle one before the pair, to the kerb side at the drop)
	if v > 3 then
		local want, ahead, most01
		if math.abs(steer) > 0.15 then
			local wide = if r.pair and r.pair.d - d < 240 and r.pair.d > d - 4 then 2.5 else LANE
			want, ahead, most01 = math.clamp(lat + steer * 13, -wide, wide), math.max(14, v * 0.5), 1
		else
			local lane = math.clamp(math.round((lat + r.latV * 0.45) / LANE), -1, 1)
			if r.pair and r.pair.d - d < 260 and r.pair.d > d then
				lane = 0
			elseif left < 290 and not r.slow then
				lane = 1
			end
			if laneTaken(lane * LANE) then
				for _, other in { 0, 1, -1 } do
					if not laneTaken(other * LANE) then
						lane = other
						break
					end
				end
			end
			-- (a long easy line over to the kerb: a short one swung past it)
			want, ahead, most01 = lane * LANE, math.max(16, v * (if left < 290 then 0.95 else 0.65)), 0.6
		end
		-- (room for the car beside you: you can't push it over the kerb)
		for _, c in r.cars do
			if c.side ~= 0 and c.close < 10 and c.d - d < 70 and c.d - d > -12 then
				local room = EDGE - (s.width + c.npc.width) / 2 - 0.8
				want = if c.side > 0 then math.min(want, room) else math.max(want, -room)
			end
		end
		local p, pdir = FirstDrive.at(d + ahead)
		local to = p + Vector3.new(pdir.X, 0, pdir.Z).Unit:Cross(Vector3.yAxis) * want - s.root.Position
		to = Vector3.new(to.X, 0, to.Z)
		local side = to:Dot(fwd:Cross(Vector3.yAxis))
		local wheel = math.atan(2 * s.wheelbase * side / math.max(to:Dot(to), 1))
		local most = math.rad(36) * s.steerK / (1 + (math.abs(v) / 96) ^ 1.3)
		steer = math.clamp(wheel / most, -most01, most01)
	end
	return throttle, brake, steer, hand
end

---------------------------------------------------------------------
-- What lights up
---------------------------------------------------------------------
local KEYS = { gas = { "W", "R2" }, steer = { "A  D", "L" }, brake = { "S", "L2" } }
local WORDS = { gas = "HOLD GAS", steer = "STEER", brake = "BRAKE" }
local TOUCH = { gas = { "GAS" }, steer = { "SteerLeft", "SteerRight" }, brake = { "BRAKE" } }
local taught: string? = nil
local lit: { any } = {}

local function touchDrive(): any
	local g = player.PlayerGui:FindFirstChild("TouchDrive")
	return g and g:FindFirstChild("Drive", true)
end

local function teach(what: string?)
	if what == taught then
		return
	end
	taught = what
	for _, o in lit do
		o:Destroy()
	end
	table.clear(lit)
	if not what then
		return
	end
	local calm = GuiService.ReducedMotionEnabled
	local drive = UI.isTouch and touchDrive()
	if drive then
		local first: any = nil
		for _, name in TOUCH[what] do
			local b = drive:FindFirstChild(name, true) :: any
			if b then
				first = first or b
				local glow = Pack.new("Frame", { Name = "Teach", BackgroundColor3 = Pack.GOLD, BackgroundTransparency = 0.35, BorderSizePixel = 0, Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), ZIndex = 1, Parent = b })
				table.insert(lit, glow)
			end
		end
		if first then
			-- the word stands over the button, a bouncing arrow between them
			local x = if what == "steer" then 86 else first.Position.X.Offset + first.Size.X.Offset / 2
			local top = first.Position.Y.Offset - first.Size.Y.Offset
			local from = if what == "steer" then 0.5 elseif what == "gas" then 0.74 else 0.5
			local word = Pack.text(WORDS[what], 24, 6, { Name = "TeachWord", TextWrapped = false, AnchorPoint = Vector2.new(from, 1), Position = UDim2.new(0, x, 1, top - 34), Size = UDim2.fromOffset(170, 32), ZIndex = 5, Parent = first.Parent })
			local arrow = Pack.icon("down", 26, { Name = "TeachArrow", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0, x, 1, top - 8), ZIndex = 5, Parent = first.Parent })
			table.insert(lit, word)
			table.insert(lit, arrow)
			Pack.hop(word, 1.3)
			if not calm then
				Pack.float(arrow, 5)
			end
		end
	else
		local pad = UserInputService:GetLastInputType().Name:find("Gamepad") ~= nil
		local row = Pack.scaled({ Name = "Teach", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -150), Size = UDim2.fromOffset(620, 74), ZIndex = 20, Parent = UI.screen() })
		Pack.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 16), Parent = row })
		Pack.text(WORDS[what], 46, 9, { Name = "TeachWord", TextWrapped = false, LayoutOrder = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), ZIndex = 21, Parent = row })
		for i, k in string.split(KEYS[what][if pad then 2 else 1], "  ") do
			local key = Pack.piece("gold", 4, { Name = "Key", LayoutOrder = 1 + i, Size = UDim2.fromOffset(66, 66), ZIndex = 21, Parent = row })
			Pack.text(k, 36, 0, { TextColor3 = Pack.ON_GOLD, ZIndex = 22, Parent = key }):SetAttribute("NoLang", true)
		end
		table.insert(lit, row)
	end
	Audio.ui("Tab", 1.2)
end

-- a slow breath on what is lit (off with Reduced Motion)
local function breathe()
	if #lit == 0 or GuiService.ReducedMotionEnabled then
		return
	end
	local k = 0.5 + 0.5 * math.sin(os.clock() * 7)
	for _, o in lit do
		if o.Name == "Teach" and o:IsA("Frame") and o.BackgroundTransparency < 1 then
			o.BackgroundTransparency = 0.25 + 0.5 * k
		end
	end
end

-- the parcel and how far it still is (top middle), SKIP (top left, where the four tiles come later)
local top: any, far: any, skip: any = nil, nil, nil
local function skipIt()
	Audio.click()
	player:SetAttribute("GuideSkipped", true) -- (ends it at once; the server's answer clears "Guide")
	task.spawn(function()
		for _ = 1, 8 do
			if ask("skip") ~= nil then
				break
			end
			task.wait(0.4)
		end
	end)
end
local function showTop(on: boolean)
	if not on then
		if top then
			top:Destroy()
			skip:Destroy()
			top, far, skip = nil, nil, nil
		end
		return
	end
	if top then
		return
	end
	local touch = UI.isTouch
	local h = if touch then 34 else 60
	top = Pack.scaled({ Name = "FirstParcel", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, if touch then 10 else 26), Size = UDim2.fromOffset(h * 5, h), Parent = UI.screen() })
	Pack.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, h * 0.2), Parent = top })
	Pack.icon("parcel", h * 0.9, { LayoutOrder = 1, Parent = top })
	far = Pack.text("", h * 0.72, h * 0.16, { Name = "Far", TextWrapped = false, LayoutOrder = 2, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), Parent = top })
	skip = Pack.scaled({ Name = "FirstSkip", Position = if touch then UDim2.fromOffset(14, 6) else UDim2.fromOffset(36, 32), Size = if touch then UDim2.fromOffset(84, 44) else UDim2.fromOffset(132, 60), Parent = UI.screen() }, nil, Pack.topInset())
	local b = Pack.button("dark", "SKIP", if touch then 15 else 26, { Name = "Skip", Size = UDim2.fromScale(1, 1), Parent = skip })
	b.Activated:Connect(skipIt)
	if not touch and UserInputService.GamepadEnabled then
		Pack.text("B", 20, 0, { Name = "Pad", Position = UDim2.new(1, 8, 0, 0), Size = UDim2.new(0, 24, 1, 0), Parent = skip }):SetAttribute("NoLang", true)
	end
end

---------------------------------------------------------------------
-- Begin, every frame, end
---------------------------------------------------------------------
local function finish(delivered: boolean?)
	local r = run
	if not r then
		return
	end
	Traffic.keepOff = nil
	while #r.cars > 0 do
		release(r.cars[1])
	end
	run = nil
	Driving.guide, Driving.cutMph, Driving.onPaid = nil, nil, nil
	if not delivered then
		Activities.cancelFirst()
		FirstCustomer.stop()
	else
		FirstCustomer.happy()
		-- (the pay lands on a car that stands still, also with a thumb still on GAS)
		local function hold(_s: any, _dt: number, _t: number, _b: number, steer: number): (number, number, number, boolean)
			return 0, 0, steer, true
		end
		Driving.guide = hold
		task.delay(1.4, function()
			if Driving.guide == hold then
				Driving.guide = nil
			end
		end)
	end
	Driving.timeK, Traffic.timeK = 1, 1
	if r.state then
		r.state.guideBoost = false
	end
	teach(nil)
	showTop(false)
	local drive = touchDrive()
	for _, name in { "SteerLeft", "SteerRight", "BRAKE" } do
		local b = drive and drive:FindFirstChild(name, true)
		if b then
			b.Visible = true
		end
	end
	UI.setFirstDrive(false)
end

local function begin(root: BasePart)
	local d, lat = FirstDrive.project(root.Position)
	if math.abs(lat) > 16 or d > dropD - 420 then
		return -- (the car came out somewhere else)
	end
	run = { cars = {}, others = {}, d = d, lat = lat, v = 0, half = 3, latV = 0, along = 1, top = CRUISE, k = 1, lag = 1, on = false, off = 0, seen = 0 }
	Traffic.keepOff = function(pos: Vector3): boolean
		if pos.X < 34640 or pos.X > 34870 or pos.Z < 25650 or pos.Z > 27050 then
			return false
		end
		local _, side = FirstDrive.project(pos)
		return math.abs(side) < 17
	end
	Traffic.clearRoad()
	local list = Traffic.stage(#SHOW)
	for i, b in SHOW do
		local npc = list[i]
		if npc then
			local lane = if b.side == 0 then math.clamp(math.round(lat / LANE), -1, 1) * LANE else b.side * LANE
			local c: Car = { npc = npc, kind = b.kind, side = b.side, close = b.close, d = d + b.at, lat = lane, lane = lane, v = 0, latV = 0 }
			table.insert(run.cars, c)
			if b.kind == "slow" then
				run.slow = c
			elseif b.kind == "pair" then
				run.pair, run.pairs = c, (run.pairs or 0) + 1
			end
			npc.staged = function(dt: number)
				moveCar(c, dt)
			end
			moveCar(c, 0)
		end
	end
	Driving.guide, Driving.cutMph = hands, FirstDrive.CUT_MPH
	if dropAt then
		local _, dir = FirstDrive.at(dropD)
		FirstCustomer.start(dropAt, dir) -- (somebody waves there: where to stop, without a word)
	end
	-- the big one: its own card, everything at once
	Driving.onPaid = function(info: any): boolean
		local pair = run and run.pair
		if not pair or run.threaded or math.abs(pair.d - run.d) > 45 or not string.find(tostring(info.label), "THREAD") then
			return false
		end
		run.threaded = true
		local amount = tonumber(info.amount) or 0
		local pay = "+" .. UI.formatCash(amount)
		local card = Pack.band(UI.screen(), "THREAD THE NEEDLE", pay, "orange", if UI.isTouch then 0.365 else 0.285, 1.7) -- (under the COMBO line)
		for _, w in card:GetChildren() do
			if w:IsA("TextLabel") then
				w.TextColor3 = if w.Text == pay then Pack.MONEY else Pack.GOLD
				w.TextSize *= if w.Text == pay then 1.35 else 1
			end
		end
		RewardFx.cash(amount)
		UI.whiteFlash(0.45, 0.35)
		Audio.boom(0.7)
		Driving.buzz(1, 0.35)
		local s = run.state
		if s then
			s.fovPunch += 9
			s.shake = math.max(s.shake, 0.55)
		end
		return true
	end
	UI.setFirstDrive(true)
	local drive = touchDrive()
	for _, name in { "SteerLeft", "SteerRight", "BRAKE" } do
		local b = drive and drive:FindFirstChild(name, true)
		if b then
			b.Visible = false -- (they come with the first metres: one button at a time)
		end
	end
end

-- the moment GAS goes down
local function launch()
	local r = run
	r.launched = true
	report(3)
	teach(nil)
	local s = r.state
	s.fovPunch += 10
	s.shake = math.max(s.shake, 0.5)
	s.camLag += 2.5
	Audio.whoosh(0.7, 1.4)
	Driving.buzz(1, 0.3)
	local drive = touchDrive()
	for _, name in { "SteerLeft", "SteerRight", "BRAKE" } do
		local b = drive and drive:FindFirstChild(name, true)
		if b then
			b.Visible = true
			Pack.hop(b, 0.6)
		end
	end
end

local function drive(dt: number)
	local r = run
	local s = r.state
	if not s then
		return
	end
	r.lag += (math.clamp(dt * 20, 1, 3) - r.lag) * math.min(1, dt * 3)
	-- the other players' cars on this road (four times a second)
	r.seen -= dt
	if r.seen <= 0 then
		r.seen = 0.25
		table.clear(r.others)
		local cars = workspace:FindFirstChild("PlayerCars")
		for _, car in (if cars then cars:GetChildren() else {}) do
			if car:IsA("Model") and car:GetAttribute("Owner") ~= player.UserId then
				local d, lat = FirstDrive.project(car:GetPivot().Position)
				table.insert(r.others, { d = d, lat = lat })
			end
		end
		if not r.on then
			Traffic.clearRoad() -- (the road stays free until you go: only the show's cars on it)
		end
	end
	local screen = UI.screen()
	local hud = screen:FindFirstChild("HUD", true) :: any
	local open = hud ~= nil and hud.Visible and not Driving.loadHold and not UI.loadingWaiting() and not UI.isGarageOpen() and not MainMenu.isOpen()
	r.shown = open
	showTop(open)
	local left = dropD - r.d
	if far then
		local t = UI.distText(left)
		if far.Text ~= t then
			far.Text = t
		end
	end
	if r.on and not r.launched then
		launch()
	end
	if r.on and not r.sent and os.clock() - (r.sentAt or 0) > 1.5 then
		r.sentAt = os.clock()
		r.sent = Activities.startFirst()
	elseif r.sent and Activities.getTarget() == nil then
		r.sent = false -- (the run was lost: again)
	end
	-- slow motion: between the pair; and before the slow car while you haven't steered
	local slow = 1
	local before = r.pair ~= nil and r.pair.d > r.d - 8 -- (the pair first: nothing else lights up over the big moment)
	if not GuiService.ReducedMotionEnabled and r.v > 45 then
		local p = r.pair
		if p and r.pairs == 2 and math.abs(r.lat) < 4 and p.d - r.d < 21 and p.d - r.d > -7 then
			slow = 0.34
		elseif r.slow and not before and not r.steered and not r.slow.honked and r.slow.d - r.d < 135 and r.slow.d > r.d then
			slow = 0.45
		end
	end
	if slow < r.k then
		r.k = math.max(slow, r.k - dt * 3.2)
	elseif slow > r.k then
		r.k = math.min(slow, r.k + dt * 2.6)
	end
	Driving.timeK, Traffic.timeK = r.k, r.k
	if r.slow and r.slow.d < r.d - 6 then
		r.slow = nil
		r.top = LAST -- (the last stretch: one more push)
		s.fovPunch += 6
		Audio.whoosh(0.5, 1.6)
	end
	if r.pair and r.pair.d < r.d - 40 then
		r.pair = nil
	end
	-- what lights up now
	local what: string? = nil
	if open then
		if not r.on then
			what = "gas"
		elseif left < (r.stopIn or 0) + r.v * 0.9 + 10 and left > 0 and not r.slow and (r.v > 20 or (r.braking and r.v > 3)) then
			what = "brake"
		elseif r.slow and not before and r.slow.d - r.d < 215 and not r.steered and not r.slow.honked then
			what = "steer"
		elseif r.gas < 0.2 and r.v < 35 and not r.stopping and os.clock() - r.t0 > 1 then
			what = "gas"
		end
	end
	r.braking = what == "brake"
	teach(what)
	breathe()
	-- stuck, off the road or the wrong way for 3.5 s: back in the lane
	if open and r.on and (left < -36 or (left < -20 and r.v < 3) or not r.stopping and ((r.gas > 0.3 and math.abs(r.v) < 4) or math.abs(r.lat) > 19 or r.along < -0.2)) then
		r.off += dt
		if r.off > 3.5 then
			r.off = 0
			local d = math.min(r.d + 20, dropD - 80)
			local at, dir = FirstDrive.at(d)
			task.spawn(function()
				UI.fade(true, 0.2)
				Driving.teleport(CFrame.lookAt(at, at + dir))
				UI.fade(false, 0.3)
			end)
		end
	else
		r.off = 0
	end
end

-- delivered: when the pay has been read, something to do: the next parcel, straight on down this road, and the Delivery job
-- stays on after it. No parcel possible (a job picked, too far on): one line with the next goal instead.
local told = false
local function nextGoal()
	if told then
		return
	end
	told = true
	task.spawn(function()
		task.wait(1)
		local t0 = os.clock()
		local function menu(): boolean
			return UI.isGarageOpen() or Pack.isUp()
		end
		-- (never under an open menu: a delivery nobody saw would keep fast travel and test drives shut)
		while step() == 4 and os.clock() - t0 < 60 and (menu() or (UI.messageShowing() and os.clock() - t0 < 12)) do
			task.wait(0.1)
		end
		local _, _, goal = GoalsClient.getState()
		local me = Players.LocalPlayer
		if step() == 4 and Driving.isDriving() and not menu() and me:GetAttribute("JobTag") == nil and Activities.startNext() then
			local jobCall = ReplicatedStorage.Remotes:FindFirstChild("JobCall")
			if jobCall and me:GetAttribute("JobTag") == nil then
				pcall(function()
					(jobCall :: RemoteFunction):InvokeServer("take", "delivery")
				end)
			end
		elseif step() == 4 and Driving.isDriving() and type(goal) == "table" and type(goal.text) == "string" then
			local touch = UI.isTouch
			local mid, w = Pack.mid(if touch then 400 else 900)
			local line = Pack.scaled({ Name = "NextGoal", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, mid, 0, if touch then 62 else 120), Size = UDim2.fromOffset(w, if touch then 36 else 56), Parent = UI.screen() })
			local words = Pack.text(string.format("Next goal: %s · +%s", goal.text, UI.formatCash(tonumber(goal.cash) or 0)), if touch then 24 else 36, if touch then 6 else 8, { TextWrapped = false, TextColor3 = Pack.GOLD, Parent = line })
			Pack.fitLine(words, function()
				return Pack.textSize(if touch then 24 else 36)
			end, 10)
			Pack.hop(words, 1.25)
			Audio.ui("Confirm")
			t0 = os.clock()
			while step() == 4 and os.clock() - t0 < GOAL_SECONDS and not UI.messageShowing() do
				task.wait(0.1)
			end
			line:Destroy()
		end
		report(DONE)
	end)
end

local away = 0 -- seconds a new player has driven somewhere else
local function tick(dt: number)
	local n = step()
	if run and (n >= 4 or not Driving.isDriving()) then
		finish(n == 4)
	end
	if n >= DONE then
		return
	elseif n == 4 then
		nextGoal()
		return
	end
	if not Driving.isDriving() or not dropAt then
		return
	end
	if n == 1 then
		report(2)
	end
	if run then
		drive(dt)
		return
	end
	local root = Driving.getRoot()
	if root then
		begin(root)
		if not run then
			away += dt
			if away > 20 then
				report(DONE) -- (they found their own way: no guide needed)
			end
		end
	end
end

function Guide.init()
	local remotes = ReplicatedStorage:WaitForChild("Remotes", 20)
	call = remotes and remotes:WaitForChild("GuideCall", 20) :: RemoteFunction?
	if not call then
		warn("[CityLegends] Guide: no GuideCall remote")
		return
	end
	if Config.activeMap() == "Yangon" then
		local _, at = FirstDrive.drop(ActivityData.dropPoints)
		dropAt = at
		dropD = if at then (FirstDrive.project(at)) else 0
	end
	UserInputService.InputBegan:Connect(function(input)
		if skip and input.KeyCode == Enum.KeyCode.ButtonB then
			skipIt()
		end
	end)
	local broken = false
	RunService.RenderStepped:Connect(function(dt)
		if broken or (step() >= DONE and not run) then
			return
		end
		local ok, err = pcall(tick, dt)
		if not ok then
			-- (never leave a new player in slow motion with half a screen)
			broken = true
			warn("[CityLegends] Guide:", err)
			pcall(finish)
			Driving.guide, Driving.cutMph, Driving.onPaid = nil, nil, nil
			Driving.timeK, Traffic.timeK, Traffic.keepOff = 1, 1, nil
			UI.setFirstDrive(false)
			report(DONE)
		end
	end)
end

return Guide
