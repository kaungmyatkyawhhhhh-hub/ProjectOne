--[[
	JailClient (26 Dec 2026; the judge is server/Jail.lua, the clocks and places shared/JailData.lua): the City Police
	station's moving things and the jail on your screen.
	  * for everybody near the station: cell doors, two gates, the yard gate, the supply truck, five cameras with their light
	    on the floor, the tower's lamp. All from the server's clock, moved here: nothing goes over the network. Their solid
	    boxes are this player's own (an officer walks through the gates)
	  * arrested (attribute Lockup): the screen fades, you stand in a cell; a card with the time, a hint and the bail button;
	    a sign over each of the three ways out; red edges while a light is on you; in the truck's box you ride along
]]

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local JD = require(Shared:WaitForChild("JailData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local OnFoot = require(script.Parent:WaitForChild("OnFoot"))
local Pack = require(script.Parent:WaitForChild("PackKit"))

local Theme = Config.Theme
local player = Players.LocalPlayer
local v = Vector3.new
local F = JD.Frame

local JailClient = {}

local BUILD, LIGHTS = 460, 260 -- studs from the station: its moving things are there, the lights on the floor show
local RED, HOT, WARM = Color3.fromRGB(255, 96, 60), Color3.fromRGB(255, 30, 24), Color3.fromRGB(255, 238, 196)

local call: RemoteFunction
local inside = false -- (on your feet in the jail: not yet while the BUSTED words are up)

local function now(): number
	return workspace:GetServerTimeNow()
end

local function myRoot(): BasePart?
	local character = player.Character
	return if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

---------------------------------------------------------------------
-- The moving things
---------------------------------------------------------------------
type Bit = { part: BasePart, off: CFrame }
type Eye = { cam: JD.Cam, head: Bit, eye: Bit, a: Attachment, b: Attachment, from: Attachment, fan: Beam, ray: Beam }
type Rig = {
	folder: Folder,
	doors: { Bit },
	doorWalls: { BasePart },
	gates: { Bit },
	gateWalls: { BasePart },
	yard: Bit,
	yardWall: BasePart,
	truck: { Bit },
	leaves: { Bit },
	truckWalls: { { part: BasePart, at: Vector3 } },
	truckBack: BasePart,
	eyes: { Eye },
	lampHead: { Bit },
	disc: BasePart,
	lampRay: Beam,
	lampEnd: Attachment,
}
local rig: Rig? = nil

local function kit(): Folder?
	return ReplicatedStorage:FindFirstChild("JailKit") :: Folder?
end

local function bit(name: string, parent: Instance): Bit
	local p = (kit() :: Folder):FindFirstChild(name) :: BasePart
	local c = p:Clone()
	c.Parent = parent
	return { part = c, off = p:GetAttribute("Off") :: CFrame }
end

local function put(b: Bit, at: CFrame) -- (at: in the station's frame)
	b.part.CFrame = F * at * b.off
end

local function wall(name: string, size: Vector3, parent: Instance): BasePart
	local p = Instance.new("Part")
	p.Name, p.Size, p.Transparency = name, size, 1
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, true, false, false, false
	p.Parent = parent
	return p
end

local function build()
	if not kit() then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "JailRig"
	local base = wall("Base", v(1, 1, 1), folder)
	base.CanCollide, base.CFrame = false, F
	local function point(): Attachment
		local a = Instance.new("Attachment")
		a.Parent = base
		return a
	end
	local function beam(a: Attachment, b: Attachment, flat: boolean, color: Color3, see: NumberSequence): Beam
		local m = Instance.new("Beam")
		m.Attachment0, m.Attachment1 = a, b
		m.FaceCamera, m.Segments = not flat, 1
		m.Color, m.Transparency = ColorSequence.new(color), see
		m.LightEmission, m.LightInfluence = if flat then 0.35 else 1, 0
		m.Parent = base
		return m
	end
	local r: Rig = {
		folder = folder, doors = {}, doorWalls = {}, gates = {}, gateWalls = {},
		yard = bit("YardGate", folder), yardWall = wall("YardGate", v(25, 12.4, 0.6), folder),
		truck = { bit("Truck", folder) }, leaves = { bit("TruckDoorL", folder), bit("TruckDoorR", folder) },
		truckWalls = {}, truckBack = wall("TruckBack", v(7.2, 8, 0.4), folder),
		eyes = {}, lampHead = { bit("LampHead", folder), bit("LampGlass", folder) },
		disc = wall("LampCircle", v(JD.Lamp.Radius * 2, 0.05, JD.Lamp.Radius * 2), folder),
		lampRay = nil :: any, lampEnd = point(),
	}
	for i in JD.Cells do
		r.doors[i], r.doorWalls[i] = bit("CellDoor", folder), wall("CellDoor", v(0.4, 9, 5.3), folder)
	end
	for i in JD.Gates do
		r.gates[i], r.gateWalls[i] = bit("Gate", folder), wall("Gate", v(9.2, 9.6, 0.5), folder)
	end
	-- the truck: floor, two sides, the front with the cab, the roof
	for _, w in { { v(7.2, 0.4, 13), v(0, 1.9, 0.5) }, { v(0.4, 8, 13), v(-3.5, 6, 0.5) }, { v(0.4, 8, 13), v(3.5, 6, 0.5) }, { v(7, 8, 6.4), v(0, 5, -9.1) }, { v(7.2, 0.3, 13), v(0, 10.1, 0.5) } } do
		table.insert(r.truckWalls, { part = wall("Truck", w[1], folder), at = w[2] })
	end
	for i, c in JD.Cams do
		local away = CFrame.fromMatrix(c.at, v(-math.sin(c.look), 0, math.cos(c.look)), Vector3.yAxis) -- (its back plate on the wall)
		put(bit("CamArm", folder), away * CFrame.new(0, 0, -1.5))
		local a, b, from = point(), point(), point()
		r.eyes[i] = {
			cam = c, head = bit("CamHead", folder), eye = bit("CamEye", folder), a = a, b = b, from = from,
			fan = beam(a, b, true, RED, NumberSequence.new(0.45, 0.72)),
			ray = beam(from, b, false, RED, NumberSequence.new(0.8, 0.96)),
		}
	end
	-- the lamp's circle on the ground: a real light over it and a soft bright round
	r.disc.CanCollide = false
	local g = Pack.new("SurfaceGui", { Face = Enum.NormalId.Top, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 16, LightInfluence = 0, Brightness = 1.4, MaxDistance = 500, Parent = r.disc })
	local round = Pack.new("Frame", { BackgroundColor3 = WARM, BackgroundTransparency = 0.82, Size = UDim2.fromScale(1, 1), Parent = g })
	Pack.new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = round })
	Pack.new("ImageLabel", { BackgroundTransparency = 1, Image = Pack.IDS.soft, ImageColor3 = WARM, ImageTransparency = 0.15, Size = UDim2.fromScale(1, 1), Parent = round })
	local over = Instance.new("Attachment")
	over.Position = v(0, 17, 0)
	over.Parent = r.disc
	local light = Instance.new("SpotLight")
	light.Face, light.Angle, light.Range, light.Brightness, light.Color, light.Shadows = Enum.NormalId.Bottom, 48, 26, 5, WARM, false
	light.Parent = over
	local top = point()
	top.CFrame = CFrame.new(JD.Lamp.Head)
	-- soft at its sides and as wide as its circle; it is gone where it meets the ground, so there is no cut edge
	r.lampRay = beam(top, r.lampEnd, false, WARM, NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(0.25, 0.8), NumberSequenceKeypoint.new(0.8, 0.88), NumberSequenceKeypoint.new(1, 1) }))
	r.lampRay.Texture, r.lampRay.TextureMode = "rbxassetid://127605629658602", Enum.TextureMode.Stretch -- (tools/jail_kit/ray_art.py)
	r.lampRay.Width0, r.lampRay.Width1 = 2.4, JD.Lamp.Radius * 2.3
	folder.Parent = workspace
	rig = r
