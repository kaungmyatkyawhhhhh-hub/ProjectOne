--!strict
--[[ Sule30 (Edit; 31 Dec 2026, owner: "famous buildings should get exact identical looks as real life"). Puts in Sule Pagoda's new ring of
	shops, four gates, the north-east terrace and its tree (tools/yangon/city/sule30.py) and takes the old ring out.
	W = loadstring(text)()  W.go(newModelId, cutModelId, ids)  W.undo()
	ids = picture ids by file name: { tile=, tile_n=, tile_r=, shop=, shop_e=, shop_r=, misc=, misc_e=, misc_r=, gold=, gold_n=, gold_r=, gold_m=, gold_e=, cut=, cut_e=, cut_r= }
	Old parts are kept in ServerStorage.Sule30Old until the look is approved (then delete that folder: the place is near its size limit).
	Generated: change build/famous30/sule/work/Sule30.template.luau, then run make_luau.py. ]]
local CS, IS, SS = game:GetService("CollectionService"), game:GetService("InsertService"), game:GetService("ServerStorage")
local V, C3 = Vector3.new, Color3.fromRGB
local CX, CZ, G = 35996, 45118, 19.7 -- the island's middle, the pavement's top
local OLD = V(35993.224, 18.467, 45130.826) -- where the old glb had the stupa's foot
local NEW: any = {CUT={{35996.000,44.995,45118.000},{261.400,50.390,261.400}},GLD={{35996.000,44.600,45118.000},{246.226,16.700,246.226}},GTF={{35996.000,53.450,45118.000},{261.500,67.500,261.500}},GTG={{35996.000,56.300,45118.000},{262.000,73.200,262.000}},GTR={{35996.000,54.050,45118.000},{260.200,31.900,260.200}},MSC={{35996.000,33.700,45118.000},{258.011,28.000,258.011}},SHP={{35996.000,29.050,45118.000},{252.452,18.700,252.452}},TRE={{36044.572,48.539,45010.310},{42.073,29.924,38.553}},WHT={{35996.000,30.925,45118.000},{257.382,22.450,257.382}}}
local CUT: any = {GLD={{35993.224,78.917,45130.826},{110.616,99.300,110.616}},MAR={{35996.000,29.267,45118.000},{215.800,0.000,215.800}}}
-- pictures, night strength (FacadeNight + Glow: seen all day, shines with the street lamps), shadow
local LOOK: any = {
	WHT = { c = "tile", n = "tile_n", r = "tile_r" },
	SHP = { c = "shop", r = "shop_r", e = "shop_e", glow = 1.1 },
	MSC = { c = "misc", r = "misc_r" },
	GLD = { c = "gold", n = "gold_n", r = "gold_r", m = "gold_m" },
	GTG = { c = "gold", n = "gold_n", r = "gold_r", m = "gold_m", e = "gold_e", glow = 1.2 },
	GTF = { c = "misc", r = "misc_r", e = "misc_e", glow = 1.5 },
	GTR = { c = "gold", n = "gold_n", r = "misc_r" },
	CUT = { c = "cut", r = "cut_r", e = "cut_e", glow = 1.0, clear = true },
	TRE = { c = "cut", r = "misc_r", clear = true },
}
local M = {}

local function shape(p: any, size: any, at: Vector3)
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.CollisionFidelity, p.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic
	p.Size, p.CFrame = V(unpack(size)), CFrame.new(at)
end

local function dress(p: any, k: string, ids: any)
	local l = LOOK[k]
	for _, x in p:GetChildren() do
		if x:IsA("SurfaceAppearance") then x:Destroy() end
	end
	p.TextureID, p.Color, p.Material = "", C3(255, 255, 255), Enum.Material.SmoothPlastic
	p.DoubleSided, p.CastShadow = l.clear == true, true
	if l.clear or k == "GTG" or k == "GLD" then p.RenderFidelity = Enum.RenderFidelity.Precise end -- thin pieces must not melt far away
	local id = function(n: string) return "rbxassetid://" .. assert(ids[n], "no picture id for " .. n) end
	local s: any = Instance.new("SurfaceAppearance")
	s.ColorMap, s.RoughnessMap = id(l.c), id(l.r)
	if l.n then s.NormalMap = id(l.n) end
	if l.m then s.MetalnessMap = id(l.m) end
	if l.clear then s.AlphaMode = Enum.AlphaMode.Transparency end
	if l.e then
		s.EmissiveMaskContent = Content.fromUri(id(l.e))
		s.EmissiveStrength, s.EmissiveTint = 0, C3(255, 206, 128)
		p:SetAttribute("Glow", l.glow)
	end
	s.Parent = p
	if l.e then CS:AddTag(p, "FacadeNight") end
