-- IconMenus.Walk: the walking screen's tiles in the bought icons' look. The old scripts keep every rule (locks, dots, places); this paints.
local Players = game:GetService("Players")
local Shared = script.Parent.Parent.Parent
local M = require(script.Parent)
local IconArt = require(Shared.Config.IconArt)
local Glow = require(script.Parent.Parent.Glow)
local C = M.Color
local Walk = {}
Walk.Gap = 16 -- (SideMenu units, under a tile of 60)
function Walk.Share(onScreen: number): number -- a tile is 68 px of the 844 px drawing on a phone, 92 of 1220 on a PC
	local s = Glow.Screen()
	return (if s.phone then 68 else 92) * s.unit / math.max(onScreen, 1)
end
local LOOK = { Store = { "bag", "Shop", C.Red }, Muscles = { "dumbbell", "Body", C.Purple }, Inventory = { "gymbag", "Items", C.Blue }, Menu = { "more", "More", C.Green },
	TopAdvent = { "calendar", "Xmas", C.Red }, TopDaily = { "gifts", "Daily", C.Red } }
function Walk.Has(id: string): boolean return LOOK[id] ~= nil end

-- the same table SideMenu's own makeTile gives back
function Walk.Tile(id: string, cfg, parent: Instance, size: number)
	local Theme = require(script.Parent.Parent.Theme)
	local UIBus = require(script.Parent.Parent.UIBus)
	local look = LOOK[id]
	local s = size
	local button = Glow.New("TextButton", { Name = id, Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(s, s), ZIndex = 2 }, parent)
	local face = Glow.New("Frame", { Name = "Face", Size = UDim2.fromScale(1, 1), ZIndex = 2 }, button)
	local ring = M.Tint(face, look[3], s / 92)
	local art = M.Icon(face, look[1], s * 0.03, -s * 0.21, s * 0.94)
	local label = M.Text(face, look[2], s * 0.25, -10, s * 0.71, s + 20, nil, nil, { Name = "Label" })
	label:SetAttribute("AllowSmall", true)
	-- (an old script writes some words in capitals: XMAS)
	label:GetPropertyChangedSignal("Text"):Connect(function() if label.Text ~= look[2] and string.upper(look[2]) == label.Text then label.Text = look[2] end end)
	local dot = M.Dot(face, s - 14, -8, "!", s * 0.33)
	dot.Name, dot.Visible = "Badge", false
	Glow.Press(button)
	local entry = { id = id, order = if id == "Muscles" then 2.5 else (cfg.order or 50), button = button, label = label, count = 0, dot = false, active = false, hover = false,
		face = face, border = ring, isNew = false, locked = false, inDrawer = false }
	function entry.paint()
		Theme.Tween(ring, { ImageColor3 = if entry.active and not entry.locked then C.White else look[3], ImageTransparency = if entry.hover or entry.active then 0 else 0.15 }, 0.15)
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
	Glow.Glass(face, 0.8, C.Orange)
	-- (your Roblox head picture, never a live copy of the body: a copy taken before the clothes had loaded showed a bare chest)
	M.Icon(face, "rbxthumb://type=AvatarHeadShot&id=" .. Players.LocalPlayer.UserId .. "&w=150&h=150", 0, 0, 62, { Name = "You", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0) })
	local word = M.Text(face, "", 19, 72, 7, 90, nil, Enum.TextXAlignment.Left, { Name = "Word" })
	local big = M.Text(face, "", 26, 0, 6, 66, C.Warm, Enum.TextXAlignment.Right, { Name = "Big", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -34, 0, 4) })
	local todo = M.Text(face, "", 15.5, 72, 32, 162, C.Warm, Enum.TextXAlignment.Left, { Name = "Needs" }) -- (what to train: "Needs legs")
	local track, set = Glow.Bar(face, C.Orange, { Name = "Bar", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 72, 1, -10), Size = UDim2.new(1, -108, 0, 14) }, 14)
	local function words()
		local text = title.Text
		local ready = text == "TAP TO GROW" or text == "ALTER NOW"
		word.Text = if text == "TAP TO GROW" then "Grow now!" elseif text == "ALTER NOW" then "Change now!" elseif text == "HALL OF FAME" then "Hall of Fame"
			elseif string.sub(text, 1, 6) == "NEXT: " then string.sub(text, 7, 7) .. string.lower(string.sub(text, 8)) else "Grow!"
		big.Text = pct.Text
		-- ("SHOULDERS FULL · TRAIN CHEST": only what to do now fits)
		local say = string.match(needs.Text, "· (.+)$") or needs.Text
		todo.Text = string.upper(string.sub(say, 1, 1)) .. (if string.upper(say) == say then string.lower(string.sub(say, 2)) else string.sub(say, 2))
		set((tonumber((string.gsub(pct.Text, "%D", ""))) or 0) / 100)
		word.TextColor3 = if ready then Color3.fromHex("#7DFFB0") else C.White
	end
	local _ = track
	title:GetPropertyChangedSignal("Text"):Connect(words)
	pct:GetPropertyChangedSignal("Text"):Connect(words)
	needs:GetPropertyChangedSignal("Text"):Connect(words)
	words()
end
-- a slot of the item bar: its picture and a big xN
function Walk.Slot(face: GuiObject, boostId: string?, count: TextLabel)
	local art = IconArt.Item[boostId or ""]
	local old = face:FindFirstChild("Icon")
	if art and old then
		old.Visible = false
		M.Icon(face, art, 0, 0, 10, { Name = "Picture", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromScale(0.86, 0.86) })
	end
	count.TextSize, count.Size, count.Position = 16, UDim2.fromOffset(36, 18), UDim2.new(1, -2, 1, -1)
	count.FontFace = Glow.Black
	count:SetAttribute("KeepFont", true)
end
return Walk
