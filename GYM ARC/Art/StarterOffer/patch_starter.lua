-- Starter Pack HUD card "Premium Iron Arcade" patch (7 Dec 2026, store-design worker). Run in Edit via execute_luau.
local SES = game:GetService("ScriptEditorService")
local scr = game.StarterPlayer.StarterPlayerScripts.StarterPackClient
local src = scr.Source
local function rep(old, new)
	local a, b = string.find(src, old, 1, true)
	assert(a, "not found: " .. old:sub(1, 70))
	assert(not string.find(src, old, b + 1, true), "not unique: " .. old:sub(1, 70))
	src = src:sub(1, a - 1) .. new .. src:sub(b + 1)
end

rep([==[local pulse = New("UIScale", { Parent = sticky })]==], [==[-- (7 Dec, store-design worker; owner on the glass card: "starter pack is even worse now. u need to study about those
-- details". Study: GYM ARC/2026-12-07 GYM ARC - Offer and store design study.md; target: Research/offer_design_2026-12-07/
-- targets/starter_target_chatgpt.png) An OFFER is not an info card: calm glass suits NEXT BOSS, not a sale. The card is
-- dark steel like the Store ("Premium Iron Arcade"); the product is the hero (the roll token, coins and shakes, about half
-- the card, on a gold backlight with slow rays, breaking the top edge); STARTER / PACK in big caps; a flat ONE-TIME
-- ribbon (true: it can be bought once; no timer, no "sale"); what's inside as four tiles, each a picture + a big number +
-- a word (4 ROLLS, 60K COINS, 3 SHAKES, 30 MIN 2X EXP); the kit's green buy button with the Robux icon and the real price.
local IRON_ART = { cluster = "rbxassetid://94147981303953", roll = "rbxassetid://78298683117941", coins = "rbxassetid://75886322300650",
	shakes = "rbxassetid://138104144589612", exp = "rbxassetid://93279804122752", rays = "rbxassetid://100331900688423", glow = "rbxassetid://124004657230547" }
local IRON_W, IRON_H = 176, 132
sticky.Size = UDim2.fromOffset(IRON_W, IRON_H)
for _, piece in ipairs({ stickyTitle, glassHead, inside, stickyBuy }) do piece.Visible = false end
local steel = New("Frame", { Name = "Steel", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.04, Size = UDim2.fromScale(1, 1), ZIndex = -2, Parent = sticky }, {
	New("UICorner", { CornerRadius = UDim.new(0, 8) }),
	New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#242C36"), Color3.fromHex("#101319")) }),
})
steel:SetAttribute("Glass", false)
local steelRim = New("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = steel })
New("UIGradient", { Rotation = 35, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromHex("#8395AB")), ColorSequenceKeypoint.new(0.62, Color3.fromHex("#8395AB")),
	ColorSequenceKeypoint.new(0.8, Color3.fromHex("#FFC342")), ColorSequenceKeypoint.new(1, Color3.fromHex("#FFC342")) }), Parent = steelRim })
New("Frame", { Name = "InnerEdge", BackgroundTransparency = 1, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4), ZIndex = -2, Parent = sticky }, {
	New("UICorner", { CornerRadius = UDim.new(0, 6) }),
	New("UIStroke", { Color = Color3.fromHex("#C4D4E6"), Transparency = 0.86, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
}):SetAttribute("Glass", false)
-- the product on its light (rays turn slowly; the art bobs 2 px)
local PRODUCT_C = UDim2.fromOffset(IRON_W - 50, 18)
local ironRays = New("ImageLabel", { Name = "ProductRays", BackgroundTransparency = 1, Image = IRON_ART.rays, ImageColor3 = Color3.fromHex("#FFAD24"), ImageTransparency = 0.45,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = PRODUCT_C, Size = UDim2.fromOffset(150, 150), ZIndex = 1, Parent = sticky })
local ironGlow = New("ImageLabel", { Name = "ProductGlow", BackgroundTransparency = 1, Image = IRON_ART.glow, ImageColor3 = Color3.fromHex("#FFAD24"), ImageTransparency = 0.2,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = PRODUCT_C, Size = UDim2.fromOffset(112, 92), ZIndex = 1, Parent = sticky })
local ironProduct = New("ImageLabel", { Name = "Product", BackgroundTransparency = 1, Image = IRON_ART.cluster, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = PRODUCT_C, Size = UDim2.fromOffset(96, 72), ZIndex = 7, Parent = sticky })
-- ONE-TIME: a flat red ribbon over the top-left edge
local oneTime = New("Frame", { Name = "OneTime", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(8, 0), Size = UDim2.fromOffset(0, 16), AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 8, Parent = sticky }, {
	New("UICorner", { CornerRadius = UDim.new(0, 4) }),
	New("UIStroke", { Color = Color3.fromHex("#FFC342"), Thickness = 1.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#D0412F"), Color3.fromHex("#A52920")) }),
	New("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }),
})
oneTime:SetAttribute("Glass", false)
local oneTimeText = Kit.Text({ Name = "Text", Text = "ONE-TIME", Font = "Chunky", TextSize = 9, TextColor3 = Color3.new(1, 1, 1), Size = UDim2.new(0, 0, 1, 0),
	AutomaticSize = Enum.AutomaticSize.X, ZIndex = 9, Parent = oneTime })
oneTimeText:SetAttribute("KeepColor", true)
oneTimeText:SetAttribute("AllowSmall", true)
-- STARTER (white) over PACK (gold)
local ironTop = Kit.Text({ Name = "IronTitleTop", Text = "STARTER", Font = "Chunky", TextSize = 16, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(9, 12), Size = UDim2.fromOffset(84, 18), ZIndex = 4, Parent = sticky })
ironTop:SetAttribute("KeepColor", true)
Kit.Fit(ironTop, 16, 10)
local ironPack = Kit.Text({ Name = "IronTitlePack", Text = "PACK", Font = "Chunky", TextSize = 22, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(9, 29), Size = UDim2.fromOffset(84, 24), ZIndex = 4, Parent = sticky })
Kit.GoldText(ironPack)
-- what's inside: four tiles (picture, big number, word)
local TILE_GAP = 3
local TILE_W = (IRON_W - 12 - 3 * TILE_GAP) / 4
local tilesRow = New("Frame", { Name = "Contents", BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 58), Size = UDim2.new(1, -12, 0, 40), ZIndex = 3, Parent = sticky })
local function contentTile(i: number, image: string)
	local t = New("Frame", { Name = "Tile" .. i, Position = UDim2.fromOffset((i - 1) * (TILE_W + TILE_GAP), 0), Size = UDim2.fromOffset(TILE_W, 40),
		BackgroundColor3 = Color3.fromHex("#171C24"), BackgroundTransparency = 0.08, ZIndex = 3, Parent = tilesRow }, {
		New("UICorner", { CornerRadius = UDim.new(0, 5) }),
		New("UIStroke", { Color = Color3.fromHex("#394451"), Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	t:SetAttribute("Glass", false)
	local pic = New("ImageLabel", { Name = "Pic", BackgroundTransparency = 1, Image = image, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, -5), Size = UDim2.fromOffset(25, 25), ZIndex = 4, Parent = t })
	local num = Kit.Text({ Name = "Num", Text = "", Font = "Number", TextSize = 13, TextColor3 = Color3.new(1, 1, 1), Position = UDim2.fromOffset(0, 19),
		Size = UDim2.new(1, 0, 0, 12), ZIndex = 5, Parent = t })
	num:SetAttribute("KeepColor", true)
	num:SetAttribute("AllowSmall", true)
	Kit.Fit(num, 13, 8)
	local word = Kit.Text({ Name = "Word", Text = "", Font = "Chunky", TextSize = 8, TextColor3 = Color3.fromHex("#C9D3E0"), Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(1, 0, 0, 9), ZIndex = 5, Parent = t })
	word:SetAttribute("KeepColor", true)
	word:SetAttribute("AllowSmall", true)
	Kit.Fit(word, 8, 6)
	return { pic = pic, num = num, word = word }
end
local ironTiles = { contentTile(1, IRON_ART.roll), contentTile(2, IRON_ART.coins), contentTile(3, IRON_ART.shakes), contentTile(4, IRON_ART.exp) }
ironTiles[4].word.TextColor3 = Color3.fromHex("#FFC342")
-- the buy button: the kit's green button, the Robux icon and the real price
local ironBuy = Kit.Button("Go", "", { Name = "BuyIron", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(1, -12, 0, 26), ZIndex = 4, Parent = sticky },
	{ width = 1, height = 26, textSize = 16, icon = "robux", iconColor = Color3.new(1, 1, 1) })
ironBuy.Activated:Connect(openSticky)
do
	local glassFillOld = glassFill
	glassFill = function(mode: string)
		pcall(glassFillOld, mode)
		local data = ClientData.Get() or {}
		local premium = mode == "Premium"
		local rolls = if premium then (PREM.TrainerRolls or 0) else (PACK.TrainerRolls or 0)
		local fb = Monetization.FirstBuyBonus
		if fb and not Monetization.HasPaid(data) and not Monetization.Restricted() then rolls += fb.TrainerRolls end -- (the first-buy bonus is real: said)
		local coins = if premium then Monetization.PremiumCoins(player:GetAttribute("CoinRate")) else Monetization.StarterCoins(data.growthSpurts, player:GetAttribute("CoinRate"))
		ironTop.Text = if premium then "PREMIUM" else "STARTER"
		ironTiles[1].num.Text, ironTiles[1].word.Text = tostring(rolls), "ROLLS"
		ironTiles[2].num.Text, ironTiles[2].word.Text = Kit.Short(coins), "COINS"
		ironTiles[3].num.Text, ironTiles[3].word.Text = tostring(if premium then PREM.Shakes else PACK.Shakes), "SHAKES"
		ironTiles[4].num.Text, ironTiles[4].word.Text = if premium then "1 HOUR" else "30 MIN", "2X EXP"
		ironProduct.Image = if premium then "" else IRON_ART.cluster
		stickyArt.Visible = premium -- (the Premium Pack keeps its own picture, in the product's place)
		if premium then
			stickyArt.Position, stickyArt.Size = UDim2.fromOffset(IRON_W - 86, -18), UDim2.fromOffset(72, 72)
		end
		ironRays.ImageColor3 = if premium then VIOLET else Color3.fromHex("#FFAD24")
		ironGlow.ImageColor3 = if premium then VIOLET else Color3.fromHex("#FFAD24")
		local ok, _, price = pcall(priceOf, mode)
		local icon = ironBuy:FindFirstChildWhichIsA("ImageLabel")
		if ok and type(price) == "number" then
			Kit.SetButton(ironBuy, "Go", Kit.Format(price))
			if icon then icon.Visible = true end
		else
			Kit.SetButton(ironBuy, "Go", "See deal")
			if icon then icon.Visible = false end
		end
	end
end
task.spawn(function()
	local t0 = os.clock()
	while true do
		RunService.RenderStepped:Wait()
		if stickyGui.Enabled and not (Theme.ReducedMotion and Theme.ReducedMotion()) then
			local t = os.clock() - t0
			ironRays.Rotation = (t * 8) % 360
			ironProduct.Position = UDim2.new(0, PRODUCT_C.X.Offset, 0, PRODUCT_C.Y.Offset + 2 * math.sin(t * 1.8))
			if stickyArt.Visible then stickyArt.Position = UDim2.fromOffset(IRON_W - 86, -18 + 2 * math.sin(t * 1.8)) end
		end
	end
end)
local pulse = New("UIScale", { Parent = sticky })]==])

-- the old glass loop moved the art to the glass card's corner every frame: only for the Premium picture now (handled above)
rep([==[		if stickyGui.Enabled and not calmG then
			stickyArt.Position = UDim2.fromOffset(GLASS_W - 62, -16 + 2.5 * math.sin((os.clock() - t0) * 2.2))
		end]==], [==[		-- (7 Dec, store-design: the steel card's own loop moves the pictures now)]==])

local fn, err = loadstring(src)
assert(fn, "compile: " .. tostring(err))
SES:UpdateSourceAsync(scr, function() return src end)
return "ok " .. #src
