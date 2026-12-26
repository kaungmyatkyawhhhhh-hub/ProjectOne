--[[
	RoadVerge26 (Studio, Edit; 26 Dec 2026): streets that stood on a wall. RoadVerge05 (16 Nov) raised the grass to the pavement in
	most of the city; about 27,000 of 697,000 edge points still had the ground 2 to 10 studs under the road edge.
	Only those edges: grass up to 0.5 under the pavement top, level for a few studs, then down 0.4 per stud. Never over or
	under a road box, near a bridge or ramp (BRIDGE: 64-stud squares from bridge.npz; 5 letters a run: x, z, length, base 36), under a building, over water, and never more
	than 9 studs up. Only raises. After it: RoadTerrainPoke / the trim in RoadVerge05 for the boxes it touched.
	local V = loadstring(source)()
	V.run(false)  counts only      V.run(true)  fills; V.boxes = the road boxes it worked for
]]
local BRIDGE = "7h7i27h7m17i7i57j7i57k7h67l7h57m7h57n7h47o7h47p7h37q7h37r7g47s7g37t7g27u7g27v7g27w7h19y8t59z8t9a08uba18y7a2923amgldangldaogldascl1atcj3atd72auci4aud73avch4avcx2avd73awcg4awcx2awd83axcf4axcx3axd93ayce4aycy2ayd94azcd4azcy2azda3b0cc4b0cy2b0db3b1cb4b1cy2b1dc3b2ca4b2cy2b2dc3b3c94b3cx2b3dd3b4c93b4cx2b4de3b4g61b5cx2b5de4b5g61b6cx2b6df4b6g61b7cx2b7dg3b7g61b8cx1b8dh2b8g61b9cx1b9g61bag61bbg61bcg61bdg61beg61bfg61bgg61bnhb2boha3bpha2bqbyabqha2brbvgbrha2bsbs9bsc5absh93btbr7btc8bbth92bubr4buccbbuh92bvcg9bvh83bwcj6bwh82bxcn2bxh82byh82c5hn2c5hu1c6hn8c7hn8c8hp3clf74cmf77cnf99cofc9cohs2cpfg9cphs5cqfjacqhs8crfn8crhv9csfr4cshy8cti26cui53cvi62cwi71d1ji1d2jh2d3jh2d4jh2d5ji1d6ji1d7ji1d8ji2d9ji2daji2dbjj2dcjj2ddi03ddjk2ddkw2dehz8dejk2deks6dfhzbdfjl2dfkp9dgi28dgjl3dgkl9dhi55dhjm2dhkhadii82dijm3dikd9djjn2djk99dkjn3dkk59dljo2dlk19dmjo4dmjx9dnjpedoj0zdpj0vdqj07dqjr2drjr3dsjs2dtjs3dujt2dvjt3dwju2dxju2dyjv1dzjv2e0jv2e1jv2e2jw1e3if9e3jw1e4if9e4jw1e5jw1e6jw1e7jw1e8jw1e9jw1eajw1ebjw1ecjw1edjw2eejw2efjw2egjw2euifbevifbewifbexc9deyc4kezc4mf0c44f0cl6f0eq4f1co3f1eo8f2enbf3em5f3eu5f4el4f4ev7f5ek4f5ex6f5ff3f6ej4f6ez6f6fd6f7ej3f7f1if8ej2f8f3gf9f4af9fh1fmihbfnihbfoihbfpigcfqig3g0iy7g1ivag2ivag98h1ga8g2gb8g2gc8f2gd8f2ge8e2gf8d3gg8d2gh8c3gi8c2gsik9gtifeguifegvdk2gvih1gwdk3gxdk5gydl5gzdn4h0do5h1dp5h2dr4h3ds5h4dt5h5dv4h6dw5h7dx5h8dy5h9e05hae17haeg5hbe3ihce5ghde3bhee17hfdy7hgdv8hhdrahidgjhjdgfhkdgahyhi1hzhi5i0hi7i1hj8i2hm6i3hp3ibd02icd02id6t1idd02ie6s3ied02if6r4ifd02ig6q5igcz3ih6p5ihcz3ii6o5iicz3ij6n5ijcy3ik6n4ikcy3il6o2ilcy3imcy2incz1iqex1irew3isew3itex2iuex2ivex3iwey2ixey2iyey3izey3j0ez3j1ez3j2f02jif96jj871jjda1jjf3cjk863jkd93jkf0cjl854jld94jley8jm844jmd94jmey4jn834jnda4jo824jodb4jp805jpdc4jq7z5jqdd4jr7x5jrde4js7v6jsde5jt7u5jtdg3ju7t5judh2jv7t3jvdi1jw7t2k8ecak9e7fkae7fkbe7fm19q1m29p3m39p3m49p3m59p3m69p3m79q2m89q3m99q3ma9r2mb9r2mc9r2md9r2me9r2mi7x2mj7x3mk7y2ml7y3mm7z2mn7z3mn8u2mo7z3mo8r5mp803mp8o8mq803mq8m8mr812mr8l6ms813ms8l4mt822mu822n7ci2n8ci2n9ch3nacg3nbcg2nccf3ndcf2nece3nfce2ngcd2ngdk1nhcc3nhdk4nicc2nidk7njcb3njdl8nkcb2nkdo8nlcc1nldr7nmdu4nndw2"
local M = { boxes = {} }
local LO, HI = 1.5, 9
local FLAT, FLAT_R, REACH, SLOPE = 5, 12, 34, 0.4