end

local function drop()
	if rig then
		rig.folder:Destroy()
		rig = nil
	end
end

-- which cells are open (somebody's time in there is up): looked up five times a second
local cellOpen: { number } = { 0, 0, 0, 0 } -- 0 shut .. 1 open
local cellWant: { boolean } = {}
local lookedAt = 0
local function cells(t: number, dt: number)
	if os.clock() - lookedAt > 0.2 then
		lookedAt = os.clock()
		table.clear(cellWant)
		for _, p in Players:GetPlayers() do
			local i, at = p:GetAttribute("JailCell"), p:GetAttribute("CellOpen")
			if type(i) == "number" and type(at) == "number" and t >= at then
				cellWant[i] = true
			end
		end
	end
	for i = 1, #cellOpen do
		local to = if cellWant[i] then 1 else 0
		cellOpen[i] += math.clamp(to - cellOpen[i], -dt * 1.8, dt * 1.8)
	end
end

-- what you hear in there: a lock before a door slides, the truck's engine, its doors
local was: { [string]: boolean } = {}
local function edge(key: string, on: boolean): boolean
	local turned = was[key] ~= nil and was[key] ~= on
	was[key] = on
	return turned
end
local function hear(key: string, volume: number, speed: number, at: BasePart): Sound
	local s = Audio.play(key, volume, speed, at)
	s.RollOffMode, s.RollOffMinDistance, s.RollOffMaxDistance = Enum.RollOffMode.InverseTapered, 10, 120
	return s
end

local riding = false
local truckZ = JD.Truck.Yard
local engineAt = 0
local function move(t: number, dt: number, near: boolean)
	local r = rig :: Rig
	local officer = player:GetAttribute("Officer") ~= nil
	-- doors and gates
	cells(t, dt)
	for i, c in JD.Cells do
		local at = CFrame.new(c.door - v(0, 0, JD.DoorSlide * cellOpen[i])) * CFrame.Angles(0, math.rad(90), 0)
		put(r.doors[i], at)
		r.doorWalls[i].CFrame = F * CFrame.new(c.door - v(0, -4.5, JD.DoorSlide * cellOpen[i]))
		if edge("cell" .. i, cellOpen[i] > 0.01) and near then
			hear("HandClunk", 0.7, 0.8, r.doorWalls[i])
		end
	end
	for i, g in JD.Gates do
		local k = JD.gateOpen(i, t)
		put(r.gates[i], CFrame.new(g.at + g.slide * k))
		r.gateWalls[i].CFrame = F * CFrame.new(g.at + g.slide * k + v(0, 4.8, 0))
		r.gateWalls[i].CanCollide = not officer
		if (edge("gate" .. i, k > 0.01) or edge("gateEnd" .. i, k > 0.98)) and near then
			hear("HandClunk", 0.8, 0.6, r.gateWalls[i])
		end
	end
	local truck = JD.truck(t)
	put(r.yard, CFrame.new(74 - 25 * truck.gate, 0, 64.2))
	r.yardWall.CFrame = F * CFrame.new(74 - 25 * truck.gate, 6.2, 64.2)
	-- the truck; whoever stands in its box goes with it
	local root = myRoot()
	local p = if root then F:PointToObjectSpace(root.Position) else nil
	riding = root ~= nil and p ~= nil and truck.riding and JD.inTruck(p, truckZ, 0.3)
	if riding and root and truck.z ~= truckZ then
		root.CFrame = F * CFrame.new(0, 0, truck.z - truckZ) * F:Inverse() * root.CFrame
	end
	truckZ = truck.z
	if edge("truck", truck.moving) and near then
		if truck.moving then
			hear("EngineStart", 0.5, 0.75, r.truckBack)
		end
	end
	if truck.moving and near and os.clock() > engineAt then
		engineAt = os.clock() + 1
		local s = hear("Engine", 0.35, 0.62, r.truckBack) -- (a second at a time: it stops by itself)
		task.delay(1.1, s.Destroy, s)
	end
	if edge("leaves", truck.doors > 0.02) and near then
		hear("HandThud", 0.7, 0.7, r.truckBack)
	end
	local at = JD.truckFrame(truck.z)
	put(r.truck[1], at)
	put(r.leaves[1], at * CFrame.new(3.6, 2.1, 7.06) * CFrame.Angles(0, math.rad(125) * truck.doors, 0))
	put(r.leaves[2], at * CFrame.new(-3.6, 2.1, 7.06) * CFrame.Angles(0, math.rad(-125) * truck.doors, 0))
	local hard = riding or not truck.moving
	for _, w in r.truckWalls do
		w.part.CFrame = F * at * CFrame.new(w.at)
		w.part.CanCollide = hard
	end
	r.truckBack.CFrame = F * at * CFrame.new(0, 6, 7.2)
	r.truckBack.CanCollide = hard and truck.doors < 0.5
	-- the cameras and the lamp (their light on the floor is for the one who has to stay out of it, not for officers)
	local lit = near and player:GetAttribute("Lockup") ~= nil
	for _, e in r.eyes do
		local c = e.cam
		local a = JD.camAngle(c, t)
		local far = JD.camReach(c, a)
		local way, right = v(math.cos(a), 0, math.sin(a)), v(-math.sin(a), 0, math.cos(a))
		local pivot = CFrame.fromMatrix(c.at + v(math.cos(c.look), 0, math.sin(c.look)) * 1.5, right, Vector3.yAxis) * CFrame.Angles(math.rad(-22), 0, 0)
		put(e.head, pivot)
		put(e.eye, pivot)
		e.fan.Enabled, e.ray.Enabled = lit, lit
		if lit then
			local foot = v(c.at.X, c.floor + 0.12, c.at.Z)
			e.a.CFrame = CFrame.fromMatrix(foot + way * JD.Near, way, Vector3.yAxis)
			e.b.CFrame = CFrame.fromMatrix(foot + way * far, way, Vector3.yAxis)
			e.from.CFrame = pivot * CFrame.new(0, 0.3, -1.7)
			e.fan.Width0, e.fan.Width1 = JD.Near * c.wide * 2, far * c.wide * 2
			e.ray.Width0, e.ray.Width1 = 0.3, far * c.wide * 2
		end
	end
	local l = JD.lampAt(t)
	r.disc.CFrame = F * CFrame.new(l + v(0, 0.13, 0))
	r.lampEnd.CFrame = CFrame.new(l + v(0, 0.3, 0))
	local head = CFrame.lookAt(JD.Lamp.Head, l)
	put(r.lampHead[1], head)
	put(r.lampHead[2], head)
end

---------------------------------------------------------------------
-- The card, the signs over the ways out, the red edges
---------------------------------------------------------------------
local card: Frame? = nil
local timeText: TextLabel
local hintText: TextLabel
local bailText: TextLabel

local function buildCard(): Frame
	local at = if UI.isTouch then (Pack.mid(320)) else 0
	local c = Pack.scaled({ Name = "LockupCard", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, at, 0, 8), Size = UDim2.fromOffset(320, 66), Visible = false, Parent = UI.screen() }, if UI.isTouch then 1 else 1.7)
	local tile = Pack.piece("tile", 2.5, { Name = "Tile", Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = c })
	timeText = Pack.text("", 19, 0, { TextColor3 = Pack.WHITE, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(136, 24), ZIndex = 21, Parent = tile })
	hintText = Pack.text("", 12.5, 0, { FontFace = Pack.FONT_BOLD, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(12, 41), Size = UDim2.new(1, -24, 0, 18), ZIndex = 21, Parent = tile })
	local bailButton, word = Pack.button("green", "", 14, { Name = "Bail", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.fromOffset(160, 32), ZIndex = 21, Parent = tile })
	Pack.paint(bailButton, "green", 2.5)
	bailText = word
	local asking = false
	bailButton.Activated:Connect(function()
		if asking then
			return
		end
		asking = true
		local ok, res = pcall(function()
			return call:InvokeServer("bail")
		end)
		if ok and type(res) == "table" and res.ok then
			Audio.ui("Confirm")
		else
			Audio.ui("Error")
			UI.toast("Not enough cash", Theme.Warning)
		end
		task.wait(0.5)
		asking = false
	end)
	return c
