-- lune run draw.luau <folder with the patched Glow, GlowUI, GlowStore> <out folder>: runs the real menu modules with pretend game data at four screen sizes,
-- taps every button and writes each screen's boxes as JSON (look.py draws them and measures words and buttons)
local fs, luau, process, roblox, serde, task = require("@lune/fs"), require("@lune/luau"), require("@lune/process"), require("@lune/roblox"), require("@lune/serde"), require("@lune/task")
local at, out = process.args[1], process.args[2]
local MODULES, SKIN = process.args[3] or "../modules", process.args[4] ~= nil -- (another modules folder = compare with an older version; skin = with the bright look on)
local V2 = roblox.Vector2
local fails = 0
local function say(ok, what) if not ok then fails += 1 print("FAIL", what) end end

-------------------------------------------------------------- pretend Roblox
local signals = setmetatable({}, { __mode = "k" })
local function signal()
	local s = { list = {} }
	function s:Connect(fn) table.insert(s.list, fn) return { Disconnect = function() local i = table.find(s.list, fn) if i then table.remove(s.list, i) end end } end
	function s:Once(fn) return s:Connect(fn) end
	function s:Wait() return 1 end
	function s.fire(...) for _, fn in table.clone(s.list) do fn(...) end end
	return s
end
local function signalOf(item, name)
	-- (Lune gives a new handle each time: an item is known by an attribute)
	local id = item:GetAttribute("Id")
	if not id then
		id = tostring(math.random()) .. os.clock()
		item:SetAttribute("Id", id)
	end
	signals[id .. name] = signals[id .. name] or signal()
	return signals[id .. name]
end
for _, name in { "Activated", "MouseEnter", "MouseLeave", "InputBegan", "InputEnded" } do roblox.implementProperty("GuiObject", name, function(self) return signalOf(self, name) end) end
roblox.implementMethod("Instance", "GetPropertyChangedSignal", function(self, name) return signalOf(self, "Changed" .. name) end)
roblox.implementMethod("Instance", "GetAttributeChangedSignal", function(self, name) return signalOf(self, "Attr" .. name) end)
roblox.implementMethod("Instance", "Loaded", function() return false end)
roblox.implementProperty("GuiObject", "AbsoluteSize", function() return V2.new(0, 0) end)
roblox.implementProperty("ScrollingFrame", "CanvasPosition", function() return V2.new(0, 0) end, function() end)