end

-- a frame on the island: bearing from north, clockwise; -Z looks out over the road
local function at(deg: number, r: number, y: number, u: number?): CFrame
	local a = math.rad(deg)
	local out = V(math.sin(a), 0, -math.cos(a))
	local p = V(CX, G + y, CZ) + out * r + V(-math.cos(a), 0, -math.sin(a)) * (u or 0)
	return CFrame.lookAt(p, p + out)
end

local function solid(home: Instance, cf: CFrame, size: Vector3, class: string?)
	local p: any = Instance.new(class or "Part")
	p.Name, p.Anchored, p.Transparency, p.CastShadow, p.CanTouch = "Solid", true, 1, false, false
	p.Size, p.CFrame, p.Parent = size, cf, home
end

local function collision(home: Instance)
	local PHI, Q = 10.56, 68.88
	local TE = 90 - PHI - Q * (4 * 10.3 + 2 * 6.7) / (12 * 10.3 + 5 * 6.7) -- where the terrace ends and the two bay pairs begin
	local function arc(a: number, b: number, n: number, r0: number, r1: number, y0: number, y1: number)
		local d = (b - a) / n
		for i = 1, n do
			solid(home, at(a + (i - 0.5) * d, (r0 + r1) / 2, (y0 + y1) / 2), V(2 * r1 * math.tan(math.rad(d / 2)), y1 - y0, r1 - r0))
		end
	end
	for q = 1, 3 do arc(q * 90 + PHI, q * 90 + PHI + Q, 9, 107, 128.4, 0, 24) end
	arc(TE, 90 - PHI, 4, 107, 128.4, 0, 24)
	arc(PHI, TE, 6, 107, 121.4, 0, 9.35)
	arc(PHI, TE, 6, 120.8, 121.4, 9.35, 11.3)
	arc(PHI, TE, 6, 129.4, 130, 0, 8.4)
	solid(home, at(PHI + (TE - PHI) * 0.72, 113.5, 15), V(8, 12, 8))
	solid(home, at(PHI + (TE - PHI) * 0.3, 119, 7), V(4, 14, 4))
	for i = 0, 7 do solid(home, CFrame.new(CX, 27.767, CZ) * CFrame.Angles(0, math.rad(22.5 * i), 0), V(42.8, 3, 215.6)) end -- the yard floor
	for q = 0, 3 do
		local d = q * 90
		solid(home, at(d, 118.2, 4.7) * CFrame.Angles(0, 0, 0), V(15.8, 9.4, 20.4), "WedgePart") -- the steps, up towards the yard
		solid(home, at(d, 117, 19), V(38, 8, 18))
		for _, s in { -1, 1 } do
			solid(home, at(d, 116.8, 7.5, s * 13.45), V(11, 15, 18.4))
			solid(home, at(d, 129.55, 4, s * 16.2), V(14.2, 8, 0.7))
			solid(home, at(d, 130, 4.3, s * 7.5), V(3, 8.6, 1.4))
		end
		solid(home, at(d, 130.2, 11), V(18.4, 5, 1))
	end
end

local function keep(p: Instance, box: Instance)
	local h = Instance.new("ObjectValue")
	h.Name, h.Value, h.Parent = "Home", p.Parent, p
	p.Parent = box
end

