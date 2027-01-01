--[[
	OffersClient (see server/Offers.lua; owner approved 19 Nov 2026: "make the store easy to find")
	  * the Starter Pack card: a small card under the top bars when the server says it's a right
	    moment (first race or paycheck of a session); BUY opens Roblox's buy window, CLOSE counts a
	    no. No timers, no "was" prices; the price comes from Roblox.
	  * the Double Pay link: under a job paycheck for players without Double Pay, at most once
	    every 10 minutes, gone after 6 s; a tap opens the pass's buy window. Never blocks driving.
	  * the STORE tab's measuring: the tab seen (clears the HUD SHOP "!"), each buy window opened.
	The card is the shop's Starter Pack in small (PackKit: a gold card, the car's photo, green button, red X).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Items = require(script.Parent:WaitForChild("ShopItems"))

local OffersClient = {}

local new, tween = UI.kit.new, UI.kit.tween
local player = Players.LocalPlayer
local PAYLINK_GAP = 600 -- seconds between two Double Pay links
local CARS = "rbxassetid://97879083865362" -- the Starter Pack's photo (MenuShop.ART.starter)
local CARS_SHAPE = 368 / 1000 -- its height / width

local lastLink = os.clock() -- (24 Dec, kid check: none in the first 10 minutes, it came 2 s before the Starter Pack card)

-- the top slot under the job bar; below the job's shift card when that is up (drawing px, see PackKit.scaled)
local function slotY(): number
	local y = if UI.isTouch then 48 else 84
	local hud = UI.screen():FindFirstChild("HUD")
	local ask = hud and hud:FindFirstChild("JobShiftCheck")
	if ask and (ask :: Frame).Visible then
		y += if UI.isTouch then 66 else 100
	end
	return y
end

local card: Frame? = nil
local function showStarter()
	local it = Items.offered("starter")
	local hud = UI.screen():FindFirstChild("HUD")
	if card or not it or not hud or player:GetAttribute("StarterPack") == true then
		return
	end
	-- (one thing at a time: the card takes the slot from a Double Pay link)
	local link = hud:FindFirstChild("DoublePayLink")
	if link then
		link:Destroy()
	end
	-- (24 Dec) the shop's Starter Pack in small: the same car photo, the same words, one green button and the red X
	local touch = UI.isTouch
	local q = if touch then 1 else 1.75
	local mid, w = Pack.mid(340 * q)
	mid = if w >= 340 * q then math.min(mid, 30) else mid -- (this one is tall: clear of the goal's words and the streak card under the map)
	local h = 116 * q
	local c: Frame = Pack.scaled({
		Name = "StarterOffer",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, mid, 0, slotY()),
		Size = UDim2.fromOffset(w, h),
		ZIndex = 20,
		Parent = hud,
	})
	card = c
	-- (26 Dec, a narrow phone like the iPhone 8: this card reaches over the gift rows under the map, so they wait)
	local rows = UI.rightStack()
	task.defer(function()
		if rows and card == c and c.AbsolutePosition.X + c.AbsoluteSize.X > rows.AbsolutePosition.X - 4 then
			rows.Visible = false
		end
	end)
	local face = Pack.card(Pack.LOOK.gold, { Name = "Face", Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = c })
	local art = w * 0.47
	new("ImageLabel", { Name = "Car", Image = CARS, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4 * q, 0.5, 4 * q), Size = UDim2.fromOffset(art, art * CARS_SHAPE), ZIndex = 21, Parent = face })
	local once = Pack.piece("badge", Pack.K * 0.8, { Name = "Once", Rotation = -6, Position = UDim2.fromOffset(9 * q, 9 * q), Size = UDim2.fromOffset(76 * q, 20 * q), ZIndex = 22, Parent = face })
	Pack.text("ONLY ONCE", 10.5 * q, 0, { ZIndex = 23, Parent = once })
	local tx = art + 14 * q
	local function line(words: string, y: number, size: number, outline: number, color: Color3, room: number)
		local l = Pack.text(words, size * q, outline * q, { TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(tx, y * q), Size = UDim2.new(1, -tx - room * q, 0, size * 1.25 * q), ZIndex = 21, Parent = face })
		Pack.fitLine(l, function()
			return Pack.textSize(size * q)
		end, 9)
	end
	line("STARTER PACK", 7, 17, 4, Pack.WHITE, 42)
	line(UI.formatCash(Config.StarterPackCash) .. " + a car", 28, 14.5, 3.6, Pack.MONEY, 42)
	line("Pick 1 of 3 cars", 46, 11.5, 0, Pack.WHITE, 10)
	local buy, price = Pack.button("green", "BUY", 16 * q, { Name = "Buy", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, tx, 1, -7 * q), Size = UDim2.new(1, -tx - 9 * q, 0, 46 * q), ZIndex = 21, Parent = face })
	Items.price(it, function(robux)
		if robux and price.Parent then
			price.Text = Items.ROBUX .. " " .. robux
		end
	end)
	local close: any = new("ImageButton", { Name = "Close", BackgroundTransparency = 1, AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 6 * q, 0, -6 * q), Size = UDim2.fromOffset(52 * q, 52 * q), ZIndex = 22, Parent = c })
	Pack.piece("x", nil, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(32 * q, 32 * q), ZIndex = 23, Parent = close }) -- (inside the card: outside it lay on the job's pay bar)
	local function gone(closed: boolean)
		if card ~= c then
			return
		end
		card = nil
		if rows then
			rows.Visible = true
		end
		if closed then
			Items.report("closed", "starter", "card")
		end
		if not c.Parent then
			return
		end
		tween(c, 0.18, { Position = UDim2.new(0.5, c.Position.X.Offset, 0, -h * Pack.scaleNow() - 20) })
		task.delay(0.2, function()
			c:Destroy()
		end)
	end
	buy.Activated:Connect(function()
		Items.buy(it, "card")
	end)
	close.Activated:Connect(function()
		gone(true)
	end)
	-- bought (Store.lua sets StarterPack): the card goes, the first-car picker takes over
	player:GetAttributeChangedSignal("StarterPack"):Connect(function()
		if player:GetAttribute("StarterPack") == true then
			gone(false)
		end
	end)
	local at = c.Position -- (it drops in from the top edge)
	c.Position = UDim2.new(0.5, at.X.Offset, 0, -h * Pack.scaleNow() - 20)
	tween(c, 0.25, { Position = at })
	Audio.play("tick", 0.6, 1.1)
	Items.report("seen", "starter", "card")
	task.delay(15, gone, false) -- (it lies over the road: it goes by itself, the shop still has it)
end

-- a right moment from the server: wait for a calm screen (no menu, garage or dealer open)
local waiting = false
local function onStarter()
	if waiting then
		return
	end
	waiting = true
	task.spawn(function()
		local deadline = os.clock() + 90
		while (UI.modalOpen or UI.messageShowing()) and os.clock() < deadline do -- (the pay and the level have their moment first)
			task.wait(1)
		end
		waiting = false
		if not UI.modalOpen then
			showStarter()
		end
	end)
end

-- (1 Jan 2027) after a robbery: one quiet line to the Bigger Bag. Only when this visit's third bag was full, never in the first quarter
-- of an hour, once a visit, never for who has it
local BAG_AFTER, BAG_FULL = 900, 3
local joined, fullBags, bagSaid = os.clock(), 0, false
local showLink: (string, string, string) -> ()
function OffersClient.bagFull()
	fullBags += 1
	if bagSaid or fullBags < BAG_FULL or os.clock() - joined < BAG_AFTER or player:GetAttribute("BigBag") == true or player:GetAttribute("Guide") or not Items.of("bigbag") then
		return
	end
	bagSaid = true
	task.delay(9, function() -- (the pay card has its moment first)
		if not card and not UI.modalOpen and ((player:GetAttribute("Wanted") :: number?) or 0) == 0 and not player:GetAttribute("Loot") then
			showLink("bigbag", "robbery", "Bigger Bag: +20% room  ›")
		end
	end)
end

local function showPayLink()
	local it = Items.of("doublepay")
	local hud = UI.screen():FindFirstChild("HUD")
	if not it or not hud or card or UI.modalOpen or player:GetAttribute("DoublePay") == true or os.clock() - lastLink < PAYLINK_GAP then
		return
	end
	lastLink = os.clock()
	showLink("doublepay", "paylink", "2x with Double Pay  ›")
end

showLink = function(key: string, where: string, words: string)
	local it = Items.of(key)
	local hud = UI.screen():FindFirstChild("HUD")
	if not it or not hud then
		return
	end
	local touch = UI.isTouch
	local mid, w = Pack.mid(if touch then 280 else 380) -- (never under Pack.mid's own smallest: math.clamp stops the script there)
	local f: Frame = Pack.scaled({
		Name = "DoublePayLink",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, mid, 0, slotY()),
		Size = UDim2.fromOffset(w, if touch then 46 else 66),
		ZIndex = 20,
		Parent = hud,
	})
	local b, word = Pack.button("green", words, if touch then 16 else 28, { Name = "Open", Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = f })
	b.Activated:Connect(function()
		Items.buy(it, where)
		f:Destroy()
	end)
	Items.report("seen", key, where)
	task.delay(6, function()
		if f.Parent then
			tween(b, 0.3, { ImageTransparency = 1, BackgroundTransparency = 1 })
			tween(word, 0.3, { TextTransparency = 1 })
			local ink = word:FindFirstChildOfClass("UIStroke")
			if ink then
				tween(ink, 0.3, { Transparency = 1 })
			end
			task.delay(0.3, function()
				f:Destroy()
			end)
		end
	end)
end

function OffersClient.init()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local push = remotes:WaitForChild("OfferPush", 20) :: RemoteEvent?
	if push then
		push.OnClientEvent:Connect(function(msg: any)
			if type(msg) == "table" and msg.kind == "starter" then
				onStarter()
			end
		end)
	end
	-- a paycheck without Double Pay (Jobs' push; JobsClient shows the paycheck itself)
	local jobPush = remotes:WaitForChild("JobPush", 20) :: RemoteEvent?
	if jobPush then
		jobPush.OnClientEvent:Connect(function(msg: any)
			if type(msg) == "table" and msg.kind == "paid" and not msg.double and not player:GetAttribute("Guide") and not player:GetAttribute("RoundNew") then -- (not during the new-player guide)
				task.delay(1.5, showPayLink) -- (after the PAYCHECK popup)
			end
		end)
	end
	local MainMenu = require(script.Parent:WaitForChild("MainMenu")) :: any
	MainMenu.onStore = function(what: string)
		if what == "tab" then
			Items.report("storeSeen")
		end
	end
end

-- (Studio tests) show the card or the link now
OffersClient.showStarter = showStarter
OffersClient.showPayLink = showPayLink

return OffersClient
