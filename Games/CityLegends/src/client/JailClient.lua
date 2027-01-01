--[[
	JailClient (26 Dec 2026; the judge is server/Jail.lua, the clocks and places shared/PrisonData.lua, or shared/JailData.lua
	while Config.BigPrison is false): the prison's moving things and the prison on your screen.
	  * for everybody near it: cell doors, gates, the supply truck, cameras with their light on the floor, the search lamps.
	    All from the server's clock, moved here: nothing goes over the network. Their solid boxes are this player's own. (1 Jan
	    2027) no gate and no truck moves before a player makes it move
	  * broke out: you stand outside on your own feet, the words, the bell, a sign over your car a few steps away
	  * arrested, or a robber by choice (attribute Lockup; no attribute Bail = by choice): the screen fades, you stand in a
	    cell; a card with the time, a hint and the bail button; a sign over the ways out that lead on from here; red edges
	    while a light is on you; in the truck's box you ride along
	  * the drain's lid, the fuse box, the cable and the blackout: client/PrisonBits.lua
]]

local ContentProvider = game:GetService("ContentProvider")
local MaterialService = game:GetService("MaterialService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local JD = require(Shared:WaitForChild(if Config.BigPrison then "PrisonData" else "JailData")) :: any
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local OnFoot = require(script.Parent:WaitForChild("OnFoot"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local TopRow = require(script.Parent:WaitForChild("TopRow"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay"))
local Minimap = require(script.Parent:WaitForChild("Minimap"))
local HandGames = require(script.Parent:WaitForChild("HandGames"))
local GoalLight = require(script.Parent:WaitForChild("GoalLight"))
local Bits = if JD.Grate then require(script.Parent:WaitForChild("PrisonBits")) :: any else nil

local Theme = Config.Theme
local player = Players.LocalPlayer
local v = Vector3.new
local F = JD.Frame

local JailClient = {}

local BUILD, LIGHTS = JD.Build, JD.Lit -- studs from its middle: its moving things are there, the lights on the floor show
local RED, HOT, WARM = Color3.fromRGB(255, 96, 60), Color3.fromRGB(255, 30, 24), Color3.fromRGB(255, 238, 196)

local RED_LIGHT, HOT_LIGHT = ColorSequence.new(RED), ColorSequence.new(HOT)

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
type Eye = { cam: any, head: Bit, eye: Bit, a: Attachment, b: Attachment, from: Attachment, fan: Beam, ray: Beam, awake: boolean, on: boolean, lit: boolean, there: boolean }
type Lamp = { l: any, head: { Bit }, disc: BasePart, pool: SurfaceGui, light: SpotLight, ray: Beam, foot: Attachment, on: boolean, there: boolean }
type Rig = {
	folder: Folder,
	doors: { Bit },
	doorWalls: { BasePart },
	gates: { Bit },
	nets: { [number]: Bit }, -- (the see-through net in a gate of wire: piece <name>Net)
	gateWalls: { BasePart },
	truck: Bit,
	leaves: { Bit },
	truckWalls: { { part: BasePart, at: Vector3 } },
	truckGone: number, -- how far it is gone, as drawn (0 there .. 1)
	truckBack: BasePart,
	eyes: { Eye },
	lamps: { Lamp },
}
local rig: Rig? = nil

-- a moving piece by its name, from the first kit that has it
local function find(name: string): BasePart?
	for _, k in JD.Kits do
		local kit = ReplicatedStorage:FindFirstChild(k)
		local p = kit and kit:FindFirstChild(name)
		if p then
			return p :: BasePart
		end
	end
	return nil
end

local missed: { [string]: boolean } = {}
local function bit(name: string, parent: Instance): Bit
	local p = find(name)
	if not p then -- (the way still works without its picture)
		if not missed[name] then
			missed[name] = true
			warn("[CityLegends] prison: no piece " .. name .. " in " .. table.concat(JD.Kits, ", "))
		end
		local e = Instance.new("Part")
		e.Name, e.Size, e.Transparency = name, v(0.1, 0.1, 0.1), 1
		e.Anchored, e.CanCollide, e.CanTouch, e.CanQuery, e.CastShadow = true, false, false, false, false
		e.Parent = parent
		return { part = e, off = CFrame.identity }
	end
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

-- where a door or gate was drawn last (0 shut .. 1 open): what stands still is not written again
local doorAt: { [number]: number } = {}
local gateAt: { [number]: number } = {}

local function build()
	if not find("CellDoor") then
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
		folder = folder, doors = {}, doorWalls = {}, gates = {}, nets = {}, gateWalls = {},
		truck = bit("Truck", folder), leaves = { bit("TruckDoorL", folder), bit("TruckDoorR", folder) },
		truckWalls = {}, truckGone = 0, truckBack = wall("TruckBack", v(7.2, 8, 0.4), folder),
		eyes = {}, lamps = {},
	}
	table.clear(doorAt)
	table.clear(gateAt)
	for i in JD.Cells do
		r.doors[i], r.doorWalls[i] = bit("CellDoor", folder), wall("CellDoor", v(5.3, 9, 0.4), folder)
	end
	for i, g in JD.Gates do
		r.gates[i], r.gateWalls[i] = bit(g.piece, folder), wall(g.id, g.wall, folder)
		if find(g.piece .. "Net") then
			r.nets[i] = bit(g.piece .. "Net", folder)
		end
	end
	-- the truck: floor, two sides, the front with the cab, the roof
	for _, w in { { v(7.2, 0.4, 13), v(0, 1.9, 0.5) }, { v(0.4, 8, 13), v(-3.5, 6, 0.5) }, { v(0.4, 8, 13), v(3.5, 6, 0.5) }, { v(7, 8, 6.4), v(0, 5, -9.1) }, { v(7.2, 0.3, 13), v(0, 10.1, 0.5) } } do
		table.insert(r.truckWalls, { part = wall("Truck", w[1], folder), at = w[2] })
	end
	for i, c in JD.Cams do
		local away = CFrame.fromMatrix(c.at, v(-math.sin(c.look), 0, math.cos(c.look)), Vector3.yAxis) -- (its back plate on the wall)
		put(bit("CamArm", folder), away * CFrame.new(0, 0, -JD.CamArm))
		local a, b, from = point(), point(), point()
		r.eyes[i] = {
			cam = c, head = bit("CamHead", folder), eye = bit("CamEye", folder), a = a, b = b, from = from,
			fan = beam(a, b, true, RED, NumberSequence.new(0.45, 0.72)),
			ray = beam(from, b, false, RED, NumberSequence.new(0.8, 0.96)),
			awake = true, on = true, lit = true, there = false,
		}
	end
	-- a lamp's circle on the ground: a real light over it and one soft round picture, wider than the circle because its rim is
	-- soft (tools/lamps/lamp_pool.py): what you see ends where the lamp sees you
	for i, l in JD.Lamps do
		local k = l.Radius / 9
		local disc = wall("LampCircle", v(l.Radius * 2.6, 0.05, l.Radius * 2.6), folder)
		disc.CanCollide = false
		local g = Pack.new("SurfaceGui", { Face = Enum.NormalId.Top, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 16, LightInfluence = 0, Brightness = 1.4, MaxDistance = 500, Parent = disc })
		Pack.new("ImageLabel", { BackgroundTransparency = 1, Image = "rbxassetid://83679450963874", ImageColor3 = WARM, ImageTransparency = 0.45, Size = UDim2.fromScale(1, 1), Parent = g })
		local over = Instance.new("Attachment")
		over.Position = v(0, 17 * k, 0)
		over.Parent = disc
		local light = Instance.new("SpotLight")
		light.Face, light.Angle, light.Range, light.Brightness, light.Color, light.Shadows = Enum.NormalId.Bottom, 48, 26 * k, 5, WARM, false
		light.Parent = over
		local top, foot = point(), point()
		top.CFrame = CFrame.new(l.Head)
		-- soft at its sides, as wide as its circle; quite gone at its very end, or the cut shows on the ground
		local ray = beam(top, foot, false, WARM, NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(0.25, 0.79), NumberSequenceKeypoint.new(0.8, 0.85), NumberSequenceKeypoint.new(1, 1) }))
		ray.Texture, ray.TextureMode = "rbxassetid://127605629658602", Enum.TextureMode.Stretch -- (tools/jail_kit/ray_art.py)
		ray.Width0, ray.Width1 = 2.4, l.Radius * 2.3
		r.lamps[i] = { l = l, head = { bit("LampHead", folder), bit("LampGlass", folder) }, disc = disc, pool = g, light = light, ray = ray, foot = foot, on = true, there = false }
	end
	if Bits then
		Bits.build({ folder = folder, bit = bit, put = put, wall = wall, call = call })
	end
	folder.Parent = workspace
	rig = r
end

local function drop()
	if rig then
		if Bits then
			Bits.drop()
		end
		rig.folder:Destroy()
		rig = nil
	end
end

-- which cells are open (somebody's time in there is up): looked up five times a second
local cellOpen: { number } = table.create(#JD.Cells, 0) -- 0 shut .. 1 open
local cellWant: { boolean } = {}
local lookedAt = 0
local function cells(t: number, dt: number)
	if os.clock() - lookedAt > 0.2 then
		lookedAt = os.clock()
		table.clear(cellWant)
		for _, p in Players:GetPlayers() do
			local i, at = p:GetAttribute("JailCell"), p:GetAttribute("CellOpen")
			if type(i) == "number" and type(at) == "number" and t >= at and (p ~= player or inside) then -- (yours waits until you see it)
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
	if not SoundPlay.has(key) then -- (the bank knows how far its own are heard)
		s.RollOffMode, s.RollOffMinDistance, s.RollOffMaxDistance = Enum.RollOffMode.InverseTapered, 10, 120
	end
	return s
end

local riding = false
local truckZ = JD.Truck.Yard
local engineAt = 0
local DOOR = CFrame.Angles(0, math.rad(JD.DoorTurn), 0)
local function move(t: number, dt: number, near: boolean)
	local r = rig :: Rig
	local officer = player:GetAttribute("Officer") ~= nil
	-- doors and gates
	cells(t, dt)
	for i, c in JD.Cells do
		local k = cellOpen[i]
		if k ~= doorAt[i] then
			doorAt[i] = k
			local at = CFrame.new(c.door + JD.DoorWay * (JD.DoorSlide * k)) * DOOR
			put(r.doors[i], at)
			r.doorWalls[i].CFrame = F * at * CFrame.new(0, 4.5, 0)
		end
		if edge("cell" .. i, k > 0.01) and near then
			hear(JD.CellGate, JD.CellTone[1], JD.CellTone[2], r.doorWalls[i])
		end
	end
	for i, g in JD.Gates do
		local k = JD.gateOpen(i, t)
		local w = r.gateWalls[i]
		if k ~= gateAt[i] then
			gateAt[i] = k
			local at = CFrame.new(g.at + g.slide * k) * CFrame.Angles(0, math.rad(g.turn or 0), 0)
			put(r.gates[i], at)
			if r.nets[i] then
				put(r.nets[i], at)
			end
			w.CFrame = F * at * CFrame.new(0, g.wall.Y / 2, 0)
		end
		local solid = (g.hard == true or not officer) and not (g.open and g.open > 0 and g.open < 1) -- (under a rusted water gate you crawl)
		if w.CanCollide ~= solid then
			w.CanCollide = solid
		end
		-- (it starts to move, it hits its stop)
		local a, b = edge("gate" .. i, k > 0.01), edge("gateEnd" .. i, k > 0.98)
		if (a or b) and near and not g.quiet then
			local starts = if a then k > 0.01 else k <= 0.98
			hear(if starts then JD.GateSound else JD.GateEnd, JD.GateTone[1], JD.GateTone[2], w)
		end
	end
	local truck = JD.truck(t)
	-- the truck; whoever stands in its box goes with it
	local root = myRoot()
	local p = if root then F:PointToObjectSpace(root.Position) else nil
	-- (a water gate hangs between the camera and you while you crawl on: you see through it)
	local eye = if p and p.Y < -4 and near then F:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position) else nil
	for i, g in JD.Gates do
		if g.open and g.open < 1 then
			local between = eye ~= nil and p ~= nil and (eye.X - g.at.X) * (p.X - g.at.X) < 0
			local see = if between then 0.75 else 0
			if r.gates[i].part.Transparency ~= see then
				r.gates[i].part.Transparency = see
			end
		end
	end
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
	put(r.truck, at)
	put(r.leaves[1], at * CFrame.new(3.6, 2.1, 7.06) * CFrame.Angles(0, math.rad(125) * truck.doors, 0))
	put(r.leaves[2], at * CFrame.new(-3.6, 2.1, 7.06) * CFrame.Angles(0, math.rad(-125) * truck.doors, 0))
	-- (it is gone from the road a little later, and one stands in the yard again)
	local gone = if truck.gone then math.min(1, (truck.round - JD.Truck.Gone) / 0.5) else 0
	if gone ~= r.truckGone then
		r.truckGone = gone
		for _, b in { r.truck, r.leaves[1], r.leaves[2] } do
			b.part.Transparency = gone
		end
	end
	local hard = riding or not (truck.moving or truck.gone)
	for _, w in r.truckWalls do
		w.part.CFrame = F * at * CFrame.new(w.at)
		w.part.CanCollide = hard
	end
	r.truckBack.CFrame = F * at * CFrame.new(0, 6, 7.2)
	r.truckBack.CanCollide = hard and truck.doors < 0.5
	-- the cameras and the lamps (their light on the floor is for the one who has to stay out of it, not for officers)
	local dark = JD.isDark ~= nil and JD.isDark(t)
	local lit = near and not dark and player:GetAttribute("Lockup") ~= nil
	for _, e in r.eyes do
		local on = lit and e.awake
		if on ~= e.on then
			e.on = on
			e.fan.Enabled, e.ray.Enabled = on, on
		end
		if e.there and (dark or not e.awake) then
			continue
		end
		e.there = true
		local c = e.cam
		local a = JD.camAngle(c, t)
		local way, right = v(math.cos(a), 0, math.sin(a)), v(-math.sin(a), 0, math.cos(a))
		local pivot = CFrame.fromMatrix(c.at + v(math.cos(c.look), 0, math.sin(c.look)) * JD.CamArm, right, Vector3.yAxis) * CFrame.Angles(math.rad(-22), 0, 0)
		put(e.head, pivot)
		put(e.eye, pivot)
		if on then
			local far = JD.camReach(c, a)
			local foot = v(c.at.X, c.floor + 0.12, c.at.Z)
			e.a.CFrame = CFrame.fromMatrix(foot + way * JD.Near, way, Vector3.yAxis)
			e.b.CFrame = CFrame.fromMatrix(foot + way * far, way, Vector3.yAxis)
			e.from.CFrame = pivot * CFrame.new(0, 0.3, -1.7)
			e.fan.Width0, e.fan.Width1 = JD.Near * c.wide * 2, far * c.wide * 2
			e.ray.Width0, e.ray.Width1 = 0.3, far * c.wide * 2
		end
	end
	for _, o in r.lamps do
		if o.on == dark then
			o.on = not dark
			o.pool.Enabled, o.light.Enabled, o.ray.Enabled = o.on, o.on, o.on
			o.head[2].part.Material = if dark then Enum.Material.SmoothPlastic else Enum.Material.Neon
		end
		if not dark or not o.there then
			o.there = true
			local l = o.l.at(t) + v(0, o.l.floor, 0)
			o.disc.CFrame = F * CFrame.new(l + v(0, 0.13, 0))
			o.foot.CFrame = CFrame.new(l + v(0, 0.3, 0))
			local head = CFrame.lookAt(o.l.Head, l)
			put(o.head[1], head)
			put(o.head[2], head)
		end
	end
	if edge("dark", dark) then
		for _, e in r.eyes do -- (the red point in each camera)
			e.eye.part.Material = if dark then Enum.Material.SmoothPlastic else Enum.Material.Neon
		end
	end
end

-- phones: a camera far from you stands still (asked four times a second)
local function wake(from: Vector3)
	for _, e in (rig :: Rig).eyes do
		e.awake = JD.EyesNear == nil or (from - e.cam.at).Magnitude < JD.EyesNear
	end
end

---------------------------------------------------------------------
-- The card, the signs over the ways out, the red edges
---------------------------------------------------------------------
local card: Frame? = nil
local timeText: TextLabel
local hintText: TextLabel
local bailText: TextLabel
local bailButton: any

local function buildCard(): Frame
	local at = if UI.isTouch then (Pack.mid(320)) else 0
	local c = Pack.scaled({ Name = "LockupCard", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, at, 0, 8), Size = UDim2.fromOffset(320, 66), Visible = false, Parent = UI.screen() }, if UI.isTouch then 1 else 1.7)
	TopRow.add("Lockup", c)
	local tile = Pack.piece("tile", 2.5, { Name = "Tile", Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = c })
	timeText = Pack.text("", 19, 0, { TextColor3 = Pack.WHITE, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(136, 24), ZIndex = 21, Parent = tile })
	hintText = Pack.text("", 12.5, 0, { FontFace = Pack.FONT_BOLD, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(12, 41), Size = UDim2.new(1, -24, 0, 18), ZIndex = 21, Parent = tile })
	local b, word = Pack.button("green", "", 14, { Name = "Bail", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.fromOffset(160, 32), ZIndex = 21, Parent = tile })
	Pack.paint(b, "green", 2.5)
	bailButton, bailText = b, word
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
type Sign = { gui: any, at: Attachment, word: any, icon: string }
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
		s = { gui = g, at = a, word = t, icon = icon }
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
-- (27 Dec, first real Play: out of his cell the CABLE sign hung 30 studs to the right, outside the picture) no sign to be seen:
-- its word and an arrow stand near the edge of the screen, on its side. Several: the nearest one
local outTill = 0 -- (just broke out: the sign over your car stays until then; 0 = no)
local pointer: any, pointerWord: any, pointerArrow: any, pointerOf = nil, nil, nil, ""
local function point()
	local cam, root = workspace.CurrentCamera, myRoot()
	local best: string?, far = nil, math.huge
	if cam and root and (outTill > 0 or card and card.Visible) then
		local size = cam.ViewportSize
		for id, s in signs do
			if s.gui.Enabled then
				local at = cam:WorldToViewportPoint(s.at.WorldPosition)
				if at.Z > 0 and at.X > size.X * 0.04 and at.X < size.X * 0.96 and at.Y > size.Y * 0.04 and at.Y < size.Y * 0.96 then
					best = nil
					break
				end
				local d = (s.at.WorldPosition - root.Position).Magnitude
				if d < far then
					best, far = id, d
				end
			end
		end
	end
	if not best then
		if pointer then
			pointer.Visible = false
		end
		return
	end
	if not pointer then
		local w = if UI.isTouch then 40 else 58
		pointer = Pack.new("Frame", { Name = "JailPointer", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(w * 3.6, w * 2.6), Visible = false, Parent = UI.screen() })
		pointerArrow = Pack.icon("up", w, { Name = "Arrow", ImageColor3 = GoalLight.COLOR, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = pointer })
	end
	local s = signs[best]
	-- (the sign's word, not its picture: the cable's picture is an arrow too, and two arrows say nothing)
	if pointerOf ~= s.word.Text then
		pointerOf = s.word.Text
		if pointerWord then
			pointerWord:Destroy()
		end
		pointerWord = Pack.text(pointerOf, if UI.isTouch then 17 else 25, 2, { Name = "Word", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 0.3), Parent = pointer })
	end
	local x, y = JailClient.edge(cam.CFrame:PointToObjectSpace(s.at.WorldPosition))
	pointer.Position = UDim2.fromScale(0.5 + x * 0.33, 0.54 + y * 0.26) -- (clear of the thumbs, the card and the map)
	pointerArrow.Position = UDim2.fromScale(0.5 + x * 0.42, 0.5 + y * 0.42)
	pointerArrow.Rotation = math.deg(math.atan2(x, -y))
	pointer.Visible = true
end
-- which way on the screen something outside the picture is (rel: seen from the camera): right and down, length 1.
-- Behind you = down; a sign above or below you counts little: you turn, you don't look up
function JailClient.edge(rel: Vector3): (number, number)
	local x, y = rel.X, if rel.Z > 0 then rel.Z * 0.6 else -rel.Y * 0.4
	local n = math.sqrt(x * x + y * y)
	if n < 1e-3 then
		return 0, 1
	end
	return x / n, y / n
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

-- outside, on your feet: the way to your own car (its sign goes when you sit in it)
local function toCar(t: number)
	if outTill == 0 then
		return
	end
	local cars = workspace:FindFirstChild("PlayerCars")
	local car = cars and cars:FindFirstChild(player.Name)
	if t > outTill or player:GetAttribute("Lockup") or player:GetAttribute("PickCar") or Driving.isDriving() then
		outTill = 0
		UI.setBreakout(false)
		show("car", "cars", nil, "")
	elseif car and car:IsA("Model") then
		show("car", "cars", F:PointToObjectSpace(car:GetPivot().Position) + v(0, 7, 0), "YOUR CAR")
	end
end

local function onCable(): boolean
	return Bits ~= nil and Bits.riding()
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
	local bail = player:GetAttribute("Bail")
	if type(bail) == "number" then
		local left = math.max(0, math.ceil(free - t))
		timeText.Text = string.format("OUT IN %d:%02d", left // 60, left % 60)
		bailText.Text = "PAY BAIL " .. UI.formatCash(bail)
	else -- (he is here to get out: no clock, no bail)
		timeText.Text = "BREAK OUT"
	end
	bailButton.Visible = bail ~= nil
	hintText.Text = JD.hint(zone, t, riding, ((player:GetAttribute("CellOpen") :: number?) or 0) - t, player:GetAttribute("JailFirst") == true, ((player:GetAttribute("PrisonAlarm") :: number?) or 0) - t)
	c.Visible = inside and not (UI.modalOpen or Pack.isUp() or HandGames.isUp() or onCable())
end

local function ways(zone: string, t: number)
	local clear = card ~= nil and card.Visible and not riding
	local locked = zone == "cell" and t < ((player:GetAttribute("CellOpen") :: number?) or 0)
	if clear and not locked then
		JD.signs(zone, t, show, player:GetAttribute("JailFirst") == true)
	else
		for id in signs do
			show(id, "", nil, "")
		end
	end
end

---------------------------------------------------------------------
-- Every frame near the station
---------------------------------------------------------------------
local hot, beeped, hotFor = false, 0, 0
local function watched(t: number, dt: number, p: Vector3, zone: string)
	local kind, which = nil :: string?, 0
	if not onCable() then
		kind, which = JD.lit(t, p, zone, 0)
	end
	local seen = kind ~= nil and not (riding and kind == "lamp")
	for i, e in (rig :: Rig).eyes do
		local on = kind == "cam" and i == which
		if on ~= e.lit then
			e.lit = on
			e.fan.Color, e.ray.Color = if on then HOT_LIGHT else RED_LIGHT, if on then HOT_LIGHT else RED_LIGHT
		end
	end
	if seen ~= hot then
		hot = seen
		redEdges(seen)
	end
	-- (faster and higher until the alarm goes)
	hotFor = if seen then hotFor + dt else math.max(0, hotFor - dt / 2)
	if seen and os.clock() - beeped > (if JD.AlarmSeconds then 0.26 - 0.16 * math.min(1, hotFor / JD.SeenSeconds) else 0.18) then
		beeped = os.clock()
		Audio.play("HandBeep", 0.5, 1.3 + 0.4 * math.min(1, hotFor / JD.SeenSeconds))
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
		if rig and cam then
			wake(F:PointToObjectSpace(cam.CFrame.Position))
		end
		local root = myRoot()
		local zone = if root then JD.zone(F:PointToObjectSpace(root.Position)) else "out"
		if player:GetAttribute("Lockup") or (card and card.Visible) then
			refresh(zone, t)
			ways(zone, t)
		end
		toCar(t)
	end
	if rig then
		move(t, dt, nearNow)
		local root = myRoot()
		local p = if root then F:PointToObjectSpace(root.Position) else nil
		local zone = if p then JD.zone(p) else "out"
		local locked = inside and player:GetAttribute("Lockup") ~= nil
		if locked and p then
			watched(t, dt, p, zone)
		elseif hot then
			hot = false
			redEdges(false)
		end
		if Bits then
			Bits.frame(t, dt, nearNow, p, zone, locked)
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
	if pointer or next(signs) then
		point()
	end
	if not player:GetAttribute("Lockup") or not root or not cam or cam.CameraType ~= Enum.CameraType.Custom then
		return
	end
	if #walls.FilterDescendantsInstances == 0 then
		local map = Config.mapRoot()
		local s = map and map:FindFirstChild(JD.Model)
		local list = {}
		for _, n in { "Solid", "Clear" } do
			table.insert(list, s and s:FindFirstChild(n))
		end
		walls.FilterDescendantsInstances = list
	end
	local head = root.Position + v(0, 1.5, 0)
	local way = cam.CFrame.Position - head
	-- (a camera far away is on its way to you: a cast over 1,024 studs is an error, every frame)
	local far = way.Magnitude
	local hit = far > 1 and far < 200 and workspace:Spherecast(head, 0.6, way, walls)
	if hit then
		cam.CFrame += way.Unit * (math.max(hit.Distance, 0.8) - way.Magnitude)
	end
end

-- the whole room is there: every piece of the inside came in (PrisonPlace, StationPlace write how many: attribute Pieces), its meshes
-- are loaded, there is a floor under you and the cell's door hangs
local function complete(root: BasePart): boolean
	local map = Config.mapRoot()
	local s = map and map:FindFirstChild(JD.Model)
	local room = s and s:FindFirstChild(JD.Room)
	local solid = s and s:FindFirstChild("Solid")
	if not room or not solid or not rig or #room:GetChildren() < ((room:GetAttribute("Pieces") :: number?) or 1) then
		return false
	end
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Include
	ray.FilterDescendantsInstances = { solid }
	return workspace:Raycast(root.Position, v(0, -8, 0), ray) ~= nil
end

-- its meshes and the pictures of its materials
local function things(room: Instance): { Instance }
	local list, seen = {}, {}
	for _, d in room:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(list, d)
			local name = d.MaterialVariant
			if name ~= "" and not seen[name] then
				seen[name] = true
				local variant = MaterialService:FindFirstChild(name, true)
				if variant then
					table.insert(list, variant)
				end
			end
		end
	end
	return list
end

-- arrested: the BUSTED banner over the street, then black, then on your feet in the cell
local entering = 0
local function enter()
	entering += 1
	local my = entering
	if player:GetAttribute("Bail") ~= nil then -- (arrested; a robber by choice goes straight in)
		task.wait(1)
	end
	UI.fade(true, 0.35)
	local since = os.clock()
	local deadline = since + 9
	local there, onFeet = false, false
	while not there and os.clock() < deadline and player:GetAttribute("Lockup") do
		task.wait(0.1)
		local root = myRoot()
		if not root and os.clock() < since + 34 then
			deadline = os.clock() + 9 -- (a slow line: his avatar isn't here yet)
		end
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
	local s = map and map:FindFirstChild(JD.Model)
	local room = s and s:FindFirstChild(JD.Room)
	if room then -- (its meshes and materials, at most 3 s)
		local loaded = false
		task.spawn(function()
			pcall(ContentProvider.PreloadAsync, ContentProvider, things(room))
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
	Audio.play(JD.CellGate, JD.CellTone[1] * 1.15, JD.CellTone[2] * 0.7) -- (the cell's door behind you)
	UI.fade(false, 0.4)
end

-- (27 Dec) a new player reads the language page meanwhile: his cell comes in, so the first look is the finished cell
local asked = false
function JailClient.getReady()
	if asked or not JD.On or not JD.Grate then
		return
	end
	asked = true
	task.spawn(function()
		pcall(player.RequestStreamAroundAsync, player, F:PointToWorldSpace(JD.Cells[1].stand), 8)
		local map = Config.mapRoot()
		local s = map and map:FindFirstChild(JD.Model)
		if s then
			pcall(ContentProvider.PreloadAsync, ContentProvider, things(s))
		end
	end)
end

local function onEvent(info: any)
	if type(info) ~= "table" then
		return
	end
	if info.kind == "free" then
		entering += 1
		inside = false
		if Bits then
			Bits.stop()
		end
		clearSigns()
		redEdges(false)
		hot = false
		if info.how == "breakout" then
			if not info.hunted then -- (else the banner: YOU BROKE OUT, and the stars)
				UI.popup("YOU ARE FREE", 0, Theme.Money)
			end
			Audio.play(JD.OutSound, if JD.Grate then 1 else 0.6)
			-- (no black screen: you stand outside, your car a few steps away)
			outTill = now() + 40
			UI.setBreakout(true)
			closeCamera(false)
			return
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
		if Bits then
			Bits.stop()
		end
		UI.flash(HOT)
		Audio.play(JD.SeenSound, 0.6)
		UI.toast("They saw you: back to your cell", Theme.Danger)
		UI.fade(true, 0.45)
		task.wait(0.45)
		UI.fade(false, 0.35)
	elseif info.kind == "alarm" then -- (in the light too long)
		UI.flash(HOT)
		Audio.play(JD.SeenSound, 0.6)
	elseif info.kind == "prisonalarm" then -- (for the police)
		UI.toast("ALARM in the prison", Theme.Danger)
		if not SoundPlay.play("Spotted", 1) then
			Audio.play("CameraFlash", 0.4)
		end
	elseif info.kind == "cardgone" then -- (for the police player who lost it)
		UI.toast("A prisoner took your key card", Theme.Danger)
		Audio.play("Keys", 0.8)
	elseif info.kind == "breakout" then -- (for the police: somebody got out, and where)
		local way = JD.WayNames and JD.WayNames[info.way]
		UI.toast(if way then "BREAKOUT: " .. tostring(info.name) .. " (" .. way .. ")" else "BREAKOUT: " .. tostring(info.name), Theme.Danger)
		if not SoundPlay.play("Spotted", 1) then -- (the police radio)
			Audio.play("CameraFlash", 0.4)
		end
		if typeof(info.pos) == "Vector3" then
			Minimap.setWaypoint(info.pos, true)
		end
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
	local locked = false
	player:GetAttributeChangedSignal("Lockup"):Connect(function()
		if player:GetAttribute("Lockup") then
			if not locked then -- (a new time for the same stay is no second way in)
				locked = true
				enter()
			end
		else
			locked = false
			refresh("out", now())
			clearSigns()
		end
	end)
	-- a first visit begins in the cell: only the way out is on the screen (no cars, jobs, shop, money or level yet)
	local function first()
		UI.setFirstCell(player:GetAttribute("JailFirst") == true)
	end
	player:GetAttributeChangedSignal("JailFirst"):Connect(first)
	first()
	-- (before the camera moves: in the truck you, the truck and the camera go together)
	if Bits then
		Bits.gotCard = function()
			UI.toast("KEY CARD: the gates open for you", Theme.Money)
		end
	end
	RunService:BindToRenderStep("JailRig", Enum.RenderPriority.Input.Value + 1, frame)
	RunService:BindToRenderStep("JailCamera", Enum.RenderPriority.Camera.Value + 1, keepIn)
end

return JailClient
