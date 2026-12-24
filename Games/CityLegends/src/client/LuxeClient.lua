--[[
	LuxeClient
	The Myanmar Gems Museum on screen (server: Luxe, GemShowcase):
	  * the shop (the concierge desk): pieces by slot with a 3D preview, the price (VIP money off),
	    BUY / WEAR / TAKE OFF
	  * the VIP desk (the same desk, R; moved here from the casino, 2026-11-03): the Gold, Platinum
	    and Black cards, what each gives, BUY / UPGRADE
	  * smash-and-grab messages (robbery under way, grabs, bag full)
	  * the turning gems, run on each client
	The server decides everything; this only asks and shows.
]]

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Flex = require(Shared:WaitForChild("Flex"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))

local L = Config.Luxe
local Theme = Config.Theme
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local LuxeClient = {}

local C = {
	bg = Color3.fromRGB(10, 9, 12),
	card = Color3.fromRGB(22, 20, 26),
	cardHi = Color3.fromRGB(32, 28, 36),
	stroke = Color3.fromRGB(70, 58, 40),
	gold = Color3.fromRGB(232, 190, 96),
	text = Color3.fromRGB(240, 236, 228),
	sub = Color3.fromRGB(150, 142, 130),
	green = Color3.fromRGB(74, 222, 128),
}
local SLOT_NAMES = { Neck = "NECKLACES", Wrist = "WATCHES", Hand = "RINGS", Ears = "EARRINGS", Eyes = "SHADES", Head = "CROWNS" }

type State = { vip: number, owned: { string }, worn: { [string]: string }, discount: number }
local state: State = { vip = 0, owned = {}, worn = {}, discount = 0 }
local ownedSet: { [string]: boolean } = {}
local call: RemoteFunction

local function new(className: string, props: { [string]: any }?, children: { Instance }?): any
	local inst = Instance.new(className)
	local parent = nil
	if props then
		for k, v in props do
			if k == "Parent" then
				parent = v
			else
				(inst :: any)[k] = v
			end
		end
	end
	if children then
		for _, c in children do
			c.Parent = inst
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end
local function corner(r: number): UICorner
	return new("UICorner", { CornerRadius = UDim.new(0, math.min(r, 2)) })
end
local function stroke(color: Color3, t: number?, tr: number?): UIStroke
	return new("UIStroke", { Color = color, Thickness = t or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
local function label(props: { [string]: any }): TextLabel
	local base = {
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextColor3 = C.text,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = "",
	}
	for k, v in props do
		base[k] = v
	end
	return new("TextLabel", base)
end
local function button(props: { [string]: any }): TextButton
	local base = {
		AutoButtonColor = true,
		BackgroundColor3 = C.gold,
		Font = Enum.Font.GothamBlack,
		TextColor3 = Color3.fromRGB(24, 18, 8),
		TextSize = 14,
		Text = "",
	}
	for k, v in props do
		base[k] = v
	end
	local b = new("TextButton", base)
	corner(8).Parent = b
	return b
end

local function cash(): number
	local stats = player:FindFirstChild("leaderstats")
	local v = stats and stats:FindFirstChild("Cash")
	return if v and v:IsA("IntValue") then v.Value else 0
end

local function setState(s: any)
	if type(s) ~= "table" then
		return
	end
	state = s
	ownedSet = {}
	for _, id in s.owned or {} do
		ownedSet[id] = true
	end
end

local function priceOf(it: Flex.Item): number
	return math.floor(it.price * (1 - (state.discount or 0)))
end

---------------------------------------------------------------------
-- The window frame both screens use
---------------------------------------------------------------------
local gui: ScreenGui
local openPanel: Frame? = nil
local openedAt: Vector3? = nil

local function closePanel()
	if openPanel then
		openPanel:Destroy()
		openPanel = nil
	end
	openedAt = nil
end

-- high / opts = another height, its colour and icon (Pack.sheet)
local function window(title: string, subtitle: string, _accent: Color3, high: number?, opts: { [string]: any }?): (Frame, Frame, TextLabel, any)
	closePanel()
	-- (24 Dec) the menu's window round the same pages
	local touch = UI.isTouch
	local win = Pack.sheet(gui, title, subtitle, if touch then 860 else 880, high or (if touch then 400 else 480), 76, closePanel, opts)
	local panel = win.card
	local cashLabel = Pack.text(UI.formatCash(cash()), if touch then 16 else 32, if touch then 3 else 6, { Name = "Cash", TextColor3 = Theme.Money, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, if touch then -56 else -124, 0, if touch then 10 else 26), Size = UDim2.fromOffset(if touch then 130 else 260, if touch then 24 else 50), ZIndex = 3, Parent = win.frame })
	local body = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(20, 76), Size = UDim2.new(1, -40, 1, -92), Parent = panel })
	openPanel = win.back
	local character = player.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	openedAt = if hrp then hrp.Position else nil
	return panel, body, cashLabel, win
