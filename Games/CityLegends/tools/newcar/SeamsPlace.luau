-- SeamsPlace.luau (28 Dec 2026): puts the paint strips of tools/newcar/seams.py behind the hairline cracks of a car (Edit).
--   S = loadstring(_G.Pack.SeamsPlace)()  S.data = loadstring(_G.Pack.SeamsData)()
--   S.run("bentz_cla45", assetId)   S.undo("bentz_cla45")
local S = {}
local function each(id, fn)
	for _, s in { "", "@doors" } do
		local m = game.ReplicatedStorage.CarModels:FindFirstChild(id .. s)
		if m then
			fn(m, s ~= "")
		end
	end
end
function S.undo(id)
	local n = 0
	each(id, function(m)
		for _, d in m:GetDescendants() do
			if d:GetAttribute("Seam27") then
				d:Destroy()
				n += 1
			end
		end
	end)
	return n
end
function S.run(id, asset)
	S.undo(id)
	local pack = game:GetService("InsertService"):LoadAsset(asset)
	local out = {}
	each(id, function(m, doors)
		for name, r in S.data[id] do
			local mesh = pack:FindFirstChild(name, true)
			local own = doors and r.door ~= ""
			local box = if own then m:FindFirstChild("Door_" .. r.door:sub(2), true) else m
			local want, size, off = r.ref, r.refsize, r.off
			if r.door ~= "" and not doors then
				want, size, off = r.bref, r.brefsize, r.boff
			end
			local ref, best
			for _, d in if box then box:GetChildren() else {} do
				if d:IsA("MeshPart") and d.Name:find("^Body_Paint") and d.Name == want:gsub("^D[LR]2?__", "") then
					local e = (d.Size - Vector3.new(size[1], size[2], size[3])).Magnitude
					if not best or e < best then
						ref, best = d, e
					end
				end
			end
			if not (mesh and ref) or best > 0.012 then
				table.insert(out, string.format("%s %s: NO (%s, %s, off by %.3f)", m.Name, name, tostring(mesh), want, best or -1))
				continue
			end
			local p = mesh:Clone()
			for _, d in p:GetChildren() do
				d:Destroy()
			end
			p.Name = "Body_Paint_Seam"
			p.Size = Vector3.new(r.size[1], r.size[2], r.size[3])
			-- half a turn: Roblox turns an imported glb round (front is +Z there)
			p.CFrame = CFrame.new(ref.Position + Vector3.new(off[1], off[2], off[3])) * CFrame.Angles(0, math.pi, 0)
			p.Color, p.Material, p.MaterialVariant, p.Reflectance = ref.Color, ref.Material, ref.MaterialVariant, ref.Reflectance
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = ref.Anchored, ref.CanCollide, ref.CanTouch, ref.CanQuery, ref.Massless
			p.CastShadow = false
			p.RenderFidelity = Enum.RenderFidelity.Precise
			p.CollisionFidelity = Enum.CollisionFidelity.Box
			for _, d in ref:GetChildren() do
				if d:IsA("SurfaceAppearance") then
					d:Clone().Parent = p
				end
			end
			p:SetAttribute("Seam27", true)
			p.Parent = ref.Parent
			table.insert(out, string.format("%s %s ok, off by %.4f, turned %s", m.Name, name, best, tostring(ref.CFrame.Rotation ~= CFrame.identity)))
		end
	end)
	pack:Destroy()
	return table.concat(out, "\n")
end
return S
