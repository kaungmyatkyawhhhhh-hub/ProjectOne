--!strict
-- Rig: poses El Silbon's nine mesh parts. Feet at 0, front = -Z, 17.6 studs tall.
local Rig = {}
local HIP, NECK = Vector3.new(0, 9.9, 0), Vector3.new(0, 13.9, -0.8)
local SHL, SHR = Vector3.new(1.0, 13.4, -0.7), Vector3.new(-1.0, 13.4, -0.7)
local LEGL, LEGR = Vector3.new(0.5, 9.7, 0), Vector3.new(-0.5, 9.7, 0)
local rad = math.rad
local function hinge(at: Vector3, x: number, y: number?, z: number?): CFrame
	return CFrame.new(at) * CFrame.Angles(rad(x), rad(y or 0), rad(z or 0)) * CFrame.new(-at)
end
function Rig.new(template: Model): any
	local model, rest, parts = template:Clone(), {}, {}
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") then
			parts[p.Name], rest[p.Name] = p, p.CFrame
		end
	end
	return { model = model, rest = rest, parts = parts }
end
-- pose in degrees: bow (forward), nod (head forward), turn (head sideways), legL/legR (forward), armL (forward), sway
function Rig.pose(r: any, root: CFrame, p: any)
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
return Rig
