--!strict
--[[
	SeatView (1 Jan 2027): sitting in another player's car you see out of your own seat's eyes (shared/CabinSeats).
	Look round: right mouse button and drag, one finger and drag, the right stick. V (or the pad's Y): the old view from behind.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = game:GetService("Players").LocalPlayer

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local CabinSeats = require(Shared:WaitForChild("CabinSeats"))

local SeatView = {}
SeatView.on = false -- the view out of the seat is up
local FOV, UP, DOWN, SIDE = 60, math.rad(50), math.rad(-60), math.rad(150)
local STEP = "CityLegendsSeatView"
local seat: BasePart? = nil
local inside = true
local yaw, pitch = 0, 0
local finger: InputObject? = nil
local fovWas = 70
local stick = Vector2.zero

-- the passenger seat you are in (made by server/OnFoot)
function SeatView.seat(): BasePart?
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local s = if humanoid then humanoid.SeatPart else nil
	return if s and s.Name:match("^RideSeat%d") then s else nil
end

-- the eye of seat i, in the root's space
function SeatView.eye(car: Model, i: number): Vector3
	local eye = car:GetAttribute("Eye")
	local mount = car:GetAttribute("SteerMount")
	local id = car:GetAttribute("CarId")
	return CabinSeats.eyeAt(if type(id) == "string" then Cars.modelOf(id) else "", i, if typeof(eye) == "Vector3" then eye else Vector3.new(-1.2, 1.4, 0), if typeof(mount) == "CFrame" then mount.Position else nil)
end

local function hideMe()
	local character = player.Character
	for _, d in if character then character:GetDescendants() else {} do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = 1
		end
	end
end

local function frame(dt: number)
	local s = seat
	local car = if s then s.Parent else nil
	local camera = workspace.CurrentCamera
	local root = if car and car:IsA("Model") then car.PrimaryPart else nil
	if not (s and car and root and camera) then
		return
	end
	yaw = math.clamp(yaw - stick.X * 2.4 * dt, -SIDE, SIDE)
	pitch = math.clamp(pitch + stick.Y * 1.8 * dt, DOWN, UP)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = FOV
	camera.CFrame = root.CFrame * CFrame.new(SeatView.eye(car :: Model, tonumber(s.Name:match("%d+")) or 1)) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)
	hideMe()
end

local function set(on: boolean)
	if SeatView.on == on then
		return
	end
	SeatView.on = on
	local camera = workspace.CurrentCamera
	if on then
		fovWas = camera.FieldOfView
		yaw, pitch, finger = 0, math.rad(-8), nil
		RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 2, frame)
		return
	end
	RunService:UnbindFromRenderStep(STEP)
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	camera.FieldOfView = fovWas
	if camera.CameraType == Enum.CameraType.Scriptable then
		camera.CameraType = Enum.CameraType.Custom
	end
	local character = player.Character
	for _, d in if character then character:GetDescendants() else {} do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = 0
		end
	end
end

-- called a few times a second (client/CabinLife): sat down, got out
function SeatView.check(): BasePart?
	local s = SeatView.seat()
	if s ~= seat then
		seat = s
		inside = true -- (every ride begins inside)
		set(false)
	end
	set(s ~= nil and inside and not player:GetAttribute("PhotoOpen")) -- (2 Jan 2027: the cinematic mode has the camera)
	return s
end

local function look(d: Vector3, k: number)
	yaw = math.clamp(yaw - d.X * k, -SIDE, SIDE)
	pitch = math.clamp(pitch - d.Y * k, DOWN, UP)
end

function SeatView.init()
	UserInputService.InputBegan:Connect(function(input, processed)
		if not seat then
			return
		end
		local kind = input.UserInputType
		if (input.KeyCode == Enum.KeyCode.V or input.KeyCode == Enum.KeyCode.ButtonY) and not processed then
			inside = not inside
			set(inside)
		elseif SeatView.on and kind == Enum.UserInputType.MouseButton2 then
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
		elseif SeatView.on and kind == Enum.UserInputType.Touch and not processed and not finger then
			finger = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not SeatView.on then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement and UserInputService.MouseBehavior == Enum.MouseBehavior.LockCurrentPosition then
			look(input.Delta, 0.005)
		elseif input == finger then
			look(input.Delta, 0.007)
		elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
			local p = input.Position
			stick = if Vector2.new(p.X, p.Y).Magnitude > 0.15 then Vector2.new(p.X, p.Y) else Vector2.zero
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input == finger then
			finger = nil
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 and SeatView.on then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
			stick = Vector2.zero
		end
	end)
end

return SeatView
