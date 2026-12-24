-- Night Market + crates, Play test (24 Dec 2026). Studio Play on the TEST store only (PlayerData storeName
-- "CityLegends_test"). First on the Server: SERVER part (below), then this file on the Client. About 40 s.
--   SERVER: local p = game.Players:GetPlayers()[1] p:SetAttribute("TestNotOwned", true) p:SetAttribute("SetCash", 20000000)
-- Every line says PASS or FAIL; the last line counts them.
local R = game.ReplicatedStorage.Remotes
local rules = require(game.ReplicatedStorage.Shared.CrateRules:Clone())
local out, bad = {}, 0
local function check(name, ok, more)
	if not ok then
		bad += 1
	end
	table.insert(out, (ok and "PASS " or "FAIL ") .. name .. (more and (" (" .. tostring(more) .. ")") or ""))
end
local function twice(remote, what, a)
	local got = {}
	for i = 1, 2 do
		task.spawn(function()
			got[i] = remote:InvokeServer(what, a)
		end)
	end
	local t = os.clock()
	while not (got[1] and got[2]) and os.clock() - t < 10 do
		task.wait()
	end
	return got[1] or {}, got[2] or {}
end

-- 1. Night Market: each of the four, tapped twice at once
for _, slot in { "car", "wheels", "part", "plate" } do
	local s = R.NightCall:InvokeServer("state")
	local offer = s.offers[slot]
	if not offer then
		check("night " .. slot .. " on offer", slot == "plate" and not s.plateReady, "none")
		continue
	end
	local a, b = twice(R.NightCall, "buy", { slot = slot, block = s.block, n = s.n, price = offer.price })
	local after = R.NightCall:InvokeServer("state")
	check("night " .. slot .. " two taps, one bought", (a.ok == true) ~= (b.ok == true), tostring(a.key) .. " / " .. tostring(b.key))
	check("night " .. slot .. " paid once", s.cash - after.cash == offer.price, s.cash - after.cash .. " of " .. offer.price)
	check("night " .. slot .. " count down by 1", after.offers[slot].left == offer.left - 1, offer.left .. " > " .. after.offers[slot].left)
	check("night " .. slot .. " 10% off", offer.price <= offer.old * 0.9 + 1, offer.old .. " > " .. offer.price)
end
-- sold out / wrong price / nonsense
local s = R.NightCall:InvokeServer("state")
local r = R.NightCall:InvokeServer("buy", { slot = "car", block = s.block, n = s.n, price = s.offers.car.price })
check("night car sold out", not r.ok, r.key)
r = R.NightCall:InvokeServer("buy", { slot = "part", block = s.block, n = s.n, price = 1 })
check("night wrong price refused", not r.ok, r.key)
r = R.NightCall:InvokeServer("buy", { slot = "part", block = s.block, n = s.n, price = 0 / 0 })
check("night NaN price refused", not r.ok, r.key)
r = R.NightCall:InvokeServer("buy", "x")
check("night nonsense refused", not r.ok, r.key)

-- 2. Crates: two taps, one paid; no second one until the first was seen
local function sum(list)
	local n = 0
	for _, x in list do
		n += x.back
	end
	return n
end
for _, case in { { "Basic", 1 }, { "Premium", 1 }, { "Premium", 5 } } do
	local crate, count = case[1], case[2]
	local before = R.CrateCall:InvokeServer("seen")
	local a, b = twice(R.CrateCall, "open", { crate = crate, count = count })
	local good = a.ok and a or b
	check(crate .. " x" .. count .. " two taps, one opened", (a.ok == true) ~= (b.ok == true), tostring(a.key) .. " / " .. tostring(b.key))
	local st = good.state
	local list = st and st.unseen and st.unseen.list or {}
	check(crate .. " x" .. count .. " results", #list == count, #list)
	check(crate .. " x" .. count .. " cash", st and before.cash - st.cash == rules.Cash[crate].price * count - sum(list), st and before.cash - st.cash)
end
r = R.CrateCall:InvokeServer("open", { crate = "Skyfreight", count = 1 })
check("Skyfreight closed", not r.ok, r.key)
r = R.CrateCall:InvokeServer("open", { crate = "Premium", count = 1000 })
check("1000 crates refused", not r.ok, r.key)
local st = R.CrateCall:InvokeServer("seen")
check("sky not told to the client", st.sky == nil)
check("cars wait for pick-up", #st.waiting > 0, #st.waiting)
table.insert(out, (bad == 0 and "ALL PASS " or bad .. " FAILED of ") .. #out)
return table.concat(out, "\n")
