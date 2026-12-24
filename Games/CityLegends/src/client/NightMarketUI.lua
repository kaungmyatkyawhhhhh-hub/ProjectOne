--[[
	NightMarketUI (client, 24 Dec 2026): the dealer's NIGHT MARKET (server: NightMarket, numbers: shared/NightRules).
	Opened by the button over the car list in the dealer menu. Left the car of the night, right a plate, wheels and a
	part; the time to the next stock; "n left" is the server's count and changes the moment anybody buys.
	BUY asks once ("SURE?"), the second tap buys. Every price here came from the server and goes back with the buy.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local CarStats = require(Shared:WaitForChild("CarStats"))
local NightRules = require(Shared:WaitForChild("NightRules"))
local PartData = require(Shared:WaitForChild("PartData"))
local Plates = require(Shared:WaitForChild("Plates"))
local S = require(Shared:WaitForChild("Strings"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local K = require(script.Parent:WaitForChild("MarketKit"))
local PartArt = require(script.Parent:WaitForChild("PartArt"))
local UI = require(script.Parent:WaitForChild("UI"))

local NightMarketUI = {}

local win = nil
local state = nil
local onBought = nil
local buttons = {} -- slot -> its button
local busy = false
local listening = false

local function ask(what, a)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local call = remotes and remotes:FindFirstChild("NightCall")
	if not call then
		return nil
	end
	local ok, r = pcall(function()
		return call:InvokeServer(what, a)
	end)
	if ok and type(r) == "table" then
		return r
	end
	return nil
end

local function clock(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds / 60) % 60, seconds % 60)
end

---------------------------------------------------------------------
-- The words on the cards
---------------------------------------------------------------------
local function partWhy(id)
	local def = PartData.Parts[id]
	local car = Driving.getModel()
	local carId = car and car:GetAttribute("CarId")
	if type(carId) == "string" and Cars.ById[carId] and not CarStats.fits(carId, id) then
		return S.get("nm.noFit"), true
	end
	if def.slot == "wheels" then
		return S.get("nm.does.wheels"), false
	end
	local words = def.perk or def.desc
	if words then
		return words, false
	end
	for _, cat in ipairs(PartData.Cats) do
		if table.find(cat.slots, def.slot) then
			return S.get("nm.does." .. cat.key), false
		end
	end
	return "", false
end

-- what the button says now
local function paint(slot)
	local btn, offer = buttons[slot], state.offers[slot]
	if not btn or not offer then
		return
	end
	btn.sure = nil
	if offer.why then
		btn.set("off", S.get("nm.why." .. offer.why .. ".short"), "")
	elseif offer.left <= 0 then
		btn.set("off", S.get("nm.soldOutCaps"), "")
	else
		local kind = "gold"
		if UI.getCash() < offer.price then
			kind = "off"
		end
		btn.set(kind, S.get("common.buy"), S.get("nm.left", offer.left))
	end
end

local function paintAll()
	for slot in pairs(buttons) do
		paint(slot)
	end
end

---------------------------------------------------------------------
-- Buying
---------------------------------------------------------------------
local build = nil

local function take(new)
	local before = state
	state = new
	if not win or not win.alive then
		return
	end
	win.cash(state.cash)
	local same = before and before.block == new.block
	for _, slot in ipairs(NightRules.Slots) do
		local a, b = before and before.offers[slot], new.offers[slot]
		if (a and a.id) ~= (b and b.id) or (a and a.price) ~= (b and b.price) then
			same = false
		end
	end
	if same then
		paintAll()
	else
		build()
	end
end

local function reload()
	local r = ask("state")
	if r and r.ok and win and win.alive then
		take(r)
	end
end

local function press(slot)
	local btn, offer = buttons[slot], state.offers[slot]
	if busy or not offer then
		return
	end
	if offer.why then
		win.say(S.get("nm.why." .. offer.why), K.GOLD_TEXT)
		return
	elseif offer.left <= 0 then
		win.say(S.get("nm.soldOut"), K.RED)
		return
	end
	local short = offer.price - UI.getCash()
	if short > 0 then
		win.say(S.get("nm.noCashMore", K.money(short)), K.RED)
		return
	end
	local now = os.clock()
	if not btn.sure or now - btn.sure > 4 then
		btn.sure = now
		btn.set("gold", S.get("nm.sure"), K.money(offer.price))
		local mine = now
		task.delay(4, function()
			if win and win.alive and btn.sure == mine and not busy then
				paint(slot)
			end
		end)
		return
	elseif now - btn.sure < 0.3 then
		return -- (a double tap is not a yes)
	end
	busy = true
	btn.set("off", "...", "")
	local r = ask("buy", { slot = slot, block = state.block, price = offer.price, n = state.n })
	busy = false
	if not win or not win.alive then
		if r and r.ok and onBought then
			onBought(r)
		end
		return
	end
	if not r then
		paint(slot)
		win.say(S.get("nm.tryAgain"), K.RED)
		return
	end
	if r.state then
		take(r.state)
	else
		paint(slot)
	end
	if r.ok then
		Audio.ui("Cash")
		win.say(S.get("nm.bought." .. r.slot), K.GREEN)
		if onBought then
			onBought(r)
		end
	elseif r.key and r.key ~= "nm.moment" then
		win.say(S.get(r.key), K.RED)
	end
end

---------------------------------------------------------------------
-- The cards
---------------------------------------------------------------------
local function prices(parent, offer, x, y, w, size, v)
	-- the old price struck through, the new one green beside it (numbers only: the same in every language)
	local row = UI.kit.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, size * 1.15), Parent = parent }, {
		UI.kit.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, v.fs * 0.5), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	UI.kit.new("TextLabel", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), RichText = true, Text = "<s>" .. K.money(offer.old) .. "</s>", FontFace = K.MEDIUM, TextSize = math.floor(size * 0.94 + 0.5), TextColor3 = K.hex("#a2a9ba"), LayoutOrder = 1, Parent = row })
	UI.kit.new("TextLabel", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), Text = K.money(offer.price), FontFace = K.HEAVY, TextSize = math.floor(size * 1.2 + 0.5), TextColor3 = K.GREEN, LayoutOrder = 2, Parent = row }, {
		UI.kit.new("UIStroke", { Color = K.INK, Thickness = math.max(1, size * 0.1) }),
	})
