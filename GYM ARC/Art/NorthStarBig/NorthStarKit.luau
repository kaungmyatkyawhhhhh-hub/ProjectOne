-- Shared.VFX.LiftKits.NorthStar (8 Dec 2026, worker lift-fx). NORTH STAR rep / crit BURSTS, owner: "Bigger and flashier".
-- Config.LiftFX.Sets.NorthStar has custom = "NorthStar": LiftFX hands Rep and Critical here first.
--   Rep       a STAR FLASH mesh pops at the chest, a SHOCKWAVE RING (8 star crests) runs out along the floor, 6 SPARK
--             STREAKS fly out, the wings (NorthStarBig) flare open. Replaces the default rep pop (returns true).
--   Critical  a giant star flash + the flare sprite, two shockwave rings (fast + wide), 16 spark streaks, wings flare wide,
--             (its camera kick comes from the critical under it). Returns false: north-star's star-crest critical (setCritical) still plays under it.
-- Meshes: GymAssets.NorthStarBig (NorthStarBig.Piece). Others: half the sparks, no second ring.
-- Reduce Motion (LiftFX look()): smaller, slower, no camera kick.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Big = require(ReplicatedStorage.Shared.VFX:WaitForChild("NorthStarBig"))
local FLARE = "rbxassetid://73381503218353"

local Kit = {}
local live, conn = {}, nil

local function tick()
	local now = os.clock()
	for i = #live, 1, -1 do
		local e = live[i]
		local t = (now - e.t0) * e.speed
		if t < 0 then continue end
		if t >= e.dur then
			e.root:Destroy()
			table.remove(live, i)
			continue
		end
		e.update(t, e)
	end
	if #live == 0 and conn then conn:Disconnect() conn = nil end
end
local function run(e)
	e.t0, e.speed = os.clock() + (e.delay or 0), e.speed or 1
	table.insert(live, e)
	if not conn then conn = RunService.RenderStepped:Connect(tick) end
end
local function ease(x) x = math.clamp(x, 0, 1) return 1 - (1 - x) ^ 3 end

local function holder(folder)
	local m = Instance.new("Model")
	m.Name = "NSB_Burst"
	m.Parent = folder
	return m
end

local function chestOf(character): CFrame?
	local root = character:FindFirstChild("HumanoidRootPart")
	return root and root.CFrame * CFrame.new(0, 1.2, 0)
end