end

-- the sign over a way out: a picture, a word, how far
type Sign = { gui: any, at: Attachment, word: any }
local signs: { [string]: Sign } = {}
local function sign(id: string, icon: string): Sign
	local s = signs[id]
	if not s then
		local a = Instance.new("Attachment")
		a.Parent = workspace.Terrain
		local w = if UI.isTouch then 30 else 46
		local g = Pack.new("BillboardGui", { Name = "JailSign", ResetOnSpawn = false, AlwaysOnTop = true, LightInfluence = 0, Adornee = a, Size = UDim2.fromOffset(w * 4, w * 1.7), Parent = player.PlayerGui })
		Pack.icon(icon, w * 0.9, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Parent = g })
		local t = Pack.text("", if UI.isTouch then 13 else 20, 1.5, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromScale(1, 0.42), Parent = g })
		s = { gui = g, at = a, word = t }
		signs[id] = s :: Sign
	end
	return s :: Sign
end
local function show(id: string, icon: string, at: Vector3?, word: string)
	if not at then
		if signs[id] then
			signs[id].gui.Enabled = false
		end
		return
	end
	local s = sign(id, icon)
	s.gui.Enabled = true
	s.at.WorldPosition = F:PointToWorldSpace(at)
	if s.word.Text ~= word then
		s.word.Text = word
	end
