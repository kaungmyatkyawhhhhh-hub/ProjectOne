-- Store "Premium Iron Arcade" patch (7 Dec 2026, store-design worker). Run in Edit via execute_luau.
local SES = game:GetService("ScriptEditorService")
local scr = game.StarterPlayer.StarterPlayerScripts.StoreClient
local src = scr.Source
local function rep(old, new)
	local a, b = string.find(src, old, 1, true)
	assert(a, "not found: " .. old:sub(1, 70))
	assert(not string.find(src, old, b + 1, true), "not unique: " .. old:sub(1, 70))
	src = src:sub(1, a - 1) .. new .. src:sub(b + 1)
end

-- 1. constants (before any card or hero code)
rep("local GAP = 10\n", [==[local GAP = 10
-- (7 Dec, store-design worker; owner: "it still dont look tempting ... u need to study about those details". Study:
-- GYM ARC/2026-12-07 GYM ARC - Offer and store design study.md; target: Research/offer_design_2026-12-07/targets/
-- store_target_chatgpt.png) "Premium Iron Arcade": every card is the same dark steel; its colour is only the light behind
-- the icon and a dimmed rim (the picked card: the full rim + soft rays). The icon is the biggest thing (~57% of the card)
-- and pokes out of the top edge; the name and benefit sit UNDER it; badges are flat ribbons on the top edge (never tilted,
-- never over the art); the price is the kit's green Robux button. The hero is a lit showroom stage.
local LIGHT = { rays = "rbxassetid://100331900688423", glow = "rbxassetid://124004657230547", pedestal = "rbxassetid://93037653070972" }
local RIM = {
	DoubleGains = { "#3DAFFF", "#007BFF" }, DoubleCoins = { "#72D97D", "#249D45" }, VIP = { "#FFD66B", "#D99A16" }, AuraPack = { "#C879FF", "#842DE0" },
	AutoLift = { "#FF6357", "#E52B22" }, HolidayPass = { "#91DBFF", "#2388BD" }, ExtraTrainer = { "#FFB765", "#C97A23" }, ExtraTrainer2 = { "#E6BA60", "#BA801C" },
}
local STEEL_TOP, STEEL_BOTTOM = Color3.fromHex("#222832"), Color3.fromHex("#101217")
local STAGE_GOLD = Color3.fromHex("#FFB42D")
-- a flat ribbon tab (badges): small corners, a rim, a top-lit face, heavy caps
local function ribbon(parent: Instance, text: string, face: Color3, rim: Color3, ink: Color3, z: number)
	local r = Theme.New("Frame", { Name = "Ribbon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = z, Parent = parent }, {
		Theme.New("UICorner", { CornerRadius = UDim.new(0, 4) }),
		Theme.New("UIStroke", { Color = rim, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		Theme.New("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }),
		Theme.New("UIGradient", { Rotation = 90, Color = ColorSequence.new(face:Lerp(Color3.new(1, 1, 1), 0.16), face:Lerp(Color3.new(0, 0, 0), 0.22)) }),
	})
	r:SetAttribute("Glass", false)
	local t = Kit.Text({ Name = "Text", Text = text, Font = "Chunky", TextSize = 11, TextColor3 = ink, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = z + 1, Parent = r })
	t:SetAttribute("KeepColor", true)
	return r, t
end
]==])

-- 2. hero: the showroom stage behind the art (spotlight rays, a gold backlight, a steel pedestal with a gold rim)
rep([==[local heroArt = New("ImageLabel", { Name = "Art",]==], [==[local heroStage = New("Frame", { Name = "Stage", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = hero })
local heroRays = New("ImageLabel", { Name = "Rays", BackgroundTransparency = 1, Image = LIGHT.rays, ImageColor3 = STAGE_GOLD, ImageTransparency = 0.5, AnchorPoint = Vector2.new(0.5, 0.5),
	ZIndex = 2, Parent = heroStage })
local heroBack = New("ImageLabel", { Name = "Backlight", BackgroundTransparency = 1, Image = LIGHT.glow, ImageColor3 = STAGE_GOLD, ImageTransparency = 0.3, AnchorPoint = Vector2.new(0.5, 0.5),
	ZIndex = 2, Parent = heroStage })
local heroPedestal = New("ImageLabel", { Name = "Pedestal", BackgroundTransparency = 1, Image = LIGHT.pedestal, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5),
	ZIndex = 2, Parent = heroStage })
local heroArt = New("ImageLabel", { Name = "Art",]==])

-- 3. hero badges: flat ribbons inside the top edge (BEST SELLER left, 1ST BUY right), not a pill under the art / a tilted sticker
rep([==[Kit.Text({ Name = "Text", Text = "BEST SELLER", Font = "Chunky", TextSize = 10, TextColor3 = Colors.Ink, Stroke = false, Size = UDim2.new(0, 0, 1, 0),
	AutomaticSize = Enum.AutomaticSize.X, ZIndex = 5, Parent = bestTag })]==], [==[Kit.Text({ Name = "Text", Text = "BEST SELLER", Font = "Chunky", TextSize = 10, TextColor3 = Colors.Ink, Stroke = false, Size = UDim2.new(0, 0, 1, 0),
	AutomaticSize = Enum.AutomaticSize.X, ZIndex = 5, Parent = bestTag })
do -- (7 Dec, store-design) a dark-gold ribbon in the top-left corner
	bestTag.AnchorPoint, bestTag.Position, bestTag.Size = Vector2.new(0, 0), UDim2.fromOffset(8, 8), UDim2.fromOffset(0, 18)
	bestTag.BackgroundColor3 = Color3.fromHex("#33240D")
	bestTag:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 4)
	New("UIStroke", { Color = Color3.fromHex("#E9AC32"), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = bestTag })
	local words = bestTag:FindFirstChild("Text")
	words.TextColor3 = Color3.fromHex("#FFD76A")
	words:SetAttribute("KeepColor", true)
end]==])
rep([==[	Size = UDim2.fromOffset(64, 44), Rotation = 8, BackgroundColor3 = Color3.fromHex("#B8860B"), ZIndex = 6, Visible = false, Parent = hero }, {
	New("UICorner", { CornerRadius = UDim.new(0, 9) }),
})]==], [==[	Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, Rotation = 0, BackgroundColor3 = Color3.fromHex("#651511"), ZIndex = 6, Visible = false, Parent = hero }, {
	New("UICorner", { CornerRadius = UDim.new(0, 4) }),
	New("UIStroke", { Color = Color3.fromHex("#FF785B"), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
})
seal.Position = UDim2.new(1, -8, 0, 8) -- (7 Dec, store-design: a flat red ribbon in the top-right corner, not a tilted sticker)]==])
rep([==[local sealFace = New("Frame", { Name = "Face", Size = UDim2.new(1, 0, 1, -3), BackgroundColor3 = Color3.fromHex("#FFCA42"), ZIndex = 6, Parent = seal }, {
	New("UICorner", { CornerRadius = UDim.new(0, 9) }),
	New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#FFE08A"), Color3.fromHex("#FFC21F")) }),
})]==], [==[local sealFace = New("Frame", { Name = "Face", Size = UDim2.new(0, 0, 1, -2), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromHex("#A52920"), ZIndex = 6, Parent = seal }, {
	New("UICorner", { CornerRadius = UDim.new(0, 4) }),
	New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#C8402F"), Color3.fromHex("#A52920")) }),
	New("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }),
})]==])
rep([==[local sealTop = Kit.Text({ Name = "Top", Text = "1ST BUY", Font = "Chunky", TextSize = 10, TextColor3 = Colors.Ink, Stroke = false,
	Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 12), ZIndex = 7, Parent = sealFace })]==], [==[local sealTop = Kit.Text({ Name = "Top", Text = "1ST BUY", Font = "Chunky", TextSize = 10, TextColor3 = Colors.Ink, Stroke = false,
	Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 12), ZIndex = 7, Visible = false, Parent = sealFace })]==])
rep([==[local sealBig = Kit.Text({ Name = "Big", Text = "+2 ROLLS", Font = "Chunky", TextSize = 13, TextColor3 = Colors.Ink, Stroke = false,
	Position = UDim2.fromOffset(0, 17), Size = UDim2.new(1, 0, 0, 18), ZIndex = 7, Parent = sealFace })
sealBig:SetAttribute("KeepColor", true)
Kit.Fit(sealBig, 13, 9)]==], [==[local sealBig = Kit.Text({ Name = "Big", Text = "1ST BUY +2 ROLLS", Font = "Chunky", TextSize = 10, TextColor3 = Color3.new(1, 1, 1), Stroke = false,
	Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 7, Parent = sealFace })
sealBig:SetAttribute("KeepColor", true)]==])
rep([==[if show then sealBig.Text = if Monetization.Restricted() then ("+" .. FB.RestrictedCount .. " GAINS") else ("+" .. FB.TrainerRolls .. " ROLLS") end]==],
	[==[if show then sealBig.Text = "1ST BUY " .. (if Monetization.Restricted() then ("+" .. FB.RestrictedCount .. " GAINS") else ("+" .. FB.TrainerRolls .. " ROLLS")) end]==])

-- 4. hero perks: the hook in gold, then three rows, each with a green check (passes); other items keep their text block
rep([==[-- the buy button: the red CTA with the Robux icon and the price; owned: the slim gold OWNED pill]==], [==[local heroPerks = New("Frame", { Name = "Perks", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.new(1, -20, 0, 76), Visible = false, ZIndex = 4, Parent = hero }, {
	New("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }),
})
local perkHook = Kit.Text({ Name = "Hook", LayoutOrder = 0, Text = "", Font = "Chunky", TextSize = 13, TextColor3 = Color3.fromHex("#FFC83D"), TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.new(1, 0, 0, 16), ZIndex = 4, Parent = heroPerks })
perkHook:SetAttribute("KeepColor", true)
Kit.Fit(perkHook, 13, 9)
local perkRows = {}
for i = 1, 3 do
	local row = New("Frame", { Name = "Row" .. i, LayoutOrder = i, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 17), ZIndex = 4, Parent = heroPerks })
	local box = New("Frame", { Name = "Check", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(15, 15), BackgroundColor3 = Color3.fromHex("#2FA52A"),
		ZIndex = 5, Parent = row }, {
		New("UICorner", { CornerRadius = UDim.new(0, 4) }),
		New("UIStroke", { Color = Color3.fromHex("#104B18"), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#58D63C"), Color3.fromHex("#279A21")) }),
	})
	local tick = Pieces.Icon("check", Color3.new(1, 1, 1), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(11, 11), ZIndex = 6, Parent = box })
	tick:SetAttribute("KeepColor", true)
	local words = Kit.Text({ Name = "Words", Text = "", Font = "Strong", TextSize = 12, TextColor3 = Color3.fromHex("#E6ECF5"), TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(21, 0), Size = UDim2.new(1, -21, 1, 0), ZIndex = 5, Parent = row })
	words:SetAttribute("KeepColor", true)
	words:SetAttribute("AllowSmall", true)
	Kit.Fit(words, 12, 9)
	perkRows[i] = words
end
-- the buy button: the red CTA with the Robux icon and the price; owned: the slim gold OWNED pill]==])

-- 5. layoutHero: the art bigger on its stage, room for the ribbons on top, no tag between the art and the name
rep([==[	local art = if long then math.clamp(66 + (heroH - 242) * 0.6, 66, 110) else math.clamp(110 + (heroH - 264) * 0.6, 100, 136)
	local top = if roomy then 14 else 6]==], [==[	-- (7 Dec, store-design: the product is the biggest thing in the panel, on a lit stage)
	local art = if long then math.clamp(70 + (heroH - 242) * 0.6, 70, 112) else math.clamp(heroH * 0.46, 112, 160)
	local top = (if roomy then 14 else 8) + 14]==])
rep([==[	heroGlowDot.Size, heroGlowDot.Position = UDim2.fromOffset(art * 1.42, art * 1.42), centre
	local y = top + art + (if roomy then 9 else 2)
	if badge then
		bestTag.Position = UDim2.new(0.5, 0, 0, y)
		y += 20
	end]==], [==[	heroGlowDot.Size, heroGlowDot.Position = UDim2.fromOffset(art * 1.2, art * 1.2), centre
	heroRays.Size, heroRays.Position = UDim2.fromOffset(art * 1.9, art * 1.9), centre
	heroBack.Size, heroBack.Position = UDim2.fromOffset(art * 1.55, art * 1.3), centre
	heroPedestal.Size, heroPedestal.Position = UDim2.fromOffset(HERO_W * 0.78, art * 0.34), UDim2.new(0.5, 0, 0, top + art * 0.9)
	heroStage:SetAttribute("ArtTop", top)
	local y = top + art + (if roomy then 6 else 2)]==])
rep([==[	heroText.Position = UDim2.new(0.5, 0, 0, y)
	heroText.Size = UDim2.new(1, if long then -28 else -16, 0, math.max(30, heroH - y - (if roomy then 60 else 52)))]==], [==[	heroText.Position = UDim2.new(0.5, 0, 0, y)
	heroText.Size = UDim2.new(1, if long then -28 else -16, 0, math.max(30, heroH - y - (if roomy then 60 else 52)))
	heroPerks.Position = UDim2.new(0.5, 0, 0, y)
	heroPerks.Size = UDim2.new(1, -24, 0, math.max(40, heroH - y - 50))]==])

-- 6. paintHeroFor: a pass shows hook + check rows; anything else its text block
rep([==[	heroText.Text = words
	bestTag.Text.Text = if limited then string.upper(entry.item.variant.event) .. " · LIMITED" else "BEST SELLER"]==], [==[	heroText.Text = words
	bestTag.Text.Text = if limited then string.upper(entry.item.variant.event) .. " · LIMITED" else "BEST SELLER"
	local sell = entry.isPass and PASS_SELL[entry.item.key]
	heroPerks.Visible = sell ~= nil and heroName.Visible
	heroText.Visible = sell == nil and heroName.Visible
	if sell then
		perkHook.Text = sell.hook
		for i = 1, 3 do
			perkRows[i].Text = sell[i] or ""
			perkRows[i].Parent.Visible = sell[i] ~= nil
		end
	end]==])
rep([==[	for _, part in ipairs({ heroArt, heroGlowDot, heroName, heroText }) do part.Visible = not showThanks end]==],
	[==[	for _, part in ipairs({ heroArt, heroGlowDot, heroName, heroText, heroStage }) do part.Visible = not showThanks end
	heroPerks.Visible = false -- (paintHeroFor shows it for a pass)]==])

-- 7. cards: dark steel + light + ribbons + the kit's green price button
rep([==[-- (prompt 60) the STARTER PACK is pinned at the top of BOOSTS
for index, entry in ipairs(items) do]==], [==[local function ironCard(card)
	local tile, entry = card.tile, card.entry
	for _, name in ipairs({ "Gloss", "NameFade", "MostBought", "Badge", "Glow" }) do
		local old = tile:FindFirstChild(name)
		if old then old:Destroy() end
	end
	local face = tile:FindFirstChild("Face")
	if face then face.Rotation, face.Color = 90, ColorSequence.new(STEEL_TOP, STEEL_BOTTOM) end
	local lip = card.cell:FindFirstChild("Lip")
	if lip then lip.BackgroundColor3 = Color3.fromHex("#080A0E") end
	for _, c in ipairs({ tile, lip }) do
		local k = c and c:FindFirstChildOfClass("UICorner")
		if k then k.CornerRadius = UDim.new(0, 8) end
	end
	local clip = tile:FindFirstChild("ShineClip")
	if clip then clip:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 8) end
	local ring = tile:FindFirstChild("InnerRing")
	if ring then
		ring:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 6)
		local s = ring:FindFirstChildOfClass("UIStroke")
		s.Color, s.Transparency = Color3.fromHex("#B8C4D4"), 0.9
	end
	local r = RIM[entry.item.key]
	card.rim = if r then Color3.fromHex(r[1]) else card.color:Lerp(Color3.new(1, 1, 1), 0.2)
	card.glowColor = if r then Color3.fromHex(r[2]) else card.color
	card.rays = New("ImageLabel", { Name = "Rays", BackgroundTransparency = 1, Image = LIGHT.rays, ImageColor3 = card.rim, ImageTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromScale(1.3, 1.3), SizeConstraint = Enum.SizeConstraint.RelativeXX, ZIndex = 2, Parent = tile })
	card.light = New("ImageLabel", { Name = "Light", BackgroundTransparency = 1, Image = LIGHT.glow, ImageColor3 = card.glowColor, ImageTransparency = 0.5, AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromScale(1.05, 1.05), SizeConstraint = Enum.SizeConstraint.RelativeXX, ZIndex = 2, Parent = tile })
	local words = if entry.isPass and entry.item.key == Monetization.BestSeller then "MOST BOUGHT" else ({ ExtraTrainer = "+1 SLOT", ExtraTrainer2 = "4TH SLOT" })[entry.item.key]
	card.hasRibbon = words ~= nil
	if words then
		local best = words == "MOST BOUGHT"
		ribbon(card.cell, words, Color3.fromHex(if best then "#881F1B" else "#1A1C22"), Color3.fromHex(if best then "#FF6653" else "#C49036"),
			Color3.fromHex(if best then "#FFE08A" else "#FFD76A"), 6)
	end
	-- the price: the kit's green buy button with the Robux icon (a tap picks the card; the hero's button buys)
	local priceBtn = Kit.Button("Go", "", { Name = "Price", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(1, -14, 0, 26), Visible = false,
		ZIndex = 5, Parent = tile }, { width = 1, height = 26, textSize = 17, icon = "robux", iconColor = Color3.new(1, 1, 1) })
	priceBtn.Activated:Connect(function() if card.pick then card.pick() end end)
	card.priceBtn = priceBtn
	card.foot.Size = UDim2.new(1, -14, 0, 24)
	card.foot.Position = UDim2.new(0.5, 0, 1, -7)
	card.needsLayout = true
end
-- rows from the bottom: the price (26), the benefit, the name; the icon takes the rest and pokes 8 px out of the top
-- (cards with a ribbon keep their icon inside, under the ribbon)
local function ironLayout(card, oneRow: boolean)
	local tile = card.tile
	local name, benefit = tile:FindFirstChild("Name"), tile:FindFirstChild("Benefit")
	local nameBottom = if benefit then -46 else -36
	if name then
		name.Position, name.Size = UDim2.new(0.5, 0, 1, nameBottom), UDim2.new(1, -8, 0, 17)
		Kit.Fit(name, 16, 10)
	end
	if benefit then
		benefit.Position, benefit.Size = UDim2.new(0.5, 0, 1, -34), UDim2.new(1, -8, 0, 13)
		benefit.TextColor3 = Color3.fromHex("#D2D7E0")
		Kit.Fit(benefit, 12, 9)
	end
	local top = if card.hasRibbon then 9 else -8
	local h = -top + nameBottom - 19
	card.artY = top
	card.art.Position = UDim2.new(0.5, 0, 0, top)
	card.art.Size = UDim2.new(if oneRow then 0.8 else 1, 0, 1, h)
	local mid = UDim2.new(0.5, 0, 0.5, (2 * top + h) / 2)
	card.light.Position, card.rays.Position = mid, mid
end
local function ironState(c, isPicked: boolean)
	c.border.Color = if isPicked then c.rim else c.rim:Lerp(STEEL_BOTTOM, 0.45)
	c.border.Thickness = if isPicked then 2.5 else 1.5
	c.tile.BackgroundColor3 = Color3.new(1, 1, 1)
	c.light.ImageTransparency = if isPicked then 0.15 else 0.5
	c.rays.ImageTransparency = if isPicked then 0.55 else 1
	c.topLight.Visible = false
end
do
	local makeTileOld = makeTile
	makeTile = function(entry, index)
		local card = makeTileOld(entry, index)
		ironCard(card)
		ironLayout(card, false) -- (the scrolling grid of a long tab keeps this layout)
		return card
	end
end
-- (prompt 60) the STARTER PACK is pinned at the top of BOOSTS
for index, entry in ipairs(items) do]==])

