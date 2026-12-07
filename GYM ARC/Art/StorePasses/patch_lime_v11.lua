-- 7 Dec 2026, store-design worker: (v11 lime) green buttons and pills are bright lime with small corners (owner on the
-- "1 READY!" pill: "should be more bright lime green and less rounded corners"), plus the cane pack value labels moved ON
-- the pack buttons (owner: "+10% BONUS" read as belonging to the Gingerbread / Frost Titan cards).
-- Run in Studio Edit (execute_luau). Each replace must match exactly once; every module is compiled before it is written.

local SES = game:GetService("ScriptEditorService")
local function patch(scr, pairs_)
	local src = scr.Source
	for _, p in ipairs(pairs_) do
		local a, b = string.find(src, p[1], 1, true)
		assert(a and not string.find(src, p[1], b, true), scr.Name .. ": not once: " .. p[1]:sub(1, 50))
		src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1)
	end
	assert(loadstring(src))
	SES:UpdateSourceAsync(scr, function() return src end)
end

-- 1) Kit: Kit.IsLime / Kit.Lime, used by Kit.Badge (every green badge / pill) and Kit.RarityTag; the green slab is lime too
patch(game.ReplicatedStorage.Shared.UI.Kit, {
	{ [[function Kit.Badge(frame: GuiObject, color: Color3?, opts: { [string]: any }?)
	opts = opts or {}]], [[-- (v11 lime) (7 Dec, owner on the "1 READY!" pill: "should be more bright lime green and less rounded corners") every GREEN
-- badge / pill / rarity tag is bright lime (#8CFF3A top -> #3FCF1A, a short darker lip), a dark green edge and small 6 px
-- corners (a full pill becomes a plate). White stroked words stay.
local LIME_SHADE = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromHex("#8CFF3A")), ColorSequenceKeypoint.new(0.5, Color3.fromHex("#6FEA2C")),
	ColorSequenceKeypoint.new(0.8, Color3.fromHex("#3FCF1A")), ColorSequenceKeypoint.new(0.84, Color3.fromHex("#2C9E10")), ColorSequenceKeypoint.new(1, Color3.fromHex("#278C0E")) })
local LIME_EDGE = Color3.fromHex("#0E3A07")
function Kit.IsLime(color: Color3?): boolean
	if not color then return false end
	local h, s, v = color:ToHSV()
	return h >= 0.2 and h <= 0.47 and s > 0.35 and v > 0.35
end
function Kit.Lime(frame: GuiObject)
	local corner = frame:FindFirstChildOfClass("UICorner")
	if corner and corner.CornerRadius.Scale >= 0.5 then corner.CornerRadius = UDim.new(0, 6) end
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	local shade = frame:FindFirstChild("BadgeShade")
	if shade and shade:IsA("UIGradient") then shade.Color = LIME_SHADE end
	local edge = frame:FindFirstChild("Edge")
	if edge and edge:IsA("UIStroke") then edge.Color = LIME_EDGE end
	frame:SetAttribute("Lime", true)
	return frame
end
function Kit.Badge(frame: GuiObject, color: Color3?, opts: { [string]: any }?)
	opts = opts or {}
	if Kit.IsLime(color) then
		local corner = frame:FindFirstChildOfClass("UICorner")
		if corner and corner.CornerRadius.Scale >= 0.5 then corner.CornerRadius = UDim.new(0, 6) end
	end]] },
	{ [[	if not opts.noGloss then Theme.Overlay(frame, "gloss", nil, opts.z) end
	return frame
end]], [[	if not opts.noGloss then Theme.Overlay(frame, "gloss", nil, opts.z) end
	if Kit.IsLime(color) then Kit.Lime(frame) end
	return frame
end]] },
	{ [[	tag.BackgroundColor3 = color
	-- (the words in their own row, so the painted rim covers the whole tag)]], [[	tag.BackgroundColor3 = color
	if Kit.IsLime(color) then Kit.Lime(tag) end -- (v11 lime)
	-- (the words in their own row, so the painted rim covers the whole tag)]] },
	{ [[	Green = { "#86F53A", "#3FC21A", "#10270B", "#1F7A12" },]], [[	Green = { "#8CFF3A", "#3FCF1A", "#0E3A07", "#1F7A12" }, -- (v11 lime)]] },
})

