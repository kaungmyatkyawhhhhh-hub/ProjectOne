-- GiftPicker (owner, 7 Dec: "GIFT option for every gamepass and product ingame so that people can gift each other"):
-- ONE kit window for every GIFT button (Store, Pump Shop, Christmas shop). THE ENTRY POINT: GiftPicker.OpenItem(itemKey, opts)
--   itemKey = a Config.Monetization pass / product key, a Store aura key "Aura_<id>" or a Limiteds key ("NorthStar");
--   GiftPicker.CanItem(itemKey) says whether to show a Gift button. Low level: GiftPicker.Open(kind, key, opts),
--   kind = "pass" | "product". opts.back = called when it closes without a send (the window that opened it opens again),
--   opts.choices = { { kind, key, label, width } } = a row of chips to pick WHICH item (pack sizes: x1 / x5, cane packs,
--   the Holiday Pass), the first giftable one picked.
-- It lists the players in this server (headshot, display name, @name). The SERVER says who can get it ("GiftCheck" ->
-- "GiftTargets"): one-time items they already have show OWNED and can't be picked. GIFT -> "GiftSend"; the server checks
-- everything again, keeps the pick and opens the Roblox prompt (PassSocialService). Rows = the Store's gift sheet rows.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Kit = require(Shared.UI.Kit)
local Theme = require(Shared.UI.Theme)
local Pieces = require(Shared.UI.Pieces)
local Monetization = require(Shared.Config.Monetization)
local okAudio, Audio = pcall(require, Shared.Audio)
local New = Theme.New
local Colors = Theme.Colors
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local player = Players.LocalPlayer
local IS_STUDIO = game:GetService("RunService"):IsStudio()
local GiftPicker = {}

local W, H = 440, 300
local modal, list, sub, emptyText, emptyIcon, chipRow
local current -- { kind, key, back, sent, states, choices }
-- (founder, 7 Dec) ONE prompt per explicit tap: a GIFT press needs a real input (mouse, touch, gamepad, key) and locks every
-- GIFT button for 2 s; the server also refuses a 2nd gift prompt while one is open (PassSocialService)
local lastSendAt = -math.huge
local SEND_GAP = 2

local WHY = { owned = "OWNED", loading = "LOADING", restricted = "CAN'T", gone = "LEFT" }

local function click() if okAudio and Audio.PlayUI then pcall(Audio.PlayUI, "Click") end end

local function itemOf(kind, key)
	return if kind == "pass" then Monetization.PassByKey[key] else Monetization.ProductByKey[key]
end

local function build()
	modal = Kit.Modal({ name = "GiftPicker", title = "Gift", icon = "gift", width = W, height = H, displayOrder = 40 })
	sub = Kit.Text({ Name = "Sub", Text = "", Font = "Strong", TextSize = 13, TextColor3 = Color3.fromHex("#C7D5EA"), TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(4, 0), Size = UDim2.new(1, -8, 0, 18), Parent = modal.body })
	sub:SetAttribute("KeepColor", true)
	Kit.Fit(sub, 13, 10)
	chipRow = New("Frame", { Name = "Choices", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 34), Visible = false, Parent = modal.body }, {
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center }),
	})
	list = New("ScrollingFrame", { Name = "List", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 1, -24),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollBarImageColor3 = Colors.Muted, Parent = modal.body }, {
		New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		New("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 6) }),
	})
	emptyIcon = Pieces.Icon("gift", nil, { Name = "EmptyIcon", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0.5, 10), Size = UDim2.fromOffset(72, 72),
		Visible = false, Parent = modal.body })
	emptyText = Kit.Text({ Name = "Empty", Text = "Nobody else is in this server yet.\nGifts go to players in your server.", Font = "Strong", TextSize = 14, TextColor3 = Color3.fromHex("#C7D5EA"),
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, 18), Size = UDim2.new(1, -30, 0, 40), Visible = false, Parent = modal.body })
	emptyText:SetAttribute("KeepColor", true)
	modal.gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if modal.gui.Enabled or not current then return end
		local was = current
		current = nil
		if not was.sent and was.back then task.defer(was.back) end
	end)
end

-- a Studio fake row's state (a plain table); a real Player has no such field (reading one errors)
local function fakeOf(p): string?
	return if typeof(p) == "table" then p.fake else nil
end

