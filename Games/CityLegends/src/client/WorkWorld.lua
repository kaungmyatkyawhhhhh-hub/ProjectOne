--!strict
--[[
	WorkWorld (client, 1 Jan 2027): what a hands-on job shows in the world, on this player's machine only: the mark over the place
	to go to, the thing in his hands, the guests (WorkPeople), what lies on the counter, spills and bins in the mall, sparks at the
	box. The fire: WorkFlames; the dark street and the open box: WorkStreet; the hotel: WorkHotel; taps on things: WorkHands.
	show(job, view) with every new view from server/Work.lua; step(dt) every frame while a job runs; clear() when it ends.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local Rules = require(Shared:WaitForChild("WorkRules"))
local Showrooms = require(Shared:WaitForChild("Showrooms"))
local Pack = require(script.Parent:WaitForChild("PackKit")) :: any
local Minimap = require(script.Parent:WaitForChild("Minimap")) :: any
local MapSigns = require(script.Parent:WaitForChild("MapSigns")) :: any
local People = require(script.Parent:WaitForChild("WorkPeople")) :: any
local Act = (require(Shared:WaitForChild("PoseData")) :: any).Act
local Flames = require(script.Parent:WaitForChild("WorkFlames")) :: any
local Pad = require(script.Parent:WaitForChild("WorkPad")) :: any
local Pads = require(script.Parent:WaitForChild("WorkPads")) :: any
local Pads2 = require(script.Parent:WaitForChild("WorkPads2")) :: any
local Hands = require(script.Parent:WaitForChild("WorkHands")) :: any
local Street = require(script.Parent:WaitForChild("WorkStreet")) :: any
local Poses = require(script.Parent:WaitForChild("Poses")) :: any -- (1 Jan 2027) what the body does
local Hotel = require(script.Parent:WaitForChild("WorkHotel")) :: any
local Strings = require(Shared:WaitForChild("Strings")) :: any
local Driving = require(script.Parent:WaitForChild("Driving")) :: any

local World = {}
World.ask = function(_what: string, _arg: any, _answer: any) end -- (client/WorkClient sets both)
World.redraw = function() end
local player = Players.LocalPlayer
local folder: Folder? = nil
local function home(): Folder
	local f = folder
	if not f or not f.Parent then
		f = Instance.new("Folder")
		f.Name = "WorkThings"
		f.Parent = workspace
		folder = f
	end
	return f :: Folder
end
local function root(): BasePart?
	local c = player.Character
	return if c then c:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

-- a thing of the kit in the world (nil without the kit: the work still goes, its words and marks are there)
local function thing(name: string, at: CFrame): BasePart?
	local src = Pad.kitPart(name)
	if not src then
		return nil
	end
	local p = src:Clone()
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.CFrame = at * CFrame.new(0, p.Size.Y / 2, 0)
	p.Parent = home()
	return p
end

---------------------------------------------------------------------
-- the mark: an arrow over the place, and the round map's blip
---------------------------------------------------------------------
local mark: { part: BasePart, icon: any, pos: Vector3 }? = nil
local blip = false
local lookAt = 0
-- (2 Jan 2027: the thing itself lights up, seen through walls; an arrow only where there is no thing, as a far place)
local lit: Highlight? = nil
local function light(pos: Vector3?): boolean
	local best, bestD = nil, 3.5
	for _, p in if pos then home():GetChildren() else {} do
		if p:IsA("BasePart") and p.Transparency < 1 and p.Name ~= "WorkMark" then
			local d = Rules.flat(p.Position, pos :: Vector3)
			if d < bestD then
				best, bestD = p, d
			end
		end
	end
	if best and not lit then
		local g = Instance.new("Highlight")
		g.FillColor, g.OutlineColor, g.OutlineTransparency = Pad.GREEN, Color3.new(1, 1, 1), 0.1
		g.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		g.Parent = workspace
		lit = g
	end
	if lit then
		lit.Adornee, lit.Enabled = best, best ~= nil
	end
	return best ~= nil
end
local function point(pos: Vector3?, far: boolean?)
	if pos and far then
		Minimap.setWaypoint(pos, true)
		blip = true
	elseif blip then
		Minimap.setWaypoint(nil)
		blip = false
	end
	if mark and (not pos or mark.pos ~= pos or lit and lit.Enabled and not (lit.Adornee and lit.Adornee.Parent)) then
		mark.part:Destroy()
		mark = nil
	end
	if not pos then
		light(nil)
	end
	if pos and not mark then
		local thingLit = light(if far then nil else pos)
		local p = Instance.new("Part")
		p.Name, p.Transparency, p.Size = "WorkMark", 1, Vector3.new(0.2, 0.2, 0.2)
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.CFrame = CFrame.new(pos + Vector3.new(0, 6.5, 0))
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(Pad.q(70, 46), Pad.q(70, 46))
		bb.AlwaysOnTop, bb.LightInfluence, bb.MaxDistance = true, 0, 900
		bb.Parent = p
		local icon = Pack.icon("down", Pad.q(56, 36), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = Pad.AMBER, Parent = bb })
		bb.Enabled = not thingLit
		p.Parent = home()
		mark = { part = p, icon = icon, pos = pos }
	end
end

---------------------------------------------------------------------
-- in his hands
---------------------------------------------------------------------
local held: BasePart? = nil
local heldName = ""
function World.hold(name: string?)
	local c = player.Character
	local chest = c and (c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso")) :: BasePart?
	if name == heldName and (name == nil or (held and held.Parent)) then
		return
	end
	if held then
		held:Destroy()
	end
	held, heldName = nil, name or ""
	Poses.hold(player, nil)
	local src = if name then Pad.kitPart(name) else nil
	if not src or not chest then
		return
	end
	local p = src:Clone()
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
	local w = Instance.new("Weld")
	w.Part0, w.Part1 = chest, p
	w.C0 = if name == "Mop" then CFrame.new(0.7, -0.9, -1.5) * CFrame.Angles(math.rad(-24), 0, math.rad(8)) elseif name == "Trolley" then CFrame.new(0, -0.55, -2.9) elseif name == "Nozzle" or name == "Powder" then CFrame.new(0.9, -0.2, -1.5) else CFrame.new(0, -0.1, -1.55)
	w.Parent = p
	p.Parent = c
	held = p
	Poses.hold(player, name, w)
end

---------------------------------------------------------------------
-- each job
---------------------------------------------------------------------
local guest: any, guestId = nil, 0
local job, view = "", nil :: any
local messes: { [number]: { part: BasePart?, pos: Vector3, kind: string } } = {}
local bins: { BasePart } = {}
local hum: Sound? = nil
local sparkAt = 0
local spark: ParticleEmitter? = nil
local mopAt = 0

local function dropMess()
	for _, m in pairs(messes) do
		if m.part then
			m.part:Destroy()
		end
	end
	table.clear(messes)
	for _, b in bins do
		b:Destroy()
	end
	table.clear(bins)
end

local SHOW: { [string]: (any) -> () } = {}

-- the counter: the six things stand there, his hands take them (client/WorkHands); what is next glows
local bench: { [string]: BasePart } = {}
local rests: { [BasePart]: CFrame } = {} -- where each thing stands
local served, nextAt, nextKey, tableNow = 0, 0, "", 1
local SLOT = { { "tea", "coffee", "milk" }, { "ice", "lime", "cake" } } -- (fits between the machine and the till)
local function benchClear()
	for _, p in bench do
		p:Destroy()
	end
	table.clear(bench)
	table.clear(rests)
end
-- the bar is a ring: first to its opening, then to the work place; nil = he is there
local function wayIn(at: Vector3): Vector3?
	local D = Data.cafe
	if Rules.flat(at, D.Work) < D.Close then
		return nil
	end
	return if Rules.flat(at, D.Gate) < 6 or Rules.flat(at, D.Mid) < 6.2 then D.Work else D.Gate
end
local function counter(v)
	local D = Data.cafe
	local to = Vector3.new(D.Face.X - D.Work.X, 0, D.Face.Z - D.Work.Z)
	to = if to.Magnitude > 0.1 then to.Unit else Vector3.zAxis
	local at = CFrame.lookAt(D.Bench, D.Bench + to)
	if not next(bench) then
		for row, list in SLOT do
			for i, part in list do
				local p = thing(Pads.PIECE[part], at * CFrame.new(i - 2.6, 0.02, if row == 1 then -0.45 else 0.4))
				if p then
					bench[part], rests[p] = p, p.CFrame
				end
			end
		end
		local glass = thing("Glass", at * CFrame.new(1.4, 0.02, 0.1))
		if glass then
			bench.glass = glass
		end
	end
	local things = {}
	local drink = D.Menu[v.drink]
	local now = 0
	local key = tostring(v.guest) .. tostring(v.drink) .. tostring(v.done)
	if key ~= nextKey then -- (the first guests show the way; later only when he waits)
		nextKey, nextAt = key, os.clock() + (if served < 2 then 0 else 3)
	end
	if v.phase == "make" and drink and not v.noIce then
		for _, part in D.Parts do
			local p = bench[part]
			if p then
				table.insert(things, { part = p, press = function()
					Pads.put(part, World.ask, function(res)
						if res.ok and rests[p] then -- (it hops to the glass and back)
							local home_ = rests[p]
							local g = bench.glass
							p.CFrame = CFrame.new((if g then g.Position else p.Position) + Vector3.new(0, 0.9, 0)) * home_.Rotation * CFrame.Angles(0, 0, -0.7)
							task.delay(0.22, function()
								if p.Parent then
									p.CFrame = home_
								end
							end)
						end
					end)
				end })
				if os.clock() >= nextAt and drink.parts[v.done + 1] == part then
					now = #things
				end
			end
		end
	end
	Hands.set({ id = "bench", at = D.Work, reach = D.Close, eye = at * CFrame.new(0, 2.7, 3.1) * CFrame.Angles(math.rad(-33), 0, 0), fov = 58, things = things, next = now })
end
function SHOW.cafe(v)
	local D = Data.cafe
	if v.phase == "go" or v.phase == "slip" then
		point(if v.phase == "go" then v.pos else nil, true)
		World.hold(nil)
		Hands.set(nil)
		benchClear()
		if guest then
			guest.leave(D.Door)
			guest, guestId = nil, 0
		end
		return
	end
	if v.guest and v.guest ~= guestId then -- (somebody new comes in through the door)
		guestId = v.guest
		if guest then
			guest.leave(D.Door)
		end
		guest = People.new(v.guest, CFrame.lookAt(D.Out, Vector3.new(D.Door.X, D.Out.Y, D.Door.Z)))
		Pad.hit("WorkGuest", 0.6)
		if guest then
			guest.go(D.Door, { D.Guest })
			guest.look(D.Work)
			guest.say(Strings.get("work.drink." .. D.Menu[v.drink].id))
		end
	elseif v.changed and v.phase == "make" and v.done == 0 and guest and guest.sorry ~= v.drink then
		guest.sorry = v.drink
		guest.say(Strings.get("work.cafe.mind") .. " " .. Strings.get("work.drink." .. D.Menu[v.drink].id))
		Pad.hit("WorkEmpty", 0.6)
	end
	if v.phase == "make" or v.phase == "pour" then
		counter(v)
	else
		Hands.set(nil)
	end
	local here = root()
	if v.table then
		tableNow = v.table
	end
	if v.phase == "carry" then
		point(D.Tables[v.table])
		World.hold("Glass")
	elseif v.phase == "pour" then
		point(nil)
		World.hold(nil)
		if guest and not guest.seat then -- (he sits down while you pour)
			guest.sit(D.Seats[v.table], D.SeatHigh[v.table])
			guest.look(D.Tables[v.table])
		end
	else
		World.hold(if v.sack then "IceBag" else nil)
		point(if v.noIce then D.Ice elseif v.phase == "make" and here then wayIn(here.Position) else nil)
		if v.phase == "rest" and v.table == nil then
			served += 1
			Pad.hit("WorkServe", 0.8)
			if guest then
				guest.glad()
			end
			-- (the glass stands on his table until the next guest)
			local t = D.Tables[tableNow]
			local hit = t and workspace:Raycast(t + Vector3.new(0, 4.4, 0), Vector3.new(0, -4.2, 0))
			local g = if hit then thing("Glass", CFrame.new(hit.Position + Vector3.new(0, 0.02, 0))) else nil
			if g then
				task.delay(7, g.Destroy, g)
				-- (first he is glad, then he drinks it)
				local who = guest
				task.delay(1.8, function()
					if who and not who.gone and g.Parent then
						g.Transparency = 1
						who.act("drink", "Glass")
						task.wait(Act.drink.time)
						g.Transparency = 0
					end
				end)
			end
		end
	end
end

local street: Vector3? = nil -- the foot of the lamp post that stays dark
function SHOW.epc(v)
	local live = v.phase == "drive" or v.phase == "fix" or v.phase == "on"
	World.hold(if v.phase == "fix" then "Meter" else nil)
	street = Street.show(v, function(what, arg)
		Pads.box(what, arg, World.ask)
	end)
	v.foot, v.close = street, false
	if v.phase == "kick" and not street then -- (no lamps in this street)
		World.ask("kick", false)
	end
	point(if v.phase == "drive" then v.pos else street, v.phase == "drive")
	if live and not hum then
		local p = Instance.new("Part")
		p.Name, p.Transparency, p.Size = "WorkHum", 1, Vector3.new(0.2, 0.2, 0.2)
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.CFrame = CFrame.new(v.pos + Vector3.new(0, 3.4, 0))
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Color = ColorSequence.new(Color3.fromRGB(190, 224, 255))
		e.LightEmission, e.Rate = 1, 0
		e.Lifetime, e.Speed = NumberRange.new(0.25, 0.6), NumberRange.new(6, 14)
		e.SpreadAngle, e.Acceleration = Vector2.new(60, 60), Vector3.new(0, -40, 0)
		e.Size = NumberSequence.new(0.28, 0)
		e.Parent = p
		p.Parent = home()
		spark = e
		hum = Pad.loop("BlackoutHum", 0.5, p)
	elseif not live and hum then
		local p = hum.Parent
		Pad.stop(hum)
		hum, spark = nil, nil
		if p and p:IsA("BasePart") then
			p:Destroy()
		end
	elseif live and spark then
		local p = spark.Parent :: BasePart
		p.CFrame = CFrame.new(v.pos + Vector3.new(0, 3.4, 0))
	end
end

function SHOW.fire(v)
	point(if v.phase == "drive" then v.pos else nil, v.phase == "drive")
	Flames.show(v)
	if v.phase == "rest" and not v.lost and v.pos then
		Pad.hit("WorkServe", 0.7)
	end
	World.hold(if v.tool then (if v.tool == "water" then "Nozzle" else "Powder") else nil)
end

local LITTER = { "Litter1", "Litter2", "Litter3" }
local gumAt: Vector3? = nil
function SHOW.janitor(v)
	if v.phase ~= "clean" then
		Hands.set(nil)
		dropMess()
		World.hold(nil)
		point(if v.phase == "go" then v.pos else nil, v.phase == "go")
		return
	end
	if #bins == 0 then
		for i = 1, #Data.janitor.Bins do
			local p = Data.janitor.Spots[Data.janitor.Bins[i]]
			local mid = Vector3.new(34813.7, 0, 27333.2)
			local out = Vector3.new(p.X - mid.X, 0, p.Z - mid.Z).Unit
			local b = thing("Bin", CFrame.new(p + Vector3.new(-out.Z, 0, out.X) * 7)) -- (as WorkJanitor.bin)
			if b then
				table.insert(bins, b)
			end
		end
	end
	local near, nearD = nil, math.huge
	local here = root()
	for i, m in v.mess do
		local have = messes[i]
		local shown = m.left > 0 and i ~= v.holding
		if have and (not shown or have.pos ~= m.pos) then
			if have.part then
				have.part:Destroy()
			end
			messes[i] = nil
			have = nil
		end
		if shown and not have then
			local part = thing(if m.kind == "spill" then "Spill" elseif m.kind == "gum" then "Gum" else LITTER[i % 3 + 1], CFrame.new(m.pos + Vector3.new(0, 0.06, 0)) * CFrame.Angles(0, i * 2.4, 0))
			messes[i] = { part = part, pos = m.pos, kind = m.kind }
		elseif have and have.part and m.kind == "spill" then
			have.part.Transparency = 0.25 + 0.6 * (1 - m.left / Data.janitor.Mop) -- (it dries under the mop)
		end
		if shown and here and Rules.flat(here.Position, m.pos) < nearD then
			near, nearD = m.pos, Rules.flat(here.Position, m.pos)
		end
	end
	if v.holding > 0 then
		if heldName ~= LITTER[v.holding % 3 + 1] then
			Pad.hit("WorkLitter", 0.8)
		end
		World.hold(LITTER[v.holding % 3 + 1])
		local best, bestD = nil, math.huge
		for _, b in bins do
			local d = if here then Rules.flat(here.Position, b.Position) else 0
			if d < bestD then
				best, bestD = b.Position - Vector3.new(0, b.Size.Y / 2, 0), d
			end
		end
		point(best)
	else
		World.hold("Mop")
		point(near)
	end
end

local function showroomOf(id: string): any
	for _, r in Showrooms.List do
		if r.id == id then
			return r
		end
	end
	return nil
end
function SHOW.dealer(v)
	World.hold(if v.phase == "drive" and v.goal == "in" then "KeyTag" else nil)
	if v.phase == "go" or v.phase == "slip" then
		point(if v.phase == "go" then v.pos else nil, true)
		if guest then
			guest.leave(guest.at + Vector3.new(6, 0, 6))
			guest, guestId = nil, 0
		end
		return
	end
	local r = showroomOf(v.room or "")
	if v.guest and v.guest ~= guestId then
		guestId = v.guest
		if guest then
			guest.leave(guest.at + Vector3.new(6, 0, 6))
		end
		if r then
			local door = r.at * CFrame.new(r.door.X, 0.1, -r.size.Y / 2 + 4)
			-- (2 Jan 2027: the last one may still stand in the door: this one beside him)
			guest = People.new(v.guest, door * CFrame.new(if v.guest % 2 == 0 then 1.8 else -1.8, 0, 2) * CFrame.Angles(0, math.pi, 0))
			Pad.hit("WorkGuest", 0.6)
			if guest and v.clues then
				guest.say(Pads2.wish(v))
			end
		end
	elseif v.phase == "rest" and guest and not v.lost then
		guest.glad()
		guest.say(Strings.get("work.dealer.thanks"))
		Pad.hit("Keys", 0.7)
	end
	if v.phase == "drive" and r then
		point(if v.goal == "in" or v.goal == "walk" then r.arrive.Position elseif v.goal == "home" then v.pos else nil, v.goal == "home" or v.goal == "in")
		if guest then
			if v.goal == "in" and guest.asked ~= v.car then
				guest.asked = v.car
				guest.say(Strings.get("work.dealer.try"))
				Pad.hit("WorkPaper", 0.8)
			elseif v.goal ~= "in" and v.goal ~= "walk" then
				local c = Driving.getModel()
				guest.ride(if c and c:GetAttribute("JobCar") == "dealer" then c else nil)
				if guest.goal ~= v.goal then
					guest.goal = v.goal
					Pad.hit("WorkServe", 0.5)
				end
			end
		end
	else
		point(nil)
		if guest and guest.car and r then -- (back in the hall)
			guest.ride(nil)
			guest.at = (r.at * CFrame.new(r.door.X, 0.1, -r.size.Y / 2 + 10)).Position
		end
	end
end

function SHOW.valet(v)
	if v.phase == "slip" then
		point(nil)
		World.hold(nil)
		Hotel.show(v)
		return
	end
	local at, held_ = Hotel.show(v)
	point(at, v.phase == "go" or v.phase == "park" or v.phase == "key")
	World.hold(held_)
	if v.phase == "rest" and not v.lost then
		Pad.hit("WorkServe", 0.8)
	end
end

function World.show(name: string, v: any)
	if name ~= job then
		World.clear()
	end
	local was = view and view.call
	job, view = name, v
	if was ~= v.call and v.phase == "drive" and v.call then -- (the next fire, the next dark street: the radio)
		Pad.hit("WorkRadio", 0.9)
	end
	local fn = SHOW[name]
	if fn then
		fn(v)
	end
end

function World.step(dt: number, spray: (Vector3?) -> ())
	People.step(dt)
	local m = mark
	if m then
		m.icon.Position = UDim2.fromScale(0.5, 0.5 + 0.08 * math.sin(os.clock() * 5))
	end
	if lit and lit.Adornee then
		lit.Enabled = gumAt == nil -- (on his knees at the gum its own light shows: client/WorkHands)
		lit.FillTransparency = 0.6 + 0.18 * math.sin(os.clock() * 5)
	end
	local r = root()
	Hands.step(dt)
	-- he touched another fire on his map: the server's line leads there as well
	if view and view.phase == "drive" and view.call and os.clock() > lookAt then
		lookAt = os.clock() + 0.5
		local to = Minimap.getWaypoint()
		local id = if to and Rules.flat(to, view.pos) > 5 then MapSigns.callAt(to) else nil
		if id then
			World.ask("go", id)
		end
	end
	if job == "epc" then
		Street.step()
		local foot = street
		if foot and view and view.phase == "kick" then
			local close = r ~= nil and Rules.flat(r.Position, foot) < Data.epc.Kick.reach - 1.5
			if close ~= view.close then
				view.close = close
				World.redraw()
			end
		end
	elseif job == "cafe" and view and view.phase == "make" and nextAt > 0 and os.clock() > nextAt then
		nextAt = 0
		counter(view) -- (he waits: the next thing glows)
	elseif job == "cafe" and view and r and view.phase == "make" and not view.noIce then
		point(wayIn(r.Position))
	elseif job == "janitor" and view and view.phase == "clean" then
		local gum = nil
		if r and view.holding == 0 then
			for _, one in view.mess do
				if one.kind == "gum" and one.left > 0 and Rules.flat(r.Position, one.pos) < Data.janitor.Reach - 0.5 then
					gum = one.pos
				end
			end
		end
		if gum ~= gumAt then
			gumAt = gum
			view.gum = gum ~= nil
			local part = nil
			for _, one in messes do
				if one.pos == gum then
					part = one.part
				end
			end
			if gum and part then
				Hands.set({ id = gum, at = gum, reach = Data.janitor.Reach, eye = CFrame.lookAt(gum + Vector3.new(0, 3.2, 2.2), gum), fov = 44, next = 1, things = { { part = part, press = function()
					World.ask("gum", nil, function(res)
						if res.ok then
							Pad.hit("WorkScrape", 0.9)
							if part.Parent then
								part.Size *= Vector3.new(0.82, 0.8, 0.82)
							end
						end
					end)
				end } } })
			else
				Hands.set(nil)
			end
			World.redraw()
		end
	end
	if job == "epc" and spark and os.clock() > sparkAt then
		sparkAt = os.clock() + 0.4 + math.random() * 1.6
		if r and Rules.flat(r.Position, (spark.Parent :: BasePart).Position) < 150 then
			spark:Emit(math.random(4, 12))
		end
	elseif job == "dealer" and guest and not guest.car and r and view and (view.phase == "find" or view.phase == "deal") then
		-- (he comes along, a few steps behind you)
		if Rules.flat(r.Position, guest.at) > 8 then
			guest.go(Vector3.new(r.Position.X, guest.at.Y, r.Position.Z) - (Vector3.new(r.Position.X - guest.at.X, 0, r.Position.Z - guest.at.Z)).Unit * 5)
		end
		guest.look(r.Position)
	elseif job == "janitor" and r and heldName == "Mop" then
		if os.clock() > mopAt then
			for _, one in pairs(messes) do
				if one.kind == "spill" and Rules.flat(r.Position, one.pos) < Data.janitor.Reach then
					mopAt = os.clock() + 0.55
					Pad.hit("WorkMop", 0.8)
					Poses.beat(player) -- (the stroke begins with its sound)
					break
				end
			end
		end
	elseif job == "fire" then
		Flames.step(dt, view, spray)
	end
end

-- how far the task is (the line under the sentence), nil: nothing to count
function World.share(name: string, v: any): number?
	if name == "janitor" and v.phase == "clean" then
		local left = 0
		for _, m in v.mess do
			left += if m.left > 0 then 1 else 0
		end
		return 1 - left / math.max(1, #v.mess)
	elseif name == "epc" and v.phase == "fix" and v.joined then
		local n = if v.fused then 1 else 0
		for _, j in v.joined do
			n += if j > 0 then 1 else 0
		end
		return n / (#v.joined + 1)
	elseif name == "cafe" and v.phase == "make" and Data.cafe.Menu[v.drink] then
		return v.done / (#Data.cafe.Menu[v.drink].parts + 1)
	end
	return nil
end

-- a job has something in his hands now (client/PlacesClient keeps its cup away then)
function World.busy(): boolean
	return view ~= nil and (view.tool ~= nil or view.phase == "carry" or view.phase == "fight" or view.phase == "clean" or view.phase == "push")
end

function World.clear()
	point(nil)
	World.hold(nil)
	dropMess()
	Flames.clear()
	Hands.clear()
	Street.clear()
	Hotel.clear()
	benchClear()
	street, gumAt, nextKey = nil, nil, ""
	if hum then
		Pad.stop(hum)
		hum, spark = nil, nil
	end
	People.clear() -- (nobody walks him off: the frames stop with the job)
	guest = nil
	guestId, job, view = 0, "", nil
	if folder then
		folder:ClearAllChildren()
	end
	mark = nil
end

return World
