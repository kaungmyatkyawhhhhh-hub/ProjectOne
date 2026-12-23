-- Gift check: one gift for every day you play, and a missed day costs nothing. Run in Edit with execute_luau. Works on copies, changes nothing. Every line must say PASS.
local L = game.ReplicatedStorage.LTD:Clone()
local C, Goals = require(L.Config), require(L.Goals)
local Save = require(game.ServerScriptService:FindFirstChild("LTDServer", true).Save:Clone())
local out = {}
local function check(name, f)
	local ran, ok, why = pcall(f)
	table.insert(out, `{if ran and ok then "PASS" else "FAIL"}  {name}  ({if ran then why else tostring(ok):match("[^:]*$")})`)
end
local function someone(data, day)
	local p = Instance.new("Configuration")
	Save.apply(p, data, C)
	Goals.fresh(p, day)
	return p
end
local got = {}
local function give(kind)
	table.insert(got, kind)
end
check("no gift before the first match, one right after it", function()
	local p = someone({}, 10)
	local before = Goals.gift(p)
	p:SetAttribute("Played", true)
	return before == nil and Goals.gift(p) == 1, "1"
end)
check("one gift a day, the next one tomorrow", function()
	local p = someone({ played = true, gold = 50 }, 10)
	local a = Goals.takeGift(p, give)
	local b = Goals.takeGift(p, give)
	Goals.fresh(p, 11)
	return a == Goals.Gifts[1] and b == nil and p:GetAttribute("Gold") == 50 + a.Gold and Goals.gift(p) == 2, "+" .. a.Gold
end)
check("ten days away: you go on where you were", function()
	local p = someone({ played = true, gold = 50 }, 10)
	Goals.takeGift(p, give)
	local q = someone(Save.pack(p, C), 21)
	return Goals.gift(q) == 2, "gift 2"
end)
check("the second gift is a new friend, and all seven are real things", function()
	got = {}
	local p, gold = someone({ played = true, gold = 0 }, 10), 0
	for d = 11, 17 do
		local g = Goals.takeGift(p, give)
		gold += g.Gold or 0
		if d == 12 and not g.Unit then
			return false, "2 is gold"
		end
		Goals.fresh(p, d)
	end
	for _, k in got do
		assert(C.Units[k] and C.Legends[k] == nil, k)
	end
	return #Goals.Gifts == 7 and Goals.gift(p) == 1 and p:GetAttribute("Gold") == gold, `{table.concat(got, ", ")} and {gold} gold, then from the start`
end)
L:Destroy()
return table.concat(out, "\n")
