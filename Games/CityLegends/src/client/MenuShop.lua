--[[
	MenuShop (client): the shop page of the main menu, as the owner approved it on 24 Dec 2026 (vault "City Legends/
	2026-12-24 Pack tricks GUI - drawings.md", Shop.jpg / Phone - shop.jpg): the Starter Pack across the top, then 2x Cash,
	Double Pay, VIP and Garage Space. Built when it is opened, gone when it is closed.

	  * Names and ids: Config.Menu.Store. Prices: MarketplaceService:GetProductInfo, never typed in here.
	  * What a card says: the price, OWNED, PICK YOUR CAR (the pack's car still to pick), NEED A HOUSE (Garage Space with
	    no room), COMING SOON (no id). The server's player attributes decide (server/Store.lua, server/Houses.lua).
	  * server/Store.lua is the only ProcessReceipt: this page only opens Roblox's buy window.
	  * The import crates (cash) keep their own screen, CrateShopUI: the button beside the title.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local UI = require(script.Parent:WaitForChild("UI"))
local CrateShopUI = require(script.Parent:WaitForChild("CrateShopUI"))
local CrateOpening = require(script.Parent:WaitForChild("CrateOpening"))

local MenuShop = {}
local player = Players.LocalPlayer
local PHONE = Pack.phone

-- the car pictures: studio photos of our own cars, maker marks painted out (tools/ui_pack/studio_car.py, finish_car.py). "" = not uploaded yet: a drawn icon stands there
MenuShop.ART = {
	starter = "rbxassetid://70548021556826", -- toyoka_ae86, white, front three-quarter facing right, 1000 x 412
	cash2x = "rbxassetid://126958290276708", -- lambrini_svj, orange, front three-quarter facing left, 950 x 320
	doublepay = "rbxassetid://114753085106198", -- the Probox taxi, white, front three-quarter facing right, 958 x 500
	garage = "rbxassetid://85966217791168", -- nisun_r34, blue, lamps on, front three-quarter facing right, 973 x 393
}
local ART_ICON = { starter = "gift", cash2x = "cars", doublepay = "jobs", garage = "garage" }

local function q(pc: number, ph: number): number
	return if PHONE then ph else pc
end

-- the four cards, left to right
type Card = { key: string, look: string, big: string?, line: string, w: number?, x: number?, lift: number?, shape: number? }
local CARDS: { Card } = {
	{ key = "cash2x", look = "amber", big = "2X", line = "Driving, cut-ups, jobs", w = 1.02, x = 0.02, lift = q(0.5, 0.57), shape = 950 / 320 },
	{ key = "doublepay", look = "red", big = "2X", line = "From every job", w = q(0.78, 0.62), x = q(0.1, 0.16), lift = q(0.5, 0.57), shape = 958 / 500 },
	{ key = "vip", look = "grey", line = "VIP parking, +10% cut-ups" },
	{ key = "garage", look = "blue", big = "+1", line = "At your house", w = 1.0, x = 0.03, lift = q(0.5, 0.57), shape = 973 / 393 },
}

-- the passes' owned flags (player attributes set by server/Store.lua)
local PASS_ATTR: { [string]: string } = { cash2x = "Cash2x", vip = "Vip", doublepay = "DoublePay" }
local prices: { [number]: string } = {} -- [id] = "R$ 49", asked once

local function itemOf(key: string): any
	for _, it in Config.Menu.Store do
		if it.key == key then
			return it
		end
	end
	return nil
end

local function status(item: any): string?
	local attr = PASS_ATTR[item.key]
	if item.id == nil then
		return "COMING SOON"
	elseif attr and player:GetAttribute(attr) == true then
		return "OWNED"
	elseif item.key == "starter" and player:GetAttribute("StarterPick") == true then
		return "PICK YOUR CAR"
	elseif item.key == "starter" and player:GetAttribute("StarterPack") == true then
		return "OWNED"
	elseif item.key == "garage" and player:GetAttribute("BayRoom") ~= true then
		return "NEED A HOUSE"
	end
	return nil
end

-- M = the menu (MainMenu): window, focus, openClaim, onStore ...
function MenuShop.open(M: any)
	local win = M.window("SHOP")
	local page, frame = win.page, win.frame
	local new = Pack.new
	local conns: { RBXScriptConnection } = {}
	frame.Destroying:Connect(function()
		for _, c in conns do
			c:Disconnect()
		end
	end)

	-- your cash, beside the X
	local cash = Pack.text("", q(42, 21), q(9, 5), { Name = "Cash", TextColor3 = Pack.MONEY, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(112, 60), 0, q(26, 10)), Size = UDim2.fromOffset(q(400, 200), q(54, 27)), ZIndex = 3, Parent = frame })
	M.onRefresh(function()
		cash.Text = M.cashText()
	end)

	local function buy(item: any)
		local st = status(item)
		if st == "COMING SOON" then
			UI.toast(item.name .. ": coming soon")
		elseif st == "PICK YOUR CAR" then
			M.openClaim()
		elseif st == "OWNED" then
			UI.toast(item.name .. ": you own it", Pack.MONEY)
		elseif st == "NEED A HOUSE" then
			UI.toast("Garage Space: place a house with room for one more space first (Legends Realty)")
		else
			M.stored("prompted", item.key)
			if item.kind == "Pass" then
				MarketplaceService:PromptGamePassPurchase(player, item.id)
			else
				MarketplaceService:PromptProductPurchase(player, item.id)
			end
		end
	end

	-- the price button (a picture: the whole card is what you press). Returns paint()
	local function priceTag(item: any, parent: any, style: string, size: number, props: { [string]: any })
		local tag = Pack.piece(style, nil, props)
		tag.Name = "Price"
		tag.ZIndex = 4
		tag.Parent = parent
		local word = Pack.text("...", size, 0, { ZIndex = 5, Parent = tag })
		local shown = ""
		local function paint()
			local st = status(item)
			local words = st or prices[item.id or 0] or "..."
			if words == shown then
				return
			end
			shown = words
			local quiet = st ~= nil and st ~= "PICK YOUR CAR"
			local look = if quiet then "off" else style
			Pack.paint(tag, look)
			word.Text = words
			word.TextColor3 = Pack.WHITE
			word.TextSize = Pack.textSize(if #words > 9 then size * 0.66 else size)
		end
		for _, attr in { PASS_ATTR[item.key] or "StarterPick", "StarterPack", "BayRoom" } do
			table.insert(conns, player:GetAttributeChangedSignal(attr):Connect(paint))
		end
		paint()
		if item.id and not prices[item.id] then
			task.spawn(function()
				local ok, info = pcall(function()
					return MarketplaceService:GetProductInfo(item.id, if item.kind == "Pass" then Enum.InfoType.GamePass else Enum.InfoType.Product)
				end)
				if ok and info and info.PriceInRobux then
					prices[item.id] = "R$ " .. tostring(info.PriceInRobux)
				end
				if frame.Parent then
					if prices[item.id] then
						paint()
					elseif not status(item) then
						word.Text = "UNAVAILABLE"
						word.TextSize = Pack.textSize(size * 0.66)
					end
				end
			end)
		end
	end

	-- a car standing in a card: `foot` = how high its wheels are over the card's bottom
	local function picture(parent: any, key: string, props: { [string]: any }, iconSize: number)
		local id = MenuShop.ART[key]
		if id ~= "" then
			local img = new("ImageLabel", { Name = "Car", BackgroundTransparency = 1, Image = id, ScaleType = Enum.ScaleType.Fit, ZIndex = 3 })
			for k, v in props do
				img[k] = v
			end
			img.Parent = parent
			Pack.float(img, if key == "starter" then q(10, 5) else q(6, 3))
		else
			local icon = Pack.icon(ART_ICON[key], iconSize, { Name = "Car", AnchorPoint = Vector2.new(0.5, 1), ZIndex = 3 })
			icon.Position = props.Position - UDim2.fromOffset(0, q(34, 17)) -- (over the name)
			icon.Parent = parent
		end
	end

	local edge = q(5, 3)
	-- the Starter Pack
	local starter = itemOf("starter")
	local bannerH = q(286, 132)
	if starter then
		local b = Pack.card(Pack.LOOK.gold, { Name = "StarterPack", Position = UDim2.fromOffset(edge, 0), Size = UDim2.new(1, -2 * edge, 0, bannerH), ZIndex = 2, Parent = page }, "TextButton")
		local left = q(35, 16)
		local function line(words: string, y: number, size: number, outline: number, color: Color3)
			Pack.text(words, size, outline, { TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(left, y), Size = UDim2.new(0.6, 0, 0, math.floor(size * 1.15)), ZIndex = 4, Parent = b })
		end
		line(starter.name, q(28, 11), q(60, 31), q(11, 6), Pack.WHITE)
		line(UI.formatCash(Config.StarterPackCash) .. " + a car", q(104, 49), q(42, 20), q(10, 6), Pack.MONEY)
		line("Pick 1 of 3 starter cars", q(162, 75), q(25, 13), q(6, 3.4), Pack.WHITE)
		local carH = bannerH * 1.06
		picture(b, "starter", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -q(252, 146), 1, q(22, 10)), Size = UDim2.fromOffset(carH * 1000 / 412, carH) }, q(170, 84))
		if MenuShop.ART.starter == "" then
			b.Car.Position = UDim2.new(0.62, 0, 1, -q(54, 24))
		end
		priceTag(starter, b, "go", q(42, 22), { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -q(31, 14), 1, -q(31, 14)), Size = UDim2.fromOffset(q(230, 128), q(88, 46)) })
		local once = Pack.piece("badge", q(4, 2), { Name = "Once", AnchorPoint = Vector2.new(1, 0), Rotation = -6, Position = UDim2.new(1, -q(25, 11), 0, q(28, 12)), Size = UDim2.fromOffset(q(196, 96), q(44, 23)), ZIndex = 4, Parent = b })
		Pack.text("ONLY ONCE", q(25, 12.5), 0, { ZIndex = 5, Parent = once })
		Pack.shine(b.Price)
		M.focus(b, function()
			buy(starter)
		end)
	end

	-- the four cards
	local top, gap = bannerH + q(44, 20), q(16, 8)
	local low = q(12, 6) + q(5, 2.5)
	for i, c in CARDS do
		local item = itemOf(c.key)
		if not item then
			continue
		end
		local b = Pack.card(Pack.LOOK[c.look], {
			Name = item.key,
			Position = UDim2.new((i - 1) / 4, edge + (i - 1) * (gap - 2 * edge) / 4, 0, top),
			Size = UDim2.new(0.25, -(3 * gap + 2 * edge) / 4, 1, -top),
			ZIndex = 2,
			Parent = page,
		}, "TextButton")
		if c.w then
			local w, x, lift, shape = c.w :: number, c.x :: number, c.lift :: number, c.shape :: number
			picture(b, c.key, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5 + x, 1 - lift), SizeConstraint = Enum.SizeConstraint.RelativeXX, Size = UDim2.fromScale(w, w / shape) }, q(96, 46))
		else
			-- the VIP number plate
			local plate = Pack.piece("vip", nil, { Name = "Plate", Position = UDim2.new(0.14, 0, 0, -q(24, 10)), Size = UDim2.new(0.72, 0, 0, q(126, 56)), ZIndex = 3, Parent = b })
			Pack.text("YGN-6", q(22, 11), 0, { Position = UDim2.fromOffset(0, q(12, 5)), Size = UDim2.new(1, 0, 0, q(26, 13)), ZIndex = 4, Parent = plate })
			Pack.text("VIP", q(62, 28), 0, { FontFace = Pack.FONT_WIDE, Position = UDim2.fromOffset(0, q(38, 18)), Size = UDim2.new(1, 0, 0, q(72, 32)), ZIndex = 4, Parent = plate })
		end
		if c.big then
			Pack.text(c.big, q(78, 38), q(12, 7), { TextColor3 = Pack.GOLD, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(q(18, 9), -q(24, 11)), Size = UDim2.new(1, 0, 0, q(80, 40)), ZIndex = 5, Parent = b })
		end
		local priceH = q(58, 40)
		Pack.text(item.name, q(33, 17.5), q(9, 5), { Name = "Title", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -low - priceH - q(33, 18)), Size = UDim2.new(1, 0, 0, q(40, 21)), ZIndex = 5, Parent = b })
		Pack.text(c.line, if win.w < 700 and PHONE then 11 else q(19, 11.5), q(5, 3), { Name = "Line", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -low - priceH - q(9, 4)), Size = UDim2.new(1, 0, 0, q(24, 14)), ZIndex = 5, Parent = b })
		priceTag(item, b, "go", q(32, 19), { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, low, 1, -low), Size = UDim2.new(1, -2 * low, 0, priceH) })
		M.focus(b, function()
			buy(item)
		end)
	end

	-- the import crates (not for a player where paid random items are not allowed: server/Crates)
	local tight = PHONE and win.w < 690
	local crates, word = Pack.button("dark", if tight then "CRATES" else "IMPORT CRATES", q(26, 13), { Name = "Crates", Position = UDim2.fromOffset(win.free, q(16, 1)), Size = UDim2.fromOffset(if tight then 70 else q(330, 164), q(70, 42)), ZIndex = 4, Parent = frame })
	if not tight then
		word.Position = UDim2.fromOffset(q(70, 36), 0)
		word.Size = UDim2.new(1, -q(84, 42), 1, 0)
		Pack.icon("parcel", q(42, 21), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, q(20, 10), 0.5, 0), ZIndex = 5, Parent = crates })
	end
	M.focus(crates, function()
		CrateShopUI.open(M.gui(), M.isOpen)
	end)
	crates.Visible = CrateShopUI.allowed()
	if crates.Visible then
		CrateOpening.preload() -- (its pictures are there by the time a crate is opened)
	end
	table.insert(conns, player:GetAttributeChangedSignal("CratesOff"):Connect(function()
		crates.Visible = CrateShopUI.allowed()
	end))
	M.stored("tab")
	-- (the Shop funnel's second step: the page still open after 3 s, with a price on it)
	task.delay(3, function()
		if frame.Parent and next(prices) then
			ReplicatedStorage.Remotes.TrackPush:FireServer("prices")
		end
	end)
end

return MenuShop
