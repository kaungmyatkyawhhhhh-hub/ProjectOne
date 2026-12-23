-- Codes check: a word from a video gives gold, once for each player. Run in Edit with execute_luau. Works on copies, changes nothing. Every line must say PASS.
local L = game.ReplicatedStorage.LTD:Clone()
local C = require(L.Config)
local S = game.ServerScriptService:FindFirstChild("LTDServer", true)
local Codes, Save = S:FindFirstChild("Codes") and require(S.Codes:Clone()), require(S.Save:Clone())
local out = {}
local function check(name, f)
	local ran, ok, why = pcall(f)
	table.insert(out, `{if ran and ok then "PASS" else "FAIL"}  {name}  ({if ran then why else tostring(ok):match("[^:]*$")})`)
end
local list = { MIA10 = { Gold = 100, Until = 2000 }, OPEN = { Gold = 50 } }
local function someone(data)
	local p = Instance.new("Configuration")
	Save.apply(p, data or {}, C)
	return p
end
check("small letters and spaces are fine, the gold comes", function()
	local p = someone()
	local before = p:GetAttribute("Gold")
	local n, why = Codes.take(p, " mia10 ", list, 1000)
	return n == 100 and p:GetAttribute("Gold") == before + 100, why
end)
check("once for each player, also after a new visit", function()
	local p = someone()
	Codes.take(p, "MIA10", list, 1000)
	local again = Codes.take(p, "MIA10", list, 1000)
	local q = someone(Save.pack(p, C))
	return again == nil and Codes.take(q, "MIA10", list, 1000) == nil and Codes.take(q, "OPEN", list, 1000) == 50, "used stays used"
end)
check("an old code and a wrong word say what is wrong and give nothing", function()
	local p = someone()
	local before = p:GetAttribute("Gold")
	local a, old = Codes.take(p, "MIA10", list, 3000)
	local b, no = Codes.take(p, "HELLO", list, 1000)
	local c = Codes.take(p, 5, list, 1000)
	local d = Codes.take(p, string.rep("A", 5000), list, 1000)
	return not a and not b and not c and not d and old ~= no and p:GetAttribute("Gold") == before, `{old} / {no}`
end)
check("guessing is slow: five words a minute", function()
	local p, n = someone(), 0
	for i = 1, 9 do
		local _, why = Codes.take(p, "X" .. i, list, 1000)
		n += if why == Codes.Slow then 1 else 0
	end
	return n == 4 and Codes.take(p, "OPEN", list, 1061) == 50, `{n} of 9 stopped`
end)
check("nobody can read the codes in the game files", function()
	for _, m in L:GetDescendants() do
		if m:IsA("LuaSourceContainer") and m.Source:find("Until =", 1, true) then
			return false, m.Name
		end
	end
	return S:FindFirstChild("Codes") ~= nil, "only on the server"
end)
L:Destroy()
return table.concat(out, "\n")
