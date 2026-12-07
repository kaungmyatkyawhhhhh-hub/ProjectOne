-- 7 Dec 2026, store-design worker, v12c (owner via founder):
--  * NORTH STAR: "the peppermint should move like a conveyor too" -> the stripes slide (a pair every 3.5 s, same way as the
--    CUSTOM LIFT VFX rainbow); "the rainbow outline should be at the BUY button" -> no ring on the title (glow = false).
--  * Buy: a thin rainbow outline that runs like a conveyor: Kit.RainbowEdge(slab) lays a white mask of the art's own
--    outline (buy_edge, same 9-slice) over it with a moving rainbow gradient. Reduced Motion: still.
--  * Cane packs: small gaps (7), wider buttons that fill the row, a colour ladder (blue / purple / hot pink = more canes,
--    more premium), the candy cane icon left of each amount, earlier buttons draw over later ones so the value words
--    that reach past a button's right edge are never covered.
local SES = game:GetService("ScriptEditorService")
local function patch(scr, pairs_)
	local src = scr.Source
	for _, p in ipairs(pairs_) do
		local a, b = string.find(src, p[1], 1, true)
		assert(a and not string.find(src, p[1], b, true), scr.Name .. ": not once: " .. p[1]:sub(1, 60))
		src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1)
	end
	assert(loadstring(src))
	return function() SES:UpdateSourceAsync(scr, function() return src end) end
end
local writes = {}