-- 2) Theme: the Go button (TDS green: go / buy) is the same lime
patch(game.ReplicatedStorage.Shared.UI.Theme, {
	{ [[	Go = { Color3.fromHex("#6CF04A"), Color3.fromHex("#0C8E28") }, -- (the mockup's green)]],
	  [[	Go = { Color3.fromHex("#8CFF3A"), Color3.fromHex("#3FCF1A") }, -- (v11 lime, 7 Dec owner: "more bright lime green"; was #6CF04A -> #0C8E28)]] },
})

-- 3) AdventClient: the pack value labels are a slanted kit tag sitting ON each pack button's top edge (Kit.SlantTag, lime for
-- the bonus, gold for best value), so they read as part of the pack, never as a line under the shop cards
patch(game.StarterPlayer.StarterPlayerScripts.AdventClient, {
	{ [[					Kit.Tag("+" .. pct .. "% " .. (best and "BEST VALUE" or "BONUS"), best and Color3.fromHex("FFC83D") or Color3.fromHex("4BDB6A"),
						{ Name = "ValueTag", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -1), Size = UDim2.fromOffset(0, 16), ZIndex = 8, Parent = holder },
						{ textSize = 14, minWord = 12, pad = 2 })]],
	  [[					-- (v11, owner: the labels read as the Gingerbread / Frost Titan cards' own) a slanted kit tag ON the pack button's
					-- top edge, its lower part over the button, so it belongs to the pack
					Kit.SlantTag("+" .. pct .. "% " .. (best and "BEST VALUE" or "BONUS"), best and "Gold" or "Green",
						{ Name = "ValueTag", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.fromOffset(best and 112 or 82, 17), ZIndex = 8, Parent = holder })]] },
	{ [[Size = UDim2.new(1, 0, 1, -44), -- (7 Dec: -44 leaves room for the packs' value labels)]],
	  [[Size = UDim2.new(1, 0, 1, -46), -- (7 Dec: -46 leaves room for the packs' value tags)]] },
})

-- 4) StoreClient: no TRY on the North Star feature card (owner, 7 Dec: "we should remove TRY"); the Buy slab stays
patch(game.StarterPlayer.StarterPlayerScripts.StoreClient, {
	{ [[			local try = Kit.Slab("Green", { Name = "Try10", AnchorPoint = Vector2.new(0, 1), Size = UDim2.fromOffset(80, 24), ZIndex = 12, Parent = tile }, { text = "TRY", icon = "eye", textScale = 0.6 })
			try.Activated:Connect(function() tryLift(card) end)
]], [[			-- (7 Dec, owner: "we should remove TRY") no TRY slab any more
]] },
	{ [[		local try = tile:FindFirstChild("Try10")
		slab.Size, slab.Position, slab.Visible = UDim2.new(1, -12, 0, slabH), UDim2.new(0.5, 0, 1, -7), true
		local tryH = math.max(24, math.floor(slabH * 0.72))
		try.Size, try.Position, try.Visible = UDim2.fromOffset(math.max(64, math.floor(W * 0.3)), tryH), UDim2.new(0, 4, 1, -(7 + slabH - math.floor(tryH * 0.35))), true
]], [[		slab.Size, slab.Position, slab.Visible = UDim2.new(1, -12, 0, slabH), UDim2.new(0.5, 0, 1, -7), true
]] },
	{ [[		y = 7 + slabH + math.floor(tryH * 0.65) + 6
]], [[		y = 7 + slabH + 6
]] },
})

-- 5) AdventClient: the READY / CANDY CANES pill keeps >= 8 px from the red close X on every screen (the X grows to its
-- touch size on phones and ran into the pill's right end); OPEN ALL sits left of the pill from the same number
patch(game.StarterPlayer.StarterPlayerScripts.AdventClient, {
	{ [[	if not modal.isOpen() then return end
	spin += dt
]], [[	if not modal.isOpen() then return end
	spin += dt
	-- (v11, owner: "something wrong with it") the pill's right end follows the close X's real left edge, >= 8 px apart
	local pillRight = -50
	do
		local close = modal.panel:FindFirstChild("Close")
		local k = if havePill.AbsoluteSize.Y > 0 then havePill.AbsoluteSize.Y / 34 else 0
		if close and close.Visible and k > 0 then
			local bodyRight = modal.body.AbsolutePosition.X + modal.body.AbsoluteSize.X
			local want = close.AbsolutePosition.X - math.max(8, 8 * k)
			pillRight = math.min(-50, -(bodyRight - want) / k)
		end
		havePill.Position = UDim2.new(1, pillRight, 0, -46)
	end
]] },
	{ [[			openAll.Position = UDim2.new(1, -50 - havePill.AbsoluteSize.X / k - 8, 0, -46)]],
	  [[			openAll.Position = UDim2.new(1, pillRight - havePill.AbsoluteSize.X / k - 8, 0, -46)]] },
})
