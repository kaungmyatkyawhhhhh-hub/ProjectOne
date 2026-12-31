--[[
	ShortCash (client): BUY pressed without the cash for it (24 Dec 2026, vault "City Legends/2026-12-24 Money plan - passes,
	products, prices.md"). The dealer, the upgrades, the houses, the paint shop and the Night Market all ask here:

	    if ShortCash.ask({ kind = "Car", item = id, name = ..., price = ..., car = id, leave = close }) then return end
	    ... their own "Not enough cash" line

	  * The first time in a visit: how far the player is, and how long that takes at his own pace. Free, no Robux on it.
	  * From the third time: the same card, and beside the job the Robux way, as big as the free one: the Starter Pack while
	    he can still have it, else the smallest cash pack that covers it. At most 3 such cards a visit, 5 minutes apart, none
	    after he closed two. Every other time: false, and the caller says it in its own words.
	  * Never in the new-player guide, never on the import crates (cash bought for a chance: no).
	  * The card goes by itself when the cash is there.
	kind and item are those of the ShortCash funnel (server/Track); ask() reports the wish.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Shop = require(Shared:WaitForChild("Shop"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Items = require(script.Parent:WaitForChild("ShopItems"))
local MarketKit = require(script.Parent:WaitForChild("MarketKit"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local UI = require(script.Parent:WaitForChild("UI"))
local Windows = require(script.Parent:WaitForChild("Windows"))

local ShortCash = {}
local player = Players.LocalPlayer

export type Wish = {
	kind: string, item: string, name: string, price: number,
	car: string?, color: Color3?, -- the picture: a car's photo,
	icon: string?, -- or a part's (PartArt),
	sign: string?, -- or a white icon of the pack
	instead: string?, -- what Robux buy in its place ("garage": the space itself, not cash for it)
	leave: (() -> ())?, -- closes the caller's screen (START A JOB)
}

local FROM = 3 -- the Robux side from this try on
local MOST, GAP, NO = 3, 300, 2 -- cards with it a visit, seconds between two, closed this often = no more
local PACE = 23000 -- cash an hour of a new player (measured from the job tables), until he has played 10 minutes

local tries, offers, closes, lastOffer = 0, 0, 0, -math.huge
local shown: any = nil

local GREY = Color3.fromRGB(176, 184, 198)
local function q(pc: number, ph: number): number
	return if Pack.phone then ph else pc
end

---------------------------------------------------------------------
-- How long it takes: this player's own cash in this visit (what comes in one big piece is a sale or a gift, not his pace)
---------------------------------------------------------------------
local since, earned, last = os.clock(), 0, nil :: number?
task.spawn(function()
	local stats = player:WaitForChild("leaderstats", 120)
	local cash: any = stats and stats:WaitForChild("Cash", 30)
	if cash then
		since = os.clock()
		last = cash.Value
		cash.Changed:Connect(function(now: number)
			local more = now - (last or now)
			last = now
			if more > 0 and more <= 20000 then
				earned += more
			end
		end)
	end
end)

function ShortCash.minutes(missing: number): number
	local played = os.clock() - since
	local pace = if played >= 600 then math.clamp(earned / played * 3600, 15000, 200000) else PACE
	return math.max(1, math.ceil(missing / pace * 60))
end

-- "about 25 min", "about 1 h 30 min" (over an hour: by the half hour)
local function timeWords(min: number): string
	if min <= 60 then
		return "about " .. (if min > 10 then math.ceil(min / 5) * 5 else min) .. " min"
	end
	local halves = math.ceil(min / 30)
	local h = math.floor(halves / 2)
	return if halves % 2 == 1 and h < 10 then "about " .. h .. " h 30 min" else "about " .. math.ceil(halves / 2) .. " h"
end

---------------------------------------------------------------------
-- The card
---------------------------------------------------------------------
-- what covers it: the Starter Pack once, else a cash pack
local function cover(missing: number, instead: string?): any
	if instead then
		local item = Items.offered(instead)
		return if item and Items.state(item) == nil then item else nil
	end
	local starter = Items.offered("starter")
	if starter and Items.state(starter) == nil and Config.StarterPackCash >= missing then
		return starter, Config.StarterPackCash
	end
	local pack = Shop.packFor(missing)
	return pack and Items.of(pack.key), pack and pack.cash
end

local function line(parent: any, name: string, words: string, size: number, y: number, w: number, color: Color3, outline: number?): any
	local t = Pack.text(words, size, outline or 0, { Name = name, TextColor3 = color, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(q(14, 7), y), Size = UDim2.fromOffset(w - q(28, 14), math.floor(size * 1.35)), ZIndex = 5, Parent = parent })
	Pack.fitLine(t, function()
		return Pack.textSize(size)
	end, q(12, 8))
	return t
end

local function close()
	local s = shown
	shown = nil
	if s then
		for _, c in s.conns do
			c:Disconnect()
		end
		s.win.back:Destroy()
		s.gui:Destroy()
		Pack.ACCENT, Pack.last = s.accent, s.last -- (the window under it)
		-- (a moment later: the key that closed this must not close the screen under it too)
		s.uncover(0.15)
		task.delay(0.15, function()
			if not shown then
				MarketKit.covered = false
			end
		end)
	end
end
ShortCash.close = close

function ShortCash.isOpen(): boolean
	return shown ~= nil
end

local function show(o: Wish, offer: any, gives: number?)
	close()
	local missing = o.price - UI.getCash()
	local slot = o.kind .. ":" .. o.item
	local accent, lastWin = Pack.ACCENT, Pack.last
	local gui = Pack.new("ScreenGui", { Name = "ShortCash", ResetOnSpawn = false, DisplayOrder = 60, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, ClipToDeviceSafeArea = false, Parent = player:WaitForChild("PlayerGui") })
	local function no()
		if offer then
			closes += 1
		end
		close()
	end
	local win = Pack.open(gui, UI.formatCash(missing) .. " TO GO", function()
		Audio.click()
		no()
	end, { w = q(1178, 620), h = q(555, 292) }, { Accent = "orange", Icon = "coin" })
	local s = { win = win, gui = gui, conns = {} :: { RBXScriptConnection }, accent = accent, last = lastWin, uncover = Windows.cover("shortcash") }
	shown = s
	-- (the screen under it leaves the keys alone meanwhile)
	MarketKit.covered = true
	table.insert(s.conns, UserInputService.InputBegan:Connect(function(input)
		local key = input.KeyCode
		if key == Enum.KeyCode.Escape or key == Enum.KeyCode.Backspace or key == Enum.KeyCode.ButtonB then
			Audio.ui("Close")
			no()
		end
	end))
	Audio.ui("Open")

	local gap = q(16, 8)
	local H = win.h
	local w1 = math.floor((win.w - 2 * gap) * 0.392)
	local w2 = math.floor((win.w - 2 * gap - w1) / 2)
	-- what he wants
	local a = Pack.card(Pack.LOOK.grey, { Name = "Want", Size = UDim2.fromOffset(w1, H), ZIndex = 2, Parent = win.page })
	local ph = H * 0.5
	if o.car then
		MarketKit.carPicture(a, o.car, w1 * 0.06, q(10, 5), w1 * 0.88, ph, o.color)
	elseif o.icon then
		MarketKit.partPicture(a, o.icon, w1 * 0.1, q(12, 6), w1 * 0.8, ph, Pack.WHITE)
	else
		Pack.icon(o.sign or "bag", ph * 0.7, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(w1 / 2, ph * 0.55), ZIndex = 3, Parent = a })
	end
	line(a, "Title", o.name, q(30, 16), H * 0.585, w1, Pack.WHITE, q(7, 4))
	line(a, "Price", UI.formatCash(o.price), q(36, 19), H * 0.7, w1, Pack.MONEY, q(8, 4.4))
	local _, fill = Pack.bar({ Name = "Bar", Position = UDim2.fromOffset(q(24, 12), H * 0.79), Size = UDim2.fromOffset(w1 - q(48, 24), q(20, 10)), ZIndex = 4, Parent = a })
	local have = line(a, "Have", "", q(22, 12), H * 0.92, w1, Pack.WHITE)

	-- the two ways, the same size
	local bh = q(83, 47)
	local function way(x: number, w: number, look: any, title: string, big: string, small: string): any
		local c = Pack.card(look, { Name = title, Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(w, H), ZIndex = 2, Parent = win.page })
		line(c, "Title", title, q(28, 15), H * 0.1, w, Pack.WHITE, q(7, 4))
		line(c, "Big", big, q(36, 19), H * 0.56, w, Pack.WHITE, q(8, 4.4))
		line(c, "Small", small, q(21, 11.5), H * 0.68, w, GREY)
		return c
	end
	local wide = if offer then w2 else win.w - w1 - gap
	local job = way(w1 + gap, wide, Pack.LOOK.grey, "EARN IT", timeWords(ShortCash.minutes(missing)), "of jobs, at your pace")
	Pack.icon("jobs", H * 0.26, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(wide / 2, H * 0.33), ZIndex = 3, Parent = job })
	local go, goWord = Pack.button("go", "START A JOB", q(30, 16), { Name = "StartJob", Position = UDim2.fromOffset(q(14, 7), H - bh - q(14, 7)), Size = UDim2.fromOffset(wide - q(28, 14), bh), ZIndex = 4, Parent = job })
	Pack.fitLine(goWord, function()
		return Pack.textSize(q(30, 16))
	end, 9)
	go.Activated:Connect(function()
		Audio.click()
		close()
		if o.leave then
			o.leave()
		end
		if UI.onJobsButton then
			UI.onJobsButton()
		end
	end)
	if offer then
		local title, big, small
		if offer.key == "starter" then
			title, big, small = "STARTER PACK", UI.formatCash(gives :: number), "and 1 of 3 cars"
		elseif gives then
			title, big, small = "CASH PACK", UI.formatCash(gives), if gives > missing then UI.formatCash(gives - missing) .. " stays over" else ""
		else
			title, big, small = string.upper(offer.name), "+1 space", "One more car at your house"
		end
		local r = way(w1 + wide + 2 * gap, w2, Pack.LOOK.green, title, big, small)
		local MenuShop = require(script.Parent:WaitForChild("MenuShop")) :: any -- (its pictures; not at the top: the menu loads late)
		local art = MenuShop.ART[offer.key]
		if art and art ~= "" then
			Pack.new("ImageLabel", { Name = "Photo", BackgroundTransparency = 1, Image = art, ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(w2 * 0.06, H * 0.17), Size = UDim2.fromOffset(w2 * 0.88, H * 0.32), ZIndex = 3, Parent = r })
		end
		local buy = Pack.button("go", Items.ROBUX .. " " .. string.sub(UI.formatCash(Items.known(offer) :: number), 2), q(36, 19), { Name = "Robux", Position = UDim2.fromOffset(q(14, 7), H - bh - q(14, 7)), Size = UDim2.fromOffset(w2 - q(28, 14), bh), ZIndex = 4, Parent = r })
		buy.Activated:Connect(function()
			Audio.click()
			ShortCash.leave = if offer.key == "starter" then o.leave else nil -- (its car pick opens once the pack is paid: MainMenu)
			Items.buy(offer, "short", slot)
		end)
		Items.report("seen", offer.key, "short", slot)
	end

	-- the cash moves (a sale, a paycheck of a post): the bar follows; enough: the card goes, BUY is there again
	local function follow()
		local now = UI.getCash()
		have.Text = "You have " .. UI.formatCash(now)
		Pack.fill(fill, now / o.price, 0.6)
		if now >= o.price and shown == s then
			close()
			UI.toast("You have enough now", Pack.MONEY)
		end
	end
	follow()
	local stats = player:FindFirstChild("leaderstats")
	local cash: any = stats and stats:FindFirstChild("Cash")
	if cash then
		table.insert(s.conns, cash.Changed:Connect(function()
			task.wait(0.1) -- (the HUD's own count comes with the same change)
			if shown == s then
				follow()
			end
		end))
	end
end

-- true: the card is up. false: say it yourself
function ShortCash.ask(o: Wish): boolean
	local missing = o.price - UI.getCash()
	if missing <= 0 then
		return false
	end
	ReplicatedStorage.Remotes.TrackPush:FireServer("short", o.kind, o.item, o.price)
	if player:GetAttribute("Guide") or player:GetAttribute("RoundNew") or shown then
		return shown ~= nil
	end
	tries += 1
	local offer, gives = cover(missing, o.instead)
	if offer then
		-- (asked now, so the price is there when the card needs it)
		Items.price(offer, function() end)
	end
	if tries == 1 then
		lastOffer = os.clock() - GAP + 60 -- (never a price for Robux in the first minute after the free card)
		show(o, nil)
		return true
	end
	if tries >= FROM and offer and Items.known(offer) and offers < MOST and closes < NO and os.clock() - lastOffer >= GAP then
		offers += 1
		lastOffer = os.clock()
		show(o, offer, gives)
		return true
	end
	return false
end

-- (pictures and tests) the card as it is with an offer
function ShortCash.preview(o: Wish, withOffer: boolean)
	local offer, gives = cover(o.price - UI.getCash(), o.instead)
	show(o, if withOffer then offer else nil, gives)
end

return ShortCash
