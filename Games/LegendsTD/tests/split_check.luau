-- Split check: maps and legends are separate things. Run in Edit with execute_luau. Works on copies, changes nothing. Every line must say PASS.
local LTD = game.ReplicatedStorage.LTD
local L = LTD:Clone()
local C, Art = require(L.Config), require(L.Art)
local out = {}
local function check(name, f)
	local ran, ok, why = pcall(f)
	table.insert(out, `{if ran and ok then "PASS" else "FAIL"}  {name}  ({if ran then why else tostring(ok):match("[^:]*$")})`)
end
local maps = C.MapOrder or { "Plains", "Forest" }
-- 1: road, light and start point belong to the map, not to the legend
check("a legend owns no road and no light", function()
	for _, n in C.LegendOrder do
		for _, k in { "Path", "Spawn", "Blocks", "Look" } do
			if C.Legends[n][k] then
				return false, `{n} still has {k}`
			end
		end
	end
	return true, "none has"
end)
-- 2: every legend on every map: the map's road, the legend's waves
for _, legend in C.LegendOrder do
	for _, map in maps do
		check(`{legend} on {map}`, function()
			C.use(legend, false, map)
			local far = 0
			for i = 2, #C.Maps[map].Path do
				far += (C.Maps[map].Path[i] - C.Maps[map].Path[i - 1]).Magnitude
			end
			local full = math.round(C.PathLength / C.Scale)
			return C.Map == map and C.Legend == legend and math.abs(far - C.PathLength) < 0.01 and full >= 290 and full <= 470 and C.Waves == C.Legends[legend].Waves and C.Look == C.Maps[map].Look, `road {full}, {#C.Waves} waves`
		end)
		-- 3: the entrance and the win scene stand on the road of this map, clear of its corners
		for _, kind in { "Scene", "Win" } do
			check(`{legend}'s {kind} on {map} stands on the road`, function()
				C.use(legend, false, map)
				local s, worst = require(L[kind .. legend]), 0
				for i = 0, 10 do
					local p = (C.stage() * s.Gate:Lerp(s.Hero, i / 10)) * C.Scale
					local near = math.huge
					for d = 0, C.PathLength, 0.25 do
						near = math.min(near, ((C.pointAt(d) - p) * Vector3.new(1, 0, 1)).Magnitude)
					end
					worst = math.max(worst, near)
				end
				return worst < 0.3, `{math.round(worst * 100) / 100} studs beside the middle of the road`
			end)
		end
	end
end
-- 4: the harder road pays more (a shorter road is harder)
check("shorter roads pay more", function()
	local list = {}
	for _, m in maps do
		C.use(C.LegendOrder[1], false, m)
		table.insert(list, { far = C.PathLength, pay = C.Pay, gold = C.gold(true, #C.Waves) })
	end
	table.sort(list, function(a, b)
		return a.far < b.far
	end)
	local ok, says = true, {}
	for i, q in list do
		ok = ok and (i == 1 or q.pay < list[i - 1].pay and q.gold < list[i - 1].gold) and q.gold % 5 == 0
		table.insert(says, `road {math.round(q.far / C.Scale)}: {q.gold} gold`)
	end
	return ok, table.concat(says, ", ")
end)
-- 5: what is open. A new player has one map, the first win opens the next
check("maps open one by one", function()
	local function count(wins)
		local n = 0
		for _, m in maps do
			n += if C.open(C.Maps[m], function(k)
				return if k == "W_Silbon" then wins else 0
			end) then 1 else 0
		end
		return n
	end
	return count(0) == 1 and count(1) == 2, `{count(0)} at first, {count(1)} after the first win`
end)
-- 6: the maps themselves are there, under their own name
check("every map is in the place", function()
	local here = workspace.Map:GetAttribute("Map")
	for _, m in maps do
		if here ~= m and not LTD.Maps:FindFirstChild(m) then
			return false, m .. " is missing"
		end
	end
	return true, `{here} is up`
end)
-- 7: a real picture of each map for the pick screen
check("every map has a picture", function()
	for _, m in maps do
		if not Art.Maps[m]:find("rbxassetid://%d+") then
			return false, m
		end
	end
	return true, #maps .. " pictures"
end)
L:Destroy()
return table.concat(out, "\n")