-- a mesh piece that scales s0 -> s1 and fades over dur; cfAt(t) places it
local function pop(folder, name, cfAt, s0, s1, dur, speed, delay, alphaPeak)
	local m = holder(folder)
	local pc = Big.Piece(name, m)
	if not pc then m:Destroy() return end
	run({ root = m, dur = dur, speed = speed, delay = delay, update = function(t)
		local x = t / dur
		local cfs = pc.pose(cfAt(t), s0 + (s1 - s0) * ease(x), (alphaPeak or 1) * (1 - x) ^ 1.5)
		workspace:BulkMoveTo(pc.parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end })
end

local function sparks(folder, at: Vector3, n: number, s: number, speed: number)
	for i = 1, n do
		local m = holder(folder)
		local pc = Big.Piece("Spark", m)
		if not pc then m:Destroy() return end
		local a = (i / n) * math.pi * 2 + math.random() * 0.5
		local dir = Vector3.new(math.cos(a), 0.35 + math.random() * 0.8, math.sin(a)).Unit
		local v = (11 + math.random() * 7) * s
		local dur = 0.45 + math.random() * 0.2
		run({ root = m, dur = dur, speed = speed, update = function(t)
			local vel = dir * v * (1 - t / dur * 0.7) + Vector3.new(0, -14 * t, 0)
			local p = at + dir * v * (t - t * t / dur * 0.35) + Vector3.new(0, -7 * t * t, 0)
			-- the streak's long axis (X) along its velocity
			local cf = CFrame.lookAt(p, p + vel) * CFrame.Angles(0, math.pi / 2, 0)
			workspace:BulkMoveTo(pc.parts, pc.pose(cf, s * (1.2 - 0.6 * t / dur), 1 - (t / dur) ^ 2), Enum.BulkMoveMode.FireCFrameChanged)
		end })
	end
end

local function flare(folder, at: Vector3, size: number, dur: number, speed: number)
	local a = Instance.new("Part")
	a.Name, a.Size, a.Transparency = "NSB_Flare", Vector3.new(0.2, 0.2, 0.2), 1
	a.Anchored, a.CanCollide, a.CanQuery, a.CanTouch, a.CastShadow = true, false, false, false, false
	a.CFrame = CFrame.new(at)
	local bb = Instance.new("BillboardGui")
	bb.LightInfluence, bb.Brightness, bb.AlwaysOnTop, bb.Adornee = 0, 1.4, false, a
	local l = Instance.new("ImageLabel")
	l.BackgroundTransparency, l.Image, l.ImageColor3 = 1, FLARE, Color3.fromRGB(255, 236, 190)
	l.Size = UDim2.fromScale(1, 1)
	l.Parent, bb.Parent, a.Parent = bb, a, folder
	run({ root = a, dur = dur, speed = speed, update = function(t)
		local x = t / dur
		local sz = size * (0.3 + 0.9 * ease(x * 2.2))
		bb.Size = UDim2.fromScale(sz, sz)
		l.Rotation = 40 * x
		l.ImageTransparency = 0.15 + 0.85 * x ^ 1.4
	end })
end

-- the camera-facing star flash mesh at the chest
local function faceCam(at: Vector3): CFrame
	local cam = workspace.CurrentCamera
	if not cam then return CFrame.new(at) end
	-- 2 studs toward the camera: at the chest centre the body hid it (Play 8 Dec)
	local p = at + (cam.CFrame.Position - at).Unit * 2
	return CFrame.lookAt(p, cam.CFrame.Position)
end

function Kit.Rep(character, set, api)
	local chest = chestOf(character)
	local ground = api.floorAt(character)
	if not chest or not ground then return false end
	local calm, k, speed = api.look()
	local s = api.bodyScale(character) * k
	local folder = api.folder()
	local at = chest.Position
	pop(folder, "Flash", function() return faceCam(at) end, 0.3 * s, 1.0 * s, 0.32, speed, 0, 1)
	if api.isMine(character) and not calm then flare(folder, at, 7 * s, 0.35, speed) end
	local flat = CFrame.new(ground + Vector3.new(0, 0.15, 0)) * CFrame.Angles(math.pi / 2, 0, math.random() * 6.28)
	pop(folder, "Ring", function() return flat end, 0.2 * s, 0.75 * s, 0.45, speed, 0, 0.9)
	if api.isMine(character) then sparks(folder, at, calm and 3 or 6, s, speed) end
	local h = Big.For(character)
	if h then h:Burst(0.55) end
	Big.FireRep(character, 0.55)
	return true
end

function Kit.Critical(character, set, api, isLocal)
	local chest = chestOf(character)
	local ground = api.floorAt(character)
	if not chest or not ground then return false end
	local calm, k, speed = api.look()
	local s = api.bodyScale(character) * k
	local folder = api.folder()
	local at = chest.Position + Vector3.new(0, 0.6 * s, 0)
	pop(folder, "Flash", function(t) return faceCam(at) * CFrame.Angles(0, 0, t * 2) end, 0.4 * s, 1.7 * s, 0.5, speed, 0, 1)
	flare(folder, at, 13 * s, 0.55, speed)
	local flat = CFrame.new(ground + Vector3.new(0, 0.15, 0)) * CFrame.Angles(math.pi / 2, 0, math.random() * 6.28)
	pop(folder, "Ring", function() return flat end, 0.3 * s, 1.35 * s, 0.5, speed, 0, 1)
	local mine = isLocal ~= false
	if mine then
		pop(folder, "Ring", function(t) return flat * CFrame.Angles(0, 0, t * 0.8) end, 0.2 * s, 1.9 * s, 0.7, speed, 0.12, 0.7)
	end
	sparks(folder, at, if mine then (calm and 8 or 16) else 6, s * 1.15, speed)
	local h = Big.For(character)
	if h then h:Burst(1) end
	Big.FireCrit(character)
	return false -- north-star's star-crest critical plays under this
end

return Kit
