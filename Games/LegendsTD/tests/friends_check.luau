-- Friends and numbers check: gold for playing together, and what the owner sees in the Creator Dashboard. Run in Edit with execute_luau. Works on copies, changes nothing. Every line must say PASS.
local L = game.ReplicatedStorage.LTD:Clone()
local C = require(L.Config)
local S = game.ServerScriptService:FindFirstChild("LTDServer", true)
local Stats = S:FindFirstChild("Stats") and require(S.Stats:Clone())
local out = {}
local function check(name, f)
	local ran, ok, why = pcall(f)
	table.insert(out, `{if ran and ok then "PASS" else "FAIL"}  {name}  ({if ran then why else tostring(ok):match("[^:]*$")})`)
end
local function fake() -- takes the place of AnalyticsService and writes down what it is told
	local said = {}
	return said, setmetatable({}, { __index = function(_, k)
		return function(_, ...)
			table.insert(said, { k, ... })
		end
	end })
end
check("friends in the match: 10% more gold for each, three at most, none alone", function()
	return C.together(175, 0) == 0 and C.together(200, 1) == 20 and C.together(200, 3) == 60 and C.together(200, 9) == 60, "0 20 60 60"
end)
check("the extra gold is part of what a match pays, so a second chance does not pay it twice", function()
	local s = S.Source:match("local function reward%(.-\nend") or ""
	return s:find("Paid.rest(sim.players[p.UserId], pay(p,", 1, true) ~= nil, "through the same door"
end)
check("the first steps are counted once each, in order", function()
	local said, service = fake()
	local st, p = Stats.new(service), Instance.new("Configuration")
	for _, k in { "Joined", "Placed", "Placed", "Upgraded", "Won" } do
		st:step(p, k)
	end
	local last = 0
	for _, e in said do
		assert(e[1] == "LogOnboardingFunnelStepEvent" and e[3] > last, "order")
		last = e[3]
	end
	return #said == 4, `{#said} of 5 told`
end)
check("gold in and gold out are told with the balance, never zero", function()
	local said, service = fake()
	local st, p = Stats.new(service), Instance.new("Configuration")
	p:SetAttribute("Gold", 300)
	st:gold(p, 100, "Match")
	st:gold(p, 0, "Match")
	st:gold(p, -150, "Chest")
	return #said == 2 and said[1][3] == Enum.AnalyticsEconomyFlowType.Source and said[2][3] == Enum.AnalyticsEconomyFlowType.Sink and said[2][5] == 150 and said[2][6] == 300, "+100, -150"
end)
check("a service that breaks never breaks the match", function()
	local st = Stats.new(setmetatable({}, { __index = function()
		error("down")
	end }))
	local p = Instance.new("Configuration")
	p:SetAttribute("Gold", 1)
	st:step(p, "Joined")
	st:gold(p, 5, "Match")
	st:match(p, { mode = "EL SILBON", map = "Plains", win = true, wave = 8 })
	return true, "quiet"
end)
check("every door for gold is counted: match, goal, chest", function()
	local s = S.Source
	local n = 0
	for _, w in { '"Match")', '"Goal")', '"Chest")' } do
		n += if s:find("stats:gold%(p, .-" .. w:gsub("[%(%)]", "%%%0")) then 1 else 0
	end
	return n == 3, `{n} of 3`
end)
do -- who may place how many
	local Sim = require(game.ServerScriptService:FindFirstChild("LTDServer", true).Sim:Clone())
	C.use("Silbon", false, "Plains")
	local function room(s, id) -- places until the match says no
		s.players[id].coins = 1e6
		local n = 0
		for x = -90, 90, 7 do
			for z = -60, 60, 7 do
				n += if s:act(id, "Place", Vector3.new(x, 0, z) * 0.45, "Llanero") then 1 else 0
			end
		end
		return n
	end
	check("four friends can each build a whole team, not four units", function()
		local s = Sim.new(C, 1)
		for i = 1, 4 do
			s:join(i, { Llanero = 1 })
		end
		local a, b = room(s, 1), room(s, 4)
		return a == 8 and b == 8, `{a} and {b} units`
	end)
	check("who comes late can still build, however many already stand", function()
		local s = Sim.new(C, 1)
		s:join(1, { Llanero = 1 })
		local a = room(s, 1)
		s:join(2, { Llanero = 1 })
		local b = room(s, 2)
		return a == 16 and b == 12, `{a}, then {b}`
	end)
end
L:Destroy()
return table.concat(out, "\n")
