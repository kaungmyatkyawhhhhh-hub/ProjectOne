--!strict
-- Rig: poses El Silbon's nine mesh parts. Feet at 0, front = -Z, 17.6 studs tall at size 1.
-- Every legend has a module like this: High, Stride, make, walk (as the boss), fall, lights, unit (as your unit).
-- Fall = { Down = the second he hits the ground, Dust, Cues = { second, sound, volume, pitch }, Marks = where dust flies }
local Rig = { High = 17.6, Stride = 3.1 }
Rig.Fall = { Down = 2.15, Dust = Color3.fromRGB(226, 172, 122), Marks = { 1, 7, 14 },
	Cues = { { 0, "stomp", 0.45, 1.5 }, { 0.3, "creak", 0.45, 0.8 }, { 0.95, "creak", 0.4, 0.68 }, { 1.95, "jump", 0.3, 0.6 }, { 2.15, "stomp", 0.9, 0.85 }, { 2.17, "place", 0.6, 0.8 } } }
local HIP, NECK = Vector3.new(0, 9.9, 0), Vector3.new(0, 13.9, -0.8)
local SHL, SHR = Vector3.new(1.0, 13.4, -0.7), Vector3.new(-1.0, 13.4, -0.7)
local LEGL, LEGR = Vector3.new(0.5, 9.7, 0), Vector3.new(-0.5, 9.7, 0)
local rad = math.rad
local size = 1
local function hinge(at: Vector3, x: number, y: number?, z: number?): CFrame
	at *= size
	return CFrame.new(at) * CFrame.Angles(rad(x), rad(y or 0), rad(z or 0)) * CFrame.new(-at)
end
function Rig.new(template: Model, size: number?): any
	local s = size or 1
	local model, rest, parts = template:Clone(), {}, {}
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") then
			parts[p.Name], rest[p.Name] = p, p.CFrame.Rotation + p.Position * s
			p.Size *= s
		end
	end
	return { model = model, rest = rest, parts = parts, s = s }
end
function Rig.make(size: number, gala: boolean?): any -- gala = his feast clothes from the hard fight
	return Rig.new((script.Parent :: any).Models[if gala then "SilbonGala" else "Silbon"], size)
end
-- pose in degrees: bow (forward), nod (head forward), turn (head sideways), legL/legR (forward), armL (forward), sway
function Rig.pose(r: any, root: CFrame, p: any)
	size = r.s
	local up = root * hinge(HIP, -(p.bow or 0), 0, p.sway or 0)
	local head = up * hinge(NECK, -(p.nod or 0), p.turn or 0, p.tilt or 0)
	local at = {
		Torso = up, Sack = up * hinge(SHR, 0, 0, (p.sway or 0) * 0.8), ArmR = up * hinge(SHR, 0),
		ArmL = up * hinge(SHL, p.armL or 0, 0, p.armOut or 0),
		Head = head, Hat = head, Eyes = head,
		LegL = root * hinge(LEGL, p.legL or 0), LegR = root * hinge(LEGR, p.legR or 0),
	}
	for name, part in r.parts do
		if at[name] then
			part.CFrame = at[name] * r.rest[name]
		end
	end
end
-- e.phase = steps, e.call = seconds left of his whistle
function Rig.walk(e: any, at: CFrame)
	local s, call = math.sin(e.phase), if e.call and e.call > 0 then math.min(1, e.call * 3) else 0
	Rig.pose(e.rig, at * CFrame.new(0, math.abs(s) * 0.25 * e.rig.s, 0), { legL = 17 * s, legR = -17 * s, armL = -14 * s, sway = 2.5 * s, bow = 5 - 12 * call, nod = -10 * call, armOut = 4 })
end
local function ease(t: number, a: number, b: number): number
	local x = math.clamp((t - a) / (b - a), 0, 1)
	return x * x * (3 - 2 * x)
