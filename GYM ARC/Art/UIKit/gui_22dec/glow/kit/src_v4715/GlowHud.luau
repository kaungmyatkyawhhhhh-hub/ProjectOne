-- GlowHud: look E on the walking and lifting HUD (Config/GlowUI switch Hud). The layout and the logic are the GUI redo
-- round 2 copies (each old script's child "Round2"); this module only draws them: glass, tiles, the spurt card, the stamina
-- card, the reps. Kit units: a PC screen is 600 high, the pictures 745, so the pictures' px are drawn x 0.806 there.
local Players = game:GetService("Players")
local Shared = script.Parent.Parent
local Glow = require(script.Parent.Glow)
local New, Colors = Glow.New, Glow.Colors
local WHITE = Color3.new(1, 1, 1)
local EMBER, RED, GREEN, GOLD = Glow.Ember, Color3.fromHex("#FF3B4E"), Color3.fromHex("#3DDC97"), Color3.fromHex("#FFC23D")

local GlowHud = {}
-- how wide a word is at a picture size
local function widthOf(text: string, size: number): number
	return game:GetService("TextService"):GetTextSize(text, math.floor(size * 1.219 + 0.5), Enum.Font.MontserratBlack, Vector2.new(9999, 9999)).X
end

local function homeOf(frame: GuiObject): Instance
	if frame:FindFirstChildWhichIsA("UIListLayout") or frame:FindFirstChildWhichIsA("UIGridLayout") then
		return frame:FindFirstChild("GlowLayers") or New("Folder", { Name = "GlowLayers" }, frame)
	end
	return frame
end

-- the glass under a HUD card (takes the place of Loadline.HudPlate in the Round2 copies). art = "panel" (default), green, red, ember
function GlowHud.Plate(frame: GuiObject, _plain: boolean?, art: string?, color: Color3?)
	frame.BackgroundTransparency = 1
	if frame:GetAttribute("GlowPlate") then return end
	frame:SetAttribute("GlowPlate", true)
	local home = homeOf(frame)
	local pieces = {}
	if art and art ~= "panel" then
		pieces = { Glow.Piece(home, art, 0.8, { ZIndex = -2 }) }
	else
		pieces = { Glow.Piece(home, "panel", 0.8, { ZIndex = -2 }),
			Glow.Piece(home, "ring", 0.8, { ZIndex = -1, ImageColor3 = color or WHITE, ImageTransparency = if color then 0.7 else 0.86 }) }
	end
	-- a low card gets smaller corners, so they never meet in the middle
	local function fit()
		local k = 1
		local p: Instance? = frame
		while p and not p:IsA("LayerCollector") do
			local s = p:FindFirstChildOfClass("UIScale")
			if s then k *= s.Scale end
			p = p.Parent
		end
		local h = math.min(frame.AbsoluteSize.X, frame.AbsoluteSize.Y) / math.max(k, 0.01)
		if h <= 0 then return end
		local size = math.clamp(h / 46, 0.4, 0.85)
		for _, piece in ipairs(pieces) do
			piece.SliceScale = 0.5 * size
			piece.Position, piece.Size = UDim2.fromOffset(-30 * size, -30 * size), UDim2.new(1, 60 * size, 1, 60 * size)
		end
	end
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
end

-- a HUD tile: glass, its picture, one word. The same entry the old SideMenu tile gives back.
local ICON = { Store = "i_shop", Muscles = "i_body", Inventory = "i_items", Menu = "i_more", TopAdvent = "i_gift" }
local TINT = { Store = Colors.Chest, Muscles = Colors.Back, Inventory = Colors.Legs, TopAdvent = Colors.Chest }
local WORD = { Store = "Shop", Muscles = "Body", Inventory = "Items", Menu = "More" }
local function sentence(text: string): string
	return string.upper(string.sub(text, 1, 1)) .. string.lower(string.sub(text, 2))
end
function GlowHud.Tile(id: string, labelText: string, _iconFactory, cfg, parent: Instance, size: number)
	local UIBus = require(script.Parent.UIBus)
	local Theme = require(script.Parent.Theme)
	local button = New("TextButton", { Name = id, Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(size, size), ZIndex = 2 }, parent)
	local face = New("Frame", { Name = "Face", Size = UDim2.fromScale(1, 1), ZIndex = 2 }, button)
	local tint = TINT[id]
	GlowHud.Plate(face, true, nil, tint)
	if tint then
		-- the soft light of its own colour inside the tile
		New("ImageLabel", { Name = "Light", Image = Glow.Art.soft, ImageColor3 = tint, ImageTransparency = 0.72, Size = UDim2.fromScale(1, 1), ZIndex = 0 }, face)
	end
	local ring = face:FindFirstChild("ring")
	local key = ICON[id]
	local iconSlot = New("Frame", { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.12), Size = UDim2.fromScale(0.5, 0.5), ZIndex = 4 }, face)
	New("ImageLabel", { Name = "Picture", Size = UDim2.fromScale(1, 1), Image = if key then Glow.Art[key] else (cfg.image or ""), ScaleType = Enum.ScaleType.Fit, ZIndex = 5 }, iconSlot):SetAttribute("KeepColor", true)
	local label = Glow.Text(face, WORD[id] or sentence(cfg.label or labelText or id), size * 0.19, 0, 0, 10, { Name = "Label", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -size * 0.08),
		Size = UDim2.new(1, -6, 0, math.ceil(size * 0.25)), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 5, TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0.7 })
	label:SetAttribute("AllowSmall", true)
	-- one red dot for anything new or waiting
	local badge = New("ImageLabel", { Name = "Badge", Image = Glow.Art.pill, ImageColor3 = RED, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -5, 0, 5),
		Size = UDim2.fromScale(0.34, 0.34), Visible = false, ZIndex = 8 }, face)
	local count = Glow.Text(badge, "", size * 0.2, 0, 0, 10, { Name = "Count", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromScale(1, 0.92),
		TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 9 })
	Glow.Press(button)
	local entry = { id = id, order = if id == "Muscles" then 2.5 else (cfg.order or 50), -- (the picture: Shop, Body, Items, More)
		 button = button, label = label, count = 0, dot = false, active = false, hover = false,
		face = face, border = ring, isNew = false, locked = false, inDrawer = false }
	function entry.paint()
		local lit = not entry.locked and entry.active
		Theme.Tween(ring, { ImageColor3 = if lit then EMBER else (tint or WHITE), ImageTransparency = if lit then 0.1 elseif entry.hover then 0.4 elseif tint then 0.62 else 0.86 }, 0.15)
	end
	function entry.paintLock()
		iconSlot.Visible = not entry.locked
		label.TextTransparency = if entry.locked then 0.5 else 0
		entry.paint()
	end
	function entry.paintBadge()
		badge.Visible = not entry.locked and (entry.isNew or entry.count > 0 or entry.dot) and not UIBus.InQuietStart()
		count.Text = if entry.count > 0 then tostring(math.min(entry.count, 99)) else "!"
		entry.paint()
	end
	button.MouseEnter:Connect(function()
		entry.hover = true
		entry.paint()
		pcall(function() require(Shared.Audio).PlayUI("TabTick") end)
	end)
	button.MouseLeave:Connect(function() entry.hover = false entry.paint() end)
	entry.paint()
	return entry