local near = {}
for a, b, n in BRIDGE:gmatch("(%w%w)(%w%w)(%w)") do
	for k = 0, tonumber(n, 36) do near[tonumber(a, 36) * 100000 + tonumber(b, 36) + k] = true end
end
local function bridge(x, z) return near[(x // 64) * 100000 + z // 64] == true end
M.bridge = bridge

function M.run(go)
	local T, Y = workspace.Terrain, workspace.Yangon1to1
	local C = Y.Roads.Collide
	local function only(l) local p = RaycastParams.new() p.FilterType = Enum.RaycastFilterType.Include p.FilterDescendantsInstances = l return p end
	local both, road, ground = only({ T, C }), only({ C }), only({ T })
	ground.IgnoreWater = false
	both.IgnoreWater = false
	local keep = {}
	for _, n in { "Landmarks", "Pagodas", "Buildings", "Interiors", "CarCare", "Walkable", "Parks" } do local f = Y:FindFirstChild(n) if f then table.insert(keep, f) end end
	local house = only(keep)
	local last = os.clock()
	local function rest() if os.clock() - last > 0.1 then task.wait() last = os.clock() end end
	local target, edges = {}, 0
	M.boxes = {}
	for _, b in C:GetChildren() do
		local k = b:GetAttribute("RoadBox")
		if (k == "P" or k == "R") and not bridge(b.Position.X, b.Position.Z) then
			local s, cf = b.Size, b.CFrame
			local across, w, len = cf.RightVector, s.X, s.Z
			if s.X > s.Z then across, w, len = cf.LookVector, s.Z, s.X end
			across = Vector3.new(across.X, 0, across.Z).Unit
			local along = Vector3.new(-across.Z, 0, across.X)
			local flat = k == "R" and FLAT_R or FLAT
			local hit = false
			local parts = math.max(1, math.round(len / 8))
			for _, side in { -1, 1 } do
				for i = 1, parts do
					local v = ((i - 0.5) / parts - 0.5) * len
					local e = b.Position + across * (side * w / 2) + along * v
					local n = cf.UpVector
					local top = b.Position.Y + s.Y / 2 - ((e.X - b.Position.X) * n.X + (e.Z - b.Position.Z) * n.Z) / n.Y + (k == "R" and 0.45 or 0)
					local at = e + across * (side * 3)
					local r = workspace:Raycast(Vector3.new(at.X, top + 4, at.Z), Vector3.new(0, -24, 0), both)
					local d = r and r.Instance == T and r.Material ~= Enum.Material.Water and top - r.Position.Y
					if d and d > LO and d < HI then
						hit = true
						edges += 1
						-- the grass cells in front of this bit of edge
						for u = 1, REACH, 2 do
							for q = -len / parts / 2, len / parts / 2, 2 do
								local p = e + across * (side * u) + along * q
								local t = top - 0.5 - math.max(0, u - flat) * SLOPE
								local key = (p.X // 4) * 100000 + p.Z // 4
								if not target[key] or t > target[key] then target[key] = t end
							end
						end
					end
				end
			end
			if hit then table.insert(M.boxes, b) end
		end
		rest()
	end
	local cells, filled, up, vol = 0, 0, 0, 0
	M.sample = {}
	for key, t in target do
		cells += 1
		local x, z = (key // 100000) * 4 + 2, (key % 100000) * 4 + 2
		if not bridge(x, z) and not workspace:Raycast(Vector3.new(x, t + 30, z), Vector3.new(0, -60, 0), road) and not workspace:Raycast(Vector3.new(x, t + 300, z), Vector3.new(0, -400, 0), house) then
			local clear = true
			for _, o in { { 2, 2 }, { -2, 2 }, { 2, -2 }, { -2, -2 } } do
				if workspace:Raycast(Vector3.new(x + o[1], t + 30, z + o[2]), Vector3.new(0, -60, 0), road) then clear = false break end
			end
			local g = workspace:Raycast(Vector3.new(x, t + 20, z), Vector3.new(0, -60, 0), ground)
			if g and g.Material ~= Enum.Material.Water and t - g.Position.Y > 0.4 and t - g.Position.Y < HI then
				-- beside a road box the column stays lower, so the grass can't swell over the asphalt
				local f = t - (clear and 2 or 2.6)
				filled += 1
				up = math.max(up, t - g.Position.Y)
				vol += t - g.Position.Y
				if filled % 400 == 1 then table.insert(M.sample, Vector3.new(x, t, z)) end
				if go then
					local bot = g.Position.Y - 4
					T:FillBlock(CFrame.new(x, (f + bot) / 2, z), Vector3.new(4, math.max(0.5, f - bot), 4), Enum.Material.Grass)
				end
			end
		end
		rest()
	end
	return string.format("%d edge bits, %d road boxes, %d squares looked at, %d %s, highest %.1f, mean %.1f studs", edges, #M.boxes, cells, filled, go and "raised" or "would be raised", up, vol / math.max(1, filled))
end
return M
