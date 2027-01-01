-- a real CFrame (the stand-in's answers every question with itself): a place and three directions
do
	local M = { }
	local function make(p, x, y, z) return setmetatable({ Position = p, XVector = x, YVector = y, ZVector = z, LookVector = z * -1, UpVector = y, RightVector = x, X = p.X, Y = p.Y, Z = p.Z }, M) end
	local X, Y, Z = Vector3.new(1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1)
	local function turn(c, v) return c.XVector * v.X + c.YVector * v.Y + c.ZVector * v.Z end
	local F = {
		PointToWorldSpace = function(c, v) return c.Position + turn(c, v) end,
		VectorToWorldSpace = turn,
		PointToObjectSpace = function(c, v) local d = v - c.Position return Vector3.new(d:Dot(c.XVector), d:Dot(c.YVector), d:Dot(c.ZVector)) end,
	}
	M.__index = function(c, k) if k == "Rotation" then return make(Vector3.new(), c.XVector, c.YVector, c.ZVector) end return F[k] end
	M.__mul = function(a, b) if b.Position then return make(a.Position + turn(a, b.Position), turn(a, b.XVector), turn(a, b.YVector), turn(a, b.ZVector)) end return a.Position + turn(a, b) end
	M.__add = function(a, v) return make(a.Position + v, a.XVector, a.YVector, a.ZVector) end
	local function angles(x, y, z)
		local cx, sx, cy, sy, cz, sz = math.cos(x or 0), math.sin(x or 0), math.cos(y or 0), math.sin(y or 0), math.cos(z or 0), math.sin(z or 0)
		local O = Vector3.new()
		return make(O, X, Vector3.new(0, cx, sx), Vector3.new(0, -sx, cx)) * make(O, Vector3.new(cy, 0, -sy), Y, Vector3.new(sy, 0, cy)) * make(O, Vector3.new(cz, sz, 0), Vector3.new(-sz, cz, 0), Z)
	end
	CFrame = { new = function(x, y, z) if type(x) == "table" then return make(x, X, Y, Z) end return make(Vector3.new(x, y, z), X, Y, Z) end, Angles = angles, identity = make(Vector3.new(), X, Y, Z),
		lookAt = function(p, q, up) local z = (p - q).Unit local x = (up or Y):Cross(z).Unit return make(p, x, z:Cross(x), z) end }
	CFrame.fromMatrix = function(p, x, y, z) return make(p, x, y, z or x:Cross(y)) end
	F.Lerp = function(a, b) return b end
	CFrame.fromEulerAnglesYXZ, CFrame.fromOrientation = CFrame.Angles, CFrame.Angles
end
