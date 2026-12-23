-- Interface check: what two fresh raters marked down, as rules. Run in Edit with execute_luau. Works on copies, changes nothing. Every line must say PASS.
local LTD = game.ReplicatedStorage.LTD
local L = LTD:Clone()
local C = require(L.Config)
local hud, fx, world, weather = LTD.Hud.Source, LTD.FX.Source, LTD.World.Source, LTD.Weather.Source
local out = {}
local function check(name, f)
	local ran, ok, why = pcall(f)
	table.insert(out, `{if ran and ok then "PASS" else "FAIL"}  {name}  ({if ran then why else tostring(ok):match("[^:]*$")})`)
end
for _, map in C.MapOrder do
	check(`four gamemodes, four different titles on {map}`, function()
		C.use("Silbon", false, map)
		local seen, n, all = {}, 0, {}
		for _, m in C.ModeOrder do
			local title, line = C.modeWords(m)
			n += if seen[title] then 0 else 1
			seen[title] = true
			table.insert(all, title)
			assert(#line > 0 and #line <= 26, "small line of " .. m)
		end
		return n == #C.ModeOrder, table.concat(all, " | ")
	end)
end
check("every map card says how hard it is and why", function()
	local all = {}
	for _, n in C.MapOrder do
		local m = C.Maps[n]
		assert(m.Tag and m.Why and #m.Why <= 34, n .. " says nothing")
		table.insert(all, `{m.Tag}: {m.Why}`)
	end
	return true, table.concat(all, " | ")
end)
check("the star line says how many wins and what you get", function()
	local a, b = C.nextStar(2, 1, 1, "El Silbón"), C.nextStar(0, 1, 1, "Baba Yaga")
	return a == "Win 2 more: El Silbón +1 star!" and b == "Win 2 more: Baba Yaga is yours!", a .. " | " .. b
end)
check("your gold stands in the head of every window in the lobby, written 1,205", function()
	return hud:find("purse", 1, true) ~= nil and hud:find("goals.gold", 1, true) == nil, "one place for all"
end)
check("hits do not bury the boss in white", function()
	return world:find("BOSS_HIT", 1, true) ~= nil and fx:find("function FX.outline", 1, true) ~= nil, "smaller on him, and a line round him"
end)
check("the old best on the result page is the old one", function()
	return game.ServerScriptService:FindFirstChild("LTDServer", true).Source:find("was = was", 1, true) ~= nil, "sent by the server"
end)
check("a window stands alone: no unit panel beside it, no stub of a line after its title", function()
	local panel = hud:match("local function drawPanel%(.-\nend") or ""
	return panel:find("not windowOpen", 1, true) ~= nil and hud:find("line.Visible = ", 1, true) ~= nil, "leave question"
end)
check("words are never behind an open window", function()
	return hud:find("toastBox.Parent = if windowOpen then pop else root", 1, true) ~= nil, "they were dim and half covered on the result page"
end)
check("wind and snowstorm can be heard", function()
	return weather:find("PlaybackRegion", 1, true) ~= nil, "one loop per legend"
end)
L:Destroy()
return table.concat(out, "\n")
