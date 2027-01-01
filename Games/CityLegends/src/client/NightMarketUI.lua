--[[
	NightMarketUI (client, 24 Dec 2026): the dealer's NIGHT MARKET (server: NightMarket, numbers: shared/NightRules).
	Opened by the button over the car list in the dealer menu. Four upright cards (the MERCHANT pack's layout): the car of
	the night, a plate, wheels and a part; the time to the next stock; "n left" is the server's count and changes the moment anybody buys.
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
local Pack = require(script.Parent:WaitForChild("PackKit"))
local ShortCash = require(script.Parent:WaitForChild("ShortCash"))
local UI = require(script.Parent:WaitForChild("UI"))

local NightMarketUI = {}

local ONE_GREEN = true -- (26 Dec, vault "Colour that guides the eye") one green button on the screen; false = every BUY is green

local win = nil
local state = nil
local picked = nil -- the slot whose BUY was pressed last
local onBought = nil
local leave = nil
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

-- the slot with the green button: the one pressed last, before that the first one he can pay
local function greenSlot()
	local function can(slot)
		local offer = state.offers[slot]
		return offer ~= nil and not offer.why and offer.left > 0 and UI.getCash() >= offer.price
	end
	if picked and can(picked) then
		return picked
	end
	for _, slot in ipairs({ "car", "plate", "wheels", "part" }) do -- (as they stand on the screen)
		if can(slot) then
			return slot
		end
	end
	return nil
end

-- what the button says now
local function paint(slot)
	local btn, offer = buttons[slot], state.offers[slot]
	if not btn or not offer then
		return
	end
	btn.sure = nil
	if btn.sale then
		btn.sale.Visible = offer.why == nil and offer.left > 0 -- (what is his or gone carries no sale tag)
	end
	if offer.why then
		btn.set("off", S.get("nm.why." .. offer.why .. ".short"), "")
	elseif offer.left <= 0 then
		btn.set("off", S.get("nm.soldOutCaps"), "")
	else
		local kind = "gold"
		if UI.getCash() < offer.price then
			kind = "off"
		elseif ONE_GREEN and slot ~= greenSlot() then
			kind = "dark"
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
		local car = slot == "car" and Cars.get(offer.id)
		local part = PartData.Parts[offer.id]
		local wish = { kind = "NightMarket", item = slot, name = car and car.Name or part and part.name or offer.id, price = offer.price, car = car and offer.id or nil, icon = part and part.icon, sign = "plate" }
		wish.leave = function()
			win.close()
			if leave then
				leave()
			end
		end
		if not ShortCash.ask(wish) then
			win.say(S.get("nm.noCashMore", K.money(short)), K.RED)
		end
		return
	end
	if picked ~= slot then
		picked = slot
		for other in pairs(buttons) do
			if other ~= slot then
				paint(other)
			end
		end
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
-- The cards (the MERCHANT pack's layout: upright cards side by side, each one name, tier, picture, price, button)
---------------------------------------------------------------------
local MIDDLE = Enum.TextXAlignment.Center

-- the old price struck through, the new one green beside it (numbers only: the same in every language)
local function prices(parent, offer, y, w, v)
	local new = UI.kit.new
	local row = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(v.p, y), Size = UDim2.fromOffset(w - 2 * v.p, v.fp * 1.1), ZIndex = 3, Parent = parent }, {
		new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, v.fs * 0.5), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local function label(str, font, size, color, order)
		new("TextLabel", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), RichText = true, Text = str, FontFace = font, TextSize = math.floor(size + 0.5), TextColor3 = color, LayoutOrder = order, ZIndex = 4, Parent = row }, {
			new("UIStroke", { Color = K.INK, Thickness = math.max(1, size * 0.08) }),
		})
	end
	label("<s>" .. K.money(offer.old) .. "</s>", K.MEDIUM, v.fs * 1.05, K.hex("#a2a9ba"), 1)
	label(K.money(offer.price), K.HEAVY, v.fp * 0.86, K.GREEN, 2)
end

-- one card. o = { name, tier, tierColor, why, warn, color, best, picture = function(f, x, y, w, h) }
local function card(body, slot, x, w, h, o)
	local v = win.v
	local offer = state.offers[slot]
	local f = K.card(body, x, 0, w, h, v, o.best, K.look(o.color))
	local iw = w - 2 * v.p
	local y = v.p * 0.8
	K.text(f, o.name, v.fn * 0.86, v.p, y, iw, v.fn * 1.1, { FontFace = K.HEAVY, TextXAlignment = MIDDLE })
	y = y + v.fn * 1.1
	K.text(f, o.tier, v.fs, v.p, y, iw, v.fs * 1.4, { TextColor3 = o.tierColor, FontFace = K.HEAVY, TextXAlignment = MIDDLE })
	y = y + v.fs * 1.5
	if not offer then
		return f
	end
	-- from the foot up: the button, the prices, what it does
	local by = h - v.p - v.bh
	local py = by - v.g * 0.6 - v.fp * 1.1
	local lines = if (utf8.len(o.why) or 0) * v.fs * 0.52 > iw then 2 else 1 -- (a long one gets a second line, never smaller letters)
	local wy = py - v.fs * (0.05 + 1.35 * lines)
	K.text(f, o.why, v.fs, v.p, wy, iw, v.fs * 1.35 * lines, { FontFace = K.MEDIUM, TextColor3 = if o.warn then K.hex("#ffb36b") else K.GREY, TextXAlignment = MIDDLE })
	prices(f, offer, py, w, v)
	-- a soft light in the item's colour behind its picture
	local room = wy - y
	local glow = math.min(iw * 1.2, room * 1.9)
	UI.kit.new("ImageLabel", { Name = "Halo", BackgroundTransparency = 1, Image = K.HALO, ImageColor3 = o.color, ImageTransparency = 0.45, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(w / 2, y + room / 2), Size = UDim2.fromOffset(glow, glow), ZIndex = 2, Parent = f })
	o.picture(f, v.p, y, iw, room)
	buttons[slot] = K.button(f, v.p, by, iw, v.bh, v, "off", "", "", function()
		press(slot)
	end)
	return f
end

local function carCard(body, w, h)
	local v = win.v
	local offer = state.offers.car
	if not offer then
		return
	end
	local spec = Cars.get(offer.id)
	local rarity = K.RARITY[spec.Rarity] or K.RARITY.Common
	local badgeH = math.floor(v.fs * 1.55)
	local f = card(body, "car", 0, w, h, {
		name = spec.Name,
		tier = string.upper(K.rarityName(spec.Rarity)),
		tierColor = rarity[2],
		why = S.get("nm.carOfNight"),
		color = rarity[1],
		best = true,
		picture = function(f, x, y, pw, ph)
			K.carPicture(f, offer.id, x - v.p * 0.4, y, pw + v.p * 0.8, ph)
		end,
	})
	UI.classBadgeFor(offer.id, nil, { Height = badgeH, Position = UDim2.fromOffset(v.p, v.p * 0.8 + v.fn * 1.1), ZIndex = 4, Parent = f })
	buttons.car.sale = K.sale(f, string.format("-%d%%", NightRules.OffPercent), v)
end

local function itemCard(body, slot, x, w, h)
	local v = win.v
	local offer = state.offers[slot]
	local o = { name = "", tier = "", tierColor = K.GOLD_TEXT, why = "", warn = false, color = K.hex("#d08a1c") }
	if slot == "plate" then
		o.tier = S.get("nm.plateCaps")
		if offer then
			local _, list = Plates.price(offer.id)
			o.name = S.get("nm.luckyPlate")
			o.why = list[1] or ""
			if S.lang() ~= "my" then
				o.why = string.upper(string.sub(o.why, 1, 1)) .. string.sub(o.why, 2)
			end
		elseif not state.plateReady then
			o.name = "..." -- (the plate is still being looked up)
		else
			o.name = S.get("nm.noPlate") -- (or the office doesn't answer)
		end
		o.picture = function(f, px, py, pw, ph)
			local tall = math.min(pw / 2.2, ph)
			local holder = UI.kit.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(px + (pw - tall * 2.2) / 2, py + (ph - tall) / 2), Size = UDim2.fromOffset(tall * 2.2, tall), ZIndex = 3, Parent = f })
			Plates.draw(holder, offer.id, "private")
		end
	elseif offer then
		local def = PartData.Parts[offer.id]
		local rarity = K.RARITY[def.rarity]
		o.color, o.tierColor = rarity[1], rarity[2]
		o.tier = string.upper(K.rarityName(def.rarity))
		o.name = def.name
		o.why, o.warn = partWhy(offer.id)
		o.picture = function(f, px, py, pw, ph)
			K.partPicture(f, if def.engine then def.id else def.icon, px, py, pw, ph, rarity[2])
		end
	end
	card(body, slot, x, w, h, o)