end

-- a word an old script keeps writing ("CHANGE", "SPEED"), shown in our letters
function GlowHud.Word(label: TextLabel, size: number)
	label.Visible = false
	local word = Glow.Text(label.Parent :: Instance, "", size, 0, 0, 10, { Name = "Word", AnchorPoint = label.AnchorPoint, Position = label.Position, Size = label.Size,
		TextXAlignment = label.TextXAlignment, ZIndex = label.ZIndex + 1, TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0.75 })
	local function write() word.Text = sentence(label.Text) end
	label:GetPropertyChangedSignal("Text"):Connect(write)
	write()
	return word
end

-- the More drawer: one glass panel
function GlowHud.Drawer(drawer: GuiObject, panel: GuiObject, title: TextLabel)
	drawer.BackgroundTransparency, panel.BackgroundTransparency = 1, 1
	for _, item in ipairs(panel:GetChildren()) do
		if item:IsA("UIStroke") then item.Enabled = false elseif item:IsA("ImageLabel") then item.Visible = false end
	end
	GlowHud.Plate(panel)
	title.Text, title.FontFace = "More", Glow.Black
	title:SetAttribute("KeepFont", true)
end

-- the old pieces of a card go into an unseen folder; their scripts keep writing the words, `follow` shows them in our look
local function putAway(card: GuiObject)
	local away = New("Frame", { Name = "Away", Visible = false }, card)
	for _, child in ipairs(card:GetChildren()) do
		if child ~= away and child:IsA("GuiObject") and child.Name ~= "panel" and child.Name ~= "ring" then child.Parent = away
		elseif child:IsA("UIStroke") then child.Enabled = false end
	end
	return away
