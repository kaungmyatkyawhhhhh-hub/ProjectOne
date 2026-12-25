--[[
	ShwedagonLook (26 Dec 2026): Shwedagon's trees, walls and roofs.
	  trees   124 "HillTree" lollipops and the crowns of 13 "Bodhi" trees out; the kit's own broadleaf trees in, as
	          streamed data (ReplicatedStorage.YgnKit.Data_SHG, YangonKitStream) with far looks (Green.Far.Cell_SHG,
	          attribute T), the way People's Park does it. Fewer, bigger crowns: the hill is thickly wooded in photos.
	  paint   the big white walls, brown roofs and marble floors were plain SmoothPlastic: painted render, painted sheet,
	          marble, a step darker than white (200+ burns out to paper in the noon sun)
	  gold    the main stupa keeps the 21 Nov gold (226,222,245): the paler one made it duller than the small stupas round it
	Run in Edit; RUN on the last lines. Undo for the trees: tools/yangon/landmarks3d/shwedagon3d.py makes the old ones.
]]
local RS = game:GetService("ReplicatedStorage")
local rgb = Color3.fromRGB
local M = {}

local function lm(): Instance
	return workspace.Yangon1to1.Landmarks.Shwedagon
end

M.PAINT = { -- the group at the end of a mesh's name -> material, variant, colour
	WHITE = { Enum.Material.Plaster, "YgnRenderPainted", rgb(224, 222, 215) },
	ROOF = { Enum.Material.Metal, "YgnSteelPainted", rgb(118, 56, 40) },
	MARBLE = { Enum.Material.Marble, "YgnMarbleWhite", rgb(188, 187, 184) },
}

function M.paint(): string
	local n = {}
	for _, p in lm():GetDescendants() do
		if p:IsA("MeshPart") and p.Material == Enum.Material.SmoothPlastic then
			local g = string.match(p.Name, "_(%u+)_%d+$") or string.match(p.Name, "_(%u+)$")
			local look = g and M.PAINT[g]
			if look then
				p:SetAttribute("Before26DecColor", p.Color)
				p.Material, p.MaterialVariant, p.Color = look[1], look[2], look[3]
				n[g] = (n[g] or 0) + 1
			end
		end
	end
	return string.format("paint: white %d, roof %d, marble %d", n.WHITE or 0, n.ROOF or 0, n.MARBLE or 0)
end

function M.gold(): string
	local n = 0
	for _, p in lm():GetDescendants() do
		if p:IsA("MeshPart") and string.find(p.Name, "^SHW_Stupa_GOLD") then
			local old = p:GetAttribute("Before26DecColor")
			if old then
				p.Color = old
				p:SetAttribute("Before26DecColor", nil)
				if p:GetAttribute("Before26DecDayColor") then
					p:SetAttribute("DayColor", p:GetAttribute("Before26DecDayColor"))
					p:SetAttribute("Before26DecDayColor", nil)
				end
				n += 1
			end
		end
	end
	return "gold: " .. n .. " stupa meshes have their old gold again"
end

