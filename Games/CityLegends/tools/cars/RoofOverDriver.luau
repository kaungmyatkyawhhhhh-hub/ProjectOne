--[[
	RoofOverDriver (Studio, Edit; 27 Dec 2026). The driver's hair came out through the roof of the Nisun 350Z: the game only
	knows a car's full height, but the drawn roof slopes down behind the driver.
	Builds every car as players see it (never parented, so nothing of it can land in a save), shoots rays down on the real meshes
	over the driver's head and says how high the roof is there, seen from the car's root (= DriverBody's space).

	local R = loadstring(...)()   R.one("nisun_350z") -> row { roof, hits, ... }   R.say(row) -> one line
	All cars: a task.spawn loop over the models with R.one, about 12 s each (it goes on while a Play runs).
	Result: src/shared/RoofLine.lua = row.roof, the lowest of the 12 samples, only where at least 9 hit (no roof = no row).
]]
local AS = game:GetService("AssetService")
local RS = game:GetService("ReplicatedStorage")
local Shared = RS:FindFirstChild("Shared")
local Client = game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("Client")
local R = { rows = {}, meshes = {}, SPOTS = {} }
for _, x in { -0.35, 0, 0.35 } do
	for _, z in { -0.3, 0, 0.35, 0.7 } do
		table.insert(R.SPOTS, Vector3.new(x, 0, z))
	end
end

function R.one(id: string)
	local Cars = require(Shared.Cars)
	local CarBuilder = require(Shared.CarBuilder)
	local CarSkin = require(Client.CarSkin)
	local model = CarBuilder.build(Cars.get(id), { interior = true, lights = false, anchored = true })
	model:PivotTo(CFrame.new(0, 100, 0))
	if not model:GetAttribute("CarId") then
		model:SetAttribute("CarId", id)
	end
	local skinned = CarSkin.apply(model, false, false)
	local root = model.PrimaryPart
	local eye = (model:GetAttribute("Eye") or Vector3.new(-1.3, 1, 0)) + Vector3.new(0, 0, 0)
	local roof, count, over = {}, 0, {}
	for _, p in model:GetDescendants() do
		if p:IsA("MeshPart") and p.Transparency < 0.97 then
			local rel = root.CFrame:ToObjectSpace(p.CFrame)
			local s, r = p.Size / 2, rel.Rotation
			local h = Vector3.new(
				math.abs(r.RightVector.X) * s.X + math.abs(r.UpVector.X) * s.Y + math.abs(r.LookVector.X) * s.Z,
				math.abs(r.RightVector.Y) * s.X + math.abs(r.UpVector.Y) * s.Y + math.abs(r.LookVector.Y) * s.Z,
				math.abs(r.RightVector.Z) * s.X + math.abs(r.UpVector.Z) * s.Y + math.abs(r.LookVector.Z) * s.Z
			)
			local c = rel.Position
			if c.Y + h.Y > eye.Y + 0.35 and math.abs(c.X - eye.X) < h.X + 0.4 and eye.Z + 0.75 > c.Z - h.Z and eye.Z - 0.35 < c.Z + h.Z then
				local ok, em = pcall(function()
					return AS:CreateEditableMeshAsync(Content.fromUri(p.MeshId))
				end)
				if ok and em then
					count += 1
					local k = p.MeshSize / p.Size
					for i, at in R.SPOTS do
						local from = rel:PointToObjectSpace(Vector3.new(eye.X + at.X, 6, eye.Z + at.Z)) * k
						local to = rel:PointToObjectSpace(Vector3.new(eye.X + at.X, eye.Y + 0.35, eye.Z + at.Z)) * k
						local _, hit = em:RaycastLocal(from, to - from)
						if hit then
							local y = (rel * (hit / k)).Y
							if not roof[i] or y > roof[i] then
								roof[i], over[i] = y, p.Name
							end
						end
					end
					em:Destroy()
				end
			end
		end
	end
	local low, n, name = math.huge, 0, ""
	for i in R.SPOTS do
		if roof[i] then
			n += 1
			if roof[i] < low then
				low, name = roof[i], over[i]
			end
		end
	end
	local row = {
		id = id, skinned = skinned, eye = eye, height = model:GetAttribute("Height"), hits = n, meshes = count,
		roof = if n >= 9 then low else nil, part = name,
	}
	model:Destroy()
	return row
end

function R.say(row)
	return string.format("%s skin %s half %.2f eye %.2f %.2f %.2f roof %s hits %d of %d meshes %d (%s)", row.id, tostring(row.skinned), (row.height or 0) / 2,
		row.eye.X, row.eye.Y, row.eye.Z, if row.roof then string.format("%.2f", row.roof) else "none", row.hits, #R.SPOTS, row.meshes, row.part)
end

return R
