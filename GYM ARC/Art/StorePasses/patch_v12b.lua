-- 7 Dec 2026, store-design worker, v12b (owner via founder): + the North Star card rebuild to the owner target (ChatGPT
-- Buy / Gift / LIMITED / timer art as kit pieces, bigger title, gold frame + inner rim + UIShadow glow, re-graded art).
-- v12 (owner via founder):
--  * NORTH STAR title = peppermint stripes (W R W R W R W, diagonal, hard edges) + a rainbow glow ring that rotates around
--    the letters, a few px outside the dark outline. Kit.FancyTitle(label, {style = "peppermint" | "ice" | "gold"}) /
--    Kit.FancyOff(label). Used on the Store feature card, the Store's tapped panel (only while it shows NORTH STAR) and
--    the stand board's title.
--  * CUSTOM LIFT VFX = a rainbow gradient that moves like a conveyor: Kit.ConveyorText(label).
--  * One RenderStepped for all of them, only for labels that are on screen; Reduced Motion = a still rainbow.
--  * Store aura cards: the price is a lime Blade Ball buy slab ("Buy [R$] 180", "[R$] 180" on a narrow card), no rounded
--    pill; a gift tile in every card's top-right (the feature card: beside the Buy slab). A tile opens create-products'
--    GiftPicker.Open(kind, key, {back}) and shows only when Monetization.Giftable(kind, key) is true (hidden until then).
--  * TRY's code is gone (owner: "we should remove TRY", founder confirmed).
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