function M.go(newId: number, cutId: number, ids: any): string
	local sule = (workspace :: any).Yangon1to1.Landmarks.Sule
	assert(not SS:FindFirstChild("Sule30Old") and not sule:FindFirstChild("Ring30"), "already in: undo() first")
	for _, l in LOOK do for k, n in l do if type(n) == "string" then assert(ids[n], "no picture id for " .. n .. " (" .. k .. ")") end end end
	local vis, col = sule.Visual, sule.Collision
	local function old(prefix: string): any
		for _, d in vis:GetDescendants() do if d:IsA("MeshPart") and string.match(d.Name, "^" .. prefix .. "_sules%d+") then return d end end
		return nil
	end
	local note: { string } = {}
	local gld, mar = assert(old("GLD"), "no GLD_sules mesh"), assert(old("MAR"), "no MAR_sules mesh")
	-- the old model may have been moved since its glb was written: measure it on a mesh that is not touched here
	local d = gld.Position - V(35998.76, 73.74, 45119.25)
	if d.Magnitude > 0.3 then table.insert(note, "old model stands " .. tostring(d) .. " from its glb; the stupa's mesh follows it") end
	if d.Magnitude > 6 then error("Sule was moved or its GLD mesh was already cut: " .. tostring(d) .. ". Look first.") end
	local a, b = IS:LoadAsset(newId), IS:LoadAsset(cutId)
	local home, count = Instance.new("Model"), 0
	home.Name = "Ring30"
	for _, p: any in a:GetDescendants() do
		local k = p:IsA("MeshPart") and string.match(p.Name, "^SU30_(%u+)")
		if k and NEW[k] then
			shape(p, NEW[k][2], V(unpack(NEW[k][1])))
			dress(p, k, ids)
			p.Name, p.Parent, count = k, home, count + 1
		end
	end
	local cg, cm = b:FindFirstChild("CUT_GLD", true) :: any, b:FindFirstChild("CUT_MAR", true) :: any
	if count ~= 9 or not cg or not cm then
		home:Destroy() a:Destroy() b:Destroy()
		error("the uploaded models are not complete: " .. count .. " of 9 meshes")
	end
	local box = Instance.new("Folder")
	box.Name, box.Parent = "Sule30Old", SS
	for _, e in { { gld, cg, CUT.GLD }, { mar, cm, CUT.MAR } } do -- the same part, look and tags, with the ring cut out of its mesh
		local n: any = e[1]:Clone()
		n:ApplyMesh(e[2])
		n.Name, n.Size, n.CFrame = e[1].Name .. "_cut30", V(unpack(e[3][2])), CFrame.new(V(unpack(e[3][1])) + d)
		n.Size = V(n.Size.X, math.max(n.Size.Y, 0.05), n.Size.Z)
		keep(e[1], box)
		n.Parent = home
	end
	for _, k in { "AW1", "AW2", "AW3", "BLU", "CRM", "DRK", "GLW", "ROF", "SG1", "SG2", "SG3", "SG4", "SG5", "SG6", "SHT", "WHT" } do
		local p = old(k)
		if p then keep(p, box) else table.insert(note, "no " .. k) end
	end
	for i = 1, 4 do
		local p = sule:FindFirstChild("pyatthat_" .. i, true)
		if p then keep(p, box) else table.insert(note, "no pyatthat_" .. i) end
	end
	local lamps = sule.Parent:FindFirstChild("IrlNight21Nov") -- the boards and the flat gold band of 21 Nov stand in front of the new ring
	local shops = lamps and lamps:FindFirstChild("SuleShops")
	if shops then keep(shops, box) end
	local gone = 0
	for _, p: any in col:GetDescendants() do -- old shops (19.8 high), stair ceilings (3.6), ramps, yard floor (3 high at 27.8)
		if p:IsA("BasePart") then
			local h = p.Size.Y
			local floor = math.abs(h - 3) < 0.05 and math.abs(p.Position.Y - d.Y - 27.767) < 0.2 and p.Orientation.Magnitude < 0.1
			if p:IsA("WedgePart") or math.abs(h - 19.8) < 0.05 or (math.abs(h - 3.6) < 0.05 and p.Position.Y - d.Y > 34) or floor then
				keep(p, box)
				gone += 1
			end
		end
	end
	if gone < 20 then table.insert(note, "only " .. gone .. " old collision parts found") end
	local c = Instance.new("Folder")
	c.Name, c.Parent = "Solid30", home
	collision(c)
	for q = 0, 3 do -- the warm lamp in front of every gate
		local p: any = Instance.new("Part")
		p.Name, p.Anchored, p.Transparency, p.Size, p.CFrame = "GateLamp", true, 1, V(0.2, 0.2, 0.2), at(q * 90, 134, 13)
		p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
		local l = Instance.new("PointLight")
		l.Color, l.Brightness, l.Range, l.Shadows = C3(255, 190, 110), 1.6, 34, false
		CS:AddTag(l, "LODLight")
		CS:AddTag(l, "DayOff")
		l.Parent, p.Parent = p, home
	end
	home.ModelStreamingMode = sule.ModelStreamingMode
	home.Parent = sule
	a:Destroy()
	b:Destroy()
	return "in: " .. count .. " meshes, " .. gone .. " old collision parts out; " .. table.concat(note, "; ")
end

function M.undo(): string
	local box = SS:FindFirstChild("Sule30Old")
	local sule = (workspace :: any).Yangon1to1.Landmarks.Sule
	if not box then return "nothing to undo" end
	if sule:FindFirstChild("Ring30") then sule.Ring30:Destroy() end
	for _, p in box:GetChildren() do
		local h: any = p:FindFirstChild("Home")
		if h then
			p.Parent = h.Value
			h:Destroy()
		end
	end
	local left = #box:GetChildren()
	if left == 0 then box:Destroy() end
	return "old Sule is back, " .. left .. " left over"
end

return M
