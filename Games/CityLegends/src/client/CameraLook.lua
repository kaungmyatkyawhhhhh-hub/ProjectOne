--!strict
--[[
	CameraLook: look around the car in the outside cameras (owner, 2026-11-13: "make it so that u can look
	around in third person camera view").

	  * PC: hold the right mouse button and move the mouse (the pointer stays put while you look).
	  * Phone: drag a finger on any free part of the screen (not on a button).
	  * Gamepad: the right stick.
	  * Zoom (owner, 1 Jan 2027): the mouse wheel, or two fingers on free screen. It stops just off the
	    car's own body (never inside: the cabin has its own button) and stays where you left it.

	The camera swings round the car (yaw any way round, pitch from just above the road to high over the
	roof) and keeps the car in the middle. Let go and drive, and it eases back behind the car after
	ReturnDelay; parked, it stays where you left it until you drive off. Not while another screen has the camera.

	In the cockpit (owner, 1 Jan 2027) the same drag turns the driver's head: up, down and round to the back
	seat. Let the mouse button go and it looks ahead again.

	Driving calls CameraLook.init(enabled) once, CameraLook.update(dt, mph) every frame and reads
	CameraLook.yaw / CameraLook.pitch / CameraLook.amount(); CameraLook.reset() snaps back.
]]

local UserInputService = game:GetService("UserInputService")

local CameraLook = {}

CameraLook.Settings = {
	MouseSens = 0.0045, -- radians per pixel of mouse movement
	TouchSens = 0.007, -- radians per pixel of finger movement
	PadSpeed = 3.2, -- radians per second at full right stick
	PadDead = 0.18,
	PitchMin = -0.12, -- (radians) a little below the normal view...
	PitchMax = 1.05, -- ...up to about 60 degrees over it
	ReturnDelay = 0.8, -- seconds after you let go (and drive) before it swings back...
	ReturnRate = 3.2, -- ...how fast it swings back (per second)
	ZoomOut = 2, -- the furthest: this many times the normal distance
	ZoomStep = 0.16, -- one click of the wheel (1 = all the way from normal to closest)
	ZoomPinch = 1.4, -- two fingers: how much a doubling of their distance zooms
	ZoomRate = 10, -- how fast the camera follows (per second)
	CabinYaw = 2.97, -- (radians) in the cockpit: 170 degrees to each side, the back seat...
	CabinUp = 0.9,
	CabinDown = 1,
	CabinRate = 9, -- ...how fast the head comes back (per second)
	ReturnMph = 6, -- parked (slower than this) it stays where you left it
}

CameraLook.yaw = 0 -- radians round the car (+ = to the left of the car, seen from above)
CameraLook.pitch = 0 -- radians higher than the normal view

CameraLook.zoom = 0 -- -1 = closest, 0 = the normal view, 1 = furthest (eased)
local zoomTo = 0
local cabinFn: () -> boolean = function()
	return false
end
local inCabin = false
local byMouse = false -- the last look was with the mouse button held

local enabledFn: () -> boolean = function()
	return false
end
local mouseHeld = false
local mouseLocked = false
local lookTouch: InputObject? = nil
local lastTouchPos: Vector3? = nil
local freeTouches = 0 -- fingers on free screen (not on a button): zooming takes two
local pinched = 1 -- the last scale of the pinch going on
local idle = 0 -- seconds since the last look input

local function wrap(a: number): number
	return (a + math.pi) % (2 * math.pi) - math.pi
end

local function turn(dx: number, dy: number)
	local S = CameraLook.Settings
	if inCabin then
		CameraLook.yaw = math.clamp(CameraLook.yaw - dx, -S.CabinYaw, S.CabinYaw)
		CameraLook.pitch = math.clamp(CameraLook.pitch + dy, -S.CabinUp, S.CabinDown)
	else
		CameraLook.yaw = wrap(CameraLook.yaw - dx)
		CameraLook.pitch = math.clamp(CameraLook.pitch + dy, S.PitchMin, S.PitchMax)
	end
	idle = 0
end

local function releaseMouse()
	mouseHeld = false
	if mouseLocked then
		mouseLocked = false
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
end

function CameraLook.reset()
	CameraLook.yaw = 0
	CameraLook.pitch = 0
	idle = 0
	releaseMouse()
	lookTouch = nil
	lastTouchPos = nil
end

-- how far off the car's middle the camera sits: `dist` normally, never closer than `near`
function CameraLook.zoomed(dist: number, near: number): number
	local z = CameraLook.zoom
	if z < 0 then
		return dist + (math.min(near, dist) - dist) * -z
	end
	return dist * (1 + (CameraLook.Settings.ZoomOut - 1) * z)
end

local function zoomBy(d: number)
	zoomTo = math.clamp(zoomTo + d, -1, 1)
end

-- 0 = the normal view, 1 = swung well round (Driving turns the camera from looking ahead of the car to
-- looking at the car as this grows)
function CameraLook.amount(): number
	return math.clamp(math.max(math.abs(CameraLook.yaw), CameraLook.pitch * 1.5) / 0.5, 0, 1)
end

function CameraLook.active(): boolean
	return CameraLook.yaw ~= 0 or CameraLook.pitch ~= 0
end

function CameraLook.update(dt: number, mph: number)
	if not enabledFn() then
		if CameraLook.active() or mouseHeld or lookTouch then
			CameraLook.reset()
		end
		return
	end
	if cabinFn() ~= inCabin then
		inCabin = not inCabin
		CameraLook.reset()
	end
	local S = CameraLook.Settings
	CameraLook.zoom += (zoomTo - CameraLook.zoom) * (1 - math.exp(-dt * S.ZoomRate))
	if math.abs(zoomTo - CameraLook.zoom) < 0.002 then
		CameraLook.zoom = zoomTo
	end
	-- (Studio test hook, like Driving's TestDrive: player attributes TestLookYaw / TestLookPitch in degrees)
	local tester = game:GetService("Players").LocalPlayer
	if game:GetService("RunService"):IsStudio() and tester and tester:GetAttribute("TestLookYaw") ~= nil then
		CameraLook.yaw = wrap(math.rad(tester:GetAttribute("TestLookYaw") :: number))
		CameraLook.pitch = math.clamp(math.rad((tester:GetAttribute("TestLookPitch") or 0) :: number), S.PitchMin, S.PitchMax)
		idle = 0
		return
	end
	-- the right stick
	local stick = false
	if UserInputService.GamepadEnabled then
		for _, input in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
			if input.KeyCode == Enum.KeyCode.Thumbstick2 then
				local p = input.Position
				if p.Magnitude > S.PadDead then
					turn(p.X * S.PadSpeed * dt, -p.Y * S.PadSpeed * 0.6 * dt)
					stick, byMouse = true, false
				end
			end
		end
	end
	if mouseHeld or lookTouch or stick then
		idle = 0
		return
	end
	idle += dt
	local head = inCabin and byMouse
	if (head or (mph > S.ReturnMph and idle > S.ReturnDelay)) and CameraLook.active() then
		local k = math.exp(-dt * (if inCabin then S.CabinRate else S.ReturnRate))
		CameraLook.yaw *= k
		CameraLook.pitch *= k
		if math.abs(CameraLook.yaw) < 0.002 and math.abs(CameraLook.pitch) < 0.002 then
			CameraLook.yaw, CameraLook.pitch = 0, 0
		end
	end
end

function CameraLook.init(enabled: () -> boolean, cabin: () -> boolean)
	enabledFn, cabinFn = enabled, cabin
	local free: { [InputObject]: boolean } = {}
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.Touch then
			freeTouches += 1
			free[input] = true
		end
		if not enabledFn() then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			mouseHeld, byMouse = true, true
			idle = 0
			if UserInputService.MouseBehavior == Enum.MouseBehavior.Default then
				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
				mouseLocked = true
			end
		elseif input.UserInputType == Enum.UserInputType.Touch and lookTouch == nil then
			-- (a touch on a button is "processed": steering, GAS and the rest never turn the camera)
			lookTouch = input
			lastTouchPos = input.Position
			idle, byMouse = 0, false
		end
	end)
	UserInputService.TouchPinch:Connect(function(_, scale: number, _, state: Enum.UserInputState, processed: boolean)
		if state == Enum.UserInputState.Begin then
			pinched = 1
		end
		if not processed and freeTouches >= 2 and enabledFn() and not inCabin then
			zoomBy(-math.log(math.max(scale, 0.05) / pinched, 2) * CameraLook.Settings.ZoomPinch)
		end
		pinched = math.max(scale, 0.05)
	end)
	UserInputService.InputChanged:Connect(function(input, processed)
		if not enabledFn() then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			if not processed and not inCabin then
				zoomBy(-input.Position.Z * CameraLook.Settings.ZoomStep)
			end
			return
		end
		local S = CameraLook.Settings
		if input.UserInputType == Enum.UserInputType.MouseMovement and mouseHeld then
			turn(input.Delta.X * S.MouseSens, input.Delta.Y * S.MouseSens)
		elseif input == lookTouch and lastTouchPos then
			local d = input.Position - lastTouchPos
			lastTouchPos = input.Position
			if freeTouches >= 2 then -- (two fingers zoom, they don't turn)
				return
			end
			turn(d.X * S.TouchSens, d.Y * S.TouchSens)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if free[input] then
			free[input] = nil
			freeTouches -= 1
		end
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			releaseMouse()
			idle = 0
		elseif input == lookTouch then
			lookTouch = nil
			lastTouchPos = nil
			idle = 0
		end
	end)
end

return CameraLook