-- 1) Kit: FancyTitle / FancyOff / ConveyorText
table.insert(writes, patch(game.ReplicatedStorage.Shared.UI.Kit, {
	-- (v12 art lever) Kit.Slab / Kit.SlantTag draw the owner-approved ChatGPT pieces (Art/StorePasses/buy_v12)
	{ [[	piece("Lip", SLAB_ART.mask, z, Color3.fromHex(st[4]), { Position = UDim2.new(0, 0, 0, 3) })]], [[	local art12 = if slant then SLAB_ART12[if opts.tag12 then (style .. "Tag") else style] or SLAB_ART12[style] else nil
	piece("Lip", SLAB_ART.mask, z, Color3.fromHex(st[4]), { Position = UDim2.new(0, 0, 0, 3), Visible = art12 == nil })]] },
	{ [[	if slant then
		New("ImageLabel", { Name = "Stripes", BackgroundTransparency = 1, Image = SLAB_ART.stripes, ScaleType = Enum.ScaleType.Stretch,
			Size = UDim2.fromScale(1, 1), ZIndex = z + 2, Parent = slab })
	end]], [[	if art12 then -- (v12) one painted piece: its own outline, lip and gloss; widens, never stretches up
		body.Image, body.ScaleType, body.SliceCenter = art12.id, Enum.ScaleType.Slice, art12.rect
		body:SetAttribute("Art12", true)
		body:FindFirstChildOfClass("UIGradient").Enabled = false
	elseif slant then
		New("ImageLabel", { Name = "Stripes", BackgroundTransparency = 1, Image = SLAB_ART.stripes, ScaleType = Enum.ScaleType.Stretch,
			Size = UDim2.fromScale(1, 1), ZIndex = z + 2, Parent = slab })
	end]] },
	{ [[		row.Position = UDim2.fromOffset(if slant then math.floor(h * 0.06) else 0, -1)
	end]], [[		row.Position = UDim2.fromOffset(if slant then math.floor(h * 0.06) else 0, -1)
		if body:GetAttribute("Art12") then
			local ah = body:GetAttribute("ArtH") or 293
			body.SliceScale = math.max(0.01, h / ah)
			row.Position = UDim2.fromOffset(if slant then math.floor(h * 0.04) else 0, -math.floor(h * 0.04))
		end
	end
	if art12 then body:SetAttribute("ArtH", art12.h) end
	slab:SetAttribute("Style12", style)]] },
	{ [[-- Kit.SlantTag(text, style, props): a LIMITED / NEW! tag: the slanted plate (no stripes), white heavy italic word.
function Kit.SlantTag(text: string, style: string, props: { [string]: any }?)
	local tag, setText = Kit.Slab(style, props, { text = text, label = true, textScale = 0.66 })
	for _, n in ipairs({ "Lip", "Body" }) do
		local p = tag:FindFirstChild(n)
		if p and p.Image ~= "" then p.Image = SLAB_ART.tag end
	end]], [[-- Kit.SlantTag(text, style, props): a LIMITED / NEW! tag: the slanted plate (no stripes), white heavy italic word.
function Kit.SlantTag(text: string, style: string, props: { [string]: any }?)
	local tag, setText = Kit.Slab(style, props, { text = text, label = true, textScale = 0.6, tag12 = true })
	for _, n in ipairs({ "Lip", "Body" }) do
		local p = tag:FindFirstChild(n)
		if p and p.Image ~= "" and not p:GetAttribute("Art12") then p.Image = SLAB_ART.tag end
	end]] },
	{ [[	Grey = { "#8A93A3", "#5F6878", "#1A1E26", "#3A404C" },]], [[	Grey = { "#8A93A3", "#5F6878", "#1A1E26", "#3A404C" },
	BlueHalf = { "#3FA2FF", "#1C6FE0", "#06204A", "#0E3F8A" }, -- (v12)
	GoldHalf = { "#FFE654", "#FFC000", "#452300", "#B07A00" },]] },
	{ [[local SLAB_STYLE = {]], [[-- (v12 art) the ChatGPT pieces (owner: "the buy has some sort of gradient so i think we need to get the button from
-- chatgpt"): rect = SliceCenter in the stored image, h = its height. Slants only widen (SliceScale = height / h).
local SLAB_ART12 = {
	Gold = { id = "rbxassetid://124080787163124", rect = Rect.new(110, 140, 890, 150), h = 293 },
	Green = { id = "rbxassetid://81810380973843", rect = Rect.new(110, 140, 890, 150), h = 293 },
	Grey = { id = "rbxassetid://130655415693716", rect = Rect.new(110, 140, 890, 150), h = 293 },
	Red = { id = "rbxassetid://99187856891855", rect = Rect.new(70, 85, 467, 95), h = 182 },
	Navy = { id = "rbxassetid://117860845653276", rect = Rect.new(70, 85, 450, 95), h = 182 },
	-- (owner, cane packs: "blade ball style buttons but less slanted") half the slant, blue + yellow
	BlueHalf = { id = "rbxassetid://88787690136424", rect = Rect.new(95, 140, 905, 150), h = 293 },
	GoldHalf = { id = "rbxassetid://88004561154309", rect = Rect.new(95, 140, 905, 150), h = 293 },
}
Kit.SlabArt12 = SLAB_ART12
Kit.GiftArt12 = { tile = "rbxassetid://110341662259556", icon = "rbxassetid://109046595084063" }
-- Kit.SetSlabStyle(slab, style): repaint a Kit.Slab (Gold buy -> Green owned -> Grey sold out)
function Kit.SetSlabStyle(slab: GuiObject, style: string)
	local body = slab:FindFirstChild("Body")
	local a = SLAB_ART12[style]
	if body and body:GetAttribute("Art12") and a then
		body.Image, body.SliceCenter = a.id, a.rect
		body:SetAttribute("ArtH", a.h)
	end
	slab:SetAttribute("Style12", style)
end
local SLAB_STYLE = {]] },
	{ [[-- (v10 slab end)]], [[-- Kit.GiftTile(props, opts): the square yellow Gift tile (ChatGPT art): a gift box icon, "Gift" under it. An ImageButton.
function Kit.GiftTile(props: { [string]: any }?, opts: { [string]: any }?)
	props = props or {}
	opts = opts or {}
	local z = props.ZIndex or 1
	props.BackgroundTransparency, props.AutoButtonColor = 1, false
	props.Image, props.ScaleType = Kit.GiftArt12.tile, Enum.ScaleType.Fit
	local tile = New("ImageButton", props)
	New("ImageLabel", { Name = "Icon", BackgroundTransparency = 1, Image = Kit.GiftArt12.icon, ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.1), Size = UDim2.fromScale(0.52, 0.5), ZIndex = z + 1, Parent = tile })
	local word = New("TextLabel", { Name = "Text", BackgroundTransparency = 1, Text = opts.text or "Gift", TextColor3 = Color3.new(1, 1, 1),
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.9), Size = UDim2.fromScale(0.9, 0.3), ZIndex = z + 1, Parent = tile })
	local ok, UIFonts = pcall(require, script.Parent:WaitForChild("UIFonts"))
	local f = if ok and UIFonts.Display then UIFonts.Display else Font.fromEnum(Enum.Font.FredokaOne)
	word.FontFace = Font.new(f.Family, Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
	word:SetAttribute("KeepColor", true)
	word:SetAttribute("AllowSmall", true)
	local ws = New("UIStroke", { Name = "TextStroke", Color = Color3.fromHex("#452300"), LineJoinMode = Enum.LineJoinMode.Round, Parent = word })
	local function size()
		local h = tile.AbsoluteSize.Y
		local sc, g = 1, tile.Parent
		while g and g:IsA("GuiBase2d") do
			local u = g:FindFirstChildOfClass("UIScale")
			if u then sc *= u.Scale end
			g = g.Parent
		end
		h = if sc > 0 then h / sc else h
		word.TextSize = math.max(12, math.floor(h * 0.24))
		ws.Thickness = math.max(1.4, word.TextSize * 0.1)
	end
	tile:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	task.defer(size)
	local scale = New("UIScale", { Name = "PressScale", Parent = tile })
	local TS = game:GetService("TweenService")
	tile.MouseButton1Down:Connect(function() TS:Create(scale, TweenInfo.new(0.06), { Scale = 0.93 }):Play() end)
	tile.MouseButton1Up:Connect(function() TS:Create(scale, TweenInfo.new(0.08, Enum.EasingStyle.Back), { Scale = 1 }):Play() end)
	tile.MouseLeave:Connect(function() scale.Scale = 1 end)
	return tile
end
-- (v10 slab end)]] },
	{ [[function Kit.SetTagColor(tag: GuiObject, color: Color3)]], [[-- (v12 fancy) (7 Dec, owner: "for the NORTH STAR title we should make it have a color like white then red then white ...
-- like a peppermint color so that it looks more special and also it should glow rainbow that rotates around outside the
-- outline of the text ... and also CUSTOM LIFT VFX should be rainbow gradient color that moves like a conveyor animation")
-- Kit.FancyTitle(label, opts): stripes on the words (opts.style peppermint / ice / gold, opts.bands 7, opts.rotation -25)
-- and, unless opts.glow == false, a rainbow ring: a copy of the words behind them (in a Folder beside the label, so a list
-- layout never sees it) with a thick stroke in a rotating rainbow. Kit.FancyOff(label) puts the label back.
-- Kit.ConveyorText(label): a rainbow that slides along the words. One RenderStepped drives them all, only on screen;
-- Reduced Motion = a still rainbow.
local fancy12 = {}
local function shown12(gui: GuiObject): boolean
	if not gui.Parent or not gui.Visible or gui.AbsoluteSize.X <= 0 then return false end
	local lc = gui:FindFirstAncestorWhichIsA("LayerCollector")
	if not lc or not lc.Enabled then return false end
	local at = gui.Parent
	while at and not at:IsA("LayerCollector") do
		if at:IsA("GuiObject") and not at.Visible then return false end
		at = at.Parent
	end
	return true
end
local function rainbow12(phase: number, n: number)
	local kp = {}
	for i = 0, n do
		local t = i / n
		table.insert(kp, ColorSequenceKeypoint.new(t, Color3.fromHSV((t + phase) % 1, 0.7, 1)))
	end
	return ColorSequence.new(kp)
end
local function stripes12(a: Color3, b: Color3, n: number)
	local kp, eps = {}, 0.002
	for i = 0, n - 1 do
		local c = if i % 2 == 0 then a else b
		table.insert(kp, ColorSequenceKeypoint.new(if i == 0 then 0 else i / n + eps, c))
		table.insert(kp, ColorSequenceKeypoint.new(if i == n - 1 then 1 else (i + 1) / n, c))
	end
	return ColorSequence.new(kp)
end
local STYLE12 = {
	peppermint = { Color3.fromHex("#FFFFFF"), Color3.fromHex("#E8202A") },
	ice = { Color3.fromHex("#FFFFFF"), Color3.fromHex("#4FC3FF") },
	gold = { Color3.fromHex("#FFF6C2"), Color3.fromHex("#E9A90E") },
}
local loop12 = nil
local function start12()
	if loop12 then return end
	loop12 = game:GetService("RunService").RenderStepped:Connect(function(dt)
		local still = Theme.ReducedMotion()
		for label, st in pairs(fancy12) do
			if not label.Parent then
				fancy12[label] = nil
			elseif st.on and not still and shown12(label) then
				st.t += dt
				if st.ring then st.ring.Rotation = (st.t * 120) % 360 end -- (a turn every 3 s)
				if st.conveyor then st.conveyor.Color = rainbow12((-st.t / 2) % 1, 8) end -- (a full rainbow every 2 s)
			end
		end
	end)
end
local function scaleOf12(gui: Instance): number
	local k, at = 1, gui
	while at and at:IsA("GuiBase2d") do
		local s = at:FindFirstChildOfClass("UIScale")
		if s then k *= s.Scale end
		at = at.Parent
	end
	return math.max(k, 0.01)
end
local COPY12 = { "Text", "FontFace", "TextSize", "TextScaled", "TextWrapped", "RichText", "Size", "Position", "AnchorPoint",
	"TextXAlignment", "TextYAlignment", "AutomaticSize", "Visible", "Rotation", "LayoutOrder" }
function Kit.FancyTitle(label: TextLabel, opts: { [string]: any }?)
	opts = opts or {}
	local st = fancy12[label]
	if not st then
		st = { t = 0, off = {} }
		fancy12[label] = st
		local pair = STYLE12[opts.style or "peppermint"] or STYLE12.peppermint
		st.fill = New("UIGradient", { Name = "Fancy12", Rotation = opts.rotation or -25, Color = stripes12(pair[1], pair[2], opts.bands or 7), Parent = label })
		if opts.glow ~= false then
			local stroke = label:FindFirstChild("TextStroke") or label:FindFirstChildOfClass("UIStroke")
			local holder = New("Folder", { Name = "Glow12_" .. label.Name, Parent = label.Parent })
			local ring = New("TextLabel", { Name = "Ring12", BackgroundTransparency = 1, TextColor3 = Color3.fromHex("#101019"), Parent = holder })
			ring:SetAttribute("KeepColor", true)
			ring:SetAttribute("AllowSmall", true)
			local rs = New("UIStroke", { Name = "RingStroke", LineJoinMode = Enum.LineJoinMode.Round, Color = Color3.new(1, 1, 1), Transparency = 0.15, Parent = ring })
			st.ring = New("UIGradient", { Name = "Rainbow", Color = rainbow12(0, 8), Parent = rs })
			st.holder = holder
			local busy = false
			local function sync()
				if busy then return end
				busy = true
				for _, p in ipairs(COPY12) do
					if ring[p] ~= label[p] then ring[p] = label[p] end
				end
				ring.Visible = label.Visible and st.on
				ring.ZIndex = math.max(1, label.ZIndex - 1)
				local h = if label.TextScaled then label.AbsoluteSize.Y / scaleOf12(label) * 0.8 else label.TextSize
				rs.Thickness = (if stroke and stroke:IsA("UIStroke") then stroke.Thickness else 2) + math.max(3, h * 0.12)
				busy = false
			end
			st.sync = sync
			label.Changed:Connect(function(p) if p ~= "AbsolutePosition" then sync() end end)
			ring.Changed:Connect(function(p) if p == "FontFace" or p == "TextSize" then task.defer(sync) end end) -- (the game's text pass must not re-font the ring)
			if stroke and stroke:IsA("UIStroke") then stroke.Changed:Connect(sync) end
		end
	end
	if not st.on then
		st.on = true
		for _, ch in ipairs(label:GetChildren()) do
			if ch:IsA("UIGradient") and ch ~= st.fill and ch.Enabled then ch.Enabled = false table.insert(st.off, ch) end
		end
		st.fill.Enabled = true
		st.oldColor = label.TextColor3
		label.TextColor3 = Color3.new(1, 1, 1)
		label:SetAttribute("KeepColor", true)
		if st.sync then st.sync() end
	end
	start12()
	return label
end
function Kit.FancyOff(label: TextLabel)
	local st = fancy12[label]
	if not st or not st.on then return end
	st.on = false
	if st.fill then st.fill.Enabled = false end
	for _, g in ipairs(st.off) do if g.Parent then g.Enabled = true end end
	st.off = {}
	if st.oldColor then label.TextColor3 = st.oldColor end
	if st.sync then st.sync() end
end
function Kit.ConveyorText(label: TextLabel)
	local st = fancy12[label]
	if st then return label end
	st = { t = 0, on = true, off = {} }
	for _, ch in ipairs(label:GetChildren()) do
		if ch:IsA("UIGradient") then ch.Enabled = false end
	end
	label.TextColor3 = Color3.new(1, 1, 1)
	label:SetAttribute("KeepColor", true)
	local s = label:FindFirstChild("TextStroke") or label:FindFirstChildOfClass("UIStroke")
	if s and s:IsA("UIStroke") then s.Color, s.Transparency = Color3.fromHex("#101019"), 0 end
	st.conveyor = New("UIGradient", { Name = "Conveyor12", Color = rainbow12(0, 8), Parent = label })
	fancy12[label] = st
	start12()
	return label
end
-- (v12 fancy end)
function Kit.SetTagColor(tag: GuiObject, color: Color3)]] },
}))

-- 2) StoreClient: TRY code out; lime buy slabs + gift tiles on the aura cards; peppermint / conveyor on the feature card;
-- the tapped panel's title is peppermint while it shows NORTH STAR
local store = game.StarterPlayer.StarterPlayerScripts.StoreClient
do
	local src = store.Source
	local a = string.find(src, "\t-- TRY: the window steps aside", 1, true)
	local endMark = "\t\tUIBus.OpenShop:Fire(\"Auras\", card.entry.item.key)\n\tend\n"
	local b1, b2 = string.find(src, endMark, a or 1, true)
	assert(a and b1 and b1 - a < 4000, "TRY block not found")
	local tryBlock = src:sub(a, b2)
	table.insert(writes, patch(store, {
		{ [[	local GLOW10 = "rbxassetid://81131895241307"]], [[	local GLOW10 = "rbxassetid://81131895241307"
	-- (v12 glow) Roblox's UI glow = UIShadow (BlurRadius UDim, Color, Offset UDim2, Spread UDim2, Transparency), gold, no
	-- offset, round the feature card; it breathes in the card's 3.2 s loop (Reduced Motion: still)
	local function GLOW12_SETUP(sh)
		pcall(function()
			sh.Color = Color3.fromHex("#FFB21C")
			sh.Transparency = 0.3
			sh.BlurRadius = UDim.new(0, 16)
			sh.Offset = UDim2.new()
			sh.Spread = UDim2.fromOffset(3, 3)
		end)
	end
	local function GLOW12_PULSE(sh)
		pcall(function()
			TS10:Create(sh, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true), { Transparency = 0.02 }):Play()
		end)
	end]] },
		{ tryBlock, [[	-- (7 Dec, owner: "we should remove TRY"; founder confirmed) the TRY try-on is gone
	-- (v12 gift) a gift tile on every aura card and beside the feature card's Buy slab. It opens the shared gift window
	-- (create-products' GiftPicker.Open(kind, key, {back})) and shows only when Monetization.Giftable(kind, key) says so,
	-- so a tile never does nothing (hidden until that flow exists).
	local function giftLive12(kind: string, key: string?): boolean
		local fn = key and rawget(Monetization, "Giftable")
		if type(fn) ~= "function" then return false end
		if not Shared:FindFirstChild("UI") or not Shared.UI:FindFirstChild("GiftPicker") then return false end
		local ok, yes = pcall(fn, kind, key)
		return ok and yes == true
	end
	local function giftTile12(parent: Instance, kind: string, key: string?, size: number, back: string?)
		local g = parent:FindFirstChild("Gift12")
		if not g then
			g = Kit.GiftTile({ Name = "Gift12", ZIndex = 11, Size = UDim2.fromOffset(size, size), Parent = parent })
			g.Activated:Connect(function()
				local k, kd = g:GetAttribute("Key"), g:GetAttribute("Kind")
				if not k then return end
				local ok, GiftPicker = pcall(require, Shared.UI.GiftPicker)
				if not ok then return end
				local backKey = g:GetAttribute("Back")
				modal.close()
				GiftPicker.Open(kd, k, { back = function() UIBus.OpenShop:Fire("Auras", backKey) end })
			end)
		end
		g:SetAttribute("Key", key)
		g:SetAttribute("Kind", kind)
		g:SetAttribute("Back", back)
		g.Size = UDim2.fromOffset(size, size)
		g.Visible = giftLive12(kind, key)
		return g
	end
]] },
		{ [[			local priceH = if short then 22 else math.max(24, math.floor(H * 0.16))
			if btn and btn.Visible and not owned10 then
				btn.AnchorPoint, btn.Position, btn.Size = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -y), UDim2.new(1, -12, 0, priceH)
				btn.ZIndex = 9
				if not btn:FindFirstChild("Stripes10") then -- (in a Folder: the button's list layout never sees it)
					local f = New("Folder", { Name = "Stripes10", Parent = btn })
					New("ImageLabel", { Name = "Art", BackgroundTransparency = 1, Image = Kit.SlabArt.bar, ScaleType = Enum.ScaleType.Stretch,
						Size = UDim2.fromScale(1, 1), ZIndex = 10, Parent = f })
				end
				y += priceH + 3
			end]], [[			-- (v12, owner: every price button is the Blade Ball buy slab) a lime slanted slab "Buy [R$] 180" ("[R$] 180" on a
			-- narrow card); the old rounded price button stays hidden for good
			local priceH = if short then 24 else math.max(26, math.floor(H * 0.17))
			local pass12 = entry.item.pass and Monetization.PassByKey[entry.item.pass]
			local price12 = pass12 and pass12.price
			if btn then
				btn.Visible = false
				if not btn:GetAttribute("Hidden12") then
					btn:SetAttribute("Hidden12", true)
					btn:GetPropertyChangedSignal("Visible"):Connect(function() if btn.Visible then btn.Visible = false end end)
				end
			end
			local slab12 = tile:FindFirstChild("Buy12")
			if not slab12 then
				local setS
				slab12, setS = Kit.Slab("Green", { Name = "Buy12", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.new(1, -10, 0, priceH), ZIndex = 9, Parent = tile }, { text = "Buy", robux = 0 })
				card.setBuy12 = setS
				slab12.Activated:Connect(function() if card.pick then card.pick() end end)
			end
			local showBuy = price12 ~= nil and not owned10
			slab12.Size, slab12.Position, slab12.Visible = UDim2.new(1, -10, 0, priceH), UDim2.new(0.5, 0, 1, -y), showBuy
			if showBuy then
				card.setBuy12(if W < 118 then "" else "Buy", price12)
				y += priceH + 3
			end
			local gs = if short then 24 else math.max(26, math.floor(W * 0.19))
			local gift = giftTile12(tile, "pass", entry.item.pass, gs, entry.item.key)
			gift.AnchorPoint, gift.Position = Vector2.new(1, 0), UDim2.new(1, -5, 0, 5)]] },
		{ [[		slab.Size, slab.Position, slab.Visible = UDim2.new(1, -12, 0, slabH), UDim2.new(0.5, 0, 1, -7), true]],
		  [[		-- (v12) the feature card's square Gift tile sits beside the Buy slab, a little taller (only while the gift flow is live)
		local gsz = slabH + 4
		local fgift = giftTile12(tile, "limited", lim.key, gsz, entry.item.key)
		fgift.AnchorPoint, fgift.Position = Vector2.new(1, 1), UDim2.new(1, -5, 1, -5)
		local giftW = if fgift.Visible then gsz + 3 else 0
		slab.AnchorPoint = Vector2.new(0, 1)
		slab.Size, slab.Position, slab.Visible = UDim2.new(1, -9 - giftW, 0, slabH), UDim2.new(0, 4, 1, -7), true]] },
		{ [[		local slabH = math.max(30, math.floor(H * 0.14))]], [[		local slabH = math.max(34, math.floor(H * 0.15)) -- (v12: the target's big Buy)]] },
		{ [[		card.setSlab10(slabWord, if slabWord == "Buy" then lim.price else nil)]], [[		card.setSlab10(slabWord, if slabWord == "Buy" then lim.price else nil)
		Kit.SetSlabStyle(slab, if serial then "Green" elseif slabWord == "Buy" then "Gold" else "Grey") -- (v12 art)]] },
		{ [[		local tagH = math.max(20, math.floor(H * 0.075))
		local tag = tile:FindFirstChild("Tag10")
		if not tag then
			tag = Kit.SlantTag("LIMITED", "Red", { Name = "Tag10", Position = UDim2.fromOffset(-4, 8), Size = UDim2.fromOffset(100, 20), ZIndex = 9, Parent = tile })
		end
		tag.Size, tag.Visible = UDim2.fromOffset(math.floor(W * 0.44), tagH), true
		local timer = tile:FindFirstChild("Timer10")
		if not timer then
			timer = New("Frame", { Name = "Timer10", BackgroundColor3 = Color3.fromHex("#142F5C"), AnchorPoint = Vector2.new(1, 0), ZIndex = 9, Parent = tile }, {
				New("UICorner", { CornerRadius = UDim.new(0, 5) }),
				New("UIStroke", { Color = Color3.fromHex("#070F1F"), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
			})
			label(timer, "T", 16, WHITE10, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 10 })
		end
		timer.T.Size = UDim2.fromScale(1, 1)
		timer.Size, timer.Position = UDim2.fromOffset(math.floor(W * 0.36), tagH), UDim2.new(1, -7, 0, 8)
		timer.T.TextSize = math.max(14, math.floor(tagH * 0.66))
		timer.Visible = state == "on" and serial == nil]], [[		-- (v12, owner: "the LIMITED should be exactly like the 2nd one and same for the time too") the red LIMITED tag top-left
		-- and the navy timer tag top-right are the ChatGPT slanted pieces with white heavy italic words; the time is our real end
		local tagH = math.max(22, math.floor(H * 0.085))
		local tag = tile:FindFirstChild("Tag10")
		if not tag then
			tag = Kit.SlantTag("LIMITED", "Red", { Name = "Tag10", Size = UDim2.fromOffset(100, 22), ZIndex = 9, Parent = tile })
		end
		tag.Position, tag.Size, tag.Visible = UDim2.fromOffset(4, 5), UDim2.fromOffset(math.floor(W * 0.47), tagH), true
		local timer = tile:FindFirstChild("Timer10")
		if timer and not timer:GetAttribute("Art12") then timer:Destroy() timer = nil end
		if not timer then
			local setT
			timer, setT = Kit.SlantTag("", "Navy", { Name = "Timer10", AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(90, 22), ZIndex = 9, Parent = tile })
			timer:SetAttribute("Art12", true)
			card.setTimer12 = setT
		end
		timer.Size, timer.Position = UDim2.fromOffset(math.floor(W * 0.4), tagH), UDim2.new(1, -4, 0, 5)
		timer.Visible = state == "on" and serial == nil]] },
		{ [[				if modal.isOpen() and card.timer10 and card.timer10.Visible then card.timer10.T.Text = timeLeft(lim) end]],
		  [[				if modal.isOpen() and card.timer10 and card.timer10.Visible and card.setTimer12 then card.setTimer12(timeLeft(lim)) end]] },
		{ [[		timer.T.Text = timeLeft(lim)
	end]], [[		if card.setTimer12 then card.setTimer12(timeLeft(lim)) end
	end]] },
		{ [[		local nsz = math.max(20, math.floor(H * 0.085))]], [[		local nsz = math.max(24, math.floor(math.min(W * 0.16, H * 0.12))) -- (v12, owner: "the NORTH STAR text should be bigger")]] },
		{ [[		local psz = math.max(15, math.floor(H * 0.05))]], [[		local psz = math.max(15, math.floor(H * 0.058))]] },
		{ [[		glow.ImageColor3, glow.ImageTransparency = edge, if feature then 0.35 else 0.6]], [[		glow.ImageColor3, glow.ImageTransparency = edge, if feature then 0.35 else 0.6
		-- (v12 frame, owner: "the outline / frame color design exactly the same with our one having the glow") the feature card:
		-- a thick gold-to-orange frame, a light inner rim, and a Roblox UI glow (UIShadow) that breathes with the card
		if feature then
			stroke.Color, stroke.Thickness = WHITE10, math.max(4, math.floor(W * 0.022 + 0.5))
			if not stroke:FindFirstChild("Gold12") then
				New("UIGradient", { Name = "Gold12", Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromHex("#FFF27A")),
					ColorSequenceKeypoint.new(0.45, Color3.fromHex("#FFC21C")), ColorSequenceKeypoint.new(1, Color3.fromHex("#FF8A00")) }), Parent = stroke })
			end
			card.edge10 = WHITE10
			local tc = tile:FindFirstChildOfClass("UICorner")
			if not tile:FindFirstChild("Rim12") then
				New("Frame", { Name = "Rim12", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1, -4, 1, -4), ZIndex = 7, Parent = tile }, {
					New("UICorner", { CornerRadius = if tc then tc.CornerRadius else UDim.new(0, 8) }),
					New("UIStroke", { Color = Color3.fromHex("#FFF6C8"), Thickness = 1.5, Transparency = 0.3 }),
				})
			end
			if not tile:FindFirstChild("Glow12") then
				local ok, sh = pcall(Instance.new, "UIShadow")
				if ok and sh then
					sh.Name = "Glow12"
					GLOW12_SETUP(sh)
					sh.Parent = tile
				end
			end
		end]] },
		{ [[			e.Thickness = math.max(2, math.floor(c.cell.Size.X.Offset * 0.015 + 0.5)) + (if isPicked then 1 else 0)]],
		  [[			e.Thickness = (if e:FindFirstChild("Gold12") then math.max(4, math.floor(c.cell.Size.X.Offset * 0.022 + 0.5))
				else math.max(2, math.floor(c.cell.Size.X.Offset * 0.015 + 0.5))) + (if isPicked then 1 else 0)]] },
		{ [[						if gl then TS10:Create(gl, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true), { ImageTransparency = 0.12 }):Play() end]],
		  [[						if gl then TS10:Create(gl, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true), { ImageTransparency = 0.12 }):Play() end
						local sh12 = tile:FindFirstChild("Glow12")
						if sh12 then GLOW12_PULSE(sh12) end]] },
		{ [[			local t = label(lift, "Word", lsz, WHITE10, { AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Text = "CUSTOM LIFT VFX", ZIndex = 8 })
			New("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, WHITE10), ColorSequenceKeypoint.new(0.5, WHITE10),
				ColorSequenceKeypoint.new(1, GOLD10) }), Parent = t })]], [[			local t = label(lift, "Word", lsz, WHITE10, { AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Text = "CUSTOM LIFT VFX", ZIndex = 8 })
			Kit.ConveyorText(t) -- (v12: the rainbow conveyor)]] },
		{ [[		label(L, "Name10", nsz, WHITE10, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -y), TextXAlignment = Enum.TextXAlignment.Center,
			Text = "NORTH STAR", Visible = true, ZIndex = 8 })]], [[		local nm12 = label(L, "Name10", nsz, WHITE10, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -y), TextXAlignment = Enum.TextXAlignment.Center,
			Text = "NORTH STAR", Visible = true, ZIndex = 8 })
		Kit.FancyTitle(nm12, { style = "peppermint" }) -- (v12: peppermint + the rainbow ring)]] },
		{ [[	refresh = function()
		refreshOld10()]], [[	refresh = function()
		refreshOld10()
		-- (v12) the tapped panel's title is peppermint with the rainbow ring while it shows NORTH STAR
		if heroName.Visible and heroName.Text == "NORTH STAR" then Kit.FancyTitle(heroName, { style = "peppermint" }) else Kit.FancyOff(heroName) end]] },
	}))
