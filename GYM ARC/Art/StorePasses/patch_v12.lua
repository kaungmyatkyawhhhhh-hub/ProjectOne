-- 7 Dec 2026, store-design worker, v12 (owner via founder):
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
			g = Kit.Button("Gold", "", { Name = "Gift12", ZIndex = 11, Parent = parent }, { width = size, height = size, icon = "gift" })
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
		  [[		-- (v12) the feature card's gift tile sits beside the Buy slab (only while the gift flow is live)
		local fgift = giftTile12(tile, "limited", lim.key, slabH, entry.item.key)
		fgift.AnchorPoint, fgift.Position = Vector2.new(1, 1), UDim2.new(1, -6, 1, -7)
		local giftW = if fgift.Visible then slabH + 6 else 0
		slab.AnchorPoint = Vector2.new(0, 1)
		slab.Size, slab.Position, slab.Visible = UDim2.new(1, -12 - giftW, 0, slabH), UDim2.new(0, 6, 1, -7), true]] },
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

for _, w in ipairs(writes) do w() end
return "v12 applied"