local function fill()
	if not current or not list then return end
	for _, child in ipairs(list:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
	local others = {}
	for _, p in ipairs(Players:GetPlayers()) do if p ~= player then table.insert(others, p) end end
	-- Studio only: Workspace TestGiftFakeRows = true adds two fake rows (one giftable, one OWNED) to check the row layout
	if IS_STUDIO and workspace:GetAttribute("TestGiftFakeRows") == true then
		table.insert(others, { UserId = 1, Name = "Roblox", DisplayName = "Roblox", fake = "ok" })
		table.insert(others, { UserId = 156, Name = "builderman", DisplayName = "Builderman", fake = "owned" })
	end
	-- (founder, 7 Dec) giftable players first, then still checking, OWNED / can't last; A-Z inside each group
	local function rank(p)
		local s = fakeOf(p) or current.states and current.states[tostring(p.UserId)] or "wait"
		return if s == "ok" then 0 elseif s == "wait" or s == "loading" then 1 else 2
	end
	table.sort(others, function(a, b)
		local ra, rb = rank(a), rank(b)
		if ra ~= rb then return ra < rb end
		return a.DisplayName:lower() < b.DisplayName:lower()
	end)
	emptyText.Visible = #others == 0
	emptyIcon.Visible = #others == 0
	for i, p in ipairs(others) do
		local state = fakeOf(p) or current.states and current.states[tostring(p.UserId)] or "wait"
		local can = state == "ok"
		local row = New("Frame", { Name = p.Name, LayoutOrder = i, BackgroundColor3 = Color3.fromHex("#0C0E12"), BackgroundTransparency = 0.2, Size = UDim2.new(1, 0, 0, 48) }, {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			New("UIStroke", { Color = Color3.fromHex("#B8C4D4"), Transparency = 0.85, Thickness = 1 }),
		})
		local face = New("ImageLabel", { Name = "Face", BackgroundColor3 = Color3.fromHex("#2A3140"), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0),
			Size = UDim2.fromOffset(38, 38), Parent = row }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		task.spawn(function()
			local ok, image = pcall(function() return Players:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150) end)
			if ok then face.Image = image end
		end)
		Kit.Text({ Name = "Name", Text = p.DisplayName, Font = "Chunky", TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(52, 6),
			Size = UDim2.new(1, -160, 0, 18), Parent = row })
		Kit.Text({ Name = "User", Text = "@" .. p.Name, Font = "Strong", TextSize = 11, TextColor3 = Color3.fromHex("#9AA7BA"), TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(52, 26), Size = UDim2.new(1, -160, 0, 14), Parent = row }):SetAttribute("KeepColor", true)
		local label = if can then "Gift" elseif state == "wait" then "..." else (WHY[state] or "CAN'T")
		local send = Kit.Button(if can then "Go" else "Disabled", label, { Name = "Send", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Parent = row },
			{ width = 96, height = 34, textSize = 14, icon = if can then "gift" else nil })
		if can then
			send.Activated:Connect(function(input)
				if not current or current.sent then return end
				if typeof(input) ~= "Instance" or not input:IsA("InputObject") then return end -- (only a direct press)
				if os.clock() - lastSendAt < SEND_GAP then return end
				lastSendAt = os.clock()
				click()
				current.sent = true
				Remotes.PlayerAction:FireServer("ShopEvent", { event = "StorePrompt" })
				Remotes.PlayerAction:FireServer("GiftSend", { kind = current.kind, key = current.key, to = p.UserId })
				modal.close()
			end)
		end
		row.Parent = list
	end
end