end
local function follow(from: TextLabel, fn: () -> ())
	from:GetPropertyChangedSignal("Text"):Connect(fn)
	from:GetPropertyChangedSignal("TextColor3"):Connect(fn)
	fn()
end

-- the growth card: you (live), "Next spurt", 89%, an ember bar, the boosts under a thin line
GlowHud.StripSize = { PC = Vector2.new(330, 132) * 0.806, Phone = Vector2.new(244, 98) }
function GlowHud.StripBox(): UDim2
	local size = if Glow.Screen().phone then GlowHud.StripSize.Phone else GlowHud.StripSize.PC
	return UDim2.fromOffset(size.X, if Players.LocalPlayer:GetAttribute("BoostsInCard") == true then size.Y else size.Y * 0.7)
end
function GlowHud.Strip(strip: GuiObject, title: TextLabel, pct: TextLabel, _needs: TextLabel)
	putAway(strip)
	GlowHud.Plate(strip, true, nil, EMBER)
	local ring = strip:FindFirstChild("ring")
	strip:SetAttribute("GlowStrip", true)
	local view, name, big, track, set, stop, builtAt
	local function k0() return if builtAt then 0.74 else 0.806 end
	local function build()
		local phone = Glow.Screen().phone
		if builtAt == phone then return end
		builtAt = phone
		if stop then stop() end
		if view then view:Destroy() name:Destroy() big:Destroy() track:Destroy() end
		local k = if phone then 0.74 else 0.806
		view = New("ViewportFrame", { Name = "You", Position = UDim2.fromOffset(8 * k, 8 * k), Size = UDim2.fromOffset(96 * k, 78 * k), ZIndex = 3 }, strip)
		name = Glow.Text(strip, "", 18 * k, 112 * k, 10 * k, 90 * k, { Name = "Name", TextColor3 = Color3.fromHex("#E8EBF0"), TextWrapped = true, Size = UDim2.fromOffset(92 * k, 46 * k),
			TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 3 })
		big = Glow.Text(strip, "", 44 * k, 0, 0, 108 * k, { Name = "Big", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16 * k, 0, 5 * k), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3 })
		track, set = Glow.Bar(strip, EMBER, { Name = "SpurtBar", Position = UDim2.fromOffset(112 * k, 66 * k), Size = UDim2.new(1, -130 * k, 0, 12 * k), ZIndex = 3 }, 12 * k)
	end
	local function words()
		build()
		local text = title.Text
		if text == "TAP TO GROW" then text = "Tap to\ngrow"
		elseif string.sub(text, 1, 6) == "SPURT " then text = "Next\nspurt"
		elseif text == "ALTER NOW" then text = "Alter now"
		elseif text == "HALL OF FAME" then text = "Hall of Fame"
		elseif string.sub(text, 1, 6) == "NEXT: " then text = "Next: " .. sentence(string.sub(text, 7)) end
		name.Text, big.Text = text, pct.Text
		-- (more cards to look at: the bar leaves room for RightColumn's small arrow)
		track.Size = UDim2.new(1, -(if strip:GetAttribute("Pager") then 152 else 130) * k0(), 0, 12 * k0())
		set((tonumber((string.gsub(pct.Text, "%D", ""))) or 0) / 100)
		ring.ImageTransparency = if pct.Text == "100%" then 0 else 0.55
	end
	follow(title, words)
	follow(pct, words)
	strip:GetAttributeChangedSignal("Pager"):Connect(words)
	-- you, once your body stands still for a moment (a Growth Spurt or new clothes change it)
	local player = Players.LocalPlayer
	local token = 0
	local function face()
		token += 1
		local mine = token
		task.delay(1.5, function()
			local character = player.Character
			if mine ~= token or not character or not character:FindFirstChild("Head") then return end
			if stop then stop() end
			stop = Glow.Avatar(view, character, 1, "bust")
		end)
	end
	player.CharacterAppearanceLoaded:Connect(face)
	player:GetAttributeChangedSignal("BodyStage"):Connect(face)
	require(script.Parent.Layout).OnViewport(function() words() face() end)
	face()
	player:GetAttributeChangedSignal("BoostsInCard"):Connect(function() strip.Size = GlowHud.StripBox() end)
end

-- STAMINA and PUMP on one glass card. The old card keeps counting (words, colour, shake); this shows it.
function GlowHud.LiftCard(card: GuiObject, hud)
	local caption, value = card:FindFirstChild("Caption"), card:FindFirstChild("Value")
	local fill = card:FindFirstChild("Fill", true)
	local pumpWord, pumpPct = hud.pumpWord, hud.pumpPct
	putAway(card)
	local shown = {}
	local setStamina, setPump
	local function build(phone: boolean)
		for _, item in pairs(shown) do if typeof(item) == "Instance" then item:Destroy() end end
		shown = { phone = phone }
		local k = if phone then 0.76 else 0.806
		local right = Enum.TextXAlignment.Right
		shown.bolt = Glow.Image(card, "i_zap", { Position = UDim2.fromOffset(14 * k, 13 * k), Size = UDim2.fromOffset(56 * k, 56 * k), ScaleType = Enum.ScaleType.Fit, ZIndex = 3 })
		shown.stamina = Glow.Text(card, "", 19 * k, 82 * k, 18 * k, 120 * k, { ZIndex = 3 })
		shown.staminaValue = Glow.Text(card, "", 34 * k, 0, 0, 100 * k, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18 * k, 0, 9 * k), TextXAlignment = right, ZIndex = 3 })
		shown.staminaBar, setStamina, shown.staminaFill = Glow.Bar(card, Colors.Legs, { Position = UDim2.fromOffset(82 * k, 54 * k), Size = UDim2.new(1, -100 * k, 0, 12 * k), ZIndex = 3 }, 12 * k)
		shown.flame = Glow.Image(card, "i_flame", { Position = UDim2.fromOffset(19 * k, 76 * k), Size = UDim2.fromOffset(20 * k, 20 * k), ScaleType = Enum.ScaleType.Fit, ZIndex = 3 })
		shown.pump = Glow.Text(card, "", (if phone then 17 else 15) * k, 48 * k, 76 * k, 150 * k, { ZIndex = 3 })
		shown.pumpValue = Glow.Text(card, "", (if phone then 17 else 15) * k, 0, 0, 90 * k, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18 * k, 0, 76 * k), TextXAlignment = right, ZIndex = 3 })
		shown.pumpBar, setPump, shown.pumpFill = Glow.Bar(card, EMBER, { Position = UDim2.fromOffset(104 * k, 82 * k), Size = UDim2.new(1, -164 * k, 0, 7 * k), ZIndex = 3 }, 7 * k)
		-- (the old card's low-stamina pulse looks for a "Fill" in this card: these are not it)
		shown.staminaFill.Name, shown.pumpFill.Name = "Level", "Level"
	end
	local pump = 0
	local function words()
		if not shown.stamina then return end
		shown.stamina.Text = sentence(caption.Text)
		shown.staminaValue.Text = (string.match((string.gsub(value.Text, "<.->", "")), "^%s*(%S+)")) or ""
		shown.staminaFill.ImageColor3 = fill.BackgroundColor3
		setStamina(if fill.Visible then fill.Size.X.Scale else 0)
		local plain = pumpWord.Text == "PUMP"
		shown.pump.Text = sentence(pumpWord.Text)
		shown.pump.TextColor3 = if plain then WHITE else EMBER
		shown.pumpValue.Text = if plain and pumpPct.Text == "" then "0%" else pumpPct.Text
		shown.pumpBar.Visible = plain
		setPump(pump)
	end
	for _, label in ipairs({ caption, value, pumpWord, pumpPct }) do follow(label, words) end
	for _, prop in ipairs({ "Size", "BackgroundColor3", "Visible" }) do fill:GetPropertyChangedSignal(prop):Connect(words) end
	local old = hud.setRepPumpBar
	hud.setRepPumpBar = function(share: number)
		old(share)
		if math.abs(share - pump) > 0.002 or (share >= 1) ~= (pump >= 1) then pump = share words() end
	end
	hud.layoutLiftCard = function(phone: boolean)
		if shown.phone ~= phone then build(phone) words() end
	end
end

-- the big count bottom right: "2" and a small "reps"; the old line keeps its place, its pop and its shade
function GlowHud.Reps(line: TextLabel)
	line.Text = ""
	local holder = New("Frame", { Name = "Big", AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromScale(1, 1), ZIndex = 3 }, line)
	local number, word
	local builtAt = nil
	return function(n: number)
		local phone = Glow.Screen().phone
		if builtAt ~= phone then
			builtAt = phone
			if number then number:Destroy() word:Destroy() end
			local k = if phone then 0.76 else 0.806
			local shade = { TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0.65, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 1), ZIndex = 3 }
			word = Glow.Text(holder, "reps", 30 * k, 0, 0, 86 * k, shade)
			word.Position = UDim2.new(1, 0, 1, -2 * k)
			-- (Roblox caps words at 100: the number is drawn at half size and scaled up)
			number = Glow.Text(holder, "", 85 * k, 0, 0, 150 * k, shade)
			number:FindFirstChildOfClass("UITextSizeConstraint"):Destroy()
			number.TextScaled = false
			New("UIScale", { Scale = 2 }, number)
		end
		number.Text = tostring(n)
		word.Text = if n == 1 then "rep" else "reps"
		local k = if phone then 0.76 else 0.806
		number.Position = UDim2.new(1, -(if n == 1 then 58 else 78) * k, 1, 30 * k)
	end
