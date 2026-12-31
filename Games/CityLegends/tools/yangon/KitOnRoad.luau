-- Kit props standing on the new roads (the lost KF / KW helpers, rebuilt). Paste in Studio Edit via execute_luau:
-- _G.KOR(false) counts, _G.KOR(true) removes; poll _G.KORS.
-- Undo: the saved version before it (no copies kept: 3,000 more texts were too much for the shared editing server). Save first.
-- KitOnRoad: rebuilt 19 Nov from rebuild_progress.json props_cleanup.how + HANDOVER "MAP BUG FIXES (b)". Not the lost original.
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local KD = require(RS.Shared.YangonKitData:Clone())
local kit = RS.YgnKit
local T = KD.index(kit.Templates)
local num, TWO_PI = KD.num, 2 * math.pi
local LEN = { [80] = 21, [81] = 27, [66] = 25, [76] = 31, [75] = 25, [84] = 22 } -- P Q B L K T
local X0, Z0, X1, Z1 = 0, 0, 70000, 70000 -- the whole map (1 Jan 2027)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = { workspace.Yangon1to1.Roads.Collide }
local function onR(p: Vector3, up: number, down: number): boolean
	local h = workspace:Raycast(p + Vector3.new(0, up, 0), Vector3.new(0, -(up + down), 0), rp)
	return h ~= nil and h.Instance:GetAttribute("RoadBox") == "R"
end
local function share(cf: CFrame, half: number): number -- part of a piece's length (local X) standing on R
	local n = math.max(1, math.ceil(half))
	local hit = 0
	for k = -n, n do
		if onR(cf * Vector3.new(half * 0.95 * k / n, 0, 0), 3, 8) then hit += 1 end
	end
	return hit / (2 * n + 1)
end
-- numbers back into the kit's own letters (YangonKitData enc, B64)
local B64 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
local function enc(v: number, n: number): string
	v = math.floor(v + 0.5)
	local t = table.create(n)
	for k = n, 1, -1 do
		local d = v % 64
		t[k] = string.sub(B64, d + 1, d + 1)
		v = (v - d) / 64
	end
	return table.concat(t)
end
for _, v in { 0, 63, 64, 5000, 7654321 } do assert(num(enc(v, 4), 1, 4) == v, "the kit's letters changed") end
-- a garden wall's invisible shell that runs over a road: only the pieces beside the road stay (1 Jan 2027; before, the whole shell went)
local function trim(r: string, cf: CFrame, sx: number, x0: number, z0: number): { string }
	local n = math.max(2, math.ceil(sx / 1.5))
	local out, from = {}, nil
	for k = 0, n do
		local free = k < n and not onR(cf * Vector3.new(sx * ((k + 0.5) / n - 0.5), 0, 0), 3, 8)
		if free and not from then from = k end
		if not free and from then
			local a, b = sx * (from / n - 0.5), sx * (k / n - 0.5)
			if b - a >= 3 then
				local c = cf * Vector3.new((a + b) / 2, 0, 0)
				table.insert(out, string.sub(r, 1, 1) .. enc((c.X - x0 + 16384) * 500, 4) .. string.sub(r, 6, 8) .. enc((c.Z - z0 + 16384) * 500, 4)
					.. string.sub(r, 13, 15) .. enc((b - a) * 200, 3) .. string.sub(r, 19))
			end
			from = nil
		end
	end
	return out
end
local CW = {} -- compound-wall piece ids (YangonKitData propPid: "q" + crc32 of the Python repr)
for _, k in { 1, 2, 4, 8 } do
	CW[string.format("q%08x", KD.crc32("('prop', 'cwall" .. k .. "')"))] = true
