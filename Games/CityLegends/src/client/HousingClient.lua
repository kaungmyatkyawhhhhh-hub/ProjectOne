--[[
	HousingClient (see server/Houses.lua and server/Realty.lua)
	Housing like Driving Empire's, in City Legends' own look (owner, 2026-10-29):
	  * Legends Realty's catalogue: every house blueprint, LOW / MID / HIGH tabs, sort by price or
	    garage, a turning 3D preview (drag to spin), the house's numbers, BUY (with a confirm step)
	    and SELL (70% back)
	  * claiming a lot (E on a FOR SALE sign): your houses that fit the lot, a see-through preview
	    of the one you pick standing on the lot, then CLAIM
	  * the house menu (the mailbox, or the HOUSE button on the HUD): teleport home, who can come
	    in, roommates, change house, an extra garage space, remove
	The screens use UI.kit (the same buttons, labels and panels as the garage and dealership).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local IsleLayout = require(Shared:WaitForChild("IsleLayout"))
local HouseBuilder = require(Shared:WaitForChild("HouseBuilder"))
local S = require(Shared:WaitForChild("Strings"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local ShortCash = require(script.Parent:WaitForChild("ShortCash")) :: any
local Frame = require(script.Parent:WaitForChild("Frame")) -- (2026-11-20) per-frame logic also runs with no render frames
local Driving = require(script.Parent:WaitForChild("Driving"))

local HousingClient = {}

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local Theme = Config.Theme
local H = Config.Houses
local kit = UI.kit
local new, button, stroke = kit.new, kit.button, kit.stroke
local GREY = Color3.fromRGB(196, 201, 207)
local NO = Color3.fromRGB(255, 138, 138) -- (the words that say no: MarketKit's)

-- (24 Dec) everything here is drawn by PackKit. A line that wraps, or (one = true) gets smaller instead of being cut
local function say(parent: Instance, words: string, size: number, props: { [string]: any }, one: boolean?): any
	local t = Pack.text(words, size, 0, { TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = not one, ZIndex = 73 })
	for k, v in props do
		t[k] = v
	end
	t.Parent = parent
	if one then
		Pack.fitLine(t, function()
			return Pack.textSize(size)
		end, 9)
	end
	return t
end
-- a row you can pick: the kit's dark piece; while its line is green PackKit.skin shows the line and a soft glow
local function pickRow(parent: Instance, order: number, h: number): TextButton
	local row: TextButton = new("TextButton", { Text = "", LayoutOrder = order, Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = Theme.PanelLight, Parent = parent }, { stroke(Theme.Stroke, 1, 0.1) })
	Pack.skin(row)
	return row
end

-- a wide button of the house windows (24 Dec): icon and words on the left, what it is set to (or costs) on the right
local function bar(parent: Instance, y: number, h: number, style: string, icon: string, words: string, value: string?, ink: Color3?): (any, any, any)
	local b, word = Pack.button(style, words, 16.5, { Name = icon, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, h), ZIndex = 73, Parent = parent })
	b.Activated:Connect(Audio.click)
	Pack.icon(icon, 20, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 30, 0.5, 0), ZIndex = 74, Parent = b })
	word.TextXAlignment = Enum.TextXAlignment.Left
	word.Position = UDim2.fromOffset(56, 0)
	word.Size = UDim2.new(1, if value then -190 else -72, 1, 0)
	Pack.fitLine(word, function()
		return Pack.textSize(16.5)
	end, 9)
	local v: any = nil
	if value then
		v = Pack.text(value, 16.5, 4, { Name = "Value", TextColor3 = ink or GREY, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 0), Size = UDim2.new(0, 114, 1, 0), ZIndex = 74, Parent = b })
		Pack.fitLine(v, function()
			return Pack.textSize(16.5)
		end, 9)
	end
	return b, word, v
end

local TIER_NAME = { [0] = "LOW", [1] = "MID", [2] = "HIGH" }
local TIER_COLOR = { [0] = Color3.fromRGB(14, 140, 134), [1] = Color3.fromRGB(31, 79, 163), [2] = Color3.fromRGB(212, 175, 55) }
local LOT_SIZE = { [0] = { 60, 72 }, [1] = { 104, 100 }, [2] = { 120, 130 } }

local call: RemoteFunction? = nil
local lotsById: { [string]: IsleLayout.Lot } = {}
local screen: Frame? = nil -- the one housing screen open at a time
local ghost: Model? = nil
local ghostCam = false

local function money(n: number): string
	return UI.formatCash(n)
end

-- ("buy the The Harlow")
local function bare(name: string): string
	return (string.gsub(name, "^The ", ""))
end

local function short(n: number): string
	if n >= 1e6 then
		local m = n / 1e6
		return "$" .. (if m == math.floor(m) then tostring(m) else string.format("%.1f", m)) .. "M"
	end
	return "$" .. math.floor(n / 1e3) .. "K"
end

local function invoke(what: string, arg: any?): any
	if not call then
		return { ok = false }
	end
	local ok, result = pcall(function()
		return (call :: RemoteFunction):InvokeServer(what, arg)
	end)
	if not ok or type(result) ~= "table" then
		return { ok = false, message = "The server didn't answer: try again" }
	end
	return result
end

-- (24 Dec, phone memory) the ready-made body of a design, sent by the server the first time it is looked at (yields then)
local function fetchBody(d: any)
	local name = d.look.body
	if not name or HouseBuilder.bodyTemplate(name) then
		return
	end
	local r = invoke("body", name)
	local t0 = os.clock()
	while r.ok and os.clock() - t0 < 5 do
		local m = HouseBuilder.bodyTemplate(name)
		if m and #m:GetDescendants() >= r.n then
			return
		end
		task.wait()
	end
end

local function ownedSet(): { [string]: boolean }
	local set = {}
	local raw = player:GetAttribute("Houses")
	if type(raw) == "string" then
		for id in raw:gmatch("[^,]+") do
			set[id] = true
		end
	end
	return set
end

-- (2026-11-04) the way to a lot: the map's waypoint on the nearest free FOR SALE sign of a tier
function HousingClient.findLot(tier: number)
	local r = invoke("findLot", tier)
	local lot = if r.ok then lotsById[r.lot] else nil
	if not lot then
		UI.toast(r.message or "Couldn't find a free lot", Theme.Warning)
		return
	end
	local Minimap = require(script.Parent:WaitForChild("Minimap")) :: any
	Minimap.setWaypoint((lot.frame * CFrame.new(-lot.width / 2 + 9, 0, -lot.depth / 2 + 3)).Position)
	UI.toast("Waypoint set: the nearest free " .. TIER_NAME[tier] .. " lot")
end

---------------------------------------------------------------------
-- The ghost preview on a lot
---------------------------------------------------------------------
local ghostAsk = 0
local function clearGhost()
	ghostAsk += 1
	if ghost then
		ghost:Destroy()
		ghost = nil
	end
	if ghostCam then
		ghostCam = false
		Driving.cameraHold = false
		if not Driving.isDriving() then
			camera.CameraType = Enum.CameraType.Custom
		end
	end
end

local function showGhost(lot: IsleLayout.Lot, id: string)
	local d = H.ById[id]
	ghostAsk += 1
	local ask = ghostAsk
	fetchBody(d)
	if ask ~= ghostAsk then
		return -- (closed, or another house picked, while the body was on its way)
	end
	if ghost then
		ghost:Destroy()
	end
	local model = HouseBuilder.build(d, lot.frame, lot.width, lot.depth, { ghost = true })
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.Color = p.Color:Lerp(Color3.fromRGB(120, 200, 255), 0.35)
		elseif p:IsA("Light") then
			p.Enabled = false
		end
	end
	model.Parent = workspace
	ghost = model
	-- a view of the lot from the road side, up a little
	if not ghostCam then
		ghostCam = true
		Driving.cameraHold = true
		camera.CameraType = Enum.CameraType.Scriptable
	end
	local f = lot.frame
	local back = math.max(lot.width, lot.depth) * 0.95
	camera.CFrame = CFrame.lookAt((f * CFrame.new(lot.width * 0.35, back * 0.55, -back)).Position, f.Position + Vector3.new(0, 6, 0))
	camera.Focus = f
end

---------------------------------------------------------------------
-- Screens
---------------------------------------------------------------------
local function close()
	clearGhost()
	if screen then
		screen:Destroy()
		screen = nil
	end
end

-- a centred panel (phone first: never wider than the screen, buttons 44 px or more)
-- (h = 88 + what stands in the body; clear = the world stays bright beside it)
local function panel(title: string, sub: string, w: number, h: number, clear: boolean?): (Frame, Frame)
	close()
	-- (24 Dec) the menu's window round the same card
	local win = Pack.sheet(UI.screen(), title, sub, w, h, 72, close, { Accent = "green", Icon = "house" })
	screen = win.back
	if clear then
		win.dim:Destroy()
	end
	local body = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(20, 72), Size = UDim2.new(1, -40, 1, -88), ZIndex = 72, Parent = win.card })
	return win.frame, body