end

-- AUTO: one small glass button, the stopwatch and one word. Gives back button, label like Kit.Button.
function GlowHud.Auto(parent: Instance): (TextButton, TextLabel)
	local button = New("TextButton", { Name = "Auto", Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 1, 8), Size = UDim2.fromOffset(110, 37), Visible = false }, parent)
	GlowHud.Plate(button)
	Glow.Image(button, "i_timer", { Name = "Watch", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 11, 0.5, 0), Size = UDim2.fromOffset(21, 21), ScaleType = Enum.ScaleType.Fit, ZIndex = 3 })
	local word = Glow.Text(button, "Auto", 15, 39, 0, 70, { Name = "Word", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 39, 0.5, 0), Size = UDim2.new(1, -47, 0, 19), ZIndex = 3 })
	local label = New("TextLabel", { Name = "Label", Text = "", TextTransparency = 1, Visible = false }, button) -- (the old layout code moves this one)
	button:SetAttribute("GlowWord", "Auto")
	button:GetAttributeChangedSignal("GlowWord"):Connect(function()
		word.Text = button:GetAttribute("GlowWord")
		word.TextColor3 = if word.Text == "Auto on" then GREEN else WHITE
		button:FindFirstChild("ring").ImageColor3 = word.TextColor3
	end)
	return button, label
