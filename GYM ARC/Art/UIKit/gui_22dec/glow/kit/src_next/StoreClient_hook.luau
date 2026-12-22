
-- (23 Dec, look E) Config/GlowUI switch "Windows": Shared.UI.GlowStore draws the Store. Every rule stays here: what is sold,
-- prices, owned, the one buy path (buyPicked). The old window is still built, hidden, and never repainted.
if require(Shared.Config.GlowUI).On("Windows") and not require(Shared.Config.GlowUI).OldFrame.Store then
	local GiftPicker = require(Shared.UI.GiftPicker)
	local function passPrice(entry): number?
		local pass = entry.item.pass and Monetization.PassByKey[entry.item.pass]
		return pass and priceOf({ item = pass })
	end
	hero.Visible = false -- (the old first-buy tag counts itself as seen only when this shows)
	local store
	store = require(Shared.UI.GlowStore).Attach({
		modal = modal, items = items, tabs = tabs, hasTab = hasTab, feature = FEATURE, sell = PASS_SELL, bestSeller = Monetization.BestSeller,
		tab = function() return currentTab end,
		pickTab = function(id)
			if currentTab ~= id then Audio.PlayUI("TabTick") end
			picked, pickedByTap = nil, false
			modal.selectTab(id)
			currentTab = id
			store.refresh()
		end,
		picked = function() return if pickedByTap and picked and picked.tab == currentTab and not soldOut(picked) then picked else nil end,
		pick = function(entry)
			if entry then
				Remotes.PlayerAction:FireServer("ShopEvent", { event = "StoreItem" })
				Audio.PlayUI("Click")
				local lim = limitedOf(entry)
				if lim then
					local ok, LimitedShop = pcall(require, Shared.UI.LimitedShop)
					if ok and type(LimitedShop) == "table" then LimitedShop.Open(lim.key) return end
				end
			end
			picked, pickedByTap = entry, entry ~= nil
			store.refresh()
		end,
		click = function() Audio.PlayUI("Click") end,
		buy = function(entry)
			picked = entry
			buyPicked()
		end,
		order = function(entry) return cards[entry.item.key] and cards[entry.item.key].cell.LayoutOrder or 999 end,
		soldOut = function(entry) return soldOut(entry) end,
		owned = function(entry) return owned(entry) end,
		price = function(entry) return if entry.isAura then passPrice(entry) else priceOf(entry) end,
		text = function(entry)
			if entry.isPass and Monetization.BundleParts(entry.item) and PASS_SELL[entry.item.key] then
				local line = separatelyLine(entry.item)
				PASS_SELL[entry.item.key].card, PASS_SELL[entry.item.key][3] = line, line
			end
			return itemText(entry)
		end,
		color = colorOf,
		art = function(image, entry) artFor(image, entry) cropArt(image, entry) end,
		limited = limitedOf,
		limitedLine = limitedLine,
		limitedState = function(lim)
			local state, _, _, serial = limitedNow(lim)
			return state, serial, ShopPrices.Live(lim.product)
		end,
		timeLeft = function(lim): string?
			local state, _, _, serial = limitedNow(lim)
			if state ~= "on" or serial then return nil end
			local s = math.max(0, (lim.endsAt or 0) - os.time())
			local d, h, m = s // 86400, s % 86400 // 3600, s % 3600 // 60
			return (if d > 0 then d .. "d " .. h .. "h" elseif h > 0 then h .. "h " .. m .. "m" else m .. "m") .. " left"
		end,
		auraBonus = function(entry) return Auras.ById[entry.item.auraId].bonus or entry.item.text end,
		skinPerk = function(entry) return skinPerk(entry.item.variant) end,
		coinsOf = function(item) return Monetization.PackCoins(item, ClientData.Get().growthSpurts or 0, player:GetAttribute("CoinRate")) end,
		packCoins = function(key)
			local rate = player:GetAttribute("CoinRate")
			return if key == "PremiumPack" then Monetization.PremiumCoins(rate) else Monetization.StarterCoins(ClientData.Get().growthSpurts, rate)
		end,
		bestCoins = function()
			local best, most = nil, -1
			for _, entry in ipairs(items) do
				local price = if entry.item.coins and not soldOut(entry) then priceOf(entry) else nil
				if price and price > 0 then
					local rate = Monetization.PackCoins(entry.item, ClientData.Get().growthSpurts or 0, player:GetAttribute("CoinRate")) / price
					if rate > most then best, most = entry, rate end
				end
			end
			return best
		end,
		serverBoost = function() return Monetization.Effects.ServerBoostGains .. "x gains for the server, " .. Monetization.Effects.ServerBoostMinutes .. " min" end,
		full = endlessFull,
		passesKnown = function() return player:GetAttribute("PassesChecked") == true end,
		coins = function() return Kit.Format(ClientData.Get().coins or 0) end,
		coinPrice = function(entry)
			return if entry.item.key == "DnaToken" then require(Shared.Config.PumpShop).DnaPriceFor(ClientData.Get(), DNA.CoinPrice) else nil
		end,
		coinBuy = function() STORE_ACT.coinBuy() end,
		tryOn = function() STORE_ACT.tryOn() end,
		owners = function(entry)
			local n = entry.isPass and Monetization.Owners(entry.item.key)
			return if n then Kit.Format(n) .. " lifters own this" else nil
		end,
		gift = function(entry): string?
			local lim = limitedOf(entry)
			if (lim and limitedNow(lim) ~= "on") or not GiftPicker.CanItem(entry.item.key) then return nil end
			local kind, key = GiftPicker.Resolve(entry.item.key)
			if not kind or (kind == "pass" and not player:GetAttribute("PassesChecked")) then return nil end
			local credit = if kind == "pass" then (tonumber(player:GetAttribute("GiftCredit_" .. key)) or 0) else 0
			return if credit > 0 and owned(entry) then "Send gift (" .. credit .. ")" else "Gift"
		end,
		giftOpen = function(entry) GiftPicker.OpenItem(entry.item.key, { back = function() modal.open() end }) end,
		firstBuy = function(entry): string?
			if not entry or not FB or owned(entry) or Monetization.HasPaid(ClientData.Get()) then return nil end
			return "First buy bonus: " .. (if Monetization.Restricted() then "+" .. FB.RestrictedCount .. " Gains" else "+" .. FB.TrainerRolls .. " trainer rolls")
		end,
		firstBuyTap = function()
			Audio.PlayUI("Click")
			STORE_ACT.firstBuy()
		end,
		firstBuyShown = function()
			if sealLogged then return end
			sealLogged = true
			task.delay(1.5, function() if modal.isOpen() then sealLog("OfferShown") else sealLogged = false end end)
		end,
	})
	refresh = function() store.refresh() end
end
