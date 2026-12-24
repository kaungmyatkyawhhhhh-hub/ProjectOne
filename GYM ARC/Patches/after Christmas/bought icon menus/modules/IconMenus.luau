-- IconMenus (after Christmas 2026): the menus with the owner's bought icons (owner's yes, 24 Dec). Shared/UI/IconMenus.
-- It only DRAWS. Each old window keeps every rule (what you own, prices, claims) and hands over ctx; a switch that is off = this is never loaded.
-- One layout, 844x390 (phone px); a PC shows the same one 1.4x in the middle. Drawings: Art/UIKit/icons_24dec. Pictures: Config/IconArt.
-- Switches: Config/GlowUI IconMore, IconDaily, IconItems, IconShop, IconXmas, IconWalk, and Tilt3D. In Studio: workspace attribute TestIconMore = true ...
local TweenService = game:GetService("TweenService")
local Shared = script.Parent.Parent
local GlowUI = require(Shared.Config.GlowUI)
local IconArt = require(Shared.Config.IconArt)
local Glow = require(script.Parent.Glow)
local Layout = require(script.Parent.Layout)
local Kit = require(script.Parent.Kit)
local New = Glow.New
local CENTER, LEFT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Left
local INK = Color3.fromHex("#0B0D12")

local M = {}
M.W, M.H = 844, 390
M.Big = 1.4 -- a PC
M.Touch = 59 -- the smallest tap area: 44 real px on the smallest phone (667 x 375)
M.Color = { Red = Color3.fromHex("#FF5A4A"), Blue = Color3.fromHex("#4AA3FF"), Purple = Color3.fromHex("#A878FF"), Gold = Color3.fromHex("#FFC23D"),
	Orange = Color3.fromHex("#FF8A3A"), Green = Color3.fromHex("#3DDC97"), Coin = Color3.fromHex("#FFD84A"), Warm = Color3.fromHex("#FFB35C"), Sky = Color3.fromHex("#8FD0FF"),
	White = Color3.new(1, 1, 1), Quiet = Color3.fromHex("#C3C8D2") }
function M.On(screen: string): boolean return GlowUI.On(if screen == "Tilt" then "Tilt3D" else "Icon" .. screen) end

-- where the 844x390 stage goes on this screen (all in Glow.Root's units). A notch makes it a little smaller, so nothing sits under it
function M.Fit(screen)
	local k = if screen.phone then math.min(1, (screen.size.X - 2 * math.max(screen.left, screen.right) - 8) / (M.W - 40)) else M.Big
	return k, (screen.size.X - M.W * k) / 2, (screen.size.Y - M.H * k) / 2
end

------------------------------------------------------------------ pieces (x, y, w, h in stage px)
function M.Icon(parent: Instance, art: string?, x: number, y: number, s: number, props: { [string]: any }?): ImageLabel
	local p: { [string]: any } = { Name = "Icon", Image = "", ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(s, s) }
	if art and art ~= "" then p.Image = if string.find(art, "rbx", 1, true) then art else IconArt.Get(art) or "" end
	for key, value in pairs(props or {}) do p[key] = value end
	return New("ImageLabel", p, parent)
end
-- (the letters start at y, like the drawing; a long text shrinks)
function M.Text(parent: Instance, text: string, size: number, x: number, y: number, w: number, color: Color3?, align: Enum.TextXAlignment?, props: { [string]: any }?): TextLabel
	local p: { [string]: any } = { TextColor3 = color or M.Color.White, TextXAlignment = align or CENTER, TextStrokeColor3 = INK, TextStrokeTransparency = 0.35 }
	for key, value in pairs(props or {}) do p[key] = value end
	return Glow.Text(parent, text, size, x, y - size * 0.085, w, p)
end
-- a tap area (never under M.Touch) with its picture frame `face` inside
function M.Tap(parent: Instance, name: string, x: number, y: number, w: number, h: number, fn: (() -> ())?): (GuiObject, Frame)
	local tw, th = math.max(w, M.Touch), math.max(h, M.Touch)
	local at = { Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x + w / 2, y + h / 2), Size = UDim2.fromOffset(tw, th) }
	local b
	if fn then
		at.Text, at.AutoButtonColor = "", false
		b = New("TextButton", at, parent)
		Glow.Press(b)
		b.Activated:Connect(fn)
	else
		at.Size = UDim2.fromOffset(w, h)
		b = New("Frame", at, parent)
	end
	return b, New("Frame", { Name = "Face", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(w, h) }, b)