end

-- the rhythm bar: a dark pill, amber either side of green, a white needle
function GlowHud.Rhythm(track: Frame, zone: Frame, sweet: Frame, tick: Frame)
	for _, item in ipairs({ track, zone, sweet, tick }) do item.BackgroundTransparency = 1 end
	local h = track.Size.Y.Offset
	New("ImageLabel", { Name = "Pill", Image = Glow.Art.pill, ImageColor3 = Color3.fromHex("#0C0E12"), ImageTransparency = 0.12, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(63, 63, 65, 65),
		SliceScale = h / 128, Size = UDim2.fromScale(1, 1), ZIndex = 0 }, track)
	New("UICorner", { CornerRadius = UDim.new(1, 0) }, track)
	zone.ZIndex, sweet.ZIndex, tick.ZIndex = 2, 3, 5
	Glow.Solid(zone, GOLD, 4)
	New("ImageLabel", { Name = "GreenLight", Image = Glow.Art.soft, ImageColor3 = GREEN, ImageTransparency = 0.45, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 50, 1, 34), ZIndex = 1 }, sweet)
	Glow.Solid(sweet, GREEN, 2)
	Glow.Solid(tick, WHITE, 4)
end

-- the push meter beside the lifter (RepFeel): a dark pill that fills from the bottom, plain words
function GlowHud.Push(track: GuiObject, bar: Frame, mark: Frame, title: TextLabel, word: TextLabel)
	track.BackgroundTransparency, bar.BackgroundTransparency, mark.Visible = 1, 1, false
	for _, item in ipairs(track:GetDescendants()) do
		if item:IsA("UIStroke") then item.Enabled = false elseif item:IsA("ImageLabel") then item.Visible = false end
	end
	local w = track.Size.X.Offset
	local function pill(parent, color, clear, width, z)
		return New("ImageLabel", { Name = "Pill", Image = Glow.Art.pill, ImageColor3 = color, ImageTransparency = clear, ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(63, 63, 65, 65), SliceScale = width / 128, Size = UDim2.fromScale(1, 1), ZIndex = z }, parent)
	end
	pill(track, Color3.fromHex("#0C0E12"), 0.12, w, 1)
	local level = pill(bar, WHITE, 0, w - 6, 3)
	bar:GetPropertyChangedSignal("BackgroundColor3"):Connect(function() level.ImageColor3 = bar.BackgroundColor3 end)
	bar:GetPropertyChangedSignal("Size"):Connect(function() level.Visible = bar.Size.Y.Scale > 0.1 end)
	for label, size in pairs({ [title] = 14, [word] = 19 }) do
		local shown = GlowHud.Word(label, size)
		local function tint() shown.TextColor3 = label.TextColor3 end
		label:GetPropertyChangedSignal("TextColor3"):Connect(tint)
		tint()
	end