end

-- a tier's colour for its word (LOW / MID / HIGH): plain outlined words, never a pill
local function tierInk(tier: number): Color3
	return TIER_COLOR[tier]:Lerp(Color3.new(1, 1, 1), if tier == 2 then 0.1 else 0.45)
end

---------------------------------------------------------------------
-- Legends Realty: the catalogue
---------------------------------------------------------------------
local previewConn: RBXScriptConnection? = nil
local catalogAsk = 0

function HousingClient.openCatalog(focus: string?)
	close()
	-- (2026-11-04) a second tap before the server answers: one screen only (the first one was left
	-- behind with a dead X, filling the screen until you rejoined)
	catalogAsk += 1
	local ask = catalogAsk
	local data = invoke("catalog")
	if ask ~= catalogAsk then
		return
	end
	close()
	if not data.ok then
		UI.toast(data.message or "The house catalogue is closed: try again", Theme.Danger)
		return
	end
	local owned: { [string]: boolean } = {}
	for _, id in data.owned do
		owned[id] = true
	end
	local cash, level = data.cash, data.level or 1
	-- (24 Dec) in the menu's window: the list on the left, the house on the right with its price on the picture and
	-- the buttons on a line of their own (they lay over the facts on a phone)
	local phone = Pack.phone
	local function q(pc: number, ph: number): number
		return if phone then ph else pc
	end
	local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
	local win = Pack.open(UI.screen(), "HOUSES", close, nil, { Accent = "green", Icon = "house" })
	screen = win.back
	local W, HT = win.w, win.h
	local function line(words: string, size: number, outline: number, props: { [string]: any }): any
		local t = Pack.text(words, size, outline, props)
		Pack.fitLine(t, function()
			return Pack.textSize(size)
		end, 9)
		return t
	end
	-- (a short phone: narrower tabs and the cash in short, so nothing lies on the other)
	local free = win.frame.Size.X.Offset - win.free - q(126, 58)
	local tight = if free < q(920, 460) then math.max(0.6, (free - q(140, 70)) / q(724, 356)) else 1
	local function cashWords(n: number): string
		return if tight < 1 and n >= 1e6 then (if n >= 1e9 then string.format("$%.2fB", n / 1e9) else short(n)) else money(n)
	end
	local tabs = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(win.free, q(16, 3)), Size = UDim2.fromOffset(q(724, 356), q(70, 38)), ZIndex = 3, Parent = win.frame }, {
		new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, q(10, 5)), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local cashText = line(cashWords(cash), q(34, 17), q(6, 3), { Name = "Cash", TextColor3 = Pack.MONEY, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(126, 58), 0, q(26, 10)), Size = UDim2.fromOffset(if tight < 1 then q(140, 64) else q(210, 110), q(50, 24)), ZIndex = 3, Parent = win.frame })

	local listW, gap = math.floor(W * 0.42), q(18, 9)
	local list = new("ScrollingFrame", {
		Size = UDim2.fromOffset(listW, HT),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = q(10, 5),
		ScrollBarImageColor3 = Pack.SCROLL,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = win.page,
	}, {
		new("UIListLayout", { Padding = UDim.new(0, q(12, 7)), SortOrder = Enum.SortOrder.LayoutOrder }),
		new("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, q(18, 10)) }),
	})
	local dw = W - listW - gap
	local detail = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(listW + gap, 0), Size = UDim2.fromOffset(dw, HT), Parent = win.page })
	-- (24 Dec) the house stands in a dark studio: a kit card with its tier's light at the foot, a soft light behind it. The
	-- card is made again for another tier; what lies on it (`onPic`) moves over
	local picH = HT - q(196, 105)
	local pic: any = nil
	local picTier = -1
	local pad = q(20, 10)
	local glowW, glowH = math.floor(dw * 0.94), math.floor(picH * 1.1)
	local glow = Pack.piece("shadow", nil, { Name = "Glow", ImageColor3 = Color3.fromRGB(176, 186, 200), ImageTransparency = 0.5, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromOffset(glowW, glowH), ZIndex = 2 })
	glow.SliceScale = math.min(glowW, glowH) / 114
	local viewport = new("ViewportFrame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.fromOffset(dw - 2, picH - q(6, 3)),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(172, 175, 182),
		LightColor = Color3.fromRGB(255, 248, 236),
		LightDirection = Vector3.new(0.55, -1, 0.75), -- (from over the street: the front is the lit side)
		ZIndex = 3,
	})
	local vpCam = new("Camera", { FieldOfView = 38, Parent = viewport })
	viewport.CurrentCamera = vpCam
	local nameText = line("", q(38, 20), q(8, 4), { TextXAlignment = LEFT, Position = UDim2.fromOffset(pad, q(10, 5)), Size = UDim2.fromOffset(dw * 0.62 - pad, q(48, 26)), ZIndex = 4 })
	local priceText = line("", q(38, 20), q(8, 4), { TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(dw - pad, q(10, 5)), Size = UDim2.fromOffset(dw * 0.36 - pad, q(48, 26)), ZIndex = 4 })
	local turnText = line("DRAG TO TURN", q(20, 10.5), 0, { TextColor3 = GREY, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromOffset(dw - pad, picH - q(12, 6)), Size = UDim2.fromOffset(q(240, 120), q(26, 14)), ZIndex = 4 })
	local onPic = { glow, viewport, nameText, priceText, turnText }
	local function picFor(tier: number)
		if picTier == tier then
			return
		end
		picTier = tier
		local was = pic
		pic = Pack.card(Pack.look(TIER_COLOR[tier]), { Name = "Picture", Size = UDim2.fromOffset(dw, picH), Parent = detail })
		for _, o in onPic do
			o.Parent = pic
		end
		if was then
			was:Destroy()
		end
	end
	picFor(0)
	-- under it: the tier and the style (or what to know now), then the numbers
	local y = picH + q(10, 5)
	local tierChip = line("", q(26, 14), q(6, 3), { TextXAlignment = LEFT, Position = UDim2.fromOffset(2, y), Size = UDim2.fromOffset(q(88, 48), q(30, 16)), Parent = detail })
	local msgText = line("", q(24, 13), 0, { TextXAlignment = LEFT, Position = UDim2.fromOffset(q(94, 51), y), Size = UDim2.fromOffset(dw - q(96, 52), q(30, 16)), Parent = detail })
	y += q(36, 19)
	local facts = Pack.text("", q(24, 12.5), 0, { RichText = true, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(2, y), Size = UDim2.fromOffset(dw - 4, q(62, 32)), Parent = detail })
	local bh, sellW = q(76, 42), q(220, 116)
	-- (no fixed colour: green while you can buy or claim, dark while it is locked or too dear)
	local buyBtn = button("BUY", nil :: any, { BackgroundColor3 = Theme.Money, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.new(1, -(sellW + gap), 0, bh), TextSize = q(32, 17), Parent = detail })
	local sellBtn = button("SELL", Theme.Danger, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromOffset(sellW, bh), TextSize = q(28, 15), Parent = detail })

	-- the 3D preview: the camera circles the house from its street side on; drag to turn it yourself
	local previewModel: Model? = nil
	local radius, lookY = 80, 7
	local FRONT = -0.95 -- (the houses face -Z)
	local spin, dragging, lastX = FRONT, false, 0
	local previewAsk = 0
	local function setPreview(d: any)
		if previewModel then
			previewModel:Destroy()
			previewModel = nil
		end
		previewAsk += 1
		local ask = previewAsk
		task.spawn(function()
			fetchBody(d)
			if ask ~= previewAsk or not viewport.Parent then
				return
			end
			local size = LOT_SIZE[d.tier]
			local m = HouseBuilder.build(d, CFrame.new(0, 0, 0), size[1], size[2], {})
			m.Parent = viewport
			previewModel = m
			-- (the whole house with its garden, from every side; a small lot's house stands tall in it)
			radius = math.max(size[1], size[2]) * (if d.tier == 0 then 1.32 else 1.18)
			lookY = if d.tier == 0 then 8 else 7
			spin = FRONT
		end)
	end
	if previewConn then
		previewConn:Disconnect()
	end
	previewConn = RunService.RenderStepped:Connect(function(dt)
		if not viewport.Parent then
			if previewConn then
				previewConn:Disconnect()
				previewConn = nil
			end
			return
		end
		if not dragging then
			spin += dt * 0.25
		end
		vpCam.CFrame = CFrame.lookAt(Vector3.new(math.cos(spin) * radius, radius * 0.36, math.sin(spin) * radius), Vector3.new(0, lookY, 0))
	end)
	Pack.drag(viewport, function(p: Vector2, first: boolean)
		if not first then
			spin += (p.X - lastX) * 0.012
		end
		dragging, lastX = true, p.X
	end, function()
		dragging = false
	end)

	local tierFilter: number? = nil
	local sortBy = "price"
	local selected = focus or H.Designs[1].id
	local confirming = false
	local rows: { [string]: TextButton } = {}
	local refresh: () -> ()

	local function show(id: string)
		selected = id
		confirming = false
		local d = H.ById[id]
		picFor(d.tier)
		setPreview(d)
		nameText.Text = string.upper(d.name)
		tierChip.Text = TIER_NAME[d.tier]
		tierChip.TextColor3 = tierInk(d.tier)
		local garage = if d.maxBays > d.bays then string.format("%d (up to %d)", d.bays, d.maxBays) else tostring(d.bays)
		-- (rich text isn't translated on its own: piece by piece here)
		local t = S.tr
		local function grey(words: string): string
			return '<font color="#96a0b4">' .. t(words) .. "</font> "
		end
		facts.Text = table.concat({
			t(if d.floors == 1 then "1 floor" else d.floors .. " floors"),
			t(d.beds .. " bed"),
			t(d.baths .. " bath"),
			t(string.format("%d,%03d sq ft", d.sqft // 1000, d.sqft % 1000)),
		}, "  ·  ") .. "<br/>" .. table.concat({ grey("GARAGE") .. t(garage), grey("DRIVEWAY") .. d.drive }, "  ·  ")
		sellBtn.Visible = owned[id] == true
		buyBtn.Size = UDim2.new(1, if owned[id] then -(sellW + gap) else 0, 0, bh)
		msgText.TextColor3 = Pack.WHITE
		local go = owned[id] or (level >= d.level and cash >= d.price)
		buyBtn.BackgroundColor3 = if go then Theme.Money else Theme.PanelLight
		buyBtn.TextColor3 = if go then Theme.Text else Color3.fromRGB(204, 210, 220)
		if owned[id] then
			priceText.Text = "OWNED"
			priceText.TextColor3 = Pack.WHITE
			buyBtn.Text = "CLAIM A LOT"
			msgText.Text = "Shows the nearest free lot on your map"
		elseif level < d.level then
			priceText.Text = money(d.price)
			priceText.TextColor3 = Theme.SubText
			buyBtn.Text = "LOCKED" -- (the level stands over it)
			msgText.Text = "Unlocks at level " .. d.level .. " (you're level " .. level .. ")"
		else
			priceText.Text = money(d.price)
			priceText.TextColor3 = if cash >= d.price then Pack.MONEY else Theme.SubText
			buyBtn.Text = "BUY"
			if cash >= d.price then
				msgText.Text = d.style
			else
				msgText.Text = "You need " .. money(d.price - cash) .. " more"
				msgText.TextColor3 = NO
			end
		end
		for rid, row in rows do
			local st = row:FindFirstChildOfClass("UIStroke")
			if st then
				st.Color = if rid == id then Pack.PICKED else Theme.Stroke
			end
		end
	end

	refresh = function()
		for _, r in rows do
			r:Destroy()
		end
		rows = {}
		local items = {}
		for _, d in H.Designs do
			if tierFilter == nil or d.tier == tierFilter then
				table.insert(items, d)
			end
		end
		table.sort(items, function(a, b)
			if sortBy == "garage" and a.maxBays ~= b.maxBays then
				return a.maxBays > b.maxBays
			end
			return a.price < b.price
		end)
		for i, d in items do
			local rh = q(100, 52)
			local row = pickRow(list, i, rh)
			line(d.name, q(28, 15), 0, { TextXAlignment = LEFT, Position = UDim2.fromOffset(q(20, 11), q(10, 5)), Size = UDim2.new(0.68, -q(20, 11), 0, q(38, 20)), ZIndex = 3, Parent = row })
			line(TIER_NAME[d.tier], q(22, 12), q(5, 3), { TextColor3 = tierInk(d.tier), TextXAlignment = LEFT, Position = UDim2.fromOffset(q(20, 11), q(54, 28)), Size = UDim2.fromOffset(q(72, 40), q(30, 16)), ZIndex = 3, Parent = row })
			line(string.format("%d fl · %d bed · %d car", d.floors, d.beds, d.bays), q(22, 11.5), 0, { TextColor3 = GREY, TextXAlignment = LEFT, Position = UDim2.fromOffset(q(94, 53), q(54, 28)), Size = UDim2.new(0.72, -q(94, 53), 0, q(30, 16)), ZIndex = 3, Parent = row })
			local right = if owned[d.id] then "OWNED" elseif level < d.level then "LVL " .. d.level else short(d.price)
			line(right, q(28, 15), q(6, 3), { TextColor3 = if owned[d.id] then GREY elseif level < d.level then Theme.SubText else Pack.MONEY, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -q(18, 10), 0.5, 0), Size = UDim2.new(0.3, 0, 0, q(40, 22)), ZIndex = 3, Parent = row })
			row.Activated:Connect(function()
				show(d.id)
			end)
			rows[d.id] = row
		end
		show(if H.ById[selected] and (tierFilter == nil or H.ById[selected].tier == tierFilter) then selected else items[1].id)
	end

	-- (they stand in the title bar: the picked one is the kit's lighter "tab")
	local tabButtons: { [string]: any } = {}
	local function small(words: string, w: number, order: number): (any, any)
		local b, word = Pack.button("dark", words, q(28, 14.5), { Name = words, Size = UDim2.new(0, math.floor(w * tight), 1, 0), LayoutOrder = order, Parent = tabs })
		word.Position = UDim2.fromOffset(q(8, 4), 0)
		word.Size = UDim2.new(1, -q(16, 8), 1, 0)
		Pack.fitLine(word, function()
			return Pack.textSize(q(28, 14.5))
		end, 9)
		return b, word
	end
	local function lightTab(words: string)
		for t, tb in tabButtons do
			Pack.paint(tb, if t == words then "tab" else "dark", nil, "green")
		end
	end
	for i, t in { { "ALL", nil }, { "LOW", 0 }, { "MID", 1 }, { "HIGH", 2 } } :: { any } do
		local b = small(t[1], q(116, 56), i)
		tabButtons[t[1]] = b
		b.Activated:Connect(function()
			tierFilter = t[2]
			lightTab(t[1])
			refresh()
		end)
	end
	lightTab("ALL")
	new("Frame", { Name = "Space", BackgroundTransparency = 1, Size = UDim2.fromOffset(q(14, 7), 1), LayoutOrder = 5, Parent = tabs }) -- (the order isn't one of the tabs)
	local sortBtn, sortWord = small("SORT: PRICE", q(196, 100), 9)
	sortBtn.Activated:Connect(function()
		sortBy = if sortBy == "price" then "garage" else "price"
		sortWord.Text = if sortBy == "price" then "SORT: PRICE" else "SORT: GARAGE"
		refresh()
	end)

	buyBtn.Activated:Connect(function()
		local d = H.ById[selected]
		if owned[d.id] then
			close()
			HousingClient.findLot(d.tier)
			return
		end
		if level < d.level or cash < d.price then
			if level >= d.level then
				ShortCash.ask({ kind = "House", item = d.id, name = bare(d.name), price = d.price, sign = "house", leave = close }) -- (else: how much is missing stands over the button)
			end
			return
		end
		if not confirming then
			confirming = true
			buyBtn.Text = "CONFIRM" -- (the price stands on the picture)
			msgText.Text = "Tap again to buy the " .. bare(d.name)
			return
		end
		confirming = false
		local r = invoke("buy", d.id)
		if r.ok then
			owned[d.id] = true
			cash = r.cash or cash
			cashText.Text = cashWords(cash)
			UI.toast("You bought the " .. bare(d.name) .. ": now claim a " .. TIER_NAME[d.tier] .. " lot", Theme.Money)
			refresh()
		else
			msgText.Text = r.message or "Couldn't buy it"
			msgText.TextColor3 = NO
		end
	end)
	local sellConfirm = false
	sellBtn.Activated:Connect(function()
		local d = H.ById[selected]
		if not owned[d.id] then
			return
		end
		if not sellConfirm then
			sellConfirm = true
			sellBtn.Text = short(math.floor(d.price * H.SellBack)) .. "?"
			task.delay(4, function()
				sellConfirm = false
				if sellBtn.Parent then
					sellBtn.Text = "SELL"
				end
			end)
			return
		end
		sellConfirm = false
		local r = invoke("sell", d.id)
		if r.ok then
			owned[d.id] = nil
			cash = r.cash or cash
			cashText.Text = cashWords(cash)
			UI.toast("Sold the " .. bare(d.name) .. " for " .. money(r.refund or 0), Theme.Money)
			refresh()
		end
	end)
	refresh()
	-- (cash that comes in while the list is open: a paycheck, a cash pack)
	local moved = UI.cashChanged.Event:Connect(function()
		cash = UI.getCash()
		cashText.Text = cashWords(cash)
		if not confirming then
			refresh()
		end
	end)
	win.back.Destroying:Once(function()
		moved:Disconnect()
	end)
end

---------------------------------------------------------------------
-- Claiming a lot (E on a FOR SALE sign)
---------------------------------------------------------------------
function HousingClient.openClaim(lotId: string, options: { string }, last: string?)
	local lot = lotsById[lotId]
	if not lot then
		return
	end
	local tier = lot.tier
	if #options == 0 then
		local f, body = panel("LOT " .. lot.number .. "  ·  " .. TIER_NAME[tier] .. " TIER", "FOR SALE", 440, 214)
		say(body, "You don't own a " .. TIER_NAME[tier] .. " house yet. Buy one in Menu > Houses, then come back and claim this lot.", 15, { TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, 0, 0, 66) })
		local open = bar(body, 76, 50, "go", "plan", "SEE THE HOUSES")
		open.Activated:Connect(function()
			HousingClient.openCatalog(nil)
		end)
		local _ = f
		return
	end
	-- your houses that fit this lot: pick one, see it standing there, then claim
	table.sort(options, function(a, b)
		if a == last or b == last then
			return a == last and b ~= last
		end
		return H.ById[a].price > H.ById[b].price
	end)
	local f, body = panel("CLAIM LOT " .. lot.number, TIER_NAME[tier] .. " TIER · PICK A HOUSE TO PUT HERE", 420, 420, true)
	-- (the house stands beside it; on a phone it starts right of Roblox's own two buttons)
	f.AnchorPoint = Vector2.new(0, 0.5)
	f.Position = UDim2.new(0, if UI.isTouch then 116 else 34, 0.5, 4)
	local list = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, -62), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 5, ScrollBarImageColor3 = Pack.SCROLL, ZIndex = 73, Parent = body }, {
		new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		-- (room for the picked row's line, or the list cuts it)
		new("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 9) }),
	})
	local pick = options[1]
	local rows: { [string]: TextButton } = {}
	local claimBtn = button("CLAIM THIS LOT", Theme.Money, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 52), TextSize = 18, ZIndex = 73, Parent = body })
	local function choose(id: string)
		pick = id
		for rid, r in rows do
			local st = r:FindFirstChildOfClass("UIStroke")
			if st then
				st.Color = if rid == id then Pack.PICKED else Theme.Stroke
			end
		end
		showGhost(lot, id)
	end
	for i, id in options do
		local d = H.ById[id]
		local row = pickRow(list, i, 58)
		say(row, d.name, 17, { Position = UDim2.fromOffset(14, 7), Size = UDim2.new(1, -64, 0, 23) }, true)
		say(row, string.format("%d fl · %d bed · %d car", d.floors, d.beds, d.bays), 14.5, { TextColor3 = GREY, Position = UDim2.fromOffset(14, 31), Size = UDim2.new(1, -64, 0, 19) }, true)
		if id == last then -- (the one that stood here, or stands here now)
			Pack.icon("house", 20, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -28, 0.5, 0), ZIndex = 74, Parent = row })
		end
		row.Activated:Connect(function()
			choose(id)
		end)
		rows[id] = row
	end
	claimBtn.Activated:Connect(function()
		claimBtn.Text = "BUILDING..."
		local r = invoke("place", { lot = lotId, design = pick })
		if r.ok then
			close()
		else
			claimBtn.Text = "CLAIM THIS LOT"
			UI.toast(r.message or "Couldn't claim this lot", Theme.Danger)
		end
	end)
	choose(pick)
