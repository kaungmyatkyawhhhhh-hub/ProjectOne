--[[
	TruckClient (26 Dec 2026): the cash truck on this player's screen (server/CashTruck.lua; where it is: shared/TruckPath).
	A van of the traffic's own models in one dark colour with an amber lamp, built only when the camera is within 900 studs
	and only while it drives. Traffic keeps clear of it (client/Traffic reads the folder CashTruck). The bags on the road are
	this player's own.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local T = require(Shared:WaitForChild("RobData")).Truck
local TruckPath = require(Shared:WaitForChild("TruckPath"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Minimap = require(script.Parent:WaitForChild("Minimap"))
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
local function frame()
	local t = now()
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
	end
end

local function onPush(m: any)
	if type(m) ~= "table" then
		return
	end
	if m.kind == "open" then
		Audio.play("Crash", 0.5, 1.2)
		UI.popup("DOORS OPEN", 0, Config.Theme.Money)
	elseif m.kind == "bag" and typeof(m.pos) == "Vector3" then
		addBag(m.id, m.pos, m.ends)
		look()
	elseif m.kind == "got" then
		clearBag(m.id)
		UI.popup("BAG", tonumber(m.amount) or 0, Config.Theme.Money)
		Audio.cutUp(2, "CASH")
	end
end

function TruckClient.init()
	if not (Config.Robberies and Config.Robberies.Truck and Config.Guns.On) or Config.activeMap() ~= "Yangon" then
		return
	end
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local push = remotes:WaitForChild("TruckPush", 40) :: RemoteEvent
	if not push then
		return
	end
	folder = Instance.new("Folder")
	folder.Name = "CashTruck"
	folder.Parent = workspace
	push.OnClientEvent:Connect(onPush)
	local function mine(): boolean
		return player:GetAttribute("HasGun") == true and not player:GetAttribute("Officer")
	end
	Minimap.truckAt = function(): Vector3?
		return if mine() and not workspace:GetAttribute("TruckOpen") then (TruckPath.now(now())) else nil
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
			UI.toast("LIVE · Cash truck on Kabar Aye Pagoda Road: green $ on the map", Color3.fromRGB(80, 255, 140))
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
