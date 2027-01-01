--[[ Traffic through barriers, links between lanes too (Studio, Edit; 1 Jan 2027).
L = loadstring(text)()  L.go()  L.say() until fin. Feels every piece and link that traffic uses, 2.2 studs over the road.
0 hits is right. Hits go into YangonDeckFix.SHUT; where a closed lane strands more than 8 pieces, a CHANGE row into the lane beside it. ]]
local L = { fin = false, n = 0, hits = {}, err = nil }
function L.go(modules: any?)
	task.spawn(function()
		local ok, e = pcall(function()
			local copy = game.ReplicatedStorage.Shared:Clone() -- (a fresh copy: require keeps the old one)
			copy.Parent = game.ReplicatedStorage
			copy.Name = "_LaneShut"
			local g = require(copy.RivieraTraffic).build()
			L.g = g
			copy:Destroy()
			local rp = RaycastParams.new()
			rp.FilterType, rp.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
			rp.FilterDescendantsInstances = { workspace.Terrain }
			local at = {}
			for li, row in g.rows do for k, s in row do at[s] = { li, k } end end
			local dead = {}
			for _, s in g.dead or {} do dead[s] = true end
			local led = {} -- (a link nothing leads into is never driven)
			for _, s in g.all do for _, x in s.next do led[x] = true end end
			local clock = os.clock()
			for _, s in g.all do
				if #s.next > 0 and (s.kind == "lane" or led[s]) and not dead[s] and not s.cliff and s.p0.X > 12000 then
					L.n += 1
					local p = { s.p0 }
					if s.kind == "turn" then
						for i = 1, 8 do local t = i / 8 local u = 1 - t p[#p + 1] = s.p0 * (u * u) + s.p1 * (2 * u * t) + s.p2 * (t * t) end
					else
						p[2] = s.p2
					end
					for i = 1, #p - 1 do
						local a, b = p[i] + Vector3.yAxis * 2.2, p[i + 1] + Vector3.yAxis * 2.2
						local r = workspace:Raycast(a, b - a, rp)
						local rb = r and r.Instance:GetAttribute("RoadBox")
						if r and r.Normal.Y < 0.5 and (rb == nil or rb == "W") then
							table.insert(L.hits, { s = s, p = r.Position, at = at[s] or at[s.next[1]], i = r.Instance })
							break
						end
					end
					if os.clock() - clock > 0.03 then task.wait() clock = os.clock() end
				end
			end
		end)
		L.fin, L.err = true, if ok then nil else e
	end)
end
function L.say(): string
	local o = { "fin " .. tostring(L.fin) .. " " .. tostring(L.err) .. ", felt " .. L.n .. ", hits " .. #L.hits }
	for i, h in L.hits do
		if i > 40 then break end
		table.insert(o, string.format("%s %.0f,%.0f,%.0f lane %s/%s %s", h.s.kind, h.p.X, h.p.Y, h.p.Z, tostring(h.at and h.at[1]), tostring(h.at and h.at[2]), h.i.Name))
	end
	return table.concat(o, "\n")
end
return L
