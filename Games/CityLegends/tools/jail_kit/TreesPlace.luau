--[[ TreesPlace (26 Dec 2026): the wild trees of the plot (kit data ReplicatedStorage.YgnKit.Data_P1G) that stood on the station's
	and the job yard's asphalt: a few move to the lawns beside it, the others go. Edit, once; running it again finds nothing to do.
	Undo: the tiles 137_108, 138_107, 138_108, 138_109, 139_108 of an older place version (2987). ]]
local RS = game:GetService("ReplicatedStorage")
local KD = require(RS.Shared.YangonKitData:Clone())
local JD = require(RS.Shared.JailData:Clone())
local F, num, v = JD.Frame, KD.num, Vector3.new
local B64 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
local function put(n, k)
	n = math.floor(n + 0.5)
	local s = ""
	for _ = 1, k do s = string.sub(B64, n % 64 + 1, n % 64 + 1) .. s n = math.floor(n / 64) end
	return s
end
local GO = { -- where it stands (x, z in the station's frame), where it goes (nothing = away)
	{ 8.9, -18.4 }, { 12, -30.5 }, --[[ (27 Dec: on the lawn it hid the jail's gate from the road) ]] { -86.4, -21.4, v(-94.8, -0.6, -20) }, { 83, -29.7, v(94.8, -0.8, -27) }, { 86.2, -4.2, v(94.8, -0.6, -5) }, { -32.5, 74.1, v(-91, -0.6, 144) },
	{ -39, 26.9 }, { 36.9, 60.6 }, { -61.3, 20.3 }, { 29.8, 25.9 }, { -2.4, 13.6 }, { 28.8, 146.1 }, { 69.1, 94.3 }, { 79.5, 32.6 },
	{ -283.2, 54.3 }, { -250.8, 2.8 }, { -174.3, 0.7 }, { -217.8, 27.1 },
}
local folder = RS.YgnKit.Data_P1G
local meta = KD.meta(folder)
local moved, gone = 0, 0
for i = 135, 140 do
	for j = 106, 110 do
		local t = folder:FindFirstChild(i .. "_" .. j)
		if t then
			local s, keep, p = t.Value, {}, 1
			local x0, z0 = i * meta.tile, j * meta.tile
			while p <= #s do
				assert(string.byte(s, p) == 81, t.Name .. ": not a tree record")
				local rec = string.sub(s, p, p + 26)
				local l = F:PointToObjectSpace(v(num(s, p + 3, 4) / 500 - 16384 + x0, num(s, p + 7, 3) / 200 - 200, num(s, p + 10, 4) / 500 - 16384 + z0))
				for _, g in GO do
					if math.abs(l.X - g[1]) < 0.3 and math.abs(l.Z - g[2]) < 0.3 then
						if g[3] then
							local w = F:PointToWorldSpace(g[3])
							rec = string.sub(rec, 1, 3) .. put((w.X - x0 + 16384) * 500, 4) .. put((w.Y + 200) * 200, 3) .. put((w.Z - z0 + 16384) * 500, 4) .. string.sub(rec, 15)
							moved += 1
						else
							rec = nil
							gone += 1
						end
						break
					end
				end
				if rec then table.insert(keep, rec) end
				p += 27
			end
			local new = table.concat(keep)
			if new ~= s then t.Value = new end
		end
	end
end
return "trees moved " .. moved .. ", away " .. gone .. " (17 in all the first time, 1 on 27 Dec)"
