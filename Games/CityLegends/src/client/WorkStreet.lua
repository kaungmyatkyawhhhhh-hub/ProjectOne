--!strict
--[[
	WorkStreet (client, 1 Jan 2027): the electrician's street on this player's machine: its lamps really go dark before he is there and
	come back one after the other when the main switch is on; the grey box stands open with its real fuses, wires and lever to tap
	(WorkHands); sometimes one lamp post stays dark until somebody hits it. Lamps: everything with the tag LampGlow (as Knock).
]]
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local Rules = require(Shared:WaitForChild("WorkRules"))
local LampPools = require(script.Parent:WaitForChild("LampPools")) :: any
local Pack = require(script.Parent:WaitForChild("PackKit")) :: any
local Pad = require(script.Parent:WaitForChild("WorkPad")) :: any
local Hands = require(script.Parent:WaitForChild("WorkHands")) :: any

local Street = {}
local D = Data.epc
local player = Players.LocalPlayer
Street.WIRE = { Color3.fromRGB(222, 62, 52), Color3.fromRGB(244, 196, 56), Color3.fromRGB(70, 136, 232), Color3.fromRGB(150, 154, 160) }
local LETTER = { "R", "Y", "B", "N" } -- (not by colour alone)

---------------------------------------------------------------------
-- the lamps
---------------------------------------------------------------------
type Lamp = { p: BasePart, material: Enum.Material, off: { Instance }, at: Vector3 }
local dark: { [BasePart]: Lamp } = {}
local darkAt: Vector3? = nil
local lookAt = 0
local last: BasePart? = nil -- the one that stays dark

local function put(p: BasePart)
	local lamp: Lamp = { p = p, material = p.Material, off = {}, at = p.Position }
	dark[p] = lamp
	p:RemoveTag("LampGlow")
	p.Material = Enum.Material.SmoothPlastic
	LampPools.dark(lamp.at, true)
	for _, c in p:GetChildren() do
		if c:IsA("Light") or c.Name == "LampLight" or c.Name == "LampHalo" then
			table.insert(lamp.off, c)
			c.Parent = nil
		end
	end
end
local function lit(p: BasePart)
	local lamp = dark[p]
	if not lamp then
		return
	end
	dark[p] = nil
	LampPools.dark(lamp.at, false)
	for _, c in lamp.off do
		if p.Parent then
			c.Parent = p
		else
			c:Destroy()
		end
	end
	if p.Parent then
		p.Material = lamp.material
		p:AddTag("LampGlow")
	end
end
-- (the street comes in piece by piece: once a second)
local function keepDark()
	local mid = darkAt
	if mid and os.clock() > lookAt then
		lookAt = os.clock() + 1
		for _, p in CollectionService:GetTagged("LampGlow") do
			if p:IsA("BasePart") and p.Parent and not dark[p] and Rules.flat(p.Position, mid) < D.Dark then
				put(p)
			end
		end
	end
end
local function allLit(quick: boolean?, keep: BasePart?)
	local list = {}
	for p in dark do
		if p ~= keep then
			table.insert(list, p)
		end
	end
	local mid = darkAt
	darkAt = nil
	if quick or not mid then
		for _, p in list do
			lit(p)
		end
		return
	end
	table.sort(list, function(a, b)
		return Rules.flat(a.Position, mid) < Rules.flat(b.Position, mid)
	end)
	task.spawn(function()
		for i, p in list do
			task.wait(if i < 12 then 0.16 else 0.05)
			lit(p)
			if i <= 6 then
				Pad.hit("WorkLamp", 0.9 - i * 0.1)
			end
		end
	end)
end

---------------------------------------------------------------------
-- the open box
---------------------------------------------------------------------
local folder: Folder? = nil
local key: Vector3? = nil
local cab = CFrame.identity
local parts: { [string]: BasePart } = {}
local function away()
	if folder then
		folder:Destroy()
	end
	folder, key = nil, nil
	table.clear(parts)
end
local function thing(name: string, id: string, at: CFrame, size: number?, color: Color3?): BasePart?
	local src = Pad.kitPart(name)
	if not src or not folder then
		return nil
	end
	local p = src:Clone()
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = id, true, false, false, false
	p.Size = src.Size * (size or 1)
	p.CFrame = at
	if color then
		p.Color = color
	end
	p.Parent = folder
	parts[id] = p
	return p