end

local function carCard(body, w, h)
	local v = win.v
	local offer = state.offers.car
	if not offer then
		return
	end
	local spec = Cars.get(offer.id)
	local rarity = K.RARITY[spec.Rarity] or K.RARITY.Common
	local f = K.card(body, 0, 0, w, h, v, true, K.look(rarity[1]))
	K.text(f, S.get("nm.carOfNight"), v.fs, v.p, v.p * 0.8, w * 0.7, v.fs * 1.5, { TextColor3 = K.GOLD, FontFace = K.HEAVY })
	K.text(f, string.format("-%d%%", NightRules.OffPercent), v.fs * 1.25, w - v.p - v.fs * 5, v.p * 0.8, v.fs * 5, v.fs * 1.5, { TextColor3 = K.RED, FontFace = K.HEAVY, TextXAlignment = Enum.TextXAlignment.Right })
	local y = v.p * 0.8 + v.fs * 1.45
	K.text(f, spec.Name, v.fn, v.p, y, w - 2 * v.p, v.fn * 1.25, { FontFace = K.HEAVY })
	y = y + v.fn * 1.35
	local badgeH = math.floor(v.fs * 1.55)
	UI.classBadgeFor(offer.id, nil, { Height = badgeH, Position = UDim2.fromOffset(v.p, y), Parent = f })
	K.text(f, string.upper(K.rarityName(spec.Rarity)), v.fs, v.p + badgeH * 3.1, y, w * 0.4, badgeH, { TextColor3 = rarity[2], FontFace = K.HEAVY })
	y = y + badgeH + 2
	local bottom = h - v.p - v.bh
	K.car(f, offer.id, 4, y, w - 8, bottom - y - 2)
	K.text(f, "<s>" .. K.money(offer.old) .. "</s>", v.fs, v.p, bottom - v.fs * 0.1, w * 0.4, v.fs * 1.4, { RichText = true, FontFace = K.MEDIUM, TextColor3 = K.hex("#a2a9ba") })
	K.text(f, K.money(offer.price), v.fp, v.p, bottom + v.fs * 1.2, w - 3 * v.p - v.bw * 1.45, v.fp * 1.25, { FontFace = K.HEAVY, TextColor3 = K.GREEN })
	buttons.car = K.button(f, w - v.p - v.bw * 1.45, bottom, v.bw * 1.45, v.bh, v, "off", "", "", function()
		press("car")
	end)
end