end
-- calm glass with one soft light of its colour; hot = the one strong card
function M.Card(parent: Instance, name: string, x: number, y: number, w: number, h: number, color: Color3, hot: boolean?, fn: (() -> ())?): (Frame, GuiObject)
	local b, face = M.Tap(parent, name, x, y, w, h, fn)
	Glow.Glass(face, 0.8, color, hot)
	local inside = New("Frame", { Name = "Inside", ClipsDescendants = true, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4) }, face)
	Glow.Image(inside, "soft", { ImageColor3 = color, ImageTransparency = if hot then 0.3 else 0.55, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromScale(1.5, 1.45) })
	return face, b
end
-- a tap between two cards does nothing (a tap beside the window closes it, like the old one)
function M.Floor(stage: Frame)
	New("TextButton", { Name = "Floor", Text = "", AutoButtonColor = false, Selectable = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 0 }, stage)
end
-- a plain plate has stair steps along its edge when a window is tilted: the ring picture in its own colour hides them
function M.Soft(plate: ImageLabel, radius: number): ImageLabel
	Glow.Piece(plate, "ring", radius / 16, { Name = "Soft", ImageColor3 = plate.ImageColor3 })
	return plate
end
-- the coloured tile of the walking screen and of More
function M.Tint(face: GuiObject, color: Color3, k: number?)
	Glow.Piece(face, "panel", k or 0.8)
	Glow.Solid(face, color, 14 * (k or 0.8) / 0.8, { Name = "Tint", ImageTransparency = 0.38, Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2) })
	New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHex("#6E727C")) }, face:FindFirstChild("Tint"))
	return Glow.Piece(face, "ring", k or 0.8, { ImageColor3 = color, ImageTransparency = 0.05 })
end
-- art: green (do it now), red, glass (quiet), off (does nothing)
function M.Button(parent: Instance, name: string, art: string, text: string, size: number, x: number, y: number, w: number, h: number, fn: (() -> ())?): (GuiObject, TextLabel)
	local b, face = M.Tap(parent, name, x, y, w, h, if art == "off" then nil else fn)
	local k = math.clamp(h / 60, 0.5, 1)
	if art == "glass" or art == "off" then Glow.Glass(face, k) else Glow.Piece(face, art, k) end
	return b, M.Text(face, text, size, 0, 0, 10, if art == "off" then M.Color.Quiet else nil, nil, { Name = "Word", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -1), Size = UDim2.new(1, -16, 0, math.ceil(size * 1.219) + 1) })
end
-- the red mark: something new or waiting
function M.Dot(parent: Instance, x: number, y: number, text: string?, s: number?): ImageLabel
	local d = s or 24
	local dot = New("ImageLabel", { Name = "Dot", Image = Glow.Art.pill, ImageColor3 = Color3.fromHex("#FF3D4F"), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(d, d) }, parent)
	M.Text(dot, text or "!", d * 0.62, 0, 0, d, nil, nil, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.48) })
	return dot
end