end
local function tag(p: BasePart?, words: string, color: Color3)
	if not p then
		return
	end
	local b = p:FindFirstChild("Tag") :: any
	if not b then
		b = Instance.new("BillboardGui")
		b.Name, b.Size, b.LightInfluence, b.AlwaysOnTop = "Tag", UDim2.fromScale(0.5, 0.22), 0, true
		b.StudsOffsetWorldSpace = Vector3.new(0, if string.sub(p.Name, 1, 1) == "F" then 0.34 else 0, 0)
		Pack.text("", 20, 2, { Name = "Word", Size = UDim2.fromScale(1, 1), TextScaled = true, Parent = b })
		b.Parent = p
	end
	local word = b:FindFirstChild("Word")
	if word then
		word.Text, word.TextColor3 = words, color
	end
end
-- pieces that lie on the back sheet: their foot to it, their length upright
local function flatOn(x: number, y: number, z: number): CFrame
	return cab * CFrame.fromMatrix(Vector3.new(x, y, z), Vector3.yAxis, -Vector3.zAxis, -Vector3.xAxis)
end
local function build(v: any)
	away()
	local f = Instance.new("Folder")
	f.Name = "WorkBox"
	f.Parent = workspace
	folder, key = f, v.pos
	-- (the grey box of the street: its back edge at the spot, its front 1.74 before it, 0.5 to 4.3 high)
	cab = CFrame.new(v.pos) * CFrame.Angles(0, math.rad(v.yaw or 0), 0) * CFrame.new(0, 0.62, -2.64)
	thing("Cabinet", "Cabinet", cab * CFrame.new(0, 1.78, 0.01))
	-- (the street's box keeps its closed doors: a back sheet before them, and a hand lamp, it is always dark here)
	local sheet = Instance.new("Part")
	sheet.Name, sheet.Anchored, sheet.CanCollide, sheet.CanQuery, sheet.CanTouch, sheet.CastShadow = "Sheet", true, false, false, false, false
	sheet.Size, sheet.CFrame = Vector3.new(3.2, 3.4, 0.05), cab * CFrame.new(0, 1.78, 0.553)
	sheet.Material, sheet.MaterialVariant, sheet.Color = Enum.Material.Metal, "YgnSteelPainted", Color3.fromRGB(150, 156, 158)
	local lamp = Instance.new("PointLight")
	lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows = Color3.fromRGB(255, 240, 214), 9, 1.3, false
	local at = Instance.new("Attachment")
	at.Position = Vector3.new(0, 1.9, -2.6)
	at.Parent = sheet
	lamp.Parent = at
	sheet.Parent = f
	for i = 1, D.Fuses do
		thing("Fuse", "F" .. i, flatOn(-1.08 + (i - 1) * 0.29, 2.5, 0.28), 0.55)
	end
	for i = 1, D.Wires do
		local x = -1 + (i - 1) * 0.41
		thing("Wire", "L" .. i, cab * CFrame.new(x, 1.29, 0.42) * CFrame.Angles(math.pi, 0, 0), 0.4)
		thing("Wire", "R" .. i, cab * CFrame.new(x, 0.93, 0.42), 0.4)
	end
	thing("Lever", "Lever", cab * CFrame.new(0.91, 1.9, 0.2), 0.9)
end

local picked: number? = nil
local close: any = nil
-- press(what, arg) = WorkPads' (sound and words with the answer)
local function open(v: any, press: (string, any) -> ())
	if key ~= v.pos then
		picked = nil
		build(v)
	end
	local things = {}
	local nextOne: number? = nil
	local function add(id: string, fn: () -> (), now: boolean?)
		local p = parts[id]
		if p then
			table.insert(things, { part = p, press = fn })
			if now and not nextOne then
				nextOne = #things
			end
		end
	end
	local lever = parts.Lever
	if lever then -- (up = on)
		lever.CFrame = cab * CFrame.new(0.91, 1.9, 0.2) * CFrame.Angles(0, 0, if v.main then 0 else math.pi) * CFrame.new(0, lever.Size.Y * 0.4, 0)
	end
	local dead = table.find(v.read, 0)
	local fuses = v.fuse and not v.fused
	local joined = 0
	for _, b in v.joined do
		joined += if b > 0 then 1 else 0
	end
	local wires = v.wires and joined < D.Wires and not fuses
	local ready = not fuses and not wires
	add("Lever", function()
		press("main", nil)
	end, ready or (v.main and (dead ~= nil or wires)))
	for i = 1, D.Fuses do
		local p = parts["F" .. i]
		local volt = v.read[i] or -1
		tag(p, if v.fused and i == dead then "OK" elseif volt < 0 then "" else volt .. " V", if volt == 0 and not v.fused then Pad.RED else Pad.GREEN)
		if fuses then
			add("F" .. i, function()
				press(if v.main then "read" else "fuse", i)
			end, if v.main then dead == nil and volt < 0 else i == dead)
		end
	end
	local f = folder
	for i = 1, D.Wires do
		local a, b = parts["L" .. i], parts["R" .. i]
		for _, one in { { a, v.left[i] }, { b, v.right[i] } } do
			local p, c = one[1] :: BasePart?, one[2]
			if p and c then
				p.Color = Street.WIRE[c]
				tag(p, if v.wires then LETTER[c] else "", Pack.WHITE)
			end
		end
		local to = v.joined[i] or 0
		local other = parts["R" .. to]
		if to > 0 and a and other and not parts["J" .. i] and f then
			-- (joined: a piece of cable from one clamp to the other)
			local p0, p1 = a.Position - cab.LookVector * -0.1, other.Position - cab.LookVector * -0.1
			local j = Instance.new("Part")
			j.Name, j.Shape, j.Material, j.Color = "J" .. i, Enum.PartType.Cylinder, Enum.Material.Rubber, Street.WIRE[v.left[i]]
			j.Anchored, j.CanCollide, j.CanQuery, j.CanTouch = true, false, false, false
			j.Size = Vector3.new((p1 - p0).Magnitude + 0.3, 0.1, 0.1)
			j.CFrame = CFrame.lookAt((p0 + p1) / 2, p1, cab.RightVector) * CFrame.Angles(0, math.pi / 2, 0)
			j.Parent = f
			parts["J" .. i] = j
		end
		if wires then
			if to == 0 then
				add("L" .. i, function()
					picked = i
					Pad.hit("WorkMeter", 0.6)
					open(v, press)
				end, not v.main and picked == nil)
			end
		end
	end
	if wires and picked and v.joined[picked] == 0 then
		for i = 1, D.Wires do
			if not table.find(v.joined, i) then
				add("R" .. i, function()
					local a = picked
					picked = nil
					press("wire", { a, i })
				end, not v.main and v.right[i] == v.left[picked :: number])
			end
		end
	else
		picked = nil
	end
	close = { id = v.pos, at = v.pos, reach = D.Reach, eye = CFrame.lookAt(cab * Vector3.new(0, 2.5, -4.9), cab * Vector3.new(0, 1.5, 0.4)), fov = 46, things = things, next = nextOne }
	Hands.set(close)
end

---------------------------------------------------------------------
-- a new view from the server
---------------------------------------------------------------------
-- returns where to go: the lamp post that stays dark
function Street.show(v: any, press: (string, any) -> ()): Vector3?
	if v.phase == "drive" or v.phase == "fix" or v.phase == "on" then
		darkAt = v.pos
		last = nil
	end
	if v.phase == "fix" then
		open(v, press)
	elseif v.phase == "on" then -- (still at the box: the needle on the plate, nothing to tap in it)
		if close then
			Hands.set({ id = close.id, at = close.at, reach = close.reach, eye = close.eye, fov = close.fov, things = {} })
		end
	else
		Hands.set(nil)
		if v.phase ~= "kick" and v.phase ~= "rest" then
			away()
		end
	end
	if v.phase == "kick" then
		if not last then
			-- (a lamp of this street, about 45 studs off)
			local best, bestD = nil, math.huge
			for p, lamp in dark do
				local d = Rules.flat(lamp.at, v.pos)
				if d > D.Kick.lo + 4 and d < D.Kick.hi - 6 and math.abs(d - 45) < bestD then
					best, bestD = p, math.abs(d - 45)
				end
			end
			last = best
			allLit(false, best)
		end
		local p = last
		return if p then Vector3.new(p.Position.X, v.pos.Y, p.Position.Z) else nil
	elseif v.phase == "rest" then
		if last then
			lit(last)
			Pad.hit("WorkLamp", 1)
			last = nil
		end
		allLit()
	elseif v.phase == "call" or v.phase == "go" then
		allLit(true)
	end
	return nil
end

function Street.step()
	keepDark()
end

function Street.clear()
	last = nil
	allLit(true)
	Hands.set(nil)
	away()
end

return Street
