--[[
	CrateShopUI (client, 24 Dec 2026): the IMPORT CRATES screen (server: Crates, numbers: shared/CrateRules). Opened by the
	"Import Crates" tile in the STORE (the HUD's SHOP button opens the STORE).
	  * a card per crate: its chances with "?" cars, the pity line, 1x / 3x / 10x with their prices, ODDS (OddsPage)
	  * the server rolls and saves first; CrateOpening only shows it. What was opened but never seen (a lost connection)
	    is shown first the next time this opens
	  * the Skyfreight card (Robux) is made only when the server says so (state.sky: also what can still come out for this
	    player). Its price is Roblox's own (ShopItems), and it asks once more before Roblox's buy window
	Also here, from the start of the game: the word when a car is picked up, and when cars wait at the airport.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local CrateLogic = require(Shared:WaitForChild("CrateLogic"))
local CrateRules = require(Shared:WaitForChild("CrateRules"))
local SkyfreightRules = require(Shared:WaitForChild("SkyfreightRules"))
local S = require(Shared:WaitForChild("Strings"))
local CrateOpening = require(script.Parent:WaitForChild("CrateOpening"))
local K = require(script.Parent:WaitForChild("MarketKit"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local OddsPage = require(script.Parent:WaitForChild("OddsPage"))
local ShopItems = require(script.Parent:WaitForChild("ShopItems"))
local UI = require(script.Parent:WaitForChild("UI"))

local new, tween = UI.kit.new, UI.kit.tween
local CrateShopUI = {}

local ONE_GREEN = true -- (26 Dec, vault "Colour that guides the eye") one green button on the screen; false = one on every card
local SKY = "Skyfreight"
local SKY_PACKS = {} -- { count, item }: the ones on sale
for _, p in ipairs(SkyfreightRules.Packs) do
	local item = ShopItems.of(p.key)
	if item then
		table.insert(SKY_PACKS, { count = p.count, item = item })
	end
end
local player = Players.LocalPlayer
local win = nil
local state = nil
local busy = false
local playing = nil -- the window an opening plays in
local pictures = {} -- crate -> its picture on the card
local picked = nil -- the crate whose button was pressed last
local firsts = {} -- crate -> paints its first button again

local function ask(what, a)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local call = remotes and remotes:FindFirstChild("CrateCall")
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

local function ruleOf(crate)
	return CrateRules.Cash[crate] or SkyfreightRules
end

local function crates()
	local list = { "Basic", "Premium" }
	if state.sky and #SKY_PACKS > 0 then
		table.insert(list, SKY)
	end
	return list
end

local function showSpot()
	local Minimap = require(script.Parent:WaitForChild("Minimap"))
	Minimap.setWaypoint(state.spot)
end

local build = nil

---------------------------------------------------------------------
-- Opening
---------------------------------------------------------------------
-- the results the player hasn't seen yet
local showUnseen, paid
function showUnseen()
	local u = state.unseen
	if not u or playing == win then
		return
	end
	playing = win
	local count = player:GetAttribute("PaidCrates")
	-- (as many as one screen can hold, the oldest first; the rest plays after it)
	local list = table.move(u.list, 1, math.min(#u.list, CrateOpening.MOST), 1, {})
	-- (results kept from before may have been picked up since)
	for _, r in ipairs(list) do
		r.waits = r.new and table.find(state.waiting, r.id) ~= nil
	end
	CrateOpening.play(win, u.crate, list, function()
		state.unseen = nil
		task.spawn(function()
			local r = ask("seen", { n = #list })
			if r and r.ok then
				state = r
				if win.alive then
					showUnseen() -- (the answer came after OK was pressed: the rest)
				end
			end
		end)
	end, function(showMap)
		playing = nil
		if not win.alive then
			return
		end
		win.cash(UI.getCash())
		build()
		if showMap then
			showSpot()
			win.say(S.get("crate.onMap"), K.GREEN)
		end
		showUnseen() -- (what is left, and a paid crate that came in meanwhile)
		if player:GetAttribute("PaidCrates") ~= count then
			paid()
		end
	end)
end

-- the crate on the card shakes harder and harder while the server answers
local function shake(crate)
	local pic = pictures[crate]
	if not pic or K.calm() then
		return
	end
	task.spawn(function()
		local i = 0
		while busy and pic.Parent do
			i = i + 1
			local side = 1
			if i % 2 == 0 then
				side = -1
			end
			tween(pic, 0.06, { Rotation = side * math.min(3, 0.8 + i * 0.25) }, Enum.EasingStyle.Sine)
			task.wait(0.07)
		end
		if pic.Parent then
			tween(pic, 0.08, { Rotation = 0 }, Enum.EasingStyle.Sine)
		end
	end)
end

local function open(crate, count)
	if busy then
		return
	end
	local cost = ruleOf(crate).price * count
	local short = cost - UI.getCash()
	if short > 0 then
		win.say(S.get("nm.noCashMore", K.money(short)), K.RED)
		ReplicatedStorage.Remotes.TrackPush:FireServer("short", "Crate", crate, cost)
		return
	end
	busy = true
	shake(crate)
	local r = ask("open", { crate = crate, count = count })
	busy = false
	if r and r.state then
		state = r.state
	end
	if not win.alive then
		return
	end
	if state.unseen then
		showUnseen()
	elseif r and r.key then
		win.say(S.get(r.key), K.RED)
	else
		win.say(S.get("nm.tryAgain"), K.RED)
	end
end

-- Skyfreight: the question before Robux is spent. Its chances are on the card behind it
local function askSky(pack)
	local price = ShopItems.known(pack.item)
	if not price then
		return
	end
	local words = "crate.skyAsk2"
	for name, full in pairs(state.sky.full) do
		if full or #state.sky.left[name] < pack.count then -- (this many crates can complete it on the way)
			words = "crate.skyAskFull"
		end
	end
	local v = win.v
	local layer = new("Frame", { BackgroundColor3 = K.INK, BackgroundTransparency = 0.3, BorderSizePixel = 0, Active = true, Size = UDim2.fromScale(1, 1), ZIndex = 15, Parent = win.frame })
	local cw, ch = v.bw * 5.4, v.bh * 3.6
	local f = K.card(layer, 0, 0, cw, ch, v, true)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	Pack.hop(f)
	local center = Enum.TextXAlignment.Center
	local title = S.get("crate.skyAsk", K.comma(price))
	if pack.count > 1 then
		title = S.get("crate.skyAskN", pack.count, K.comma(price))
	end
	K.text(f, title, v.fn, v.p, v.p, cw - 2 * v.p, v.fn * 1.5, { FontFace = K.HEAVY, TextXAlignment = center })
	K.text(f, S.get(words), v.fs, v.p, v.p + v.fn * 1.6, cw - 2 * v.p, v.fs * 2.8, { FontFace = K.MEDIUM, TextColor3 = K.GREY, TextXAlignment = center })
	local function away()
		win.back = nil
		layer:Destroy()
	end
	win.back = function()
		away()
		return true
	end
	local bw = (cw - 2 * v.p - v.g) / 2
	K.button(f, v.p, ch - v.p - v.bh, bw, v.bh, v, "plain", S.get("common.cancel"), "", away)
	K.button(f, v.p + bw + v.g, ch - v.p - v.bh, bw, v.bh, v, "gold", S.get("common.buy"), ShopItems.ROBUX .. " " .. K.comma(price), function()
		away()
		ShopItems.buy(pack.item, "crates")
	end)
end

-- a paid crate is saved: server/Crates counts "PaidCrates" up. (Its receipt can come long after the purchase, also while a
-- scene plays: then it is asked for when the scene closes)
function paid()
	if not (win and win.alive) or playing == win then
		return
	end
	local r = ask("state")
	if r and r.ok and r.unseen and win.alive and playing ~= win then
		state = r
		showUnseen()
	end
end
player:GetAttributeChangedSignal("PaidCrates"):Connect(paid)

---------------------------------------------------------------------
-- The cards (the CRATES GUI pack's layout: the name, the crate big in the middle, a strip across it with what can come
-- out, at the foot the buttons with their prices)
---------------------------------------------------------------------
-- what is sure about a crate, in one line (and how near it is, as a bar)
local function sureLine(f, crate, x, y, w)
	local v = win.v
	local rule = ruleOf(crate)
	local h = v.fs * 1.4
	local soft = { RichText = true, TextColor3 = K.hex("#e4e8f1"), ZIndex = 4 }
	local limit = rule.pity and rule.pity.Legendary
	if not limit then
		K.text(f, S.get("crate.dupLine", string.format('<font color="#86d688">%d%%</font>', math.floor(CrateRules.DupRefund * 100 + 0.5))), v.fs, x, y, w, h, soft)
		return
	end
	local left = CrateLogic.left(rule, state.pity[crate] or {}, "Legendary")
	local str = S.get("crate.pity", '<font color="#ffd078">' .. left .. "</font>")
	if left == 1 then
		str = '<font color="#ffd078">' .. S.get("crate.pityNow") .. "</font>"
	end
	local share = math.max(0.03, (limit - left) / (limit - 1))
	local barH = math.max(7, v.fs * 0.6)
	K.text(f, str, v.fs, x, y, w * 0.68, h, soft)
	K.bar(f, x + w * 0.68 + v.g * 0.5, y + (h - barH) / 2, w * 0.32 - v.g * 0.5, barH, v, share)
end

-- the container in its picture (CrateArt: 512 x 332): its middle, its top and its size; the rest is its soft shadow
local BOX = { midX = 256, top = 25, w = 362, h = 258 }
-- the container `tall` high with its top at y, in the middle of the card, a soft light behind it
local function hero(f, crate, w, y, tall)
	local k = tall / BOX.h
	local paint = K.CRATE[crate]
	local light = paint[2]:Lerp(K.WHITE, 0.25)
	new("ImageLabel", { Name = "Halo", BackgroundTransparency = 1, Image = K.HALO, ImageColor3 = light, ImageTransparency = 0.05, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(w / 2, y + tall * 0.48), Size = UDim2.fromOffset(tall * 3.2, tall * 2.4), ZIndex = 2, Parent = f })
	local pic = K.art(crate, { ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(w / 2 + (256 - BOX.midX) * k, y + (166 - BOX.top) * k), Size = UDim2.fromOffset(512 * k, 332 * k), ZIndex = 3, Parent = f })
	Pack.float(pic, if win.v.phone then 3 else 6)
	return pic
end

-- the crate with the green button: the one pressed last; before that the first one game cash can pay, never the Robux one
local function greenCrate()
	if picked == SKY or (picked and UI.getCash() >= ruleOf(picked).price) then
		return picked
	end
	for _, crate in ipairs(crates()) do
		if crate ~= SKY and UI.getCash() >= ruleOf(crate).price then
			return crate
		end
	end
	return nil
end

local function crateCard(body, crate, x, w, h, shine)
	local v = win.v
	local rule = ruleOf(crate)
	local odds = CrateLogic.now(rule, state.pity[crate] or {})
	local f = K.card(body, x, 0, w, h, v, false, if crate == "Basic" then "grey" else "gold")
	local iw = w - 2 * v.p
	local names = {}
	for _, name in ipairs(CrateLogic.ORDER) do
		if (rule.odds[name] or 0) > 0 then
			table.insert(names, name)
		end
	end
	-- from the foot up: the buttons, what is sure, the strip with the chances
	local by = h - v.p - v.bh
	local sy = by - v.g * 0.7 - v.fs * 1.4
	local th = math.floor(v.sh * 1.25 + v.fo * 1.25 + v.ft * 1.4)
	local ty = sy - v.g * 0.5 - th
	-- from the top down: the name, one line about it, and in the corner the way to every chance
	local y = v.p * 0.7
	local oddsW = math.max(v.bh * 1.15, 44)
	local tx = iw - oddsW - v.g
	K.text(f, S.get("crate.name." .. crate), v.fn, v.p, y, tx, v.fn * 1.25, { FontFace = K.HEAVY, ZIndex = 5 })
	K.button(f, w - v.p - oddsW, v.p, oddsW, v.bh, v, "plain", "%", S.get("odds.button"), function()
		win.back = function()
			build()
			return true
		end
		OddsPage.show(win, crate, crates(), state, build)
	end)
	-- the container: as big as the room allows, its foot behind the strip, clear of the button in the corner. A phone has the
	-- line about the crate at its left, in two lines when it must; a big screen and a narrow card have it over the container
	local most = math.min(iw * 0.95, w - 2 * (v.p + oddsW + v.g * 0.5))
	local top = y + v.fn * 1.1
	local tall = (ty - top) * 1.08
	local sw, sh = (w - tall * BOX.w / BOX.h) / 2 - v.p - v.g * 0.5, v.fs * 2.8
	if not v.phone or sw < v.fs * 6 then
		top = y + v.fn * 1.25 + v.fs * 1.1
		if #crates() > 2 then -- (three narrow cards: it stands under the button)
			top, most = math.max(top, v.p + v.bh), iw * 0.95
		end
		tall = (ty - top) * 1.08
		if tall * BOX.w / BOX.h > most then
			tall = most * BOX.h / BOX.w
			top = ty - tall / 1.08
		end
		sw, sh = tx, v.fs * 1.4
	end
	K.text(f, S.get("crate.sub." .. crate), v.fs, v.p, y + v.fn * 1.25, sw, sh, { TextColor3 = K.hex("#e4e8f1"), TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, ZIndex = 5 })
	pictures[crate] = hero(f, crate, w, top, tall)
	-- (five tiles: each as wide as its words need, "Legendary" more than "Epic")
	local gap, all, need = v.g * 0.6, 0, {}
	for _, name in ipairs(names) do
		need[name] = 1
		if #names > 4 then
			need[name] = math.max(#name * v.ft, #string.format("%g%%", odds[name] or 0) * v.fo * 0.9)
		end
		all = all + need[name]
	end
	local left = v.p
	for _, name in ipairs(names) do
		local tw = (iw - gap * (#names - 1)) * need[name] / all
		K.oddsTile(f, left, ty, tw, th, v, name, odds[name] or 0, #names > 4)
		left = left + tw + gap
	end
	sureLine(f, crate, v.p, sy, iw)

	-- 1x, 3x, 10x: on the picked crate the first is the green one, all the others are dark with a green price
	local function button(i, of, count, small, onPress)
		local bw = (iw - v.g * 0.6 * (of - 1)) / of
		return K.button(f, v.p + (i - 1) * (bw + v.g * 0.6), by, bw, v.bh, v, "off", count .. "x", small, function()
			picked = crate
			for _, paint in pairs(firsts) do
				paint()
			end
			onPress()
		end)
	end
	local function paint(buy, i, small)
		local green = i == 1 and (not ONE_GREEN or crate == greenCrate())
		buy.set(if green then "gold" else "dark", nil, small)
		buy.small.TextColor3 = if green or not ONE_GREEN then K.WHITE else K.GREEN
	end
	local function ready(buy, i, small)
		paint(buy, i, small)
		if i == 1 then
			firsts[crate] = function()
				if buy.b.Parent then
					paint(buy, i)
				end
			end
		end
	end
	if crate == SKY then
		for i, pack in ipairs(SKY_PACKS) do
			local buy = button(i, #SKY_PACKS, pack.count, "...", function()
				askSky(pack)
			end)
			ShopItems.price(pack.item, function(price)
				if price and buy.b.Parent then
					ready(buy, i, ShopItems.ROBUX .. " " .. K.comma(price))
				end
			end)
		end
		return
	end
	local cash = UI.getCash()
	for i, count in ipairs(CrateRules.Counts) do
		local buy = button(i, #CrateRules.Counts, count, K.short(rule.price * count), function()
			open(crate, count)
		end)
		if cash >= rule.price * count then
			ready(buy, i)
		end
		if shine and i == 1 then
			Pack.shine(buy.b)
		end
	end
end

build = function()
	win.back = nil
	win.setTitle(S.get("crate.title"))
	local v = win.v
	local body = win.newBody()
	win.foot(true)
	local list = crates()
	local w = (win.W - v.g * (#list - 1)) / #list
	pictures, firsts = {}, {}
	-- (the light runs over one button: the green one; with the switch off the best crate the player can pay)
	local best = greenCrate()
	for _, crate in ipairs(list) do
		if not ONE_GREEN and crate ~= SKY and UI.getCash() >= ruleOf(crate).price then
			best = crate
		end
	end
	local later = Pack.later(body)
	for i, crate in ipairs(list) do
		later(function()
			crateCard(body, crate, (i - 1) * (w + v.g), w, win.bodyH, crate == best)
		end)
	end
	-- cars waiting: a button in the title row shows the place on the map
	if win.waiting then
		win.waiting.b:Destroy()
		win.waiting = nil
	end
	local n = #state.waiting
	if n > 0 and win.side.w > v.bw then
		win.waiting = K.button(win.frame, win.side.x, win.side.y, win.side.w, win.side.h, v, "dark", S.get("crate.atAirport", n), "", function()
			showSpot()
			win.say(S.get("crate.onMap"), K.GREEN)
		end)
	end
end

---------------------------------------------------------------------
-- Open, and the words outside the screen
---------------------------------------------------------------------
function CrateShopUI.isOpen()
	return win ~= nil and win.alive
end

-- false: this player has no crates (paid random items are not allowed there)
function CrateShopUI.allowed()
	return player:GetAttribute("CratesOff") ~= true
end

-- under: the ScreenGui it covers, still(): is that menu still open
function CrateShopUI.open(under, still)
	if CrateShopUI.isOpen() or busy or not CrateShopUI.allowed() then
		return
	end
	busy = true
	task.delay(1, CrateOpening.preload) -- (the container of the opening loads while the player looks at the crates)
	picked = nil
	local mine = K.window({ -- (1 Jan 2027: the window in the press's own frame, the crates with the server's answer)
		name = "ImportCrates",
		title = S.get("crate.title"),
		accent = "orange",
		icon = "crate",
		side = true,
		under = under,
		still = still,
		foot = { S.get("crate.foot1"), S.get("crate.foot2") },
	})
	local r = ask("state")
	busy = false
	if mine.alive and still and not still() then
		mine.close()
	end
	if not mine.alive then
		return -- (closed while the server answered)
	end
	if not (r and r.ok) then
		mine.close()
		UI.toast(S.get("common.noServerShort"), K.RED)
		return
	end
	state, win = r, mine
	win.cash(state.cash)
	Pack.fresh() -- (its cards come in one after the other)
	build()
	showUnseen()
end

task.spawn(function()
	local remotes = ReplicatedStorage:WaitForChild("Remotes", 60)
	local push = remotes and remotes:WaitForChild("CratePush", 60)
	if not push then
		return
	end
	push.OnClientEvent:Connect(function(m)
		if m.kind == "waiting" then
			UI.toast(S.get("crate.waiting", m.n), K.GOLD)
			return
		end
		-- a pick-up
		local Minimap = require(script.Parent:WaitForChild("Minimap"))
		local mark = Minimap.getWaypoint()
		if mark and (mark - m.spot).Magnitude < 100 then
			Minimap.setWaypoint(nil)
		end
		if m.back > 0 then
			UI.popup(S.get("crate.hadIt"), m.back, K.GREEN)
		end
		if #m.cars == 1 then
			UI.toast(S.get("crate.picked", Cars.get(m.cars[1]).Name), K.GREEN)
		elseif #m.cars > 1 then
			UI.toast(S.get("crate.pickedN", #m.cars), K.GREEN)
		end
		if state then
			state.waiting = {}
		end
	end)
end)

return CrateShopUI