end

local function refreshCash(cashLabel: TextLabel)
	cashLabel.Text = UI.formatCash(cash())
end

---------------------------------------------------------------------
-- 3D previews of the pieces
---------------------------------------------------------------------
local function preview(parent: Instance, it: Flex.Item)
	local vp = new("ViewportFrame", {
		BackgroundColor3 = Color3.fromRGB(16, 14, 20),
		Size = UDim2.new(1, -12, 0, 110),
		Position = UDim2.fromOffset(6, 6),
		Ambient = Color3.fromRGB(150, 140, 130),
		LightColor = Color3.fromRGB(255, 240, 220),
		LightDirection = Vector3.new(-0.4, -1, -0.6),
		Parent = parent,
	}, { corner(10) })
	local world = Instance.new("Model")
	-- what it sits on: a bust, a head, a wrist
	local size: Vector3
	local stand = Instance.new("Part")
	stand.Color = Color3.fromRGB(26, 22, 34)
	stand.Material = Enum.Material.Fabric
	stand.Anchored = true
	if it.slot == "Neck" then
		size = Vector3.new(2, 1.6, 1)
		stand.Size = size
	elseif it.slot == "Wrist" or it.slot == "Hand" then
		size = if it.slot == "Wrist" then Vector3.new(0.7, 1, 0.7) else Vector3.new(0.5, 0.6, 0.3)
		stand.Size = Vector3.new(size.X * 0.95, 1.6, size.Z * 0.95)
	else
		size = Vector3.new(1.2, 1.2, 1.2)
		stand.Shape = Enum.PartType.Ball
		stand.Size = size
	end
	stand.CFrame = CFrame.new()
	stand.Parent = world
	local m = Flex.build(it, size)
	m.Parent = world
	world.Parent = vp
	local cf, ext = m:GetBoundingBox()
	local reach = math.max(ext.X, ext.Y, ext.Z)
	local cam = Instance.new("Camera")
	local eye = cf.Position + Vector3.new(reach * 0.35, reach * 0.35, -reach * 1.5)
	cam.CFrame = CFrame.lookAt(eye, cf.Position)
	cam.FieldOfView = 40
	cam.Parent = vp
	vp.CurrentCamera = cam
end

---------------------------------------------------------------------
-- The Gems Museum's shop
---------------------------------------------------------------------
local shopSlot = "Neck"

