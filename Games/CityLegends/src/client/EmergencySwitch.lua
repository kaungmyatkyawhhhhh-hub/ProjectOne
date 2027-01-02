--!strict
--[[
	EmergencySwitch (client, 2 Jan 2027, owner: "they can have a button inside the interior that can open up the emergency lights"): the
	red switch on the dash of a patrol car or a fire car. Press it in the driver's view (mouse or finger), or the key U anywhere; a phone
	outside the cabin has the small sign beside the radio's. The server flips it (JobCall "lights"), client/Police and client/FireLights show
	it to everybody. New team cars bring their own part EmergencyButton; for the others the switch is built at SPOTS (car's root frame).
]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local JobRules = require(Shared:WaitForChild("JobRules")) :: any
local Ask = require(script.Parent:WaitForChild("Ask")) :: any
local Audio = require(script.Parent:WaitForChild("Audio")) :: any
local Driving = require(script.Parent:WaitForChild("Driving")) :: any
local UI = require(script.Parent:WaitForChild("UI")) :: any

local Switch = {}
local player = Players.LocalPlayer
local KEY = Enum.KeyCode.U
local REACH = 0.34 -- studs: a finger is thicker than the switch
-- (measured in the driver's view on 2 Jan 2027: the point on the dash and its slope, by a ray from his eye)
local SPOTS: { [string]: CFrame } = {
	fire_pumper = CFrame.new(-0.258, 0.602, -6.694, 1, 0, 0, 0, 0.9543, -0.2988, 0, 0.2988, 0.9543),
	fire_rescue = CFrame.new(-0.021, 0.78, -2.848, 1, 0, 0, 0, 0.9933, -0.1152, 0, 0.1152, 0.9933),
	fire_ladder = CFrame.new(-0.28, 1.046, -8.591, 1, 0, 0, 0, 0.8055, -0.5926, 0, 0.5926, 0.8055),
	toyoka_chaser = CFrame.new(0.199, 0.549, -1.901, 0.9995, -0.0327, 0, 0.0315, 0.9652, -0.2596, 0.0085, 0.2595, 0.9657),
}
Switch.SPOTS = SPOTS
local ON, OFF = Color3.fromRGB(255, 52, 40), Color3.fromRGB(120, 16, 14)

local call: RemoteFunction? = nil
local pressedAt = 0

-- the emergency car he drives now
local function mine(): Model?
	local car = if Driving.isDriving() then Driving.getModel() else nil
	return if car and JobRules.BEACONS[car:GetAttribute("JobCar") :: any] then car else nil
end

local function build(car: Model): BasePart?
	local root, skin = car.PrimaryPart, car:FindFirstChild("Skin")
	local spot = SPOTS[tostring(car:GetAttribute("CarId"))]
	if not root or not skin or not spot then
		return nil
	end
	local function piece(size: Vector3, at: CFrame, color: Color3, name: string): Part
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color, p.Material = name, size, color, Enum.Material.SmoothPlastic
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless, p.Anchored = false, false, false, false, true, false
		p.CFrame = root.CFrame * at
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = root, p, p
		p.Parent = skin
		return p
	end
	piece(Vector3.new(0.3, 0.05, 0.2), spot, Color3.fromRGB(22, 23, 26), "EmergencyPlate")
	return piece(Vector3.new(0.2, 0.06, 0.12), spot * CFrame.new(0, 0.05, 0), OFF, "EmergencyButton")
end

local function button(car: Model): BasePart?
	local b = car:FindFirstChild("EmergencyButton", true)
	return if b and b:IsA("BasePart") then b else build(car)
end

function Switch.press(): boolean
	local car = mine()
	if not car or os.clock() - pressedAt < 0.3 then
		return false
	end
	pressedAt = os.clock()
	Audio.play("HopKey", 0.8)
	task.spawn(Ask.any, call, "lights")
	return true
end

function Switch.init()
	call = Ask.remote("JobCall") :: RemoteFunction?
	if not call then
		return
	end
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or UI.modalOpen or UI.isGarageOpen() then
			return
		end
		if input.KeyCode == KEY then
			Switch.press()
		elseif (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and player:GetAttribute("DriverView") then
			local car = mine()
			local b = car and button(car)
			if b then
				local ray = workspace.CurrentCamera:ScreenPointToRay(input.Position.X, input.Position.Y)
				local to = b.Position - ray.Origin
				local along = to:Dot(ray.Direction)
				if along > 0 and along < 9 and (to - ray.Direction * along).Magnitude < REACH then
					Switch.press()
				end
			end
		end
	end)
	-- the switch glows while the lights are on; the phone's sign is there only in an emergency car
	UI.onSiren = Switch.press
	local since = 0
	RunService.Heartbeat:Connect(function(dt)
		since += dt
		if since < 0.2 then
			return
		end
		since = 0
		local car = mine()
		local lights = false
		if car then
			lights = JobRules.beacons(car)
			local b = button(car)
			if b then
				b.Color = if lights then ON else OFF
				b.Material = if lights then Enum.Material.Neon else Enum.Material.SmoothPlastic
			end
		end
		UI.emergencyCar = car ~= nil
		if UI.setSiren then
			UI.setSiren(car ~= nil, lights)
		end
	end)
end

return Switch
