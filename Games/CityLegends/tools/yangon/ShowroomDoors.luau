--!strict
--[[
	ShowroomDoors (Studio, Edit; 1 Jan 2027): cuts a doorway into the glass of every dealer's hall (they were shut glass boxes) and
	takes the parked traffic cars out: the cars you can buy are built by client/ShowroomCars.
	  M.go()  M.inside()  M.check()  M.undo()   kept in ServerStorage.ShowroomDoors31Old (delete it before a publish)
]]
local SS = game:GetService("ServerStorage")
local M = {}
local HEAD = 10 -- studs: the glass above the doorway stays

local function dealers(): Instance
	return (workspace :: any).Yangon1to1.Landmarks.Dealers
end

local function store(): Folder
	local s = SS:FindFirstChild("ShowroomDoors31Old")
	if not s then
		s = Instance.new("Folder")
		s.Name = "ShowroomDoors31Old"
		s.Parent = SS
	end
	return s :: Folder
end

local function away(d: Instance, x: Instance)
	x:SetAttribute("Dealer", d.Name)
	x.Parent = store()
end

function M.go(): string
	local Rooms = require(game.ReplicatedStorage.Shared:FindFirstChild("Showrooms"):Clone()) :: any
	local doors, cars, parts = 0, 0, 0
	for _, room in Rooms.List do
		local name = string.sub(room.id, 4)
		local d = dealers():FindFirstChild(if name == "green" then "GreenAuto30" else name)
		if not d then
			continue
		end
		for _, c in d:GetChildren() do
			if c.Name == "ParkedCar" then
				cars += 1
				parts += #c:GetDescendants()
				away(d, c)
			end
		end
		local g = d:FindFirstChild("GlassFront") :: BasePart?
		if g and not g:GetAttribute("DoorCut") then
			local inRoom = room.at:ToObjectSpace(g.CFrame)
			local w, h, t = g.Size.X, g.Size.Y, g.Size.Z
			local mid, half = room.door.X - inRoom.X, math.min(room.door.Y - 1.2, 17) / 2
			local function pane(x0: number, x1: number, y0: number, y1: number)
				if x1 - x0 < 0.3 or y1 - y0 < 0.3 then
					return
				end
				local p = g:Clone()
				p:SetAttribute("DoorCut", true)
				p.Size = Vector3.new(x1 - x0, y1 - y0, t)
				p.CFrame = g.CFrame * CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, 0)
				p.Parent = d
			end
			pane(-w / 2, mid - half, -h / 2, h / 2)
			pane(mid + half, w / 2, -h / 2, h / 2)
			pane(mid - half, mid + half, -h / 2 + HEAD, h / 2)
			away(d, g)
			doors += 1
		end
	end
	return string.format("%d doorways cut, %d parked cars away (%d things)", doors, cars, parts)
end

