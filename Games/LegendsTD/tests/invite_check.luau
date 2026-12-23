-- Invite check: gold for bringing a new friend. Run in Edit with execute_luau. Works on copies, changes nothing. Every line must say PASS.
local L = game.ReplicatedStorage.LTD:Clone()
local C = require(L.Config)
local S = game.ServerScriptService:FindFirstChild("LTDServer", true)
local Invite, Save = S:FindFirstChild("Invite") and require(S.Invite:Clone()), require(S.Save:Clone())
local out = {}
local function check(name, f)
	local ran, ok, why = pcall(f)
	table.insert(out, `{if ran and ok then "PASS" else "FAIL"}  {name}  ({if ran then why else tostring(ok):match("[^:]*$")})`)
end
local function shop(broken)
	local s = { d = {} }
	function s:GetAsync(k)
		assert(not broken, "down")
		return self.d[k]
	end
	function s:UpdateAsync(k, f)
		assert(not broken, "down")
		local v = f(self.d[k])
		if v ~= nil then
			self.d[k] = v
		end
		return v
	end
	return s
end
local function someone(data)
	local p = Instance.new("Configuration")
	Save.apply(p, data or {}, C)
	return p
end
local function nap() end
check("only somebody new counts, and nobody invites himself", function()
	return Invite.host({}, 77, 5) == 77 and Invite.host({ gold = 0 }, 77, 5) == 0 and Invite.host({}, 5, 5) == 0 and Invite.host({}, 0, 5) == 0 and Invite.host({}, nil, 5) == 0, "first visit ever"
end)
check("the new one gets gold after the first match, once, also after a new visit", function()
	local p = someone()
	p:SetAttribute("Host", 77)
	local before = p:GetAttribute("Gold")
	local host, gold = Invite.played(p, C)
	local again = Invite.played(p, C)
	local later = Invite.played(someone(Save.pack(p, C)), C)
	return host == 77 and gold == C.Guest.New and p:GetAttribute("Gold") == before + gold and not again and not later, `+{gold}`
end)
check("not finished yet: the invitation is still there at the next visit", function()
	local p = someone()
	p:SetAttribute("Host", 77)
	return Invite.played(someone(Save.pack(p, C)), C) == 77, "kept in the save"
end)
check("the one who invited gets it later, wherever he is, and only once", function()
	local store, p = shop(), someone()
	Invite.post(store, 77, nap)
	Invite.post(store, 77, nap)
	local before = p:GetAttribute("Gold")
	local n, gold = Invite.claim(store, 77, p, C)
	local more = Invite.claim(store, 77, p, C)
	return n == 2 and gold == 2 * C.Guest.Host and p:GetAttribute("Gold") == before + gold and more == 0, `2 friends, +{gold}`
end)
check("at most ten friends, also over many visits", function()
	local store, p, all = shop(), someone(), 0
	for visit = 1, 3 do
		for _ = 1, 6 do
			Invite.post(store, 77, nap)
		end
		all += Invite.claim(store, 77, p, C)
		p = someone(Save.pack(p, C))
	end
	return all == C.Guest.Max and p:GetAttribute("Guests") == C.Guest.Max, `{all} of 18 paid`
end)
check("a store that is down gives nothing and breaks nothing", function()
	local p = someone()
	Invite.post(shop(true), 77, nap)
	return Invite.claim(shop(true), 77, p, C) == 0 and Invite.claim(nil, 77, p, C) == 0, "0"
end)
check("a refilled base bar gets its colour back", function()
	local hud = L.Hud.Source
	return hud:find("function Hud.hpColor", 1, true) ~= nil and hud:find("baseFill.BackgroundColor3 = Hud.hpColor()", 1, true) ~= nil, "it stayed red after a lost match"
end)
L:Destroy()
return table.concat(out, "\n")