end

-- 3) AuraStandClient: the board's NORTH STAR title peppermint + ring, CUSTOM LIFT VFX the conveyor
table.insert(writes, patch(game.StarterPlayer.StarterPlayerScripts.AuraStandClient, {
	{ [[	if title then title.Position, title.Size = UDim2.fromScale(0.5, 0.115), UDim2.fromScale(0.9, 0.17) end
	boardLine(frame, "Lift10", "CUSTOM LIFT VFX", 0.355, 0.085, white)
	local lift = frame.Lift10
	if not lift:FindFirstChild("Gold") then
		local g = Instance.new("UIGradient")
		g.Name, g.Rotation = "Gold", 90
		g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, white), ColorSequenceKeypoint.new(0.5, white), ColorSequenceKeypoint.new(1, gold) })
		g.Parent = lift
	end]], [[	if title then
		title.Position, title.Size = UDim2.fromScale(0.5, 0.115), UDim2.fromScale(0.9, 0.17)
		if Kit.FancyTitle and string.upper(title.Text) == "NORTH STAR" then Kit.FancyTitle(title, { style = "peppermint" }) end -- (v12)
	end
	boardLine(frame, "Lift10", "CUSTOM LIFT VFX", 0.355, 0.085, white)
	if Kit.ConveyorText then Kit.ConveyorText(frame.Lift10) end -- (v12: the rainbow conveyor)]] },
}))


