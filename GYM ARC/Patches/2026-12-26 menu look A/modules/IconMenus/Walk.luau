-- IconMenus.Walk: the walking screen's tiles in the bought icons' look. The old scripts keep every rule (locks, dots, places); this paints.
local Players = game:GetService("Players")
local Shared = script.Parent.Parent.Parent
local M = require(script.Parent)
local IconArt = require(Shared.Config.IconArt)
local Glow = require(script.Parent.Parent.Glow)
local Calm = require(script.Parent.Calm) -- (25 Dec) the calm walking screen, its own switch: IconCalm
local C = M.Color
local Walk = {}
Walk.Gap = 16 -- (SideMenu units, under a tile of 60)
function Walk.Share(onScreen: number): number -- a tile is 68 px of the 844 px drawing on a phone, 92 of 1220 on a PC
	local s = Glow.Screen()
	return (if s.phone then 68 else 92) * s.unit / math.max(onScreen, 1)
end
local B = IconArt.Button
local LOOK = { Store = { B.Shop, "Shop", M.Of("Store") }, Muscles = { B.Body, "Body", M.Of("Muscles") }, Inventory = { B.Items, "Items", M.Of("Inventory") }, Menu = { B.More, "More", M.Of("Menu") },
	TopAdvent = { "calendar", "Xmas", M.Of("TopAdvent") }, TopDaily = { "gifts", "Daily", M.Of("TopDaily") } }
function Walk.Has(id: string): boolean return LOOK[id] ~= nil end

-- the same table SideMenu's own makeTile gives back
function Walk.Tile(id: string, cfg, parent: Instance, size: number)
	local Theme = require(script.Parent.Parent.Theme)
	local UIBus = require(script.Parent.Parent.UIBus)
	local look = LOOK[id]
	local s = size
	local button = Glow.New("TextButton", { Name = id, Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(s, s), ZIndex = 2 }, parent)
	local face = Glow.New("Frame", { Name = "Face", Size = UDim2.fromScale(1, 1), ZIndex = 2 }, button)
	local ring = M.Tint(face, look[3], s / 92, s, s)
	local art = M.Icon(face, look[1], s * 0.04, -s * 0.24, s * 0.92) -- (it ends above the word)
	local label = M.Text(face, look[2], s * (if M.Skin() then 0.27 else 0.25), -10, s * (if M.Skin() then 0.68 else 0.71), s + 20, nil, nil, { Name = "Label" })
	label:SetAttribute("AllowSmall", true)
	-- (an old script writes some words in capitals: XMAS)
	if not M.A then label:GetPropertyChangedSignal("Text"):Connect(function() if label.Text ~= look[2] and string.upper(look[2]) == label.Text then label.Text = look[2] end end) end
	local dot = M.Dot(face, s - 14, -8, "!", s * 0.33)
	dot.Name, dot.Visible = "Badge", false
	Glow.Press(button)
	local entry = { id = id, order = if id == "Muscles" then 2.5 else (cfg.order or 50), button = button, label = label, count = 0, dot = false, active = false, hover = false,
		face = face, border = ring, isNew = false, locked = false, inDrawer = false }
	local skin = M.Skin()
	function entry.paint()
		if skin then return Theme.Tween(ring, { ImageTransparency = if (entry.active or entry.hover) and not entry.locked then 0 else 1 }, 0.15) end
		Theme.Tween(ring, { ImageColor3 = if entry.active and not entry.locked then C.White else look[3], ImageTransparency = if entry.hover or entry.active then 0 else 0.15 }, 0.15)
	end
	-- (calm screen, phone) smaller and in one column: the picture stays inside its tile, so the next word is never covered
	function entry.small(tiny: boolean)
		art.Position, art.Size = UDim2.fromOffset(s * (if tiny then 0.13 else 0.04), s * (if tiny then -0.06 else -0.24)), UDim2.fromOffset(s * (if tiny then 0.74 else 0.92), s * (if tiny then 0.74 else 0.92))
	end
	function entry.paintLock()
		art.ImageTransparency = if entry.locked then 0.6 else 0
		label.TextTransparency = if entry.locked then 0.5 else 0
		entry.paint()
	end
	function entry.paintBadge()
		dot.Visible = not entry.locked and (entry.isNew or entry.count > 0 or entry.dot) and not UIBus.InQuietStart()
		dot:FindFirstChild("Text").Text = if entry.count > 0 then tostring(math.min(entry.count, 99)) else "!"
	end
	button.MouseEnter:Connect(function() entry.hover = true entry.paint() end)
	button.MouseLeave:Connect(function() entry.hover = false entry.paint() end)
	button.Activated:Connect(function() entry.hover = false entry.paint() end) -- (the tiles hide under the mouse: MouseLeave never comes, the ring stayed on)
	entry.paint()
	return entry
