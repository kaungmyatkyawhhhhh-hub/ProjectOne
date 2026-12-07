-- store-design v5 (7 Dec, founder: "do them for me"): aura art fills the card head to waist (the picture stops above the
-- price button, so the button no longer covers the body), and the collection shelf on a phone: a "1/6" chip on the
-- detail panel that drops the shelf over the grid. Text patches, each must match exactly once.
local sc = game.StarterPlayer.StarterPlayerScripts.StoreClient
local src = sc.Source
local function rep(old, new)
	local a = string.find(src, old, 1, true)
	assert(a, "not found: " .. old:sub(1, 80))
	assert(not string.find(src, old, a + 1, true), "twice: " .. old:sub(1, 80))
	src = src:sub(1, a - 1) .. new .. src:sub(a + #old)
end

-- 1) full-bleed aura cards: the art ends above the price button (head to waist), the name on a dark fade over its foot
rep([[			card.art.Size = UDim2.new(1, -6, 1, -6)
			local cw, ch = card.cell.Size.X.Offset - 6, card.cell.Size.Y.Offset - 11]],
	[[			-- (7 Dec v5, founder: "head to waist, 80-90% of the card"): the picture stops just above the price button, so the
			-- button never covers the body; the name and line sit on the fade over the picture's foot
			local pad = if card.priceBtn then card.priceBtn.Size.Y.Offset - card.priceBtn.Position.Y.Offset + 2 else 3
			card.art.Size = UDim2.new(1, -6, 1, -(3 + pad))
			local cw, ch = card.cell.Size.X.Offset - 6, card.cell.Size.Y.Offset - 3 - pad
			card.artPad = pad]])
rep([[					New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.35), NumberSequenceKeypoint.new(1, 0.05) }) }),
				})
			end]],
	[[					New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.35), NumberSequenceKeypoint.new(1, 0.05) }) }),
				})
			end
			fade.Position = UDim2.new(0.5, 0, 1, -(card.artPad or 3))
			fade.Size = UDim2.new(1, -6, 0.42, 0)]])

-- 2) the shelf on a phone: a gold "1/6" chip at the detail panel's top right; a tap drops the shelf over the grid's top
rep([[		local on = currentTab == "Passes" and grid.AbsoluteSize.Y / uiScale(grid) >= 330 -- (a phone's short grid keeps its room for the cards)
		local list = on and Monetization.Collection() or {}
		shelf.Visible = on and #list > 1
		if not shelf.Visible then return end
		paintShelf()]],
	[[		local passes = currentTab == "Passes"
		local roomy = grid.AbsoluteSize.Y / uiScale(grid) >= 330 -- (a phone's short grid keeps its room for the cards: the chip instead)
		local list = if passes then Monetization.Collection() else {}
		local _, ownedCount = Monetization.Collection()
		chip.Visible = passes and not roomy and #list > 1
		if chip.Visible then
			Kit.SetButton(chip, "Gold", ownedCount .. "/" .. #list .. " SET")
			local label = chip:FindFirstChild("Label")
			if label then Kit.Fit(label, 13, 9) end
		end
		if not passes then phoneOpen = false end
		shelf.Visible = passes and #list > 1 and (roomy or phoneOpen)
		if not roomy then
			if shelf.Visible then paintShelf() end
			placeShelf(true) -- (after the paint: its new icons are lifted over the cards too)
			return
		end
		placeShelf(false)
		if not shelf.Visible then return end
		paintShelf()]])
rep([[	local layoutOld = layoutCards
	layoutCards = function()
		layoutOld()
		local passes]],
	[[	local phoneOpen = false
	local chip = Kit.Button("Gold", "0/0 SET", { Name = "CollectionChip", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Visible = false, ZIndex = 6, Parent = hero },
		{ width = 84, height = 24, textSize = 13, icon = "check" })
	local home = shelf.Parent
	local function placeShelf(overlay: boolean)
		if overlay then
			-- over the grid's top edge, above the cards (not inside the scrolling list)
			local body = grid.Parent
			local scale = uiScale(body)
			shelf.Parent = body
			shelf.Position = UDim2.fromOffset((grid.AbsolutePosition.X - body.AbsolutePosition.X) / scale, (grid.AbsolutePosition.Y - body.AbsolutePosition.Y) / scale + 2)
			shelf.Size = UDim2.fromOffset(grid.AbsoluteSize.X / scale - 4, SHELF - 4)
			shelf.ZIndex = 20
			for _, d in ipairs(shelf:GetDescendants()) do if d:IsA("GuiObject") and d.ZIndex < 20 then d.ZIndex += 20 end end
			shelf.BackgroundTransparency = 0
		elseif shelf.Parent ~= home then
			shelf.Parent = home
			shelf.Position, shelf.Size, shelf.ZIndex = UDim2.fromOffset(0, 2), UDim2.new(1, -4, 0, SHELF - 8), 2
			for _, d in ipairs(shelf:GetDescendants()) do if d:IsA("GuiObject") and d.ZIndex >= 20 then d.ZIndex -= 20 end end
		end
	end
	chip.Activated:Connect(function()
		Audio.PlayUI("Click")
		phoneOpen = not phoneOpen
		layoutCards()
	end)
	-- a pick from the dropped shelf closes it
	row.ChildAdded:Connect(function(icon)
		if icon:IsA("ImageButton") then
			icon.Activated:Connect(function() if phoneOpen then phoneOpen = false task.defer(layoutCards) end end)
		end
	end)
	local layoutOld = layoutCards
	layoutCards = function()
		layoutOld()
		local passes]])
-- (the rep above runs after the first one changed "local on" to "local passes": order matters)

local fn, err = loadstring(src)
assert(fn, err)
game:GetService("ScriptEditorService"):UpdateSourceAsync(sc, function() return src end)
return "ok " .. #src
