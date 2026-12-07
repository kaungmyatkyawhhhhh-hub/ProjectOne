-- store-design v9 (7 Dec, owner: "THE LIMITED, the rarities frames and all the fonts look so basic. and the pictures dont
-- look good. we can use chatgpt to enhance our images to look more attractive like anime artist-made pictures").
-- Aura cards only:
--  * the picture = a full-card anime illustration (ChatGPT, one pose per aura; Art/AuraAnime), clipped to the card's
--    rounded corners by a CanvasGroup, with a dark fade at the foot for the words;
--  * a painted rarity frame over it (Art/RarityFrames: Epic violet, Legendary gold, Limited holo ice-lilac-gold),
--    9-sliced; the old 1.5 px UIStroke border is hidden;
--  * the rarity tag and LIMITED tag become painted slanted badges with Montserrat Heavy Italic words;
--  * the card name: Montserrat Heavy Italic (UIFonts.Display), a white-to-rarity gradient, a thick ink outline and a
--    depth copy under it.
-- Runs after v8b. Inserted as a do-block before openAura (wraps ironLayout + ironState, both forward-declared locals).
local SSS = game:GetService("ScriptEditorService")
local sc = game.StarterPlayer.StarterPlayerScripts.StoreClient
local src = sc.Source
local function rep(old, new)
	local a = string.find(src, old, 1, true)
	assert(a, "not found: " .. old:sub(1, 80))
	assert(not string.find(src, old, a + 1, true), "twice: " .. old:sub(1, 80))
	src = src:sub(1, a - 1) .. new .. src:sub(a + #old)
end
rep([=[-- an aura: the Inventory window's Auras tab, on that aura
local function openAura(entry)]=], [=[do -- (7 Dec v9, owner: frames / LIMITED / fonts "so basic", pictures -> anime art) aura cards
	local UIFontsV9 = require(Shared.UI.UIFonts)
	local ANIME = { NorthStar = 119110687595414, Inferno = 90266436754882, BloodMoon = 129933948808616, Void = 109559415024165,
		Neon = 102361344700847, Galaxy = 135153637567241, Royal = 80594664356495 }
	local FRAME = { Epic = 117393832974185, Legendary = 121011098218831, Limited = 133220874856589 }
	local BADGE = { Epic = 137480492884055, Legendary = 76141240690006, Limited = 103548224397858 }
	-- name colours: top of the gradient is white, the bottom the rarity's light tint; depth = its dark shade
	local TINT = { Epic = { "#E9C6FF", "#3B0E7A" }, Legendary = { "#FFE58A", "#6B3A05" }, Limited = { "#BFF3FF", "#1B2F5C" } }
	local INK = Color3.fromHex("#0A0C16")
	local function rarityOf(card)
		if card.limited then return "Limited" end
		local aura = Auras.ById[card.entry.item.auraId]
		local r = aura and aura.rarity
		return if r == "Legendary" or r == "Mythic" then "Legendary" else "Epic"
	end
	local function badge(card, key, words, props)
		local tile = card.tile
		local b = tile:FindFirstChild(key)
		if not b then
			b = New("ImageLabel", { Name = key, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(30, 8, 210, 52), SliceScale = 0.5, ZIndex = 8, Parent = tile })
			local t = New("TextLabel", { Name = "Words", BackgroundTransparency = 1, Size = UDim2.new(1, -10, 1, 0), Position = UDim2.fromOffset(4, 0),
				FontFace = UIFontsV9.Display, TextScaled = true, TextColor3 = Color3.new(1, 1, 1), ZIndex = 9, Parent = b })
			New("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 7, Parent = t })
			New("UIStroke", { Color = INK, Thickness = 1.4, LineJoinMode = Enum.LineJoinMode.Round, Parent = t })
		end
		for k, v in pairs(props) do b[k] = v end
		b.Words.Text = words
		return b
	end
	local function dress(card)
		local entry = card.entry
		if not entry.isAura then return end
		local id = ANIME[entry.item.auraId]
		if not id then return end
		local tile = card.tile
		local rar = rarityOf(card)
		-- the picture
		local clip = tile:FindFirstChild("AnimeClip")
		if not clip then
			clip = New("CanvasGroup", { Name = "AnimeClip", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 1, Parent = tile }, {
				New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			})
			New("ImageLabel", { Name = "Art", BackgroundTransparency = 1, Image = "rbxassetid://" .. id, ScaleType = Enum.ScaleType.Crop,
				Size = UDim2.fromScale(1, 1), Parent = clip })
			New("Frame", { Name = "Fade", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.55), Parent = clip }, {
				New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.55, 0.35),
					NumberSequenceKeypoint.new(1, 0.08) }) }),
			})
		end
		card.noBob = true
		for _, n in ipairs({ "Face", "InnerRing", "ArtFade" }) do
			local o = tile:FindFirstChild(n)
			if o and o:IsA("GuiObject") then o.Visible = false end
		end
		if card.art then card.art.Visible = false end
		if card.light then card.light.Visible = false end
		if card.rays then card.rays.Visible = false end
		-- the frame
		local fr = tile:FindFirstChild("RarityFrame")
		if not fr then
			fr = New("ImageLabel", { Name = "RarityFrame", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(56, 56, 344, 464), ZIndex = 4, Parent = tile })
		end
		fr.Image = "rbxassetid://" .. FRAME[rar]
		fr.SliceScale = if card.cell.Size.Y.Offset < 120 then 0.28 elseif card.isFeature then 0.45 else 0.36
		-- the tags
		local old = tile:FindFirstChild("RarityTag")
		if old then old.Visible = false end
		local lt = tile:FindFirstChild("LimitedTag")
		if lt then lt.Visible = false end
		local short = card.cell.Size.Y.Offset < 120
		if card.limited then
			badge(card, "RarityBadge", "LIMITED", { Image = "rbxassetid://" .. BADGE.Limited, AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -7, 0, 7), Size = UDim2.fromOffset(if card.isFeature then 78 else 64, if card.isFeature then 19 else 16), Visible = true })
		else
			badge(card, "RarityBadge", string.upper(rar), { Image = "rbxassetid://" .. BADGE[rar], AnchorPoint = Vector2.new(0, 0),
				Position = UDim2.fromOffset(7, if card.ownedNow then 24 else 7), Size = UDim2.fromOffset(if rar == "Legendary" then 72 else 48, 15), Visible = not short })
		end
		-- the name
		local name = tile:FindFirstChild("Name")
		if name then
			local tint = TINT[rar]
			name.FontFace = UIFontsV9.Display
			name.TextColor3 = Color3.new(1, 1, 1)
			name.ZIndex = 7
			Kit.Fit(name, name.TextSize, 9)
			local g = name:FindFirstChild("RarityFill") or New("UIGradient", { Name = "RarityFill", Rotation = 90, Parent = name })
			g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.45, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.fromHex(tint[1])) })
			local s = name:FindFirstChild("TextStroke") or name:FindFirstChildOfClass("UIStroke")
			if s then s.Color, s.Transparency, s.Thickness, s.LineJoinMode = INK, 0, math.max(1.6, name.TextSize * 0.09), Enum.LineJoinMode.Round end
			local d = tile:FindFirstChild("NameDepth")
			if not d then
				d = name:Clone()
				d.Name = "NameDepth"
				for _, c in ipairs(d:GetChildren()) do if c:IsA("UIGradient") then c:Destroy() end end
				d.Parent = tile
			end
			d.FontFace, d.Text, d.TextSize, d.AnchorPoint, d.Size = name.FontFace, name.Text, name.TextSize, name.AnchorPoint, name.Size
			d.Position = name.Position + UDim2.fromOffset(0, math.max(2, math.floor(name.TextSize * 0.1)))
			d.TextColor3, d.ZIndex, d.Visible = Color3.fromHex(tint[2]), 6, name.Visible
			local ds = d:FindFirstChildOfClass("UIStroke")
			if ds then ds.Color, ds.Transparency, ds.Thickness = INK, 0, s and s.Thickness or 1.6 end
		end
		if card.border then card.border.Enabled = false end
	end
	local ironLayoutOld9 = ironLayout
	ironLayout = function(card, oneRow: boolean)
		ironLayoutOld9(card, oneRow)
		dress(card)
	end
	local ironStateOld9 = ironState
	ironState = function(c, isPicked: boolean)
		ironStateOld9(c, isPicked)
		if c.entry.isAura and c.tile:FindFirstChild("RarityFrame") then
			c.border.Enabled = false
			c.tile.RarityFrame.ImageColor3 = if isPicked then Color3.new(1, 1, 1) else Color3.fromRGB(215, 215, 222)
			if c.light then c.light.Visible = false end
			if c.rays then c.rays.Visible = false end
		end
	end
end

-- an aura: the Inventory window's Auras tab, on that aura
local function openAura(entry)]=])
assert(loadstring(src))
SSS:UpdateSourceAsync(sc, function() return src end)
return "v9 applied"