local function itemCard(body, slot, x, y, w, h)
	local v = win.v
	local offer = state.offers[slot]
	local color, textColor = K.hex("#d08a1c"), K.GOLD_TEXT
	local kicker, name, why, warn = "", "", "", false
	if slot == "plate" then
		kicker = S.get("nm.plateCaps")
		if offer then
			local _, list = Plates.price(offer.id)
			name = S.get("nm.luckyPlate")
			why = list[1] or ""
			if S.lang() ~= "my" then
				why = string.upper(string.sub(why, 1, 1)) .. string.sub(why, 2)
			end
		end
	elseif offer then
		local def = PartData.Parts[offer.id]
		local rarity = K.RARITY[def.rarity]
		color, textColor = rarity[1], rarity[2]
		kicker = string.upper(K.rarityName(def.rarity))
		name = def.name
		why, warn = partWhy(offer.id)
	end
	local f = K.card(body, x, y, w, h, v, false, K.look(color))
	local tx = v.p + v.iw + v.p * 1.1
	local tw = w - tx - v.p * 2 - v.bw
	local top = (h - (v.fs * 2.55 + v.fn * 0.95 + v.fp * 0.85)) / 2
	K.text(f, kicker, v.fs, tx, top, tw, v.fs * 1.3, { TextColor3 = textColor, FontFace = K.HEAVY })
	if not offer then
		-- (the plate is still being looked up, or the office doesn't answer)
		if not state.plateReady then
			name = "..."
		else
			name = S.get("nm.noPlate")
		end
		K.text(f, name, v.fn * 0.76, tx, top + v.fs * 1.3, tw + v.bw, v.fn * 0.95, { TextColor3 = K.GREY })
		return
	end
	if slot == "plate" then
		local ph = v.iw / 2.2
		local holder = UI.kit.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(v.p, (h - ph) / 2), Size = UDim2.fromOffset(v.iw, ph), Parent = f })
		Plates.draw(holder, offer.id, "private")
	else
		local def = PartData.Parts[offer.id]
		local size = math.min(v.iw * 0.8, h - v.p * 1.6)
		K.picture(f, PartArt[def.icon] or "", v.p + (v.iw - size) / 2, (h - size) / 2, size, size, textColor)
	end
	K.text(f, name, v.fn * 0.76, tx, top + v.fs * 1.3, tw, v.fn * 0.95, { FontFace = K.HEAVY })
	local whyColor = K.GREY
	if warn then
		whyColor = K.hex("#ffb36b")
	end
	K.text(f, why, v.fs, tx, top + v.fs * 1.3 + v.fn * 0.95, tw, v.fs * 1.3, { FontFace = K.MEDIUM, TextColor3 = whyColor })
	prices(f, offer, tx, top + v.fs * 2.6 + v.fn * 0.95, tw, v.fp * 0.74, v)
	buttons[slot] = K.button(f, w - v.p - v.bw, (h - v.bh) / 2, v.bw, v.bh, v, "off", "", "", function()
		press(slot)
	end)
end

build = function()
	local v, W, H = win.v, win.W, win.bodyH
	local body = win.newBody()
	buttons = {}
	local leftW = math.floor((W - v.g) / 2.25)
	carCard(body, leftW, H)
	local x, w = leftW + v.g, W - leftW - v.g
	local h = (H - 2 * v.g) / 3
	for i, slot in ipairs({ "plate", "wheels", "part" }) do
		itemCard(body, slot, x, (i - 1) * (h + v.g), w, h)
	end
	paintAll()
end

---------------------------------------------------------------------
-- Open / close
---------------------------------------------------------------------
local function listen()
	if listening then
		return
	end
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local push = remotes and remotes:FindFirstChild("NightPush")
	if not push then
		return
	end
	listening = true
	push.OnClientEvent:Connect(function(m)
		if not (win and win.alive and state) or type(m) ~= "table" then
			return
		end
		if m.block ~= state.block or (m.left.plate > 0 and not state.offers.plate) then
			-- (a new stock: not every player asks in the same moment)
			task.wait(math.random() * 1.5)
			reload()
			return
		end
		for slot, n in pairs(m.left) do
			local offer = state.offers[slot]
			if offer and offer.left ~= n then
				offer.left = n
				if not busy then
					paint(slot)
				end
			end
		end
	end)
end

function NightMarketUI.isOpen()
	return win ~= nil and win.alive
end

-- how long to the next stock, "2:14" (the dealer menu's button)
function NightMarketUI.timeLeft()
	local now = math.floor(workspace:GetServerTimeNow())
	return string.sub(clock(NightRules.endsAt(NightRules.block(now)) - now), 1, -4)
end

-- under: the ScreenGui it covers, still(): is that menu still open. bought(result): after each buy (result.data = the player's new data).
-- -> false when the server didn't answer
function NightMarketUI.open(under, still, bought)
	if NightMarketUI.isOpen() then
		return true
	end
	local r = ask("state")
	if not (r and r.ok) then
		return false
	end
	if still and not still() then
		return true -- (closed while the server answered)
	end
	state, onBought, busy = r, bought, false
	listen()
	win = K.window({
		name = "NightMarket",
		title = S.get("nm.title"),
		accent = "purple",
		icon = "bag",
		clock = true,
		under = under,
		still = still,
		foot = { S.get("nm.foot1", NightRules.Hours), S.get("nm.foot2") },
	})
	win.cash(state.cash)
	build()
	local mine = win
	task.spawn(function()
		while mine.alive do
			local left = state.ends - workspace:GetServerTimeNow()
			mine.clockText(clock(left))
			if left <= 0 then
				task.wait(0.5 + math.random())
				reload()
			end
			task.wait(1)
		end
	end)
	return true
end

return NightMarketUI
