--[[
	TruckClient (26 Dec 2026): the cash truck on this player's screen (server/CashTruck.lua; where it is: shared/TruckPath).
	A van of the traffic's own models in one dark colour with an amber lamp, built only when the camera is within 900 studs
	and only while it drives. Traffic keeps clear of it (client/Traffic reads the folder CashTruck). The bags on the road are
	this player's own.
	The lock on its back doors jumps left, right, middle (TruckPath.spot): a lane of light runs from it over the road, amber,
	green while your car is in it. (1 Jan 2027) No gun needed: HOOK ON from close behind (I: J opens the leaderboard, or the button on a phone), then stay
	close behind it: the cable pulls the doors open (the bar under the lock), twice as fast in the lane. The lane is seen by who is
	hooked on, or has a gun.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local T = require(Shared:WaitForChild("RobData")).Truck
local TruckPath = require(Shared:WaitForChild("TruckPath"))
local HolyPlaces = require(Shared:WaitForChild("HolyPlaces"))
local UI = require(script.Parent:WaitForChild("UI"))
local RobCards = require(script.Parent:WaitForChild("RobCards"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local GunsClient = require(script.Parent:WaitForChild("GunsClient"))
local TrafficBodies = require(script.Parent:WaitForChild("TrafficBodies"))

local TruckClient = {}

local player = Players.LocalPlayer
local SEE = 900
local PAINT = Color3.fromRGB(38, 64, 54)

local folder: Folder
local model: Model? = nil
local lamp: BasePart? = nil
local lane: { at: { Attachment }, beams: { Beam }, sign: any, lock: any, arrow: any }? = nil
local alarm: Sound? = nil

local function now(): number
	return workspace:GetServerTimeNow()
end

local function drop()
	if model then
		model:Destroy()
	end
	model, lamp, alarm = nil, nil, nil
end

---------------------------------------------------------------------
-- the lock and its lane
---------------------------------------------------------------------
local LANE = { 4, 34, 64, 94 } -- studs behind the truck: it bends with the road
local AMBER, GREEN = Color3.fromRGB(255, 178, 60), Color3.fromRGB(96, 255, 140)
local lastSpot: number? = nil
local side = 0 -- (it slides over, it doesn't blink)
local wasIn = false

local function clearLane()
	local l = lane
	if l then
		lane, lastSpot, wasIn = nil, nil, false
		for _, a in l.at do
			a:Destroy()
		end
		for _, b in l.beams do
			b:Destroy()
		end
		l.sign:Destroy()
	end
end

local function buildLane()
	local at, beams = {}, {}
	for i = 1, #LANE do
		local a = Instance.new("Attachment")
		a.Name = "CashLane"
		a.Parent = workspace.Terrain
		at[i] = a
	end
	for i = 1, #LANE - 1 do
		local b = Instance.new("Beam")
		b.Name = "CashLane"
		b.Texture = Pack.IDS.soft
		b.TextureMode = Enum.TextureMode.Stretch
		b.TextureLength, b.TextureSpeed = 0.34, -2.2 -- (soft spots of light that run to the doors)
		b.LightEmission, b.LightInfluence = 1, 0
		b.FaceCamera = false
		b.Segments = 1
		b.Width0, b.Width1 = T.SpotHalf * 2, T.SpotHalf * 2
		b.Transparency = NumberSequence.new(0.25)
		b.Attachment0, b.Attachment1 = at[i], at[i + 1]
		b.Parent = folder
		beams[i] = b
	end
	local w = if UI.isTouch then 46 else 76
	local sign = Pack.new("BillboardGui", { Name = "CashLock", ResetOnSpawn = false, AlwaysOnTop = true, LightInfluence = 0, Adornee = at[1], Size = UDim2.fromOffset(w * 2.4, w), StudsOffsetWorldSpace = Vector3.new(0, 3.4, 0), Parent = player.PlayerGui })
	local mid = { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = sign }
	local lock = Pack.icon("lock", w * 0.8, mid)
	local arrow = Pack.icon("left", w * 0.6, mid)
	-- how far the doors are open
	local bar, fill = Pack.bar({ Name = "Doors", Accent = "green", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(0.6, 0, 0, if UI.isTouch then 6 else 10), Parent = sign })
	bar.Visible = false
	lane = { at = at, beams = beams, sign = sign, lock = lock, arrow = arrow, bar = bar, fill = fill }
end

local function moveLane(t: number, dt: number)
	local me = if Driving.isDriving() then Driving.getRoot() else nil
	local pos, dir = TruckPath.now(t)
	local on = me ~= nil and pos ~= nil and (player:GetAttribute("HasGun") == true or player:GetAttribute("Hooked") == true) and not player:GetAttribute("Officer") and not workspace:GetAttribute("TruckOpen") and t > ((workspace:GetAttribute("TruckStart") :: number?) or math.huge)
	local back = if me and pos then (pos - me.Position):Dot(dir) else 0
	if not on or not me or not pos or back < 0 or (pos - me.Position).Magnitude > T.Range * 1.7 then
		clearLane()
		return
	end
	if not lane then
		buildLane()
	end
	local l = lane :: any
	local spot = TruckPath.spot(t)
	if spot ~= lastSpot then
		if lastSpot then
			Audio.play("RobLane", 0.6, 0.7)
		else
			side = spot
		end
		lastSpot = spot
	end
	side += (spot - side) * (1 - math.exp(-dt * 14))
	local offset = (side - spot) * T.SpotOff
	for i, a in l.at do
		local p, way = TruckPath.lane(t, LANE[i])
		if p then
			local right = way:Cross(Vector3.yAxis).Unit
			-- (flat on the road: a beam runs along its attachment's X axis, Y is its face)
			a.CFrame = CFrame.fromMatrix(p + right * offset + Vector3.new(0, 0.35, 0), -way, right:Cross(way))
		end
	end
	local far = player:GetAttribute("Hooked") == true and (pos - me.Position).Magnitude > T.Hook.Close
	local good = TruckPath.lined(t, me.Position) and not far
	-- (hooked: amber = it pulls, green = twice as fast, red = too far back or beside it, nothing happens)
	local color = if good then GREEN else AMBER
	if player:GetAttribute("Hooked") and (far or TruckPath.beside(t, me.Position) > T.Hook.Side) then
		color = Pack.RED
	end
	local open = 1 - ((workspace:GetAttribute("TruckDoors") :: number?) or 1)
	l.bar.Visible = open > 0
	l.fill.Size = UDim2.fromScale(open, 1)
	for _, b in l.beams do
		b.Color = ColorSequence.new(color)
	end
	if good and not wasIn then
		Audio.play("RobLaneIn", 0.7, 1.7)
	end
	wasIn = good
	l.lock.ImageColor3, l.arrow.ImageColor3 = color, color
	l.arrow.Visible = not good
	if not good then
		-- which way to steer
		local p, way = TruckPath.lane(t, back)
		local right = way:Cross(Vector3.yAxis).Unit
		local go = if p then (p - me.Position):Dot(right) else 0
		if far then
			Pack.setIcon(l.arrow, "up") -- (closer)
			l.arrow.Position = UDim2.fromScale(0.85, 0.5)
		else
			Pack.setIcon(l.arrow, if go > 0 then "right" else "left")
			l.arrow.Position = UDim2.fromScale(if go > 0 then 0.85 else 0.15, 0.5)
		end
	end
end

---------------------------------------------------------------------
-- the cable
---------------------------------------------------------------------
local hud: any = nil
local call: RemoteEvent
local function hookOn()
	if hud and hud.holder.Visible then
		call:FireServer()
	end
end

local function buildHook()
	local touch = UI.isTouch
	local holder = Pack.scaled({ Name = "TruckHook", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, if touch then -108 else -150), Size = UDim2.fromOffset(if touch then 150 else 250, if touch then 50 else 66), ZIndex = 3, Visible = false, Parent = UI.screen() })
	local b = Pack.button("green", if touch then "HOOK ON" else "I  HOOK ON", if touch then 19 else 30, { Name = "Hook", Size = UDim2.fromScale(1, 1), Parent = holder })
	b.Activated:Connect(hookOn)
	hud = { holder = holder }
end

local cable: any = nil
local function moveCable(t: number)
	local root = if Driving.isDriving() then Driving.getRoot() else nil
	local pos, dir, _, gone = TruckPath.now(t)
	local on = player:GetAttribute("Hooked") == true
	local near = false
	if root and pos and not on and gone > 0 and not workspace:GetAttribute("TruckOpen") and not player:GetAttribute("Officer") and not player:GetAttribute("Guide") and not HolyPlaces.at(pos) then
		local back = (pos - root.Position):Dot(dir)
		near = back > 6 and (pos - root.Position).Magnitude < T.Hook.Near
	end
	hud.holder.Visible = near and not UI.modalOpen and not UI.isGarageOpen()
	local m = model
	local from = m and m.PrimaryPart
	if on and root and from then
		if not cable then
			local a, b = Instance.new("Attachment"), Instance.new("Attachment")
			a.Parent, b.Parent = workspace.Terrain, workspace.Terrain
			local w = Instance.new("Beam")
			w.Name, w.Attachment0, w.Attachment1, w.FaceCamera, w.Segments = "TruckCable", a, b, true, 8
			w.Width0, w.Width1, w.LightInfluence = 0.28, 0.28, 1
			w.Transparency, w.Color = NumberSequence.new(0), ColorSequence.new(Color3.fromRGB(52, 56, 62))
			w.Parent = folder
			cable = { a = a, b = b, beam = w }
			Audio.play("TruckHook", 1)
			UI.toast("Stay close behind it: green light = twice as fast", Config.Theme.Money)
		end
		local good = TruckPath.lined(t, root.Position)
		cable.a.WorldPosition = from.CFrame:PointToWorldSpace(Vector3.new(TruckPath.spot(t) * 1.4, 0, from.Size.Z / 2 + 0.4))
		cable.b.WorldPosition = root.CFrame:PointToWorldSpace(Vector3.new(0, 0, -6.5))
		-- (tight while it pulls, hanging when he is beside the lane)
		cable.beam.CurveSize0, cable.beam.CurveSize1 = 0, 0
		cable.beam.Color = ColorSequence.new(if good then GREEN else Color3.fromRGB(52, 56, 62))
		local left = (workspace:GetAttribute("TruckDoors") :: number?) or 1
		if left < (cable.left or 1) - 0.19 then
			cable.left = left
			Audio.play("TruckStrain", 0.9)
		end
	elseif cable then
		cable.a:Destroy()
		cable.b:Destroy()
		cable.beam:Destroy()
		cable = nil
	end
end

local function build()
	local m = TrafficBodies.buildNamed("Traffic_C_" .. T.Id, Random.new(7)) or TrafficBodies.buildType("C", Random.new(7))
	if not m or not m.PrimaryPart then
		return
	end
	m.Name = "CashTruck"
	local root = m.PrimaryPart
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("TrafficPaint") then
			d.Color = PAINT
		end
	end
	local w, h, l = (m:GetAttribute("Width") :: number?) or 6, (m:GetAttribute("Height") :: number?) or 6, (m:GetAttribute("Length") :: number?) or 14.5
	-- CASH on its sides and its back
	local function words(size: Vector3, at: CFrame, face: Enum.NormalId)
		local p = Instance.new("Part")
		p.Name = "CashWords"
		p.Size = size
		p.Transparency = 1
		p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CastShadow = false, false, false, true, false
		p.CFrame = root.CFrame * at
		local g = Instance.new("SurfaceGui")
		g.Face = face
		g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		g.PixelsPerStud = 40
		g.LightInfluence = 0.4
		g.MaxDistance = 220
		local t = Pack.text("CASH", 40, 0, { TextColor3 = Color3.fromRGB(255, 214, 92), TextScaled = true, Parent = g })
		t:SetAttribute("NoTranslate", true)
		g.Parent = p
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1 = root, p
		weld.Parent = p
		p.Parent = m
	end
	words(Vector3.new(0.05, h * 0.24, l * 0.3), CFrame.new(w / 2 + 0.06, h * 0.02, l * 0.16), Enum.NormalId.Right)
	words(Vector3.new(0.05, h * 0.24, l * 0.3), CFrame.new(-w / 2 - 0.06, h * 0.02, l * 0.16), Enum.NormalId.Left)
	words(Vector3.new(w * 0.6, h * 0.2, 0.05), CFrame.new(0, -h * 0.08, l / 2 + 0.06), Enum.NormalId.Back)
	-- the amber lamp on the roof
	local p = Instance.new("Part")
	p.Name = "Lamp"
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(0.7, 1, 1)
	p.Color = Color3.fromRGB(255, 166, 40)
	p.Material = Enum.Material.Neon
	p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, true
	p.CFrame = root.CFrame * CFrame.new(0, h / 2 + 0.3, -l * 0.12) * CFrame.Angles(0, 0, math.rad(90))
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows = p.Color, 26, 3, false
	light.Parent = p
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1 = root, p
	weld.Parent = p
	p.Parent = m
	local s = Instance.new("Sound")
	s.SoundId = Config.Sounds.Alarm
	s.PlaybackRegionsEnabled, s.LoopRegion = true, NumberRange.new(1, 26) -- (the file ends in 8 s of silence)
	s.Looped, s.Volume = true, 0.6
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance, s.RollOffMaxDistance = 14, 320
	s.Parent = root
	model, lamp, alarm = m, p, s
	m.Parent = folder
end

---------------------------------------------------------------------
-- the bags
---------------------------------------------------------------------
type Bag = { model: any, sign: any, pos: Vector3, ends: number, born: number }
local bags: { [number]: Bag } = {}

local function clearBag(id: number)
	local b = bags[id]
	if b then
		bags[id] = nil
		b.model:Destroy()
		b.sign:Destroy()
	end
end

local function addBag(id: number, pos: Vector3, ends: number)
	local kit = ReplicatedStorage:FindFirstChild("GunKitClient")
	local template = kit and kit:FindFirstChild("Bag")
	local p: BasePart
	if template and template:IsA("BasePart") then
		p = template:Clone()
	else
		p = Instance.new("Part")
		p.Size = Vector3.new(2.4, 1.6, 1.6)
		p.Color = Color3.fromRGB(60, 92, 66)
	end
	p.Name = "CashBag"
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows = Color3.fromRGB(90, 255, 150), 14, 2.5, false
	light.Parent = p
	p.CFrame = CFrame.new(pos + Vector3.new(0, 2, 0))
	p.Parent = folder
	local size = if UI.isTouch then 30 else 44
	local sign = Pack.new("BillboardGui", { Name = "CashBagSign", ResetOnSpawn = false, AlwaysOnTop = true, LightInfluence = 0, Adornee = p, Size = UDim2.fromOffset(size, size), StudsOffsetWorldSpace = Vector3.new(0, 4, 0), Parent = player.PlayerGui })
	Pack.icon("coin", size * 0.85, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = sign })
	bags[id] = { model = p, sign = sign, pos = pos, ends = ends, born = os.clock() }
end

---------------------------------------------------------------------
local running: RBXScriptConnection? = nil
local function frame(dt: number)
	local t = now()
	moveLane(t, dt)
	moveCable(t)
	local pos, dir, speed = TruckPath.now(t)
	local m = model
	if m and m.PrimaryPart and pos then
		local h = (m:GetAttribute("Height") :: number?) or 6
		local up = Vector3.new(0, h / 2, 0)
		m.PrimaryPart.CFrame = CFrame.lookAt(pos + up, pos + up + dir)
		m.PrimaryPart.AssemblyLinearVelocity = dir * speed
		m:SetAttribute("LiveSpeed", speed)
		if lamp then
			local on = t % 0.8 < 0.4;
			(lamp:FindFirstChildOfClass("PointLight") :: PointLight).Enabled = on
			lamp.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end
	for id, b in bags do
		if t > b.ends then
			clearBag(id)
		else
			-- (out of the van in an arc, then it turns slowly over the road)
			local age = os.clock() - b.born
			local y = if age < 0.5 then 2 + math.sin(age / 0.5 * math.pi) * 3 else 2 + math.sin(age * 3) * 0.3
			b.model.CFrame = CFrame.new(b.pos + Vector3.new(0, y, 0)) * CFrame.Angles(0, age * 2, 0)
		end
	end
end

-- twice a second: is it near enough to be built, is there anything to move
local function look()
	local pos = TruckPath.now(now())
	local cam = workspace.CurrentCamera
	local near = pos ~= nil and cam ~= nil and (cam.CFrame.Position - pos).Magnitude < SEE
	if near and not model then
		build()
	elseif not near and model then
		drop()
	end
	if alarm then
		local open = workspace:GetAttribute("TruckOpen") ~= nil
		if open ~= alarm.IsPlaying then
			if open then
				alarm:Play()
			else
				alarm:Stop()
			end
		end
	end
	local busy = model ~= nil or next(bags) ~= nil
	if busy and not running then
		running = RunService.RenderStepped:Connect(frame)
	elseif not busy and running then
		running:Disconnect()
		running = nil
		clearLane()
		hud.holder.Visible = false
	end
end

local function onPush(m: any)
	if type(m) ~= "table" then
		return
	end
	if m.kind == "torn" then
		Audio.play("TruckTorn", 0.9)
		UI.toast("The cable tore: stay close behind it", Config.Theme.Warning)
	elseif m.kind == "open" then
		Audio.play("TruckDoorsOff", 1)
		UI.popup("DOORS OPEN", 0, Config.Theme.Money)
	elseif m.kind == "bag" and typeof(m.pos) == "Vector3" then
		addBag(m.id, m.pos, m.ends)
		look()
	elseif m.kind == "got" then
		clearBag(m.id)
		UI.gotLoot(tonumber(m.amount) or 0)
		Audio.cutUp(2, "CASH")
	end
end

function TruckClient.init()
	if not (Config.Robberies and Config.Robberies.Truck) or Config.activeMap() ~= "Yangon" then
		return
	end
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local push = remotes:WaitForChild("TruckPush", 40) :: RemoteEvent
	local back = remotes:WaitForChild("TruckCall", 40)
	if not push or not back then
		return
	end
	call = back :: RemoteEvent
	buildHook()
	UserInputService.InputBegan:Connect(function(input, busy)
		if not busy and input.KeyCode == Enum.KeyCode.I then
			hookOn()
		end
	end)
	folder = Instance.new("Folder")
	folder.Name = "CashTruck"
	folder.Parent = workspace
	push.OnClientEvent:Connect(onPush)
	local function mine(): boolean
		return not player:GetAttribute("Officer") and (player:GetAttribute("HasGun") == true or player:GetAttribute("Criminal") ~= nil)
	end
	-- what the gun aims at (client/GunsClient). From the car: ahead of you
	GunsClient.extra = function(inCar: boolean): any
		local m = model
		local root = m and m.PrimaryPart
		if not root or workspace:GetAttribute("TruckOpen") or now() < ((workspace:GetAttribute("TruckStart") :: number?) or math.huge) then
			return nil -- (while it waits nothing can hit it)
		end
		local me: BasePart? = if inCar then Driving.getRoot() else player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not me then
			return nil
		end
		local d = root.Position - me.Position
		if d.Magnitude > T.Range or (inCar and d.Unit:Dot(me.CFrame.LookVector) < 0.35) then
			return nil
		end
		return { pos = root.Position, radius = 6, key = "truck", part = root }
	end
	workspace:GetAttributeChangedSignal("TruckStart"):Connect(function()
		if workspace:GetAttribute("TruckStart") and mine() and not player:GetAttribute("Loot") then
			while RobCards.hands do -- (not over what his hands do)
				task.wait(0.5)
			end
			if not workspace:GetAttribute("TruckStart") or player:GetAttribute("Loot") then
				return
			end
			UI.toast("LIVE · Cash truck on Kabar Aye Pagoda Road: see the map", Color3.fromRGB(80, 255, 140))
		end
	end)
	task.spawn(function()
		while true do
			look()
			task.wait(0.5)
		end
	end)
end

return TruckClient
