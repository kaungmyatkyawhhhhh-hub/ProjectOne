-- LIFT BOOST (9 Dec 2026, payer-conversion; founder relaying the owner: "cheap boost on the lift panel", like Winter Arc's
-- MEGA PUMP 9 R$ on its plate panel). Run in Studio Edit (execute_luau). Set PRODUCT_ID first. Stops if already applied.
local PRODUCT_ID = 3741764895 -- the Creator Hub id of "2X EXP 15 Min" (15 R$; created 9 Dec by creator-hub-ids). nil = the slab shows only in Studio
local SES = game:GetService("ScriptEditorService")
local function patch(src, find, new, name)
	local a, b = string.find(src, find, 1, true)
	assert(a, name .. " not found: " .. find:sub(1, 60))
	assert(not string.find(src, find, b + 1, true), name .. " not unique: " .. find:sub(1, 60))
	return src:sub(1, a - 1) .. new .. src:sub(b + 1)
end
local function check(src, name) local f, err = loadstring(src) assert(f, name .. ": " .. tostring(err)) end

-- 1. Config/Monetization: the product (starts the existing WheyIsolate boost: +100% EXP, 15 min, stacks to 60) + LiftBoost
local monM = game.ReplicatedStorage.Shared.Config.Monetization
local m = monM.Source
assert(not m:find("LiftBoost2x", 1, true), "already applied")
m = patch(m, [[	{ key = "Gift_Pumped",]], string.format([[	-- (9 Dec, payer-conversion; owner via founder: a cheap boost ON the lift panel) 2X EXP for 15 min, bought where you lift:
	-- starts Config/Boosts WheyIsolate (+100%% EXP, 15 min; buying again adds 15 min, up to Boosts.MaxSeconds 60 min, like any
	-- timed item). Only on the lift panel's gold slab (MachineHud / MachineClient), never a popup. Price from lift_boost_sim.
	{ key = "LiftBoost2x", id = %s, store = false, start = { "WheyIsolate" }, name = "2X EXP 15 Min", price = 15,
		text = "2x EXP for 15 min. Again = +15 min (up to 60)." },
	{ key = "Gift_Pumped",]], tostring(PRODUCT_ID)), "Monetization")
m = patch(m, "\nreturn Monetization", [[

-- (9 Dec) the lift panel's boost slab: which product, which boost it runs, hidden in a new player's first minutes
Monetization.LiftBoost = { product = "LiftBoost2x", boost = "WheyIsolate", hideFirstSeconds = 180 }

return Monetization]], "Monetization")
check(m, "Monetization")

-- 2. MachineHud: the slab right above PUMP (same width), in the column's room
local hudM = game.ReplicatedStorage.Shared.UI.MachineHud
local h = hudM.Source
h = patch(h, "MachineHud.AutoHeightLocked = 40", [[MachineHud.BoostHeight = 34 -- (9 Dec) the lift boost slab above PUMP
MachineHud.AutoHeightLocked = 40]], "MachineHud")
h = patch(h, "\thud.pumpButton = pump\n", [[	hud.pumpButton = pump
	-- (9 Dec, payer-conversion; owner via founder: "cheap boost on the lift panel") 2X EXP 15 MIN on the kit's gold buy slab,
	-- right above PUMP (same width). MachineClient decides when it shows (never in the tutorial or a new player's first
	-- 3 min) and keeps its text: the price, or the time left while the boost runs.
	local boostSlab, setBoostText = Kit.Slab("Gold", { Name = "LiftBoost", AnchorPoint = Vector2.new(1, 1), Visible = false,
		Position = UDim2.new(1, -corner, 1, -(corner + MachineHud.RepSize.Y + MachineHud.Gap + MachineHud.PumpSize.Y + MachineHud.Gap)),
		Size = UDim2.fromOffset(MachineHud.PumpSize.X, MachineHud.BoostHeight), Parent = stack }, { text = "2X EXP 15 MIN", robux = 15 })
	hud.boostButton, hud.setBoostText = boostSlab, setBoostText
]], "MachineHud")
h = patch(h, [[		Layout.Set(pump, "Position", UDim2.new(1, -placed.repRight, 1, -(placed.repBottom + MachineHud.RepSize.Y + MachineHud.Gap)))
]], [[		Layout.Set(pump, "Position", UDim2.new(1, -placed.repRight, 1, -(placed.repBottom + MachineHud.RepSize.Y + MachineHud.Gap)))
		Layout.Set(hud.boostButton, "Position", UDim2.new(1, -placed.repRight, 1,
			-(placed.repBottom + MachineHud.RepSize.Y + MachineHud.Gap + MachineHud.PumpSize.Y + MachineHud.Gap)))
]], "MachineHud")
h = patch(h, "local pumpTop = rootH - (repBottom + MachineHud.RepSize.Y + gap + MachineHud.PumpSize.Y)",
	"local pumpTop = rootH - (repBottom + MachineHud.RepSize.Y + gap + MachineHud.PumpSize.Y)\n\t\t\t- (if hud.boostButton and hud.boostButton.Visible then MachineHud.BoostHeight + gap else 0) -- (9 Dec: the boost slab's room)",
	"MachineHud")
check(h, "MachineHud")

-- 3. MachineClient: when the slab shows, its text, the tap
local mcS = game.StarterPlayer.StarterPlayerScripts:FindFirstChild("MachineClient", true)
local c = mcS.Source
c = patch(c, "\trefreshAuto()\nend\n\n-- Auto Lift pass: while it's switched on", [[	refreshAuto()
end

-- (9 Dec, payer-conversion; owner via founder: "cheap boost on the lift panel", zero sales at ~8 CCU, Winter Arc sells MEGA
-- PUMP 9 R$ on its plate panel) LIFT BOOST: 2X EXP for 15 min on the gold slab above PUMP. Honest: a real timed boost (the
-- WheyIsolate item), the real live price, a second buy adds 15 min (the slab shows the time left; at the 60 min cap it
-- shows only the time, no price, and a tap does nothing). Hidden in the tutorial and in a new player's first 3 minutes
-- (no paid ask before the core loop). Only this button: never a popup or card.
do
	local MarketplaceService = game:GetService("MarketplaceService")
	local Monetization = require(Shared.Config.Monetization)
	local Boosts = require(Shared.Config.Boosts)
	local okP, ShopPrices = pcall(require, Shared.ShopPrices)
	local cfg = Monetization.LiftBoost or {}
	local item = Boosts.ById[cfg.boost or "WheyIsolate"]
	local function product() return cfg.product and Monetization.ProductByKey[cfg.product] or nil end
	local function left(): number
		local untilTime = player:GetAttribute("Item_" .. (item and item.id or ""))
		return if type(untilTime) == "number" then math.max(0, untilTime - workspace:GetServerTimeNow()) else 0
	end
	local function full(): boolean
		return item ~= nil and left() > Boosts.Max(item) - (item.seconds or 0)
	end
	local function shouldShow(): boolean
		local p = product()
		-- (no id yet: Studio only, for the test receipt; players never see a slab that cannot sell)
		if not (p and item and (p.id or game:GetService("RunService"):IsStudio())) then return false end
		if UIBus.InTutorial() or (UIBus.InTutorialChapter and UIBus.InTutorialChapter()) then return false end
		local data = ClientData.Get()
		local first = data and data.meta and data.meta.firstJoin or 0
		return first > 0 and os.time() - first >= (cfg.hideFirstSeconds or 180)
	end
	local lastText, lastRobux = nil, nil
	task.spawn(function()
		while true do
			task.wait(0.25)
			local show = shouldShow()
			if hud.boostButton.Visible ~= show then hud.boostButton.Visible = show end
			if show then
				local p = product()
				local price = (okP and ShopPrices.Get(p)) or p.price
				local l = left()
				local text = if l > 0 then "2X EXP " .. Boosts.Clock(l) else "2X EXP 15 MIN"
				local robux = if full() then nil else price
				if text ~= lastText or robux ~= lastRobux then
					lastText, lastRobux = text, robux
					hud.setBoostText(text, robux)
				end
			end
		end
	end)
	hud.boostButton.Activated:Connect(function()
		local p = product()
		if not p or not shouldShow() or full() then return end
		if not p.id then warn("[LiftBoost] no product id yet (Studio): use TestReceipt key=LiftBoost2x") return end
		Audio.PlayUI("Click")
		local remote = Remotes:FindFirstChild("PlayerAction")
		if remote then remote:FireServer("ShopEvent", { event = "OfferTapped", offer = "LiftBoost" }) end
		MarketplaceService:PromptProductPurchase(player, p.id)
	end)
end

-- Auto Lift pass: while it's switched on]], "MachineClient")
check(c, "MachineClient")

SES:UpdateSourceAsync(monM, function() return m end)
SES:UpdateSourceAsync(hudM, function() return h end)
SES:UpdateSourceAsync(mcS, function() return c end)
return "ok"