------------------------------------------------------------------ a window: the old Kit.Modal opens and closes it, this draws it
-- spec: name, title, art, tabs { { id, text, art } }, tab() -> id, pick(id), key() -> string (what is shown: a change draws again), draw(stage, api), old() -> show the old window now?
-- small tabs = true: the word under the picture (five tabs)
function M.Window(modal, spec)
	local holder = New("Frame", { Name = "Icon" .. spec.name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = 5 }, modal.gui)
	local api, opened, drawn, dirty, root, busy, turn = {}, false, nil, false, nil, {}, 0
	local tilt = require(script.Tilt).Attach(modal, holder, function() api.shut() end)
	modal.root.Visible = false

	local function top(stage: Frame, screen, k: number, left: number)
		-- (Roblox's own buttons are top left: the title starts after them)
		local x = if screen.phone then math.max(122, (screen.barLeft - left) / k + 8) else 24
		local first = if spec.small then 276 elseif spec.tabs then 300 else 760
		-- (the smallest phone: Roblox's buttons reach far, so the tabs step aside for the picture; no room for the word = no word, no room for the picture = no picture)
		if spec.tabs and not spec.small then
			local wide = -4
			for _, tab in ipairs(spec.tabs) do wide += (if #tab.text < 7 then 92 else 116) + 4 end
			first = math.max(first, math.min(x + 58, 776 - wide))
		end
		if first - x >= 52 then M.Icon(stage, spec.art, x, 2, 54, { Name = "TitleIcon" }) end
		if first - x - 64 >= 40 then M.Text(stage, spec.title, 32, x + 58, 12, first - x - 64, nil, LEFT, { Name = "Title" }) end
		local on, tx = spec.tabs and spec.tab(), first
		for _, tab in ipairs(spec.tabs or {}) do
			local w = if spec.small then 76 elseif #tab.text < 7 then 92 else 116
			local id = tab.id
			local _, face = M.Tap(stage, "Tab" .. id, tx, if spec.small then 3 else 8, w, if spec.small then 54 else 42, function() api.click() spec.pick(id) end)
			if on == id then M.Soft(Glow.Solid(face, M.Color.White, 13, { Name = "On" }), 13) end
			local color = if on == id then Color3.fromHex("#12151C") else nil
			local clear = { TextStrokeTransparency = if on == id then 1 else 0.35 }
			if spec.small then
				M.Icon(face, tab.art, 22, 0, 33)
				M.Text(face, tab.text, 14, 2, 35, w - 4, color, nil, clear)
			else
				M.Icon(face, tab.art, 3, 4, 32)
				M.Text(face, tab.text, 14.5, 36, 14, w - 40, color, LEFT, clear)
			end
			tx += w + 4
		end
		api.tabsEnd = tx -- (what a page writes beside its tabs starts here)
		local close, face = M.Tap(stage, "Close", 784, 8, 44, 42, function() api.click() api.shut() end)
		Glow.Piece(face, "red", 0.7)
		Glow.Image(face, "x", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -1), Size = UDim2.fromOffset(18, 18) })
		return close
	end
	local function build()
		local old = spec.old ~= nil and spec.old() == true
		modal.root.Visible = old
		if old then
			holder:ClearAllChildren()
			root, drawn = nil, nil
			tilt.stop()
			return
		end
		local screen = Glow.Screen()
		local key = table.concat({ screen.size.X, screen.size.Y, screen.barLeft, screen.left, tostring(spec.tab and spec.tab()), spec.key() }, "|")
		if root and key == drawn then return end
		local fresh = drawn == nil
		drawn = key
		-- (a controller keeps the button it stands on when the window is drawn again)
		local GuiService = game:GetService("GuiService")
		local on = GuiService.SelectedObject
		on = if on and root and on:IsDescendantOf(root) then on.Name else nil
		tilt.start(fresh, spec.tab and spec.tab())
		local k, x, y = M.Fit(screen)
		holder:ClearAllChildren()
		root = Glow.Root(holder, screen)
		if not tilt.active() then
			New("TextButton", { Name = "Shade", Text = "", AutoButtonColor = false, Selectable = false, BackgroundColor3 = Color3.fromHex("#07080A"), BackgroundTransparency = 0.3, Size = UDim2.fromScale(1, 1) }, root).Activated:Connect(api.shut)
			Glow.Image(root, "vignette", { Size = UDim2.fromScale(1, 1) })
		end
		local stage = New("Frame", { Name = "Stage", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(M.W, M.H) }, root)
		New("UIScale", { Scale = k }, stage)
		M.Floor(stage)
		api.stage = stage
		top(stage, screen, k, x)
		-- (a fault in one screen must not leave a window without its X)
		local ok, fault = pcall(spec.draw, stage, api)
		if not ok then warn("IconMenus " .. spec.name .. ": " .. tostring(fault)) end
		if on then GuiService.SelectedObject = stage:FindFirstChild(on, true) or stage:FindFirstChild("Main", true) or stage:FindFirstChild("Close", true) end
	end
	function api.click() require(Shared.Audio).PlayUI("Click") end
	function api.shut() (spec.close or modal.close)() end
	function api.refresh()
		if not opened or dirty then return end
		dirty = true
		task.defer(function()
			dirty = false
			if opened then build() end
		end)
	end
	-- (a claim: that button waits for the server's answer, a second tap in that time does nothing)
	function api.once(id: string, fn: () -> ())
		if busy[id] and os.clock() - busy[id] < 1.5 then return end
		busy[id] = os.clock()
		api.click()
		fn()
	end
	function api.open()
		if opened then return end
		opened, drawn, busy = true, nil, {}
		turn += 1
		local mine = turn
		build()
		if root then
			task.defer(Glow.FadeIn, root, 0.2)
			local icon = api.stage and api.stage:FindFirstChild("TitleIcon")
			if icon and not Glow.Still() then
				icon.Rotation = -90
				TweenService:Create(icon, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = 0 }):Play()
			end
		end
		if Kit.UsingGamepad() then
			task.delay(0.3, function()
				local b = opened and api.stage and (api.stage:FindFirstChild("Main", true) or api.stage:FindFirstChildWhichIsA("GuiButton"))
				if b then game:GetService("GuiService").SelectedObject = b end
			end)
		end
		task.spawn(function()
			while opened and mine == turn do
				task.wait(1)
				api.refresh()
			end
		end)
	end
	function api.close()
		if not opened then return end
		opened = false
		tilt.stop(true)
		holder:ClearAllChildren()
		root, drawn, api.stage = nil, nil, nil
		if spec.closed then spec.closed() end
	end
	Layout.OnViewport(function() if opened then Layout.Dirty(api.refresh) end end)
	modal.gui:GetPropertyChangedSignal("Enabled"):Connect(function() if modal.isOpen() then api.open() else api.close() end end)
	if modal.isOpen() then api.open() end
	return api
end
return M
