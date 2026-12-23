-- Server check: run in Edit with execute_luau. Works on copies, changes nothing. Every line must say PASS.
local L = game.ReplicatedStorage.LTD:Clone()
local C = require(L.Config)
local Sim, Save = require(game.ServerScriptService.LTDServer.Sim:Clone()), require(game.ServerScriptService.LTDServer.Save:Clone())
local out = {}
local function check(name, test)
	local ran, ok, why = pcall(test)
	table.insert(out, `{if ran and ok then "PASS" else "FAIL"}  {name}  ({if ran then why else ok})`)
end
local function names(t)
	return table.concat(t, " ")
end
-- a store in memory
local function shop(first)
	local d = first
	return { UpdateAsync = function(_, _, f)
		local new = f(if d then table.clone(d) else nil)
		if new then
			d = new
		end
	end, see = function()
		return d
	end }
end
check("a full pad keeps those who stood there first", function()
	local on = C.fill({ "b", "c", "d", "e" }, { "a", "b", "c", "d", "e" }, 4)
	local later = C.fill({ "b", "c", "d", "e" }, { "a", "b", "d", "e" }, 4)
	return names(on) == "b c d e" and names(later) == "b d e a", `{names(on)}, then {names(later)}`
end)
check("a team can always buy its first unit", function()
	local p = Instance.new("Configuration")
	Save.apply(p, { gold = 5, units = { Chupacabra = 1, Silbon = 1 }, team = { "Chupacabra", "Silbon" }, played = true }, C)
	local cheap, n = false, 0
	for _, k in C.UnitOrder do
		if p:GetAttribute("E_" .. k) then
			n += 1
			cheap = cheap or C.Units[k].Cost <= C.StartCoins
		end
	end
	return cheap and n <= C.Loadout, `{n} units, one affordable: {cheap}`
end)
check("you cannot take out your last cheap unit", function()
	local team = { Llanero = true, Chupacabra = true }
	local function get(k)
		return team[k:sub(3)]
	end
	local no, yes = C.mayTakeOut("Llanero", get), C.mayTakeOut("Chupacabra", get)
	team.Abuela = true
	return no == false and yes == true and C.mayTakeOut("Llanero", get) == true, `last cheap {no}, dear one {yes}`
end)
check("before the first wave selling gives everything back", function()
	C.use("Silbon")
	local s = Sim.new(C, 1)
	s:join(1, { Gallo = 1 })
	local at
	for x = -20, 20, 2 do
		if C.canPlace(Vector3.new(x, 0, 0), {}) then
			at = Vector3.new(x, 0, 0)
		end
	end
	assert(s:act(1, "Place", at, "Gallo"))
	s:act(1, "Sell", 1)
	local first = s.players[1].coins
	assert(s:act(1, "Place", at, "Gallo"), "cannot buy it again")
	s.wave = 1
	s:act(1, "Sell", 2)
	return first == C.StartCoins and s.players[1].coins == C.StartCoins - 140 + 84, `{first} of {C.StartCoins}, in wave 1 {s.players[1].coins}`
end)
check("someone who left while loading takes nobody's save", function()
	local store, turns = shop({ gold = 9, by = "old", open = true }), 0
	local s = Save.new(store, function()
		turns += 1
	end)
	local visit = s:open(1, function()
		return turns < 2
	end)
	return visit == nil and store.see().by == "old", `visit {visit}, save belongs to {store.see().by}, {turns} waits`
end)
check("a new visit is quick when the old one closes late", function()
	local store, t = shop({ gold = 9, by = "old", open = true }), 0
	local s = Save.new(store, function(n)
		t += n
		if t >= 0.9 then
			store.see().open = false
		end
	end)
	local visit = s:open(1)
	return visit ~= nil and visit.data.gold == 9 and t <= 1.5, `after {t} s`
end)
check("after a crash the visit takes over within half a minute", function()
	local store, t = shop({ gold = 9, by = "old", open = true }), 0
	local s = Save.new(store, function(n)
		t += n
	end)
	local visit = s:open(1)
	return visit ~= nil and t >= 20 and t <= 35, `after {t} s`
end)
check("the server tells who is still loading", function()
	local src = game.ServerScriptService.LTDServer.Source
	local wants = { "saver:open(p.UserId, function", "party = #here()", 'what == "Home" then%s+if Cfg.Map ~= "Lobby" and not', "TeleportInitFailed:Connect%(function%(p: Player, result: Enum.TeleportResult, why: string, " }
	local missing = {}
	for i, w in wants do
		if not src:find(w, 1, i < 3) then
			table.insert(missing, i)
		end
	end
	return #missing == 0, `missing {#missing}: {names(missing)}`
end)
L:Destroy()
return table.concat(out, "\n")