end

---------------------------------------------------------------------
-- The house menu (mailbox, or the HOUSE button)
---------------------------------------------------------------------
function HousingClient.openMenu(lotId: string?)
	local here = lotId or player:GetAttribute("HouseLot")
	if type(here) ~= "string" then
		-- no house standing
		-- (2026-11-04) a penthouse or suite you set as home ("Set as home"): TELEPORT HOME goes there
		local home = player:GetAttribute("Home")
		local hasHome = type(home) == "string" and home ~= ""
		local owned = ownedSet()
		local n = 0
		for _ in owned do
			n += 1
		end
		local top = if n > 0 then 62 else 46
		local f, body = panel("YOUR HOUSE", if n > 0 then "NOTHING STANDING IN THIS SERVER YET" else "", 440, 88 + top + 50 + (if n > 0 then 58 else 0) + (if hasHome then 58 else 0))
		-- (no grey line over it: the words move up)
		say(body, if n == 0 then "You don't own a house yet. Pick one in the house catalogue, then claim a lot." else "Put your last house back on its lot, or walk up to any FOR SALE sign of its tier to claim a new lot.", 15, { TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(0, if n > 0 then 0 else -18), Size = UDim2.new(1, 0, 0, 56) })
		local y = top
		local function nextBar(style: string, icon: string, words: string): any
			local b = bar(body, y, 50, style, icon, words)
			y += 58
			return b
		end
		if n > 0 then
			nextBar("go", "house", "PLACE MY LAST HOUSE").Activated:Connect(function()
				local r = invoke("home")
				if r.ok then
					close()
				else
					UI.toast(r.message or "Couldn't place it", Theme.Warning)
					-- (its lot is taken or gone: the way to another one)
					if type(r.tier) == "number" then
						close()
						HousingClient.findLot(r.tier)
					end
				end
			end)
		end
		nextBar(if n > 0 then "dark" else "go", "plan", "SEE THE HOUSES").Activated:Connect(function()
			HousingClient.openCatalog(nil)
		end)
		if hasHome then
			nextBar("dark", "pin", "TELEPORT HOME").Activated:Connect(function()
				local r = invoke("home", "penthouse")
				close()
				if not r.ok then
					UI.toast(r.message or "Couldn't get you home", Theme.Warning)
				end
			end)
		end
		local _ = f
		return
	end
	local data = invoke("menu", here)
	if not data.ok then
		UI.toast("You can't use this house", Theme.Warning)
		return
	end
	local d = H.ById[data.design]
	local f, body = panel(string.upper(d.name), "LOT " .. data.lot .. "  ·  " .. TIER_NAME[d.tier] .. " TIER" .. (if data.owner then "" else " · ROOMMATE"), 460, if data.owner then 88 + 56 * (4 + (if #data.fits > 1 then 1 else 0) + (if data.bayPrice then 1 else 0)) - 6 else 140)
	local y = 0
	-- (24 Dec) one green button; the rest dark, what it is set to on its right; red takes the house away
	local function row(style: string, icon: string, words: string, value: string?, ink: Color3?): (any, any, any)
		local b, word, v = bar(body, y, 48, style, icon, words, value, ink)
		y += 56
		return b, word, v
	end
	row("go", "pin", "TELEPORT HOME").Activated:Connect(function()
		-- (a roommate: to the house they share)
		local r = invoke("home", if data.owner then nil else here)
		close()
		if not r.ok then
			UI.toast(r.message or "Couldn't get you home", Theme.Warning)
		end
	end)
	if not data.owner then
		return
	end
	local ACCESS = { nobody = "NOBODY", friends = "FRIENDS", everyone = "EVERYONE" }
	local NEXT = { nobody = "friends", friends = "everyone", everyone = "nobody" }
	local access = data.access
	local accessBtn, _, accessWord = row("dark", "lock", "WHO CAN COME IN", ACCESS[access], Pack.WHITE)
	accessBtn.Activated:Connect(function()
		local r = invoke("access", NEXT[access])
		if r.ok then
			access = r.access
			accessWord.Text = ACCESS[access]
		end
	end)
	row("dark", "player", "ROOMMATES", tostring(#data.roommates), Pack.WHITE).Activated:Connect(function()
		HousingClient.openRoommates(here, data.roommates)
	end)
	if #data.fits > 1 then
		row("dark", "house", "CHANGE HOUSE").Activated:Connect(function()
			HousingClient.openClaim(here, data.fits, data.design)
		end)
	end
	if data.bayPrice then
		row("dark", "garage", string.format("GARAGE %d → %d", data.garage, data.garage + 1), short(data.bayPrice), Pack.MONEY).Activated:Connect(function()
			if UI.getCash() < data.bayPrice and ShortCash.ask({ kind = "House", item = "bay", name = "GARAGE " .. data.garage .. " → " .. data.garage + 1, price = data.bayPrice, sign = "garage", instead = "garage", leave = close }) then
				return
			end
			local r = invoke("buyBay")
			if r.ok then
				UI.toast("Your garage has one more space", Theme.Money)
				close()
			else
				UI.toast(r.message or "Couldn't add a space", Theme.Warning)
			end
		end)
	end
	local sure = false
	local rm, rmWord = row("red", "out", "REMOVE HOUSE")
	rm.Activated:Connect(function()
		if not sure then
			sure = true
			rmWord.Text = "SURE? IT GOES BACK TO FOR SALE"
			return
		end
		invoke("remove")
		close()
		UI.toast("Your house is packed away: claim any FOR SALE lot to put it up again")
	end)
	local _ = f
end

function HousingClient.openRoommates(lotId: string, current: { { id: number, name: string } })
	-- (as tall as its players need)
	local f, body = panel("ROOMMATES", "THEY CAN USE YOUR HOUSE AND OPEN ITS GATES", 440, math.clamp(88 + 58 * #Players:GetPlayers(), 236, 420))
	local list = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, -58), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 5, ScrollBarImageColor3 = Pack.SCROLL, ZIndex = 73, Parent = body }, {
		new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local mates: { [number]: boolean } = {}
	for _, m in current do
		mates[m.id] = true
	end
	local others = 0
	for i, p in Players:GetPlayers() do
		if p ~= player then
			others += 1
			local r = Pack.piece("tile", 2.5, { LayoutOrder = i, Size = UDim2.new(1, 0, 0, 52), ZIndex = 74, Parent = list })
			say(r, p.DisplayName, 15, { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -144, 1, 0), ZIndex = 75 }, true)
			-- (no fixed colour: ADD is green, REMOVE is red, and it changes when you tap)
			local function look(add: boolean): Color3
				return if add then Theme.Money else Theme.Danger
			end
			local b = button(if mates[p.UserId] then "REMOVE" else "ADD", nil :: any, { BackgroundColor3 = look(not mates[p.UserId]), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(110, 42), TextSize = 16, ZIndex = 75, Parent = r })
			b.Activated:Connect(function()
				local add = not mates[p.UserId]
				local res = invoke("roommate", { id = p.UserId, add = add })
				if res.ok then
					mates[p.UserId] = add or nil
					b.Text = if add then "REMOVE" else "ADD"
					b.BackgroundColor3 = look(not add)
				end
			end)
		end
	end
	if others == 0 then
		say(list, "Nobody else is in this server right now", 14.5, { TextColor3 = GREY, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 90) })
	end
	local back = button("BACK", Theme.PanelLight, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 48), TextSize = 16, ZIndex = 73, Parent = body })
	back.Activated:Connect(function()
		HousingClient.openMenu(lotId)
	end)
	local _ = f
end

---------------------------------------------------------------------
-- In the house: sleeping, the doorbell, the TVs' moving picture
---------------------------------------------------------------------
local sleeping = false
local function sleep()
	if sleeping then
		return
	end
	sleeping = true
	UI.fade(true, 0.7)
	task.wait(1.8)
	UI.fade(false, 0.9)
	UI.toast("You had a good sleep")
	sleeping = false
end

-- someone rang your bell: let them in (two minutes) or ignore them
function HousingClient.openBell(fromId: number, name: string)
	local f, body = panel("DOORBELL", "", 420, 164)
	say(body, string.upper(name) .. " IS AT YOUR GATE", 16.5, { Position = UDim2.fromOffset(0, -20), Size = UDim2.new(1, 0, 0, 30) }, true)
	f.AnchorPoint = Vector2.new(1, 0)
	f.Position = UDim2.new(1, -20, 0, 90)
	local yes = button("LET IN", Theme.Money, { Position = UDim2.fromOffset(0, 20), Size = UDim2.new(0.5, -6, 0, 52), TextSize = 18, ZIndex = 73, Parent = body })
	local no = button("IGNORE", Theme.Danger, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 20), Size = UDim2.new(0.5, -6, 0, 52), TextSize = 18, ZIndex = 73, Parent = body })
	yes.Activated:Connect(function()
		invoke("letIn", { from = fromId, yes = true })
		close()
	end)
	no.Activated:Connect(function()
		invoke("letIn", { from = fromId, yes = false })
		close()
	end)
	-- (it goes away by itself after a while)
	task.delay(20, function()
		if f.Parent and screen and f:IsDescendantOf(screen) then
			close()
		end
	end)
