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

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))

local OffersClient = {}

local new, tween = UI.kit.new, UI.kit.tween
local player = Players.LocalPlayer
local PAYLINK_GAP = 600 -- seconds between two Double Pay links
local CAR = "rbxassetid://122970420444125" -- the Starter Pack's photo (MenuShop.ART.starter, the Apex AE86, 1000 x 412)

local call: RemoteFunction? = nil
local lastLink = -math.huge

local function report(what: string, key: string?, where: string?)
	local c = call
	if c then
		task.spawn(pcall, c.InvokeServer, c, what, key, where)
	end
end

local function item(key: string): any
	for _, it in Config.Menu.Store do
		if it.key == key then
			return it
		end
	end
	return nil
end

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

local function priceOf(it: any, into: TextLabel, word: string)
	task.spawn(function()
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(it.id, if it.kind == "Pass" then Enum.InfoType.GamePass else Enum.InfoType.Product)
		end)
		if ok and info and info.PriceInRobux and into.Parent then
			into.Text = word .. "  R$ " .. tostring(info.PriceInRobux)
		end
	end)
end

local card: Frame? = nil
local function showStarter()
	local it = item("starter")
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
	local face = Pack.card(Pack.LOOK.gold, { Name = "Face", Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = c })
	local art = w * 0.47
	new("ImageLabel", { Name = "Car", Image = CAR, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4 * q, 0.5, 4 * q), Size = UDim2.fromOffset(art, art * 412 / 1000), ZIndex = 21, Parent = face })
	local once = Pack.piece("badge", Pack.K * 0.8, { Name = "Once", Rotation = -6, Position = UDim2.fromOffset(9 * q, 9 * q), Size = UDim2.fromOffset(76 * q, 20 * q), ZIndex = 22, Parent = face })
	Pack.text("ONLY ONCE", 10.5 * q, 0, { ZIndex = 23, Parent = once })
	local tx = art + 14 * q
	local function line(words: string, y: number, size: number, outline: number, color: Color3, room: number)
		local l = Pack.text(words, size * q, outline * q, { TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(tx, y * q), Size = UDim2.new(1, -tx - room * q, 0, size * 1.25 * q), ZIndex = 21, Parent = face })
		Pack.fitLine(l, function()
			return Pack.textSize(size * q)
		end, 9)
	end
	line("STARTER PACK", 7, 17, 4, Pack.WHITE, 26)
	line(UI.formatCash(Config.StarterPackCash) .. " + a car", 28, 14.5, 3.6, Pack.MONEY, 10)
	line("Pick 1 of 3 starter cars", 46, 11.5, 0, Pack.WHITE, 10)
	local buy, price = Pack.button("green", "BUY", 16 * q, { Name = "Buy", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, tx, 1, -7 * q), Size = UDim2.new(1, -tx - 9 * q, 0, 46 * q), ZIndex = 21, Parent = face })
	priceOf(it, price, "BUY")
	local close: any = new("ImageButton", { Name = "Close", BackgroundTransparency = 1, AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 12 * q, 0, -12 * q), Size = UDim2.fromOffset(46 * q, 46 * q), ZIndex = 22, Parent = c })
	Pack.piece("x", nil, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2 * q, 0, 2 * q), Size = UDim2.fromOffset(28 * q, 28 * q), ZIndex = 23, Parent = close })
	local function gone(closed: boolean)
		if card ~= c then
			return
		end
		card = nil
		if closed then
			report("closed", "starter", "card")
		end
		tween(c, 0.18, { Position = UDim2.new(0.5, c.Position.X.Offset, 0, -h * Pack.scaleNow() - 20) })
		task.delay(0.2, function()
			c:Destroy()
		end)
	end
	buy.Activated:Connect(function()
		report("prompted", "starter", "card")
		MarketplaceService:PromptProductPurchase(player, it.id)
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
	report("seen", "starter", "card")
end

-- a right moment from the server: wait for a calm screen (no menu, garage or dealer open)
local function onStarter()
	task.spawn(function()
		local deadline = os.clock() + 90
		while UI.modalOpen and os.clock() < deadline do
			task.wait(1)
		end
		if not UI.modalOpen then
			showStarter()
		end
	end)
end

local function showPayLink()
	local it = item("doublepay")
	local hud = UI.screen():FindFirstChild("HUD")
	if not it or not hud or card or UI.modalOpen or player:GetAttribute("DoublePay") == true or os.clock() - lastLink < PAYLINK_GAP then
		return
	end
	lastLink = os.clock()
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
	local b, word = Pack.button("green", "2x with Double Pay  ›", if touch then 16 else 28, { Name = "Open", Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = f })
	b.Activated:Connect(function()
		report("prompted", "doublepay", "paylink")
		MarketplaceService:PromptGamePassPurchase(player, it.id)
		f:Destroy()
	end)
	report("seen", "doublepay", "paylink")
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
	call = remotes:WaitForChild("OfferCall", 20) :: RemoteFunction?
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
			if type(msg) == "table" and msg.kind == "paid" and not msg.double and not player:GetAttribute("Guide") then -- (not during the new-player guide)
				task.delay(1.5, showPayLink) -- (after the PAYCHECK popup)
			end
		end)
	end
	local MainMenu = require(script.Parent:WaitForChild("MainMenu")) :: any
	MainMenu.onStore = function(what: string, key: string?)
		if what == "tab" then
			report("storeSeen")
		elseif what == "prompted" and key then
			report("prompted", key, "store")
		end
	end
end

-- (Studio tests) show the card or the link now
OffersClient.showStarter = showStarter
OffersClient.showPayLink = showPayLink

return OffersClient