end

build = function()
	local v, W, H = win.v, win.W, win.bodyH
	local body = win.newBody()
	buttons = {}
	local one = (W - 3 * v.g) / 4.5
	carCard(body, one * 1.5, H)
	for i, slot in ipairs({ "plate", "wheels", "part" }) do
		itemCard(body, slot, one * 1.5 + v.g + (i - 1) * (one + v.g), one, H)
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
		for slot, btn in pairs(buttons) do -- (sold out under the green button: the next one gets it)
			if not busy and not btn.sure then
				paint(slot)
			end
		end
	end)
end

function NightMarketUI.isOpen()
	return win ~= nil and win.alive
end

-- how long to the next stock, "2h 14m" or "39 min" (the dealer menu's button; "0:39" read like 39 seconds)
function NightMarketUI.timeLeft()
	local now = math.floor(workspace:GetServerTimeNow())
	local minutes = math.max(0, math.floor((NightRules.endsAt(NightRules.block(now)) - now) / 60))
	return if minutes >= 60 then S.get("nm.inHours", minutes // 60, minutes % 60) else S.get("nm.inMinutes", minutes)
end

-- under: the ScreenGui it covers, still(): is that menu still open. bought(result): after each buy (result.data = the player's new data).
-- gone(): closes the menu under it too (START A JOB). -> false when the server didn't answer
function NightMarketUI.open(under, still, bought, gone)
	if NightMarketUI.isOpen() then
		return true
	end
	local mine = K.window({ -- (1 Jan 2027: the window in the press's own frame, the cards with the server's answer)
		name = "NightMarket",
		title = S.get("nm.title"),
		accent = "purple",
		icon = "bag",
		clock = true,
		under = under,
		still = still,
		foot = { S.get("nm.foot1", NightRules.Hours), S.get("nm.foot2") },
	})
	local r = ask("state")
	if mine.alive and still and not still() then
		mine.close()
	end
	if not mine.alive then
		return true -- (closed while the server answered)
	end
	if not (r and r.ok) then
		mine.close()
		return false
	end
	state, onBought, leave, busy, picked, win = r, bought, gone, false, nil, mine
	listen()
	win.cash(state.cash)
	Pack.fresh() -- (its cards come in one after the other)
	build()
	table.insert(mine.conns, UI.cashChanged.Event:Connect(function()
		mine.cash(UI.getCash())
		if not busy then
			paintAll()
		end
	end))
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