local view = { size = V2.new(844, 390), left = 47, right = 47, bar = 118, barBottom = 36 }
local Layout = { Screen = function() return view.size end, OnViewport = function() end, Dirty = function(fn) fn() end }
local heard = {}
local function hear(what) table.insert(heard, what) end
local clock = 100
local fakeTask = { defer = function(fn, ...) fn(...) end, spawn = function() end, delay = function() end, wait = function() end }
local steps, attributes, clockStep = {}, {}, 2
local input = { InputBegan = signal(), InputChanged = signal(), InputEnded = signal(), IsMouseButtonPressed = function() return false end, at = V2.new(0, 0), GetFocusedTextBox = function() return nil end }
function input.GetMouseLocation() return input.at end
local camera = roblox.Instance.new("Camera")
local function cameraKids() return camera:GetChildren() end
local playerGui = roblox.Instance.new("Folder")
camera.CFrame, camera.FieldOfView = roblox.CFrame.new(10, 5, -3) * roblox.CFrame.Angles(0.2, 0.7, 0), 70
local services = {
	TweenService = { Create = function() return { Play = function() end } end },
	RunService = { BindToRenderStep = function(_, name, _, fn) steps[name] = fn end, UnbindFromRenderStep = function(_, name) steps[name] = nil end, IsStudio = function() return false end, RenderStepped = signal(), Heartbeat = signal() },
	GuiService = setmetatable({}, { __index = function(_, k)
		if k == "TopbarInset" then return { Min = V2.new(view.bar - view.left, 0), Max = V2.new(view.size.X - view.left - view.right, view.barBottom) } end
		if k == "GetInsetArea" then return function(_, kind) -- (counted from the safe area, as Roblox does)
				if kind == roblox.Enum.ScreenInsets.None then return { Min = V2.new(-view.left, 0), Max = V2.new(view.size.X - view.left, view.size.Y) } end
				return { Min = V2.new(0, 0), Max = V2.new(view.size.X - view.left - view.right, view.size.Y) } end end
		if k == "ReducedMotionEnabled" then return true end
		return nil end }),
	TextService = { GetTextSize = function(_, text, size) return V2.new(#text * size * 0.52, size) end },
	Players = { LocalPlayer = { UserId = 1, FindFirstChild = function() return nil end, WaitForChild = function() return playerGui end, SetAttribute = function(_, k, v) attributes[k] = v end, CharacterAppearanceLoaded = signal(), CharacterAdded = signal(), GetAttributeChangedSignal = function() return signal() end, GetAttribute = function() return nil end } },
	ReplicatedStorage = { Remotes = { PlayerAction = { FireServer = function(_, a, b) hear(a .. (if b and b.music then b.music else "")) end } } },
	UserInputService = input,
}
local fakeGame = { GetService = function(_, n) return services[n] or {} end }
local Audio = { PlayUI = function() end, volume = 1, VolumesChanged = { Event = signal() } }
function Audio.GetVolumes() return Audio.volume, Audio.volume end
function Audio.SetVolumes(v) Audio.volume = v end
local function modalOf(name)
	local gui = roblox.Instance.new("ScreenGui")
	gui.Name = name
	local root = roblox.Instance.new("Frame")
	root.Name, root.Parent = "Root", gui
	local m = { gui = gui, root = root, on = false }
	function m.isOpen() return m.on end
	function m.open() m.on = true signalOf(gui, "ChangedEnabled").fire() end
	function m.close() m.on = false hear("closed") signalOf(gui, "ChangedEnabled").fire() end
	return m
end
local lastModal
local Kit = { UsingGamepad = function() return false end, Modal = function(cfg) lastModal = modalOf(cfg.name) return lastModal end }
function Kit.Format(n) local s = tostring(math.floor(n)) while true do local k; s, k = s:gsub("^(%-?%d+)(%d%d%d)", "%1,%2") if k == 0 then return s end end end
function Kit.Short(n) return if n >= 1e6 then (math.floor(n / 1e5) / 10) .. "M" elseif n >= 1e3 then (math.floor(n / 100) / 10) .. "K" else tostring(n) end
local Pieces = { Icon = function(_, _, props)
	local i = roblox.Instance.new("ImageLabel")
	i.Image = "rbxassetid://robux"
	i.BackgroundTransparency = 1
	for k, v in props do i[k] = v end
	return i
end }
local saved = { guides = { seen = {} } }
local UIBus = { InTutorial = function() return saved.tutorial == true end, CoverGuis = {}, RegisterPanel = function() end, PanelOpened = function() end, InviteFriends = { Fire = function() hear("invite") end }, InQuietStart = function() return false end, HudHidden = {} }
local TopBar = { Taps = {}, Entries = {} }
local UI = { Icon3D = setmetatable({}, { __index = function(_, k) return "old:" .. k end }), Glyphs = {} }

-------------------------------------------------------------- the scripts' tree
local function node(name, parent, value, file)
	local n = { Name = name, Parent = parent, value = value, file = file, WaitForChild = function(self, k) return self[k] end }
	if parent then parent[name] = n end
	return n
end
local Shared = node("Shared")
local cfg, ui = node("Config", Shared), node("UI", Shared)
node("Audio", Shared, Audio)
node("UI", cfg, UI)
node("IconArt", cfg, nil, MODULES .. "/IconArt.luau")
node("GlowUI", cfg, nil, at .. "/GlowUI.luau")
for n, v in { Layout = Layout, Kit = Kit, Pieces = Pieces, UIBus = UIBus, TopBar = TopBar, Theme = { Tween = function() end, ReducedMotion = function() return true end } } do node(n, ui, v) end
node("ClearShot", ui, { Follow = function() return { shot = nil, step = function() end, free = function() end, restore = function() end } end })
node("Glow", ui, nil, at .. "/Glow.luau")
node("GlowStore", ui, nil, at .. "/GlowStore.luau")
local menus = node("IconMenus", ui, nil, MODULES .. "/IconMenus.luau")
for _, n in { "More", "Daily", "Items", "Xmas", "Walk", "Tilt", "Shop", "Poses", "Paint", "Motion", "Dress" } do node(n, menus, nil, MODULES .. "/IconMenus/" .. n .. ".luau") end
node("ClientData", Shared, { Get = function() return saved end })
node("Guides", cfg, { Tours = { { id = "TourA", gui = "TourGui", tab = "Two" } } })
services.ReplicatedStorage.Shared = Shared
local function req(n)
	if n.value == nil then
		local env = { warn = function(t) say(false, t) end, script = n, require = req, game = fakeGame, task = fakeTask, workspace = { CurrentCamera = camera, GetAttribute = function() return nil end }, os = { clock = function() clock += clockStep return clock end, time = os.time } }
		for k in { NumberRange = 1, Instance = 1, UDim2 = 1, UDim = 1, Vector2 = 1, Vector3 = 1, Color3 = 1, CFrame = 1, Enum = 1, Rect = 1, Font = 1, NumberSequence = 1, NumberSequenceKeypoint = 1, ColorSequence = 1, ColorSequenceKeypoint = 1 } do env[k] = roblox[k] end
		env.Enum = setmetatable({ Font = {} }, { __index = roblox.Enum })
		env.TweenInfo = { new = function() return {} end }
		n.value = luau.load((fs.readFile(n.file):gsub("head%.IsLoaded", "head:Loaded()"):gsub("grid%.AbsoluteSize%.X", "0"):gsub("(%w+):IsDescendantOf%(game%)", "%1.Parent"):gsub("if item:IsDescendantOf%(gui%) then", "if select(2, pcall(function() return item:IsDescendantOf(gui) end)) == true then")), { environment = env, injectGlobals = true, debugName = n.Name })()
	end
	return n.value
end
local GlowUI = req(cfg.GlowUI)
for _, s in { "IconMore", "IconDaily", "IconItems", "IconShop", "IconXmas", "IconWalk", "Tilt3D" } do say(GlowUI.Switch[s] == false and GlowUI.On(s) == false, s .. " is not off") end
if SKIN then
	say(GlowUI.Switch.IconSkin == false and GlowUI.On("IconSkin") == false, "IconSkin is not off")
	GlowUI.Switch.IconSkin = true
end
say(GlowUI.On("Lift") == GlowUI.Switch.Lift, "Lift switch changed")
-- (the pictures' names travel in the id, so look.py knows which file to draw)
local Art = req(cfg.IconArt)
if process.args[4] == "skin" then -- ("plain" = before our three shapes are uploaded)
	for name in Art.Shape do Art.Shape[name] = "rbxassetid://shape_" .. name end end
for n in Art.Own do Art.Own[n] = "rbxassetid://own_" .. n end
local real = Art.Get
function Art.Get(n) local id = real(n) say(id ~= nil and id ~= "", "no picture called " .. n) return if Art.Pack[n] then "rbxassetid://pack_" .. n else id end

-------------------------------------------------------------- boxes
local function boxes(gui)
	local list = {}
	local function walk(item, x, y, w, h, k, clip, depth, path, lean)
		for _, c in item:GetChildren() do
			if not c:IsA("GuiObject") or not c.Visible then continue end
			local s = 1
			for _, u in c:GetChildren() do if u:IsA("UIScale") then s *= u.Scale end end
			local p, z, a = c.Position, c.Size, c.AnchorPoint
			local cw, ch = (w * z.X.Scale + z.X.Offset) * s, (h * z.Y.Scale + z.Y.Offset) * s
			local cx, cy = x + w * p.X.Scale + p.X.Offset - cw * a.X, y + h * p.Y.Scale + p.Y.Offset - ch * a.Y
			-- (a parent's scale also scales the child's place)
			local sx, sy = (cx - x) * k + 0, (cy - y) * k + 0
			local ax, ay = item:GetAttribute("AX") + sx - (if item.ClassName == "ScrollingFrame" and item.Name == "Road" then item.CanvasPosition.X else 0), item:GetAttribute("AY") + sy
			c:SetAttribute("AX", ax)
			c:SetAttribute("AY", ay)
			local row = { path = path .. "/" .. c.Name, class = c.ClassName, x = ax, y = ay, w = cw * k, h = ch * k, depth = depth, clip = clip }
			if c:IsA("GuiButton") then row.tap = true end
			if lean ~= 0 then row.lean = lean end -- (turned with its parent)
			if c:IsA("TextLabel") then
				local lim = c:FindFirstChildOfClass("UITextSizeConstraint")
				row.text, row.size, row.wrap = c.Text, (if lim then lim.MaxTextSize else c.TextSize) * k * s, c.TextWrapped
				row.align, row.color, row.clear = c.TextXAlignment.Name, c.TextColor3:ToHex(), c.TextTransparency
			elseif c:IsA("ImageLabel") and c.Image ~= "" then
				row.image, row.color, row.clear, row.slice, row.turn = c.Image, c.ImageColor3:ToHex(), c.ImageTransparency, if c.ScaleType.Name == "Slice" then c.SliceScale * k * s else nil, c.Rotation
			end
			if c.BackgroundTransparency < 1 then row.back, row.backClear = c.BackgroundColor3:ToHex(), c.BackgroundTransparency end
			-- (everything else that changes the look, for the comparison and for look.py)
			row.z, row.spin, row.cut = c.ZIndex, c.Rotation, c.ClipsDescendants
			if c:IsA("ImageLabel") then
				row.scale, row.mid, row.tile = c.ScaleType.Name, tostring(c.SliceCenter), c.TileSize.X.Offset * k * s
				row.rect = { c.ImageRectOffset.X, c.ImageRectOffset.Y, c.ImageRectSize.X, c.ImageRectSize.Y }
			elseif c:IsA("TextLabel") then row.ink = { c.TextStrokeColor3:ToHex(), c.TextStrokeTransparency } end
			for _, u in c:GetChildren() do
				if u:IsA("UIGradient") then
					row.grad = { turn = u.Rotation, colors = {}, clear = {} }
					for _, p in u.Color.Keypoints do table.insert(row.grad.colors, { p.Time, p.Value:ToHex() }) end
					for _, p in u.Transparency.Keypoints do table.insert(row.grad.clear, { p.Time, p.Value }) end
				elseif u:IsA("UICorner") then row.round = { u.CornerRadius.Scale, u.CornerRadius.Offset * k * s }
				elseif u:IsA("UIStroke") then row.edge = { u.Color:ToHex(), u.Thickness, u.Name } end
			end
			table.insert(list, row)
			local inner = clip
			if c.ClipsDescendants then
				inner = { ax, ay, cw * k, ch * k }
				if clip then -- (a card in a scrolling list: both cut)
					local x0, y0 = math.max(ax, clip[1]), math.max(ay, clip[2])
					inner = { x0, y0, math.max(math.min(ax + cw * k, clip[1] + clip[3]) - x0, 0), math.max(math.min(ay + ch * k, clip[2] + clip[4]) - y0, 0) }
				end
			end
			walk(c, 0, 0, cw / s, ch / s, k * s, inner, depth + 1, row.path, lean + c.Rotation)
		end
	end
	gui:SetAttribute("AX", 0)
	gui:SetAttribute("AY", 0)
	walk(gui, 0, 0, view.size.X, view.size.Y, 1, nil, 0, "", 0)
	return list
end
local SIZES = { small = { 667, 375, 0, 0, 208, 58 }, phone = { 844, 390, 47, 47, 255, 58 }, notch = { 874, 401, 62, 62, 270, 58 }, wide = { 932, 430, 59, 59, 267, 58 }, tablet = { 1024, 768, 0, 0, 104, 58 }, pc = { 1366, 768, 0, 0, 104, 58 }, big = { 1920, 1080, 0, 0, 104, 58 } }
local function shoot(name, modal, after)
	for size, v in SIZES do
		view = { size = V2.new(v[1], v[2]), left = v[3], right = v[4], bar = v[5], barBottom = v[6] }
		modal.close()
		modal.open()
		fs.writeFile(out .. "/" .. name .. "_" .. size .. ".json", serde.encode("json", { w = v[1], h = v[2], old = modal.root.Visible, items = boxes(modal.gui) }))
		if after and size == "small" then after() end
	end
end
-- taps every button once; `want` = { button name = what must be heard }
local function tapAll(name, modal, want, reset)
	local names = {}
	for _, d in modal.gui:GetDescendants() do if d:IsA("GuiButton") and d.Name ~= "Shade" and d.Name ~= "Floor" then table.insert(names, d:GetFullName()) end end
	local seen = {}
	for _, full in names do
		if reset then reset() modal.close() end
		if not modal.isOpen() then modal.open() end
		local b
		for _, d in modal.gui:GetDescendants() do if d:IsA("GuiButton") and d:GetFullName() == full and not seen[full] then b = d end end
		if not b then continue end
		heard = {}
		local bn = b.Name -- (a tap may draw the window anew and throw this one away)
		say(#signalOf(b, "Activated").list > 0, name .. ": " .. bn .. " does nothing")
		signalOf(b, "Activated").fire()
		local got = table.concat(heard, ",")
		if want[bn] then say(got:find(want[bn], 1, true) ~= nil, name .. ": " .. bn .. " gave '" .. got .. "', not " .. want[bn]) want[bn] = nil end
	end
	for n in want do say(false, name .. ": no button " .. n) end
	if reset then reset() modal.close() end
	if not modal.isOpen() then modal.open() end
	heard = {}
	signalOf(modal.gui:FindFirstChild("Shade", true), "Activated").fire()
	say(table.concat(heard, ","):find("closed") ~= nil, name .. ": a tap beside the window does not close it")
	say(modal.gui:FindFirstChild("Floor", true) == nil or #signalOf(modal.gui:FindFirstChild("Floor", true), "Activated").list == 0, name .. ": a tap between cards does something")
	print(name, #names .. " buttons tapped")
end

-------------------------------------------------------------- More
do
	local ids = { "Store", "Inventory", "Muscles", "Trainers", "Genetics", "Crew", "Stats", "Emotes" }
	local entries, footers = {}, {}
	for _, id in ids do table.insert(entries, { id = id, count = 0, dot = id == "Trainers", isNew = false, locked = false, hidden = false, tap = function() hear("tile " .. id) end }) end
	table.insert(entries, { id = "Quests", placeholder = true, count = 0 })
	for _, id in { "Home", "Players", "XPass", "Daily", "Settings", "Advent" } do
		TopBar.Taps[id] = function() hear("pill " .. id) end
		TopBar.Entries[id] = { count = 0, dot = id == "Daily", button = { Visible = true, GetAttribute = function() return nil end } }
	end
	for _, n in { "InviteFriends", "LikeReward", "Admin", "RollReady" } do
		local f = roblox.Instance.new("Frame")
		f.Name, f.Visible = n, n == "InviteFriends" or n == "LikeReward"
		table.insert(footers, { frame = f })
	end
	local taps = { LikeReward = function() hear("free") end, Admin = function() hear("admin") end }
	local pins = { Store = true, Inventory = true, Muscles = true }
	local more = req(menus.More).Start({ entries = entries, footers = footers, taps = taps, look = {}, invitePercent = function() return 10 end, pinned = function(e) return pins[e.id] == true end })
	more.open()
	shoot("more", more.modal)
	local want = { CardDaily = "pill Daily", CardPass = "pill XPass", CardTop = "pill Players", CardTrainers = "tile Trainers", CardGenes = "tile Genetics", CardCrew = "tile Crew", CardStats = "tile Stats",
		CardPoses = "tile Emotes", CardCodes = "pill Home", CardSettings = "pill Settings", ["CardFree 1K"] = "free", CardSound = "SetSettings0", Main = "invite", Close = "closed" }
	tapAll("more", more.modal, want)
	-- the owner's Admin row and a tile nobody told the list about: both get a card
	footers[3].frame.Visible = true
	table.insert(entries, { id = "NewThing", count = 0, tap = function() hear("tile NewThing") end })
	shoot("more_owner", more.modal)
	tapAll("more_owner", more.modal, { CardAdmin = "admin", CardNewThing = "tile NewThing" })
	-- Christmas has no room on the walking screen: it is in More; a roll is ready: Trainers opens it at once
	TopBar.Entries.Advent.button.GetAttribute = function() return true end
	footers[4].frame.Visible, taps.RollReady = true, function() hear("roll now") end
	more.modal.open()
	tapAll("more_aside", more.modal, { CardXmas = "pill Advent", CardTrainers = "roll now" })
	-- a locked tile stays away, like in the old drawer
	entries[5].locked = true
	more.modal.close() more.modal.open()
	say(more.modal.gui:FindFirstChild("CardGenes", true) == nil, "a locked tile shows")
end
-------------------------------------------------------------- Daily
do
	local modal, tab, picking = modalOf("DailyQuests"), "Rewards", false
	local day, claimed, state = 4, false, "go"
	local ctx = { modal = modal, close = modal.close, short = Kit.Short, left = function() return "23h 45m" end, tab = function() return tab end, pickTab = function(id) tab = id hear("tab " .. id) end,
		days = function() local l = {} for i = 1, 7 do l[i] = { coins = ({ 100, 1000, 300, 12500, 500, 700, 125000 })[i], dna = if i == 4 or i == 7 then 1 else 0, item = ({ [2] = "beast", [4] = "mix", [5] = "tub", [7] = "serum" })[i] } end return l end,
		state = function() return day, claimed end, streak = function() return 128 end, trainer = function() return "The Golden Apollo", "rbxassetid://trainer" end, claimLogin = function() hear("ClaimLogin") end,
		tasks = function() local T = { { "Do 60 reps on shoulders machines", "groupReps" }, { "Clean up 10 trash or puddles", "chores" }, { "Lift 1,250,000 LB total", "liftLb" }, { "Train 4 different muscle groups", "groups" } }
			local l = {} for i, t in T do l[i] = { text = t[1], art = Art.Task[t[2]], state = if state == "mix" then ({ "claim", "done", "go", "go" })[i] else state, share = i / 6, progress = ({ "12 / 60", "3 / 10", "850.5K / 1.2M LB", "1 / 4" })[i], coins = 1250 * i } end return l end,
		claim = function(i) hear("Claim" .. i) end, go = function(i) hear("go" .. i) end, bonus = function() return { of = 4, done = if state == "done" then 4 else 1, taken = false, ready = state == "done", coins = 1500, dna = 1 } end,
		claimBonus = function() hear("ClaimBonus") end, week = function() return { done = false, share = 0.4, text = "Week: 1.2M / 1.3M LB" } end, reroll = function() return { show = state ~= "done", picking = picking, free = true } end,
		pickReroll = function() picking = not picking hear("reroll") end, key = function() return day .. tostring(claimed) .. state .. tostring(picking) end }
	req(menus.Daily).Start(ctx)
	shoot("daily", modal)
	tapAll("daily", modal, { Main = "ClaimLogin", TabDaily = "tab Daily", Close = "closed" })
	tab, claimed, day = "Rewards", true, 7
	shoot("daily_taken", modal)
	claimed, day = false, 7
	shoot("daily_seven", modal)
	tab = "Daily"
	shoot("work", modal)
	tapAll("work", modal, { Task1 = "go1", Task4 = "go4", NewTasks = "reroll" }, function() tab = "Daily" end)
	picking, state, tab = false, "mix", "Daily"
	shoot("work_ready", modal)
	tapAll("work_ready", modal, { Main = "Claim1", Task3 = "go3" }, function() tab = "Daily" end)
	state, tab = "done", "Daily"
	shoot("work_done", modal)
	tapAll("work_done", modal, { Main = "ClaimBonus" })
	-- the real texts, shortened
	local Short = req(menus.Daily).Short
	for from, to in { ["Do 150 reps"] = "150 reps", ["Do 60 reps on chest machines"] = "60 chest reps", ["Do 60 leg reps"] = "60 leg reps", ["Clean up 10 trash or puddles"] = "Clean 10 trash", ["Lift 5,000 LB total"] = "Lift 5,000 LB",
		["Train 4 different muscle groups"] = "Train 4 muscles", ["Set a new PR"] = "Lift a new best", ["Win 3 arm wrestles"] = "Win 3 arm wrestles", ["Run 1 km on the treadmill"] = "Run 1 km" } do say(Short(from) == to, from .. " -> " .. Short(from)) end
end
-------------------------------------------------------------- Items
do
	local modal, tab = modalOf("Inventory"), "Items"
	local BOOST = { Shake = { shake = true, short = "+50% EXP", duration = "30 s" }, GymMeal = { seconds = 600, duration = "10 min", effects = { gains = 1.5 } }, TitanSerum = { seconds = 900, effects = { gains = 2.5, coins = 2, endless = 1 } },
		StaminaSupp = { refill = 1, duration = "30 min", effects = { staminaCost = 0.65 } }, MonsterMix = { seconds = 1800, effects = { repAdd = 4, gains = 1.8 } }, BeastFormula = { seconds = 1800, effects = { repSpeed = 1.5, gains = 1.6 } } }
	local function boost(id, n, bar) return { key = "boost:" .. id, name = "Old name " .. id, icon = "zap", count = n, main = { text = "Use", style = "Go", fn = function() hear("use " .. id) end }, chip = { text = if bar then "Unequip" else "Equip", fn = function() hear("carry " .. id) end } } end
	local lists = { Items = { boost("Shake", 125, true), boost("GymMeal", 5), boost("TitanSerum", 1), boost("MonsterMix", 1), boost("BeastFormula", 1), boost("StaminaSupp", 2),
		{ key = "gear:belt:3", name = "Powerlifting Belt", image = "rbxassetid://gear", equipped = true, main = { text = "Unequip", style = "Quiet", fn = function() hear("off") end }, chip = { text = "Hide", fn = function() hear("hide") end }, tip = { rows = { { label = "Leg strength", value = "+15%" } }, lines = {} } } },
		Auras = { { key = "aura:Fire", name = "Inferno Galaxy", image = "rbxassetid://aura", glow = roblox.Color3.fromHex("#FF6A2B"), main = { text = "Equip", style = "Go", fn = function() hear("wear") end }, tip = { rows = {}, lines = { "Every rep gives 5% more EXP and coins while you own it." } } },
			{ key = "roll", name = "Aura Roll", image = "rbxassetid://aura", main = { text = "Free roll x2", style = "Gold", fn = function() hear("roll") end }, tip = { rows = {}, lines = { "Roll for a new aura." } } } },
		Bars = { { key = "bar:0", name = "Gym Bar", image = "rbxassetid://bar", equipped = true, main = { text = "In use", style = "Gold" }, tip = { rows = { { label = "Rep speed", value = "+5%" }, { label = "Holds up to", value = "1,250 LB" } }, lines = { "HOLDS UP TO 1,250 LB", "12,500 coins at Coach Dex, PLATES tab" } } } },
		Ranks = { { key = "rank:1", name = "Beginner", rank = { color = "#4AA3FF" }, sub = "0 LB", equipped = true, tip = { rows = { { label = "EXP", value = "+5%" }, { label = "Coins", value = "+5%" } }, lines = {} } }, { key = "rank:secret9", name = "SECRET", sub = "??? LB", dim = true, tip = { rows = {}, lines = { "A hidden rank above the top." } } } } }
	local empty = false
	req(menus.Items).Start({ modal = modal, close = modal.close, tabs = { { id = "Items", text = "Items" }, { id = "Auras", text = "Auras" }, { id = "Bars", text = "Bars" }, { id = "Ranks", text = "Ranks" } }, tab = function() return tab end,
		pickTab = function(id) tab = id hear("tab " .. id) end, locked = function(id) return false end, entries = function(id) return if empty then {} else lists[id] end, coach = function() hear("coach") end, rank = function() return "850 LB", 0.6, "Next: Intermediate at 1,000 LB" end, boost = function(id) return BOOST[id] end, icon = function() return nil end })
	shoot("items", modal)
	signalOf(modal.gui:FindFirstChild("boost:Shake", true), "Activated").fire()
	tapAll("items", modal, { Main = "use", Chip = "carry", TabAuras = "tab Auras", TabBars = "tab Bars", TabRanks = "tab Ranks", Close = "closed" })
	tab = "Items"
	modal.close() modal.open()
	signalOf(modal.gui:FindFirstChild("boost:Shake", true), "Activated").fire()
	heard = {}
	signalOf(modal.gui:FindFirstChild("Main", true), "Activated").fire()
	say(table.concat(heard, ",") == "use Shake", "items: Use! gave " .. table.concat(heard, ","))
	shoot("items_shake", modal)
	for _, t in { "Auras", "Bars", "Ranks" } do tab = t shoot("items_" .. t:lower(), modal) end
	tab, empty = "Items", true
	shoot("items_none", modal)
	tapAll("items_none", modal, { Main = "coach" })
end
-------------------------------------------------------------- Christmas
do
	local modal, tab, n = modalOf("Advent"), "Calendar", 3
	local function state(d) return if d <= 24 - n then "claimed" else "ready" end
	local got = nil
	req(menus.Xmas).Start({ modal = modal, days = 24, prize = "Frost Titan!", inviteCanes = 25, canes = function() return 12450 end, tab = function() return tab end, openTab = function(id) tab = id hear("tab " .. id) end, state = function(d) return state(d) end,
		left = function() return "In 23h 45m" end, now = function() return "" end, format = Kit.Format, seen = function() end, use = function(id) hear("use " .. id) end,
		prizes = function() return { { id = "FrostTitan", name = "Frost Titan", image = "rbxassetid://art", perk = "+9% EXP", price = 750, color = "#7FD4FF", state = "worn" }, { id = "Fairy", name = "Fairy Lights Aura", image = "rbxassetid://art", perk = "+15% EXP & Coins", price = 800, color = "#FFB03C", state = "save" } } end,
		climb = function() return { { id = "Board", step = 1, name = "Blizzard Board", image = "rbxassetid://art", perk = "+10% Coins", price = 400, color = "#9FE3FF", state = "mine" }, { id = "Aura", step = 2, name = "Blizzard Aura", image = "rbxassetid://art", perk = "+25% EXP & Coins", price = 1500, color = "#7FD4FF", state = "ready" }, { id = "Crown", step = 3, name = "Blizzard Crown", image = "rbxassetid://art", perk = "+15% Everything", price = 50000, color = "#F2B51F", state = "save" } } end,
		packs = function() return { { key = "A", canes = 150, price = 49, buy = function() hear("buy A") end }, { key = "B", canes = 500, price = 149, more = 10, buy = function() hear("buy B") end }, { key = "C", canes = 1600, price = 399, more = 30, buy = function() hear("buy C") end } } end,
		pass = function() return { mine = false, price = 399, buy = function() hear("buy pass") end } end, gift = function() hear("gift") end,
		present = { price = 100, got = function() return got end, seen = function() end, open = function() hear("openpresent") end, list = { { rarity = "Common", art = "coins", text = "3,000 coins", chance = "40%" }, { rarity = "Common", art = "shaker", text = "3x Protein Shake", chance = "25%" }, { rarity = "Rare", art = "beast", text = "Beast Formula", chance = "18%" },
			{ rarity = "Rare", art = "dna", text = "1 DNA", chance = "10%" }, { rarity = "Epic", art = "serum", text = "Titan Serum", chance = "5%" }, { rarity = "Legendary", art = "tub", text = "Pump Supplement + 10K coins", chance = "2%" } } },
		open = function(d) hear("open" .. d) end, openAll = function() hear("all") end, how = function() hear("how") end, invite = function() hear("invite") end })
	shoot("xmas", modal)
	tapAll("xmas", modal, { Day22 = "open22", OpenAll = "all", Main = "open24", How = "how", Invite = "invite", TabRewards = "tab Rewards", Close = "closed" }, function() tab = "Calendar" end)
	for t, want in { Rewards = { UseX = nil, TakeOffFrostTitan = "use FrostTitan", GetFairy = "use Fairy", BuyA = "buy A", BuyC = "buy C", BuyPass = "buy pass", Gift = "gift" }, Climb = { WearBoard = "use Board", GetAura = "use Aura", GetCrown = "use Crown" }, Present = { Main = "openpresent" } } do
		tab = t
		shoot("xmas_" .. t:lower(), modal)
		tapAll("xmas_" .. t, modal, want, function() tab = t end)
	end
	tab, got = "Present", { rarity = "Legendary", art = "tub", text = "Pump Supplement + 10K coins" }
	shoot("xmas_won", modal)
	tab = "Calendar"
	local was = state
	function state(d) return if d < 10 then "claimed" elseif d < 11 then "ready" else "locked" end
	shoot("xmas_early", modal)
	tapAll("xmas_early", modal, { Day10 = "open10", Day15 = "open15" }, function() tab = "Calendar" end)
	state = was
end
-------------------------------------------------------------- Poses (needs your real character, so it is checked in Studio: poses.luau, clear_view.luau)
if (process.args[5] or "") ~= "" then
	local modal = modalOf("Emotes")
	local list = {}
	for _, e in { { "FrontDoubleBiceps", "Front Double Biceps" }, { "FrontLatSpread", "Front Lat Spread" }, { "SideChest", "Side Chest" }, { "AbsAndThigh", "Abs and Thigh" }, { "MostMuscular", "Most Muscular" }, { "BackDoubleBiceps", "Back Double Biceps" }, { "HighFive", "High Five", 2 }, { "VictoryWave", "Victory Wave", 2 } } do table.insert(list, { id = e[1], name = e[2], seconds = e[3] }) end
	req(menus.Poses).Start({ modal = modal, list = list, use = function(id) hear("pose " .. id) end })
	shoot("poses", modal)
	local want = { Close = "closed" }
	for _, e in list do want[e.id] = "pose " .. e.id end
	tapAll("poses", modal, want)
	modal.open()
	local art, twice, bodies = {}, false, false
	for _, d in modal.gui:GetDescendants() do
		if d.ClassName == "ViewportFrame" then bodies = true end
		if d:IsA("ImageLabel") and (d.Image:find("own_") or d.Image:find("pack_")) then twice = twice or art[d.Image] art[d.Image] = true end
	end
	say(not twice and not bodies, "poses: every card has its own picture, no body")
	say(modal.isOpen(), "poses: open")
	modal.close()
end
-------------------------------------------------------------- Shop
do
	local modal, tab, picked = modalOf("Store"), "Passes", nil
	local function item(key, name, price, tabId, more) local e = { item = { key = key, name = name, text = "A line about it" }, price = price, tab = tabId, isPass = tabId == "Passes" } for k, v in more or {} do e[k] = v end return e end
	local items = { item("VIP", "VIP", 299, "Passes"), item("Pumped", "Pumped", 39, "Passes"), item("DoubleGains", "2x EXP", 249, "Passes"), item("DoubleCoins", "2x Coins", 149, "Passes"), item("AutoLift", "Auto Lift", 249, "Passes"),
		item("ExtraTrainer", "Extra Trainer", 199, "Passes"), item("AutoGainsPack", "Auto Gains Bundle", 399, "Passes"), item("CoinsLarge", "Big coins", 399, "Boosts"), item("CoinsSmall", "Small coins", 49, "Boosts"), item("ServerBoost", "Server Boost", 99, "Boosts"),
		item("DnaTokenPack", "5 DNA Tokens", 199, "Boosts"), item("StarterPack", "Starter Pack", 99, "Bundles"), item("PremiumPack", "Premium Pack", 249, "Bundles"), item("AuraFlame", "Flame Aura", 149, "Auras"), item("AuraGalaxy", "Inferno Galaxy", 299, "Auras") }
	items[8].item.coins, items[9].item.coins = 60000, 5000
	local SELL = { VIP = { card = "+25% coins, VIP gym" }, Pumped = { card = "+15% EXP forever" }, DoubleGains = { card = "2x EXP on every rep" }, DoubleCoins = { card = "2x coins forever" }, AutoLift = { card = "Reps for you" }, ExtraTrainer = { card = "+1 trainer slot" }, AutoGainsPack = { card = "Worth 498" } }
	local ownedKey = "DoubleCoins"
	local store
	store = req(ui.GlowStore).Attach({ icons = req(menus.Shop), modal = modal, items = items, tabs = { { id = "Passes", text = "Passes" }, { id = "Auras", text = "Auras" }, { id = "Boosts", text = "Boosts" }, { id = "Bundles", text = "Bundles" } },
		hasTab = { Passes = true, Auras = true, Boosts = true, Bundles = true }, feature = { Passes = { "VIP" } }, sell = SELL, bestSeller = "DoubleGains", tab = function() return tab end, pickTab = function(id) tab = id hear("tab " .. id) store.refresh() end,
		picked = function() return picked end, pick = function(e) picked = e hear("page " .. (if e then e.item.key else "none")) store.refresh() end, click = function() end, buy = function(e) hear("buy " .. e.item.key) end,
		order = function(e) return table.find(items, e) end, soldOut = function() return false end, owned = function(e) return e.item.key == ownedKey end, price = function(e) return e.price end, text = function() return "A line about it\nAnother line" end,
		color = function() return roblox.Color3.fromHex("#FFC23D") end, art = function(i) i.Image = "rbxassetid://art" end, limited = function() return nil end, auraBonus = function() return "+5% EXP" end, coinsOf = function(i) return i.coins end, packCoins = function() return 60000 end,
		bestCoins = function() return items[8] end, serverBoost = function() return "2x gains for the server, 15 min" end, full = function() return false end, passesKnown = function() return true end, coins = function() return "1,251,300" end, coinPrice = function() return nil end,
		owners = function() return nil end, firstBuy = function() return nil end, gift = function() return "Gift 299" end, giftOpen = function(e) hear("gift " .. e.item.key) end, tryOn = function() end, coinBuy = function() end, skinPerk = function() return nil end, limitedLine = function() return "" end, timeLeft = function() return nil end })
	shoot("shop", modal)
	local bought = {}
	for _, d in modal.gui:GetDescendants() do if d.Name == "Buy" then heard = {} signalOf(d, "Activated").fire() bought[heard[1] or ""] = true end end
	for _, k in { "VIP", "Pumped", "DoubleGains", "AutoLift", "ExtraTrainer", "AutoGainsPack" } do say(bought["buy " .. k], "shop: no Buy for " .. k) end
	say(not bought["buy DoubleCoins"], "shop: sells what you own")
	tapAll("shop", modal, { Pumped = "page Pumped", Boosts = "tab Boosts", Close = "closed" }, function() tab, picked = "Passes", nil end)
	picked, tab = nil, "Boosts"
	shoot("shop_boosts", modal)
	tab = "Auras"
	shoot("shop_auras", modal)
	tab = "Bundles"
	shoot("shop_packs", modal)
	picked, tab = items[1], "Passes"
	shoot("shop_page", modal)
	tapAll("shop_page", modal, { Back = "page none" })
	if SKIN then -- the live character on the VIP card (switch IconLive)
		say(GlowUI.Switch.IconLive == false, "IconLive is not off")
		local G, me = req(ui.Glow), services.Players.LocalPlayer
		local old, spawnWas, waitWas, dressed, made, waits = G.Avatar, fakeTask.spawn, fakeTask.wait, true, 0, 0
		G.Avatar = function(v) made += 1 roblox.Instance.new("WorldModel").Parent = v end
		me.HasAppearanceLoaded = function() return true end
		me.Character = { FindFirstChild = function() return true end, FindFirstChildOfClass = function(_, c) return dressed or c ~= "Shirt" end }
		fakeTask.spawn = function(fn) local ok, e = pcall(fn) if not ok and not tostring(e):find("enough") then say(false, "live: " .. tostring(e)) end end
		fakeTask.wait = function() waits += 1 if waits % 40 == 0 then error("enough") end end
		local function count() local n = 0 for _, d in modal.gui:GetDescendants() do if d:IsA("ViewportFrame") then n += 1 end end return n end
		local function at_(t, p) modal.close() tab, picked = t, p modal.open() return count() end
		say(at_("Passes") == 0 and made == 0, "live: a character with the switch off")
		GlowUI.Switch.IconLive = true
		say(at_("Passes") == 1, "live: not one character on Best")
		for _, t in { "Auras", "Boosts", "Bundles" } do say(at_(t) == 0, "live: a character on " .. t) end
		say(at_("Passes", items[1]) == 0, "live: a character on the item page")
		at_("Passes") modal.close()
		say(count() == 0, "live: still there with the Shop closed")
		dressed = false
		say(at_("Passes") == 0 and modal.gui:FindFirstChild("Crown", true) ~= nil, "live: shown before the clothes are on")
		GlowUI.Switch.IconLive, G.Avatar, fakeTask.spawn, fakeTask.wait, me.Character = false, old, spawnWas, waitWas, nil
		modal.close()
		print("live character: one, on Best only, never without clothes (" .. made .. " made)")
	end
end
-------------------------------------------------------------- the walking screen's tiles
do
	local Walk = req(menus.Walk)
	local gui = roblox.Instance.new("ScreenGui")
	for i, id in { "Store", "Muscles", "Inventory", "Menu", "TopAdvent" } do
		local e = Walk.Tile(id, { order = i }, gui, if id == "TopAdvent" then 48 else 60)
		for _, k in { "id", "order", "button", "label", "count", "dot", "active", "hover", "face", "isNew", "locked", "inDrawer", "paint", "paintLock", "paintBadge" } do say(e[k] ~= nil, "tile " .. id .. " has no " .. k) end
		e.button.Position = roblox.UDim2.fromOffset(20 + (i - 1) * 90, 40)
		e.dot = id == "Menu"
		e.paintBadge()
	end
	local strip = roblox.Instance.new("TextButton")
	strip.Name, strip.Size, strip.Position, strip.Text, strip.Parent, strip.BackgroundTransparency = "Strip", roblox.UDim2.fromOffset(268, 78), roblox.UDim2.fromOffset(500, 30), "", gui, 1
	local title, pct, needs = roblox.Instance.new("TextLabel"), roblox.Instance.new("TextLabel"), roblox.Instance.new("TextLabel")
	needs.Text, needs.Parent = "SHOULDERS FULL · TRAIN CHEST", strip
	title.Text, pct.Text, title.Parent, pct.Parent = "HALL OF FAME", "100%", strip, strip
	Walk.Strip(strip, title, pct, needs)
	if SKIN then
		local menu = req(menus)
		for i, id in { "Shake", "GymMeal", "TitanSerum" } do
			local face = roblox.Instance.new("TextButton")
			face.Name, face.Text, face.Size, face.Position, face.Parent = "Slot" .. i, "", roblox.UDim2.fromOffset(48, 48), roblox.UDim2.fromOffset(20 + i * 56, 170), gui
			for _, n in { "HudPlateFace", "Icon" } do local old = roblox.Instance.new("ImageLabel") old.Name, old.Image, old.Size, old.Parent = n, "rbxassetid://art", roblox.UDim2.fromScale(1, 1), face end
			local count = roblox.Instance.new("TextLabel")
			count.Name, count.Text, count.AnchorPoint, count.BackgroundTransparency, count.TextColor3, count.TextXAlignment, count.Parent = "Count", "x" .. i * 5, V2.new(1, 1), 1, roblox.Color3.new(1, 1, 1), roblox.Enum.TextXAlignment.Right, face
			count.ZIndex = 3
			Walk.Slot(face, id, count)
			say(face.HudPlateFace.Visible == false, "slot: the old plate still shows")
		end
		local skate = roblox.Instance.new("ImageButton")
		skate.Name, skate.Image, skate.BackgroundTransparency, skate.Size, skate.Position, skate.Parent = "Skate", "rbxassetid://own_skate", 1, roblox.UDim2.fromOffset(64, 64), roblox.UDim2.fromOffset(300, 160), gui
		skate.ZIndex = 2
		menu.Behind(skate, menu.Color.Orange, 64)
		local badge = roblox.Instance.new("Frame")
		badge.Name, badge.Size, badge.Position, badge.Parent = "Badge", roblox.UDim2.fromOffset(120, 34), roblox.UDim2.fromOffset(500, 130), gui
		menu.Mini(badge)
		for old, art in menu.Boost do say(Art.Get(art) ~= nil, "no picture for " .. old) end
		-- the pill: what it changes on an icon of TopbarPlus
		local button, set = roblox.Instance.new("Frame"), {}
		local g, rim = roblox.Instance.new("UIGradient"), roblox.Instance.new("UIStroke")
		g.Name, g.Parent, rim.Name, rim.Parent = "HudFace", button, "PlateRim", button
		menu.Pill({ name = "Coins", modifyTheme = function(_, t) set[t[1] .. t[2]] = t[3] end }, button, skate)
		say(set.IconImageScaleValue == 0.8 and set.IconLabelTextColor3 ~= nil and rim.Thickness == 3, "pill")
	end
	view = { size = V2.new(844, if SKIN then 240 else 160) }
	fs.writeFile(out .. "/walk_phone.json", serde.encode("json", { w = 844, h = view.size.Y, items = boxes(gui) }))
end
-------------------------------------------------------------- the tilt
do
	local Tilt = req(menus.Tilt)
	local tan = math.tan(math.rad(35))
	say(math.abs(Tilt.Pop(1) - 1) < 1e-9 and math.abs(Tilt.Pop(0) - Tilt.From) < 1e-9 and Tilt.Pop(0.6) > 1, "tilt: the pop")
	-- 2. the real loop with a pretend camera: open, turn, close
	GlowUI.On = function(n) return n == "Tilt3D" end
	req(ui.Theme).ReducedMotion = function() return false end
	for _, v in { { 1366, 768 }, { 976, 596 }, { 1024, 768 }, { 2560, 1080 }, { 844, 390, true }, { 667, 375, true } } do
		local finger = v[3] == true
		view = { size = V2.new(v[1], v[2]), left = 0, right = 0, bar = 100, barBottom = 36 }
		camera.ViewportSize = view.size
		input.TouchEnabled, input.MouseEnabled, input.at = finger, not finger, V2.new(view.size.X, view.size.Y / 2)
		local modal = modalOf("T")
		local holder = roblox.Instance.new("Frame")
		holder.Parent = modal.gui
		local t = Tilt.Attach(modal, holder, function() end)
		say(next(steps) == nil, "tilt: a loop runs with no window open")
		clockStep = 0
		t.start(true)
		local n = 0
		for _ in steps do n += 1 end
		say(n == 1, "tilt: " .. n .. " loops for one window")
		say(attributes.MenuTilted == true, "tilt: the top row is not told")
		local function run(seconds) for _ = 1, math.floor(seconds * 60) do clock += 1 / 60 for _, fn in steps do fn(1 / 60) end end end
		local function heightAt(side) -- the plate's height on the screen at its left (-1) or right (1) edge, 1 = the whole screen
			local face
			for _, c in cameraKids() do if c.Name == "MenuPlate" then face = c end end
			local out = {}
			for _, up in { 1, -1 } do
				-- (the front face, seen from the camera: its own right is our left)
				local p = camera.CFrame:PointToObjectSpace(face.CFrame:PointToWorldSpace(roblox.Vector3.new(-side * face.Size.X / 2, up * face.Size.Y / 2, -face.Size.Z / 2)))
				table.insert(out, p.Y / -p.Z / tan)
				say(p.Z < 0, "tilt: the plate is behind the camera")
			end
			return (out[1] - out[2]) / 2
		end
		run(0.2)
		local mid = heightAt(1)
		run(2)
		if finger then
			say(math.abs(heightAt(1) - 1) < 0.004 and math.abs(heightAt(-1) - 1) < 0.004, "tilt: a phone at rest is not flat and full size")
			local press = { UserInputType = roblox.Enum.UserInputType.Touch, Position = roblox.Vector3.new(view.size.X - 4, view.size.Y / 2, 0) }
			input.InputBegan.fire(press)
			run(0.3)
			say(math.abs(heightAt(1) - heightAt(-1)) < 0.004, "tilt: it leans while the finger is down, so a tap becomes a drag")
			input.InputEnded.fire(press)
			run(0.3)
			print(string.format("tilt phone: opening at 0.2 s %.2f, touch on the right: left side %.3f, right side %.3f", mid, heightAt(-1), heightAt(1)))
			say(heightAt(1) > heightAt(-1) and heightAt(-1) > 0.85, "tilt: the far side of a phone does not sink, or too much")
			run(1.5)
			say(math.abs(heightAt(1) - heightAt(-1)) < 0.004, "tilt: it stays leaning after a touch")
			input.InputBegan.fire(press)
			input.InputChanged.fire({ UserInputType = roblox.Enum.UserInputType.Touch, Position = roblox.Vector3.new(view.size.X - 4, view.size.Y / 2 - 45, 0) })
			run(0.3)
			input.InputEnded.fire(press)
			run(0.3)
			say(math.abs(heightAt(1) - heightAt(-1)) < 0.004, "tilt: it leans while scrolling")
		else
			print(string.format("tilt mouse: opening at 0.2 s %.2f, mouse on the right: left side %.3f, right side %.3f", mid, heightAt(-1), heightAt(1)))
			say(heightAt(1) > heightAt(-1) and heightAt(1) <= 1.021, "tilt: the far side does not sink")
			-- the point under the mouse stays under it, and the window's corners stay on the screen
			local off, out = 0, 0
			for _, m in { V2.new(0.95, -0.92), V2.new(-0.95, -0.92), V2.new(0.95, 0.95), V2.new(-0.95, 0.95), V2.new(0.5, 0), V2.new(0, 0.7) } do
				input.at = V2.new((m.X + 1) / 2 * view.size.X, (m.Y + 1) / 2 * view.size.Y)
				run(2)
				local face
				for _, c in cameraKids() do if c.Name == "MenuPlate" then face = c end end
				local function seen(x, y)
					local p = camera.CFrame:PointToObjectSpace(face.CFrame:PointToWorldSpace(roblox.Vector3.new(-x * face.Size.X / 2, -y * face.Size.Y / 2, -face.Size.Z / 2)))
					return p.X / -p.Z / (tan * view.size.X / view.size.Y), -p.Y / -p.Z / tan
				end
				local px, py = seen(m.X, m.Y)
				off = math.max(off, math.abs(px - m.X), math.abs(py - m.Y))
				for _, cx in { -1, 1 } do for _, cy in { -1, 1 } do
					local x, y = seen(cx * 0.94, cy * 0.94) -- (no window draws nearer the edge)
					out = math.max(out, math.abs(x), math.abs(y))
				end end
			end
			print(string.format("tilt mouse: a button moves %.4f of the half screen from the mouse, the furthest corner %.3f", off, out))
			say(off < 0.01, "tilt: a button slides away from the mouse")
			say(out <= 1.005, "tilt: a corner leaves the screen " .. out)
			input.at = view.size / 2
			run(2)
			say(math.abs(heightAt(1) - 1) < 0.004, "tilt: not flat with the mouse in the middle")
		end
		t.stop(true)
		say(holder.Parent == modal.gui and attributes.MenuTilted == nil, "tilt: the window is not put back")
		run(0.4)
		say(next(steps) == nil and #cameraKids() == 0, "tilt: a loop or a plate is left after closing")
		say(#input.InputBegan.list == 0 and #input.InputChanged.list == 0 and #input.InputEnded.list == 0, "tilt: it still listens after closing")
	end
	-- one tilted window opens from another: the first one's end must not bring the top row back
	local a, b = modalOf("A"), modalOf("B")
	local ha, hb = roblox.Instance.new("Frame"), roblox.Instance.new("Frame")
	ha.Parent, hb.Parent = a.gui, b.gui
	local ta, tb = Tilt.Attach(a, ha, function() end), Tilt.Attach(b, hb, function() hear("b shut") end)
	ta.start(true)
	tb.start(true)
	ta.stop(true)
	say(attributes.MenuTilted == true, "tilt: the top row comes back over the second window")
	tb.stop(true)
	say(attributes.MenuTilted == nil, "tilt: the top row stays away")
	-- closed and opened again at once: the shrinking old one may not close the new one
	local old = playerGui:GetChildren()
	tb.start(true)
	heard = {}
	for _, g in old do signalOf(g:FindFirstChild("Shade"), "Activated").fire() end
	say(#heard == 0, "tilt: the closing window closes the new one")
	tb.stop()
	ta.stop()
	for _ = 1, 60 do clock += 1 / 60 for _, fn in steps do fn(1 / 60) end end
	say(next(steps) == nil, "tilt: a loop is left after two windows")
	-- a window Coach Dex still has to show opens flat, on that page only; seen or tips off = it tilts
	local c = modalOf("TourGui")
	local hc = roblox.Instance.new("Frame")
	hc.Parent = c.gui
	local tc = Tilt.Attach(c, hc, function() end)
	tc.start(true, "One")
	say(tc.active(), "tilt: flat on a page with no tour")
	tc.start(false, "Two")
	say(not tc.active() and hc.Parent == c.gui, "tilt: the tour's page hangs in 3D")
	tc.start(false, "One")
	say(not tc.active(), "tilt: it starts to tilt halfway")
	tc.stop(true)
	saved.guides.seen["Tour:TourA"] = true
	tc.start(true, "Two")
	say(tc.active(), "tilt: flat after the tour was seen")
	tc.stop()
	saved.tutorial = true
	tc.start(true, "Two")
	say(not tc.active(), "tilt: 3D in the tutorial")
	saved.tutorial = nil
	say(next(steps) == nil and attributes.MenuTilted == nil, "tilt: something is left after the tours")
	req(ui.Theme).ReducedMotion = function() return true end
	say(not Tilt.Wanted(), "tilt: Reduced Motion")
end
-------------------------------------------------------------- the page of a limited set (switch IconLimited)
if SKIN then
	GlowUI.On = function(n) return GlowUI.Switch[n] == true end -- (the tilt test above left its own)
	clockStep = 2
	node("Auras", cfg, { Perks = { NorthStar = { exp = 1, showPrize = 0.5, progress = 0.3 } }, NorthStar = { coins = 2, starlight = { exp = 0.1 } } })
	local List = { { key = "NorthStar", aura = "NorthStar", name = "North Star", kind = "Aura", page = { name = "Dragon", title = { 330, 250, 380 }, snow = true } },
		{ key = "Fists", name = "North Star Gauntlets", kind = "Gauntlets", page = { name = "Fists", snow = true } }, { key = "Pack", name = "North Star Pack", kind = "Pack", includes = { "NorthStar", "Fists" } } }
	local Limiteds = { List = List, ByKey = {}, NewSalesCosmetic = {}, Perks = { Fists = { maxStamina = 0.5, autoRep = 0.35, boostTime = 0.5 } } }
	for _, i in List do Limiteds.ByKey[i.key] = i end
	function Limiteds.PartsOf(i) if not i.includes then return { i } end local o = {} for _, k in i.includes do table.insert(o, Limiteds.ByKey[k]) end return o end
	node("Limiteds", cfg, Limiteds)
	node("Limited", menus, nil, MODULES .. "/IconMenus/Limited.luau")
	local shows, liveNow = {}, 0
	node("LimitedLive", ui, { Show = function(frame, parts)
		liveNow += 1
		local names = {} for _, p in parts do table.insert(names, p.key) end table.insert(shows, table.concat(names, "+"))
		local body = roblox.Instance.new("Frame") body.Name, body.Size, body.BackgroundColor3, body.ZIndex, body.Parent = "Body", roblox.UDim2.fromScale(1, 1), roblox.Color3.fromHex("#6B5648"), 3, frame
		body.BackgroundTransparency = 0.6
		return { Destroy = function() liveNow -= 1 end } end })
	ui.FindFirstChild = function(self, k) return rawget(self, k) end
	local st
	local function fresh() st = { state = { NorthStar = "on", Fists = "on", Pack = "on" }, left = { NorthStar = 100, Fists = 87, Pack = 87 }, sec = 2 * 86400 + 9 * 3600 + 50, own = {}, price = { NorthStar = 799, Fists = 799, Pack = 1299 } } end
	fresh()
	local art = { NorthStar = "aura", Fists = "gauntlets", Pack = "pack" }
	local page = req(menus.Limited).Start({ items = function() return List end, state = function(i) return st.state[i.key], st.left[i.key] end, left = function() return st.sec end, serial = function(i) return st.own[i.key] end,
		live = function(i) return st.price[i.key] end, saving = function() local p = st.price if not (p.Pack and p.NorthStar and p.Fists) then return nil end local s = p.NorthStar + p.Fists - p.Pack return if s > 0 then s else nil end,
		art = function(i) return "rbxassetid://own_ns_xmas_" .. art[i.key] end, buy = function(i) hear("buy " .. i.key) end })
	local modal = page.modal
	local function find(name) return modal.gui:FindFirstChild(name, true) end
	local function says(name) local all = {} local c = find(name) if c then if c:IsA("TextLabel") then table.insert(all, c.Text) end for _, d in c:GetDescendants() do if d:IsA("TextLabel") and d.Name ~= "Deep" then table.insert(all, d.Text) end end end return table.concat(all, "|") end
	local function sorted(t) local l = t:split("|") table.sort(l) return table.concat(l, "|") end -- (Lune lists them in its own order)
	local function is(name, want) say(sorted(says(name)) == sorted(want), "limited: " .. name .. " says '" .. says(name) .. "', not '" .. want .. "'") end
	local function open(key) modal.close() page.open(key) end
	local function tap(b) heard = {} signalOf(b, "Activated").fire() return table.concat(heard, ",") end
	open("NorthStar")
	is("Time", "Gone in 2d 9h") is("Left", "100 left") is("Title", "North Star")
	is("Perk1", "+100% EXP|every rep") is("Perk2", "2x Coins|always") is("Perk3", "+30%|faster spurts") is("Perk4", "+50%|show prizes") is("Perk5", "+10% EXP|with friends")
	is("NorthStar", "Dragon|Aura|799") is("Fists", "Fists|Gloves|799") is("Pack", "Both|Save 299|1,299")
	say(shows[#shows] == "NorthStar" and liveNow == 1, "limited: wrong body " .. tostring(shows[#shows]))
	shoot("limited_dragon", modal)
	open("NorthStar") tap(find("Fists")) is("Perk1", "+50%|more stamina") is("Left", "87 left") say(shows[#shows] == "Fists" and liveNow == 1, "limited: the fists are not on the body") say(find("Perk5") == nil, "limited: too many perks")
	local n = #shows st.price.Fists = 649 page.paint() is("Fists", "Fists|Gloves|649") is("Pack", "Both|Save 149|1,299") say(#shows == n, "limited: a new price puts the body on again")
	st.price.Fists = nil page.paint() is("Fists", "Fists|Gloves|See price") is("Pack", "Both|Dragon + Fists|1,299") say(tap(find("Fists"):FindFirstChild("Buy", true)) == "buy Fists", "limited: cannot buy without a known price")
	fresh() st.price = {} open("Fists") shoot("limited_noprice", modal)
	fresh() open("Pack") say(shows[#shows] == "NorthStar+Fists", "limited: both are not on the body") is("Perk8", "+50% Boosts") say(find("Perk9") == nil, "limited: more than eight perks")
	shoot("limited_both", modal)
	for key in art do open(key) say(tap(find(key):FindFirstChild("Buy", true)) == "buy " .. key, "limited: buying " .. key .. " gave " .. table.concat(heard, ",")) end
	-- sold out, over, not told yet, owned
	fresh() st.state.Fists, st.left.Fists, st.state.Pack, st.left.Pack = "soldout", 0, "soldout", 0 open("NorthStar") is("Fists", "Fists|Gloves|Sold out") is("Pack", "Both|Dragon + Fists|Sold out") say(#signalOf(find("Fists"):FindFirstChild("Buy", true), "Activated").list == 0, "limited: sells what is sold out")
	shoot("limited_soldout", modal)
	fresh() st.state = {} open("NorthStar") is("NorthStar", "Dragon|Aura|Loading")
	fresh() st.sec = -5 open("NorthStar") is("NorthStar", "Dragon|Aura|Over") is("Time", "Over") is("Left", "")
	fresh() st.sec = 3700 open("NorthStar") is("Time", "Gone in 1h 1m") st.sec = 30 page.paint() is("Time", "Gone in 1 min")
	fresh() open("Pack") st.own.NorthStar = 12 page.paint() is("NorthStar", "Dragon|Your number: 12|Yours!") say(find("Pack") == nil, "limited: sells the pack to someone who has half of it") is("Perk1", "+50%|more stamina")
	shoot("limited_half", modal)
	st.own.Fists = 3 page.paint() is("Fists", "Fists|Your number: 3|Yours!") shoot("limited_owned", modal)
	Limiteds.NewSalesCosmetic.NorthStar = true open("NorthStar") is("Perk1", "Glow|on every rep") say(find("Perk2") == nil, "limited: promises perks the item does not have") Limiteds.NewSalesCosmetic = {}
	-- no character: the item's picture stands in, and the window stays whole
	local keep = ui.LimitedLive ui.LimitedLive = nil fresh() open("NorthStar") say(find("Hero"):FindFirstChild("Picture") ~= nil and says("Hero") == "", "limited: an empty frame without a character") ui.LimitedLive = keep
	fresh() open("NorthStar") tapAll("limited", modal, { Close = "closed" }, function() fresh() end)
	modal.close() say(liveNow == 0, "limited: the body stays after closing")
	print("limited page: checked")
end
-------------------------------------------------------------- the one road (switch IconRoad): the live stops of v4937 (test/road_stops.txt: id | n | kind | height | items) and pretend stars
if SKIN then
	GlowUI.On = function(n) return GlowUI.Switch[n] == true end
	clockStep = 2
	local Stops = {}
	for line in fs.readFile("road_stops.txt"):gmatch("[^\r\n]+") do
		local p = line:split(" | ")
		local stop = { id = p[1], n = tonumber(p[2]), kind = p[3], height = p[4], items = {} }
		for _, it in (p[5] or ""):split("; ") do local k, t = it:match("^(.-)=(.+)$") if k then table.insert(stop.items, { id = k, text = t }) end end
		table.insert(Stops, stop)
	end
	node("Progression", cfg, { Stops = function() return Stops end, HeightText = function(s) return s.height end })
	local R = { [2] = { "Silver star tag", "Silver Star aura", "Growth Spurts claim themselves" }, [3] = { "Hall of Fame trainer agency" }, [5] = { "Gold star tag", "Gold Star aura", "LEGEND over your head" } }
	local H = { TrackLength = 30 }
	function H.StarsOf(d) return d.fame and d.fame.stars or 0 end
	function H.Qualified(d) return d.growthSpurts >= 25 end
	function H.CanEnter(d) return H.Qualified(d) and H.StarsOf(d) == 0 end
	function H.Perks(n) return { exp = if n == 0 then 0 else 1 + 0.1 * (n - 1), coins = if n >= 5 then 0.2 elseif n >= 3 then 0.1 else 0 } end
	function H.TrackRow(n) local l = {} for _, t in R[n] or {} do table.insert(l, { text = t }) end return { rewards = l } end
	function H.TrainProgress() return 0.42, {} end
	node("HallOfFame", cfg, H)
	node("Road", menus, nil, MODULES .. "/IconMenus/Road.luau")
	local data, share
	local page = req(menus.Road).Start({ data = function() return data end, share = function() return share end, train = function() hear("train") end, hall = function() hear("hall") end })
	local modal = page.modal
	local function find(name) return modal.gui:FindFirstChild(name, true) end
	local function words(root) local all = {} for _, d in root:GetDescendants() do if d:IsA("TextLabel") and d.Name ~= "Deep" then table.insert(all, d.Text) end end table.sort(all) return table.concat(all, "|") end
	local function state(name) local c = find(name) local s = c and c:FindFirstChild("State", true) return if s then s.Text elseif c and c:FindFirstChild("Lock", true) then "lock" else "none" end
	local function is(name, want) say(state(name) == want, "road: " .. name .. " says " .. state(name) .. ", not " .. want) end
	local function show(name, d, s, stars) data, share = d, s
		for size, v in SIZES do view = { size = V2.new(v[1], v[2]), left = v[3], right = v[4], bar = v[5], barBottom = v[6] } modal.close() page.open(stars)
			fs.writeFile(out .. "/road_" .. name .. "_" .. size .. ".json", serde.encode("json", { w = v[1], h = v[2], old = false, items = boxes(modal.gui) })) end end
	local function tap(b) heard = {} signalOf(b, "Activated").fire() return table.concat(heard, ",") end
	show("start", { growthSpurts = 0 }, 0.12) is("Start", "You!") is("Spurt1", "12%")
	show("ten", { growthSpurts = 10 }, 0.67) is("Spurt9", "Reached") is("Spurt10", "You!") is("Spurt11", "67%") is("Spurt12", "lock")
	say(tap(find("Main")):find("closed,train") ~= nil, "road: TRAIN gives " .. table.concat(heard, ","))
	page.open(false) say(tap(find("Spurt12")) == "", "road: a tap on a stop does something else") say(find("What").Text == "Spurt 12" and find("Main") == nil, "road: a tap does not show Spurt 12") say(find("Gives").Text:find("Granite") ~= nil, "road: Spurt 12 gives " .. find("Gives").Text)
	show("ready", { growthSpurts = 10 }, 1) is("Spurt11", "Ready!")
	-- nobody without a star sees the Hall, a star or the Star Track before the last spurt
	for n = 0, 24 do data, share = { growthSpurts = n }, 0.5
		local list = req(menus.Road).List(data) say(#list == 26, "road: " .. #list .. " stops at spurt " .. n)
		for _, one in list do say(not one.star and not (one.name .. one.line .. one.says):find("[Ss]tar ") and not (one.name .. one.says):find("Hall"), "road: at spurt " .. n .. ": " .. one.name .. " / " .. one.says) end end
	local list, at = req(menus.Road).List({ growthSpurts = 25 }) say(list[27].hall and list[26].spurt == 25 and at == 26, "road: the Hall is not right after Spurt 25")
	show("hall", { growthSpurts = 25 }, 0) is("Spurt25", "You!") is("HallOfFame", "Ready!") is("Star2", "lock") say(tap(find("Main")):find("closed,hall") ~= nil, "road: GO gives " .. table.concat(heard, ","))
	show("star4", { growthSpurts = 25, fame = { stars = 4, legend = true } }, 0) is("Star3", "Reached") is("Star4", "You!") is("Star5", "42%")
	show("oldstars", { growthSpurts = 8, fame = { stars = 1 } }, 0.3, true) is("HallOfFame", "You!") is("Star2", "Next")
	show("many", { growthSpurts = 25, fame = { stars = 41, legend = true } }, 0) is("Star41", "You!") is("Star42", "42%")
	local n = 0 for _, d in modal.gui:GetDescendants() do n += 1 end say(n < 700, "road: " .. n .. " pieces at once")
	modal.close() print("road: checked")
end
-------------------------------------------------------------- the new Shop pages (switch IconShopPages): lune run draw.luau <..> <..> <..> skin "" <folder from apply_pages.luau + the real configs>
if process.args[6] then
	local new = process.args[6]
	for _, n in { "Monetization", "Trainers", "Products", "Boosts", "Genetics", "SetPay" } do node(n, cfg, nil, new .. "/" .. n .. ".luau") end
	node("Alters", cfg, { Variants = {} })
	node("Limiteds", cfg, { List = {} })
	node("ArtIds", cfg, { Serums = {} })
	node("Muscles", cfg, setmetatable({ ById = {}, List = {}, Groups = {} }, { __index = function() return {} end }))
	node("ShopPages", menus, nil, MODULES .. "/IconMenus/ShopPages.luau")
	local store2 = node("GlowStorePages", ui, nil, new .. "/GlowStore.luau")
	services.RunService.IsClient = function() return false end
	services.RunService.IsServer = function() return false end
	local Money, Train = req(cfg.Monetization), req(cfg.Trainers)
	say(Money.Effects.PumpedGains == 1.15, "pages: not the real config")
	GlowUI.On = function(n) return GlowUI.Switch[n] == true end -- (the tilt test above left its own)
	clockStep = 2
	GlowUI.Switch.IconShopPages = true
	local real = { VIP = 299, DoubleGains = 249, AutoLift = 249, DoubleCoins = 149, Pumped = 39, EndlessStamina = 49, LiftBoost2x = 15, Supp_ElitePreWorkout_1 = 19, ExtraTrainer = 99, ExtraTrainer2 = 149, ServerBoost = 99, DnaToken = 99, DnaTokenPack = 249, DnaTokenPack10 = 699,
		CoinsMedium = 99, CoinsLarge = 249, CoinsHuge = 699, StarterPack = 99, PremiumPack = 249, AutoGainsPack = 349, VipCoinsPack = 329 }
	local TAB = { VIP = "Passes", DoubleGains = "Passes", AutoLift = "Passes", DoubleCoins = "Passes", Pumped = "Passes", StarterPack = "Bundles", PremiumPack = "Bundles", AutoGainsPack = "Bundles", VipCoinsPack = "Bundles" }
	local items, byKey = {}, {}
	for key in real do
		local item = Money.PassByKey[key] or Money.ProductByKey[key]
		say(item ~= nil, "pages: the config has no " .. key)
		local e = { item = item, isPass = Money.PassByKey[key] ~= nil, tab = TAB[key] or "Boosts" }
		table.insert(items, e)
		byKey[key] = e
	end
	for _, link in { "AuraRollsLink", "SuppLink" } do local e = { item = { key = link, name = link, text = "" }, isLink = true, tab = "Boosts" } table.insert(items, e) byKey[link] = e end
	table.sort(items, function(a, b) return a.item.key < b.item.key end)
	local st, modal, tab, picked, store
	local function fresh() st = { seen = {}, own = {}, gone = { PremiumPack = true }, price = table.clone(real), spurts = 2, slots = 1 } tab, picked = "Passes", nil end
	fresh()
	modal = modalOf("StorePages")
	local ctx
	ctx = { icons = req(menus.Shop), modal = modal, items = items, tabs = { { id = "Passes", text = "Passes" }, { id = "Auras", text = "Auras" }, { id = "Boosts", text = "Boosts" }, { id = "Bundles", text = "Bundles" } },
		hasTab = { Passes = true, Auras = false, Boosts = true, Bundles = true }, feature = {}, sell = {}, tab = function() return tab end, pickTab = function(id) tab, picked = id, nil hear("tab " .. id) store.refresh() end,
		picked = function() return picked end, pick = function(e) picked = e hear("page " .. (if e then e.item.key else "none")) store.refresh() end, click = function() end, buy = function(e) hear("buy " .. e.item.key) end,
		order = function(e) return table.find(items, e) end, soldOut = function(e) return st.gone[e.item.key] == true end, owned = function(e) return st.own[e.item.key] == true end, price = function() say(false, "pages: a typed price was asked for") return 1 end,
		text = function(e) return e.item.text or "" end, color = function() return roblox.Color3.fromHex("#FFC23D") end, art = function(i) i.Image = "rbxassetid://art" end, limited = function() return nil end, auraBonus = function() return "" end,
		coinsOf = function(i) return Money.PackCoins(i, st.spurts, 0) end, packCoins = function(k) return if k == "PremiumPack" then Money.PremiumCoins(0) else Money.StarterCoins(st.spurts, 0) end, bestCoins = function() return nil end, serverBoost = function() return "2x for all" end,
		full = function(e) return st.full == e.item.key end, passesKnown = function() return st.unknown ~= true end, coins = function() return "1,251,300" end, coinPrice = function() return nil end, owners = function() return nil end, firstBuy = function() return nil end,
		gift = function() return nil end, tryOn = function() end, coinBuy = function() end, skinPerk = function() return nil end,
		entry = function(k) return byKey[k] end, live = function(e) return st.price[e.item.key] end, focus = function() return st.focus end, unfocus = function() st.focus = nil end, spurts = function() return st.spurts end, slots = function() return st.slots end,
		rarity = function(r) return roblox.Color3.fromHex(({ Common = "#D5DAE3", Uncommon = "#7DE38C", Rare = "#6FB8FF", Epic = "#C98BFF", Legendary = "#FFC94A", Mythic = "#FF7A9C", Secret = "#FFFFFF" })[r] or "#FFFFFF") end,
		offer = function(what, key, place) if what == "shown" then st.seen[key .. " " .. place] = true else hear(what .. " " .. key .. " " .. place) end end }
	store = req(store2).Attach(ctx)
	local function open(t, p) modal.close() tab, picked = t, p modal.open() end
	local function find(name) return modal.gui:FindFirstChild(name, true) end
	local function says(name) local all = {} local c = find(name) if c then for _, d in c:GetDescendants() do if d:IsA("TextLabel") and d.Name ~= "Deep" then table.insert(all, d.Text) end end end return table.concat(all, "|") end
	local function has(name, text, what) local s = says(name) say(s:find(text, 1, true) ~= nil, "pages: " .. what .. ": " .. name .. " says '" .. s .. "'") end
	local function hasnt(name, text, what) say(says(name):find(text, 1, true) == nil, "pages: " .. what .. ": " .. name .. " says '" .. says(name) .. "'") end
	local function buyOf(name) local c = find(name) return c and c:FindFirstChild("Buy", true) end
	local function tap(b) heard = {} signalOf(b, "Activated").fire() return table.concat(heard, ",") end

	-- BEST
	shoot("pages_best", modal)
	for key, line in { DoubleGains = "+10 > +20", AutoLift = "Lifts for you", DoubleCoins = "100 > 200", Pumped = "+15% EXP" } do
		open("Passes") has(key, line, "result") has(key, "Yours forever", "forever") has(key, tostring(real[key]), "price")
		say(tap(buyOf(key)) == "buy " .. key .. " ShopBest,buy " .. key, "pages: buying " .. key .. " gave " .. table.concat(heard, ","))
		open("Passes") say(tap(find(key)) == "card " .. key .. " ShopBest,page " .. key, "pages: tapping " .. key .. " gave " .. table.concat(heard, ","))
		say(tap(find("Buy")):find("buy " .. key .. " ShopPage", 1, true) ~= nil, "pages: buying on the page gave " .. table.concat(heard, ","))
	end
	open("Passes") has("VIP", "+25%", "perks") has("VIP", "+10%", "perks") has("VIP", "VIP Gym", "perks") has("VIP", "299", "price")
	open("Passes", byKey.AutoLift) local half = false for _, d in modal.gui:GetDescendants() do if d:IsA("TextLabel") and d.Text == "Auto reps earn half the set pay" then half = true end end
	say(half, "pages: Auto Rep hides the half pay") shoot("pages_autorep", modal)
	st.price.Pumped = nil open("Passes") has("Pumped", "Buy", "no live price") hasnt("Pumped", "39", "a typed price")
	fresh() st.own = { VIP = true, DoubleCoins = true, AutoGainsPack = true } open("Passes")
	for _, key in { "VIP", "DoubleCoins" } do say(buyOf(key) == nil, "pages: sells an owned " .. key) has(key, "Owned", "owned") say(not tap(find(key)):find("card "), "pages: an owned item is reported") open("Passes") end
	shoot("pages_best_owned", modal)
	-- BOOSTS
	fresh() open("Boosts") shoot("pages_boosts", modal)
	has("EndlessStamina", "15 min", "time") has("LiftBoost2x", "+10 > +20", "result") has("Supp_ElitePreWorkout_1", "+30% speed", "result") has("ExtraTrainer", "Free at Spurt 4", "trainer") has("ServerBoost", "2x for all", "result") has("DnaToken", "1 gene roll", "result")
	st.spurts = 5 open("Boosts") has("ExtraTrainer", "Free at Spurt 8", "trainer") st.spurts = 20 open("Boosts") hasnt("ExtraTrainer", "Free", "trainer after the last free one")
	st.own.ExtraTrainer = true open("Boosts") has("ExtraTrainer2", "149", "the next slot") say(find("ExtraTrainer") == nil, "pages: two trainer cards")
	st.own.ExtraTrainer2 = true open("Boosts") has("TrainerOwned", "Owned", "both slots") say(buyOf("TrainerOwned") == nil, "pages: sells an owned trainer slot")
	fresh() st.slots = Train.MaxSlots open("Boosts") has("TrainerOwned", "Owned", "every slot open")
	shoot("pages_boosts_owned", modal)
	fresh() open("Boosts") say(tap(find("Chances")) == "", "pages: Chances buys or opens an item: " .. table.concat(heard, ","))
	say(find("ChancesCard") ~= nil, "pages: no chances") shoot("pages_chances_closed", modal)
	fresh() open("Boosts") tap(find("Chances"))
	for size, v in SIZES do view = { size = V2.new(v[1], v[2]), left = v[3], right = v[4], bar = v[5], barBottom = v[6] } store.refresh() fs.writeFile(out .. "/pages_chances_" .. size .. ".json", serde.encode("json", { w = v[1], h = v[2], old = modal.root.Visible, items = boxes(modal.gui) })) end
	local Gen = req(cfg.Genetics)
	for _, list in { Gen.Genes, Gen.Heights, Gen.Bodies } do local sum = 0 for _, g in list do sum += g.chance has("ChancesCard", g.name, "chances") end say(math.abs(sum - 100) < 0.05, "pages: the chances add up to " .. sum) end
	say(tap(find("ChancesCard"):FindFirstChild("Buy", true)):find("buy DnaToken", 1, true) ~= nil, "pages: chances page buys " .. table.concat(heard, ","))
	tap(find("Back")) say(find("ChancesCard") == nil and find("DnaToken") ~= nil, "pages: Back from the chances")
	for _, k in { "DnaToken", "DnaTokenPack", "DnaTokenPack10", "CoinsMedium", "CoinsLarge", "CoinsHuge", "StarterPack", "PremiumPack", "AuraRollsLink", "ServerBoost" } do if not Money.Allowed or true then st.gone[k] = k:find("Dna") ~= nil or k:find("Aura") ~= nil end end
	open("Boosts") say(find("DnaToken") == nil and find("Chances") == nil, "pages: DNA shown where it is restricted") shoot("pages_boosts_restricted", modal)
	fresh() st.full = "LiftBoost2x" open("Boosts") has("LiftBoost2x", "Full", "full boost")
	fresh() st.focus = "Coins" open("Boosts") say(st.focus == nil, "pages: the coins jump stays on")
	fresh() open("Boosts") say(st.seen["ServerBoost ShopBoosts"] and not st.seen["CoinsHuge ShopBoosts"], "pages: a card under the edge counts as seen, or a visible one does not")
	st.gone.ExtraTrainer = true open("Boosts") say(find("ExtraTrainer") == nil, "pages: a switched-off trainer slot is sold")
	-- PACKS
	fresh() open("Bundles") shoot("pages_packs", modal)
	has("StarterPack", "10K", "contents") has("StarterPack", "x3", "contents") has("StarterPack", "30 min", "contents") has("StarterPack", "One time only", "once")
	say(find("StarterPack"):FindFirstChild("Plus", true).ZIndex > find("Inside3").ZIndex, "pages: the + between the tiles is under a tile")
	has("AutoGainsPack", "Apart: 498", "sum") has("VipCoinsPack", "Apart: 448", "sum") has("AutoGainsPack", "349", "price")
	st.price.AutoLift = nil open("Bundles") hasnt("AutoGainsPack", "Apart", "a part that cannot be bought") has("VipCoinsPack", "Apart: 448", "the other sum")
	fresh() st.gone.AutoLift = true open("Bundles") hasnt("AutoGainsPack", "Apart", "a part that is switched off")
	fresh() st.price.AutoLift = 60 st.price.DoubleGains = 60 open("Bundles") hasnt("AutoGainsPack", "Apart", "a bundle that saves nothing")
	fresh() st.gone.AutoGainsPack = true open("Bundles") say(find("AutoGainsPack") == nil, "pages: a bundle although a part is owned") shoot("pages_packs_one", modal)
	fresh() st.gone.StarterPack, st.gone.PremiumPack = true, nil open("Bundles") shoot("pages_packs_premium", modal)
	fresh() st.gone.StarterPack = true open("Bundles") shoot("pages_packs_noslab", modal)
	-- every button is alive
	fresh() open("Passes") tapAll("pages_best", modal, { Pumped = "page Pumped" }, function() fresh() end)
	open("Boosts") tapAll("pages_boosts", modal, { ServerBoost = "page ServerBoost" }, function() fresh() tab = "Boosts" end)
	fresh() open("Bundles") tapAll("pages_packs", modal, { StarterPack = "page StarterPack" }, function() fresh() tab = "Bundles" end)
	GlowUI.Switch.IconShopPages = false
	modal.close()
	print("shop pages: checked")
end
do local g = {} for n, id in GlowUI.Art do g[id] = n end fs.writeFile(out .. "/glow.json", serde.encode("json", g)) end
print(if fails == 0 then "PASS" else fails .. " FAILED")
