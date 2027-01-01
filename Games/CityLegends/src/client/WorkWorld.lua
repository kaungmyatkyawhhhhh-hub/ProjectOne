--!strict
--[[
	WorkWorld (client, 1 Jan 2027): what a hands-on job shows in the world, on this player's machine only: the mark over the place
	to go to, the thing in his hands, the guests (WorkPeople), spills and bins in the mall, sparks at the box. The fire: WorkFlames.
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
local People = require(script.Parent:WaitForChild("WorkPeople")) :: any
local Flames = require(script.Parent:WaitForChild("WorkFlames")) :: any
local Pad = require(script.Parent:WaitForChild("WorkPad")) :: any

local World = {}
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
local function point(pos: Vector3?, far: boolean?)
	if pos and far then
		Minimap.setWaypoint(pos, true)
		blip = true
	elseif blip then
		Minimap.setWaypoint(nil)
		blip = false
	end
	if mark and (not pos or mark.pos ~= pos) then
		mark.part:Destroy()
		mark = nil
	end
	if pos and not mark then
		local p = Instance.new("Part")
		p.Name, p.Transparency, p.Size = "WorkMark", 1, Vector3.new(0.2, 0.2, 0.2)
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.CFrame = CFrame.new(pos + Vector3.new(0, 6.5, 0))
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(Pad.q(70, 46), Pad.q(70, 46))
		bb.AlwaysOnTop, bb.LightInfluence, bb.MaxDistance = true, 0, 900
		bb.Parent = p
		local icon = Pack.icon("down", Pad.q(56, 36), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = Pad.AMBER, Parent = bb })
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
	local src = if name then Pad.kitPart(name) else nil
	if not src or not chest then
		return
	end
	local p = src:Clone()
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
	local w = Instance.new("Weld")
	w.Part0, w.Part1 = chest, p
	w.C0 = if name == "Mop" then CFrame.new(0.7, -0.9, -1.5) * CFrame.Angles(math.rad(-24), 0, math.rad(8)) elseif name == "Nozzle" or name == "Powder" then CFrame.new(0.9, -0.2, -1.5) else CFrame.new(0, -0.1, -1.55)
	w.Parent = p
	p.Parent = c
	held = p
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
local mopAt, lastPos = 0, nil :: Vector3?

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
function SHOW.cafe(v)
	local D = Data.cafe
	if v.phase == "go" then
		point(v.pos, true)
		World.hold(nil)
		return
	end
	if v.guest and v.guest ~= guestId then -- (somebody new comes up to the counter)
		guestId = v.guest
		if guest then
			guest.leave(D.Guest + Vector3.new(-8, 0, -22))
		end
		guest = People.new(v.guest, CFrame.lookAt(D.Guest + Vector3.new(-3, 0, -12), D.Guest))
		Pad.hit("WorkGuest", 0.6)
		if guest then
			guest.go(D.Guest)
			guest.look(D.Work)
		end
	end
	if v.phase == "carry" then
		point(D.Tables[v.table])
		World.hold("Glass")
		if guest then -- (he waits at his table)
			local t = D.Tables[v.table]
			guest.go(t + Vector3.new(2.6, 0, 0))
			guest.look(t)
		end
	else
		World.hold(nil)
		point(if v.phase == "make" and (root() == nil or Rules.flat((root() :: BasePart).Position, D.Work) > D.Reach) then D.Work else nil)
		if v.phase == "rest" then
			Pad.hit("WorkServe", 0.8)
			if guest then
				guest.glad()
			end
		end
	end
end

function SHOW.epc(v)
	World.hold(nil)
	local live = v.phase == "drive" or v.phase == "fix" or v.phase == "on"
	point(if live then v.pos else nil, v.phase == "drive")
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
	World.hold(if v.phase == "fight" and v.tool then (if v.tool == "water" then "Nozzle" else "Powder") else nil)
end

local LITTER = { "Litter1", "Litter2", "Litter3" }
function SHOW.janitor(v)
	if v.phase ~= "clean" then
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

function SHOW.dealer(v)
	World.hold(nil)
	if v.phase == "go" then
		point(v.pos, true)
		return
	end
	point(nil)
	if v.guest and v.guest ~= guestId then
		guestId = v.guest
		if guest then
			guest.leave(guest.at + Vector3.new(6, 0, 6))
		end
		for _, r in Showrooms.List do
			if r.id == v.room then
				local door = r.at * CFrame.new(r.door.X, 0.1, -r.size.Y / 2 + 4)
				guest = People.new(v.guest, door * CFrame.Angles(0, math.pi, 0))
				Pad.hit("WorkGuest", 0.6)
			end
		end
	elseif v.phase == "rest" and guest then
		if not v.lost then
			guest.glad()
			Pad.hit("Keys", 0.7)
		end
	end
end

function World.show(name: string, v: any)
	if name ~= job then
		World.clear()
	end
	job, view = name, v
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
	local r = root()
	if job == "epc" and spark and os.clock() > sparkAt then
		sparkAt = os.clock() + 0.4 + math.random() * 1.6
		if r and Rules.flat(r.Position, (spark.Parent :: BasePart).Position) < 150 then
			spark:Emit(math.random(4, 12))
		end
	elseif job == "dealer" and guest and r and view and (view.phase == "find" or view.phase == "deal") then
		-- (he comes along, a few steps behind you)
		if Rules.flat(r.Position, guest.at) > 8 then
			guest.go(Vector3.new(r.Position.X, guest.at.Y, r.Position.Z) - (Vector3.new(r.Position.X - guest.at.X, 0, r.Position.Z - guest.at.Z)).Unit * 5)
		end
		guest.look(r.Position)
	elseif job == "janitor" and r and heldName == "Mop" then
		local went = if lastPos then Rules.flat(r.Position, lastPos) else 0
		lastPos = r.Position
		if went > 0.03 and os.clock() > mopAt then
			for _, one in pairs(messes) do
				if one.kind == "spill" and Rules.flat(r.Position, one.pos) < Data.janitor.Reach then
					mopAt = os.clock() + 0.55
					Pad.hit("WorkMop", 0.8)
					break
				end
			end
		end
	elseif job == "fire" then
		Flames.step(dt, view, spray)
	end
end

-- a job has something in his hands now (client/PlacesClient keeps its cup away then)
function World.busy(): boolean
	return view ~= nil and (view.phase == "carry" or view.phase == "fight" or view.phase == "clean")
end

function World.clear()
	point(nil)
	World.hold(nil)
	dropMess()
	Flames.clear()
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