-- 8. setFoot: a Robux price = the kit button; OWNED / an aura's how-to-get = the small slate tag (8 px corners, no pill)
rep([==[	New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = card.foot })]==], [==[	New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = card.foot })]==])
rep([==[local function passesOwned(): boolean]==], [==[do
	local setFootOld = setFoot
	setFoot = function(card, isOwned: boolean, price: number?, isPicked: boolean?)
		local robux = price ~= nil and not isOwned and not card.entry.isAura and not (card.entry.isSkin and not card.entry.item.id)
		if card.priceBtn then
			card.priceBtn.Visible = robux
			if robux then Kit.SetButton(card.priceBtn, "Go", Kit.Format(price)) end
		end
		card.foot.Visible = not robux or card.priceBtn == nil
		setFootOld(card, isOwned, price, isPicked)
	end
end
local function passesOwned(): boolean]==])

-- 9. refresh: the steel card states + the new layout; more room between rows (the icons poke out of the top)
rep([==[		c.border.Color = if isPicked then Color3.new(1, 1, 1) else c.color:Lerp(Color3.new(1, 1, 1), 0.4) -- (TDS: the picked card has a white edge)
		c.border.Thickness = if isPicked then 3.5 else 2
		c.tile.BackgroundColor3 = if isPicked then Color3.new(1, 1, 1) else Color3.fromRGB(196, 202, 214) -- (a tint over the face gradient)
		c.topLight.Visible = isPicked]==], [==[		ironState(c, isPicked) -- (7 Dec, store-design: dark steel; the picked card gets its full rim, light and rays)]==])