end
local function clearSigns()
	for id, s in signs do
		s.gui:Destroy()
		s.at:Destroy()
		signs[id] = nil
	end
end

local edges: any = nil
local function redEdges(on: boolean)
	if on and not edges then
		edges = Pack.new("Frame", { Name = "JailSeen", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 14, Parent = UI.screen() })
		for _, e in { { UDim2.fromScale(1, 0.3), UDim2.fromScale(0, 0), 90 }, { UDim2.fromScale(1, 0.3), UDim2.fromScale(0, 0.7), -90 }, { UDim2.fromScale(0.22, 1), UDim2.fromScale(0, 0), 0 }, { UDim2.fromScale(0.22, 1), UDim2.fromScale(0.78, 0), 180 } } do
			local f = Pack.new("Frame", { BackgroundColor3 = HOT, BorderSizePixel = 0, Size = e[1], Position = e[2], ZIndex = 14, Parent = edges })
			Pack.new("UIGradient", { Rotation = e[3], Transparency = NumberSequence.new(0.25, 1), Parent = f })
		end
	end
	if edges then
		edges.Visible = on
	end
end

-- what helps now, from where you stand
local function hint(zone: string, t: number): string
	local truck = JD.truck(t)
	if riding then
		return "Stay inside until the doors open"
	elseif zone == "cell" then
		local left = ((player:GetAttribute("CellOpen") :: number?) or 0) - t
		return if left > 0 then string.format("Your door opens in %d", math.ceil(left)) else "3 ways out: front door, roof, truck"
	elseif zone == "corridor" then
		return "3 ways out: front door, roof, truck"
	elseif zone == "hall" or zone == "desk" then
		return "Stay out of the camera's light"
	elseif zone == "yard" then
		return "Stay out of the lamp's circle"
	elseif zone == "roof" then
		return "Jump over to the garage roof"
	elseif zone == "garageroof" then
		return "Jump down and you are free"
	end
	return if truck.gate > 0.5 then "The gate is open: run" else "The way out is free"