-- 4) AdventClient (owner, cane pack row): the packs and the Holiday Pass are ~20% taller half-slant slabs (blue / yellow);
-- the value labels have no plate: heavy italic words, a soft glow (UIShadow) and the rainbow conveyor, pinned to the
-- button's top-right corner, 65% above its top and 25% past its right edge
table.insert(writes, patch(game.StarterPlayer.StarterPlayerScripts.AdventClient, {
	{ [[		Size = UDim2.new(1, 0, 0, 26), Parent = rewardsPage }, {
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 6),]], [[		Size = UDim2.new(1, 0, 0, 31), Parent = rewardsPage }, {
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 12),]] },
	{ [[			local button = Kit.Button("Quiet", "+" .. Kit.Format(product.canes) .. "  R$ " .. product.price, { Name = key, LayoutOrder = order, Parent = packRow },
				{ height = 26, width = if key == "Canes150" then 108 else 126, textSize = 12 })]],
	  [[			-- (v12, owner: "slightly taller ... blade ball style buttons but less slanted") the half-slant ChatGPT slab, blue
			local button = Kit.Slab("BlueHalf", { Name = key, LayoutOrder = order, Size = UDim2.fromOffset(if key == "Canes150" then 112 else 132, 31), Parent = packRow },
				{ text = "+" .. Kit.Format(product.canes), robux = product.price, textScale = 0.5 })]] },
	{ [[					-- (v11, owner: the labels read as the Gingerbread / Frost Titan cards' own) a slanted kit tag ON the pack button's
					-- top edge, its lower part over the button, so it belongs to the pack
					local vtag = Kit.SlantTag("+" .. pct .. "% " .. (best and "BEST VALUE" or "BONUS"), best and "Gold" or "Green",
						{ Name = "ValueTag", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, 4), Size = UDim2.fromOffset(best and 110 or 80, 16), ZIndex = 8, Parent = holder })
					-- (the plate fits its words, never wider than the pack button)
					local function fitTag()
						local word = vtag:FindFirstChild("Text", true)
						local k = if vtag.AbsoluteSize.Y > 0 then vtag.AbsoluteSize.Y / 16 else 0
						if word and word:IsA("TextLabel") and k > 0 and word.TextBounds.X > 0 then
							vtag.Size = UDim2.fromOffset(math.min(124, math.ceil(word.TextBounds.X / k) + 18), 16)
						end
					end
					vtag:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() task.defer(fitTag) end)
					task.defer(fitTag)]],
	  [[					-- (v12, owner: "the 10% bonus and 30% best value to not have any frame and instead have glow and rainbow conveyor
					-- text animation vfx and the texts should be at like the top right corner 65% outside the frame to the top and 25%
					-- outside frame to the right") no plate: heavy italic words, a soft glow, the rainbow conveyor (Kit.ConveyorText)
					local vtag = Kit.Text({ Name = "ValueTag", Text = "+" .. pct .. "% " .. (best and "BEST VALUE" or "BONUS"), Font = "Chunky", TextSize = 15,
						TextColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.75, 0.65), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(0, 17),
						AutomaticSize = Enum.AutomaticSize.X, ZIndex = 9, Parent = holder })
					vtag:SetAttribute("AllowSmall", true)
					vtag:SetAttribute("KeepColor", true)
					local f = vtag.FontFace
					vtag.FontFace = Font.new(f.Family, Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
					New("UIStroke", { Name = "TextStroke", Color = Color3.fromHex("#101019"), Thickness = 2, LineJoinMode = Enum.LineJoinMode.Round, Parent = vtag })
					if Kit.ConveyorText then Kit.ConveyorText(vtag) end
					local okS, sh = pcall(Instance.new, "UIShadow")
					if okS and sh then
						pcall(function()
							sh.Name = "Glow12"
							sh.Color = if best then Color3.fromHex("#FFD43B") else Color3.fromHex("#8CFF3A")
							sh.Transparency = 0.35
							sh.BlurRadius = UDim.new(0, 8)
							sh.Offset = UDim2.new()
							sh.Mode = Enum.ApplyShadowMode.Text -- (the glow hugs the letters)
						end)
						sh.Parent = vtag
					end]] },
	{ [[		local holiday = Kit.Button("Gold", "HOLIDAY PASS x2  R$ " .. pass.price, { Name = "HolidayPass", LayoutOrder = 9, Parent = packRow },
			{ height = 26, width = 168, textSize = 12 })]],
	  [[		local holiday = Kit.Slab("GoldHalf", { Name = "HolidayPass", LayoutOrder = 9, Size = UDim2.fromOffset(178, 31), Parent = packRow },
			{ text = "HOLIDAY PASS x2", robux = pass.price, textScale = 0.5 }) -- (v12: the half-slant yellow slab)]] },
}))

