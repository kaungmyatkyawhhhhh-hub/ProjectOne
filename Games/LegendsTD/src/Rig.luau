--!strict
-- Rig: poses El Silbon's nine mesh parts. Feet at 0, front = -Z, 17.6 studs tall at size 1.
-- Every legend has a module like this: High, Stride, make, walk (as the boss), fall, unit (as your unit).
local Rig = { High = 17.6, Stride = 3.1 }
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
function Rig.make(size: number): any
	return Rig.new((script.Parent :: any).Models.Silbon, size)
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
function Rig.fall(e: any, t: number)
	local a = math.min(1, t / 0.9) ^ 2
	Rig.pose(e.rig, e.at * CFrame.Angles(rad(88 * a), 0, 0), { bow = -12 * a, armL = 60 * a, armOut = 30 * a })
end
-- s = slow swing -1..1, hit = 1 right at the shot
function Rig.unit(r: any, at: CFrame, s: number, hit: number)
	Rig.pose(r, at, { sway = 1.4 * s, nod = -4 - 16 * hit, bow = 3 - 9 * hit, armL = 4 * s + 22 * hit, armOut = 5 + 18 * hit, tilt = 5 * s })
end
return Rig
