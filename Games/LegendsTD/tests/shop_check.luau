-- Shop check: what Robux buys, and the second chance. Run in Edit with execute_luau. Works on copies, changes nothing. Every line must say PASS.
local L = game.ReplicatedStorage.LTD:Clone()
local C = require(L.Config)
local S = game.ServerScriptService:FindFirstChild("LTDServer", true)
local Sim, Save = require(S.Sim:Clone()), require(S.Save:Clone())
local Paid = S:FindFirstChild("Paid") and require(S.Paid:Clone())
local out = {}
local function check(name, f)
	local ran, ok, why = pcall(f)
	table.insert(out, `{if ran and ok then "PASS" else "FAIL"}  {name}  ({if ran then why else tostring(ok):match("[^:]*$")})`)
end
local function someone(data)
	local p = Instance.new("Configuration")
	Save.apply(p, data or {}, C)
	return p
end
local function lost(wave)
	C.use("Silbon", false, "Plains")
	local s = Sim.new(C, 1)
	s:join(1, { Llanero = 1 })
	s:act(1, "Place", Vector3.new(-30, 0, 8) * C.Scale, "Llanero")
	s.wave, s.phase, s.baseHP = wave, "Wave", 0
	s:step(0.05)
	return s
end
check("nothing for sale rolls dice, touches gold or luck", function()
	for _, q in C.Shop do
		assert(({ Slot = true, Fast = true, Pack = true, Life = true })[q.Key], q.Key)
		for _, k in q.Units or {} do
			assert(C.Units[k], k)
		end
	end
	return #C.Shop == 4, "slot, speed, fixed team, second chance"
end)
check("without an id nothing is shown", function()
	local n = 0
	for _, q in C.Shop do
		n += if q.Id > 0 then 1 else 0
	end
	return #C.selling(false) == n and #C.selling(true) == #C.Shop, `{n} live now`
end)
check("the sixth place: six come along, without it five, also after loading", function()
	local units, team = {}, {}
	for _, k in C.UnitOrder do
		units[k] = 1
		table.insert(team, k)
	end
	local function count(owned)
		local p, n = someone({ units = units, team = team, owned = owned }), 0
		for _, k in C.UnitOrder do
			n += if p:GetAttribute("E_" .. k) then 1 else 0
		end
		return n
	end
	return count({ "Slot" }) == 6 and count(nil) == 5, "6 and 5"
end)
check("a receipt counts once, however often it comes", function()
	local p = someone()
	local a, b, c = Paid.take(p, "Life", "bill-1"), Paid.take(p, "Life", "bill-1"), Paid.take(p, "Life", "bill-2")
	local q = someone(Save.pack(p, C))
	Paid.take(q, "Life", "bill-1")
	return a and not b and c and p:GetAttribute("Lives") == 2 and q:GetAttribute("Lives") == 2, "2 bills, 2 chances, also after saving"
end)
check("the fixed team is given once", function()
	local p, given = someone(), {}
	local function give(k)
		table.insert(given, k)
	end
	Paid.pack(p, C, give)
	p:SetAttribute("P_Pack", true)
	Paid.pack(p, C, give)
	Paid.pack(p, C, give)
	return table.concat(given, " ") == "Capybara Gallo" and Save.pack(p, C).packed == true, table.concat(given, " ")
end)
check("second chance: same wave again, half the base, your units stay", function()
	local s = lost(5)
	local was = s.result
	local ok = s:again()
	local wave, units = s.wave, 0
	for _ in s.units do
		units += 1
	end
	for _ = 1, 200 do
		s:step(0.05)
	end
	return was == "Lose" and ok and wave == 4 and s.wave == 5 and units == 1 and s.baseHP <= C.BaseHP / 2, `wave {s.wave}, base {C.BaseHP / 2}`
end)
check("only one second chance in a match, never after a win", function()
	local s = lost(5)
	s:again()
	s.baseHP, s.phase = 0, "Wave"
	s:step(0.05)
	local twice = s:again()
	local w = lost(3)
	w.result = "Win"
	return not twice and s.result == "Lose" and not w:again(), "once"
end)
check("the gold for the waves is paid once, a second chance pays only the rest", function()
	C.use("Silbon", false, "Plains")
	local all, first, rest = C.gold(true, #C.Waves), 0, 0
	local who = {}
	first = Paid.rest(who, C.gold(false, 5))
	rest = Paid.rest(who, all)
	return first == C.gold(false, 5) and first + rest == all and Paid.rest(who, all) == 0, `{first} + {rest} = {all}`
end)
check("bought help never counts for the best list: no second chance, no sixth unit", function()
	local s = lost(5)
	local clean = s:fair(1)
	s:again()
	local helped = s:fair(1)
	local t = lost(5)
	t.players[1].kinds = { a = true, b = true, c = true, d = true, e = true }
	local five = t:fair(1)
	t.players[1].kinds.f = true
	local server = S.Source:match("local function cash%(.-\nend") or ""
	return clean and not helped and five and not t:fair(1) and server:find("sim:fair(p.UserId)", 1, true) ~= nil, "counts, does not, counts, does not"
end)
check("speed: 1x, 2x, and 3x only for who has it", function()
	return C.nextSpeed(1, false) == 2 and C.nextSpeed(2, false) == 1 and C.nextSpeed(2, true) == 3 and C.nextSpeed(3, true) == 1 and C.nextSpeed(3, false) == 1, "1 2 (3) 1"
end)
L:Destroy()
return table.concat(out, "\n")
