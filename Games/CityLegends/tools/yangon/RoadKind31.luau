-- RoadKind31 (31 Dec 2026, Studio Edit): writes on the invisible road boxes what the drawn road above them is, so that a car knows it (its
-- tyres' sound: client/Driving/Render, roadUnder). Concrete road (RMeshRC) -> the box's Material Concrete; gravel (RMeshRU) -> attribute Gravel.
-- Nothing you can see changes. go() runs on its own (task.spawn): read _G.RoadKind31. undo() = all Plastic again, no Gravel.
local R = workspace.Yangon1to1.Roads
local M = {}
local function boxes()
	local l = {}
	for _, p in R.Collide:GetDescendants() do
		if p.Name == "RCol" and (p:GetAttribute("RoadBox") == "R" or p:GetAttribute("RoadBox") == "D") then table.insert(l, p) end
	end
	return l
end
function M.undo()
	local n = 0
	for i, p in boxes() do
		if p.Material == Enum.Material.Concrete or p:GetAttribute("Gravel") then p.Material = Enum.Material.Plastic p:SetAttribute("Gravel", nil) n += 1 end
		if i % 5000 == 0 then task.wait() end
	end
	return n .. " boxes back"
end
function M.go(cap)
	_G.RoadKind31 = "running"
	task.spawn(function()
		local ok, why = pcall(function()
			local AS = game:GetService("AssetService")
			local grid, S = {}, 256
			for _, p in boxes() do
				local k = math.floor(p.Position.X / S) .. "," .. math.floor(p.Position.Z / S)
				grid[k] = grid[k] or {}
				table.insert(grid[k], p)
			end
			task.wait()
			local done, conc, grav, fail, tested = 0, 0, 0, 0, 0
			for _, m in R.Meshes:GetDescendants() do
				if m.Name == "RMeshRC" or m.Name == "RMeshRU" then
					if cap and done >= cap then break end
					local got, e = pcall(function() return AS:CreateEditableMeshAsync(m.MeshContent) end)
					if not got then
						fail += 1
						_G.RoadKind31Err = tostring(e)
					else
						local k = m.MeshSize / m.Size
						local h = m.Size / 2
						local lo, hi = m.Position - h, m.Position + h
						for gx = math.floor(lo.X / S), math.floor(hi.X / S) do
							for gz = math.floor(lo.Z / S), math.floor(hi.Z / S) do
								for _, p in grid[gx .. "," .. gz] or {} do
									tested += 1
									local at = m.CFrame:PointToObjectSpace(p.Position + Vector3.new(0, p.Size.Y / 2 + 3, 0))
									local tri = e:RaycastLocal(at * k, Vector3.new(0, -7, 0) * k)
									if tri then
										if m.Name == "RMeshRC" then p.Material = Enum.Material.Concrete conc += 1 else p:SetAttribute("Gravel", true) grav += 1 end
									end
									if tested % 3000 == 0 then task.wait() end
								end
							end
						end
						e:Destroy()
					end
					done += 1
					_G.RoadKind31 = string.format("running: %d meshes, %d concrete, %d gravel, %d failed", done, conc, grav, fail)
					task.wait()
				end
			end
			_G.RoadKind31 = string.format("done: %d meshes, %d tested, %d concrete, %d gravel, %d failed", done, tested, conc, grav, fail)
		end)
		if not ok then _G.RoadKind31 = "ERROR " .. tostring(why) end
	end)
	return "started"
end
return M
