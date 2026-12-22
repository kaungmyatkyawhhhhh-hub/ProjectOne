-- NKWorld.Cameras: the player's own Roblox camera all the time, plus gentle shakes and two short camera moments (Peek, boss arrival).
-- We never set a Scriptable camera: a moment is only a picture laid over the real camera after it has moved, and before() takes it off
-- again before the next input is read. If anything here stops running, the normal camera is simply back.
local Players = game:GetService("Players")
local Cameras = {}

local MAX_ZOOM, START_ZOOM = 90, 33 -- far enough to look over the fight; the first view already shows some of it
local GIVE_BACK = 0.5 -- seconds to glide back to the player
local NEAR, FAR = 14, 95 -- a shake is full inside NEAR studs and gone at FAR

local ctx: any
local shake, seed = 0, 0
local moment: any = nil -- { name, t, len, fn, blend, done, moved }
local back: any = nil -- { cf, fov, t }: gliding back after a moment
local over: Camera?, real, baseFov = nil, CFrame.identity, 70
local wantLook: Vector3?, lookUntil = nil, 0

function Cameras.start(c: any)
	ctx = c
	local me = Players.LocalPlayer
	if not me then
		return
	end
	me.CameraMaxZoomDistance = MAX_ZOOM
	local function zoomOut()
		-- the default camera has no setter for its zoom: a high minimum for a moment pushes it out
		local was = me.CameraMinZoomDistance
		if was < START_ZOOM then
			me.CameraMinZoomDistance = START_ZOOM
			task.delay(0.5, function()
				me.CameraMinZoomDistance = was
			end)
		end
	end
	if me.Character then
		zoomOut()
	else
		me.CharacterAdded:Once(zoomOut)
	end
end

-- amount: 0.3 = a step far away, 1 = a boss lands beside you. pos = where it happens; nil = everywhere
function Cameras.shake(amount: number, pos: Vector3?)
	if ctx.reduced then
		return
	end
	if pos then
		amount *= 1 - math.clamp(((pos - ctx.focus).Magnitude - NEAR) / (FAR - NEAR), 0, 1)
	end
	shake = math.min(math.max(shake, amount), 1.5)
end

-- turns the player's own camera once, for example towards the gate when a run starts
function Cameras.face(dir: Vector3)
	wantLook, lookUntil = dir, os.clock() + 0.5 -- one frame is not enough: the touch camera may still be starting
end

-- ends the moment that runs now; it glides back unless the player asked for less motion
function Cameras.stop(name: string?)
	local m = moment
	if m and (not name or m.name == name) then
		moment = nil
		ctx.tell("Shot", false)
		if m.cf then
			back = { cf = m.cf, fov = m.fov, t = 0 }
		end
		if m.done then
			m.done()
		end
	end
end

-- fn(t) gives CFrame and field of view, or nil when the shot is over. done() runs once, however it ends.
function Cameras.moment(name: string, len: number, blend: number, fn: (number) -> (CFrame?, number?), done: (() -> ())?)
	Cameras.stop()
	moment = { name = name, t = 0, len = len, fn = fn, blend = blend, done = done, moved = true }
	back = nil
	ctx.tell("Shot", name ~= "peek") -- the screen steps aside for a short shot
end

function Cameras.clear()
	Cameras.stop()
	shake, back = 0, nil
end

-- runs before the controls read the camera
function Cameras.before()
	local cam = workspace.CurrentCamera
	if over and over == cam then
		cam.CFrame, cam.FieldOfView = real, baseFov
	end
	over = nil
	if wantLook and cam then
		cam.CFrame = CFrame.lookAlong(cam.CFrame.Position, wantLook)
		if os.clock() > lookUntil then
			wantLook = nil
		end
	end
end

local function skipped(hum: Humanoid?): boolean
	if not hum or not moment then
		return false
	end
	-- somebody who was already running when it began keeps running; a new step or a jump ends it
	local moving = hum.MoveDirection.Magnitude > 0.1
	local fresh = moving and not moment.moved
	moment.moved = moving
	return moment.t > 0.4 and (fresh or hum.Jump)
end

-- runs after the Roblox camera script
function Cameras.step(dt: number)
	local cam = workspace.CurrentCamera
	local me = Players.LocalPlayer
	if not cam or not me then
		return
	end
	local char = me.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if cam.CameraType ~= Enum.CameraType.Custom then
		cam.CameraType = Enum.CameraType.Custom
	end
	if hum and cam.CameraSubject ~= hum then
		cam.CameraSubject = hum
	end

	local cf, fov = cam.CFrame, cam.FieldOfView
	real, baseFov = cf, fov
	local changed = false
	if moment then
		moment.t += dt
		local shot, wide
		if moment.t < moment.len and not skipped(hum) then
			shot, wide = moment.fn(moment.t)
		end
		if shot then
			local k = if moment.blend > 0 then math.min(1, moment.t / moment.blend) else 1
			k = k * k * (3 - 2 * k)
			cf, fov = cf:Lerp(shot, k), fov + ((wide or fov) - fov) * k
			moment.cf, moment.fov = cf, fov
			changed = true
		else
			Cameras.stop()
		end
	end
	if back then
		back.t += dt
		local k = back.t / GIVE_BACK
		if k >= 1 or ctx.reduced then
			back = nil
		else
			k = k * k * (3 - 2 * k)
			cf, fov = back.cf:Lerp(cf, k), back.fov + (fov - back.fov) * k
			changed = true
		end
	end
	if shake > 0.01 then
		seed += dt * 20
		cf *= CFrame.new(math.noise(seed, 1) * shake * 0.7, math.noise(seed, 7) * shake * 0.7, 0)
		shake *= math.exp(-dt * 6)
		changed = true
	end
	if changed then
		over = cam
		cam.CFrame, cam.FieldOfView = cf, fov
	end
end

return Cameras
