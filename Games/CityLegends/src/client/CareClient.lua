--[[
	CareClient (owner, 2026-11-07): the driver's side of mileage, wear and fuel. The server keeps the books
	(server/Care.lua); the car carries the numbers as attributes. Here:
	  * the gauges: fuel on the HUD and on the cluster, the check engine light, the odometer on the cluster
	  * what the car's health does: Driving.setCare when it changes
	  * what only this game can see goes to the server every two seconds (Driving.takeReport)
	  * the action pill: SERVICE in the bay, FUEL at a pump, ROADSIDE HELP when the tank is dry
	  * the screens for those three: windows of PackKit, one card per part of the car, one green button
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CarCare = require(Shared:WaitForChild("CarCare"))
local Strings = require(Shared:WaitForChild("Strings"))

local Ask = require(script.Parent:WaitForChild("Ask"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local DashGauges = require(script.Parent:WaitForChild("DashGauges"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local MarketKit = require(script.Parent:WaitForChild("MarketKit"))
local Minimap = require(script.Parent:WaitForChild("Minimap"))
local OnFoot = require(script.Parent:WaitForChild("OnFoot"))
local UI = require(script.Parent:WaitForChild("UI"))
local Windows = require(script.Parent:WaitForChild("Windows"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local PumpHand = require(script.Parent:WaitForChild("PumpHand")) :: any

local Theme = Config.Theme
local new = Pack.new
local GREY = Color3.fromRGB(196, 201, 207)
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local money = CarCare.money
local F = Config.Fuel
local S = Config.Service
local player = Players.LocalPlayer

local CareClient = {}

local call: RemoteFunction? = nil
local sg: ScreenGui? = nil
local letGo: Windows.LetGo? = nil

local function ask(what: string, arg: any?): any
	return Ask.table(call, what, arg)
end

function CareClient.sell(id: string, cb: (any) -> ())
	task.spawn(function()
		cb(ask("sell", id))
	end)
end

function CareClient.info(id: string, cb: (any) -> ())
	task.spawn(function()
		cb(ask("state", id))
	end)
end

local function nearestStation(at: Vector3): any
	local best, bestD = nil, math.huge
	for _, st in F.Stations do
		local d = (st.pumps[1] - at).Magnitude
		if d < bestD then
			best, bestD = st, d
		end
	end
	return best
end

---------------------------------------------------------------------
-- The screens
---------------------------------------------------------------------
-- only: this window and no other (31 Dec: a late answer closed whatever was open by then)
local function close(only: ScreenGui?)
	if only and only ~= sg then
		return
	end
	if sg then
		sg:Destroy()
		sg = nil
	end
	if letGo then
		letGo()
		letGo = nil
	end
	Driving.inputEnabled = true
end

-- the sizes are the phone's px; a PC draws them 1.85 times as big
local function q(n: number): number
	return if Pack.phone then n else math.floor(n * 1.85 + 0.5)
end

-- one line of the kit's letters in the box x, y, w, h, smaller instead of cut
local function line(parent: Instance, words: string, size: number, x: number, y: number, w: number, h: number, props: { [string]: any }?): any
	local t = Pack.text(words, size, 0, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 3, Parent = parent })
	for k, v in props or {} do
		t[k] = v
	end
	Pack.fitLine(t, function()
		return Pack.textSize(size)
	end, if Pack.phone then 9.5 else 14)
	return t
end

-- a window of the kit with your money at the right of its bar; w, h (phone px): a smaller one than the shop's
local function window(titleText: string, icon: string, cash: number, w: number?, h: number?): any
	close()
	local gui = Instance.new("ScreenGui")
	gui.Name = "CareScreen"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 40
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	sg = gui
	letGo = Windows.hold("care")
	Driving.inputEnabled = false
	local win: any = Pack.open(gui, titleText, function()
		Audio.click()
		close()
	end, if w and h then { w = q(w), h = q(h) } else nil, { Accent = "grey", Icon = icon })
	win.gui = gui
	local barH = win.bar.Size.Y.Offset
	local right = math.floor(barH * 1.24)
	win.cash = line(win.frame, money(cash), q(18), 0, 0, math.clamp(win.frame.Size.X.Offset - win.free - right, q(122), q(180)), barH - q(2), { Name = "Cash", FontFace = Pack.FONT, TextColor3 = Pack.MONEY, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -right, 0, 0) })
	local keys: RBXScriptConnection
	keys = game:GetService("UserInputService").InputBegan:Connect(function(input)
		if sg ~= gui then
			keys:Disconnect()
		elseif input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.ButtonB then
			keys:Disconnect()
			close()
		end
	end)
	return win
end

-- a button of two lines from one of the texts that end in a price ("OIL SERVICE   %s"). kind: "gold" (the green one), "dark", "off"
local function payButton(parent: Instance, x: number, y: number, w: number, h: number, size: number, kind: string, key: string, price: string, press: (any) -> ()): any
	local words = Strings.get(key, price)
	local big, small = string.match(words, "^(.-)   +(.+)$")
	return MarketKit.button(parent, x, y, w, h, { fb = size }, kind, big or words, small or "", press)
end

-- white, orange under 60 %, red under 30 %
local function health(share: number): string
	return if share < 0.3 then "red" elseif share < 0.6 then "orange" else "grey"
end
local function bar(parent: Instance, x: number, y: number, w: number, h: number, share: number): any
	local _, fill = Pack.bar({ Accent = health(share), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 3, Parent = parent })
	fill.ZIndex = 3
	Pack.fill(fill, share)
	return fill
end

local openService: () -> ()

-- the bay: a card for every part (its picture, how good it is, its price), the whole service under them
local function showService(win: any, st: any)
	local page = win.page
	page:ClearAllChildren()
	win.cash.Text = money(st.cash)
	local W, H = win.w, win.h
	local gap = q(8)
	local fullH, footH, topH = q(46), q(18), q(20)
	line(page, st.name .. "  ·  " .. CarCare.milesText(st.miles), q(13), 0, 0, W * 0.56, topH - q(3), { TextXAlignment = LEFT })
	local last = st.book[1]
	line(page, if last then Strings.get("care.book", last.k, CarCare.milesText(last.m)) else Strings.get("care.bookEmpty"), q(11.5), W * 0.58, 0, W * 0.42, topH - q(3), { TextColor3 = GREY, TextXAlignment = RIGHT })
	local busy = false
	local function buy(out: any, id: string, name: string, price: number, free: boolean)
		if busy then
			return
		end
		if not free and price > st.cash then
			UI.toast("Not enough cash", Theme.Warning)
			return
		end
		busy = true
		out.set(nil, Strings.get("care.onLift"), "")
		local res = ask("service", id)
		busy = false
		if res and res.ok then
			Audio.click()
			UI.toast(name .. " done" .. (if res.paid and res.paid > 0 then ": " .. money(res.paid) else ""))
			if win.frame.Parent and sg then
				showService(win, res)
			end
		else
			UI.toast((res and res.message) or "Try again", Theme.Warning)
			if win.frame.Parent and sg then
				openService()
			end
		end
	end
	local cards = if Config.CarDamage then 4 else 3 -- (28 Dec: cars take no damage any more, so there is no body to repair)
	local cardW = math.floor((W - (cards - 1) * gap) / cards)
	local cardH = H - topH - fullH - footH - gap - q(4)
	local pad = q(8)
	local btnH = q(50)
	local free = cardH - btnH - pad -- (over the button: the picture, the name, the state, its bar)
	local pic = math.floor(math.min(cardW * 0.62, free - q(66)))
	for i, part in
		{
			{ "oil", "oil", "Oil", "OIL SERVICE", st.oil, if st.due >= 0 then Strings.get("care.dueIn", string.sub(money(st.due), 2)) else Strings.get("care.overdue", string.sub(money(-st.due), 2)) },
			{ "engine", "block", "Engine", "ENGINE REPAIR", st.e / 100 },
			{ "brakes", "brake", "Brakes", "BRAKES", st.b / 100 },
			{ "body", "bonnet", "Body", "BODY REPAIR", st.h / 100, if st.marks == 1 then Strings.get("care.mark1") elseif st.marks > 0 then Strings.get("care.marks", st.marks) else nil },
		} :: { any }
	do
		if i > cards then
			break
		end
		local id, art, name, job = part[1], part[2], part[3], part[4]
		local share = math.clamp(part[5], 0, 1)
		local card = Pack.card(Pack.LOOK.grey, { Name = id, Position = UDim2.fromOffset((i - 1) * (cardW + gap), topH), Size = UDim2.fromOffset(cardW, cardH), Parent = page })
		local y = math.floor((free - pic - q(52)) / 2)
		MarketKit.partPicture(card, art, (cardW - pic) / 2, y, pic, pic, Pack.WHITE)
		line(card, name, q(15), pad, y + pic + q(2), cardW - 2 * pad, q(19), { FontFace = Pack.FONT })
		line(card, part[6] or (math.floor(share * 100 + 0.5) .. "%"), q(12), pad, y + pic + q(21), cardW - 2 * pad, q(16), { TextColor3 = GREY })
		bar(card, q(12), y + pic + q(41), cardW - q(24), q(8), share)
		local price = st.prices[id]
		if price <= 0 then
			-- (nothing to do: no button)
			local ok = new("Frame", { Name = "Fine", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, free), Size = UDim2.fromOffset(cardW, btnH), ZIndex = 3, Parent = card })
			Pack.icon("check", q(20), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = Pack.MONEY, ZIndex = 3, Parent = ok })
		else
			local gift = id == "oil" and st.freeService
			payButton(card, pad, free, cardW - 2 * pad, btnH, q(13.5), if gift or price <= st.cash then "dark" else "off", "care." .. id .. "P", if gift then Strings.get("common.free") else money(price), function(out)
				buy(out, id, job, price, gift)
			end)
		end
	end
	-- all of it at once: the one green button. (The first oil service is free, in here too: the server takes it off)
	local full = if st.prices.full > 0 and st.freeService then math.max(st.prices.full - st.prices.oil, 0) else st.prices.full
	local todo = st.prices.full > 0
	local mine = Driving.getModel()
	local mineId = if mine and not (mine:GetAttribute("Stolen") or mine:GetAttribute("TestEnds") or mine:GetAttribute("JobCar")) then mine:GetAttribute("CarId") else nil
	local fullW = W
	if UI.onUpgrade and type(mineId) == "string" then
		local sideW = math.floor(W * 0.32)
		fullW = W - sideW - gap
		MarketKit.button(page, fullW + gap, H - footH - q(4) - fullH, sideW, fullH, { fb = q(15) }, "dark", "PAINT & PARTS", "", function()
			if not busy then
				close(win.gui);
				(UI.onUpgrade :: any)(mineId, "PAINT")
			end
		end)
	end
	local all = payButton(page, 0, H - footH - q(4) - fullH, fullW, fullH, q(17), if todo and full <= st.cash then "gold" else "off", "care.fullP", if not todo then "OK" elseif full <= 0 then Strings.get("common.free") else money(full), function(out)
		if todo then
			buy(out, "full", "FULL SERVICE", full, false)
		end
	end)
	if todo and full <= st.cash then
		Pack.shine(all.b)
	end
	line(page, st.breakdown, q(11.5), 0, H - footH, W, footH, { TextColor3 = GREY })
end

openService = function()
	local st = ask("state")
	if st and st.ok then
		local car = Driving.getRoot()
		local at = if car then S.near(car.Position) else S.Places[1]
		showService(window(string.upper(at.name), "hammer", st.cash), st)
	else
		UI.toast((st and st.message) or "Try again", Theme.Warning)
	end
end

local function drawFuel(st: any)
	PumpHand.ready()
	local unit = if st.electric then "kWh" else "L"
	local win = window(Strings.get(if st.electric then "care.stationEv" else "care.station"), if st.electric then "bolt" else "fuel", st.cash, 480, if st.freeFill then 230 else 282)
	local page, W = win.page, win.w
	local full = st.fill <= 0
	line(page, st.name, q(15), 0, 0, W * 0.62, q(20), { FontFace = Pack.FONT, TextXAlignment = LEFT })
	local have = line(page, "", q(15), W * 0.64, 0, W * 0.36, q(20), { TextXAlignment = RIGHT })
	local function say(share: number)
		have.Text = string.format("%d / %d %s", math.floor(share * st.tank + 0.5), st.tank, unit)
	end
	say(st.f)
	local level = bar(page, q(1), q(26), W - q(2), q(16), math.clamp(st.f, 0, 1))
	local busy = false
	local fill: any = nil
	local function pay(dollars: number?)
		if busy or full then
			return
		end
		busy = true
		local seconds = if st.electric then F.ChargeSeconds else F.FillSeconds
		fill.set("off", Strings.get(if st.electric then "care.charging" else "care.filling"), "")
		-- (the tank fills while you wait: all of it, or what the money buys)
		local to = st.f + (1 - st.f) * (if dollars then math.min(dollars / st.fill, 1) else 1)
		Pack.fill(level, to, seconds)
		-- (1 Jan 2027) you get out and do it: client/PumpHand. The sound when the nozzle is in
		local function hums()
			if not st.electric then
				Audio.play("FuelFill", 1) -- the nozzle goes in, the pump hums
			end
		end
		local car = Driving.getModel()
		if not (car and PumpHand.start(player, car, PumpHand.pumpFor(car), seconds, st.electric == true, hums)) then
			hums()
		end
		task.spawn(ask, "filling") -- (so that the others see it)
		task.wait(seconds)
		local res = ask("fill", dollars)
		busy = false
		if res and res.ok then
			if st.electric then
				Audio.click()
			else
				Audio.play("FuelDone", 1)
			end
			UI.toast((if st.electric then "Charged" else "Filled up") .. (if res.paid > 0 then ": " .. money(res.paid) else ": free"))
			close(win.gui)
		else
			UI.toast((res and res.message) or "Try again", Theme.Warning)
			close(win.gui)
		end
	end
	local gap = q(8)
	local y, h = q(52), q(54)
	if full then
		fill = MarketKit.button(page, 0, y, W, h, { fb = q(18) }, "off", Strings.get("care.fullTank"), "", function() end)
	else
		fill = payButton(page, 0, y, W, h, q(18), if st.freeFill or st.fill <= st.cash then "gold" else "off", if st.electric then "care.charge" else "care.fillUp", if st.freeFill then Strings.get("common.free") else money(st.fill), function()
			pay(nil)
		end)
		if st.freeFill or st.fill <= st.cash then
			Pack.shine(fill.b)
		end
	end
	y += h + gap
	h = q(46)
	local half = math.floor((W - gap) / 2)
	for i, dollars in if st.freeFill then {} else { 20, 50 } do -- (a free tank: nothing to pay in parts)
		MarketKit.button(page, (i - 1) * (half + gap), y, half, h, { fb = q(15) }, if full or dollars > st.cash then "off" else "dark", Strings.get("care.add" .. dollars), "", function()
			pay(dollars)
		end)
	end
	y += if st.freeFill then 0 else h + gap
	payButton(page, 0, y, W, h, q(15), if S.Wash <= st.cash then "dark" else "off", "care.wash", money(S.Wash), function(out)
		if busy then
			return
		end
		busy = true
		out.set("off", Strings.get("care.washing"), "")
		task.wait(2.5)
		local res = ask("wash")
		busy = false
		UI.toast(if res and res.ok then "Clean" else (res and res.message) or "Try again", if res and res.ok then nil else Theme.Warning)
		close(win.gui)
	end)
end

local function drawRoadside(st: any)
	local win = window(Strings.get("care.roadside"), if st.electric then "bolt" else "fuel", st.cash, 480, 214)
	local page, W = win.page, win.w
	line(page, Strings.get(if st.electric then "care.batteryEmpty" else "care.outOfFuel"), q(15), 0, 0, W, q(22), { FontFace = Pack.FONT })
	local h = q(56)
	payButton(page, 0, q(30), W, h, q(18), if F.CanPrice <= st.cash then "gold" else "off", if st.electric then "care.quickCharge" else "care.fuelCan", money(F.CanPrice), function()
		local res = ask("roadside", "can")
		close(win.gui)
		UI.toast(if res and res.ok then "Enough to reach a station" else (res and res.message) or "Try again")
	end)
	payButton(page, 0, q(30) + h + q(8), W, h, q(15), if F.TowPrice <= st.cash then "dark" else "off", "care.towP", money(F.TowPrice), function()
		local res = ask("roadside", "tow")
		close(win.gui)
		UI.toast(if res and res.ok then "Towed to the station" else (res and res.message) or "Try again")
	end)
end

---------------------------------------------------------------------
-- What the car's health does, and the gauges
---------------------------------------------------------------------
local lastKey = ""
local emptyNow = false

local function refresh()
	local car = Driving.getModel()
	if not car then
		UI.setFuel(nil)
		UI.setCheckEngine(0)
		lastKey = ""
		DashGauges.fuelShare = 0.8
		DashGauges.odoMiles = nil
		DashGauges.checkEngine = 0
		emptyNow = false
		return
	end
	local fuel = car:GetAttribute("Fuel") :: number?
	if fuel == nil then
		return
	end
	local electric = car:GetAttribute("Electric") == true
	UI.setFuel(fuel, electric)
	local check = (car:GetAttribute("CheckEngine") :: number?) or 0
	UI.setCheckEngine(check)
	DashGauges.fuelShare = fuel
	DashGauges.odoMiles = car:GetAttribute("Odo") :: number?
	DashGauges.checkEngine = check
	emptyNow = fuel <= 0.0005
	local e, t, b, h = (car:GetAttribute("Eng") :: number?) or 100, (car:GetAttribute("Tyre") :: number?) or 100, (car:GetAttribute("Brk") :: number?) or 100, (car:GetAttribute("Body") :: number?) or 100
	local key = string.format("%d|%d|%d|%d|%s", e, t // 5, b // 5, h // 5, tostring(emptyNow))
	if key ~= lastKey then
		lastKey = key
		local fx = CarCare.effects({ e = e, t = t, b = b, h = h } :: any) :: any
		fx.empty = emptyNow
		fx.tread = t / 100 -- (the tyres' sound)
		Driving.setCare(fx)
	end
end

local function pill()
	local prev = OnFoot.driveAction
	OnFoot.driveAction = function(): (string?, (() -> ())?)
		local car = Driving.getModel()
		if car and not sg then
			if emptyNow then
				return "ROADSIDE HELP", function()
					local st = ask("state")
					if st and st.ok then
						drawRoadside(st)
					end
				end
			end
			local p = car:GetPivot().Position
			local _, bayD = S.near(p)
			if bayD <= S.BayRadius then
				return "SERVICE", function()
					task.spawn(openService)
				end
			end
			local electric = car:GetAttribute("Electric") == true
			for _, st in F.Stations do
				for _, pump in if electric then st.chargers else st.pumps do
					if (p - pump).Magnitude <= F.PumpRange then
						return if electric then "CHARGE" else "FUEL", function()
							task.spawn(function()
								local s2 = ask("state")
								if s2 and s2.ok then
									drawFuel(s2)
								else
									UI.toast((s2 and s2.message) or "Your own cars only", Theme.Warning)
								end
							end)
						end
					end
				end
			end
		end
		if prev then
			return prev()
		end
		return nil, nil
	end
end

function CareClient.init()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	call = remotes:WaitForChild("CareCall", 30) :: RemoteFunction?
	local report = remotes:WaitForChild("CareReport", 30) :: RemoteEvent?
	local push = remotes:WaitForChild("CarePush", 30) :: RemoteEvent?
	pill()
	-- no cruise control in a race, a time trial or on a job
	local Activities = require(script.Parent:WaitForChild("Activities")) :: any
	Driving.noCruise = function(): boolean
		return Activities.getTarget ~= nil and Activities.getTarget() ~= nil
	end
	UI.onCruise = Driving.toggleCruise
	UI.onCruiseStep = Driving.cruiseStep
	-- the puff of smoke of a misfire
	Driving.onMisfire = function()
		local root = Driving.getRoot()
		if not root then
			return
		end
		local a = Instance.new("Attachment")
		a.Position = Vector3.new(0, -1, (((root.Parent :: Model):GetAttribute("Length") :: number?) or 15) / 2)
		a.Parent = root
		local e = Instance.new("ParticleEmitter")
		e.Rate = 0
		e.Lifetime = NumberRange.new(0.5, 0.9)
		e.Speed = NumberRange.new(2, 5)
		e.Color = ColorSequence.new(Color3.fromRGB(60, 60, 62))
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1.6) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) })
		e.Parent = a
		e:Emit(5)
		task.delay(1.2, function()
			a:Destroy()
		end)
	end
	if push then
		push.OnClientEvent:Connect(function(msg: any)
			if type(msg) ~= "table" then
				return
			end
			if msg.kind == "lowfuel" then
				local root = Driving.getRoot()
				local st = root and nearestStation(root.Position)
				if root and st then
					UI.toast("Low fuel: nearest station " .. UI.distText((root.Position - st.pumps[1]).Magnitude), Theme.Warning)
					Minimap.setWaypoint(st.pumps[1])
				else
					UI.toast("Low fuel", Theme.Warning)
				end
			elseif msg.kind == "service" then
				UI.toast(tostring(msg.text), Theme.Warning)
				-- (the workshop nearest to your car)
				local car = Driving.getRoot()
				Minimap.setWaypoint(if car then S.near(car.Position).bay else S.Bay)
			elseif msg.kind == "tow" then
				if typeof(msg.cf) == "CFrame" then
					Driving.teleport(msg.cf)
				end
			elseif msg.text then
				UI.toast(tostring(msg.text))
			end
		end)
	end
	task.spawn(function()
		local t = 0
		while true do
			task.wait(0.25)
			pcall(refresh)
			t += 0.25
			if t >= 2 and report then
				t = 0
				local r = Driving.takeReport()
				if r then
					(report :: RemoteEvent):FireServer(r)
				end
			end
		end
	end)
end

return CareClient
