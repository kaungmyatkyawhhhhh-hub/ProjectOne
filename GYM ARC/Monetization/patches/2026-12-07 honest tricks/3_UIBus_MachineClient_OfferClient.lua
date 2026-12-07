-- Run in Studio Edit (execute_luau). Idempotent guard: stops if OfferClient already has "NEED_GAP".
local SES = game:GetService("ScriptEditorService")
local function patch(script_, pairs_)
	local s = script_.Source
	for _, p in ipairs(pairs_) do
		local a, b = string.find(s, p[1], 1, true)
		assert(a, script_.Name .. " not found: " .. p[1]:sub(1, 50))
		assert(not string.find(s, p[1], b + 1, true), script_.Name .. " not unique: " .. p[1]:sub(1, 50))
		s = s:sub(1, a - 1) .. p[2] .. s:sub(b + 1)
	end
	local f, err = loadstring(s)
	assert(f, script_.Name .. ": " .. tostring(err))
	return s
end
local oc = game.StarterPlayer.StarterPlayerScripts.OfferClient
assert(not string.find(oc.Source, "NEED_GAP", 1, true), "already applied")
local ui = game.ReplicatedStorage.Shared.UI.UIBus
local uiS = patch(ui, { { "UIBus.RepFlash = signal()", "UIBus.TooHeavy = signal()        -- (7 Dec, honest tricks) (machine id) a lift was TOO HEAVY (MachineClient): OfferClient's need moment\nUIBus.RepFlash = signal()" } })
local mc = game.StarterPlayer.StarterPlayerScripts.MachineClient
local mcS = patch(mc, { { [[Notify.Toast("TOO HEAVY!", "Take plates off: max " .. tostring(m.tiers[o].weight) .. " lb", "x", Colors.Red, "tooHeavy")]],
	[[Notify.Toast("TOO HEAVY!", "Take plates off: max " .. tostring(m.tiers[o].weight) .. " lb", "x", Colors.Red, "tooHeavy")
		if UIBus.TooHeavy then UIBus.TooHeavy:Fire(m.id) end -- (7 Dec, honest tricks: OfferClient's TOO HEAVY moment)]] } })
local block = [==[-- (7 Dec, honest tricks; founder: "use the best psychological tricks and marketing", Gym League study USE list) NEED
-- MOMENTS: the right pass at the moment a kid feels the need for it. ONE card at a time (show() / free()), never in the
-- tutorial or calm period (inTutorial), never on a first visit (firstVisit: the first 2 hours after the first join), each
-- moment at most once a session and NEED_GAP apart. Honest words only: no timers, no "last chance", no shaming.
local NEED_GAP = 8 * 60
local need = { last = -math.huge, shown = {} }
function need.firstVisit(data): boolean
	local first = data.meta and data.meta.firstJoin or 0
	return first <= 0 or os.time() - first < 2 * 3600
end
function need.ready(id: string, data): boolean
	return data ~= nil and not need.shown[id] and os.clock() - need.last >= NEED_GAP and not inTutorial(data) and not need.firstVisit(data) and free()
end
function need.card(id: string, pass, title: string, text: string)
	need.shown[id] = true
	need.last = os.clock()
	show({ id = id, art = pass.art, title = title, text = text, buy = { { key = pass.key, pass = true } } })
end
-- the pass for "lifting more": PUMPED (cheap), else AUTO + 2X EXP (owning neither part; the REAL separate sum), else 2X EXP
function need.strength()
	if forSale("Pumped") and player:GetAttribute("Pass_Pumped") ~= true then
		return Passes.Pumped, "PUMPED: +15% EXP on every rep, forever."
	end
	local pack = Passes.AutoGainsPack
	if pack and Monetization.ForSale(pack) and Monetization.BundleOpen(pack) then
		local prices = {}
		for _, key in ipairs(pack.grants) do prices[key] = Passes[key] and ShopPrices.Get(Passes[key]) end
		return pack, "AUTO REP + 2X EXP: reps for you and double EXP, forever. Separately R$ " .. Kit.Format(Monetization.Separately(pack, prices)) .. "."
	end
	if forSale("DoubleGains") and player:GetAttribute("Pass_DoubleGains") ~= true then
		return Passes.DoubleGains, "2X EXP: double EXP on every rep, forever."
	end
	return nil
end
-- TOO HEAVY (MachineClient): once the struggle and its toast are over
function need.tooHeavy()
	if not need.ready("NeedTooHeavy", ClientData.Get()) then return end
	local pass, text = need.strength()
	if pass then need.card("NeedTooHeavy", pass, "Too heavy? Get strong faster", text) end
end
UIBus.TooHeavy.Event:Connect(function() task.delay(2.5, need.tooHeavy) end)
-- a NEW GYM opens (Machines.GymUnlock: your Growth Spurts reach it): after its celebration, the next step of the pass
-- ladder (Monetization.NextStep)
do
	local Machines = require(Shared.Config.Machines)
	local function gymLevel(): number
		local data = ClientData.Get()
		return if data and data.growthSpurts ~= nil then Machines.GymLevel(data) else 0
	end
	local before = gymLevel()
	function need.newGym()
		local waited = 0
		while not free() and waited < 120 do task.wait(2) waited += 2 end
		if not need.ready("NeedNewGym", ClientData.Get()) then return end
		local pass = Monetization.NextStep()
		if pass then need.card("NeedNewGym", pass, "New gym open! Train it faster", pass.text) end
	end
	ClientData.Changed:Connect(function(path)
		if path[1] ~= "growthSpurts" then return end
		local now = gymLevel()
		local opened = false
		for gym, at in pairs(Machines.GymUnlock) do
			if at > before and at <= now and gym ~= "Seasonal" and gym ~= "Dumbbell" then opened = true end
		end
		before = now
		if not opened then return end
		task.delay(30, need.newGym)
	end)
end
-- KEEP IT? (loss framing on a REAL timer): a GAINS / STAMINA / TITAN boost you have running ends in under a minute and you
-- have none left in ITEMS: one quiet "Keep it" that opens its shop. Once a session per boost, never in the tutorial.
do
	local KEEP = { "GainsSupp", "StaminaSupp", "TitanSerum" }
	local keepShown = {}
	task.spawn(function()
		while true do
			task.wait(5)
			local data = ClientData.Get()
			for _, id in ipairs(KEEP) do
				local untilTime = player:GetAttribute("Item_" .. id)
				local left = if type(untilTime) == "number" then untilTime - Workspace:GetServerTimeNow() else -1
				local held = data and type(data.items) == "table" and tonumber(data.items[id]) or 0
				if left > 5 and left <= 60 and held <= 0 and not keepShown[id] and suppForSale(id) and data and not inTutorial(data) and free() then
					keepShown[id] = true
					local item = Boosts.ById[id]
					if item then
						show({ id = "KeepIt_" .. id, art = item.icon, title = "Your " .. item.name .. " ends in under 1 min",
							text = "Keep " .. item.short .. " going?", buy = { { open = { "KeepIt_" .. id, id }, label = "Keep it" } } })
					end
				end
			end
		end
	end)
end
-- Studio only: Workspace TestNeed = "TooHeavy" / "NewGym" runs that need moment now (its once-a-session / gap rules reset)
if game:GetService("RunService"):IsStudio() then
	Workspace:GetAttributeChangedSignal("TestNeed"):Connect(function()
		local id = Workspace:GetAttribute("TestNeed")
		need.shown, need.last = {}, -math.huge
		if id == "TooHeavy" then need.tooHeavy() elseif id == "NewGym" then task.spawn(need.newGym) end
	end)
end
-- (7 Dec, honest tricks) GIFTS (PassSocialService): the notes, with the kit's reward card / toast
Remotes.PlayerEvent.OnClientEvent:Connect(function(kind, info)
	if type(info) ~= "table" then return end
	if kind == "GiftReceived" then
		Notify.Reward("A GIFT!", tostring(info.from) .. " gave you " .. tostring(info.pass) .. ". It's yours forever.", "gift", Colors.Gold, "QuestClaim", "gift")
	elseif kind == "GiftSent" then
		Notify.Reward("GIFT SENT!", tostring(info.to) .. " now has " .. tostring(info.pass) .. ".", "gift", Colors.Gold, "QuestClaim", "gift")
	elseif kind == "GiftCredit" then
		Notify.Toast("Gift saved", "Send your " .. tostring(info.pass) .. " gift to a player any time.", "gift", Colors.Gold, "giftCredit")
	elseif kind == "GiftShout" then
		Notify.Toast(tostring(info.from) .. " gifted " .. tostring(info.pass), "to " .. tostring(info.to) .. "!", "gift", Colors.Gold, "giftShout")
	elseif kind == "GiftFailed" then
		local why = ({ owned = "They already have it.", gone = "They left the server.", loading = "They're still loading: try again soon.", self = "Pick another player." })[info.reason]
		Notify.Toast("Can't send the gift", why or "Try again.", "x", Colors.Red, "giftFail")
	end
end)

-- (prompt 60) the Starter Pack bought: the items fly to their places]==]
local ocS = patch(oc, { { "-- (prompt 60) the Starter Pack bought: the items fly to their places", block } })
SES:UpdateSourceAsync(ui, function() return uiS end)
SES:UpdateSourceAsync(mc, function() return mcS end)
SES:UpdateSourceAsync(oc, function() return ocS end)
return "ok"
