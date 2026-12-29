--[[ The old traffic lights out (29 Dec 2026, owner: "there are multiple traffic lights like the old version and new version, only
	new versions should be kept"). Old = the street kit's sig6 / sig8 / sig10 (16 Nov, never change colour); new = client/YangonSignals.
	Studio, Edit:	local G = <this text>()	G.find() counts them and says how many stand near a new one	G.cut() takes them out of the data
	G.undo = { [StringValue] = old text }. The grey control boxes (sigcab) stay. ]]
local RS = game:GetService("ReplicatedStorage")
local KD = require(RS.Shared.YangonKitData) -- (not a loose Clone: the module looks at script.Parent)
local num = KD.num
local LEN = { [80] = 21, [81] = 27, [66] = 25, [76] = 31, [75] = 25, [84] = 22 }
local OLD = { sig6 = true, sig8 = true, sig10 = true }
local G = { list = {}, at = {}, undo = {}, odd = {} }
function G.find()
	G.list, G.at, G.odd = {}, {}, {}
	local last, kinds = os.clock(), {}
	for _, f in RS.YgnKit:GetChildren() do
		local meta = f.Name:match("^Data_") and not f.Name:match("^Data_P%d+$") and KD.meta(f)
		for _, v in meta and f:GetChildren() or {} do
			local i, j = v.Name:match("^S?(%-?%d+)_(%-?%d+)$")
			if i and v:IsA("StringValue") then
				local s, p, cut = v.Value, 1, {}
				while p <= #s do
					local t = string.byte(s, p)
					if not LEN[t] then table.insert(G.odd, v:GetFullName()) break end
					local pid = (t == 80 or t == 81) and tostring(meta.pids[num(s, p + 1, 2) + 1])
					if pid and OLD[pid] then
						table.insert(cut, { p, LEN[t] })
						kinds[f.Name .. " " .. pid] = (kinds[f.Name .. " " .. pid] or 0) + 1
						table.insert(G.at, Vector3.new(num(s, p + 3, 4) / 500 - 16384 + tonumber(i) * meta.tile, num(s, p + 7, 3) / 200 - 200, num(s, p + 10, 4) / 500 - 16384 + tonumber(j) * meta.tile))
					end
					p += LEN[t]
				end
				if #cut > 0 then table.insert(G.list, { v, cut }) end
				if os.clock() - last > 0.1 then task.wait() last = os.clock() end
			end
		end
	end
	local new = require(RS.Shared.RivieraTraffic).build().signals
	local alone = {}
	for _, a in G.at do
		local d = math.huge
		for _, n in new do d = math.min(d, (Vector3.new(n.pos.X, 0, n.pos.Z) - Vector3.new(a.X, 0, a.Z)).Magnitude) end
		if d > 150 then table.insert(alone, string.format("(%d,%d,%d)", a.X, a.Y, a.Z)) end
	end
	local k = {}
	for n, c in kinds do table.insert(k, n .. " x" .. c) end
	return string.format("%d old lights in %d tiles: %s\nno new light within 150 studs: %d %s\nunreadable tiles %d", #G.at, #G.list, table.concat(k, ", "), #alone, table.concat(alone, " ", 1, math.min(12, #alone)), #G.odd)
end
function G.cut()
	for _, w in G.list do
		local v, s = w[1], w[1].Value
		G.undo[v] = G.undo[v] or s
		local keep, at = {}, 1
		for _, c in w[2] do table.insert(keep, string.sub(s, at, c[1] - 1)) at = c[1] + c[2] end
		table.insert(keep, string.sub(s, at))
		local n, p = table.concat(keep), 1
		while p <= #n do p += LEN[string.byte(n, p)] or 1e9 end
		assert(p == #n + 1, v:GetFullName())
		v.Value = n
	end
end
return G