table.insert(writes, patch(game.ReplicatedStorage.Shared.UI.Kit, {
	{ [[	BlueHalf = { id = "rbxassetid://88787690136424", rect = Rect.new(95, 140, 905, 150), h = 293 },]], [[	BlueHalf = { id = "rbxassetid://88787690136424", rect = Rect.new(95, 140, 905, 150), h = 293 },
	PurpleHalf = { id = "rbxassetid://92287095867559", rect = Rect.new(95, 140, 905, 150), h = 293 }, -- (v12c cane tiers)
	PinkHalf = { id = "rbxassetid://124496836344443", rect = Rect.new(95, 140, 905, 150), h = 293 },]] },
	{ [[	BlueHalf = { "#3FA2FF", "#1C6FE0", "#06204A", "#0E3F8A" }, -- (v12)]], [[	BlueHalf = { "#3FA2FF", "#1C6FE0", "#06204A", "#0E3F8A" }, -- (v12)
	PurpleHalf = { "#C46BFF", "#8A1FE0", "#2A0748", "#5A12A0" },
	PinkHalf = { "#FF5FB0", "#E0107A", "#4A0626", "#A00C58" },]] },
	{ [[local STYLE12 = {]], [[-- (v12c) the stripes at a phase: a pair of bands slides by one pair as ph goes 0 -> 1, so the loop has no jump
local function stripesAt12(a: Color3, b: Color3, n: number, ph: number)
	local kp, eps, w = {}, 0.002, 1 / n
	local shift = 2 * ph * w
	local k = -2
	while k * w + shift < 1 do
		local lo, hi = k * w + shift, (k + 1) * w + shift
		if hi > 0 then
			local c = if k % 2 == 0 then a else b
			local l2 = if #kp == 0 then 0 else math.max(lo, 0) + eps
			local h2 = math.min(hi, 1)
			if h2 > l2 then
				table.insert(kp, ColorSequenceKeypoint.new(l2, c))
				table.insert(kp, ColorSequenceKeypoint.new(h2, c))
			end
		end
		k += 1
	end
	kp[#kp] = ColorSequenceKeypoint.new(1, kp[#kp].Value)
	return ColorSequence.new(kp)
end
local STYLE12 = {]] },
	{ [[				if st.conveyor then st.conveyor.Color = rainbow12((-st.t / 2) % 1, 8) end -- (a full rainbow every 2 s)]],
	  [[				if st.conveyor then st.conveyor.Color = rainbow12((-st.t / 2) % 1, 8) end -- (a full rainbow every 2 s)
				if st.slide and st.fill and st.pair then -- (v12c: the peppermint slides the same way, a stripe pair every 3.5 s)
					st.fill.Color = squeeze12(stripesAt12(st.pair[1], st.pair[2], st.bands, (st.t / 3.5) % 1), st.m or 0)
				end]] },
	{ [[		local function fit()
			local w, tb = label.AbsoluteSize.X, label.TextBounds.X]], [[		st.pair, st.bands, st.slide = pair, opts.bands or 7, opts.slide ~= false
		local function fit()
			local w, tb = label.AbsoluteSize.X, label.TextBounds.X]] },
	{ [[-- (v12 fancy end)]], [[-- (v12c) Kit.RainbowEdge(slab): a thin rainbow outline on a Kit.Slab (the art's own outline, buy_edge mask, same
-- 9-slice), running like a conveyor; Kit.RainbowEdgeOff(slab) hides it.
function Kit.RainbowEdge(gui: GuiObject)
	local e = gui:FindFirstChild("Rainbow12")
	if e then
		e.Visible = true
		return e
	end
	local body = gui:FindFirstChild("Body")
	e = New("ImageLabel", { Name = "Rainbow12", BackgroundTransparency = 1, Image = "rbxassetid://115966604512097",
		ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(110, 140, 890, 150), Size = UDim2.fromScale(1, 1),
		ZIndex = (if body then body.ZIndex else gui.ZIndex) + 1, Parent = gui })
	local g = New("UIGradient", { Name = "Rainbow", Color = rainbow12(0, 8), Parent = e })
	local function sc()
		if body and body:IsA("ImageLabel") then e.SliceScale = body.SliceScale end
	end
	if body and body:IsA("ImageLabel") then body:GetPropertyChangedSignal("SliceScale"):Connect(sc) end
	sc()
	fancy12[e] = { t = 0, on = true, off = {}, conveyor = g }
	start12()
	return e
end
function Kit.RainbowEdgeOff(gui: GuiObject)
	local e = gui:FindFirstChild("Rainbow12")
	if e then e.Visible = false end
end
-- (v12 fancy end)]] },
}))

table.insert(writes, patch(game.StarterPlayer.StarterPlayerScripts.StoreClient, {
	-- north-star: card, stand and header all show the product icon art (same picture, no separate grade)
	{ [[NorthStar = "rbxassetid://108171720782839" }]], [[NorthStar = "rbxassetid://137712089409151" }]] },
	-- creator-hub-ids' agreed gift API: GiftPicker.CanItem(itemKey) / OpenItem(itemKey, {back}); itemKey = entry.item.key
	{ [[	local function giftLive12(kind: string, key: string?): boolean
		local fn = key and rawget(Monetization, "Giftable")
		if type(fn) ~= "function" then return false end
		if not Shared:FindFirstChild("UI") or not Shared.UI:FindFirstChild("GiftPicker") then return false end
		local ok, yes = pcall(fn, kind, key)
		return ok and yes == true
	end]], [[	local function giftLive12(itemKey: string?): boolean
		if not itemKey or not Shared:FindFirstChild("UI") or not Shared.UI:FindFirstChild("GiftPicker") then return false end
		local ok, GiftPicker = pcall(require, Shared.UI.GiftPicker)
		if not ok or type(GiftPicker) ~= "table" or type(GiftPicker.CanItem) ~= "function" then return false end
		local ok2, yes = pcall(GiftPicker.CanItem, itemKey)
		return ok2 and yes == true
	end]] },
	{ [[				local k, kd = g:GetAttribute("Key"), g:GetAttribute("Kind")
				if not k then return end
				local ok, GiftPicker = pcall(require, Shared.UI.GiftPicker)
				if not ok then return end
				local backKey = g:GetAttribute("Back")
				modal.close()
				GiftPicker.Open(kd, k, { back = function() UIBus.OpenShop:Fire("Auras", backKey) end })]],
	  [[				local itemKey = g:GetAttribute("Back")
				if not itemKey then return end
				local ok, GiftPicker = pcall(require, Shared.UI.GiftPicker)
				if not ok or type(GiftPicker.OpenItem) ~= "function" then return end
				modal.close()
				GiftPicker.OpenItem(itemKey, { back = function() UIBus.OpenShop:Fire("Auras", itemKey) end })]] },
	{ [[		g.Visible = giftLive12(kind, key)]], [[		g.Visible = giftLive12(back)]] },
	{ [[		Kit.FancyTitle(nm12, { style = "peppermint" }) -- (v12: peppermint + the rainbow ring)]],
	  [[		Kit.FancyTitle(nm12, { style = "peppermint", glow = false }) -- (v12c: sliding peppermint; the rainbow went to the Buy edge)]] },
	{ [[if heroName.Visible and heroName.Text == "NORTH STAR" then Kit.FancyTitle(heroName, { style = "peppermint" }) else Kit.FancyOff(heroName) end]],
	  [[if heroName.Visible and heroName.Text == "NORTH STAR" then Kit.FancyTitle(heroName, { style = "peppermint", glow = false }) else Kit.FancyOff(heroName) end]] },
	{ [[		Kit.SetSlabStyle(slab, if serial then "Green" elseif slabWord == "Buy" then "Gold" else "Grey") -- (v12 art)]],
	  [[		Kit.SetSlabStyle(slab, if serial then "Green" elseif slabWord == "Buy" then "Gold" else "Grey") -- (v12 art)
		-- (v12c, owner: "the rainbow outline should be at the BUY button ... move like conveyor too and less thick")
		if slabWord == "Buy" and not serial then Kit.RainbowEdge(slab) else Kit.RainbowEdgeOff(slab) end]] },
}))

table.insert(writes, patch(game.StarterPlayer.StarterPlayerScripts.AuraStandClient, {
	{ [[Kit.FancyTitle(title, { style = "peppermint" }) end -- (v12)]], [[Kit.FancyTitle(title, { style = "peppermint", glow = false }) end -- (v12c: sliding, no ring)]] },
}))

table.insert(writes, patch(game.StarterPlayer.StarterPlayerScripts.AdventClient, {
	{ [[			Padding = UDim.new(0, 22),]], [[			Padding = UDim.new(0, 7),]] },
	{ [[			local button = Kit.Slab("BlueHalf", { Name = key, LayoutOrder = order, Size = UDim2.fromOffset(if key == "Canes150" then 106 else 126, 31), Parent = packRow },
				{ text = "+" .. Kit.Format(product.canes), robux = product.price, textScale = 0.5 })]],
	  [[			-- (v12c, owner: "dont make all the blue button colors the same ... more candy cane = more superior color and also put
			-- candy cane icon on the left side") blue / purple / hot pink, the cane picture before the amount, small gaps; the
			-- earlier button draws over the later one so a value word reaching past its right edge stays on top
			local tier = ({ Canes150 = "BlueHalf", Canes500 = "PurpleHalf", Canes1600 = "PinkHalf" })[key] or "BlueHalf"
			local button = Kit.Slab(tier, { Name = key, LayoutOrder = order, ZIndex = 10 - order * 2,
				Size = UDim2.fromOffset(if key == "Canes150" then 128 else 146, 31), Parent = packRow },
				{ text = "+" .. Kit.Format(product.canes), robux = product.price, textScale = 0.5, icon = "gift" })
			local caneIcon = button:FindFirstChild("Content") and button.Content:FindFirstChild("Icon")
			if caneIcon and caneIcon:IsA("ImageLabel") then
				caneIcon.Image, caneIcon.ImageColor3 = CANE_IMAGE, Color3.new(1, 1, 1)
				caneIcon.ImageRectOffset, caneIcon.ImageRectSize = Vector2.zero, Vector2.zero
				caneIcon:SetAttribute("KeepColor", true)
			end]] },
	{ [[Size = UDim2.fromOffset(166, 31), Parent = packRow },]], [[Size = UDim2.fromOffset(163, 31), Parent = packRow },]] },
	{ [[					local vbox = New("Frame", { Name = "ValueBox", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.75, 0.65), Position = UDim2.fromScale(1, 0),
						Size = UDim2.fromOffset(0, 19), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 9, Parent = holder })]],
	  [[					local vbox = New("Frame", { Name = "ValueBox", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.75, 0.65), Position = UDim2.fromScale(1, 0),
						Size = UDim2.fromOffset(0, 19), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 20, Parent = holder })]] },
}))

for _, w in ipairs(writes) do w() end
return "v12c applied"

--[[ Applied 7 Dec 16:30 UTC (v3064). Follow-up fixes done live after Play:
  * AdventClient: Padding 7 -> 6; cane widths 110 / 114 / 124 (creator-hub-ids' GIFT button, 74 wide, joined the row and
    pushed it past the panel at 128/146/146).
  * AdventClient preload list: + the four half-slab ids (the pink slab was blank on its first fetch).
]]