end
local last = os.clock()
local function scan(folder: Instance, apply: boolean)
	local meta = KD.meta(folder)
	if not meta then return "no Meta" end
	local building = string.match(folder.Name, "^Data_P%d+$") ~= nil -- building data: walls only
	local res = { tiles = 0, records = 0, removed = 0, changedTiles = 0, skipped = 0, kinds = {}, sample = {} }
	for q, v in folder:GetChildren() do
		local si, sj = string.match(v.Name, "^(-?%d+)_(-?%d+)$")
		if v:IsA("StringValue") and si then
			local i, j = tonumber(si), tonumber(sj)
			local x0, z0 = i * meta.tile, j * meta.tile
			if x0 + meta.tile > X0 and x0 < X1 and z0 + meta.tile > Z0 and z0 < Z1 then
				res.tiles += 1
				local s, badn = v.Value, 0
				local s0 = s
				local packed, cuts = string.byte(s, 1) == 33, {} -- a packed tile stays packed: it gets a list of cuts (KD.expand)
				if string.byte(s, 1) == 33 then s, badn = KD.expand(s, i, j, meta) end -- "!" compact -> plain records
				local function xyz(a: number): Vector3
					return Vector3.new(num(s, a, 4) / 500 - 16384 + x0, num(s, a + 4, 3) / 200 - 200, num(s, a + 7, 4) / 500 - 16384 + z0)
				end
				local keep, p, cut = {}, 1, 0
				while p <= #s do
					local t = string.byte(s, p)
					local L = LEN[t]
					if not L then keep = nil break end -- unknown record: the tile is left alone
					local drop, tag, pos = false, string.char(t), Vector3.zero
					local rest = nil
					if t == 80 or t == 81 then
						local pid = meta.pids[num(s, p + 1, 2) + 1]
						pos = xyz(p + 3)
						if not building then
							drop, tag = onR(pos, 3, 8), tostring(pid)
						elseif CW[pid] then
							local tp = T[pid] and T[pid][1]
							local sx = num(s, p + 17, 3) / 50000 + 0.1
							local cf = CFrame.new(pos) * CFrame.Angles(0, num(s, p + 14, 3) / 262144 * TWO_PI, 0)
							drop = if tp then share(cf * CFrame.new(tp.c.X * sx, 0, 0), tp.size.X * sx / 2) >= 0.25 else onR(pos, 3, 8)
							tag = "cwall"
						end
					elseif t == 66 then
						local code = meta.codes[num(s, p + 24, 1) + 1] or "?"
						if not building or code == "WCOL" or string.sub(code, 1, 2) == "KW" then
							pos = xyz(p + 1)
							local sx, sy = num(s, p + 15, 3) / 200, num(s, p + 18, 3) / 200
							local cf = CFrame.new(pos.X, pos.Y - sy / 2, pos.Z) * CFrame.Angles(0, num(s, p + 12, 3) / 262144 * TWO_PI, 0)
							local sh = share(cf, sx / 2)
							drop = if code == "WCOL" then sh > 0 else sh >= 0.25 -- invisible collision: any part on the carriageway
							tag = code
							if drop and code == "WCOL" then rest = trim(string.sub(s, p, p + L - 1), cf, sx, x0, z0) end
						end
					elseif t == 76 then -- L: a cable span, both poles
						pos = xyz(p + 1)
						drop = onR(pos, 3, 8) or onR(xyz(p + 15), 3, 8)
					elseif t == 84 and not building then -- T: a name plate, ray 12 down
						pos = xyz(p + 1)
						drop = onR(pos, 1, 12)
					end -- K (75) cables are kept
					res.records += 1
					if drop then
						cut += 1
						res.kinds[tag] = (res.kinds[tag] or 0) + 1
						if packed then
							local len = KD.CUT_KEY[t]
							local w = KD.cutKey(s, p, t, len) .. enc(if rest then #rest else 0, 1)
							for _, r in rest or {} do w ..= string.sub(r, 2, 5) .. string.sub(r, 9, 12) .. string.sub(r, 16, 18) end
							table.insert(cuts, w)
						end
						if rest then
							res.trimmed = (res.trimmed or 0) + (if #rest > 0 then 1 else 0)
							for _, w in rest do table.insert(keep, w) end
						end
						if #res.sample < 40 then table.insert(res.sample, string.format("%s %s (%.0f, %.1f, %.0f)", v.Name, tag, pos.X, pos.Y, pos.Z)) end
					else
						table.insert(keep, string.sub(s, p, p + L - 1))
					end
					p += L
				end
				if not keep or badn > 0 then
					res.skipped += 1
				elseif cut > 0 then
					res.removed += cut
					res.changedTiles += 1
					if apply then
						if packed then
							local new = v.Value .. "\n" .. table.concat(cuts)
							local back = KD.expand(new, i, j, meta)
							if back == table.concat(keep) then v.Value = new else res.wrong = (res.wrong or 0) + 1 end -- checked before it is written
							res.added = (res.added or 0) + #new - #s0
						else
							v.Value = table.concat(keep)
						end
						task.wait(0.15) -- (1 Jan 2027: 3,000 tiles at once and Studio lost its line to the shared editing server)
					end
				end
			end
		end
		if os.clock() - last > 0.06 then task.wait() last = os.clock() end
	end
	return res
end
function _G.KOR(apply: boolean)
	_G.KORS = { status = "running" }
	task.spawn(function()
		local ok, err = pcall(function()
			for _, f in kit:GetChildren() do
				if f:IsA("Folder") and string.sub(f.Name, 1, 5) == "Data_" then
					_G.KORS.status = "running " .. f.Name
					_G.KORS[f.Name] = scan(f, apply)
				end
			end
		end)
		_G.KORS.status = if ok then (if apply then "done APPLIED" else "done COUNT") else "ERR " .. tostring(err)
	end)
	return "started"
end
return _G.KOR
