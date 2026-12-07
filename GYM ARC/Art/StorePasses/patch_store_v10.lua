-- v10 (7 Dec, founder: Blade Ball buttons/labels build, approved paintovers Research/shop_buttons_2026-12-07): aura cards =
-- the art fills the card + rarity edge + glow, outlined name + ONE gold boost line, slim green striped price; the North Star
-- feature card = LIMITED tag, real timer, CUSTOM LIFT VFX, real stock + bar, gold slanted Buy slab + green TRY (the lift VFX).
-- Needs patch_kit_v10.lua first (Kit.Slab / Kit.SlantTag). Re-runnable.
-- APPLIED 7 Dec (saved v3030) with these follow-up string patches on top (the place holds the final source):
--  * the price-bar stripes sit in a Folder "Stripes10" (the Kit button's UIListLayout pushed "180" off the edge)
--  * label() makes Kit.Text + Kit.Fit labels (AllowSmall, KeepColor): the game's text pass re-fonted and wrapped raw TextLabels;
--    label(parent, name, size, color, props, plain, min): plain = the kit's Chunky (narrower) for the boost line
--  * L10 padding 5/4; phone card: ALL STATS -> ALL, a boost longer than 8 chars drops its icon, size 15 min 14
--  * TRY: AuraPreview = Auras.ById[id].vfx ("north_star"), every on ScreenGui except Store/TouchGui hidden during the try,
--    a green "TRYING: NORTH STAR LIFT VFX" SlantTag at the top
local s = game.StarterPlayer.StarterPlayerScripts.StoreClient
local src = s.Source
local MARK = "-- an aura: the Inventory window's Auras tab, on that aura\nlocal function openAura(entry)"
assert(select(2, src:gsub(MARK:gsub("%p", "%%%0"), "")) == 1, "marker")
do -- (re-apply: take the earlier v10 block out first)
	local a = src:find("do -- (7 Dec v10", 1, true)
	if a then
		local b = src:find(MARK, a, true)
		src = src:sub(1, a - 1) .. src:sub(b)
	end
end
local BLOCK = [==[
do -- (7 Dec v10, founder: Blade Ball buttons/labels, approved paintovers) aura cards + the North Star feature card + TRY
	local UIFonts10 = require(Shared.UI.UIFonts)
	local TS10 = game:GetService("TweenService")
	local WHITE10, INK10, GOLD10 = Color3.new(1, 1, 1), Color3.fromHex("#101019"), Color3.fromHex("#FFD43B")
	local EDGE10 = { NorthStar = "#FFE052", Inferno = "#FF9138", BloodMoon = "#FF3848", Void = "#A64DFF", Neon = "#FF39D9",
		Galaxy = "#9160FF", Royal = "#FFD340" }
	local GLOW10 = "rbxassetid://81131895241307"
	local BOOST_ICON10 = { EXP = "biceps-flexed", COINS = "coin", SPURT = "arrow-big-up", STATS = "sparkles", PRIZES = "trophy" }
	local function label(parent, name, size, color, props)
		local t = parent:FindFirstChild(name)
		if not t then
			t = New("TextLabel", { Name = name, BackgroundTransparency = 1, FontFace = UIFonts10.Display, TextScaled = false,
				TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, Parent = parent })
			New("UIStroke", { Name = "TextStroke", Color = INK10, LineJoinMode = Enum.LineJoinMode.Round, Parent = t })
		end
		t.TextSize, t.TextColor3 = size, color
		t.TextStroke.Thickness = math.max(1.6, size * 0.1)
		t.Size = UDim2.new(1, 0, 0, size + 2)
		for k, v in pairs(props or {}) do t[k] = v end
		return t
	end
	local function boostOf(aura): (string, string?)
		local first = string.split(aura and aura.bonus or "", ",")[1] or ""
		local up = string.upper((first:gsub("^%s+", ""):gsub("%s+$", "")))
		up = (up:gsub("SPURT PROGRESS", "SPURT"):gsub("SHOW PRIZES", "PRIZES"):gsub("EVERYTHING", "ALL STATS"))
		local last = string.match(up, "(%u+)$") or ""
		return up, BOOST_ICON10[last]
	end
	local function hideNamed(root, names)
		for _, n in ipairs(names) do
			local o = root:FindFirstChild(n)
			if o and o:IsA("GuiObject") then o.Visible = false end
		end
	end
	local function timeLeft(lim): string
		local sec = math.max(0, (lim.endsAt or 0) - os.time())
		local d, h, m = sec // 86400, (sec % 86400) // 3600, (sec % 3600) // 60
		if d >= 1 then return d .. "d " .. h .. "h" end
		return string.format("%d:%02d:%02d", h, m, sec % 60)
	end

	-- TRY: the window steps aside, the camera circles you and the North Star lift kit plays on you once (LiftFX.Preview:
	-- heavy drive, rep pop, CRITICAL drive + star-crest shockwave, set-done burst) while you wear the aura as a try-on
	-- (the local "AuraPreview" attribute: nothing is equipped or sent to the server). Then the Store comes back on it.
	local trying = false
	local function tryLift(card)
		if trying then return end
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local aura = card.entry.item.auraId
		local kit = Auras.ById[aura] and Auras.ById[aura].liftfx or aura
		if not root then return end
		trying = true
		modal.close()
		player:SetAttribute("AuraPreview", aura)
		local cam = workspace.CurrentCamera
		local oldType = cam.CameraType
		cam.CameraType = Enum.CameraType.Scriptable
		local still = Theme.ReducedMotion()
		local t0 = os.clock()
		local conn = game:GetService("RunService").RenderStepped:Connect(function()
			local t = os.clock() - t0
			local ang = if still then 0.35 else 0.35 + t * 0.32
			local at = root.Position + Vector3.new(0, 1.2, 0)
			cam.CFrame = CFrame.lookAt(at + root.CFrame:VectorToWorldSpace(Vector3.new(math.sin(ang) * 11, 3.2, -math.cos(ang) * 11)), at)
		end)
		local ok, LiftFX = pcall(require, Shared.VFX.LiftFX)
		if ok then
			task.wait(0.25)
			LiftFX.Preview(char, kit)
			task.wait(3.2)
			LiftFX.Preview(char, kit) -- (twice: the CRITICAL is the moment that sells it)
			task.wait(3.4)
		else
			task.wait(2)
		end
		conn:Disconnect()
		cam.CameraType = if oldType == Enum.CameraType.Scriptable then Enum.CameraType.Custom else oldType
		if player:GetAttribute("AuraPreview") == aura then player:SetAttribute("AuraPreview", nil) end
		trying = false
		UIBus.OpenShop:Fire("Auras", card.entry.item.key)
	end

	local function dress10(card)
		local entry = card.entry
		if not entry.isAura then return end
		local tile = card.tile
		local clip = tile:FindFirstChild("AnimeClip")
		if not clip then return end
		local aura = Auras.ById[entry.item.auraId]
		local W, H = card.cell.Size.X.Offset, card.cell.Size.Y.Offset
		local short = H < 120
		local feature = card.isFeature and card.limited ~= nil
		local edge = Color3.fromHex(EDGE10[entry.item.auraId] or "#C9B6FF")
		-- the art fills the whole card; the bottom of it darkens under the words
		clip.Size = UDim2.fromScale(1, 1)
		clip.ZIndex = 1
		local art = clip.Art
		local a = math.max(W, 1) / math.max(H, 1)
		if a >= 1 then
			local rh = 1024 / a
			art.ImageRectSize, art.ImageRectOffset = Vector2.new(1024, rh), Vector2.new(0, math.clamp(40, 0, 1024 - rh))
		else
			local rw = 1024 * a
			art.ImageRectSize, art.ImageRectOffset = Vector2.new(rw, 1024), Vector2.new((1024 - rw) / 2, 0)
		end
		clip.Fade.Size = UDim2.fromScale(1, if feature then 0.56 else 0.5)
		clip.Fade:FindFirstChildOfClass("UIGradient").Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.45, 0.45), NumberSequenceKeypoint.new(1, 0.15) })
		hideNamed(tile, { "InfoPlate", "RarityFrame", "RarityBadge", "PerkPill", "Name", "NameDepth", "Showpiece", "RarityTag", "LimitedTag", "Benefit" })
		hideNamed(card.cell, { "OwnedRibbon" })
		-- the rarity edge (a thin line in the aura's colour) and its soft glow behind the card
		local stroke = tile:FindFirstChild("Edge10") or New("UIStroke", { Name = "Edge10", ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = tile })
		stroke.Color, stroke.Thickness = edge, math.max(2, math.floor(W * 0.015 + 0.5))
		card.edge10 = edge
		local glow = card.cell:FindFirstChild("Glow10")
		if not glow then
			glow = New("ImageLabel", { Name = "Glow10", BackgroundTransparency = 1, Image = GLOW10, ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(72, 72, 184, 184), SliceScale = 0.35, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 40, 1, 40), ZIndex = 0, Parent = card.cell })
		end
		glow.ImageColor3, glow.ImageTransparency = edge, if feature then 0.35 else 0.6
		-- the words: one layer over the art
		local L = tile:FindFirstChild("L10") or New("Frame", { Name = "L10", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 8, Parent = tile }, {
			New("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }),
		})
		for _, ch in ipairs(L:GetDescendants()) do if ch:IsA("GuiObject") then ch.ZIndex = 8 end end
		local owned10 = card.ownedNow == true
		local btn = card.priceBtn
		local y = 6
		if not feature then
			-- the slim green price bar (the kit's Go button, the bar stripes over it); OWNED = dim art + green word
			local priceH = if short then 22 else math.max(24, math.floor(H * 0.16))
			if btn and btn.Visible and not owned10 then
				btn.AnchorPoint, btn.Position, btn.Size = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -y), UDim2.new(1, -12, 0, priceH)
				btn.ZIndex = 9
				if not btn:FindFirstChild("Stripes10") then
					New("ImageLabel", { Name = "Stripes10", BackgroundTransparency = 1, Image = Kit.SlabArt.bar, ScaleType = Enum.ScaleType.Stretch,
						Size = UDim2.fromScale(1, 1), ZIndex = 10, Parent = btn })
				end
				y += priceH + 3
			end
			clip.GroupColor3 = if owned10 then Color3.fromRGB(150, 150, 150) else WHITE10
			local own = label(L, "Owned", if short then 15 else 17, Color3.fromHex("#78F54A"), { AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, -6), TextXAlignment = Enum.TextXAlignment.Center, Text = "OWNED", Visible = owned10 })
			own.TextStroke.Color = Color3.fromHex("#10270B")
			if owned10 then y += own.TextSize + 6 end
			local boost, icon = boostOf(aura)
			local bsz = if short then 14 else 15
			local bl = label(L, "Boost", bsz, GOLD10, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, if icon then bsz + 3 else 0, 1, -y),
				Size = UDim2.new(1, if icon then -(bsz + 3) else 0, 0, bsz + 2), Text = boost, Visible = boost ~= "" })
			bl.TextStroke.Color = Color3.fromHex("#201507")
			local bi = L:FindFirstChild("BoostIcon")
			if icon then
				if not bi or bi:GetAttribute("For") ~= icon then
					if bi then bi:Destroy() end
					bi = Pieces.Icon(icon, WHITE10, { Name = "BoostIcon", AnchorPoint = Vector2.new(0, 1), ZIndex = 8, Parent = L })
					bi:SetAttribute("For", icon)
					bi:SetAttribute("KeepColor", true)
				end
				bi.Size, bi.Position, bi.Visible = UDim2.fromOffset(bsz + 1, bsz + 1), UDim2.new(0, 0, 1, -y), boost ~= ""
			elseif bi then bi.Visible = false end
			-- (a tight card: the boost shrinks to fit, never cut)
			task.defer(function()
				local sc = bl:FindFirstChild("Fit10") or New("UIScale", { Name = "Fit10", Parent = bl })
				sc.Scale = 1
				local roomW = bl.AbsoluteSize.X
				if bl.TextBounds.X > roomW and roomW > 0 then
					bl.TextSize = math.max(12, math.floor(bsz * roomW / bl.TextBounds.X))
				end
			end)
			y += bsz + 3
			-- the name (white, left); on a phone card it folds away (the tapped panel says it)
			local nsz = math.max(16, math.floor(H * 0.1))
			if short then nsz = 15 end
			label(L, "Name10", nsz, WHITE10, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -y),
				Text = string.upper(aura and aura.name or entry.item.name or ""), Visible = not short })
			for _, n in ipairs({ "Tag10", "Timer10", "Lift10", "Perks10", "Count10", "Bar10", "Slab10", "Try10" }) do
				local o = L:FindFirstChild(n) or tile:FindFirstChild(n)
				if o then o.Visible = false end
			end
			return
		end
		-- ===== the North Star feature card =====
		if btn then btn.Visible = false end
		local lim = card.limited
		local state, left, stock, serial = limitedNow(lim)
		local tagH = math.max(20, math.floor(H * 0.075))
		local tag = tile:FindFirstChild("Tag10")
		if not tag then
			tag = Kit.SlantTag("LIMITED", "Red", { Name = "Tag10", Position = UDim2.fromOffset(-4, 8), ZIndex = 9, Parent = tile })
		end
		tag.Size, tag.Visible = UDim2.fromOffset(math.floor(W * 0.44), tagH), true
		local timer = tile:FindFirstChild("Timer10")
		if not timer then
			timer = New("Frame", { Name = "Timer10", BackgroundColor3 = Color3.fromHex("#142F5C"), AnchorPoint = Vector2.new(1, 0), ZIndex = 9, Parent = tile }, {
				New("UICorner", { CornerRadius = UDim.new(0, 5) }),
				New("UIStroke", { Color = Color3.fromHex("#070F1F"), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
			})
			label(timer, "T", 16, WHITE10, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 10 })
		end
		timer.Size, timer.Position = UDim2.fromOffset(math.floor(W * 0.36), tagH), UDim2.new(1, -7, 0, 8)
		timer.T.TextSize = math.max(14, math.floor(tagH * 0.66))
		timer.Visible = state == "on" and serial == nil
		card.timer10 = timer
		-- the Buy slab + TRY (bottom), then stock bar, count, perks, lift line, name (upwards)
		local slabH = math.max(30, math.floor(H * 0.14))
		local slab = tile:FindFirstChild("Slab10")
		local setSlab = card.setSlab10
		if not slab then
			slab, setSlab = Kit.Slab("Gold", { Name = "Slab10", AnchorPoint = Vector2.new(0.5, 1), ZIndex = 10, Parent = tile }, { text = "Buy", robux = lim.price })
			card.setSlab10 = setSlab
			slab.Activated:Connect(function()
				if card.pick then card.pick() end
				local st, _, _, ser = limitedNow(lim)
				if ser == nil and st == "on" then
					Remotes.PlayerAction:FireServer("ShopEvent", { event = "StorePrompt" })
					Remotes.PlayerAction:FireServer("LimitedBuy", lim.key)
				end
			end)
			local try = Kit.Slab("Green", { Name = "Try10", AnchorPoint = Vector2.new(0, 1), ZIndex = 12, Parent = tile }, { text = "TRY", icon = "eye", textScale = 0.6 })
			try.Activated:Connect(function() tryLift(card) end)
		end
		local try = tile:FindFirstChild("Try10")
		slab.Size, slab.Position, slab.Visible = UDim2.new(1, -12, 0, slabH), UDim2.new(0.5, 0, 1, -7), true
		local tryH = math.max(24, math.floor(slabH * 0.72))
		try.Size, try.Position, try.Visible = UDim2.fromOffset(math.max(64, math.floor(W * 0.3)), tryH), UDim2.new(0, 4, 1, -(7 + slabH - math.floor(tryH * 0.35))), true
		local slabWord, slabStyle = "Buy", "Gold"
		if serial then slabWord = "YOURS #" .. serial
		elseif state == "soldout" then slabWord = "SOLD OUT"
		elseif state == "ended" then slabWord = "ENDED" end
		setSlab(slabWord, if slabWord == "Buy" then lim.price else nil)
		for _, n in ipairs({ "Body" }) do
			local b = slab:FindFirstChild(n)
			local g = b and b:FindFirstChildOfClass("UIGradient")
			if g then
				g.Color = if serial then ColorSequence.new(Color3.fromHex("#86F53A"), Color3.fromHex("#3FC21A"))
					elseif slabWord == "Buy" then ColorSequence.new(Color3.fromHex("#FFE654"), Color3.fromHex("#FFC000"))
					else ColorSequence.new(Color3.fromHex("#8A93A3"), Color3.fromHex("#5F6878"))
			end
		end
		y = 7 + slabH + math.floor(tryH * 0.65) + 6
		-- the stock bar (thin, real) and the count
		local barH = math.max(6, math.floor(H * 0.03))
		local bar = L:FindFirstChild("Bar10")
		if not bar then
			bar = New("Frame", { Name = "Bar10", BackgroundColor3 = Color3.fromHex("#303747"), AnchorPoint = Vector2.new(0.5, 1), ZIndex = 8, Parent = L }, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
				New("UIStroke", { Color = INK10, Thickness = 1.5 }),
				New("Frame", { Name = "Fill", BackgroundColor3 = GOLD10, Size = UDim2.fromScale(1, 1), ZIndex = 8 }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
			})
		end
		local frac = if serial then 1 elseif left and stock and stock > 0 then math.clamp(left / stock, 0, 1) else 0
		bar.Size, bar.Position, bar.Visible = UDim2.new(0.86, 0, 0, barH), UDim2.new(0.5, 0, 1, -y), true
		bar.Fill.Size = UDim2.fromScale(frac, 1)
		y += barH + 3
		local count = if serial then ("YOURS: #" .. serial .. " OF " .. Kit.Format(stock or lim.stock))
			elseif state == "on" and left and stock then (Kit.Format(left) .. " / " .. Kit.Format(stock) .. " LEFT")
			elseif state == "soldout" then "SOLD OUT" elseif state == "ended" then "NO LONGER FOR SALE" else (Kit.Format(lim.stock) .. " / " .. Kit.Format(lim.stock) .. " LEFT")
		label(L, "Count10", 14, WHITE10, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -y), TextXAlignment = Enum.TextXAlignment.Center,
			Text = count, Visible = true })
		y += 16 + 2
		local psz = math.max(15, math.floor(H * 0.05))
		local perks = label(L, "Perks10", psz, GOLD10, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -y),
			TextXAlignment = Enum.TextXAlignment.Center, Text = "+100% EXP · 2X COINS", Visible = true })
		perks.TextStroke.Color = Color3.fromHex("#201507")
		y += psz + 3
		-- CUSTOM LIFT VFX: the reason to buy it (founder): a gold/white line with a spark
		local lsz = math.max(15, math.floor(H * 0.048))
		local lift = L:FindFirstChild("Lift10")
		if not lift then
			lift = New("Frame", { Name = "Lift10", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), ZIndex = 8, Parent = L }, {
				New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			local sp = Pieces.Icon("sparkles", GOLD10, { Name = "Spark", LayoutOrder = 1, ZIndex = 8, Parent = lift })
			sp:SetAttribute("KeepColor", true)
			local t = label(lift, "Word", lsz, WHITE10, { AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Text = "CUSTOM LIFT VFX", ZIndex = 8 })
			New("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, WHITE10), ColorSequenceKeypoint.new(0.5, WHITE10),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#FFD43B")) }), Parent = t })
		end
		lift.Size, lift.Position, lift.Visible = UDim2.new(1, 0, 0, lsz + 2), UDim2.new(0.5, 0, 1, -y), true
		lift.Spark.Size = UDim2.fromOffset(lsz, lsz)
		lift.Word.TextSize = lsz
		lift.Word.Size = UDim2.new(0, 0, 0, lsz + 2)
		y += lsz + 2
		local nsz = math.max(20, math.floor(H * 0.085))
		label(L, "Name10", nsz, WHITE10, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -y), TextXAlignment = Enum.TextXAlignment.Center,
			Text = "NORTH STAR", Visible = true })
		hideNamed(L, { "Boost", "BoostIcon", "Owned" })
		clip.GroupColor3 = WHITE10
		-- alive: a slow gold shine sweeps the card now and then; the art breathes a little (Reduced Motion: still)
		if not card.alive10 then
			card.alive10 = true
			local shine = New("Frame", { Name = "Shine10", BackgroundColor3 = WHITE10, BackgroundTransparency = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = clip })
			local sweep = New("UIGradient", { Rotation = 25, Offset = Vector2.new(-1.2, 0), Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.44, 1), NumberSequenceKeypoint.new(0.5, 0.72),
				NumberSequenceKeypoint.new(0.56, 1), NumberSequenceKeypoint.new(1, 1) }), Parent = shine })
			local zoom = New("UIScale", { Name = "Breathe10", Parent = art })
			task.spawn(function()
				while tile.Parent do
					if modal.isOpen() and tile.AbsoluteSize.X > 0 and not Theme.ReducedMotion() then
						shine.Visible = true
						sweep.Offset = Vector2.new(-1.2, 0)
						TS10:Create(sweep, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), { Offset = Vector2.new(1.2, 0) }):Play()
						TS10:Create(zoom, TweenInfo.new(2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Scale = if zoom.Scale > 1.01 then 1 else 1.035 }):Play()
						local g = card.cell:FindFirstChild("Glow10")
						if g then TS10:Create(g, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 1, true), { ImageTransparency = 0.12 }):Play() end
					else
						shine.Visible = false
						zoom.Scale = 1
					end
					task.wait(3.2)
				end
			end)
			-- the live timer
			task.spawn(function()
				while tile.Parent do
					if modal.isOpen() and card.timer10 and card.timer10.Visible then card.timer10.T.Text = timeLeft(lim) end
					task.wait(1)
				end
			end)
		end
		timer.T.Text = timeLeft(lim)
	end
	local ironLayoutOld10 = ironLayout
	ironLayout = function(card, oneRow: boolean)
		ironLayoutOld10(card, oneRow)
		dress10(card)
	end
	local ironStateOld10 = ironState
	ironState = function(c, isPicked: boolean)
		ironStateOld10(c, isPicked)
		local e = c.tile:FindFirstChild("Edge10")
		if e and c.edge10 then
			e.Color = if isPicked then c.edge10:Lerp(WHITE10, 0.35) else c.edge10
			e.Thickness = math.max(2, math.floor(c.cell.Size.X.Offset * 0.015 + 0.5)) + (if isPicked then 1 else 0)
		end
	end
	-- AURA BOOSTS: the North Star row leads with its lift effect
	local refreshOld10 = refresh
	refresh = function()
		refreshOld10()
		local info = hero:FindFirstChild("AuraInfo")
		local list = info and info.Visible and info:FindFirstChild("Boosts")
		if not list then return end
		for _, row in ipairs(list:GetChildren()) do
			local n, p = row:FindFirstChild("Aura"), row:FindFirstChild("Perk")
			if n and p and n.Text == "NORTH STAR" then
				p.Text = "LIFT VFX + 100% EXP"
				n.Size, p.Size = UDim2.new(0.42, 0, 1, 0), UDim2.new(0.58, 0, 1, 0)
			end
		end
	end
end

]==]
local new = src:gsub(MARK:gsub("%p", "%%%0"), function() return BLOCK .. MARK end)
local fn, err = loadstring(new)
assert(fn, err)
game:GetService("ScriptEditorService"):UpdateSourceAsync(s, function() return new end)
return "v10 applied, " .. #new