-- the halls showed the pictures of outside walls: plaster walls, a tiled floor, a white ceiling with tube lights and a wood wall
-- with the dealer's name; a very deep hall gets its back wall behind the second row of cars
function M.inside(): string
	local Rooms = require(game.ReplicatedStorage.Shared:FindFirstChild("Showrooms"):Clone()) :: any
	local n, made = 0, 0
	for _, room in Rooms.List do
		local d = dealers():FindFirstChild(string.sub(room.id, 4))
		local pane = d and d:FindFirstChild("GlassFront") :: BasePart?
		local floor = d and d:FindFirstChild("Floor") :: BasePart?
		if not d or not pane or not floor then
			continue
		end
		local old = d:FindFirstChild("Inside")
		if old then
			old:Destroy()
		end
		local f = Instance.new("Folder")
		f.Name = "Inside"
		f.Parent = d
		local w, deep = room.size.X, math.min(room.size.Y, 60)
		-- the glass is three panes now: the ceiling hangs just over the top of the highest
		local top = 0
		for _, g in d:GetChildren() do
			if g.Name == "GlassFront" then
				local clear = g :: BasePart
				clear.Transparency = 0.62 -- (0.3 hid the cars from the road)
				top = math.max(top, room.at:PointToObjectSpace((g :: BasePart).Position).Y + (g :: BasePart).Size.Y / 2)
			end
		end
		local front = -room.size.Y / 2
		local function part(name: string, size: Vector3, at: Vector3, mat: Enum.Material, variant: string, c: Color3): Part
			local p = Instance.new("Part")
			p.Name = name
			p.Anchored = true
			p.CastShadow = false
			p.CanTouch = false
			p.Size = size
			p.CFrame = room.at * CFrame.new(at)
			p.Material = mat
			p.MaterialVariant = variant
			p.Color = c
			p.Parent = f
			made += 1
			return p
		end
		local wall = Color3.fromRGB(206, 205, 200)
		local mid = front + 0.9 + deep / 2
		for _, side in { -1, 1 } do
			part("InWall", Vector3.new(0.3, top, deep), Vector3.new(side * (w / 2 - 0.9), top / 2, mid), Enum.Material.SmoothPlastic, "YgnFacadePanel", wall)
		end
		part("InBack", Vector3.new(w - 2.2, top, 0.3), Vector3.new(0, top / 2, front + deep - 1.2), Enum.Material.SmoothPlastic, "YgnFacadePanel", wall)
		part("InCeiling", Vector3.new(w - 1.5, 0.2, deep), Vector3.new(0, top + 0.15, mid), Enum.Material.SmoothPlastic, "YgnFacadePanel", Color3.fromRGB(214, 214, 212))
		part("InFloor", Vector3.new(w - 1.5, 0.12, deep - 0.4), Vector3.new(0, 0.06, mid), Enum.Material.Marble, "", Color3.fromRGB(178, 178, 176)).CanCollide = false
		local rows = math.max(2, math.floor(w / 26))
		for k = 1, rows do
			part("Tube", Vector3.new(0.5, 0.15, deep - 16), Vector3.new((k - 0.5) / rows * (w - 6) - (w - 6) / 2, top - 0.1, mid), Enum.Material.Neon, "", Color3.fromRGB(226, 232, 236)).CanCollide = false
		end
		local nameW, nameH = math.min(w * 0.5, 44), math.min(top - 4, 11)
		local wood = part("NameWall", Vector3.new(nameW, nameH, 0.3), Vector3.new(0, 1.5 + nameH / 2, front + deep - 1.55), Enum.Material.WoodPlanks, "YgnTeakPanel", Color3.fromRGB(122, 92, 66))
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 24
		gui.LightInfluence = 0.6
		gui.MaxDistance = 220
		gui.Parent = wood
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(0.86, 0.34)
		t.Position = UDim2.fromScale(0.07, 0.24)
		t.FontFace = Font.fromEnum(Enum.Font.Montserrat)
		t.Text = string.upper(room.name)
		t.TextScaled = true
		t.TextColor3 = Color3.fromRGB(240, 236, 226)
		t.Parent = gui
		-- round pillars were set up lying down: only a short stub hung in the glass
		for _, c in d:GetChildren() do
			if c:IsA("Part") and c.Name == "Column" and c.Shape == Enum.PartType.Cylinder and c.Size.Y > c.Size.X then
				c.Size = Vector3.new(c.Size.Y, c.Size.X, c.Size.Z)
				c.CFrame *= CFrame.Angles(0, 0, math.pi / 2)
			end
		end
		-- a sign that hid behind the hall's own canopy stands on the canopy's edge
		local canopy, sign = d:FindFirstChild("Canopy") :: BasePart?, d:FindFirstChild("Sign") :: BasePart?
		if canopy and sign and not sign:GetAttribute("At31") then
			sign:SetAttribute("At31", sign.CFrame)
			local c, q = room.at:PointToObjectSpace(canopy.Position), room.at:ToObjectSpace(sign.CFrame)
			sign.CFrame = room.at * (q.Rotation + Vector3.new(q.X, c.Y + canopy.Size.Y / 2 + sign.Size.Y / 2 - 0.6, c.Z - canopy.Size.Z / 2 + 0.3))
		end
		local lamp = d:FindFirstChild("ShowLight") :: BasePart?
		if lamp then
			if not lamp:GetAttribute("At31") then
				lamp:SetAttribute("At31", lamp.CFrame)
			end
			lamp.CFrame = room.at * CFrame.new(0, top - 0.6, front + 28)
		end
		n += 1
	end
	return n .. " halls, " .. made .. " parts"
end

-- a person's box walks from the forecourt through every doorway: what stands in the way?
function M.check(): string
	local Rooms = require(game.ReplicatedStorage.Shared:FindFirstChild("Showrooms"):Clone()) :: any
	local out, ok = {}, 0
	for _, room in Rooms.List do
		if room.slots then
			continue
		end
		local bad: { [string]: boolean } = {}
		for z = room.size.Y / 2 + 6, room.size.Y / 2 - 20, -2 do
			for _, p in workspace:GetPartBoundsInBox(room.at * CFrame.new(room.door.X, 4, -z), Vector3.new(4, 5, 2)) do
				if p.CanCollide and p.Name ~= "InFloor" then
					bad[p.Name] = true
				end
			end
		end
		for i, at in Rooms.slots(room) do
			for _, p in workspace:GetPartBoundsInBox(at * CFrame.new(0, 3, 0), Vector3.new(6.6, 4, 16)) do -- (1 stud over the floor)
				bad["car " .. i .. ":" .. p.Name] = true
			end
		end
		if next(bad) then
			local l = {}
			for n in bad do
				table.insert(l, n)
			end
			table.insert(out, room.id .. " " .. table.concat(l, ","))
		else
			ok += 1
		end
	end
	return ok .. " halls free; " .. table.concat(out, " | ")
end

function M.undo(): string
	local n = 0
	for _, d in dealers():GetChildren() do
		for _, p in d:GetChildren() do
			if p:GetAttribute("DoorCut") then
				p:Destroy()
			end
		end
		local f = d:FindFirstChild("Inside")
		if f then
			f:Destroy()
		end
		for _, name in { "ShowLight", "Sign" } do
			local x = d:FindFirstChild(name) :: BasePart?
			local at = x and x:GetAttribute("At31")
			if x and at then
				x.CFrame = at :: CFrame
				x:SetAttribute("At31", nil)
			end
		end
	end
	for _, x in store():GetChildren() do
		local d = dealers():FindFirstChild(x:GetAttribute("Dealer") :: string)
		if d then
			x.Parent = d
			n += 1
		end
	end
	store():Destroy()
	return n .. " back"
end

return M