end

local function refresh(zone: string, t: number)
	local free = player:GetAttribute("Lockup")
	if type(free) ~= "number" then
		inside = false
		if card then
			card.Visible = false
		end
		return
	end
	local c = card or buildCard()
	card = c
	local left = math.max(0, math.ceil(free - t))
	timeText.Text = string.format("OUT IN %d:%02d", left // 60, left % 60)
	hintText.Text = hint(zone, t)
	bailText.Text = "PAY BAIL " .. UI.formatCash((player:GetAttribute("Bail") :: number?) or 0)
	c.Visible = inside and not (UI.modalOpen or Pack.isUp())
end

local function ways(zone: string, t: number)
	local truck = JD.truck(t)
	local clear = card ~= nil and card.Visible and not riding
	local locked = zone == "cell" and t < ((player:GetAttribute("CellOpen") :: number?) or 0)
	if not clear or locked then
		for id in signs do
			show(id, "", nil, "")
		end
		return
	end
	local house = zone == "cell" or zone == "corridor" or zone == "yard"
	show("door", "out", if house then v(-26.5, 8, 99.4) elseif zone == "hall" then v(12.5, 8, 84.2) elseif zone == "desk" or zone == "lockers" then v(-12, 8, 56.5) else nil, "FRONT DOOR")
	show("roof", "up", if house then v(-13, 12, 142) elseif zone == "roof" then v(-49, 17, 97) elseif zone == "garageroof" then v(-72, 15, 59) else nil, "ROOF")
	local word = if truck.moving or truck.round > JD.Truck.Leave then string.format("BACK IN %d", math.ceil(if truck.round < JD.Truck.Home then JD.Truck.Home + 1 - truck.round else 1)) else string.format("TRUCK LEAVES IN %d", math.ceil(truck.left))
	show("truck", "parcel", if house then v(JD.Truck.X, 9, (if truck.moving then JD.Truck.Yard else truck.z) + 8) else nil, word)
end

---------------------------------------------------------------------
-- Every frame near the station
---------------------------------------------------------------------
local seenFor, hot, beeped = 0, false, 0
local function watched(t: number, dt: number, p: Vector3, zone: string)
	local seen = false
	local r = rig
	if zone == "yard" then
		seen = not riding and JD.lampSees(t, p, 0)
	end
	for i, c in JD.Cams do
		local on = zone ~= "yard" and JD.camSees(c, t, p, 0)
		seen = seen or on
		if r then
			local color = ColorSequence.new(if on then HOT else RED)
			r.eyes[i].fan.Color, r.eyes[i].ray.Color = color, color
		end
	end
	seenFor = if seen then seenFor + dt else 0
	if seen ~= hot then
		hot = seen
		redEdges(seen)
	end
	if seen and os.clock() - beeped > 0.18 then
		beeped = os.clock()
		Audio.play("HandBeep", 0.5, 1.5)
	end
end

local nextLook = 0
local nearNow = false
local function frame(dt: number)
	local t = now()
	if os.clock() > nextLook then
		nextLook = os.clock() + 0.25
		local cam = workspace.CurrentCamera
		local d = if cam then (cam.CFrame.Position - JD.Center).Magnitude else math.huge
		nearNow = d < LIGHTS
		if d < BUILD and not rig then
			build()
		elseif d > BUILD + 40 and rig then
			drop()
		end
		local root = myRoot()
		local zone = if root then JD.zone(F:PointToObjectSpace(root.Position)) else "out"
		if player:GetAttribute("Lockup") or (card and card.Visible) then
			refresh(zone, t)
			ways(zone, t)
		end
	end
	if rig then
		move(t, dt, nearNow)
		local root = myRoot()
		if inside and root and player:GetAttribute("Lockup") then
			local p = F:PointToObjectSpace(root.Position)
			watched(t, dt, p, JD.zone(p))
		elseif hot then
			hot = false
			redEdges(false)
		end
	end
end

---------------------------------------------------------------------
-- In and out
---------------------------------------------------------------------
local zoomBefore: number? = nil
local function closeCamera(on: boolean)
	if on and not zoomBefore then
		zoomBefore = player.CameraMaxZoomDistance
		player.CameraMaxZoomDistance = JD.Zoom
	elseif not on and zoomBefore then
		player.CameraMaxZoomDistance = zoomBefore :: number
		zoomBefore = nil
	end
end

-- the camera stays in the room with you (the game's own camera only stops at walls it can see, and ours are drawn by
-- meshes without collisions in front of unseen boxes: it went out through the cell's wall)
local walls = RaycastParams.new()
walls.FilterType = Enum.RaycastFilterType.Include
local function keepIn()
	local cam = workspace.CurrentCamera
	local root = myRoot()
	if not player:GetAttribute("Lockup") or not root or not cam or cam.CameraType ~= Enum.CameraType.Custom then
		return
	end
	if #walls.FilterDescendantsInstances == 0 then
		local map = Config.mapRoot()
		local s = map and map:FindFirstChild("PoliceStation")
		local list = {}
		for _, n in { "Solid", "Clear" } do
			table.insert(list, s and s:FindFirstChild(n))
		end
		walls.FilterDescendantsInstances = list
	end
	local head = root.Position + v(0, 1.5, 0)
	local way = cam.CFrame.Position - head
	local hit = way.Magnitude > 1 and workspace:Spherecast(head, 0.6, way, walls)
	if hit then
		cam.CFrame += way.Unit * (math.max(hit.Distance, 0.8) - way.Magnitude)
	end
end

-- the whole room is there: every piece of the inside came in (StationPlace writes how many: attribute Pieces), its meshes
-- are loaded, there is a floor under you and the cell's door hangs
local function complete(root: BasePart): boolean
	local map = Config.mapRoot()
	local s = map and map:FindFirstChild("PoliceStation")
	local room = s and s:FindFirstChild("Inside")
	local solid = s and s:FindFirstChild("Solid")
	if not room or not solid or not rig or #room:GetChildren() < ((room:GetAttribute("Pieces") :: number?) or 1) then
		return false
	end
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Include
	ray.FilterDescendantsInstances = { solid }
	return workspace:Raycast(root.Position, v(0, -8, 0), ray) ~= nil
end

-- arrested: the BUSTED banner over the street, then black, then on your feet in the cell
local entering = 0
local function enter()
	entering += 1
	local my = entering
	task.wait(1)
	UI.fade(true, 0.35)
	local deadline = os.clock() + 9
	local there, onFeet = false, false
	while not there and os.clock() < deadline and player:GetAttribute("Lockup") do
		task.wait(0.1)
		local root = myRoot()
		if root and JD.zone(F:PointToObjectSpace(root.Position)) == "cell" then
			if not onFeet then
				-- (first the camera to the cell: the room and the doors only come in near the camera)
				onFeet = true
				if Driving.isDriving() then
					Driving.park()
				end
				OnFoot.footMode()
				closeCamera(true)
			end
			there = complete(root)
		end
	end
	if my ~= entering or not player:GetAttribute("Lockup") then
		return
	end
	local map = Config.mapRoot()
	local s = map and map:FindFirstChild("PoliceStation")
	local room = s and s:FindFirstChild("Inside")
	if room then -- (the meshes themselves, at most 3 s)
		local loaded = false
		task.spawn(function()
			pcall(ContentProvider.PreloadAsync, ContentProvider, room:GetChildren())
			loaded = true
		end)
		local till = os.clock() + 3
		while not loaded and os.clock() < till do
			task.wait()
		end
	end
	if my ~= entering or not player:GetAttribute("Lockup") then
		return
	end
	if not onFeet then
		if Driving.isDriving() then
			Driving.park()
		end
		OnFoot.footMode()
		closeCamera(true)
	end
	inside = true
	Audio.play("HandClunk", 0.8, 0.55) -- (the cell's door behind you)
	UI.fade(false, 0.4)
end

local function onEvent(info: any)
	if type(info) ~= "table" then
		return
	end
	if info.kind == "free" then
		entering += 1
		inside = false
		clearSigns()
		redEdges(false)
		hot = false
		if info.how == "breakout" then
			UI.popup("YOU GOT OUT", 0, Theme.Money)
			Audio.play("RobAway", 0.6)
		end
		-- (Main.client's tryAttach puts you in the car and fades back in; this is only for when no car comes)
		UI.fade(true, 0.3)
		closeCamera(false)
		if info.how == "bail" then
			UI.toast("Bail paid: you're out", Theme.Money)
		elseif info.how == "time" then
			UI.toast("You're out: drive safe", Theme.Money)
		end
		task.delay(14, function()
			if not player:GetAttribute("Lockup") then
				UI.fade(false, 0.3)
			end
		end)
	elseif info.kind == "spotted" then
		UI.flash(HOT)
		Audio.play("RobCaught", 0.6)
		UI.toast("They saw you: back to your cell", Theme.Danger)
		UI.fade(true, 0.45)
		task.wait(0.45)
		UI.fade(false, 0.35)
	end
end

function JailClient.init()
	if not JD.On then
		return
	end
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	call = remotes:WaitForChild("CrimeCall", 20) :: RemoteFunction
	local event = remotes:WaitForChild("CrimeEvent", 20) :: RemoteEvent
	event.OnClientEvent:Connect(onEvent)
	player:GetAttributeChangedSignal("Lockup"):Connect(function()
		if player:GetAttribute("Lockup") then
			enter()
		else
			refresh("out", now())
			clearSigns()
		end
	end)
	-- (before the camera moves: in the truck you, the truck and the camera go together)
	RunService:BindToRenderStep("JailRig", Enum.RenderPriority.Input.Value + 1, frame)
	RunService:BindToRenderStep("JailCamera", Enum.RenderPriority.Camera.Value + 1, keepIn)
end

return JailClient