rep([==[		local gap = 8
		-- (store r5:]==], [==[		local gap = 11 -- (7 Dec: the icons poke 8 px out of the top)
		-- (store r5:]==])
rep([==[			c.art.Size = if oneRow then UDim2.new(0.72, 0, 1, -74) else UDim2.new(0.94, 0, 1, -60)
			c.art.Position = if oneRow then UDim2.new(0.5, 0, 0, 10) else UDim2.new(0.5, 0, 0, 3)]==], [==[			ironLayout(c, oneRow)]==])
rep([==[	New("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2) }),
})]==], [==[	New("UIPadding", { PaddingTop = UDim.new(0, 11), PaddingBottom = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2) }), -- (7 Dec: room for the icons and ribbons above row 1)
})]==])

-- 10. the shorter card words (never cut off) + motion: the hero's art bobs 4 px / 3.2 s, its rays turn slowly
rep([==[AutoLift = { card = "Hands-free reps",]==], [==[AutoLift = { card = "Reps for you",]==])
rep([==[				if card.cell.Visible then card.art.Position = UDim2.new(0.5, 0, 0, card.artY + 2 * math.sin(t * 2 + card.beat)) end
			end]==], [==[				if card.cell.Visible then card.art.Position = UDim2.new(0.5, 0, 0, card.artY + 2 * math.sin(t * 2 + card.beat)) end
			end
			heroRays.Rotation = (t * 6) % 360
			local p = heroArt.Position
			local top = heroStage:GetAttribute("ArtTop")
			if top then heroArt.Position = UDim2.new(p.X.Scale, p.X.Offset, 0, top + heroArt.Size.Y.Offset / 2 + 2 * math.sin(t * 1.96)) end]==])

-- compile check, then write
local fn, err = loadstring(src)
assert(fn, "compile: " .. tostring(err))
SES:UpdateSourceAsync(scr, function() return src end)
return "ok " .. #src