end

-- the boosts, on the growth card's foot (or on a glass plate of their own when that card isn't up)
local BOOST = { zap = "i_zap", timer = "i_timer", flame = "i_flame", coin = "i_coin", dumbbell = "i_exp" }
function GlowHud.Boosts(holder: Instance, items: { { text: string, icon: string? } }, right: number, y: number, width: number, inCard: boolean, icon3D)
	local k = if Glow.Screen().phone then 0.74 else 0.806
	local h = 40 * k
	local plate = New("Frame", { Name = "Boosts", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(right, y), Size = UDim2.fromOffset(width, h) }, holder)
	if inCard then
		New("Frame", { Name = "Line", BackgroundTransparency = 0.9, BackgroundColor3 = WHITE, Position = UDim2.fromOffset(8 * k, 0), Size = UDim2.new(1, -16 * k, 0, 1) }, plate)
	else
		GlowHud.Plate(plate)
	end
	-- at most three, then "+1"; a long word ("Shoulders 2x") takes the third one's room before any letter gets smaller
	local size, pic = 17 * k, 19 * k
	local function need(n: number): number
		local w = 16 * k
		for i = 1, n do w += pic + 4 * k + widthOf(items[i].text .. (if items[i].time and not items[i].today then " " .. items[i].time else ""), size) + 2 end
		return w + (if #items > n then widthOf("+" .. (#items - n), size) + 2 else 0)
	end
	local n = math.min(#items, 3)
	while n > 1 and need(n) + n * 5 * k > width do n -= 1 end
	local gap = math.min((width - need(n)) / math.max(1, n - (if #items > n then 0 else 1)), 40 * k)
	local x = 8 * k
	for i = 1, n do
		local item = items[i]
		local art = BOOST[item.icon or ""]
		New("ImageLabel", { Name = "Icon", Image = if art then Glow.Art[art] else (icon3D[item.icon or "sparkles"] or icon3D.sparkles), ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, x, 0.5, 0), Size = UDim2.fromOffset(pic, pic), ZIndex = 3 }, plate)
		local time = if item.time and not item.today then " " .. item.time else ""
		local w = widthOf(item.text .. time, size) + 2
		Glow.Text(plate, item.text .. (if time ~= "" then '<font color="#FFB37A">' .. time .. "</font>" else ""), size, 0, 0, 10, { Name = "Words", RichText = true, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, x + pic + 4 * k, 0.5, 0), Size = UDim2.fromOffset(w, 23 * k), ZIndex = 3 })
		x += pic + 4 * k + w + gap
	end
	if #items > n then
		Glow.Text(plate, "+" .. (#items - n), size, 0, 0, 10, { Name = "Rest", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8 * k, 0.5, 0), Size = UDim2.fromOffset(60 * k, 23 * k),
			TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Glow.Quiet, ZIndex = 3 })
	end
	return h
end

-- Light / Working / Heavy / PR attempt (the same row and setActive that Loadline.Tabs gives back)
function GlowHud.Tabs(list, onSelect: (string) -> (), props)
	local row = New("Frame", props)
	New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, row)
	local items, active = {}, nil
	local function paint()
		for id, item in pairs(items) do
			local on = id == active
			item.ring.ImageColor3, item.ring.ImageTransparency = if on then EMBER else WHITE, if on then 0 else 0.86
			item.light.Visible = on
			item.label.TextColor3 = if on then WHITE else Glow.Quiet
		end
	end
	local function setActive(id: string) active = id paint() end
	for i, item in ipairs(list) do
		local text = item.text or item.id
		local button = New("TextButton", { Name = item.id, Text = "", AutoButtonColor = false, LayoutOrder = i, Size = UDim2.fromOffset(widthOf(text, 14) + 26, 34) }, row)
		GlowHud.Plate(button)
		local light = New("ImageLabel", { Name = "Light", Image = Glow.Art.soft, ImageColor3 = EMBER, ImageTransparency = 0.6, Size = UDim2.fromScale(1, 1), ZIndex = 0, Visible = false }, button)
		local label = Glow.Text(button, text, 14, 0, 0, 10, { Name = "Label", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -16, 1, -8),
			TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3 })
		items[item.id] = { ring = button:FindFirstChild("ring"), light = light, label = label }
		button.Activated:Connect(function() setActive(item.id) onSelect(item.id) end)
	end
	if list[1] then setActive(list[1].id) end
	return row, setActive
end
function GlowHud.Small(text: string, props): TextButton
	local button = New("TextButton", { Name = text, Text = "", AutoButtonColor = false })
	for key, value in pairs(props) do (button :: any)[key] = value end
	GlowHud.Plate(button)
	Glow.Text(button, text, 14, 0, 0, 10, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -16, 0, 19), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3 })
	return button