local function openShop()
	local _, body, cashLabel = window("MYANMAR GEMS MUSEUM", if (state.discount or 0) > 0 then string.format("The collection  ·  your VIP card takes %d%% off", math.floor(state.discount * 100 + 0.5)) else "The collection  ·  VIP members pay less (VIP desk, press R)", C.gold)
	local tabs = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0, 132, 1, 0), Parent = body }, {
		new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local list = new("ScrollingFrame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(144, 0),
		Size = UDim2.new(1, -144, 1, 0),
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Pack.SCROLL,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		Parent = body,
	}, {
		new("UIGridLayout", { CellSize = UDim2.new(1 / 3, -14, 0, 206), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
	})

	local renderCards: () -> ()
	local function act(what: string, arg: any)
		local ok, res = pcall(function()
			return call:InvokeServer(what, arg)
		end)
		if not ok or type(res) ~= "table" then
			return
		end
		if res.state then
			setState(res.state)
		end
		if res.ok then
			if what == "buy" then
				UI.toast("Bought for " .. UI.formatCash(res.cost or 0) .. ": you're wearing it", C.gold)
				Audio.cutUp(3, "FLEX")
			end
		elseif res.message then
			UI.toast(res.message, Theme.Warning)
		end
		refreshCash(cashLabel)
		renderCards()
	end

	renderCards = function()
		for _, c in list:GetChildren() do
			if c:IsA("Frame") then
				c:Destroy()
			end
		end
		local order = 0
		for _, raw in L.Items do
			local it = raw :: any
			if it.slot ~= shopSlot then
				continue
			end
			order += 1
			local owned = ownedSet[it.id] == true
			local wearing = state.worn and state.worn[it.slot] == it.id
			local card = new("Frame", { BackgroundColor3 = C.card, LayoutOrder = order, Parent = list }, { corner(12), stroke(if wearing then C.gold else C.stroke, if wearing then 2 else 1) })
			preview(card, it)
			label({ Text = it.name, Position = UDim2.fromOffset(10, 122), Size = UDim2.new(1, -20, 0, 18), TextSize = 13, Parent = card })
			local price = priceOf(it)
			label({
				Text = if owned then "IN YOUR COLLECTION" else UI.formatCash(price),
				Font = Enum.Font.GothamBlack,
				TextColor3 = if owned then C.green else C.gold,
				TextSize = 13,
				Position = UDim2.fromOffset(10, 142),
				Size = UDim2.new(1, -20, 0, 16),
				Parent = card,
			})
			if not owned and price < it.price then
				label({ Text = UI.formatCash(it.price), Font = Enum.Font.GothamBlack, TextColor3 = C.sub, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.fromOffset(10, 142), Size = UDim2.new(1, -20, 0, 16), Parent = card })
			end
			local b = button({ Position = UDim2.new(0, 10, 1, -40), Size = UDim2.new(1, -20, 0, 30), Parent = card })
			if wearing then
				b.Text = "TAKE OFF"
				b.BackgroundColor3 = C.cardHi
				b.TextColor3 = C.text
				b.Activated:Connect(function()
					act("remove", it.slot)
				end)
			elseif owned then
				b.Text = "WEAR"
				b.Activated:Connect(function()
					act("wear", it.id)
				end)
			else
				b.Text = "BUY"
				if cash() < price then
					b.BackgroundColor3 = Color3.fromRGB(70, 60, 44)
					b.TextColor3 = C.sub
				end
				b.Activated:Connect(function()
					act("buy", it.id)
				end)
			end
		end
	end

	local tabButtons: { [string]: TextButton } = {}
	local function paintTabs()
		for slot, b in tabButtons do
			b.BackgroundColor3 = if slot == shopSlot then C.gold else C.card
			b.TextColor3 = if slot == shopSlot then Color3.fromRGB(24, 18, 8) else C.text
		end
	end
	for k, slot in L.Slots do
		local b = button({ Text = SLOT_NAMES[slot] or slot, LayoutOrder = k, Size = UDim2.new(1, 0, 0, 38), TextSize = 13, Parent = tabs })
		tabButtons[slot] = b
		b.Activated:Connect(function()
			shopSlot = slot
			paintTabs()
			renderCards()
		end)
	end
	paintTabs()
	renderCards()
end

---------------------------------------------------------------------
-- The VIP desk: three heavy metal membership cards (owner, 24 Dec 2026: "These have nothing and gradients only, we should
-- make it look like premium card"). One picture holds all three (our own render: tools/ui_pack/cards.py ->
-- imports/ui_pack/cards/cards.png, 512 x 1024, a cell of 512 x 341 each); the player's number and name are live text on it
---------------------------------------------------------------------
local CARD_ART = "rbxassetid://106772548003250" -- cards.png (24 Dec, approved)
local CARD_CELL = Vector2.new(512, 341)
local CARD_FACE = Vector2.new(474, 288.8) -- the metal in its cell, in the middle (cards.py prints it)
-- ink = the engraved letters, lip = the lit edge under them, glow = the soft light behind the card, panel = PackKit.card's look
local CARD_LOOK = {
	{ ink = Color3.fromRGB(74, 42, 4), lip = Color3.fromRGB(255, 236, 178), glow = Color3.fromRGB(255, 196, 84), panel = { Color3.fromRGB(66, 52, 28), Color3.fromRGB(20, 17, 13), Color3.fromRGB(255, 201, 63), 0.88 } },
	{ ink = Color3.fromRGB(34, 42, 56), lip = Color3.fromRGB(246, 251, 255), glow = Color3.fromRGB(190, 218, 255), panel = { Color3.fromRGB(56, 70, 94), Color3.fromRGB(17, 20, 28), Color3.fromRGB(214, 232, 255), 0.86 } },
	{ ink = Color3.fromRGB(250, 214, 134), lip = Color3.fromRGB(0, 0, 0), glow = Color3.fromRGB(255, 176, 96), panel = { Color3.fromRGB(78, 38, 104), Color3.fromRGB(16, 9, 22), Color3.fromRGB(255, 200, 110), 0.8 } },
}
local vipBusy = false -- (a fast double tap, or the desk closed and opened again while the server answers: one purchase)

local function openVip()
	local touch = UI.isTouch
	local panel, body, cashLabel, win = window("LEGENDS VIP", "Membership cards  ·  in-game cash only  ·  a higher card costs the difference", Color3.fromRGB(200, 150, 255), if touch then nil else 404, { Accent = "purple", Icon = "crown" })
	local calm = LowEnd.on or GuiService.ReducedMotionEnabled
	-- the grey line goes to the foot: the cards stand out over the top of their panels
	local foot = 20
	win.sub.AnchorPoint = Vector2.new(0, 1)
	win.sub.Position = UDim2.new(0, 20, 1, if touch then -13 else -11)
	body.Position = UDim2.fromOffset(20, 60) -- (nothing over the cards now: up to the title bar)
	body.Size = UDim2.new(1, -40, 1, -76)
	local gap = if touch then 10 else 14
	local colW = math.floor((panel.Size.X.Offset - 40 - 2 * gap) / 3)
	local cardW = colW * 0.93
	local cardH = cardW * CARD_FACE.Y / CARD_FACE.X
	local rise = if touch then 14 else 18 -- how far a card stands out over its panel
	local digits = string.format("%08d", math.abs(player.UserId) % 100000000)
	digits = string.sub(digits, 1, 4) .. " " .. string.sub(digits, 5)

	local render: (number, boolean?) -> ()
	render = function(lit: number, bought: boolean?) -- lit = the card the light runs over (0 = none), bought = it was bought just now
		body:ClearAllChildren()
		local mine = state.vip or 0
		local current = L.Vip[mine]
		for k, tier in L.Vip do
			local look = CARD_LOOK[k] or CARD_LOOK[1]
			local col = Pack.card(look.panel, { Name = "Tier" .. k, Position = UDim2.fromOffset((k - 1) * (colW + gap), rise), Size = UDim2.new(0, colW, 1, -rise - foot), Parent = body })
			-- the soft light behind the card (the street lamps' glow picture: it is loaded already)
			new("ImageLabel", {
				Name = "Glow",
				BackgroundTransparency = 1,
				Image = Config.NightLamps.Glow,
				ImageColor3 = look.glow,
				ImageTransparency = if mine == tier.id then 0 else 0.45,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(colW / 2, cardH / 2 - rise),
				Size = UDim2.fromOffset(colW * 2.4, cardH * 3.2),
				ZIndex = 2,
				Parent = col:FindFirstChild("Bg") or col,
			})
			if mine == tier.id then
				-- (the kit's mark of a picked card: client/CarsPage.lua)
				local inset = math.ceil(Pack.K * 1.6)
				local mark = new("Frame", { Name = "Mine", BackgroundTransparency = 1, Position = UDim2.fromOffset(inset, inset), Size = UDim2.new(1, -2 * inset, 1, -2 * inset), ZIndex = 3, Parent = col })
				new("UIStroke", { Color = Pack.GOLD, Thickness = Pack.K * 0.9, LineJoinMode = Enum.LineJoinMode.Miter, Parent = mark })
			end

			-- the card
			local art = new("ImageLabel", {
				Name = "Card",
				BackgroundTransparency = 1,
				Image = CARD_ART,
				ImageRectOffset = Vector2.new(0, (k - 1) * CARD_CELL.Y),
				ImageRectSize = CARD_CELL,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(colW / 2, cardH / 2 + 5 - rise),
				Size = UDim2.fromOffset(cardW * CARD_CELL.X / CARD_FACE.X, cardH * CARD_CELL.Y / CARD_FACE.Y),
				Rotation = -3,
				ZIndex = 4,
				Parent = col,
			})
			Pack.float(art, if touch then 2 else 4)
			local metal = new("Frame", { Name = "Metal", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(cardW, cardH), Parent = art }, { new("UICorner", { CornerRadius = UDim.new(0.063, 0) }) })
			-- letters cut into the metal: a lit lower edge, the dark cut over it
			local function engrave(words: string, y: number, room: number, size: number, font: Font)
				for i, c in { look.lip, look.ink } do
					local t = Pack.text(words, 10, 0, {
						Name = if i == 1 then "Lip" else "Ink",
						FontFace = font,
						TextColor3 = c,
						TextTransparency = if i == 1 then 0.25 else 0,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
						Position = UDim2.new(0.094, 0, y, if i == 1 then 1 else 0),
						Size = UDim2.new(room, 0, 0.12, 0),
						ZIndex = 4 + i,
						Parent = metal,
					})
					t:SetAttribute("NoLang", true) -- (a name is a name)
					Pack.fitLine(t, function()
						return size * cardW / 246
					end, 12) -- (a very long name ends in "...", like on a real card)
				end
			end
			engrave(digits, 0.595, 0.3, 16, Pack.FONT_BOLD)
			engrave(string.upper(player.DisplayName), 0.715, 0.35, 15, Pack.FONT)

			-- the name, what it gives, the button
			local y = cardH - rise + (if touch then 7 else 12)
			Pack.text(tier.name, if touch then 17 else 19, if touch then 4 else 5, { Name = "Title", Position = UDim2.fromOffset(6, y), Size = UDim2.new(1, -12, 0, 24), ZIndex = 5, Parent = col })
			y += if touch then 25 else 30
			for i, perk in { { "crown", "Title: " .. tier.title }, { "gem", string.format("%d%% off at the Gems Museum", math.floor(tier.discount * 100 + 0.5)) } } do
				Pack.icon(perk[1], if touch then 15 else 17, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(9, y + 9), ZIndex = 5, Parent = col })
				local t = Pack.text(perk[2], 11.5, 0, { Name = "Perk" .. i, FontFace = Pack.FONT_BOLD, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(30, y), Size = UDim2.new(1, -38, 0, 18), ZIndex = 5, Parent = col })
				Pack.fitLine(t, function()
					return if touch then 14 else 16
				end, 9)
				y += if touch then 19 else 23
			end
			local have = mine >= tier.id
			local cost = tier.price - (if current then current.price else 0)
			local short = not have and cash() < cost
			local words = if mine == tier.id then "YOUR CARD" elseif have then "INCLUDED" else (if current then "UPGRADE  " else "BUY ") .. UI.formatCash(cost)
			local b, word = Pack.button(if have or short then "dark" else "go", words, 15, { Name = "Buy", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 7, 1, -7), Size = UDim2.new(1, -14, 0, if touch then 47 else 44), Interactable = not have, Selectable = not have, ZIndex = 5, Parent = col })
			if have or short then
				word.TextColor3 = if mine == tier.id then look.glow else Color3.fromRGB(176, 182, 196)
			end
			Pack.fitLine(word, function()
				return 18
			end, 9)
			if not have then
				b.Activated:Connect(function()
					if vipBusy then
						return
					end
					vipBusy = true
					local ok, res = pcall(function()
						return call:InvokeServer("vip", tier.id)
					end)
					vipBusy = false
					local done = false
					if ok and type(res) == "table" then
						if res.state then
							setState(res.state)
						end
						if res.ok then
							done = true
							UI.toast("Welcome, " .. tier.title, tier.color)
							Audio.cutUp(4, "VIP")
						elseif res.message then
							UI.toast(res.message, Theme.Warning)
						end
					end
					if openPanel == win.back then -- (not closed while the server answered)
						refreshCash(cashLabel)
						render(if done then tier.id else 0, done)
					end
				end)
			end
			-- one light over your card, once
			if lit == tier.id and not calm then
				UI.shine(metal, 0.4, 0.9)
				if bought then
					Pack.hop(art)
				end
			end
		end
	end
	render(state.vip or 0)
end

---------------------------------------------------------------------
-- Effects on the buildings
---------------------------------------------------------------------
local function tracked(tag: string): { Instance }
	local list = CollectionService:GetTagged(tag)
	CollectionService:GetInstanceAddedSignal(tag):Connect(function(inst)
		table.insert(list, inst)
	end)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function(inst)
		local i = table.find(list, inst)
		if i then
			table.remove(list, i)
		end
	end)
	return list
end

local function startEffects()
	local gems = tracked("SpinGem")
	RunService.Heartbeat:Connect(function()
		local now = workspace:GetServerTimeNow()
		local camPos = camera.CFrame.Position
		-- the gems turn
		for _, g in gems do
			if g:IsA("BasePart") and (g.Position - camPos).Magnitude < 500 then
				local home = g:GetAttribute("Home") :: CFrame?
				if home then
					g.CFrame = CFrame.new(home.Position + Vector3.new(0, math.sin(now * 1.4) * 0.3, 0)) * CFrame.Angles(0, now * 0.7, 0) * home.Rotation
				end
			end
		end
		-- walking away closes the shop
		if openPanel and openedAt then
			local character = player.Character
			local hrp = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
			if not hrp or (hrp.Position - openedAt).Magnitude > 24 then
				closePanel()
			end
		end
	end)
end

---------------------------------------------------------------------
function LuxeClient.init()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	call = remotes:WaitForChild("LuxeCall") :: RemoteFunction
	local event = remotes:WaitForChild("LuxeEvent") :: RemoteEvent

	gui = Instance.new("ScreenGui")
	gui.Name = "LuxeUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 14
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")

	task.spawn(function()
		local ok, res = pcall(function()
			return call:InvokeServer("state")
		end)
		if ok and type(res) == "table" then
			setState(res.state)
		end
	end)
	startEffects()

	event.OnClientEvent:Connect(function(info)
		if type(info) ~= "table" then
			return
		end
		local kind = info.kind
		if kind == "openShop" then
			openShop()
		elseif kind == "openVip" then
			openVip()
		elseif kind == "gemsRobbery" then
			UI.toast(`{info.by} is smashing up the Myanmar Gems Museum!`, Theme.Danger)
		elseif kind == "heartRobbery" then
			UI.toast(`{info.by} is going for the Legends Heart!`, Theme.Danger)
		elseif kind == "grab" then
			UI.popup(if type(info.what) == "string" then info.what else "LOOT GRABBED", tonumber(info.amount) or 0, Theme.Money)
			Audio.cutUp(2, "CASH")
		elseif kind == "full" then
			UI.toast("Your bag is full: get to the drop-off", Theme.Warning)
		elseif kind == "vip" then
			if info.by ~= player.DisplayName then
				UI.toast(`{info.by} is now a {info.card} member`, Color3.fromRGB(200, 150, 255))
			end
		end
	end)
end

return LuxeClient
