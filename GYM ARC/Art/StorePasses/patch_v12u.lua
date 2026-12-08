-- patch v12u (8 Dec, worker store-design, founder review of v12t):
-- 1. NORTH STAR window over the Store: the stats panel gets an opaque body (the Store itself already closes through
--    Kit.TakeScreen on a real tap; the v12t shot opened LimitedShop from execute_luau = a separate module cache).
-- 2. ONE buy per window: the detail panel's Buy = a flat v3 Kit.Slab, its Gift = a Kit.GiftTile (wide = icon + word in a row);
--    Kit.SetButton drives a slab / gift tile like a kit button. The feature pass card shows only its price bar (green, no
--    "Buy" word, gift tile in the top corner like the grid cards).
-- 3. 844: a card's art shrinks so its baked title clears the label rows; perk lines that repeat the art's own words are gone.
-- Run in Edit (execute_luau). Each replacement must match exactly once.
local function rep(scr, old, new)
	local s = scr.Source
	local a, b = string.find(s, old, 1, true)
	assert(a, scr.Name .. ": not found: " .. old:sub(1, 80))
	assert(not string.find(s, old, b + 1, true), scr.Name .. ": twice: " .. old:sub(1, 80))
	scr.Source = s:sub(1, a - 1) .. new .. s:sub(b + 1)
end
local RS = game:GetService("ReplicatedStorage")
local Kit = RS.Shared.UI.Kit
local LS = RS.Shared.UI.LimitedShop
local SC = game:GetService("StarterPlayer").StarterPlayerScripts.StoreClient

-- Kit: SetButton drives slabs / gift tiles ---------------------------------------------------------------------------
rep(Kit, [[function Kit.SetButton(button, style: string?, text: string?)
	if style then Theme.SetButtonStyle(button, style) end]], [[local slabSet12 = setmetatable({}, { __mode = "k" }) -- (v12u) Kit.Slab -> its setText
local SLAB12_OF = { Go = "Green", Gold = "Gold", Disabled = "Grey", Quiet = "Grey", Red = "Red", Blue = "Blue", Green = "Green", Grey = "Grey" }
function Kit.SetButton(button, style: string?, text: string?)
	-- (v12u, founder: one Buy per window, in the v3 look) a flat slab / gift tile in a kit button's place: the same call
	local set12 = slabSet12[button]
	if set12 then
		if style then Kit.SetSlabStyle(button, SLAB12_OF[style] or "Green") end
		if text then
			local n = tonumber((string.gsub(text, ",", "")))
			if n then set12("Buy", n) else set12(text, nil) end
		end
		return
	end
	if button:GetAttribute("Gift12") then
		local w = button:FindFirstChild("Text")
		if text and w then w.Text = text end
		return
	end
	if style then Theme.SetButtonStyle(button, style) end]])
rep(Kit, [[	setText(opts.text or "", opts.robux)
	slab:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)]], [[	setText(opts.text or "", opts.robux)
	slabSet12[slab] = setText
	slab:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)]])
