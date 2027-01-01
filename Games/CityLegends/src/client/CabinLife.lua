--!strict
--[[
	CabinLife (1 Jan 2027): what lives in the cabin you look out of, as driver (view Interior) or passenger (client/SeatView):
	the bounce key (HopKey), the screens behind the front seats (RearScreens) and the line of light (the part Body_Cabin_Ambient):
	unlit by day, glowing at night, running through the colours while the car bounces.
]]
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
local Driving = require(script.Parent:WaitForChild("Driving"))
local HopKey = require(script.Parent:WaitForChild("HopKey"))
local RearScreens = require(script.Parent:WaitForChild("RearScreens"))
local SeatView = require(script.Parent:WaitForChild("SeatView"))

local CabinLife = {}
CabinLife.Violet, CabinLife.Off = Color3.fromRGB(150, 70, 255), Color3.fromRGB(96, 88, 108)
local lineCar: Model? = nil
local line: { BasePart } = {}
local glow: PointLight? = nil

function CabinLife.night(): number
	local h = Lighting.ClockTime
	return math.clamp(math.max(h - 17.2, 6.8 - h), 0, 1)
end

local function findLine(car: Model?)
	if lineCar == car and (not car or #line > 0) then
		return
	end
	lineCar, line = car, {}
	local old: { BasePart } = {} -- (the GLS has LampLife's strips too: one colour for both)
	if glow then
		glow.Parent:Destroy()
		glow = nil
	end
	local skin = if car then car:FindFirstChild("Skin") else nil
	for _, d in if skin then skin:GetDescendants() else {} do
		if d:IsA("BasePart") then
			local n = tostring(d:GetAttribute("SrcName") or d.Name)
			if n:find("Cabin_Ambient", 1, true) then
				table.insert(line, d)
			elseif n:find("LampFx_Ambient", 1, true) then
				table.insert(old, d)
			end
		end
	end
	if #line > 0 then
		table.move(old, 1, #old, #line + 1, line)
	end
	local root = if car then car.PrimaryPart else nil
	local mount = if car then car:GetAttribute("SteerMount") else nil
	if #line > 0 and root and typeof(mount) == "CFrame" then
		local at = Instance.new("Attachment")
		at.Name, at.Position = "AmbientGlow", Vector3.new(0, mount.Position.Y - 0.3, mount.Position.Z + 2.6) -- (low, between the front seats)
		at.Parent = root
		local l = Instance.new("PointLight")
		l.Range, l.Shadows, l.Brightness = 3, false, 0
		l.Parent = at
		glow = l
	end
end

local chosen = false -- (a colour picked on the rear armrest's tablet: seen by day too)
local function paint()
	local n = CabinLife.night()
	local hop = lineCar ~= nil and lineCar:GetAttribute("Hop") ~= nil
	local c = if hop then Color3.fromHSV(os.clock() * 0.35 % 1, 0.75, 1) else CabinLife.Off:Lerp(CabinLife.Violet, if chosen then 1 else math.max(n, 0.15))
	local lit = hop or chosen or n > 0.25
	for _, p in line do
		p.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.Color = c
	end
	if glow then
		glow.Color, glow.Brightness = c, if hop then 0.5 else 0.35 * n
	end
end

-- the car you sit in and look out of, and your seat (0 = the wheel)
function CabinLife.now(): (Model?, number)
	local seat = SeatView.check()
	if seat then
		local car = seat.Parent
		return if SeatView.on and car and car:IsA("Model") then car else nil, tonumber(seat.Name:match("%d+")) or 1
	end
	if Driving.isDriving() and Driving.cameraMode == "Interior" then
		local cars = workspace:FindFirstChild("PlayerCars")
		local car = if cars then cars:FindFirstChild(player.Name) else nil
		return if car and car:IsA("Model") then car else nil, 0
	end
	return nil, 0
end

function CabinLife.init()
	SeatView.init()
	RearScreens.onColor = function(c)
		CabinLife.Violet, chosen = c, true
	end
	task.spawn(HopKey.init)
	Driving.hopHang = HopKey.others
	local wait = 0
	RunService.Heartbeat:Connect(function(dt)
		wait -= dt
		if wait > 0 then
			return
		end
		wait = 0.1
		local car, seat = CabinLife.now()
		if car and not car:FindFirstChild("Skin") then
			car = nil
		end
		HopKey.show(car)
		RearScreens.show(car, seat)
		findLine(car)
		if car then
			paint()
		end
	end)
end

return CabinLife