end

-- the TVs that are on and near you: a slowly moving sunset-drive picture
local function animateTVs()
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.08 then
			return
		end
		acc = 0
		local t = os.clock()
		local at = camera.CFrame.Position
		for _, screenPart in CollectionService:GetTagged("HouseTV") do
			if screenPart:IsA("BasePart") and screenPart:GetAttribute("On") and (screenPart.Position - at).Magnitude < 120 then
				for _, g in screenPart:GetDescendants() do
					if g:IsA("UIGradient") then
						g.Offset = Vector2.new(math.sin(t * 0.5) * 0.45, 0)
						g.Rotation = (t * 8) % 360
					end
				end
			end
		end
	end)
end

---------------------------------------------------------------------
-- The FOR SALE signs' prompts, worded for this player
---------------------------------------------------------------------
local function word(p: Instance)
	if not p:IsA("ProximityPrompt") then
		return
	end
	local tier = p:GetAttribute("Tier")
	local has = false
	for id in ownedSet() do
		local d = H.ById[id]
		if d and d.tier == tier then
			has = true
		end
	end
	p.ActionText = if has then "Claim this lot" else "See " .. TIER_NAME[tier :: number] .. " houses"
end

-- the house gates (overnight step 6): the server says which way (attribute GateGoal), each client
-- moves the leaf every frame: round its hinge if it has one, along the wall if it slides
local GATE_TIME = 3
local gateAt: { [BasePart]: number } = {} -- how far open, 0..1
local gateRun: { [BasePart]: number } = {}
local function moveGate(part: BasePart)
	local closed, opened = part:GetAttribute("GateClosed"), part:GetAttribute("GateOpened")
	local goal = part:GetAttribute("GateGoal")
	if typeof(closed) ~= "CFrame" or typeof(opened) ~= "CFrame" or type(goal) ~= "boolean" then
		return
	end
	local hinge, angle = part:GetAttribute("GateHinge"), part:GetAttribute("GateAngle")
	local run = (gateRun[part] or 0) + 1
	gateRun[part] = run
	local from = gateAt[part] or (if goal then 0 else 1)
	local to = if goal then 1 else 0
	local time = math.max(0.05, GATE_TIME * math.abs(to - from))
	local t0 = os.clock()
	local conn: RBXScriptConnection
	conn = Frame.Connect(function()
		if gateRun[part] ~= run or not part.Parent then
			conn:Disconnect()
			return
		end
		local a = math.clamp((os.clock() - t0) / time, 0, 1)
		local k = from + (to - from) * (a * a * (3 - 2 * a))
		gateAt[part] = k
		if typeof(hinge) == "CFrame" and type(angle) == "number" then
			part.CFrame = hinge * CFrame.Angles(0, angle * k, 0) * hinge:ToObjectSpace(closed)
		else
			part.CFrame = closed:Lerp(opened, k)
		end
		if a >= 1 then
			conn:Disconnect()
		end
	end)