end

-- one row of the plate list: dark glass, the plate in its own light, the weight, how many are on
function GlowHud.PlateRow(base: GuiObject, color: Color3, height: number)
	local _, _, bright = color:ToHSV()
	if bright < 0.32 then color = Glow.Quiet end
	Glow.Solid(base, Color3.fromHex("#2B2F38"), 9, { Name = "Body", ImageTransparency = 0.2, ZIndex = 1 })
	local clip = New("Frame", { Name = "LightBox", ClipsDescendants = true, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4), ZIndex = 2 }, base)
	local light = New("ImageLabel", { Name = "Light", Image = Glow.Art.soft, ImageColor3 = color, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, height * 0.5, 0.5, 0),
		Size = UDim2.fromOffset(height * 2.6, height * 1.9) }, clip)
	local ring = Glow.Piece(base, "ring", 0.56, { ZIndex = 3 })
	return function(last: boolean, on: boolean, locked: boolean)
		light.ImageTransparency = if locked then 1 elseif last or on then 0.35 else 0.68
		ring.ImageColor3 = if last then WHITE elseif on then color else WHITE
		ring.ImageTransparency = if last then 0 elseif on then 0.1 elseif locked then 0.92 else 0.84
	end
end
-- a glass sheet that stays behind a list
function GlowHud.Behind(list: GuiObject, name: string)
	local sheet = New("Frame", { Name = name, ZIndex = list.ZIndex - 1 }, list.Parent :: Instance)
	GlowHud.Plate(sheet)
	local function fit() sheet.AnchorPoint, sheet.Position, sheet.Size = list.AnchorPoint, list.Position, list.Size end
	list:GetPropertyChangedSignal("Position"):Connect(fit)
	list:GetPropertyChangedSignal("Size"):Connect(fit)
	fit()
end

-- a slot of the item bar; Held lights the one in your hand
function GlowHud.Slot(face: GuiObject)
	GlowHud.Plate(face)
	New("ImageLabel", { Name = "Light", Image = Glow.Art.soft, ImageColor3 = EMBER, ImageTransparency = 0.55, Size = UDim2.fromScale(1, 1), ZIndex = 0, Visible = false }, face)
end
function GlowHud.Held(face: GuiObject, on: boolean)
	local ring, light = face:FindFirstChild("ring"), face:FindFirstChild("Light")
	if ring then ring.ImageColor3, ring.ImageTransparency = if on then EMBER else WHITE, if on then 0 else 0.86 end
	if light then light.Visible = on end
end

-- a small note under the top row that is a button ("You can afford: ..."); its words are the child "Label", like Kit.Button's
function GlowHud.Note(props): TextButton
	local button = New("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(200, 44) })
	for key, value in pairs(props) do (button :: any)[key] = value end
	GlowHud.Plate(button, true, nil, EMBER)
	Glow.Image(button, "i_coin", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 13, 0.5, 0), Size = UDim2.fromOffset(25, 25), ScaleType = Enum.ScaleType.Fit, ZIndex = 3 })
	local label = Glow.Text(button, "", 15, 0, 0, 10, { Name = "Label", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 47, 0.5, 0), Size = UDim2.new(1, -62, 0, 20), ZIndex = 3 })
	label:GetPropertyChangedSignal("Text"):Connect(function() button.Size = UDim2.fromOffset(widthOf(label.Text, 15) + 66, 44) end)
	Glow.Press(button)
	return button
