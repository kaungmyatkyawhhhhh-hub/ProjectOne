--[[
	CarBuild (Studio, Edit): a brand new car from one upload (tools/newcar/pack5.py makes the file, carbuild_data.py the table).
		local CB = loadstring(<this>)()   CB.data = loadstring(<build/CarBuildData.luau>)()
		CB.load(id, assetId)      the upload -> ServerStorage.NewCarHolding.<id>
		CB.build(id, axles)       ReplicatedStorage.CarModels.<id> and <id>@doors; axles = { x, front y, rear y, z, tyre diameter, width }
		CB.drop(id)               takes both away again
	Every part goes where the file's box says (Roblox model space is (-x, z, y) of the file's, 1 unit = 1 metre as every car here).
	The four black cylinders in Wheels are stand-ins: RimSwap3.apply measures them and puts the real wheels in.
]]
local CB = { data = {} :: any }
local V = { [0] = 96774947775061, [15] = 111380218761763, [25] = 81561386036113, [35] = 84552599674376, [45] = 88362276336030, [55] = 88044628865338, [70] = 96824295680758, [85] = 121358281875180, [100] = 121944280172600 }
local FLAT = "rbxassetid://107287543019005"

local function step(v: number): string
	local best, bd = 0, 9
	for k in V do
		local d = math.abs(k / 100 - v)
		if d < bd then
			best, bd = k, d
		end
	end
	return "rbxassetid://" .. V[best]
end

local function at(p): Vector3
	return Vector3.new(-p[1], p[3], p[2])
end

function CB.load(id: string, asset: number): string
	local hold = game.ServerStorage:FindFirstChild("NewCarHolding") or Instance.new("Folder")
	hold.Name = "NewCarHolding"
	hold.Parent = game.ServerStorage
	local was = hold:FindFirstChild(id)
	if was then
		was:Destroy()
	end
	local m = game:GetService("InsertService"):LoadAsset(asset)
	m.Name = id
	m.Parent = hold
	local n = 0
	for _, d in m:GetDescendants() do
		n += if d:IsA("MeshPart") then 1 else 0
	end
	return string.format("%s: %d meshes of %d", id, n, #CB.data[id].parts)
end

local function dress(p: MeshPart, name: string, look)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Material = Enum.Material.SmoothPlastic
	p.Color = Color3.fromRGB(look.rgb[1], look.rgb[2], look.rgb[3])
	pcall(function()
		(p :: any).RenderFidelity = Enum.RenderFidelity.Precise;
		(p :: any).CollisionFidelity = Enum.CollisionFidelity.Box
	end)
	if string.sub(name, 1, 7) == "LampFx_" then
		p.Material = Enum.Material.Neon
		p.Color = Color3.new(1, 1, 1)
		p.Transparency = 0.9
		p.CastShadow = false
	elseif string.sub(name, 1, 14) == "Body_JambCover" then
		p.CastShadow = false
	elseif string.sub(name, 1, 11) == "SeeThrough_" then
		p.CastShadow = false
	elseif string.sub(name, 1, 11) == "Body_Carbon" then
		p.MaterialVariant = "CL_CabinCarbon"
		p.Color = Color3.fromRGB(38, 38, 40)
	elseif string.sub(name, 1, 10) ~= "Body_Paint" then
		local s = Instance.new("SurfaceAppearance")
		s.ColorMap, s.NormalMap, s.MetalnessMap, s.RoughnessMap = step(1), FLAT, step(look.metal), step(look.rough)
		s.Color = p.Color
		s.Parent = p
	end
end

function CB.build(id: string, ax: { number }): string
	local D, out = CB.data[id], {}
	local hold = game.ServerStorage.NewCarHolding[id]
	local meshes = {}
	for _, d in hold:GetDescendants() do
		if d:IsA("MeshPart") then
			meshes[d.Name] = d
		end
	end
	CB.drop(id)
	local body, open = Instance.new("Model"), Instance.new("Model")
	body.Name, open.Name = id, id .. "@doors"
	open:SetAttribute("CarId", id)
	open:SetAttribute("Doors", true)
	local doors = Instance.new("Folder")
	doors.Name = "Doors"
	doors.Parent = open
	for side, d in D.doors do
		local m = Instance.new("Model")
		m.Name = "Door_" .. side
		m.Parent = doors
		local axis = at(d.axis).Unit
		local back = axis:Cross(if math.abs(axis.Y) < 0.9 then Vector3.yAxis else Vector3.zAxis).Unit
		local h = Instance.new("Part")
		h.Name = "Hinge"
		h.Size = Vector3.one * 0.05
		h.Transparency = 1
		h.Anchored, h.CanCollide, h.CanQuery, h.CanTouch = true, false, false, false
		h.CFrame = CFrame.fromMatrix(at(d.hinge), axis, back:Cross(axis).Unit, back)
		h:SetAttribute("Open", d.open)
		h.Parent = m
	end
	for _, r in D.parts do
		local src = meshes[r.key]
		if not src then
			table.insert(out, "MISSING " .. r.key .. " " .. r.name)
			continue
		end
		local lo, hi = at(r.box[1]), at(r.box[2])
		local size = Vector3.new(math.abs(hi.X - lo.X), math.abs(hi.Y - lo.Y), math.abs(hi.Z - lo.Z))
		local real = src.MeshSize
		local k = real.Magnitude / size.Magnitude
		if (real / k - size).Magnitude > 0.004 then
			table.insert(out, string.format("SHAPE %s %s: mesh %s, box %s", r.key, r.name, tostring(real / k), tostring(size)))
		end
		local p = src:Clone() :: MeshPart
		p:ClearAllChildren()
		p.Name = r.name
		p.Size = size
		p.CFrame = CFrame.new((lo + hi) / 2)
		dress(p, r.name, r.look)
		if r.set == "door" then
			p:SetAttribute("Door", r.door)
			p.Parent = doors["Door_" .. r.door]
		elseif r.set == "open" then
			p.Parent = open
		else
			p.Parent = body
			if r.set == "both" then
				p:Clone().Parent = open
			end
		end
	end
	for _, m in { body, open } do
		local w = Instance.new("Model")
		w.Name = "Wheels"
		w.Parent = m
		for c, s in { FL = { -1, 2 }, FR = { 1, 2 }, RL = { -1, 3 }, RR = { 1, 3 } } do
			local g = Instance.new("Model")
			g.Name = c
			g.Parent = w
			local t = Instance.new("Part")
			t.Name = c .. "_Tyre"
			t.Shape = Enum.PartType.Cylinder
			t.Size = Vector3.new(ax[6], ax[5], ax[5])
			t.CFrame = CFrame.new(s[1] * ax[1], ax[4], ax[s[2]])
			t.Anchored, t.CanCollide = true, false
			t.Color = Color3.fromRGB(20, 20, 20)
			t.Parent = g
		end
		m.Parent = game.ReplicatedStorage.CarModels
	end
	table.insert(out, string.format("%s: %d parts, with doors %d", id, #body:GetDescendants(), #open:GetDescendants()))
	return table.concat(out, "\n")
end

function CB.drop(id: string)
	for _, n in { id, id .. "@doors" } do
		local m = game.ReplicatedStorage.CarModels:FindFirstChild(n)
		if m then
			m:Destroy()
		end
	end
end

return CB