end
local function watchGate(part: Instance)
	if part:IsA("BasePart") then
		gateAt[part] = if part:GetAttribute("GateGoal") == true then 1 else 0
		part:GetAttributeChangedSignal("GateGoal"):Connect(function()
			moveGate(part)
		end)
		part.Destroying:Connect(function()
			gateAt[part] = nil
			gateRun[part] = nil
		end)
	end
end

function HousingClient.init()
	for _, g in CollectionService:GetTagged("HouseGate") do
		watchGate(g)
	end
	CollectionService:GetInstanceAddedSignal("HouseGate"):Connect(function(g)
		watchGate(g)
		-- (the tag and the first order arrive together)
		if g:IsA("BasePart") and g:GetAttribute("GateGoal") == true then
			gateAt[g] = 0
			moveGate(g)
		end
	end)
	for _, lot in IsleLayout.lots() do
		lotsById[lot.id] = lot
	end
	call = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("HouseCall", 60) :: RemoteFunction?
	local fx = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("HouseFx", 60) :: RemoteEvent?
	if fx then
		fx.OnClientEvent:Connect(function(info: any)
			if type(info) ~= "table" then
				return
			end
			if info.kind == "claim" and type(info.lot) == "string" and type(info.options) == "table" then
				HousingClient.openClaim(info.lot, info.options, info.last)
			elseif info.kind == "menu" and type(info.lot) == "string" then
				HousingClient.openMenu(info.lot)
			elseif info.kind == "realty" then
				HousingClient.openCatalog(info.focus)
			elseif info.kind == "placed" then
				UI.toast(tostring(info.text or "Welcome home"), Theme.Money)
			elseif info.kind == "sleep" then
				task.spawn(sleep)
			elseif info.kind == "bell" and type(info.from) == "number" then
				HousingClient.openBell(info.from, tostring(info.name or "Someone"))
			end
		end)
	end
	animateTVs()
	UI.onHouseButton = function()
		if screen then
			close()
		else
			HousingClient.openMenu(nil)
		end
	end
	for _, p in CollectionService:GetTagged("HouseClaim") do
		word(p)
	end
	CollectionService:GetInstanceAddedSignal("HouseClaim"):Connect(word)
	player:GetAttributeChangedSignal("Houses"):Connect(function()
		for _, p in CollectionService:GetTagged("HouseClaim") do
			word(p)
		end
	end)
	-- Esc closes a housing screen
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.Escape and screen and not UI.overlayOpen then
			close()
		end
	end)
end

return HousingClient