end
-- the row at the top right: only Christmas (after Christmas: Daily) and the show's clock stay, the rest is in More
function Walk.Row(row: Instance, entries)
	if not M.On("More") then return end
	local away = row:FindFirstChild("IconAway") or Glow.New("Frame", { Name = "IconAway", Visible = false, Size = UDim2.fromOffset(0, 0) }, row) -- (not a Folder: tiles inside one are still drawn)
	local xmas = entries.Advent and (entries.Advent.button.Visible or entries.Advent.button:GetAttribute("SteppedAside"))
	for id, entry in pairs(entries) do
		local keep = id == "Show" or id == "Advent" or (id == "Daily" and not xmas)
		if Calm.Walking() and keep and id ~= "Show" then keep = (entry.dot or (entry.count or 0) > 0) and entry.button:GetAttribute("Present") ~= false end -- (only while a present is ready; else it waits in More)
		local want = if keep then row else away
		if entry.button.Parent ~= want then entry.button.Parent = want end
	end
end
-- the growth card: your own face, Grow!, the number and the bar (it reads the words the old card writes)
function Walk.Strip(strip: GuiObject, title: TextLabel, pct: TextLabel, needs: TextLabel)
	local away = Glow.New("Frame", { Name = "Away", Visible = false }, strip)
	for _, child in ipairs(strip:GetChildren()) do
		if child ~= away and child:IsA("GuiObject") then child.Parent = away elseif child:IsA("UIStroke") then child.Enabled = false end
	end
	strip:SetAttribute("GlowStrip", true)
	strip:SetAttribute("IconStrip", true) -- (ProgressClient then stops painting the old card under this one)
	local face = Glow.New("Frame", { Name = "IconCard", Size = UDim2.fromScale(1, 1), ZIndex = 2 }, strip)
	local card = M.Grow(face, "rbxthumb://type=AvatarHeadShot&id=" .. Players.LocalPlayer.UserId .. "&w=150&h=150")
	local word, big, todo, set = card.word, card.big, card.todo, card.set
	local function words()
		local text = string.upper(title.Text) -- (the kit writes TAP TO GROW as Tap To Grow: "Grow now!" never came)
		local ready = text == "TAP TO GROW" or text == "ALTER NOW"
		word.Text = if text == "TAP TO GROW" then "Grow now!" elseif text == "ALTER NOW" then "Change now!" elseif text == "HALL OF FAME" then "Hall of Fame"
			elseif string.sub(text, 1, 6) == "NEXT: " then string.sub(text, 7, 7) .. string.lower(string.sub(text, 8)) else "Grow!"
		word.Text = M.Caps(word.Text)
		big.Text = pct.Text
		-- ("SHOULDERS FULL · TRAIN CHEST": only what to do now fits)
		local say = string.match(needs.Text, "· (.+)$") or needs.Text
		todo.Text = string.upper(string.sub(say, 1, 1)) .. (if string.upper(say) == say then string.lower(string.sub(say, 2)) else string.sub(say, 2))
		todo.Text = M.Caps(todo.Text)
		set((tonumber((string.gsub(pct.Text, "%D", ""))) or 0) / 100)
		word.TextColor3 = if ready then Color3.fromHex("#7DFFB0") else C.White
	end
	title:GetPropertyChangedSignal("Text"):Connect(words)
	pct:GetPropertyChangedSignal("Text"):Connect(words)
	needs:GetPropertyChangedSignal("Text"):Connect(words)
	words()
	if Calm.On() then Calm.Strip(strip, face, title, pct, needs) end
end
-- a slot of the item bar: its picture and a big xN
function Walk.Slot(face: GuiObject, boostId: string?, count: TextLabel)
	local art = IconArt.Item[boostId or ""]
	local old = face:FindFirstChild("Icon")
	if art and old then
		old.Visible = false
		M.Icon(face, art, 0, 0, 10, { Name = "Picture", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromScale(0.86, 0.86) })
	end
	if M.Skin() then
		M.Slot(face, M.Of("Slot"))
		count.TextStrokeTransparency = 1
		count.ZIndex = 30001 -- (over the picture)
		if not count:FindFirstChildWhichIsA("UIStroke") then M.Edge(count, 13) end
	end
	count.TextSize, count.Size, count.Position = 16, UDim2.fromOffset(36, 18), UDim2.new(1, -2, 1, -1)
	count.FontFace = if M.Skin() then require(script.Parent.Paint).Font else Glow.Black
	if M.Skin() then count.TextSize, count.Position = if M.A then 20 else 15, UDim2.new(1, -2, 1, if M.A then -1 else 2) end
	if M.A then count.Size = UDim2.fromOffset(40, 21) end
	count:SetAttribute("KeepFont", true)
end
return Walk