-- GiftTile: wide = gift + word in one row (the detail panel's owned "Send gift (2)")
rep(Kit, [[	local tile = New("ImageButton", props)
	New("UIGradient", { Name = "Face12",]], [[	local tile = New("ImageButton", props)
	tile:SetAttribute("Gift12", true)
	New("UIGradient", { Name = "Face12",]])
rep(Kit, [[		h = if sc > 0 then h / sc else h
		if h <= 0 then return end
		tile.SliceScale = math.max(0.01, h / 256)
		local wsz = math.floor(h * 0.22)]], [[		local w = if sc > 0 then tile.AbsoluteSize.X / sc else tile.AbsoluteSize.X
		h = if sc > 0 then h / sc else h
		if h <= 0 then return end
		tile.SliceScale = math.max(0.01, h / 256)
		if w > h * 1.6 and opts.text ~= "" then
			-- (v12u) wide: the gift and the word side by side, centred as one group
			word.Visible = true
			word.TextSize = math.max(11, math.floor(h * 0.42))
			ws.Thickness = math.max(1.2, word.TextSize * 0.11)
			local tsc = if h > 0 and tile.AbsoluteSize.Y > 0 then tile.AbsoluteSize.Y / h else 1
			local tw = word.TextBounds.X / math.max(tsc, 0.01)
			local is = math.floor(h * 0.62)
			local x0 = math.max(4, (w - (is + 6 + tw)) / 2)
			gicon.AnchorPoint, gicon.Position, gicon.Size = Vector2.new(0.5, 0.5), UDim2.fromOffset(x0 + is / 2, h / 2), UDim2.fromOffset(is, is)
			word.AnchorPoint, word.Position, word.Size = Vector2.new(0, 0.5), UDim2.fromOffset(x0 + is + 6, h / 2), UDim2.fromOffset(tw + 6, h * 0.7)
			word.TextXAlignment = Enum.TextXAlignment.Left
			return
		end
		word.AnchorPoint, word.Position, word.Size = Vector2.new(0.5, 1), UDim2.fromScale(0.5, 0.88), UDim2.fromScale(0.8, 0.26)
		word.TextXAlignment = Enum.TextXAlignment.Center
		local wsz = math.floor(h * 0.22)]])
rep(Kit, [[	tile:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	task.defer(size)
	local scale = New("UIScale", { Name = "PressScale", Parent = tile })
	local TS = game:GetService("TweenService")
	tile.MouseButton1Down:Connect(function() TS:Create(scale, TweenInfo.new(0.06), { Scale = 0.93 }):Play() end)]], [[	tile:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	word:GetPropertyChangedSignal("TextBounds"):Connect(function() task.defer(size) end)
	task.defer(size)
	local scale = New("UIScale", { Name = "PressScale", Parent = tile })
	local TS = game:GetService("TweenService")
	tile.MouseButton1Down:Connect(function() TS:Create(scale, TweenInfo.new(0.06), { Scale = 0.93 }):Play() end)]])

-- LimitedShop: an opaque stats body -------------------------------------------------------------------------------------
rep(LS, [[Name = "Stats", BackgroundColor3 = Color3.fromHex("#0C0D12"), BackgroundTransparency = 0.35]],
	[[Name = "Stats", BackgroundColor3 = Color3.fromHex("#0C0D12"), BackgroundTransparency = 0.04]])

-- StoreClient: the detail panel's Buy + Gift -----------------------------------------------------------------------------
rep(SC, [[local buy = Kit.Button("Go", "", { Name = "Buy", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), ZIndex = 4, Parent = hero },
	{ width = HERO_W - 20, height = 40, textSize = 21, icon = "robux", iconColor = Color3.new(1, 1, 1) })]],
	[[-- (v12u, founder: one Buy per window) the flat v3 slab; Kit.SetButton drives it like the old kit button
local buy = Kit.Slab("Green", { Name = "Buy", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.fromOffset(HERO_W - 20, 38),
	ZIndex = 4, Parent = hero }, { text = "Buy", robux = 0 })]])
rep(SC, [[	buy.Size = UDim2.fromOffset(if half then HALF_W else HERO_W - 20, 36)]], [[	buy.Size = UDim2.fromOffset(if half then HALF_W else HERO_W - 20, 38)]])
rep(SC, [[local giftBtn = Kit.Button("Gold", "Gift", { Name = "Gift", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -8), Visible = false, ZIndex = 4, Parent = hero },
		{ width = HALF_W, height = 36, textSize = 15, icon = "gift" })]],
	[[local giftBtn = Kit.GiftTile({ Name = "Gift", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -6), Size = UDim2.fromOffset(42, 42),
		Visible = false, ZIndex = 4, Parent = hero }, { text = "Gift" }) -- (v12u: the v3 gift tile beside the slab)]])
rep(SC, [[Kit.SetButton(giftBtn, "Gold", if credit > 0 then ("Send gift (" .. credit .. ")") else "Gift")]],
	[[Kit.SetButton(giftBtn, "Gold", if credit > 0 and owned(picked) then ("Send gift (" .. credit .. ")") else "Gift")]])
rep(SC, [[giftBtn.Size, giftBtn.AnchorPoint, giftBtn.Position = UDim2.fromOffset(HERO_W - 20, 36), Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -8)]],
	[[giftBtn.Size, giftBtn.AnchorPoint, giftBtn.Position = UDim2.fromOffset(HERO_W - 20, 40), Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -8)]])
