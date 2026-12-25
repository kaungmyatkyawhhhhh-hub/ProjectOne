--[[
	MarketKit (client, 24 Dec 2026): what the NIGHT MARKET, the IMPORT CRATES and the ODDS share. A thin layer over
	PackKit: the window, the panels, the buttons, the letters and the motions are PackKit's, so these screens look like
	the shop. Here: the sizes, the rarity colours, a label that shrinks to its box, a button with two lines, the "?"
	chance tiles, one 3D car, the crate pictures (CrateArt), and what closes a window.
	  * nothing runs while no window is open; a window is built when it opens and destroyed when it closes
	Written without Luau-only grammar, so tools/market/preview.py can draw the screens without Studio.
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarBuilder = require(Shared:WaitForChild("CarBuilder"))
local Cars = require(Shared:WaitForChild("Cars"))
local S = require(Shared:WaitForChild("Strings"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local CarPhotos = require(script.Parent:WaitForChild("CarPhotos"))
local CarSkin = require(script.Parent:WaitForChild("CarSkin"))
local CrateArt = require(script.Parent:WaitForChild("CrateArt"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local PartArt = require(script.Parent:WaitForChild("PartArt"))
local UI = require(script.Parent:WaitForChild("UI"))

local new = UI.kit.new
local MarketKit = {}

---------------------------------------------------------------------
-- The look
---------------------------------------------------------------------
local function hex(s)
	return Color3.fromHex(s)
end
MarketKit.hex = hex
local HEAVY, BOLD = Pack.FONT, Pack.FONT_BOLD
MarketKit.HEAVY, MarketKit.BOLD, MarketKit.MEDIUM = HEAVY, BOLD, BOLD

local INK, WHITE = Pack.INK, Pack.WHITE
local GOLD = Pack.GOLD
local GOLD_TEXT = hex("#ffd078")
local GREY = hex("#dfe6f2")
local RED = hex("#ff8a8a")
MarketKit.INK, MarketKit.WHITE, MarketKit.GOLD, MarketKit.GOLD_TEXT = INK, WHITE, GOLD, GOLD_TEXT
MarketKit.GREY, MarketKit.RED, MarketKit.GREEN = GREY, RED, Pack.MONEY

-- a rarity's colour and its text colour
MarketKit.RARITY = {
	Common = { hex("#8d95a3"), hex("#d6dae0") },
	Uncommon = { hex("#2fae5a"), hex("#7ef0a4") },
	Rare = { hex("#2f7bea"), hex("#84beff") },
	Epic = { hex("#9b45e4"), hex("#d6a0ff") },
	Legendary = { hex("#ff9a1f"), hex("#ffd078") },
	Mythic = { hex("#f0355a"), hex("#ff9aac") },
	Hypercar = { hex("#22c7e8"), hex("#a4f1ff") },
}
-- a container: the paint of its walls, the paint of its frame, its card (PackKit.LOOK)
MarketKit.CRATE = {
	Basic = { hex("#5f88ad"), hex("#527899"), "grey" },
	Premium = { hex("#343947"), hex("#e0a02a"), "amber" },
	Skyfreight = { hex("#ff8424"), hex("#e05c0c"), "cyan" },
}

-- the sizes: g gap, p padding, fn name, fs small, sh the "?", fo chance, ft its rarity, bh button, fb button text, ff foot,
-- iw picture, bw buy button, fp price
local PHONE = { g = 7, p = 9, fn = 20, fs = 11.5, sh = 14, fo = 15, ft = 12, bh = 42, fb = 15.5, ff = 11.5, iw = 88, bw = 80, fp = 20, phone = true }
local PC = { g = 16, p = 20, fn = 38, fs = 21, sh = 28, fo = 27, ft = 18, bh = 74, fb = 27, ff = 21, iw = 176, bw = 160, fp = 38, phone = false }

function MarketKit.money(n)
	return UI.formatCash(n)
end

-- a price in Robux: "1,699"
function MarketKit.comma(n)
	return string.sub(UI.formatCash(n), 2)
end

-- "$3.75M" where the long number doesn't fit
function MarketKit.short(n)
	if n < 1000000 then
		return UI.formatCash(n)
	end
	local s = string.format("%.2f", n / 1000000)
	s = string.gsub(s, "0+$", "")
	s = string.gsub(s, "%.$", "")
	return "$" .. s .. "M"
end

function MarketKit.rarityName(r)
	return S.get("rarity." .. string.lower(r))
end

-- the short plain version of anything that moves
function MarketKit.calm()
	return LowEnd.on == true or GuiService.ReducedMotionEnabled == true
end

---------------------------------------------------------------------
-- Small pieces
---------------------------------------------------------------------
-- a label in the box x, y, w, h (numbers, or UDims in props). It shrinks when the words are too long
function MarketKit.text(parent, str, size, x, y, w, h, props)
	local base = {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		Text = str,
		FontFace = BOLD,
		TextColor3 = WHITE,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	}
	if props then
		for k, v in pairs(props) do
			base[k] = v
		end
	end
	local l = new("TextLabel", base)
	Pack.fit(l, math.max(8, Pack.textSize(size)))
	-- (every word has the pack's black line: grey words got lost on the bright cards)
	new("UIStroke", { Color = INK, Thickness = math.max(0.7, size * (if base.FontFace == HEAVY then 0.085 else 0.065)), LineJoinMode = Enum.LineJoinMode.Round, Parent = l })
	return l
end
local text = MarketKit.text

-- a card's colours from one colour (as in PackKit.LOOK)
function MarketKit.look(color)
	return Pack.look(color)
end
-- the plain dark card
local DARK_LOOK = Pack.LOOK.dark

-- look: a colour's MarketKit.look(...), a name in PackKit.LOOK, or nil = the plain dark one. best = the one that counts: a gold
-- outline with a soft glow inside it
function MarketKit.card(parent, x, y, w, h, v, best, look)
	if type(look) == "string" then
		look = Pack.LOOK[look]
	end
	local f = Pack.card(look or DARK_LOOK, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Parent = parent })
	if best then
		new("Frame", { Name = "Glow", BackgroundColor3 = GOLD, BackgroundTransparency = 0.86, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = f }, {
			new("UIStroke", { Color = GOLD, Thickness = Pack.K * 0.9, LineJoinMode = Enum.LineJoinMode.Miter }),
		})
	end
	return f
end

-- a button with a big line and a small line. kind: "gold" (the one to press, green), "pick" (the window's colour), "dark" /
-- "plain" (dark, white words), "off" (dark, grey words), "red"
local STYLE = { gold = "go", pick = "pick", dark = "dark", plain = "dark", off = "off", red = "red" }
function MarketKit.button(parent, x, y, w, h, v, kind, big, small, onPress)
	local b, bigL = Pack.button("dark", "", v.fb, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(x + w / 2, y + h / 2),
		Size = UDim2.fromOffset(w, h),
		ZIndex = 3,
		Parent = parent,
	})
	Pack.fit(bigL, Pack.textSize(v.fb), 8)
	local smallL = text(b, "", v.fb * 0.76, 5, h * 0.52, w - 10, h * 0.34, { FontFace = HEAVY, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 })
	local out = { b = b, big = bigL, small = smallL, kind = nil }
	function out.set(newKind, newBig, newSmall)
		if newKind and newKind ~= out.kind then
			out.kind = newKind
			Pack.paint(b, STYLE[newKind])
			local ink = WHITE
			if newKind == "off" then
				ink = hex("#c6cedd")
			end
			bigL.TextColor3, smallL.TextColor3 = ink, ink
		end
		if newBig then
			bigL.Text = newBig
		end
		if newSmall then
			smallL.Text = newSmall
			smallL.Visible = newSmall ~= ""
			if newSmall == "" then
				bigL.Position = UDim2.fromOffset(5, h * 0.12)
				bigL.Size = UDim2.fromOffset(w - 10, h * 0.7)
			else
				bigL.Position = UDim2.fromOffset(5, h * 0.09)
				bigL.Size = UDim2.fromOffset(w - 10, h * 0.44)
			end
		end
	end
	out.set(kind, big, small or "")
	local function pressed()
		Audio.click()
		onPress(out)
	end
	b.Activated:Connect(pressed)
	if h < 44 then
		-- (a low button on a phone: its touch area is 48 high, over its edges)
		local pad = new("TextButton", { Name = "Pad", Text = "", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(math.max(w, 48), 48), ZIndex = 5, Parent = b })
		pad.Activated:Connect(pressed)
	end
	return out
end

-- a piece of the crate sheet (CrateArt.at): its middle, size and colour in props
function MarketKit.art(name, props)
	local at = CrateArt.at[name]
	local p = {
		Name = name,
		BackgroundTransparency = 1,
		Image = CrateArt.sheet,
		ImageRectOffset = Vector2.new(at[1], at[2]),
		ImageRectSize = Vector2.new(at[3], at[4]),
	}
	for k, val in pairs(props) do
		p[k] = val
	end
	return new("ImageLabel", p)
end

-- a car in the dark: nobody knows yet which one it is
function MarketKit.darkCar(parent, x, y, w, h)
	return MarketKit.art("Car", { ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 3, Parent = parent })
end

-- one chance: a dark car with a "?", the chance, the rarity's name
function MarketKit.oddsTile(parent, x, y, w, h, v, rarity, chance, small)
	local c = MarketKit.RARITY[rarity]
	local k = 1
	if small then
		k = 0.87
	end
	local f = Pack.card(MarketKit.look(c[1]), { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 3, Parent = parent })
	MarketKit.darkCar(f, w * 0.06, h * 0.03, w * 0.88, h * 0.44)
	text(f, "?", v.sh, 0, h * 0.05, w, h * 0.38, { FontFace = HEAVY, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 })
	text(f, string.format("%g%%", chance), v.fo * k, 2, h * 0.44, w - 4, h * 0.29, { FontFace = HEAVY, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 })
	text(f, MarketKit.rarityName(rarity), v.ft, 2, h * 0.71, w - 4, h * 0.24, { TextColor3 = c[2]:Lerp(WHITE, 0.4), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 })
	return f
end

-- an outlined bar that fills to its share
function MarketKit.bar(parent, x, y, w, h, v, share)
	local _, fill = Pack.bar({ Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 3, Parent = parent }, Pack.K * 0.8)
	Pack.fill(fill, share)
end

-- an icon that is a white picture, tinted
function MarketKit.picture(parent, id, x, y, w, h, color)
	return new("ImageLabel", { BackgroundTransparency = 1, Image = id, ImageColor3 = color or WHITE, ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 3, Parent = parent })
end

-- a car of the game, standing on y 0 with its nose to -Z (nil when it can't be made). It takes a moment. A light model,
-- or full: the whole car as it drives in the world (cabin, glass, lamps, badge covers)
function MarketKit.carModel(id, full)
	local ok, m = pcall(CarBuilder.build, Cars.get(id), { anchored = true, interior = false, lite = not full })
	if not ok or not m then
		return nil
	end
	pcall(CarSkin.apply, m, true, not full)
	m:PivotTo(CFrame.new(0, (m:GetAttribute("Height") or 4) / 2, 0))
	return m
end

-- the one 3D car (the caller never shows two). It is made a frame later, so the window is there at once
function MarketKit.car(parent, id, x, y, w, h)
	local vp = new("ViewportFrame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		Ambient = Color3.fromRGB(170, 170, 180),
		LightColor = Color3.fromRGB(255, 250, 240),
		LightDirection = Vector3.new(-0.5, -1, 0.4),
		ZIndex = 3,
		Parent = parent,
	})
	task.spawn(function()
		task.wait()
		if not vp.Parent then
			return
		end
		local m = MarketKit.carModel(id)
		if not m then
			return
		end
		if not vp.Parent then
			m:Destroy()
			return
		end
		local tall = m:GetAttribute("Height") or 4
		local long = m:GetAttribute("Length") or 14
		m.Parent = vp
		-- far enough for the whole car in a wide or a narrow box
		local cam = new("Camera", { FieldOfView = 30, Parent = vp })
		local far = math.max(1, 1.75 / math.max(0.4, w / h))
		cam.CFrame = CFrame.lookAt(Vector3.new(long * 0.98 * far, long * 0.4 * far, -long * 1.06 * far), Vector3.new(0, tall * 0.42, 0))
		vp.CurrentCamera = cam
	end)
	return vp
end

-- a soft round light behind a picture (our street lamps' glow: tools/yangon/city/lamp_glow.py)
MarketKit.HALO = "rbxassetid://83825952241880"

--[[ a car's studio photo (tools/ui_pack/car_photos.py, ids in CarPhotos), whole inside `props`' box; nil for a car without
	one. Two layers: the paint in light grey, tinted with `color` (nil: the car's own), and all the rest with the reflections ]]
local function deep(v) -- (measured against real renders: the tinted layer comes out paler than the paint, this halves the difference)
	return v * v * (3 - 2 * v)
end
function MarketKit.photo(id, color, props)
	local shot = CarPhotos[Cars.modelOf(id)]
	if not shot then
		return nil
	end
	local c = color or Cars.get(id).Color
	local tint = Color3.new(deep(c.R), deep(c.G), deep(c.B))
	local f = new("Frame", { Name = "CarPhoto", BackgroundTransparency = 1, ZIndex = 3 })
	for i = 1, 2 do
		new("ImageLabel", { Name = "Layer" .. i, BackgroundTransparency = 1, Image = shot[i], ImageColor3 = if i == 1 then tint else WHITE, ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromScale(1, 1), ZIndex = 2 + i, Parent = f })
	end
	for key, value in pairs(props) do
		f[key] = value
	end
	return f
end

-- a car in the box x, y, w, h: its photo, or the live 3D model while it has none
function MarketKit.carPicture(parent, id, x, y, w, h, color)
	return MarketKit.photo(id, color, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Parent = parent }) or MarketKit.car(parent, id, x, y, w, h)
end

-- a part's studio photo (tools/ui_pack/part_photos.py), or its white icon in `color` while it has none
function MarketKit.partPicture(parent, icon, x, y, w, h, color)
	local photo = PartArt.Engine[icon] or PartArt.Photo[icon] -- (an engine: its part id)
	local size = math.floor(math.min(w, h * (if photo then 1 else 0.86)))
	return MarketKit.picture(parent, photo or PartArt[icon] or "", x + (w - size) / 2, y + (h - size) / 2, size, size, if photo then WHITE else color)
end

-- the red sale tag in a card's corner
function MarketKit.sale(card, words, v)
	local tag = Pack.piece("badge", Pack.K * 0.8, { Name = "Sale", AnchorPoint = Vector2.new(1, 0), Rotation = -6, Position = UDim2.new(1, -v.p, 0, v.p * 0.8 + v.fn * 1.12), Size = UDim2.fromOffset(v.fs * 4.2, v.fs * 1.75), ZIndex = 5, Parent = card })
	Pack.text(words, v.fs * 1.15, 0, { ZIndex = 6, Parent = tag })
	return tag
end

-- a crate's picture on its card (a render of our own container: tools/market/container). It is drawn larger than its box:
-- the picture has an empty edge, where its soft shadow ends
function MarketKit.crate(parent, crate, x, y, w, h)
	return MarketKit.art(crate, { ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x + w / 2, y + h / 2), Size = UDim2.fromOffset(w * 1.17, h * 1.17), ZIndex = 3, Parent = parent })
end

---------------------------------------------------------------------
-- The window
---------------------------------------------------------------------
local openWindow = nil
MarketKit.covered = false

--[[ o = { name, title, accent + icon (PackKit's), foot = { lines }, under = a ScreenGui to hide meanwhile,
	still = function: is the menu of `under` still open? (it is only shown again when it is),
	clock = true: the time in the title bar, side = true: room for a button there, onClose }
-> win: v (sizes), W, bodyH (the room inside), fullH + foot(on) (the foot lines' room too), gui, frame (PackKit's window), scale, body, newBody(), say(text, color),
	setTitle, cash(n), clockText(time), side = { x, y, w, h } in `frame`, close(), back (set it: what Escape does first;
	returns true when it did something) ]]
function MarketKit.window(o)
	if openWindow then
		openWindow.close()
	end
	local win = { alive = true }
	openWindow = win
	local v = PC
	if Pack.phone then
		v = PHONE
	end
	local gui = new("ScreenGui", {
		Name = o.name,
		ResetOnSpawn = false,
		DisplayOrder = 50,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ClipToDeviceSafeArea = false,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	})
	local accentBefore, lastBefore = Pack.ACCENT, Pack.last
	local pack = Pack.open(gui, o.title, function()
		Audio.click()
		win.close()
	end, nil, { Accent = o.accent, Icon = o.icon })
	local frame, page = pack.frame, pack.page
	local footH = math.floor(v.ff * 1.75)
	win.pack = pack
	win.v, win.gui, win.frame, win.scale, win.W = v, gui, frame, pack.scale, pack.w
	win.bodyH, win.fullH = pack.h - footH, pack.h
	win.conns = {}
	function win.setTitle(str)
		pack.title.Text = str
	end

	-- in the title bar, right to left: the X, the money, the clock or a button (its places: the shop's)
	local barH = pack.bar.Size.Y.Offset
	local right = frame.Size.X.Offset - math.floor(barH * 1.12) - v.g
	local moneyW = v.fn * 7
	local cashText = text(frame, "", v.fn * 1.08, right - moneyW, barH * 0.1, moneyW, barH * 0.74, { Name = "Cash", FontFace = HEAVY, TextColor3 = Pack.MONEY, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3 })
	function win.cash(n)
		cashText.Text = MarketKit.money(n)
	end
	win.cash(UI.getCash())
	local rightEdge = right - moneyW - v.g
	local free = rightEdge - pack.free
	if o.clock then
		local cw = math.min(free, v.fs * 20)
		local l = text(frame, "", v.fs * 1.2, rightEdge - cw, barH * 0.1, cw, barH * 0.74, { FontFace = HEAVY, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3 })
		function win.clockText(time)
			if cw >= v.fs * 11 then
				l.Text = S.get("nm.newIn", time)
			else
				l.Text = time
			end
		end
	end
	if o.side then
		local w = math.min(free, v.bw * 2.6)
		win.side = { x = rightEdge - w, y = barH * 0.1, w = w, h = barH * 0.74 }
	end

	-- the foot line, and messages in its place
	local foot = new("Frame", { Name = "Foot", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, v.p * 0.35), Size = UDim2.new(1, 0, 0, footH), ZIndex = 5, Parent = page })
	local footLines = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = foot })
	local n = #o.foot
	for i, str in ipairs(o.foot) do
		text(footLines, str, v.ff, 0, 0, 0, 0, {
			TextColor3 = GREY,
			TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.new((i - 1) / n, 6, 0.1, 0),
			Size = UDim2.new(1 / n, -12, 0.9, 0),
		})
	end
	local sayText = text(foot, "", v.ff * 1.15, 8, 0, pack.w - 16, footH, { FontFace = HEAVY, TextXAlignment = Enum.TextXAlignment.Center, Visible = false })
	local said, lines = 0, true
	-- a page without the foot lines (the ODDS page): its body may be win.fullH high
	function win.foot(on)
		lines = on
		footLines.Visible = on and not sayText.Visible
	end
	function win.say(str, color)
		if not win.alive then
			return
		end
		said = said + 1
		local mine = said
		if color == RED then
			Audio.ui("Error")
		end
		sayText.Text = str
		sayText.TextColor3 = color or WHITE
		sayText.Visible = true
		footLines.Visible = false
		Pack.hop(sayText)
		task.delay(3.5, function()
			if win.alive and said == mine then
				sayText.Visible = false
				footLines.Visible = lines
			end
		end)
	end

	function win.newBody()
		if win.body then
			win.body:Destroy()
			Pack.fresh() -- (another page: its cards come in one after the other too)
		end
		win.body = new("Frame", { Name = "Body", BackgroundTransparency = 1, Size = UDim2.fromOffset(win.W, win.bodyH), Parent = page })
		return win.body
	end

	-- the screen under it: hidden (its 3D pictures cost frames), and it leaves the keys alone (UI.overlayOpen)
	local under = o.under
	if under and under.Enabled then
		under.Enabled = false
	else
		under = nil
	end
	local modalBefore = UI.modalOpen == true
	UI.modalOpen = true
	UI.overlayOpen = true
	function win.close()
		if not win.alive then
			return
		end
		win.alive = false
		if openWindow == win then
			openWindow = nil
		end
		for _, c in ipairs(win.conns) do
			c:Disconnect()
		end
		gui:Destroy()
		Pack.ACCENT, Pack.last = accentBefore, lastBefore -- (the menu under it: its picked tabs, its money)
		-- (the menu under it may be closed by now: then it stays away and no screen is open any more)
		local there = not (o.under and not o.under.Parent) and not (o.still and not o.still())
		if under and there then
			under.Enabled = true
		end
		UI.modalOpen = modalBefore and there
		-- (a moment later: the key that closed this must not close the menu under it too)
		task.delay(0.15, function()
			if not openWindow then
				UI.overlayOpen = false
			end
		end)
		if o.onClose then
			o.onClose()
		end
	end
	if o.under then
		table.insert(win.conns, o.under.AncestryChanged:Connect(function()
			if not o.under.Parent then
				win.close()
			end
		end))
	end
	table.insert(win.conns, UserInputService.InputBegan:Connect(function(input)
		local key = input.KeyCode
		if MarketKit.covered then
			return -- (the "to go" card, ShortCash, lies over this)
		elseif key == Enum.KeyCode.Escape or key == Enum.KeyCode.Backspace or key == Enum.KeyCode.ButtonB then
			if not (win.back and win.back()) then
				Audio.ui("Close")
				win.close()
			end
		end
	end))
	Audio.ui("Open")
	return win
end

return MarketKit
