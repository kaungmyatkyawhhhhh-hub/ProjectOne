--[[
	OnFoot (client)
	Y (or the action button) gets you out of your car when it's nearly stopped, and back in when
	you walk up to it. On foot you are your own Roblox avatar with the normal walking camera; the
	car stays parked where you left it.
	Beside another player's car, Y rides along in its free seat nearest you (the server picks it);
	Y again (or jump) gets out.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local UI = require(script.Parent:WaitForChild("UI"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local Sprint = require(script.Parent:WaitForChild("Sprint"))
local Poses = require(script.Parent:WaitForChild("Poses")) :: any -- (1 Jan 2027) what the body does
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local OnFoot = {}
OnFoot.active = false
OnFoot.onStood = nil :: (() -> ())? -- (client/Main: the drive it asked for became a job on foot)

local EXIT_SPEED = 12 -- studs/s (a little under the server's limit)
local ENTER_RANGE = 14

local remotes: Folder
local busy = false

-- another module can offer a different action for a slow car at a spot (the hotel's valet bay):
-- it returns the pill's label and what Y does, or nil to leave GET OUT
OnFoot.driveAction = nil :: (() -> (string?, (() -> ())?))?
local driveActionFn: (() -> ())? = nil
-- (27 Dec) what F does now on foot ("GET IN", "RIDE", "GET OUT"); nil: nothing, so F is a punch (client/Punch sets it)
OnFoot.offer = nil :: string?
OnFoot.punch = nil :: (() -> ())?

local function myCar(): Model?
	local cars = workspace:FindFirstChild("PlayerCars")
	local car = if cars then cars:FindFirstChild(player.Name) else nil
	return if car and car:IsA("Model") then car else nil
end

-- the passenger seat you're in, if any
local function rideSeat(): BasePart?
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local seat = if humanoid then humanoid.SeatPart else nil
	return if seat and seat.Name:match("^RideSeat") then seat else nil
end

OnFoot.seat = rideSeat

-- another player's car within reach (the nearest)
local function rideCar(root: BasePart): Model?
	local cars = workspace:FindFirstChild("PlayerCars")
	if not cars then
		return nil
	end
	local best, bestD = nil, Config.Passengers.Range + 2
	for _, car in cars:GetChildren() do
		if car:IsA("Model") and car.Name ~= player.Name then
			local d = (car:GetPivot().Position - root.Position).Magnitude
			if d < bestD then
				best, bestD = car, d
			end
		end
	end
	return best
end

local function hrp(): BasePart?
	local character = player.Character
	return if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

-- the start of a visit: on foot in the casino's garden, the car waiting on the drive (the server says
-- no when the car came out somewhere else: then you stay in it)
function OnFoot.arrive()
	if busy or not Driving.isDriving() then
		return
	end
	busy = true
	local ok, result = pcall(function()
		return (remotes:WaitForChild("ExitCar") :: RemoteFunction):InvokeServer("garden")
	end)
	busy = false
	if ok and result then
		Driving.park()
		OnFoot.footMode()
	end
end

function OnFoot.getOut()
	if busy or not Driving.isDriving() or UI.firstDrive then -- (25 Dec: not in the middle of a new player's first drive; SKIP ends it)
		return
	end
	if Driving.getSpeed() > EXIT_SPEED then
		UI.toast("Slow down to get out", Config.Theme.Warning)
		return
	end
	busy = true
	local ok, result = pcall(function()
		return (remotes:WaitForChild("ExitCar") :: RemoteFunction):InvokeServer()
	end)
	busy = false
	if not (ok and result) then
		UI.toast("Can't get out here", Config.Theme.Warning)
		return
	end
	Driving.park()
	OnFoot.footMode()
end

-- the server has stood the avatar up: walking camera and the on-foot HUD (after the car is parked)
function OnFoot.footMode()
	OnFoot.active = true
	UI.setOnFoot(true)
	camera.CameraType = Enum.CameraType.Custom
	local character = player.Character or player.CharacterAdded:Wait()
	local humanoid = character:WaitForChild("Humanoid", 5)
	if humanoid then
		camera.CameraSubject = humanoid :: Humanoid
	end
	camera.FieldOfView = 70
end

function OnFoot.getIn()
	if busy or not OnFoot.active then
		return
	end
	local car, root = myCar(), hrp()
	if not (car and root) or (car:GetPivot().Position - root.Position).Magnitude > ENTER_RANGE then
		return
	end
	busy = true
	Poses.enter(car)
	local ok, result = pcall(function()
		return (remotes:WaitForChild("EnterCar") :: RemoteFunction):InvokeServer()
	end)
	busy = false
	if not (ok and result) then
		Poses.stop(player)
		return
	end
	OnFoot.active = false
	UI.setOnFoot(false)
	Driving.attach(car)
	UI.setCameraLabel(Driving.cameraMode)
end

-- a new car from the garage puts you straight in it (the server removes the avatar)
function OnFoot.reset()
	OnFoot.active = false
	UI.setOnFoot(false)
end

-- Y beside another player's car: ride along; Y in their car: get out
function OnFoot.ride()
	if busy then
		return
	end
	local root = hrp()
	local car = if rideSeat() then nil elseif root then rideCar(root) else nil
	if not (rideSeat() or car) then
		return
	end
	busy = true
	local ok, result = pcall(function()
		return (remotes:WaitForChild("RideCar") :: RemoteFunction):InvokeServer(car)
	end)
	busy = false
	if car and not (ok and result) then
		UI.toast("No free seat here", Config.Theme.Warning)
	end
end

function OnFoot.toggle()
	if OnFoot.active and rideSeat() then
		OnFoot.ride()
	elseif Driving.isDriving() and driveActionFn then
		driveActionFn()
	elseif Driving.isDriving() then
		OnFoot.getOut()
	elseif OnFoot.active then
		local car, root = myCar(), hrp()
		if car and root and (car:GetPivot().Position - root.Position).Magnitude <= ENTER_RANGE then
			OnFoot.getIn()
		else
			OnFoot.ride()
		end
	end
end

function OnFoot.init()
	remotes = ReplicatedStorage:WaitForChild("Remotes") :: Folder
	Sprint.init(OnFoot) -- (2026-11-26) Shift / L3 / the phone's SPRINT button
	-- (1 Jan 2027, found in a Play) the server stood him up by itself (a job on foot: the JOBS page, or the job kept from last
	-- time on DRIVE): nobody switched his screen to walking, and after 6 s the watchdog put the start menu over it
	local function stood(char: Model)
		local since = os.clock()
		while os.clock() - since < 6 do
			task.wait(0.25)
			if OnFoot.active or player.Character ~= char or player:GetAttribute("Lockup") then
				return -- (getting out, the valet and the cell do it themselves)
			end
			local car = myCar()
			if not busy and (not Driving.isDriving() or not car or car:GetAttribute("Parked")) then
				if Driving.isDriving() then
					Driving.park()
				end
				OnFoot.footMode()
				if OnFoot.onStood then
					OnFoot.onStood()
				end
				return
			end
		end
	end
	player.CharacterAdded:Connect(stood)
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or UI.modalOpen then
			return
		end
		if input.KeyCode == Enum.KeyCode.Y or input.KeyCode == Enum.KeyCode.DPadUp then
			OnFoot.toggle()
		elseif input.KeyCode == Enum.KeyCode.F and OnFoot.punch and OnFoot.active and not OnFoot.offer and not Driving.isDriving() then
			OnFoot.punch() -- (with Shift too: he is running)
		elseif input.KeyCode == Enum.KeyCode.F and not Driving.isDriving() and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
			-- (2026-11-08) Shift + F beside your car: its scissor doors (client/CarDoors)
			if Driving.onDoorKey then
				Driving.onDoorKey()
			end
		elseif input.KeyCode == Enum.KeyCode.F and not Driving.isDriving() then
			-- F gets you in too (in a car, Driving's F gets you out: onExitKey)
			OnFoot.toggle()
		end
	end)
	Driving.onExitKey = function()
		if UI.firstDrive then
			return
		end
		if Driving.getSpeed() <= EXIT_SPEED then
			OnFoot.toggle()
		else
			UI.toast("Slow down to get out")
		end
	end
	UI.onAction = OnFoot.toggle
	-- the action pill: "GET OUT" when slow enough, "GET IN" beside your car
	RunService.Heartbeat:Connect(function()
		driveActionFn = nil
		OnFoot.offer = nil
		if Driving.isDriving() then
			-- (after an empty tank F starts the engine, so the pill shows Y; while it runs F gets you out)
			local key = if Driving.isEngineOn() then "F" else "Y"
			local label: string?, fn: (() -> ())? = nil, nil
			if UI.firstDrive then
				UI.setAction(nil)
				return
			end
			if OnFoot.driveAction and Driving.getSpeed() <= EXIT_SPEED and not UI.isGarageOpen() then
				label, fn = OnFoot.driveAction()
			end
			if label and fn then
				driveActionFn = fn
				UI.setAction(label, key)
			elseif Driving.getSpeed() <= EXIT_SPEED and not UI.isGarageOpen() then
				UI.setAction("GET OUT", key)
			else
				UI.setAction(nil)
			end
		elseif OnFoot.active then
			local car, root = myCar(), hrp()
			if rideSeat() then
				OnFoot.offer = "GET OUT"
			elseif car and root and (car:GetPivot().Position - root.Position).Magnitude <= ENTER_RANGE then
				OnFoot.offer = "GET IN"
			elseif root and rideCar(root) then
				OnFoot.offer = "RIDE"
			end
			UI.setAction(OnFoot.offer, if OnFoot.offer then "F" else nil)
		else
			UI.setAction(nil)
		end
	end)
end

return OnFoot
