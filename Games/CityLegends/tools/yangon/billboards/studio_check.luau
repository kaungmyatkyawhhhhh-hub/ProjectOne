-- read-only check of new places in Studio (Edit, execute_luau): paste the rows of picked.txt as "S x z fx fz laneY;" into DATA,
-- about 50 a call (under 2 s). It changes nothing. For the places already in the game use Billboards2.check().
local DATA = ""
local root = workspace.Yangon1to1
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.FilterDescendantsInstances = { root.Roads, workspace.Terrain }
local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Exclude op.FilterDescendantsInstances = { root.Roads, workspace.Terrain } op.MaxParts = 6
local SZ = { L = { 36.8, 5.2, 5.2, 20, 33.7, 2.65 }, S = { 24.8, 5.2, 2.6, 15.8, 26.7, 2.2 } }
local t0, out, n, done = os.clock(), {}, 0, 0
for size, x, z, fx, fz, y in string.gmatch(DATA, "(%a) (%S+) (%S+) (%S+) (%S+) (%S+);") do
	n += 1
	if os.clock() - t0 > 1.6 then continue end
	done = n
	x, z, fx, fz, y = tonumber(x), tonumber(z), tonumber(fx), tonumber(fz), tonumber(y)
	local k, f = SZ[size], Vector3.new(fx, 0, fz).Unit
	local r = Vector3.new(-f.Z, 0, f.X)
	local at = Vector3.new(x, y, z)
	local function hit(p) local h = workspace:Raycast(Vector3.new(p.X, y + 90, p.Z), Vector3.new(0, -150, 0), rp) if not h then return nil, "none" end return h.Position.Y, if h.Instance == workspace.Terrain then "T" else (h.Instance:GetAttribute("RoadBox") or ("?" .. h.Instance.Name)) end
	local by, bk = hit(at)
	local why = {}
	if not by or not (bk == "P" or bk == "T") then why["post on " .. tostring(bk)] = 1 by = by or y end
	for a = -k[6], k[6], k[6] do for b = -k[6], k[6], k[6] do local h, kk = hit(at + r * a + f * b) if not h or math.abs(h - by) > 0.6 then why.uneven = (why.uneven or 0) + 1 end end end
	local hw, fr, bc = k[1] / 2 + 3, k[2] + 3, k[3] + 3
	local lo, hi = 0, 0
	for i = 0, math.ceil(2 * hw / 3) do local a = -hw + 2 * hw * i / math.ceil(2 * hw / 3)
		for j = 0, math.ceil((fr + bc) / 3) do local b = -bc + (fr + bc) * j / math.ceil((fr + bc) / 3)
			local h, kk = hit(at + r * a + f * b)
			if not h then why.void = 1 elseif not (kk == "P" or kk == "T") then why[kk] = (why[kk] or 0) + 1 else lo = math.min(lo, h - by) hi = math.max(hi, h - by) end end end
	if hi > 2.5 or lo < -4 then why[string.format("slope %.1f %.1f", lo, hi)] = 1 end
	local base = CFrame.lookAt(Vector3.new(x, by, z), Vector3.new(x, by, z) + f)
	local function solid(cf, s, nm) for _, q in workspace:GetPartBoundsInBox(cf, s, op) do if q.Name ~= "Baseplate" then why[nm .. ":" .. (q:GetFullName():gsub("Workspace.", ""):gsub("Yangon1to1.", "")):sub(1, 40)] = 1 break end end end
	solid(base * CFrame.new(0, (k[4] + k[5]) / 2, (bc - fr) / 2), Vector3.new(k[1] + 2, k[5] - k[4] + 2, fr + bc - 2), "board")
	solid(base * CFrame.new(0, k[4] / 2 + 0.6, 0), Vector3.new(6, k[4] - 1, 6), "post")
	solid(base * CFrame.new(0, 4.5, 0), Vector3.new(18, 7, 18), "door")
	local s = {} for w, c in why do s[#s + 1] = w .. (c > 1 and " x" .. c or "") end
	out[#out + 1] = (if #s == 0 then "ok" else n .. "|" .. table.concat(s, ","))
end
local ok, bad = 0, {} for _, l in out do if l == "ok" then ok += 1 else bad[#bad + 1] = l end end
return string.format("n %d done %d ok %d  %.2fs\n%s", n, done, ok, os.clock() - t0, table.concat(bad, "\n"))
