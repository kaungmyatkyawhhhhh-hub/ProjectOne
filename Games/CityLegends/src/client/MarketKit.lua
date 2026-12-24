--[[
	MarketKit (client, 24 Dec 2026): the pieces the NIGHT MARKET and the IMPORT CRATES screens share: the window (gold
	slanted title, cash, X, foot line), cards, gold / dark buttons, the "?" chance tiles, one 3D car, the container.
	Layout and sizes: the drawings the owner approved (vault "2026-12-24 Crate shop and dealer - drawings"): phone
	800 x 366, PC 1360 x 748, scaled to the screen. Outlines, title band, corners, buttons: PackKit's, like the shop
	(owner, 24 Dec: vault "2026-12-24 Pack tricks GUI - drawings", step 4).
	  * labels shrink to their box (TextScaled with a top size), so Burmese never runs out of it
	  * nothing runs while no window is open; a window is built when it opens and destroyed when it closes
	  * phones: the window keeps off the notch (DeviceSafeInsets) and off Roblox's own buttons (TopbarInset)
	Written without Luau-only grammar, so tools/market/preview.py can draw the screens without Studio.
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarBuilder = require(Shared:WaitForChild("CarBuilder"))
local Cars = require(Shared:WaitForChild("Cars"))
local S = require(Shared:WaitForChild("Strings"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local CarSkin = require(script.Parent:WaitForChild("CarSkin"))
local CrateArt = require(script.Parent:WaitForChild("CrateArt"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local UI = require(script.Parent:WaitForChild("UI"))

local new, tween = UI.kit.new, UI.kit.tween
local MarketKit = {}

---------------------------------------------------------------------
-- The look
---------------------------------------------------------------------
local function hex(s)
	return Color3.fromHex(s)
end
MarketKit.hex = hex
local FAMILY = "rbxasset://fonts/families/BuilderSans.json"
local HEAVY = Font.new(FAMILY, Enum.FontWeight.ExtraBold)
local BOLD = Font.new(FAMILY, Enum.FontWeight.Bold)
local MEDIUM = Font.new(FAMILY, Enum.FontWeight.Medium)
MarketKit.HEAVY, MarketKit.BOLD, MarketKit.MEDIUM = HEAVY, BOLD, MEDIUM

local INK = hex("#07080c")
local WHITE = hex("#ffffff")
local GOLD = hex("#ffc24a")
local GOLD_TEXT = hex("#ffd078")
local DARK_TEXT = hex("#1c1404")
local GREY = hex("#aeb5c6")
local RED = hex("#ff6b6b")
local GREEN = hex("#62e892")
MarketKit.INK, MarketKit.WHITE, MarketKit.GOLD, MarketKit.GOLD_TEXT = INK, WHITE, GOLD, GOLD_TEXT
MarketKit.GREY, MarketKit.RED, MarketKit.GREEN = GREY, RED, GREEN

-- a rarity's edge colour and its text colour
MarketKit.RARITY = {
	Common = { hex("#8d95a3"), hex("#d6dae0") },
	Uncommon = { hex("#2fae5a"), hex("#7ef0a4") },
	Rare = { hex("#2f7bea"), hex("#84beff") },
	Epic = { hex("#9b45e4"), hex("#d6a0ff") },
	Legendary = { hex("#ff9a1f"), hex("#ffd078") },
	Mythic = { hex("#f0355a"), hex("#ff9aac") },
	Hypercar = { hex("#22c7e8"), hex("#a4f1ff") },
}
-- a container's paint: dark, middle, light, stripe, frame, the light behind it
MarketKit.CRATE = {
	Basic = { hex("#1d2c3a"), hex("#35506a"), hex("#54789a"), hex("#e8edf3"), hex("#2b4056"), hex("#4f7ea8") },
	Premium = { hex("#07080b"), hex("#15171e"), hex("#2b2f3b"), hex("#ffc24a"), hex("#d99a26"), hex("#d08a1c") },
	Skyfreight = { hex("#8a2f00"), hex("#d9560a"), hex("#ff8424"), hex("#1f5fd0"), hex("#a63c04"), hex("#ff7a1c") },
}

-- the sizes: th title, g gap, k outline, p padding, fn name, fs small, sh the "?" car, fo chance, ft its rarity, bh button,
-- fb button text, ff foot, iw picture, bw buy button, fp price
local PHONE = { th = 42, g = 7, k = 2.5, p = 9, fn = 20, fs = 11.5, sh = 14, fo = 15, ft = 10, bh = 44, fb = 15.5, ff = 12, iw = 92, bw = 78, fp = 20, W = 800, H = 366, phone = true }
local PC = { th = 76, g = 16, k = 4.5, p = 20, fn = 36, fs = 19, sh = 27, fo = 25, ft = 16, bh = 66, fb = 24, ff = 20, iw = 176, bw = 150, fp = 38, W = 1360, H = 748, phone = false }

function MarketKit.money(n)
	return UI.formatCash(n)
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
local function corner(r)
	return new("UICorner", { CornerRadius = UDim.new(0, r) })
end
MarketKit.corner = corner

local function edge(color, thick)
	return new("UIStroke", { Color = color, Thickness = thick, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
MarketKit.edge = edge

local function down(...)
	-- top to bottom, evenly
	local list = { ... }
	local keys = {}
	for i, c in ipairs(list) do
		keys[i] = ColorSequenceKeypoint.new((i - 1) / (#list - 1), c)
	end
	return new("UIGradient", { Rotation = 90, Color = ColorSequence.new(keys) })
end
MarketKit.down = down

-- a label in the box x, y, w, h (numbers, or UDims in props). It shrinks when the words are too long
function MarketKit.text(parent, str, size, x, y, w, h, props)
	local base = {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		Text = str,
		FontFace = BOLD,
		TextColor3 = WHITE,
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	}
	if props then
		for k, v in pairs(props) do
			base[k] = v
		end
	end
	local l = new("TextLabel", base)
	-- (`size` is the drawing's px: Roblox needs 1.2 of it for letters that tall)
	Pack.fit(l, math.max(8, math.floor(size * 1.2 + 0.5)))
	if base.FontFace == HEAVY and base.TextColor3 ~= DARK_TEXT then
		new("UIStroke", { Color = INK, Thickness = math.max(1, size * 0.1), LineJoinMode = Enum.LineJoinMode.Round, Parent = l })
	end
	return l
end
local text = MarketKit.text

-- a card's colours from one colour: dark, lighter at the top, soft rays
function MarketKit.look(color)
	return { color:Lerp(hex("#10131c"), 0.62), color:Lerp(hex("#0b0d14"), 0.9), color:Lerp(WHITE, 0.45), 0.86 }
end

-- look: MarketKit.look(...), or nil = the plain dark one. best = a gold line inside the outline
function MarketKit.card(parent, x, y, w, h, v, best, look)
	local f = new("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Parent = parent })
	local bg = new("Frame", { Name = "Bg", BackgroundColor3 = WHITE, BorderSizePixel = 0, ClipsDescendants = true, Size = UDim2.fromScale(1, 1), Parent = f })
	if look then
		down(look[1], look[2]).Parent = bg
		-- (square: the rays stay round in a wide card)
		local d = math.max(w, h) * 1.7
		Pack.piece("rays", nil, { ImageColor3 = look[3], ImageTransparency = look[4], AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromOffset(d, d), Parent = bg })
	else
		down(hex("#262b3a"), hex("#161922"), hex("#0e1017")).Parent = bg
	end
	Pack.piece("edge", v.k, { Name = "Edge", Size = UDim2.fromScale(1, 1), Parent = f })
	if best then
		local n = v.k
		local line = new("Frame", { Name = "Best", BackgroundTransparency = 1, Position = UDim2.fromOffset(n * 1.6, n * 1.6), Size = UDim2.new(1, -n * 3.2, 1, -n * 3.2), Parent = f })
		new("UIStroke", { Color = GOLD, Thickness = n * 0.8, LineJoinMode = Enum.LineJoinMode.Miter, Parent = line })
	end
	return f
end

-- rays round the point x, y (the opening's result page; a card has its own)
function MarketKit.rays(parent, color, x, y, size)
	return Pack.piece("rays", nil, { ImageColor3 = color, ImageTransparency = 0.72, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(size, size), Parent = parent })
end

-- soft light in a card: a band of colour that fades to both ends (no picture needed)
function MarketKit.glow(parent, color, x, y, w, h, across)
	local rotation = 90
	if across then
		rotation = 0
	end
	return new("Frame", { BackgroundColor3 = color, BorderSizePixel = 0, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Parent = parent }, {
		new("UIGradient", {
			Rotation = rotation,
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.72), NumberSequenceKeypoint.new(1, 1) }),
		}),
	})
end

-- a button with a big line and a small line. kind: "gold", "dark" (gold words), "plain" (white words), "off", "red"
function MarketKit.button(parent, x, y, w, h, v, kind, big, small, onPress)
	local b = Pack.piece("dark", v.k, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(x + w / 2, y + h / 2),
		Size = UDim2.fromOffset(w, h),
		Parent = parent,
	}, "ImageButton")
	b.Name = "Button"
	-- (its words have no outline: they stand on the button's own colour)
	local bigL = text(b, "", v.fb, 5, 0, w - 10, h, { TextXAlignment = Enum.TextXAlignment.Center })
	bigL.FontFace = HEAVY
	local smallL = text(b, "", v.fb * 0.76, 5, h * 0.5, w - 10, h * 0.36, { TextXAlignment = Enum.TextXAlignment.Center })
	local out = { b = b, big = bigL, small = smallL, kind = nil }
	function out.set(newKind, newBig, newSmall)
		if newKind and newKind ~= out.kind then
			out.kind = newKind
			local ink, ink2 = DARK_TEXT, DARK_TEXT
			if newKind == "gold" then
				Pack.paint(b, "gold", v.k)
			elseif newKind == "red" then
				Pack.paint(b, "red", v.k)
				ink, ink2 = WHITE, WHITE
			else
				Pack.paint(b, "dark", v.k)
				if newKind == "dark" then
					ink, ink2 = GOLD_TEXT, WHITE
				elseif newKind == "plain" then
					ink, ink2 = WHITE, WHITE
				else
					ink, ink2 = hex("#a2a9ba"), hex("#a2a9ba")
				end
			end
			bigL.TextColor3 = ink
			smallL.TextColor3 = ink2
		end
		if newBig then
			bigL.Text = newBig
		end
		if newSmall then
			smallL.Text = newSmall
			smallL.Visible = newSmall ~= ""
			if newSmall == "" then
				bigL.Position = UDim2.fromOffset(5, h * 0.12)
				bigL.Size = UDim2.fromOffset(w - 10, h * 0.72)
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

-- a piece of the crate sheet
local function sheetPicture(parent, name, x, y, w, h, color)
	local at = CrateArt.at[name]
	return new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = CrateArt.sheet,
		ImageColor3 = color or WHITE,
		ImageRectOffset = Vector2.new(at[1], at[2]),
		ImageRectSize = Vector2.new(at[3], at[4]),
		ScaleType = Enum.ScaleType.Fit,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		Parent = parent,
	})
end

-- the dark shape of a car: nobody knows yet which one it is
function MarketKit.darkCar(parent, x, y, w, h)
	if CrateArt.sheet ~= "" then
		return sheetPicture(parent, "Car", x, y, w, h, INK)
	end
	local box = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Parent = parent })
	UI.kit.icon("car", box, math.min(w, h * 1.9), INK)
	return box
end

-- one chance: a dark car with a "?", the chance, the rarity's name
function MarketKit.oddsTile(parent, x, y, w, h, v, rarity, chance, small)
	local c = MarketKit.RARITY[rarity]
	local k = 1
	if small then
		k = 0.87
	end
	local f = new("Frame", { BackgroundColor3 = WHITE, BorderSizePixel = 0, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Parent = parent }, {
		down(c[1]:Lerp(hex("#0c0e16"), 0.2), c[1]:Lerp(hex("#0c0e16"), 0.68)),
	})
	Pack.piece("edge", v.k * 0.8, { Name = "Edge", Size = UDim2.fromScale(1, 1), Parent = f })
	local carH = v.sh * 1.3
	MarketKit.darkCar(f, w * 0.05, h * 0.05, w * 0.9, carH)
	text(f, "?", v.sh * 0.95, 0, h * 0.04, w, carH, { FontFace = HEAVY, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3 })
	text(f, string.format("%g%%", chance), v.fo * k, 2, h * 0.4, w - 4, h * 0.32, { FontFace = HEAVY, TextXAlignment = Enum.TextXAlignment.Center })
	text(f, MarketKit.rarityName(rarity), v.ft * k, 2, h * 0.69, w - 4, h * 0.27, { TextColor3 = c[2], TextXAlignment = Enum.TextXAlignment.Center })
	return f
end

-- an outlined bar with a gold fill
function MarketKit.bar(parent, x, y, w, h, v, share)
	local _, fill = Pack.bar({ Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Parent = parent }, v.k * 0.8)
	fill.Size = UDim2.fromScale(share, 1)
end

-- an icon that is a white picture, tinted
function MarketKit.picture(parent, id, x, y, w, h, color)
	return new("ImageLabel", { BackgroundTransparency = 1, Image = id, ImageColor3 = color or WHITE, ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Parent = parent })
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
		Parent = parent,
	})
	task.spawn(function()
		task.wait()
		if not vp.Parent then
			return
		end
		local ok, m = pcall(CarBuilder.build, Cars.get(id), { anchored = true, interior = false, lite = true })
		if not ok or not m then
			return
		end
		pcall(CarSkin.apply, m, true, true)
		if not vp.Parent then
			m:Destroy()
			return
		end
		local tall = m:GetAttribute("Height") or 4
		local long = m:GetAttribute("Length") or 14
		m:PivotTo(CFrame.new(0, tall / 2, 0))
		m.Parent = vp
		-- far enough for the whole car in a wide or a narrow box
		local cam = new("Camera", { FieldOfView = 30, Parent = vp })
		local far = math.max(1, 1.75 / math.max(0.4, w / h))
		cam.CFrame = CFrame.lookAt(Vector3.new(long * 0.98 * far, long * 0.4 * far, -long * 1.06 * far), Vector3.new(0, tall * 0.42, 0))
		vp.CurrentCamera = cam
	end)
	return vp
end

---------------------------------------------------------------------
-- The container
---------------------------------------------------------------------
-- the front of a container, from flat pieces: a frame and two doors with ribs, rods, a stripe. Returns the holder and
-- the two doors (each turns on its outer side by getting narrow: CrateOpening)
function MarketKit.container(parent, crate, x, y, w, h)
	local c = MarketKit.CRATE[crate]
	local t = math.max(3, w * 0.03)
	local f = new("Frame", { BackgroundColor3 = c[5], BorderSizePixel = 0, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Parent = parent }, { corner(t * 0.7), edge(INK, 2) })
	local inside = new("Frame", { Name = "Inside", BackgroundColor3 = hex("#05060a"), BorderSizePixel = 0, Position = UDim2.fromOffset(t, t), Size = UDim2.fromOffset(w - 2 * t, h - 2 * t), ClipsDescendants = true, Parent = f })
	local doors = {}
	local dw, dh = (w - 2 * t) / 2, h - 2 * t
	for side = 0, 1 do
		local d = new("Frame", {
			Name = "Door",
			BackgroundColor3 = WHITE,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(side, 0),
			Position = UDim2.fromScale(side, 0),
			Size = UDim2.fromScale(0.5, 1),
			ClipsDescendants = true,
			ZIndex = 3,
			Parent = inside,
		}, { down(c[3], c[2], c[1]) })
		for i = 1, 5 do
			new("Frame", { BackgroundColor3 = INK, BackgroundTransparency = 0.72, BorderSizePixel = 0, Position = UDim2.fromScale(i / 6 - 0.02, 0.05), Size = UDim2.fromScale(0.04, 0.9), ZIndex = 3, Parent = d })
		end
		new("Frame", { BackgroundColor3 = c[4], BorderSizePixel = 0, Position = UDim2.fromScale(0, 0.62), Size = UDim2.fromScale(1, 0.15), ZIndex = 3, Parent = d })
		for i = 0, 1 do
			local at = 0.28 + i * 0.44
			new("Frame", { BackgroundColor3 = hex("#c9ced8"), BorderSizePixel = 0, Position = UDim2.fromScale(at - 0.015, 0.03), Size = UDim2.new(0.03, 0, 0.94, 0), ZIndex = 4, Parent = d })
			new("Frame", { BackgroundColor3 = hex("#e8ebf1"), BorderSizePixel = 0, Position = UDim2.fromScale(at - 0.015, 0.5), Size = UDim2.new(0.17, 0, 0.035, 0), ZIndex = 4, Parent = d })
		end
		new("Frame", { BackgroundColor3 = INK, BackgroundTransparency = 0.3, BorderSizePixel = 0, AnchorPoint = Vector2.new(1 - side, 0), Position = UDim2.fromScale(1 - side, 0), Size = UDim2.new(0, 1.5, 1, 0), ZIndex = 5, Parent = d })
		doors[side + 1] = d
	end
	return f, doors, inside, dw, dh
end

-- a crate's picture on its card
function MarketKit.crate(parent, crate, x, y, w, h)
	if CrateArt.sheet ~= "" then
		return sheetPicture(parent, crate, x, y, w, h)
	end
	local ch = h * 0.8
	local cw = math.min(w * 0.8, ch * 1.5)
	return (MarketKit.container(parent, crate, x + (w - cw) / 2, y + (h - ch) / 2, cw, ch))
end

---------------------------------------------------------------------
-- The window
---------------------------------------------------------------------
-- the shop's slanted gold title. It sticks out a little at the top left; its words start at x
local function titleBand(parent, str, x, v, words)
	local th, out = v.th, v.k * 1.4
	local w = x + th * (0.5 + words + 0.55)
	Pack.piece("slant_band", th / 16, { Name = "Title", Position = UDim2.fromOffset(-out, -out), Size = UDim2.fromOffset(w + out, th + out), Parent = parent })
	return text(parent, str, th * 0.56, x + th * 0.42, -out * 0.5 + th * 0.1, th * words, th * 0.8, { FontFace = HEAVY, TextColor3 = DARK_TEXT, ZIndex = 3 }), w - x
end

local openWindow = nil

--[[ o = { name, title, words = the title's width in title heights, foot = { lines }, under = a ScreenGui to hide meanwhile,
	still = function: is the menu of `under` still open? (it is only shown again when it is),
	clock = true: a box for the time, side = true: room for a button, onClose }
-> win: v (sizes), W, H, root, body (y 0 = under the title; bodyH high), say(text, color), setTitle, cash(n), clockText(long,
	time), side = { x, w }, close(), back (set it: what Escape does first; returns true when it did something) ]]
function MarketKit.window(o)
	if openWindow then
		openWindow.close()
	end
	local win = { alive = true }
	openWindow = win
	local gui = new("ScreenGui", {
		Name = o.name,
		ResetOnSpawn = false,
		DisplayOrder = 50,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ClipToDeviceSafeArea = false,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	})
	win.gui = gui
	local function screen()
		if RunService:IsStudio() and workspace:GetAttribute("PreviewPhone") then
			return 812, 375 -- (tools/mobile/phone_preview.luau)
		end
		local a = gui.AbsoluteSize
		if a.X < 10 then
			a = workspace.CurrentCamera.ViewportSize
		end
		return a.X, a.Y
	end
	local sw, sh = screen()
	local v = PC
	local W, H = PC.W, PC.H
	local function scaleFor(w, h)
		return math.max(0.5, math.min(1.4, w / 1600, h / 900))
	end
	if sh < 520 or sw < 1000 then
		v = PHONE
		local k = math.min(1, sw / 640, sh / 348)
		W = math.min(sw / k - 16, PHONE.W)
		H = math.min(sh / k - 12, PHONE.H)
		scaleFor = function(w, h)
			return math.max(0.5, math.min(1, w / (W + 16), h / (H + 12)))
		end
		if sw > 860 and sh > 400 then
			-- (a tablet: the phone layout, bigger)
			scaleFor = function(w, h)
				return math.max(0.5, math.min(1.6, w / (W + 40), h / (H + 40)))
			end
		end
	end
	win.v, win.W, win.H = v, W, H

	-- the dark behind it covers the whole screen, the parts beside the notch too
	new("Frame", { Name = "Dark", BackgroundColor3 = INK, BackgroundTransparency = 0.28, BorderSizePixel = 0, Active = true, Position = UDim2.fromOffset(-200, -200), Size = UDim2.new(1, 400, 1, 400), Parent = gui })
	local root = new("Frame", { Name = "Window", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H), Parent = gui })
	win.root = root
	local scale = new("UIScale", { Scale = scaleFor(sw, sh), Parent = root })
	win.conns = {}
	table.insert(win.conns, gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		scale.Scale = scaleFor(screen())
	end))

	-- the title row: Roblox's own buttons sit in the top left corner of a phone
	local th, g = v.th, v.g
	local left = 0
	if v.phone then
		pcall(function()
			local k = scale.Scale
			local edgeX = (gui.AbsoluteSize.X - W * k) / 2 + gui.AbsolutePosition.X
			left = math.max(0, math.min(170, (GuiService.TopbarInset.Min.X - edgeX) / k + 4))
		end)
	end
	local title, bandW = titleBand(root, o.title, left, v, o.words)
	function win.setTitle(str)
		title.Text = str
	end

	-- right to left: X, cash, the clock or a button
	local d = th * 1.1
	local close = Pack.piece("x", nil, { Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(W + v.k * 1.4, -v.k * 1.4), Size = UDim2.fromOffset(d, d), ZIndex = 4, Parent = root }, "ImageButton")
	close.Activated:Connect(function()
		Audio.click()
		win.close()
	end)
	local cashW = th * 3.5
	local cashText = text(root, "", th * 0.46, W - th - g - cashW, th * 0.12, cashW, th * 0.76, { FontFace = HEAVY, TextColor3 = GREEN, TextXAlignment = Enum.TextXAlignment.Right })
	function win.cash(n)
		cashText.Text = MarketKit.money(n)
	end
	win.cash(UI.getCash())
	local free = W - th - g - cashW - g - (left + bandW) - g
	local rightEdge = W - th - g - cashW - g
	if o.clock then
		local full = free >= th * 5.5
		local cw = th * 2.7
		if full then
			cw = th * 5.6
		end
		cw = math.min(cw, free)
		local l = text(root, "", th * 0.38, rightEdge - cw, th * 0.12, cw, th * 0.76, { FontFace = HEAVY, RichText = true, TextXAlignment = Enum.TextXAlignment.Center })
		function win.clockText(time)
			local gold = '<font color="#ffc24a">' .. time .. "</font>"
			if full then
				l.Text = S.get("nm.newIn", gold)
			else
				l.Text = gold
			end
		end
	end
	if o.side then
		local w = math.min(free, th * 5.4)
		win.side = { x = rightEdge - w, w = w }
	end

	-- the foot line, and messages over it
	local footH = math.floor(v.ff * 2.1)
	local foot = new("Frame", { Name = "Foot", BackgroundColor3 = WHITE, BorderSizePixel = 0, Position = UDim2.fromOffset(0, H - footH), Size = UDim2.fromOffset(W, footH), Parent = root }, {
		down(hex("#1c202c"), hex("#0e1017")),
	})
	Pack.piece("edge", v.k, { Name = "Edge", Size = UDim2.fromScale(1, 1), Parent = foot })
	local footLines = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = foot })
	local n = #o.foot
	for i, str in ipairs(o.foot) do
		text(footLines, str, v.ff, 0, 0, 0, 0, {
			FontFace = MEDIUM,
			TextColor3 = hex("#e1e5ee"),
			TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.new((i - 1) / n, 6, 0.08, 0),
			Size = UDim2.new(1 / n, -12, 0.84, 0),
		})
	end
	local sayText = text(foot, "", v.ff * 1.12, 8, 0, W - 16, footH, { FontFace = HEAVY, TextXAlignment = Enum.TextXAlignment.Center, Visible = false })
	local said = 0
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
		task.delay(3.5, function()
			if win.alive and said == mine then
				sayText.Visible = false
				footLines.Visible = true
			end
		end)
	end

	win.bodyY = th + g
	win.bodyH = H - th - g - footH - g
	function win.newBody()
		if win.body then
			win.body:Destroy()
		end
		win.body = new("Frame", { Name = "Body", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, win.bodyY), Size = UDim2.fromOffset(W, win.bodyH), Parent = root })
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
		if key == Enum.KeyCode.Escape or key == Enum.KeyCode.Backspace or key == Enum.KeyCode.ButtonB then
			if not (win.back and win.back()) then
				Audio.ui("Close")
				win.close()
			end
		end
	end))
	Audio.ui("Open")
	if not MarketKit.calm() then
		root.Position = UDim2.new(0.5, 0, 0.5, 18)
		tween(root, 0.25, { Position = UDim2.fromScale(0.5, 0.5) })
	end
	return win
end

return MarketKit
