-- v9g (7 Dec, founder pre-publish fixes): the tapped aura panel shows the anime art; SKINS cards' art fills the card
local s = game.StarterPlayer.StarterPlayerScripts.StoreClient
local src = s.Source
local MARK = "-- an aura: the Inventory window's Auras tab, on that aura\nlocal function openAura(entry)"
assert(select(2, src:gsub(MARK:gsub("%p", "%%%0"), "")) == 1, "marker")
do -- (re-apply: take the earlier v9g block out first)
	local a = src:find("do -- (7 Dec v9g", 1, true)
	if a then
		local b = src:find(MARK, a, true)
		src = src:sub(1, a - 1) .. src:sub(b)
	end
end
local BLOCK = [==[
do -- (7 Dec v9g, founder: pre-publish fixes) the tapped aura shows its anime art; SKINS cards: the texture fills the card
	local ANIME9G = { NorthStar = 111432368380431, Inferno = 90266436754882, BloodMoon = 129933948808616, Void = 109559415024165,
		Neon = 102361344700847, Galaxy = 135153637567241, Royal = 80594664356495 }
	local paintOld9g = paintHeroFor
	paintHeroFor = function(entry)
		paintOld9g(entry)
		local id = entry.isAura and ANIME9G[entry.item.auraId]
		local corner, edge = heroArt:FindFirstChild("AnimeCorner"), heroArt:FindFirstChild("AnimeEdge")
		if id then
			heroArt.Image = "rbxassetid://" .. id
			heroArt.ScaleType = Enum.ScaleType.Crop
			if not corner then New("UICorner", { Name = "AnimeCorner", CornerRadius = UDim.new(0, 10), Parent = heroArt }) end
			if not edge then edge = New("UIStroke", { Name = "AnimeEdge", Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = heroArt }) end
			edge.Color = colorOf(entry):Lerp(Color3.new(1, 1, 1), 0.25)
			for _, g in ipairs({ heroRays, heroBack, heroPedestal }) do
				if g.Visible then g:SetAttribute("HidByAnime", true) end
				g.Visible = false
			end
			-- (no stage under the card art: it gives its 12 px to the words, so they read at 14 px)
			local d = 12
			heroArt.Size = heroArt.Size - UDim2.fromOffset(d, d)
			heroArt.Position = heroArt.Position - UDim2.fromOffset(0, d / 2)
			heroGlowDot.Position = heroArt.Position
			heroName.Position = heroName.Position - UDim2.fromOffset(0, d)
			heroText.Position = heroText.Position - UDim2.fromOffset(0, d)
			heroText.Size = heroText.Size + UDim2.fromOffset(0, d)
			local c = heroText:FindFirstChildOfClass("UITextSizeConstraint")
			if c then c.MaxTextSize = math.max(c.MaxTextSize, 14) end
			local words = heroText.Text -- (Kit.Fit measures again when the text changes)
			heroText.Text = ""
			heroText.Text = words
		else
			if corner then corner:Destroy() end
			if edge then edge:Destroy() end
			for _, g in ipairs({ heroRays, heroBack, heroPedestal }) do
				if g:GetAttribute("HidByAnime") then g.Visible = true g:SetAttribute("HidByAnime", nil) end
			end
		end
	end

	local ironLayoutOld9g = ironLayout
	ironLayout = function(card, oneRow: boolean)
		ironLayoutOld9g(card, oneRow)
		local entry = card.entry
		if not entry.isSkin then return end
		local tile, variant = card.tile, entry.item.variant
		local H = card.cell.Size.Y.Offset
		local short = H < 120
		local clip = tile:FindFirstChild("SkinClip")
		if not clip then
			local mean = variant.mean
			local color = if mean then Color3.fromRGB(mean[1], mean[2], mean[3]) else Color3.fromHex("#3C3C42")
			clip = New("CanvasGroup", { Name = "SkinClip", BackgroundColor3 = color, Size = UDim2.fromScale(1, 1), ZIndex = 1, Parent = tile }, {
				New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			})
			local map = variant.textures and variant.textures.color
			if type(map) == "string" and map ~= "" then
				New("ImageLabel", { Name = "Map", BackgroundTransparency = 1, Image = map, ImageRectSize = Vector2.new(320, 320), ScaleType = Enum.ScaleType.Crop,
					Size = UDim2.fromScale(1, 1), Parent = clip })
			end
			if clip:FindFirstChild("Map") then clip.Map.ImageColor3 = Color3.new(0.6, 0.6, 0.6) end -- (darker, so the badge pops)
			clip.BackgroundColor3 = color:Lerp(Color3.new(0, 0, 0), 0.4)
			New("Frame", { Name = "Fade", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.7), Parent = clip }, {
				New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.4),
					NumberSequenceKeypoint.new(1, 0.1) }) }),
			})
			-- the skin's own round badge (texture + emblem, the same one as the tapped panel), big over its texture
			local ball = New("Frame", { Name = "Ball", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 2, Parent = clip })
			VariantBadge.Paint(ball, variant, { emblemScale = 0.62, ring = 2, zIndex = 2 })
		end
		if card.art then card.art.Visible = false end
		for _, n in ipairs({ "Face", "InnerRing", "ArtFade" }) do
			local o = tile:FindFirstChild(n)
			if o and o:IsA("GuiObject") then o.Visible = false end
		end
		-- the badge fills the space above the words (phone: name + WHILE WORN fold like the aura cards; the tapped panel says them)
		local note, name, pill = tile:FindFirstChild("WhileWorn"), tile:FindFirstChild("Name"), tile:FindFirstChild("PerkPill")
		if note then note.Visible = not short end
		if name then name.Visible = not short end
		local words = if not short and name then -name.Position.Y.Offset + 14 elseif pill then -pill.Position.Y.Offset + 21 else 60
		local room = math.max(H - words - 6, 24)
		-- (founder: the chip covered a third of the badge) the badge sits wholly above the chip, never under it
		local size = math.min(room, card.cell.Size.X.Offset * 0.62)
		clip.Ball.Size, clip.Ball.Position = UDim2.fromOffset(size, size), UDim2.new(0.5, 0, 0, 3 + room / 2)
		-- a chip longer than the card shrinks to fit (never runs off the edge)
		if pill then
			task.defer(function()
				local sc = pill:FindFirstChild("FitScale9g") or New("UIScale", { Name = "FitScale9g", Parent = pill })
				local w, max = pill.AbsoluteSize.X / math.max(sc.Scale, 0.01), tile.AbsoluteSize.X - 8
				sc.Scale = if w > 0 and w > max then max / w else 1
			end)
		end
	end
end

]==]
local new = src:gsub(MARK:gsub("%p", "%%%0"), function() return BLOCK .. MARK end)
local fn, err = loadstring(new)
assert(fn, err)
game:GetService("ScriptEditorService"):UpdateSourceAsync(s, function() return new end)
return "v9g applied, " .. #new
