--[[ (26 Dec 2026) Test of server/RoomsNear.lua, in a Play (test store), in the menu or in the car. Execute_luau, Server, twice:
	STEP = "list"     every room: how many things it holds on the server now, how many wait in RoomsAway, where it is
	STEP = "visit"    puts the player's stream focus into each room and away again, twice, and counts on the server: every visit must
	                  give the same number, every leaving must empty it. FULL = { ["name x,z"] = n } from a "list" of a Play without
	                  RoomsNear (or made before it starts, 8 s after the server) checks that nothing got lost.
	Needs what_if.luau's server call first only for pictures; it moves workspace.StreamFocus by itself. ]]
local CS = game:GetService("CollectionService")
local NAMES = { RewardsInterior = true, SuiteDressing = true, Penthouse = true, Lobby = true, Remodel = true }
local rooms = {}
for _, g in CS:GetTagged("LOD") do
	local c = g:GetAttribute("Center")
	if NAMES[g.Name] and c and g:IsDescendantOf(workspace.City) then
		table.insert(rooms, { g = g, at = c, range = g:GetAttribute("Range"), name = string.format("%s.%s %d,%d,%d", g.Parent.Name, g.Name, c.X, c.Y, c.Z) })
	end
end
table.sort(rooms, function(a, b) return a.name < b.name end)
local away = game.ServerStorage:FindFirstChild("RoomsAway")
local out = {}
local function count(r) return #r.g:GetDescendants() end
if (STEP or "list") == "list" then
	local sum = 0
	for _, r in rooms do
		local cf, size
		if r.g:FindFirstChildWhichIsA("BasePart", true) then cf, size = r.g:GetBoundingBox() end
		sum += count(r)
		table.insert(out, string.format('["%s"] = %d, -- range %d%s', r.name, count(r), r.range, if cf then string.format(", box middle %.0f, %.0f, %.0f size %.0f x %.0f x %.0f", cf.X, cf.Y, cf.Z, size.X, size.Y, size.Z) else ""))
	end
	table.insert(out, sum .. " things in the rooms, " .. (if away then #away:GetDescendants() .. " wait in RoomsAway" else "no RoomsAway"))
	return table.concat(out, "\n")
end
local focus = {}
for _, p in workspace.StreamFocus:GetChildren() do if p:IsA("BasePart") then focus[p] = p.CFrame end end
local function go(at) for p in focus do p.CFrame = CFrame.new(at) end end
local bad = 0
local OUT = Vector3.new(34731, 56, 26566)
for round = 1, 2 do
	local got = {}
	for _, r in rooms do
		go(r.at)
		local t = os.clock()
		local want = FULL and FULL[r.name]
		local last, still = -1, 0
		while os.clock() - t < 12 and still < 4 do
			task.wait(0.15)
			local n = count(r)
			still = if n == last then still + 1 else 0
			last = n
		end
		got[r] = last
		local ok = if want then want == last else last > 0
		if r.first and r.first ~= last then ok = false end
		r.first = last
		if not ok then bad += 1 end
		table.insert(out, string.format("round %d %s: %d things after %.1f s%s", round, r.name, last, os.clock() - t - 0.6, if ok then "" else "  WRONG, wanted " .. tostring(want or r.first)))
	end
	go(OUT)
	task.wait(24)
	local left = 0
	for _, r in rooms do
		if (r.at - OUT).Magnitude > r.range * 1.15 + 250 then
			local parts = 0
			for _, d in r.g:GetDescendants() do if d:IsA("BasePart") then parts += 1 end end
			left += parts
			if parts > 0 then table.insert(out, "  still in: " .. r.name .. " " .. parts .. " parts") end
		end
	end
	table.insert(out, string.format("round %d, everybody away: %d parts still in, %d things wait", round, left, if away then #away:GetDescendants() else 0))
end
for p, cf in focus do p.CFrame = cf end
table.insert(out, if bad == 0 then "ALL ROOMS RIGHT" else bad .. " WRONG")
return table.concat(out, "\n")
