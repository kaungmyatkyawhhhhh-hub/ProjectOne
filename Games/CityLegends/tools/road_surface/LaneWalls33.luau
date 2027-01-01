--[[ Traffic that drives through a barrier (Studio, Edit; 1 Jan 2027).   L = loadstring(text)()  L.go()  then L.say() until fin.
Every lane is felt 2.2 studs over the road; what stands in the way and is not floor is listed, one line per 80 studs. ]]
local L = { fin = false, hits = {}, tot = 0, err = nil }
function L.go()
	task.spawn(function()
		local ok, e = pcall(function()
			local rp = RaycastParams.new()
			rp.FilterType, rp.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
			rp.FilterDescendantsInstances = { workspace.Terrain }
			local by, clock = {}, os.clock()
			for k = 1, 30 do
				local m = game.ReplicatedStorage.Shared:FindFirstChild("YangonLanes1to1_" .. k)
				if not m then continue end
				for li, l in loadstring(m.Source)().lanes do
					local a = l.pts
					for j = 1, #a - 5, 3 do
						L.tot += 1
						local A, B = Vector3.new(a[j], a[j + 1] + 2.2, a[j + 2]), Vector3.new(a[j + 3], a[j + 4] + 2.2, a[j + 5])
						local r = workspace:Raycast(A, B - A, rp)
						local rb = r and r.Instance:GetAttribute("RoadBox")
						if r and r.Normal.Y < 0.5 and (rb == nil or rb == "W") then
							local key = math.floor(r.Position.X / 80) .. "_" .. math.floor(r.Position.Z / 80)
							if not by[key] then
								by[key] = { n = 0, road = l.road, p = r.Position, i = r.Instance, l = {} }
								table.insert(L.hits, by[key])
							end
							by[key].n += 1
							by[key].l[k .. "/" .. li .. "@" .. j] = true
						end
						if os.clock() - clock > 0.02 then task.wait() clock = os.clock() end
					end
				end
			end
		end)
		L.fin, L.err = true, if ok then nil else e
	end)
end
function L.say(): string
	local o = { "fin " .. tostring(L.fin) .. " " .. tostring(L.err) .. ", pieces " .. L.tot .. ", places " .. #L.hits }
	for _, h in L.hits do
		local s, c = "", 0
		for q in h.l do c += 1 if c < 4 then s ..= q .. " " end end
		table.insert(o, string.format("%s x%d (%.0f,%.0f,%.0f) %s| %s/%s %.0f,%.0f,%.0f", h.road, h.n, h.p.X, h.p.Y, h.p.Z, s, h.i.Parent.Parent.Name .. "/" .. h.i.Parent.Name, h.i.Name, h.i.Size.X, h.i.Size.Y, h.i.Size.Z))
	end
	return table.concat(o, "\n")
end
return L