rep(SC, [[giftBtn.Size, giftBtn.AnchorPoint, giftBtn.Position = UDim2.fromOffset(HALF_W, 36), Vector2.new(1, 1), UDim2.new(1, -10, 1, -8)
				buy.Size, buy.AnchorPoint, buy.Position = UDim2.fromOffset(HALF_W, 36), Vector2.new(0, 1), UDim2.new(0, 10, 1, -8)]],
	[[giftBtn.Size, giftBtn.AnchorPoint, giftBtn.Position = UDim2.fromOffset(42, 42), Vector2.new(1, 1), UDim2.new(1, -10, 1, -6)
				buy.Size, buy.AnchorPoint, buy.Position = UDim2.fromOffset(HERO_W - 20 - 48, 38), Vector2.new(0, 1), UDim2.new(0, 10, 1, -8)]])
rep(SC, [[Theme.Pulse(buy, function() return modal.isOpen() end)]], [[if not buy:GetAttribute("Style12") then Theme.Pulse(buy, function() return modal.isOpen() end) end -- (v12u: a slab has its own press scale)]])

-- StoreClient: the feature pass card = a price bar only; art clears the labels; no repeated words -------------------------
rep(SC, [[DoubleGains = "2X EXP", DoubleCoins = "2X COINS", AuraPack = "5 AURAS", AutoLift = "AUTO REPS",]],
	[[DoubleGains = "", DoubleCoins = "", AuraPack = "5 AURAS", AutoLift = "", -- (v12u: "" = the art already says it)]])
rep(SC, [[VIP = "+25% COINS", HolidayPass = "2X CANES",]], [[VIP = "+25% COINS", HolidayPass = "",]])
rep(SC, [[		local gs = if feature then slabH + 4 elseif short then 24 else math.max(26, math.floor(W * 0.19))]],
	[[		local gs = if feature then math.max(30, math.floor(W * 0.13)) elseif short then 24 else math.max(26, math.floor(W * 0.19))]])
rep(SC, [[		if feature then
			gift.AnchorPoint, gift.Position = Vector2.new(1, 1), UDim2.new(1, -5, 1, -5)
		else
			gift.AnchorPoint, gift.Position = Vector2.new(1, 0), UDim2.new(1, -5, 0, 5)
		end]], [[		gift.AnchorPoint, gift.Position = Vector2.new(1, 0), UDim2.new(1, -5, 0, 5) -- (v12u: the feature card too: one Buy, in the panel)]])
rep(SC, [[slab, setS = Kit.Slab(if feature then "Gold" else "Green", { Name = "Buy12p",]], [[slab, setS = Kit.Slab("Green", { Name = "Buy12p",]])
rep(SC, [[		local giftW = if feature and gift.Visible then gs + 3 else 0]], [[		local giftW = 0]])
rep(SC, [[			Kit.SetSlabStyle(slab, if feature then "Gold" else "Green")
			card.setBuy12p(if W < 118 and not feature then "" else "Buy", price)]], [[			Kit.SetSlabStyle(slab, "Green")
			card.setBuy12p("", price) -- (v12u: a price bar; the one "Buy" is the detail panel's)]])
rep(SC, [[		pi.Size, pi.Visible = UDim2.fromOffset(psz + 1, psz + 1), perk ~= ""]], [[		pi.Size, pi.Visible = UDim2.fromOffset(psz + 1, psz + 1), perk ~= ""
		if perk == "" then pl.Visible = false end]])
rep(SC, [[		y += psz + 3
		local nsz = if feature]], [[		if perk ~= "" then y += psz + 3 end
		-- (v12u, 844: the art's baked title sat under the perk line) the art fits the room above the label rows
		if not feature then
			local room = H - y - 10
			if room < artS then
				local s2 = math.max(28, room)
				local ay = 4 + s2 / 2
				clip.Art.Size, clip.Art.Position = UDim2.fromOffset(s2, s2), UDim2.new(0.5, 0, 0, ay)
				clip.Glow.Size, clip.Glow.Position = UDim2.fromOffset(s2 * 1.55, s2 * 1.55), UDim2.new(0.5, 0, 0, ay)
			end
		end
		local nsz = if feature]])

for _, m in ipairs({ Kit, LS }) do
	local f, e = loadstring(m.Source)
	assert(f, m.Name .. " compile: " .. tostring(e))
end
local f, e = loadstring(SC.Source)
assert(f, "StoreClient compile: " .. tostring(e))
return "v12u applied"
