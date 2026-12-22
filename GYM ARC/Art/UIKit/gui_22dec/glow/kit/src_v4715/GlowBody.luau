-- GlowBody: the My Body window in look E (picture: GYM ARC/Art/UIKit/gui_22dec/glow/E_phys_pc.png and E_phys_ph.png).
-- StatsClient still owns the window (open, close, tabs, data); with Config/GlowUI.On("MyBody") this draws it instead of the old
-- panel. You in the middle in front of the weight plate, the height ruler beside you, three muscles on each side, one green button.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Shared = script.Parent.Parent
local Config = Shared.Config
local Muscles = require(Config.Muscles)
local GrowthSpurts = require(Config.GrowthSpurts)
local Alters = require(Config.Alters)
local Layout = require(script.Parent.Layout)
local Glow = require(script.Parent.Glow)
local New, Colors = Glow.New, Glow.Colors

-- the picture's places: left column, then right. The weakest group takes the first place.
local PLACES = { "Chest", "Core", "Arms", "Back", "Shoulders", "Legs" }
local TABS = { { "Muscles", "Muscles" }, { "Glow", "Glow" }, { "Lifts", "Lifts" } }

local GlowBody = {}

-- each group's share of the next Growth Spurt (the same source as the HUD), and what the green button does
function GlowBody.Read(data, progress)
	local altersOn = Alters.Enabled ~= false
	local goal = progress
	if progress.maxed then goal = if altersOn then Alters.Progress(data, Muscles.Groups, require(Config.Machines).TrainableMuscles(data.growthSpurts)) else nil end
	if not (goal and goal.groups and goal.required) then goal = nil end
	local lookGoal, alter = Muscles.LookGoal(data)
	local shares, weakest = {}, nil
	for _, group in ipairs(Muscles.Groups) do
		local share
		if goal then
			local need = math.max(Muscles.Shown(goal.required), 1)
			share = Muscles.Shown(math.min(math.max(goal.groups[group.id] or 0, 0), goal.required)) / need
		else
			local sum = 0
			for _, muscle in ipairs(group.muscles) do
				sum += math.clamp(Muscles.LookG(muscle.id, Muscles.ExactLevel(data.muscles[muscle.id]), lookGoal, alter), 0, 1)
			end
			share = sum / math.max(#group.muscles, 1)
		end
		shares[group.id] = math.clamp(share, 0, 1)
		if not weakest or shares[group.id] < shares[weakest] - 1e-6 then weakest = group.id end
	end
	return { shares = shares, weakest = weakest, ready = progress.ready and not progress.maxed,
		height = GrowthSpurts.FormatHeight(GrowthSpurts.ShownHeight(data), true) }
end

-- ctx: modal, pages, pickTab(id), currentTab(), train(group), grow()
function GlowBody.Attach(ctx)
	local modal = ctx.modal
	modal.root.Visible = false
	local screenGui = modal.gui
	local holder = New("Frame", { Name = "Glow", Size = UDim2.fromScale(1, 1), ZIndex = 5 }, screenGui)
	local ui, last, opened = nil, nil, false
	local anim = 0
	local nice = {}
	for _, group in ipairs(Muscles.Groups) do nice[group.id] = group.name end

	local function paint(info, from)
		if not ui then return end
		-- the weakest first, the rest in the picture's order
		local places = { info.weakest }
		for _, id in ipairs(PLACES) do if id ~= info.weakest then table.insert(places, id) end end
		anim += 1
		local mine = anim
		local bars = {}
		for index, id in ipairs(places) do
			local card = ui.cards[id]
			local hot = index == 1 and not info.ready and info.shares[id] < 1
			card.frame.Position = ui.spots[index]
			card.halo.ImageTransparency = if hot then 0.1 else 1
			card.ring.ImageTransparency = if hot then 0 else 0.7
			card.shine.ImageTransparency = if hot then 0.5 else 0.74
			card.tag.Visible = hot
			table.insert(bars, { card = card, a = if from then (from.shares[id] or 0) else 0, b = info.shares[id] })
		end
		ui.height.Text = info.height
		ui.trainLabel.Text = if info.ready then "Grow now" else "Train " .. string.lower(nice[info.weakest] or info.weakest)
		local function set(t: number)
			for _, bar in ipairs(bars) do
				local v = bar.a + (bar.b - bar.a) * t
				bar.card.set(v)
				bar.card.number.Text = tostring(math.floor(v * 100 + 1e-4))
			end
		end
		if Glow.Still() then set(1) return end
		set(0)
		task.spawn(function()
			local started = os.clock()
			while mine == anim and ui do
				local t = math.min((os.clock() - started) / 0.55, 1)
				set(1 - (1 - t) ^ 3)
				if t >= 1 then break end
				RunService.RenderStepped:Wait()
			end
		end)
	end

	local function showTab(id: string)
		if not ui then return end
		ui.body.Visible = id == "Muscles"
		ui.pageBox.Visible = id ~= "Muscles"
		for tabId, tab in pairs(ui.tabs) do
			tab.face.Visible = tabId == id
			tab.label.TextColor3 = if tabId == id then Glow.Ink else Glow.Quiet
		end
	end

	local function build()
		for _, id in ipairs({ "Glow", "Lifts" }) do ctx.pages[id].Parent = nil end
		if ui then ui.stop() end
		holder:ClearAllChildren()
		local s = Glow.Screen()
		local ph = s.phone
		local W, H = s.size.X, s.size.Y
		local root = Glow.Root(holder, s)
		-- the gym stays behind you, soft and dark, with the ember light in the middle
		New("TextButton", { Name = "Shade", Text = "", AutoButtonColor = false, Selectable = false, BackgroundColor3 = Color3.fromHex("#07080A"), BackgroundTransparency = 0.4, Size = UDim2.fromScale(1, 1) }, root)
		Glow.Image(root, "soft", { ImageColor3 = Glow.Ember, ImageTransparency = 0.8, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.46),
			Size = if ph then UDim2.fromOffset(380, 400) else UDim2.fromOffset(640, 700) })
		Glow.Image(root, "vignette", { Size = UDim2.fromScale(1, 1) })
		-- (the HUD's top-right tile behind the X goes dark)
		for _ = 1, 2 do
			Glow.Image(root, "soft", { ImageColor3 = Color3.fromHex("#07080A"), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -56, 0, 44), Size = UDim2.fromOffset(330, 260) })
		end
		-- the picture's canvas in the middle; on a wider screen the two columns move out a little
		local base = if ph then Glow.Phone else Glow.PC
		local side = if ph then math.max(20, math.max(s.left, s.right) + 6) else 34
		local width = math.min(W, base.X * 1.15)
		local stage = New("Frame", { Name = "Stage", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(width, base.Y) }, root)
		local mid = width / 2
		local new = { cards = {}, tabs = {}, spots = {}, root = root }

		local body = New("Frame", { Name = "Muscles", Size = UDim2.fromScale(1, 1) }, stage)
		new.body = body
		-- the glowing weight plate
		local r, py = if ph then 131 else 232, if ph then 189 else 330
		local plateSize = r * 520 / 232
		Glow.Image(body, "plate", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(mid, py), Size = UDim2.fromOffset(plateSize, plateSize) })
		local breath = Glow.Image(body, "plateglow", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(mid, py), Size = UDim2.fromOffset(plateSize * 600 / 520, plateSize * 600 / 520),
			ImageTransparency = 0.05 })
		-- the floor light, your shadow, you
		local feet = if ph then 326 else 650
		local k = if ph then 0.52 else 1
		Glow.Image(body, "soft", { Name = "Floor", ImageColor3 = Glow.Ember, ImageTransparency = 0.45, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(mid, feet), Size = UDim2.fromOffset(420 * k, 64 * k) })
		Glow.Image(body, "soft", { Name = "Shadow", ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = 0.15, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(mid, feet - 1), Size = UDim2.fromOffset(330 * k, 44 * k) })
		local tall = if ph then 318 else 610 -- (23 Dec: 8% bigger, the feet just above the button)
		local view = New("ViewportFrame", { Name = "You", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(mid, feet + tall * 0.012), Size = UDim2.fromOffset(tall * 0.92, tall) }, body)
		local character = Players.LocalPlayer.Character
		local stopAvatar = if character then Glow.Avatar(view, character, 0.985) else function() end
		-- the height ruler and your height
		if ph then
			new.height = Glow.Text(stage, "", 19, 0, 0, 90, { Name = "Height", TextColor3 = Color3.fromHex("#FFB37A") })
		else
			Glow.Image(body, "ruler", { Position = UDim2.fromOffset(mid - 260, 150), Size = UDim2.fromOffset(24, 482) })
			new.height = Glow.Text(body, "", 34, mid - 266, 92, 170, { Name = "Height", TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0.7 })
		end

		-- the six muscles
		local cw, ch = if ph then 236 else 302, if ph then 98 else 166
		local ck = if ph then 0.86 else 1
		for i = 0, 5 do
			local x = if i < 3 then side else width - side - cw
			table.insert(new.spots, UDim2.fromOffset(x + cw / 2, (if ph then 64 + i % 3 * 106 else 118 + i % 3 * 182) + ch / 2))
		end
		for index, id in ipairs(PLACES) do
			local color = Colors[id]
			local card = New("TextButton", { Name = id, Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = new.spots[index], Size = UDim2.fromOffset(cw, ch) }, body)
			local glass = Glow.Glass(card, ck, color, false)
			local inside = New("Frame", { Name = "Inside", ClipsDescendants = true, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4) }, card)
			local shine = Glow.Image(inside, "soft", { ImageColor3 = color, ImageTransparency = 0.74, AnchorPoint = Vector2.new(0.5, 0.5),
				Position = if ph then UDim2.new(1, -70, 0, 34) else UDim2.new(1, -90, 0, 70), Size = if ph then UDim2.fromOffset(150, 110) else UDim2.fromOffset(200, 180) })
			local pw = if ph then (if id == "Shoulders" then 118 else 142) else (if id == "Legs" then 186 else 206)
			local pic = Glow.Image(card, string.lower(id), { Name = "Picture", ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(1, 1) })
			local box = Vector2.new(pw, if ph then 70 else 130)
			local aspect = Glow.Aspect[string.lower(id)]
			local size = if box.X / box.Y > aspect then Vector2.new(box.Y * aspect, box.Y) else Vector2.new(box.X, box.X / aspect)
			pic.Size = UDim2.fromOffset(size.X, size.Y)
			pic.Position = UDim2.new(1, -2, 1, if ph then -22 else -30)
			local number, tag
			if ph then
				Glow.Text(card, nice[id] or id, 15.5, 13, 8, 100, { Name = "Label" })
				number = Glow.Text(card, "0", 31, 12, 23, 90, { Name = "Number" })
				tag = Glow.Solid(card, color, 5, { Name = "Next", Position = UDim2.fromOffset(12, 60), Size = UDim2.fromOffset(88, 18) })
				Glow.Text(tag, "Train next", 12.5, 4, 1, 80, { TextXAlignment = Enum.TextXAlignment.Center })
			else
				Glow.Text(card, nice[id] or id, 19, 18, 14, 150, { Name = "Label" })
				number = Glow.Text(card, "0", 44, 17, 33, 130, { Name = "Number" })
				tag = Glow.Solid(card, color, 6, { Name = "Next", Position = UDim2.fromOffset(18, 91), Size = UDim2.fromOffset(99, 26) })
				Glow.Text(tag, "Train next", 14, 5, 4, 89, { TextXAlignment = Enum.TextXAlignment.Center })
			end
			local inset, bh = if ph then 13 else 18, if ph then 7 else 9
			local _, set = Glow.Bar(card, color, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, inset, 1, if ph then -9 else -15), Size = UDim2.new(1, -2 * inset, 0, bh) }, bh)
			card.Activated:Connect(function() ctx.train(id) end)
			Glow.Press(card)
			new.cards[id] = { frame = card, halo = glass.halo, ring = glass.ring, shine = shine, number = number, tag = tag, set = set }
		end

		-- the one green button
		local train, trainLabel = Glow.Button(body, "green", "", if ph then 22 else 29, if ph then 0.86 else 1, { Name = "Train", AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(mid, if ph then 355 else 691), Size = if ph then UDim2.fromOffset(240, 50) else UDim2.fromOffset(360, 66) })
		train.Activated:Connect(function()
			if last and last.ready then ctx.grow() elseif last then ctx.train(last.weakest) end
		end)
		new.train, new.trainLabel = train, trainLabel

		-- the top row: title, tabs, X (the title starts after Roblox's own buttons)
		local offset = (W - width) / 2
		-- (PC, 23 Dec coordinator: it crowded your height in the middle) at the left edge over the cards, under Roblox's buttons
		local titleX = if ph then math.max(side + 4, s.barLeft + 14 - offset) else side
		local size = if ph then 26 else 34
		Glow.Text(stage, "My Body", size, titleX, if ph then 13 else math.clamp(s.barBottom + 3, 32, 74), if ph then 122 else 220, { Name = "Title" })
		if ph then new.height.Position = UDim2.fromOffset(titleX + 128, 19) end
		local th, tw = if ph then 44 else 50, if ph then 262 else 268
		local top = if ph then 8 else 32
		local close = Glow.Button(stage, "red", nil, 0, 0.8, { Name = "Close", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(width - side - th / 2, top + th / 2), Size = UDim2.fromOffset(th, th) })
		Glow.Image(close, "x", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -1), Size = UDim2.fromOffset(if ph then 18 else 20, if ph then 18 else 20) })
		close.Activated:Connect(modal.close)
		local row = New("Frame", { Name = "Tabs", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(width - side - th - (if ph then 12 else 14), top), Size = UDim2.fromOffset(tw, th) }, stage)
		Glow.Glass(row, 0.8)
		local widths = { 0.39, 0.29, 0.32 }
		local x = 5
		for index, tab in ipairs(TABS) do
			local id, text = tab[1], tab[2]
			local w = (tw - 10) * widths[index]
			local button = New("TextButton", { Name = id, Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(0, w, 1, 0) }, row)
			x += w
			local face = Glow.Solid(button, Color3.new(1, 1, 1), 9, { Name = "Face", Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, 0, 1, -10) })
			local label = Glow.Text(button, text, if ph then 14 else 16, 0, 0, w, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), TextXAlignment = Enum.TextXAlignment.Center })
			button.Activated:Connect(function() ctx.pickTab(id) end)
			new.tabs[id] = { face = face, label = label }
		end

		-- the Glow and Lifts tabs: their lists as they are, on one glass panel
		local pageBox = New("Frame", { Name = "Page", Visible = false, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(mid, if ph then 66 else 112),
			Size = if ph then UDim2.fromOffset(width - 2 * side, 306) else UDim2.fromOffset(940, 590) }, stage)
		Glow.Glass(pageBox, 1)
		local zoom = if ph then 1.05 else 1.55
		local pad = if ph then 12 else 22
		local inner = New("Frame", { Name = "Inner", Position = UDim2.fromOffset(pad, pad), Size = UDim2.new(1 / zoom, -2 * pad / zoom, 1 / zoom, -2 * pad / zoom) }, pageBox)
		New("UIScale", { Scale = zoom }, inner)
		for _, id in ipairs({ "Glow", "Lifts" }) do ctx.pages[id].Parent = inner end
		new.pageBox = pageBox

		local alive = true
		new.stop = function()
			alive = false
			stopAvatar()
		end
		if not Glow.Still() then
			task.spawn(function()
				task.wait(0.25)
				while alive and opened do
					breath.ImageTransparency = 0.24 - 0.2 * math.cos(os.clock() * 1.7)
					RunService.RenderStepped:Wait()
				end
			end)
		end
		new.stage = stage
		ui = new
		showTab(ctx.currentTab())
		if last then paint(last, last) end
	end

	Layout.OnViewport(function() if opened then Layout.Dirty(build) end end)

	local api = {}
	function api.open()
		if opened then return false end
		opened = true
		last = nil
		build()
		local mine = ui
		if not mine then return true end
		if require(script.Parent.Kit).UsingGamepad() then
			task.delay(0.3, function() if ui == mine then game:GetService("GuiService").SelectedObject = mine.train end end)
		end
		task.defer(Glow.FadeIn, mine.root, 0.2) -- (after the first paint: the glowing card fades to its own look)
		if not Glow.Still() then
			mine.stage.Position = UDim2.new(0.5, 0, 0.5, 14)
			game:GetService("TweenService"):Create(mine.stage, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromScale(0.5, 0.5) }):Play()
		end
		return true
	end
	function api.close()
		if not opened then return end
		opened = false
		if ui then ui.stop() end
		for _, id in ipairs({ "Glow", "Lifts" }) do ctx.pages[id].Parent = nil end
		holder:ClearAllChildren()
		ui = nil
	end
	api.tab = showTab
	function api.refresh(data, progress)
		if not opened then return end
		local info = GlowBody.Read(data, progress)
		paint(info, last)
		last = info
	end
	return api
end

return GlowBody
