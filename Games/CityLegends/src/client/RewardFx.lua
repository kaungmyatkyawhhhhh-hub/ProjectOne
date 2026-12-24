--!strict
--[[
	RewardFx (client; owner, 24 Dec 2026: the VFX pack he bought, used in our own calm way). Two small bursts:
	  * RewardFx.cash(amount)      money came in: a few $ signs jump up round you (the car you drive, or your body) and sink.
	                               A fare is 4 of them; a big pay adds coins, small stars and one soft glow (TIERS)
	  * RewardFx.upgrade(carModel) a part was fitted: thin green arrows rise along the car, with a few glints
	There is no level-up burst: UI.levelUp's band stands in the middle of the screen, right over the car, with its own
	flash and stinger; a third thing at the same moment would only be hidden or too much.

	Motion (size over life, drag, fall, rise, flipbooks) = the pack's MoneyCollect and Upgrade. Ours: colours without neon
	(Brightness 1, no added light on the money), stars a third of the size, our own soft glow in place of the pack's jagged
	blast, the smooth star in place of its pixel star. No light source, no shake, no flash.

	Rules: one burst per GAP seconds (more money within it only adds what the bigger sum has more); low-end = about a third
	and no glow; ReducedMotion = nothing; nothing behind an open menu (the Workshop's own car is the exception), off the
	screen or closer than NEAR (first person, the cockpit). Everything stands on one invisible part of ours, so a car that
	goes away takes nothing with it. Nothing exists before the first pay and no listener runs between bursts.
	Emitters and pictures are made at first use; a picture that can't be had only leaves its own particles out.
]]

local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Pack = require(script.Parent:WaitForChild("PackKit"))

local RewardFx = {}

local GAP = 1.5 -- seconds: one burst at most
local LATE = 1.2 -- the very first burst waits this long for its pictures, then it is left out
local NEAR = 6 -- studs from the camera
local LIFE = 1.4 -- the longest particle: how long the burst keeps up with the car

local player = Players.LocalPlayer
local rgb = Color3.fromRGB

type Curve = { { number } }
type Look = {
	image: string,
	sheet: boolean?, -- 4 x 4 pictures, played once
	color: Color3,
	size: number, -- studs, on foot at the usual camera distance
	grow: Curve, -- x size, over its life
	clear: Curve, -- transparency
	life: { number },
	speed: { number },
	drag: number,
	pull: number, -- up (+) or down (-), studs/s2
	spread: number,
	tilt: number,
	shine: number, -- LightEmission
	front: number, -- drawn this many studs nearer to the camera
}

local JUMP: Curve = { { 0, 0 }, { 0.147, 1 }, { 0.6, 0.85 }, { 1, 0 } }
local TWINKLE: Curve = { { 0, 0 }, { 0.17, 1 }, { 0.5, 0 }, { 0.726, 0.9 }, { 1, 0 } }
local SOLID: Curve = { { 0, 0 }, { 0.75, 0 }, { 1, 1 } }

local LOOKS: { [string]: Look } = {
	notes = { image = "17451596749", sheet = true, color = rgb(112, 188, 106), size = 0.72, grow = JUMP, clear = SOLID, life = { 0.9, 1.3 }, speed = { 18, 36 }, drag = 15, pull = -29.1, spread = 90, tilt = 12, shine = 0, front = 0 },
	coins = { image = "14221318481", sheet = true, color = rgb(222, 190, 112), size = 0.66, grow = JUMP, clear = SOLID, life = { 0.9, 1.3 }, speed = { 18, 36 }, drag = 15, pull = -29.1, spread = 90, tilt = 12, shine = 0, front = 0 },
	stars = { image = "14006783533", color = rgb(240, 234, 206), size = 1, grow = TWINKLE, clear = SOLID, life = { 0.8, 1.2 }, speed = { 10, 22 }, drag = 7.5, pull = 2.6, spread = 90, tilt = 0, shine = 0.5, front = 0.5 },
	-- (the street lamps' own soft glow, tools/yangon/city/lamp_glow.py. The pack's is 13401773376, a jagged blast)
	glow = { image = "83825952241880", color = rgb(134, 214, 136), size = 6, grow = { { 0, 0 }, { 0.1, 0.49 }, { 0.3, 0.83 }, { 0.6, 0.96 }, { 1, 1 } }, clear = { { 0, 0.55 }, { 0.2, 0.8 }, { 0.5, 0.95 }, { 1, 1 } }, life = { 0.8, 0.8 }, speed = { 0, 0 }, drag = 0, pull = 0, spread = 0, tilt = 0, shine = 1, front = 0 },
	arrows = { image = "14164156363", sheet = true, color = rgb(134, 214, 136), size = 0.75, grow = { { 0, 0 }, { 0.5, 0.82 }, { 0.65, 1 }, { 1, 1 } }, clear = { { 0, 1 }, { 0.138, 0.83 }, { 0.274, 0.1 }, { 0.778, 0.1 }, { 0.881, 0.87 }, { 1, 1 } }, life = { 1, 1.3 }, speed = { 3, 7 }, drag = 10, pull = 13.7, spread = 0, tilt = 0, shine = 0, front = 2.5 },
	-- (the pack's own is 15268170416, a pixel star)
	glints = { image = "14006783533", color = rgb(206, 240, 208), size = 0.9, grow = TWINKLE, clear = SOLID, life = { 0.9, 1.3 }, speed = { 2, 5 }, drag = 10, pull = 13.7, spread = 60, tilt = 0, shine = 0.5, front = 2.5 },
}

type Counts = { [string]: number }
-- up to this much money (a fare or paycheck 100-450, an ATM or a race 400-2,000, a full bag 15,000)
local TIERS: { { upTo: number, counts: Counts } } = {
	{ upTo = 400, counts = { notes = 4 } },
	{ upTo = 1200, counts = { notes = 8, coins = 2 } },
	{ upTo = 5000, counts = { notes = 13, coins = 4, stars = 4 } },
	{ upTo = math.huge, counts = { notes = 20, coins = 5, stars = 8, glow = 1 } },
}
local UPGRADE: Counts = { arrows = 5, glints = 4 }

---------------------------------------------------------------------
-- the part everything stands on, and its emitters (made once)
---------------------------------------------------------------------
local anchor: Part? = nil
local emitters: { [string]: ParticleEmitter } = {}

local function anchorPart(): Part
	if anchor and anchor.Parent then
		return anchor
	end
	table.clear(emitters)
	local p = Instance.new("Part")
	p.Name = "RewardFx"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = Vector3.one
	p.Parent = workspace
	anchor = p
	return p
end

local function curve(points: Curve, k: number): NumberSequence
	local keys = {}
	for _, p in points do
		table.insert(keys, NumberSequenceKeypoint.new(p[1], p[2] * k))
	end
	return NumberSequence.new(keys)
end

local function emitter(name: string): ParticleEmitter
	local home = anchorPart()
	local have = emitters[name]
	if have then
		return have
	end
	local l = LOOKS[name]
	local e = Instance.new("ParticleEmitter")
	e.Name = name
	e.Enabled = false
	e.Rate = 0
	e.Texture = "rbxassetid://" .. l.image
	if l.sheet then
		e.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	end
	e.Color = ColorSequence.new(l.color)
	e.Transparency = curve(l.clear, 1)
	e.Lifetime = NumberRange.new(l.life[1], l.life[2])
	e.Drag = l.drag
	e.Acceleration = Vector3.new(0, l.pull, 0)
	e.EmissionDirection = Enum.NormalId.Top
	e.SpreadAngle = Vector2.new(l.spread, l.spread)
	e.Rotation = NumberRange.new(-l.tilt, l.tilt)
	e.Orientation = Enum.ParticleOrientation.FacingCamera
	e.LightEmission = l.shine
	e.LightInfluence = 0 -- (its own colour by day and by night)
	e.Brightness = 1
	e.ZOffset = l.front
	e.LockedToPart = true -- (it rides along with a moving car)
	e.Parent = home
	emitters[name] = e
	return e
end

---------------------------------------------------------------------
-- pictures: fetched at first use; the first burst plays when they are here
---------------------------------------------------------------------
local pictures: { [string]: string } = {} -- [look] = "asked" | "here" | "gone"

local function ready(counts: Counts, again: () -> ()): boolean
	local fetch: { Instance } = {}
	local names: { string } = {}
	local waiting = false
	for name in counts do
		if pictures[name] == nil then
			pictures[name] = "asked"
			table.insert(names, name)
			table.insert(fetch, emitter(name))
		end
		waiting = waiting or pictures[name] == "asked"
	end
	if #fetch > 0 then
		local at = os.clock()
		task.spawn(function()
			local gone: { [string]: boolean } = {}
			pcall(function()
				ContentProvider:PreloadAsync(fetch, function(id: string, status: Enum.AssetFetchStatus)
					if status == Enum.AssetFetchStatus.Failure then
						gone[string.match(id, "%d+$") or id] = true
					end
				end)
			end)
			task.wait() -- (an emitter made this very frame doesn't emit yet)
			for _, name in names do
				pictures[name] = if gone[LOOKS[name].image] then "gone" else "here"
			end
			if os.clock() - at < LATE then
				again()
			end
		end)
	end
	return not waiting
end

---------------------------------------------------------------------
-- where, and whether at all
---------------------------------------------------------------------
local function lowEnd(): boolean
	return player:GetAttribute("LowEnd") == true
end

local function menuUp(): boolean
	if Pack.isUp() then
		return true
	end
	-- (asked for here, not at the top: UI requires this module)
	local ui = script.Parent:FindFirstChild("UI") :: any
	local U = ui and (require(ui) :: any)
	return U ~= nil and (U.isGarageOpen() or U.loadingVisible())
end

local function myCar(): Model?
	local cars = workspace:FindFirstChild("PlayerCars")
	local car = cars and cars:FindFirstChild(player.Name)
	return if car and car:IsA("Model") then car else nil
end

local function sizeOf(model: Model): (number, number, number)
	local function n(name: string, other: number): number
		local v = model:GetAttribute(name)
		return if type(v) == "number" and v > 0 then v else other
	end
	return n("Width", 6), n("Height", 4), n("Length", 14)
end

local function rootOf(model: Model): BasePart?
	local root = model.PrimaryPart or model:FindFirstChild("Chassis")
	return if root and root:IsA("BasePart") and root:IsDescendantOf(workspace) then root else nil
end

type Spot = { root: BasePart, up: number, box: Vector3 }
-- on foot (or a passenger): your body. Driving, the character is gone: the car's roof
local function mySpot(): Spot?
	local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if body and body:IsA("BasePart") and body:IsDescendantOf(workspace) then
		return { root = body, up = 0.6, box = Vector3.new(2.4, 1.6, 2.4) }
	end
	local car = myCar()
	local root = car and rootOf(car)
	if not (car and root) then
		return nil
	end
	local w, h, l = sizeOf(car)
	return { root = root, up = h / 2 + 0.2, box = Vector3.new(w * 0.9, 0.4, l * 0.5) }
end

-- how big to draw it: 1 on foot, up to 1.8 behind a fast car. nil = not on the screen, or in your face
local function drawScale(at: Vector3): number?
	local camera = workspace.CurrentCamera
	if not camera then
		return nil
	end
	local away = (camera.CFrame.Position - at).Magnitude
	local _, seen = camera:WorldToViewportPoint(at)
	if not seen or away < NEAR then
		return nil
	end
	return math.clamp(away * math.tan(math.rad(camera.FieldOfView / 2)) / 0.7 / 14, 1, 1.8)
end

---------------------------------------------------------------------
-- the burst
---------------------------------------------------------------------
local lastAt = -math.huge
local lastKind = ""
local sum = 0 -- the money of the running burst ...
local shown: Counts = {} -- ... and what it has thrown so far
local stopAt = 0
local rideConn: RBXScriptConnection? = nil

local function stopRide()
	if rideConn then
		rideConn:Disconnect()
		rideConn = nil
	end
end

-- keep the part over the car (upright, turned as the car stood) while particles live
local function ride(spot: Spot)
	stopRide()
	local p = anchorPart()
	local _, yaw = spot.root.CFrame:ToOrientation()
	local turn = CFrame.Angles(0, yaw, 0)
	local up = Vector3.new(0, spot.up, 0)
	p.Size = spot.box
	p.CFrame = turn + (spot.root.Position + up)
	rideConn = RunService.PreRender:Connect(function()
		-- (the car went away: the rest of the burst ends where it is)
		if os.clock() > stopAt or not spot.root:IsDescendantOf(workspace) then
			stopRide()
			return
		end
		p.CFrame = turn + (spot.root.Position + up)
	end)
end

local function throw(counts: Counts, k: number)
	stopAt = os.clock() + LIFE
	for name, n in counts do
		local more = n - (shown[name] or 0)
		if more > 0 and pictures[name] == "here" then
			local l, e = LOOKS[name], emitter(name)
			e.Size = curve(l.grow, l.size * k)
			e.Speed = NumberRange.new(l.speed[1] * k, l.speed[2] * k)
			e:Emit(more)
			shown[name] = n
		end
	end
end

local function start(kind: string, spot: Spot, counts: Counts, k: number)
	lastAt = os.clock()
	lastKind = kind
	table.clear(shown)
	ride(spot)
	throw(counts, k)
end

-- low-end: about a third, no glow
local function share(counts: Counts): Counts
	if not lowEnd() then
		return counts
	end
	local out: Counts = {}
	for name, n in counts do
		if name ~= "glow" then
			out[name] = math.max(if name == "notes" then 2 else 1, math.round(n / 3))
		end
	end
	return out
end

local function countsFor(amount: number): Counts
	for _, t in TIERS do
		if amount < t.upTo then
			return share(t.counts)
		end
	end
	return share(TIERS[#TIERS].counts)
end

---------------------------------------------------------------------
-- the two moments
---------------------------------------------------------------------
function RewardFx.cash(amount: number)
	if type(amount) ~= "number" or not (amount > 0) or GuiService.ReducedMotionEnabled then
		return
	end
	local running = os.clock() - lastAt < GAP
	if (running and lastKind ~= "cash") or menuUp() then
		return
	end
	local spot = mySpot()
	local k = spot and drawScale(spot.root.Position + Vector3.new(0, spot.up, 0))
	if not (spot and k) then
		return
	end
	local total = if running then sum + amount else amount
	local counts = countsFor(total)
	if not ready(counts, function()
		RewardFx.cash(amount)
	end) then
		return
	end
	sum = total
	if running then
		throw(counts, k) -- (only what the bigger sum has more; it rides with the burst that is there)
	else
		start("cash", spot, counts, k)
	end
end

-- carModel: the car on show (the Workshop's) or, with nothing, your own car on the road
function RewardFx.upgrade(carModel: Model?)
	if GuiService.ReducedMotionEnabled or os.clock() - lastAt < GAP then
		return
	end
	local mine = myCar()
	local car = carModel or mine
	if not car or (car == mine and menuUp()) then
		return
	end
	local root = rootOf(car)
	local k = root and drawScale(root.Position)
	if not (root and k) then
		return
	end
	local counts = share(UPGRADE)
	if not ready(counts, function()
		RewardFx.upgrade(carModel)
	end) then
		return
	end
	local w, h, l = sizeOf(car)
	start("upgrade", { root = root, up = -h * 0.1, box = Vector3.new(w * 1.05, h * 0.5, l * 0.75) }, counts, k)
end

return RewardFx