for _, w in ipairs(writes) do w() end
-- (v12 art) the North Star card art re-graded (owner: "more contrast and saturation and brightness")
local swapped = {}
for _, scr in ipairs(game:GetDescendants()) do
	if scr:IsA("LuaSourceContainer") and not scr:IsDescendantOf(game:GetService("Players")) and string.find(scr.Source, "131576084462750", 1, true) then
		local s2 = string.gsub(scr.Source, "131576084462750", "108171720782839")
		SES:UpdateSourceAsync(scr, function() return s2 end)
		table.insert(swapped, scr.Name)
	end
end
return "v12b applied; art swapped in: " .. table.concat(swapped, ", ")

-- APPLIED 7 Dec (v3050) in 3 runs (Kit / StoreClient / Stand+Advent+art swap), then these follow-up fixes in Studio:
--  * Kit.FancyTitle fit(): stripes + ring rainbow squeezed to the words' width (squeeze12) and the stripe angle set to
--    atan(tan(25 deg) * height / width): Roblox turns a gradient in the label's own 0-1 square, so -25 on a wide label only
--    striped the middle letters (on screen about -6 deg here).
--  * Kit.ConveyorText / FancyTitle: each UIStroke gets a white UIGradient "Ink12" (a label's gradient also tints its outline).
--  * Value labels: UIShadow Text mode does not draw on stroked text, so a plain copy (GlowCopy, glow colour, no stroke)
--    sits under the words and carries two shadows (blur 12 spread 3 + blur 5 spread 1). Box = ValueBox (AutomaticSize X).
--  * Cane row: padding 22, packs 106/126/126, Holiday 166 (632 overflowed the 612 row).
--  * Feature card glow: UIShadow transparency 0.05, blur 18, spread 5; pulse to 0.45 and back.