end
Rig.ease = ease
-- which way to turn so that a body of this length, falling backwards, stays on the road. Gives the turn and how far it still is off the middle
function Rig.aim(Cfg: any, at: CFrame, shown: number, long: number): (number, number)
	local road = {}
	for d = shown - long * 1.6, shown + long * 1.6, 0.4 do
		local p = Cfg.pointAt(d)
		table.insert(road, Vector3.new(p.X, 0, p.Z))
	end
	local function off(yaw: number): number
		local back, worst = -(at * CFrame.Angles(0, yaw, 0)).LookVector, 0
		for i = 1, 4 do
			local p, near = at.Position + back * long * i / 4, math.huge
			for _, q in road do
				near = math.min(near, (Vector3.new(p.X, 0, p.Z) - q).Magnitude)
			end
			worst = math.max(worst, near)
		end
		return worst
	end
	local best, least = 0, off(0)
	if least > 1 then
		for i = 1, 18 do -- the smallest turn that helps
			for _, side in { 1, -1 } do
				local o = off(rad(10 * i * side))
				if o < least - 0.25 then
					best, least = rad(10 * i * side), o
				end
			end
		end
	end
	return best, least
end
function Rig.lights(e: any, on: number) -- his eyes: 1 = lit, 0 = gone
	e.rig.parts.Eyes.Transparency = 1 - on
end
-- four beats: the last hit throws him back, he reels, he hangs there quite still, then he goes down all at once
function Rig.fall(e: any, t: number)
	local down = Rig.Fall.Down
	local hit = math.exp(-t * 7)
	local reel = ease(t, 0.05, 0.35) * (1 - ease(t, 1.05, 1.4))
	local w = math.sin(t * 8.4) * reel
	local a = math.clamp((t - down + 0.24) / 0.24, 0, 1) ^ 2
	local spent = ease(t, 0.95, 1.4) * (1 - a) -- bent forward, head and arms hanging
	local back = if t > down then 5 * math.exp((down - t) * 9) * math.abs(math.sin((t - down) * 15)) else 0 -- one small bounce
	Rig.pose(e.rig, e.at * CFrame.new(0, 0, 1.6 * e.rig.s * ease(t, 0, 0.9)) * CFrame.Angles(rad(88 * a - back), 0, 0), {
		bow = -20 * hit + 24 * spent - 12 * a, nod = -26 * hit + 26 * spent - 6 * a, sway = 14 * w + 3 * spent, tilt = 13 * w, turn = -16 * w,
		legL = 20 * w, legR = -20 * w, armL = 40 * hit + 62 * reel + 20 * spent + 62 * a - 70 * ease(t, down + 0.05, down + 0.4) ^ 2, armOut = 34 * hit + 22 * reel * math.abs(w) + 30 * a + 5 * back,
	})
	Rig.lights(e, if t < 1.35 then 1 elseif t < down - 0.2 then (if math.sin(t * 47) > -0.2 then 1 else 0.15) else 0)
end
-- s = slow swing -1..1, hit = 1 right at the shot
function Rig.unit(r: any, at: CFrame, s: number, hit: number)
	Rig.pose(r, at, { sway = 1.4 * s, nod = -4 - 16 * hit, bow = 3 - 9 * hit, armL = 4 * s + 22 * hit, armOut = 5 + 18 * hit, tilt = 5 * s })
end
-- standing at home. look = degrees his head turns, act = seconds since he began to wave
Rig.Greet = 2.7
function Rig.home(r: any, at: CFrame, clock: number, look: number, act: number?)
	local s, w = math.sin(clock * 1.5), 0
	if act then
		w = ease(act, 0, 0.45) * (1 - ease(act, 2.15, 2.7))
	end
	local wave = math.sin((act or 0) * 10)
	Rig.pose(r, at, { sway = 1.4 * s + 3 * w, nod = -3 + 2 * s + 5 * w, bow = 3 + 1.2 * s, turn = look, tilt = 3 * s + 7 * w, armL = 4 * s + 160 * w, armOut = 5 + (13 * wave - 7) * w })
end
return Rig