end

-- the goal card ("Today's workout 4/8"): the growth card's size and place. `old` = the old card's labels, whose script keeps
-- writing them: { picture, label, head, sub, go }. Gives back setBar(share).
local function calm(text: string): string
	if text ~= string.upper(text) then return text end
	local out = sentence(text)
	out = string.gsub(out, "^(Go to )(.+)$", function(a, b) return a .. string.gsub(b, "(%a)(%w*)", function(c, d) return string.upper(c) .. d end) end)
	out = string.gsub(out, " pr%f[%A]", " PR")
	return (string.gsub(out, "(%d) lb", "%1 lb"))
end
function GlowHud.Goal(card: GuiObject, old, tap: () -> ())
	putAway(card)
	GlowHud.Plate(card)
	card:SetAttribute("GlowStrip", true)
	GlowHud.GoalCard = card
	local shown = {}
	local setBar, share, builtAt = nil, nil, nil
	local function layout()
		local phone = Glow.Screen().phone
		local k = if phone then 0.74 else 0.806
		if builtAt ~= phone then
			builtAt = phone
			for _, item in pairs(shown) do item:Destroy() end
			shown = {}
			local rest = -(74 + 16) * k
			shown.picture = New("ImageLabel", { Name = "Picture", ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(12 * k, 14 * k), Size = UDim2.fromOffset(52 * k, 52 * k), ZIndex = 3 }, card)
			shown.label = Glow.Text(card, "", 17 * k, 74 * k, 9 * k, 10, { Name = "Label", TextColor3 = Glow.Quiet, Size = UDim2.new(1, rest, 0, 21 * k), ZIndex = 3 })
			shown.head = Glow.Text(card, "", 23 * k, 74 * k, 29 * k, 10, { Name = "Head", Size = UDim2.new(1, rest, 0, 29 * k), ZIndex = 3 })
			shown.sub = Glow.Text(card, "", 17 * k, 74 * k, 57 * k, 10, { Name = "Sub", TextColor3 = Glow.Quiet, Size = UDim2.new(1, rest - 22 * k, 0, 21 * k), ZIndex = 3 })
			shown.bar, setBar = Glow.Bar(card, EMBER, { Name = "GoalBar", Position = UDim2.fromOffset(14 * k, 88 * k), Size = UDim2.new(1, -28 * k, 0, 10 * k), ZIndex = 3 }, 10 * k)
			shown.go, shown.word = Glow.Button(card, "green", "", 18 * k, 0.5, { Name = "GoTo", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 4 })
			shown.go.Activated:Connect(tap)
		end
		shown.picture.Image = old.picture.Image
		shown.label.Text, shown.head.Text = calm(old.label.Text), calm(old.head.Text)
		-- (too long at a size you can read: only what it pays, "Strength x1.10")
		local line = string.match(old.sub.Text, "([^\n]*)$") or ""
		if widthOf(line, 17 * k) > (GlowHud.StripBox().X.Offset - 112 * k) then
			local pays = string.match(line, ": (.+)$")
			if pays then line = sentence(pays) end
		end
		shown.sub.Text = line
		shown.word.Text = calm(old.go.Text)
		shown.bar.Visible = share ~= nil
		if share then setBar(share) end
		local y = if share then 108 else 90
		shown.go.Position, shown.go.Size = UDim2.new(0.5, 0, 0, (y + 19) * k), UDim2.new(1, -24 * k, 0, 38 * k)
		card.AnchorPoint, card.Position, card.Size = Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.fromOffset(GlowHud.StripBox().X.Offset, (y + (if Players.LocalPlayer:GetAttribute("BoostsInGoal") == true then 88 else 50)) * k)
	end
	for _, item in ipairs({ old.label, old.head, old.sub, old.go }) do item:GetPropertyChangedSignal("Text"):Connect(layout) end
	old.picture:GetPropertyChangedSignal("Image"):Connect(layout)
	Players.LocalPlayer:GetAttributeChangedSignal("BoostsInGoal"):Connect(layout)
	require(script.Parent.Layout).OnViewport(layout)
	layout()
	return function(value: number?) share = value layout() end
end

return GlowHud