function M.trees(): string
	local KD = require(RS.Shared.YangonKitData)
	local K = RS.YgnKit
	local T = KD.index(K.Templates)
	local near = T.ot1
	local alts = near.alts or { near }
	-- where the old ones stand
	local vis = lm().Visual
	local spots = {}
	for _, name in { "HillTree", "Bodhi" } do
		local m = vis:FindFirstChild(name)
		if m then
			local leaves, barks = {}, {}
			for _, p in m:GetChildren() do
				if string.find(p.Name, "_LEAF") then
					table.insert(leaves, p)
				elseif string.find(p.Name, "_BARK") then
					table.insert(barks, p)
				end
			end
			for _, l in leaves do
				local best, bd = nil, 20
				for _, b in barks do
					local d = (Vector3.new(b.Position.X, 0, b.Position.Z) - Vector3.new(l.Position.X, 0, l.Position.Z)).Magnitude
					if d < bd then
						best, bd = b, d
					end
				end
				if best then
					table.insert(spots, { x = best.Position.X, z = best.Position.Z, y = best.Position.Y - best.Size.Y / 2, bodhi = name == "Bodhi" })
				end
			end
		end
	end
	assert(#spots > 0, "no old trees found (already done?)")
	table.sort(spots, function(a, b)
		if a.bodhi ~= b.bodhi then
			return a.bodhi
		end
		return a.x * 7919 % 101 < b.x * 7919 % 101
	end)
	local R = Random.new(2612)
	local put = {}
	for _, s in spots do
		s.s = if s.bodhi then R:NextNumber(0.92, 1.02) else R:NextNumber(0.62, 0.84)
		local ok = true
		for _, q in put do
			if (Vector3.new(q.x - s.x, 0, q.z - s.z)).Magnitude < (q.s + s.s) * 55 / 2 * 0.72 then
				ok = false
				break
			end
		end
		if ok or s.bodhi then
			table.insert(put, s)
		end
	end
	-- a far mesh of each shape, taken from a far tree that stands somewhere already
	local farOf = {}
	for _, q in workspace.Yangon1to1.Green.Far:GetDescendants() do
		if q:IsA("MeshPart") and q.Name == "OKF_ot1far" then
			farOf[q.MeshId] = farOf[q.MeshId] or q
		end
	end
	-- which far mesh belongs to which shape: the same proportions (width over height)
	local function farFor(tp)
		local best, bd = nil, math.huge
		for _, q in farOf do
			local e = math.abs(q.Size.X / q.Size.Y - tp.size.X / tp.size.Y) + math.abs(q.Size.Z / q.Size.Y - tp.size.Z / tp.size.Y)
			if e < bd then
				best, bd = q, e
			end
		end
		return best, bd
	end
	local B64 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
	local function enc(v, n)
		v = math.round(v)
		assert(v >= 0 and v < 64 ^ n, "enc range")
		local s = ""
		for i = n - 1, 0, -1 do
			local d = math.floor(v / 64 ^ i) % 64
			s ..= string.sub(B64, d + 1, d + 1)
		end
		return s
	end
	local tiles, farM, worst = {}, Instance.new("Model"), 0
	farM.Name = "Cell_SHG"
	for _, t in put do
		local s = t.s
		local sy = s * R:NextNumber(0.98, 1.16)
		local yaw = R:NextNumber(0, 2 * math.pi)
		local i, j = math.floor(t.x / 256), math.floor(t.z / 256)
		local key = i .. "_" .. j
		local ex, ez, ey = math.round((t.x - i * 256 + 16384) * 500), math.round((t.z - j * 256 + 16384) * 500), math.round((t.y - 0.3 + 200) * 200)
		local x, z, y = ex / 500 - 16384 + i * 256, ez / 500 - 16384 + j * 256, ey / 200 - 200
		tiles[key] = (tiles[key] or "") .. "Q" .. enc(0, 2) .. enc(ex, 4) .. enc(ey, 3) .. enc(ez, 4)
			.. enc(math.round(yaw / (2 * math.pi) * 262144) % 262144, 3) .. enc((s - 0.1) * 50000, 3) .. "0"
			.. enc((sy - 0.05) * 5000, 3) .. enc((s - 0.05) * 5000, 3)
		local tp = KD.pick(alts, x, z)[1]
		local q, e = farFor(tp)
		if q then
			worst = math.max(worst, e)
			local f = q:Clone()
			f.Size = Vector3.new(tp.size.X * s, tp.size.Y * sy, tp.size.Z * s)
			f.CFrame = CFrame.new(x, y, z) * CFrame.Angles(0, yaw, 0) * CFrame.new(tp.c.X * s, tp.c.Y * sy, tp.c.Z * s) * (tp.r or CFrame.identity)
			f:SetAttribute("T", key)
			f.Parent = farM
		end
	end
	local old = K:FindFirstChild("Data_SHG")
	if old then
		old:Destroy()
	end
	local d = Instance.new("Folder")
	d.Name = "Data_SHG"
	local meta = Instance.new("StringValue")
	meta.Name, meta.Value = "Meta", "TILE=256\nPIDS=ot1\nCODES=TRE\n"
	meta.Parent = d
	local nT = 0
	for key, str in tiles do
		local v = Instance.new("StringValue")
		v.Name, v.Value = key, str
		v.Parent = d
		nT += 1
	end
	d.Parent = K
	local oldFar = workspace.Yangon1to1.Green.Far:FindFirstChild("Cell_SHG")
	if oldFar then
		oldFar:Destroy()
	end
	farM.Parent = workspace.Yangon1to1.Green.Far
	vis.HillTree:Destroy()
	for _, p in vis.Bodhi:GetChildren() do
		if string.find(p.Name, "_LEAF") or string.find(p.Name, "_BARK") then
			p:Destroy()
		end
	end
	return string.format("trees: %d old spots -> %d kit trees in %d tiles, %d far looks (worst shape match %.3f)", #spots, #put, nT, #farM:GetChildren(), worst)
end

local out = {}
for _, r in { "gold", "paint", "trees" } do
	table.insert(out, M[r]())
end
return table.concat(out, "\n")
