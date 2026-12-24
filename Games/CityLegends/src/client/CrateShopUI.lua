--[[
	CrateShopUI (client, 24 Dec 2026): the IMPORT CRATES screen (server: Crates, numbers: shared/CrateRules). Opened by the
	"Import Crates" tile in the STORE (the HUD's SHOP button opens the STORE).
	  * a card per crate: its chances with "?" cars, the pity line, OPEN 1, OPEN 5, ODDS (OddsPage)
	  * the server rolls and saves first; CrateOpening only shows it. What was opened but never seen (a lost connection)
	    is shown first the next time this opens
	  * the Skyfreight card is made only when the server says so (state.sky). It is switched off: SkyfreightRules
	Also here, from the start of the game: the word when a car is picked up, and when cars wait at the airport.
]]

local MarketplaceService = game:GetService("MarketplaceService")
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
local OddsPage = require(script.Parent:WaitForChild("OddsPage"))
local UI = require(script.Parent:WaitForChild("UI"))

local new = UI.kit.new
local CrateShopUI = {}

local SKY = "Skyfreight"
local player = Players.LocalPlayer
local win = nil
local state = nil
local busy = false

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
	if state.sky then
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
local function showUnseen()
	local u = state.unseen
	if not u then
		return
	end
	-- (results kept from before may have been picked up since)
	for _, r in ipairs(u.list) do
		r.waits = r.new and table.find(state.waiting, r.id) ~= nil
	end
	CrateOpening.play(win, u.crate, u.list, function()
		task.spawn(function()
			local r = ask("seen")
			if r and r.ok then
				state = r
			else
				state.unseen = nil
			end
		end)
	end, function(showMap)
		if not win.alive then
			return
		end
		win.cash(UI.getCash())
		build()
		if showMap then
			showSpot()
			win.say(S.get("crate.onMap"), K.GREEN)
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
		return
	end
	busy = true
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
local function askSky()
	local v, W, H = win.v, win.W, win.H
	local layer = new("Frame", { BackgroundColor3 = K.INK, BackgroundTransparency = 0.25, BorderSizePixel = 0, Active = true, Position = UDim2.fromOffset(-W, -H), Size = UDim2.fromOffset(W * 3, H * 3), ZIndex = 15, Parent = win.root })
	local cw, ch = v.bw * 5.4, v.bh * 3.6
	local f = K.card(layer, W + (W - cw) / 2, H + (H - ch) / 2, cw, ch, v, true)
	local center = Enum.TextXAlignment.Center
	K.text(f, S.get("crate.skyAsk", state.sky.robux), v.fn, v.p, v.p, cw - 2 * v.p, v.fn * 1.5, { FontFace = K.HEAVY, TextXAlignment = center })
	K.text(f, S.get("crate.skyAsk2"), v.fs, v.p, v.p + v.fn * 1.6, cw - 2 * v.p, v.fs * 2.8, { FontFace = K.MEDIUM, TextColor3 = K.GREY, TextXAlignment = center })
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
	K.button(f, v.p + bw + v.g, ch - v.p - v.bh, bw, v.bh, v, "gold", S.get("common.buy"), "R$ " .. state.sky.robux, function()
		away()
		MarketplaceService:PromptProductPurchase(player, state.sky.product)
	end)
end

MarketplaceService.PromptProductPurchaseFinished:Connect(function(_, product, bought)
	if not (bought and win and win.alive and state.sky and state.sky.product == product) then
		return
	end
	-- (the receipt gives the crate a moment later)
	for _ = 1, 10 do
		task.wait(1)
		local r = ask("state")
		if r and r.ok and r.unseen and win.alive then
			state = r
			showUnseen()
			return
		end
	end
end)

---------------------------------------------------------------------
-- The cards
---------------------------------------------------------------------
local function pityLine(f, crate, y, w)
	local v = win.v
	local rule = ruleOf(crate)
	local h = v.fs * 1.4
	local limit = rule.pity and rule.pity.Legendary
	if not limit then
		K.text(f, S.get("crate.dupLine", string.format('<font color="#ffd078">%d%%</font>', math.floor(CrateRules.DupRefund * 100 + 0.5))), v.fs, v.p, y, w - 2 * v.p, h, { RichText = true, TextColor3 = K.hex("#d5d9e4") })
		return
	end
	local left = CrateLogic.left(rule, state.pity[crate] or {}, "Legendary")
	local str = S.get("crate.pity", '<font color="#ffd078">' .. left .. "</font>")
	if left == 1 then
		str = '<font color="#ffd078">' .. S.get("crate.pityNow") .. "</font>"
	end
	local textW = (w - 2 * v.p) * 0.68
	K.text(f, str, v.fs, v.p, y, textW, h, { RichText = true, TextColor3 = K.hex("#d5d9e4") })
	local barH = math.max(5, v.fs * 0.5)
	local bar = new("Frame", { BackgroundColor3 = K.hex("#2a3042"), BorderSizePixel = 0, Position = UDim2.fromOffset(v.p + textW + v.g * 0.5, y + (h - barH) / 2), Size = UDim2.fromOffset((w - 2 * v.p) * 0.32 - v.g * 0.5, barH), Parent = f }, { K.corner(barH / 2) })
	local share = math.max(0.03, (limit - left) / (limit - 1))
	new("Frame", { BackgroundColor3 = K.GOLD, BorderSizePixel = 0, Size = UDim2.fromScale(share, 1), Parent = bar }, { K.corner(barH / 2) })
end

local function crateCard(body, crate, x, w, h)
	local v = win.v
	local rule = ruleOf(crate)
	local f = K.card(body, x, 0, w, h, v, crate == SKY)
	K.glow(f, K.CRATE[crate][6], 3, v.fn, w - 6, h * 0.55)
	K.text(f, S.get("crate.name." .. crate), v.fn, v.p, v.p * 0.7, w - 2 * v.p, v.fn * 1.25, { FontFace = K.HEAVY })
	K.text(f, S.get("crate.sub." .. crate), v.fs, v.p, v.p * 0.7 + v.fn * 1.25, w - 2 * v.p, v.fs * 1.4, { FontFace = K.MEDIUM, TextColor3 = K.GREY })
	-- from the bottom up: buttons, the pity line, the chances; the picture gets the rest
	local by = h - v.p - v.bh
	local py = by - v.g * 0.55 - v.fs * 1.4
	local names = {}
	for _, name in ipairs(CrateLogic.ORDER) do
		if (rule.odds[name] or 0) > 0 then
			table.insert(names, name)
		end
	end
	local th = math.floor(v.sh * 1.3 + v.fo * 1.25 + v.ft * 1.45)
	local ty = py - v.g * 0.5 - th
	local gap = v.g * 0.45
	local tw = (w - 2 * v.p - gap * (#names - 1)) / #names
	for i, name in ipairs(names) do
		K.oddsTile(f, v.p + (i - 1) * (tw + gap), ty, tw, th, v, name, rule.odds[name], #names > 4)
	end
	pityLine(f, crate, py, w)
	local picY = v.p * 0.7 + v.fn * 1.25 + v.fs * 1.2
	K.crate(f, crate, v.p, picY, w - 2 * v.p, ty - picY - 2)

	local bg = v.g * 0.55
	local oddsW = math.max(v.bh, 44)
	local rest = w - 2 * v.p - oddsW - 2 * bg
	local w1 = rest * 1.35 / 2.45
	if crate == SKY then
		K.button(f, v.p, by, rest + bg, v.bh, v, "gold", S.get("crate.open1"), "R$ " .. state.sky.robux, askSky)
	else
		local cash = UI.getCash()
		local kind1, kind5 = "gold", "dark"
		if cash < rule.price then
			kind1 = "off"
		end
		if cash < rule.price * 5 then
			kind5 = "off"
		end
		K.button(f, v.p, by, w1, v.bh, v, kind1, S.get("crate.open1"), K.short(rule.price), function()
			open(crate, 1)
		end)
		K.button(f, v.p + w1 + bg, by, rest - w1, v.bh, v, kind5, S.get("crate.open5"), K.short(rule.price * 5), function()
			open(crate, 5)
		end)
	end
	K.button(f, w - v.p - oddsW, by, oddsW, v.bh, v, "plain", "%", S.get("odds.title"), function()
		win.back = function()
			build()
			return true
		end
		OddsPage.show(win, crate, crates(), state.pity, build)
	end)
end

build = function()
	win.back = nil
	win.setTitle(S.get("crate.title"))
	local v = win.v
	local body = win.newBody()
	local list = crates()
	local w = (win.W - v.g * (#list - 1)) / #list
	for i, crate in ipairs(list) do
		crateCard(body, crate, (i - 1) * (w + v.g), w, win.bodyH)
	end
	-- cars waiting: a button in the title row shows the place on the map
	if win.waiting then
		win.waiting.b:Destroy()
		win.waiting = nil
	end
	local n = #state.waiting
	if n > 0 and win.side.w > v.th then
		win.waiting = K.button(win.root, win.side.x, 0, win.side.w, v.th, v, "dark", S.get("crate.atAirport", n), "", function()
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
	local r = ask("state")
	busy = false
	if not (r and r.ok) then
		UI.toast(S.get("common.noServerShort"), K.RED)
		return
	end
	if still and not still() then
		return -- (closed while the server answered)
	end
	state = r
	win = K.window({
		name = "ImportCrates",
		title = S.get("crate.title"),
		words = 4.4,
		side = true,
		under = under,
		still = still,
		foot = { S.get("crate.foot1"), S.get("crate.foot2") },
	})
	win.cash(state.cash)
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