local select
-- the WHICH-item chips (pack sizes): the picked one is Gold, the others Quiet
local function drawChips(choices)
	for _, child in ipairs(chipRow:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
	local shown = 0
	for i, c in ipairs(choices or {}) do
		if Monetization.Giftable(c.kind, c.key) then
			shown += 1
			local on = current and current.kind == c.kind and current.key == c.key
			local chip = Kit.Button(if on then "Gold" else "Quiet", c.label or c.key, { Name = c.key, LayoutOrder = i, Parent = chipRow },
				{ height = 30, width = c.width or 96, textSize = 13 })
			chip.Activated:Connect(function()
				if current and not (current.kind == c.kind and current.key == c.key) then click() select(c.kind, c.key) end
			end)
		end
	end
	local on = shown > 1
	chipRow.Visible = on
	list.Position = UDim2.fromOffset(0, if on then 62 else 24)
	list.Size = UDim2.new(1, 0, 1, if on then -62 else -24)
end

-- point the open picker at another item (a chip)
select = function(kind: string, key: string)
	if not current then return end
	current.kind, current.key, current.states = kind, key, {}
	local item = itemOf(kind, key)
	modal.setTitle("Gift " .. (item and item.name or ""))
	local credit = if kind == "pass" then (tonumber(player:GetAttribute("GiftCredit_" .. key)) or 0) else 0
	sub.Text = if credit > 0 then (credit .. " gift ready to send: it's already paid")
		elseif kind == "pass" then "Pick who gets it. It's theirs forever."
		else "Pick who gets it. You pay, they get it."
	drawChips(current.choices)
	fill()
	Remotes.PlayerAction:FireServer("GiftCheck", { kind = kind, key = key })
end

-- open the picker for one item (kind "pass" | "product")
function GiftPicker.Open(kind: string, key: string, opts)
	if not Monetization.Giftable(kind, key) and opts and opts.choices then
		for _, c in ipairs(opts.choices) do
			if Monetization.Giftable(c.kind, c.key) then kind, key = c.kind, c.key break end
		end
	end
	if not Monetization.Giftable(kind, key) then return false end
	if not modal then build() end
	current = { kind = kind, key = key, back = opts and opts.back, states = {}, choices = opts and opts.choices }
	select(kind, key)
	-- (7 Dec founder review: a stats panel showed through) only the picker on screen: side panels shut (UIBus CoverGuis
	-- hides the Stats labels / GO TRAIN), and a darker scrim than a normal window
	pcall(function() require(Shared.UI.UIBus).CloseAllPanels() end)
	modal.open()
	local backdrop = modal.gui:FindFirstChild("Backdrop")
	if backdrop then task.defer(function() Theme.Tween(backdrop, { BackgroundTransparency = 0.25 }, 0.25) end) end
	return true
end
-- an item key -> ("pass" | "product", key): a Config.Monetization pass or product key, a Limiteds key, or a Store aura key
-- "Aura_<id>" (its pass, or its LIMITED product). nil = not giftable.
function GiftPicker.Resolve(itemKey: string): (string?, string?)
	if type(itemKey) ~= "string" then return nil end
	if Monetization.PassByKey[itemKey] then return if Monetization.Giftable("pass", itemKey) then "pass" else nil, itemKey end
	local Limiteds = require(Shared.Config.Limiteds)
	-- (founder, 7 Dec) a limited is giftable only while it is ON sale with stock left: never a prompt for a sold-out one
	local function limitedOn(lim): boolean
		return lim ~= nil and ReplicatedStorage:GetAttribute(Limiteds.Attr(lim.key, "State")) == "on"
	end
	local product = Monetization.ProductByKey[itemKey]
	if product then
		local ok = Monetization.Giftable("product", itemKey) and (not product.limited or limitedOn(Limiteds.ByKey[product.limited]))
		return if ok then "product" else nil, itemKey
	end
	local limited = Limiteds.ByKey[itemKey] -- (a Limiteds key, e.g. "NorthStar")
	if limited then return if limitedOn(limited) and Monetization.Giftable("product", limited.product) then "product" else nil, limited.product end
	local auraId = string.match(itemKey, "^Aura_(.+)$")
	local aura = auraId and require(Shared.Config.Auras).ById[auraId]
	local unlock = aura and aura.unlock or {}
	if unlock.type == "pass" and Monetization.Giftable("pass", unlock.pass) then return "pass", unlock.pass end
	if unlock.type == "limited" then
		local lim = Limiteds.ByKey[unlock.key]
		if lim and limitedOn(lim) and Monetization.Giftable("product", lim.product) then return "product", lim.product end
	end
	return nil
end
-- THE ENTRY POINT for every Gift button (opts.back / opts.choices as in Open)
function GiftPicker.OpenItem(itemKey: string, opts): boolean
	local kind, key = GiftPicker.Resolve(itemKey)
	if not kind then return false end
	return GiftPicker.Open(kind, key, opts)
end
function GiftPicker.CanItem(itemKey: string): boolean
	return (GiftPicker.Resolve(itemKey)) ~= nil
end
function GiftPicker.Can(kind: string, key: string): boolean
	return Monetization.Giftable(kind, key)
end

Remotes.PlayerEvent.OnClientEvent:Connect(function(kind, info)
	if kind ~= "GiftTargets" or not current or type(info) ~= "table" then return end
	if info.kind ~= current.kind or info.key ~= current.key then return end
	current.states = type(info.list) == "table" and info.list or {}
	fill()
end)
local function onPeople()
	if current and modal and modal.isOpen() then
		Remotes.PlayerAction:FireServer("GiftCheck", { kind = current.kind, key = current.key })
		task.defer(fill)
	end
end
Players.PlayerAdded:Connect(onPeople)
Players.PlayerRemoving:Connect(onPeople)

return GiftPicker
