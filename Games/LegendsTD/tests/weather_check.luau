-- Weather: calm at the start, strongest when the legend is there, clear again after a win. Same on every map, never too dark, never too many particles.
local L, out = game.ReplicatedStorage.LTD, {}
local function check(name, f)
	local ok, good, why = pcall(f)
	table.insert(out, `{if ok and good then "PASS" else "FAIL"}  {name}  ({if ok then why else good})`)
end
local C = require(L.Config:Clone())
check("grows wave by wave up to the legend", function()
	local said, good = {}, true
	for _, l in C.LegendOrder do
		C.use(l)
		local last = -1
		for w = 0, C.Lap do
			local x = C.mood(w, "Wave", "")
			good = good and x >= last and x <= 1
			last = x
		end
		good = good and C.mood(0, "Count", "") == 0 and C.mood(1, "Wave", "") == 0 and last == 1
		table.insert(said, `{l} {C.mood(4, "Wave", "")}`)
	end
	return good, table.concat(said, ", ")
end)
check("clear in the lobby and after a win, stays after a loss", function()
	C.use("Silbon")
	local a, b, c = C.mood(0, "Ready", ""), C.mood(8, "Result", "Win"), C.mood(8, "Result", "Lose")
	return a == 0 and b == 0 and c == 1, `{a} {b} {c}`
end)
check("Endless: it calms down after him, but never quite", function()
	C.use("Silbon", false, "Plains", true)
	local x, y = C.mood(9, "Wave", ""), C.mood(16, "Wave", "")
	return x > 0 and x < 0.5 and y == 1, `wave 9: {x}, wave 16: {y}`
end)
check("every map has a late light, and it is not a night", function()
	local good, said = true, {}
	for _, m in C.MapOrder do
		local k = C.Maps[m].Look
		local a, b = k.Light, k.Late.Light
		good = good and b.Brightness >= a.Brightness * 0.6 and b.ExposureCompensation >= a.ExposureCompensation - 0.15 and b.ClockTime > 6 and b.ClockTime < 18
		for _, q in { "Light", "Atmosphere", "Grade" } do
			for n in k.Late[q] do good = good and k[q][n] ~= nil end
		end
		table.insert(said, `{m} {b.ClockTime}`)
	end
	return good, table.concat(said, ", ")
end)
check("few enough particles, less with reduced motion", function()
	local s = L.Weather.Source
	local W = { }
	for k, rate, life in s:gmatch("(%w+) = {[^\n]-Rate = (%d+), Life = {[%d%. ]+, ([%d%.]+) }") do W[k] = rate * life end
	local n = 0
	for _, v in W do n = math.max(n, v) end
	return n > 0 and n <= 160 and s:find("ReducedMotionEnabled", 1, true) ~= nil, `at most {n} in the air`
end)
check("sparks and rain are lines ALONG their flight (below 0), not across it", function()
	local a, b = tonumber(L.FX.Source:match("Along = true, Squash = (%-?[%d%.]+)")), tonumber(L.Weather.Source:match("Long = (%-?[%d%.]+)"))
	return a < 0 and b < 0, `sparks {a}, rain {b}`
end)
return table.concat(out, "\n")
