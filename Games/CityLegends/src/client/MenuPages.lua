--[[
	MenuPages (client): the pages of the Myanmar City main menu in the approved look (owner, 24 Dec 2026, "Ok good"; vault
	"City Legends/2026-12-24 Pack tricks GUI - drawings.md"). MainMenu opens and closes them and gives them `M` (its own
	helpers); every page is built when it is opened and destroyed when it is closed, so a closed menu costs nothing.

	  front        the logo, DRIVE / CARS / JOBS / HOUSES / SHOP, Map / Goals / Settings / More, money + level, your car
	  more         what used to be small buttons on the driving screen: dealer, rewards, daily streak, chauffeur, leaderboard,
	               photo mode, number plates, put the car away
	  jobs         every job from anywhere (19 Nov, owner: "like in roblox southwest florida"): rank, pay, TAKE JOB / QUIT,
	               its vehicle. The server decides (server/Jobs.lua); JobsClient gives the state and the calls
	  houses       your house, the blueprints, the house settings, Legends Realty
	  leaderboard  the J key's board
	  claim        the pick of 3: the Starter Pack's car, and firstCar: a new player's first car (one tap, no numbers)
	  language     မြန်မာ / English: the first thing after the loading screen, once (25 Dec)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Cars = require(Shared:WaitForChild("Cars"))
local Strings = require(Shared:WaitForChild("Strings"))
local CarStats = require(Shared:WaitForChild("CarStats"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local Items = require(script.Parent:WaitForChild("ShopItems"))

local MenuPages = {}
local player = Players.LocalPlayer
local PHONE = Pack.phone
local new, text = Pack.new, Pack.text
local LEFT, RIGHT, TOP = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right, Enum.TextYAlignment.Top

-- (plain values and small headings; gold is only for money, legendary and crates)
local SOFT = Color3.fromRGB(196, 201, 207)

local function q(pc: number, ph: number): number
	return if PHONE then ph else pc
end

local function module(name: string): any
	local ok, mod = pcall(function()
		return require(script.Parent:WaitForChild(name, 2) :: any) :: any
	end)
	return if ok then mod else nil
end

-- the class letter, its number and colour of a car as you own it
local function classOf(id: string): (string, number, Color3?)
	local info = if UI.carInfo then UI.carInfo(id) else nil
	local letter, _, pi = CarStats.classOf(id, info and info.parts)
	return letter, pi, Config.CarClasses.Colors[letter]
end

-- a line of outlined words inside a card, from its top left
local function line(parent: any, words: string, y: number, size: number, color: Color3?, props: { [string]: any }?): any
	local t = text(words, size, size * (if size < 15 then 0.27 else 0.22), {
		TextColor3 = color or Pack.WHITE,
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(q(20, 10), y),
		Size = UDim2.new(1, -q(40, 20), 0, math.floor(size * 1.3)),
		ZIndex = 4,
		Parent = parent,
	})
	for k, v in props or {} do
		t[k] = v
	end
	return t
end

-- the button drawn on a card (a picture: the whole card is what you press). Returns it and set(words, style)
local function plate(parent: any, props: { [string]: any }, size: number): (any, (string, string) -> ())
	local b = Pack.piece("gold", nil, { Name = "Plate", ZIndex = 4 })
	local word = text("", size, 0, { ZIndex = 5, Parent = b })
	for k, v in props do
		b[k] = v
	end
	b.Parent = parent
	local shown = ""
	return b,
		function(words: string, style: string)
			if words .. style == shown then
				return
			end
			shown = words .. style
			Pack.paint(b, style)
			word.Text = words
			word.TextColor3 = Pack.WHITE
		end
end

-- cards in rows: the place of card i (1 ...)
local function cell(i: number, cols: number, rows: number, gap: number): { [string]: any }
	local c, r = (i - 1) % cols, (i - 1) // cols
	return {
		Position = UDim2.new(c / cols, c * gap / cols, r / rows, r * gap / rows),
		Size = UDim2.new(1 / cols, -(cols - 1) * gap / cols, 1 / rows, -(rows - 1) * gap / rows),
	}
end

local BAR_PHOTO: { [string]: string } = { CARS = "menu_garage", JOBS = "job_taxi", HOUSES = "menu_house", SHOP = "cash3" }
---------------------------------------------------------------------
-- The front page. Returns its frame and the first thing to select (DRIVE)
---------------------------------------------------------------------
function MenuPages.front(M: any, root: Instance): (any, any)
	-- (owner, 24 Dec: "the main menu should have 3d effect too": the page stands on the turning glass, like the windows)
	local stage = Pack.stage(root, nil, true)
	local front = new("Frame", { Name = "Front", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = stage })
	front.Destroying:Connect(function()
		task.defer(stage.Destroy, stage) -- (not while its child is still going)
	end)
	-- the city stays clear; only the side with the words is darker (it runs on past the screen: no edge shows when the glass turns)
	local shade = new("Frame", { Name = "Shade", BackgroundColor3 = Color3.fromRGB(7, 8, 10), BorderSizePixel = 0, Position = UDim2.fromScale(-1, -0.5), Size = UDim2.fromScale(1.5, 2), Parent = front })
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.667, 0.25), NumberSequenceKeypoint.new(0.8, 0.55), NumberSequenceKeypoint.new(0.9, 0.84), NumberSequenceKeypoint.new(1, 1) }), Parent = shade })

	local margin = q(80, 22)
	local far = q(46, 9) -- (the right side stands further back, so it looks further in)
	local left = Pack.scaled({ Name = "Left", Size = UDim2.fromOffset(q(760, 420), q(900, 390)), Parent = front })
	-- the logo: words only on a phone. There it moves right of Roblox's own buttons, which sit in that corner
	local logoX, logoY, logoW, logoH = q(74, 18), q(14, 6), q(420, 206), q(326, 98.5)
	if PHONE then
		logoX = math.max(logoX, math.floor((Pack.freeLeft() - (root :: any).AbsolutePosition.X) / Pack.scaleNow() + 2))
	end
	new("ImageLabel", { Name = "Logo", BackgroundTransparency = 1, Image = if PHONE then UI.LOGO_WORDS else UI.LOGO, ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(logoX, logoY), Size = UDim2.fromOffset(logoW, logoH), Parent = left })

	-- the slanted bars, and a smaller one beside each of the lower four
	-- (25 Dec: these were bare words 18 points high under the bars: too small for a thumb)
	local SIDE = { CARS = "Map", JOBS = "Goals", HOUSES = "Settings", SHOP = "More" }
	local y = q(348, 109)
	local first: any = nil
	local badges: { [string]: (any) -> () } = {}
	local driveWord: any = nil
	for i, name in { "DRIVE", "CARS", "JOBS", "HOUSES", "SHOP" } do
		local main = i == 1
		local w, h = q(420, 218) * (if main then 1.14 else 1), q(74, 43) * (if main then 1.12 else 1)
		local home = UDim2.fromOffset(margin, y)
		local b, word = Pack.slant(if main then "gold" else "dark", name, h * 0.5, { Name = name, Position = home, Size = UDim2.fromOffset(math.floor(w), math.floor(h)), ZIndex = 2, Parent = left })
		y += math.floor(h) + q(9, 5)
		local f = M.focus(b, function()
			if main then
				M.play()
			else
				M.go(if name == "SHOP" then "STORE" else name)
			end
		end, function(on: boolean)
			M.tween(b, 0.14, { Position = if on then home + UDim2.fromOffset(q(12, 6), 0) else home })
		end)
		local other = SIDE[name]
		if other then
			local at = home + UDim2.fromOffset(math.floor(w) + q(20, 9), 0)
			local s, say = Pack.slant("dark", other, q(27, 14.5), { Name = other, Position = at, Size = UDim2.fromOffset(q(176, 100), math.floor(h)), ZIndex = 2, Parent = left })
			Pack.fitLine(say, function()
				return Pack.textSize(q(27, 14.5))
			end, 9)
			M.focus(s, function()
				if other == "Map" then
					M.openMap()
				elseif other == "Goals" then
					M.out(M.openGoals)
				elseif other == "Settings" then
					M.openSettings()
				else
					MenuPages.more(M)
				end
			end, function(on: boolean)
				M.tween(s, 0.14, { Position = if on then at + UDim2.fromOffset(q(12, 6), 0) else at })
			end)
			if other == "Goals" or other == "More" then
				local _, set = Pack.badge(s, q(24, 13), { Position = UDim2.new(1, -q(46, 24), 0, q(6, 3)), ZIndex = 5 })
				badges[other] = set
			end
			M.enter(s, i + 1, at)
		end
		if main then
			first, driveWord = f, word
		else
			local _, set = Pack.badge(b, q(26, 14), { Position = UDim2.new(1, -q(46, 24), 0, q(6, 3)) })
			badges[name] = set
		end
		M.enter(b, i, home)
		-- (24 Dec) a studio photo on the empty half of the bar
		local pic = BAR_PHOTO[name]
		if pic then
			new("ImageLabel", { Name = "Photo", BackgroundTransparency = 1, Image = Items.ART[pic], ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -q(62, 34), 0.5, -q(3, 1.5)), Size = UDim2.fromOffset(w * 0.4, h * 1.12), ZIndex = 3, Parent = b })
		end
	end

	-- money and level
	local wallet = Pack.scaled({ Name = "Wallet", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -far, 0, q(46, 12)), Size = UDim2.fromOffset(q(520, 260), q(100, 50)), Parent = front })
	local cash = text("", q(46, 23), q(9, 5), { Name = "Cash", TextColor3 = Pack.MONEY, TextXAlignment = RIGHT, Size = UDim2.new(1, 0, 0, q(58, 29)), Parent = wallet })
	local level = text("", q(27, 14), q(7, 4), { Name = "Level", TextXAlignment = RIGHT, Position = UDim2.fromOffset(0, q(60, 30)), Size = UDim2.new(1, 0, 0, q(34, 17)), Parent = wallet })

	-- your car
	local yours = Pack.scaled({ Name = "Car", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -far, 1, -q(46, 16)), Size = UDim2.fromOffset(q(760, 380), q(100, 52)), Parent = front })
	local carName = text("", q(38, 20), q(9, 5), { Name = "CarName", TextXAlignment = RIGHT, Size = UDim2.new(1, 0, 0, q(48, 25)), Parent = yours })
	local badge, setClass = Pack.classBadge(q(38, 20), { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -q(4, 2), 1, -q(4, 2)), Parent = yours })

	M.onRefresh(function()
		local claimed = M.claimed()
		driveWord.Text = if claimed then "DRIVE" else "CLAIM CAR"
		cash.Text = M.cashText()
		level.Text = "Level " .. tostring((UI.getProgress()))
		local model = Driving.getModel()
		local id = (if model then model:GetAttribute("CarId") else nil) or M.data().Selected
		local spec = if claimed then Cars.ById[id] else nil
		yours.Visible = spec ~= nil
		if spec then
			carName.Text = spec.Name
			local letter, pi, color = classOf(spec.Id)
			setClass(letter, pi, color)
		end
		badges.JOBS(UI.badgeNow.Jobs or 0)
		badges.SHOP(UI.badgeNow.Shop or 0)
		badges.Goals(UI.ready.daily or 0)
		badges.More(UI.ready.rewards or 0)
	end)
	local _ = badge
	return front, first
end

---------------------------------------------------------------------
-- MORE: the old side buttons of the driving screen
---------------------------------------------------------------------
-- (2 Jan 2027, owner: "the Jobs/Robberies/Others GUIs look bad, doesnt fit the game") places on top, each with its photo and
-- one line; under them the small tools, a white icon and a name. Every card the same grey glass
function MenuPages.more(M: any)
	local win = M.window("MORE")
	-- your level in numbers, where the shop has your cash
	local xpText = text("", q(27, 13), q(7, 3.6), { Name = "Xp", TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(112, 60), 0, q(34, 15)), Size = UDim2.new(1, -win.free - q(112, 60), 0, q(36, 18)), ZIndex = 3, Parent = win.frame })
	M.onRefresh(function()
		local level, xp, need = UI.getProgress()
		xpText.Text = string.format("LV %d  ·  %s / %s XP", level, M.comma(xp), M.comma(need))
	end)

	local function hook(name: string): () -> ()
		return function()
			M.out(function()
				local f = (UI :: any)[name]
				if f then
					f()
				end
			end)
		end
	end
	local places: { any } = {
		{ photo = "menu_garage", name = "Dealer", line = string.format("Cars %d / %d", M.ownedOnSale(), #Cars.List), go = hook("onDealerButton") },
		{ photo = "cash2", name = "Rewards", line = "Free gifts and spins", ready = "rewards", go = function()
			M.out(function()
				local R = module("RewardsClient")
				if R then
					R.open()
				end
			end)
		end },
		{ photo = "trophy", name = "Leaderboard", line = "Speed and drift", go = function()
			MenuPages.leaderboard(M, function()
				MenuPages.more(M)
			end)
		end },
	}
	-- (27 Dec) the side you play comes first
	if M.sides() then
		table.insert(places, 1, { photo = "job_police", name = "Change side", line = "Civilian or police", go = function()
			M.openSide("more")
		end })
	end
	local tools: { any } = {
		-- (2 Jan 2027, owner: "make the cinematic mode button for mobile players too": it was the third small card, as "Photo mode")
		{ icon = "camera", name = "Cinematic", go = function()
			M.photo()
		end },
		{ icon = "day", name = "Daily Streak", ready = "daily", go = function()
			M.out(function()
				local G = module("GoalsClient")
				if G then
					G.open("streak")
				end
			end)
		end },
		{ icon = "phone", name = "Chauffeur", go = hook("onChauffeurButton") },
		{ icon = "plate", name = "Number plates", go = hook("onPlatesButton") },
		{ icon = "garage", name = "Put car away", go = function()
			if M.starting() then
				UI.toast("Drive your car out first")
			else
				hook("onDespawnButton")()
			end
		end },
	}
	local gap = q(16, 8)
	local topH = math.floor((win.h - gap) * 0.6)
	local function card(it: any, i: number, n: number, y: number, h: number): any
		local w = (win.w - (n - 1) * gap) / n
		local b = Pack.card(Pack.LOOK.grey, { Name = it.name, Position = UDim2.fromOffset(math.floor((i - 1) * (w + gap)), y), Size = UDim2.fromOffset(math.floor(w), h), Parent = win.page }, "TextButton")
		if it.ready then
			local _, set = Pack.badge(b, q(26, 14), { Position = UDim2.new(1, -q(26, 15), 0, q(26, 15)), ZIndex = 5 })
			M.onRefresh(function()
				set(UI.ready[it.ready] or 0)
			end)
		end
		M.focus(b, it.go)
		return b
	end
	local pad = q(20, 10)
	for i, it in places do
		local b = card(it, i, #places, 0, topH)
		new("ImageLabel", { Name = "Photo", BackgroundTransparency = 1, Image = Items.ART[it.photo], ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(pad, q(22, 10)), Size = UDim2.new(1, -2 * pad, 1, -q(138, 72)), ZIndex = 3, Parent = b })
		local title = line(b, it.name, 0, q(32, 17), nil, { Name = "Title", Position = UDim2.new(0, pad, 1, -q(98, 52)), Size = UDim2.new(1, -2 * pad, 0, q(44, 24)) })
		Pack.fitLine(title, function()
			return Pack.textSize(q(32, 17))
		end, 11)
		local small = line(b, it.line, 0, q(21, 12.5), SOFT, { Name = "Line", Position = UDim2.new(0, pad, 1, -q(52, 28)), Size = UDim2.new(1, -2 * pad, 0, q(30, 18)) })
		Pack.fitLine(small, function()
			return Pack.textSize(q(21, 12.5))
		end, 11)
	end
	local lowH = win.h - topH - gap
	for i, it in tools do
		local b = card(it, i, #tools, topH + gap, lowH)
		Pack.icon(it.icon, q(92, 44), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -q(28, 14)), ZIndex = 3, Parent = b })
		local title = text(it.name, q(26, 14.5), q(6, 3.6), { Name = "Title", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, q(10, 5), 1, -q(20, 9)), Size = UDim2.new(1, -q(20, 10), 0, q(40, 24)), ZIndex = 4, Parent = b })
		Pack.fitLine(title, function()
			return Pack.textSize(q(26, 14.5))
		end, 11)
	end
	M.enterCards(win.page)
end

---------------------------------------------------------------------
-- JOBS
---------------------------------------------------------------------
-- (2 Jan 2027, owner: "borrow some references from southwest florida for the jobs guis"; build/swarm36/swfl/GUI.md section 6)
-- one page: the chosen job large on the left (its photo is the card), nine photos on the right, TAKE JOB the only green thing.
-- Taking it takes you there (server/JobTravel.lua) and the work starts by itself
local JOB_ICON = require(script.Parent:WaitForChild("MapSigns")).JOB_ICON
-- (pictures we have that fit, until the job's own shot from the game is there: ShopItems.ART job_<id>, or jobshot_<id> for one
-- that fills the card. What to shoot: build/swarm34/map/HANDOVER.md)
local JOB_STAND_IN = { cafe = "job_tea", dealer = "menu_garage", valet = "house_keys" }
local SHOT = 1.6 -- a shot's width / height
local FACE = { cafe = 0.46, epc = 0.62, fire = 0.55, janitor = 0.36, valet = 0.52, dealer = 0.46 } :: { [string]: number? } -- where the worker stands in his shot, 0 left, 1 right

-- the job's picture in `box` (w x h): a shot fills it, with the worker in sight; a cut-out stands in its upper part
local function jobPicture(box: any, id: string, w: number, h: number)
	local shot = Items.ART["jobshot_" .. id]
	local pic = shot or Items.ART["job_" .. id] or Items.ART[JOB_STAND_IN[id] or ""]
	local props: { [string]: any } = { Name = "Photo", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), ZIndex = 3, Parent = box }
	if not pic or pic == "" then
		Pack.icon(JOB_ICON[id] or "jobs", h * 0.4, props)
		return
	end
	props.BackgroundTransparency, props.Image = 1, pic
	if shot and shot ~= "" then
		local pw = math.max(w, h * SHOT)
		props.ScaleType = Enum.ScaleType.Crop
		props.AnchorPoint = Vector2.new(0, 0.5)
		props.Position = UDim2.new(0, math.floor(math.clamp(w / 2 - pw * (FACE[id] or 0.5), w - pw, 0)), 0.5, 0)
		props.Size = UDim2.new(0, math.ceil(pw), 1, 0)
	else
		props.ScaleType = Enum.ScaleType.Fit
		props.Size = UDim2.fromScale(0.94, 0.7)
	end
	new("ImageLabel", props)
end

-- a card that is a photo with a dark foot. Returns the card and the photo's box
local function photoCard(parent: any, name: string, x: number, y: number, w: number, h: number, dark: number, class: string?): (any, any)
	local c = Pack.card(Pack.LOOK.grey, { Name = name, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 2, Parent = parent }, class)
	local box = new("Frame", { Name = "Picture", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4), ZIndex = 3, Parent = c })
	local shade = new("Frame", { Name = "Shade", BackgroundColor3 = Pack.INK, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 2, 1, -2), Size = UDim2.new(1, -4, dark, 0), ZIndex = 4, Parent = c })
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.3), NumberSequenceKeypoint.new(1, 0.08) }), Parent = shade })
	return c, box
end

function MenuPages.jobs(M: any)
	local win = M.window("JOBS")
	local JC = module("JobsClient")
	local J = Config.Jobs
	local JD = require(Shared:WaitForChild("JobsData")) :: any
	local JobRules = require(Shared:WaitForChild("JobRules")) :: any
	local function state(): any
		return if JC then JC.getState() else {}
	end
	local function rankOf(st: any, id: string): number
		return (st.ranks and st.ranks[id]) or 1
	end
	local function fitted(t: any, size: number, least: number?): any
		Pack.fitLine(t, function()
			return Pack.textSize(size)
		end, least or 11)
		return t
	end
	-- (a label's words may have been translated: remembered here, never read back)
	local said: { [any]: string } = {}
	local function say(t: any, words: string)
		if said[t] ~= words then
			said[t] = words
			t.Text = words
		end
	end
	local list = table.clone(J.List)
	local now = state().job
	table.sort(list, function(a, b) -- (your own job first)
		local x, y = a.id == now, b.id == now
		if x ~= y then
			return x
		end
		return table.find(J.List, a) < table.find(J.List, b)
	end)
	local chosen = list[1]
	local busy = false -- (the server is being asked)
	local paint: () -> ()
	local choose: (any) -> ()

	-- the nine photos, three in a row
	local gap = q(16, 8)
	local leftW = math.floor(win.w * 0.524)
	local tileW = math.floor((win.w - leftW - q(24, 14) - 2 * gap) / 3)
	local rows = math.max(3, math.ceil(#list / 3))
	local tileH = math.floor((win.h - (rows - 1) * gap) / rows)
	local x0 = win.w - 3 * tileW - 2 * gap
	local picks: { [string]: any } = {}
	for k, job in list do
		local x, y = x0 + (k - 1) % 3 * (tileW + gap), (k - 1) // 3 * (tileH + gap)
		-- (chosen: a soft light round the photo and a white line)
		local reach = q(22, 11)
		local glow = Pack.piece("shadow", nil, { Name = "Glow", ImageColor3 = Pack.WHITE, ImageTransparency = 0.25, Position = UDim2.fromOffset(x - reach, y - reach), Size = UDim2.fromOffset(tileW + 2 * reach, tileH + 2 * reach), ZIndex = 1, Visible = false, Parent = win.page })
		glow.SliceScale = reach / 50
		local b, box = photoCard(win.page, job.id, x, y, tileW, tileH, 0.5, "TextButton")
		jobPicture(box, job.id, tileW - 4, tileH - 4)
		fitted(line(b, job.name, 0, q(22, 13), nil, { Name = "Title", Position = UDim2.new(0, q(12, 5), 1, -q(40, 23)), Size = UDim2.new(1, -q(24, 8), 0, q(32, 19)), ZIndex = 5 }), q(22, 13))
		local ring = new("UIStroke", { Name = "Pick", Color = Pack.WHITE, Thickness = q(5, 2.5), LineJoinMode = Enum.LineJoinMode.Miter, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Enabled = false, Parent = b })
		local tick = Pack.icon("check", q(36, 21), { Name = "Yours", ImageColor3 = Pack.MONEY, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(8, 4), 0, q(8, 4)), ZIndex = 5, Visible = false, Parent = b })
		picks[job.id] = { glow = glow, ring = ring, tick = tick }
		M.focus(b, function()
			choose(job)
		end, function(on: boolean)
			picks[job.id].on = on
			paint()
		end)
	end

	-- the chosen job
	local card, box = photoCard(win.page, "Job", 0, 0, leftW, win.h, 0.62)
	local pad = q(24, 12)
	local wide = leftW - 2 * pad
	local h = q(76, 46)
	local function foot(words: string, up: number, size: number, props: { [string]: any }): any
		props.Position = UDim2.new(0, props.X or pad, 1, -up)
		props.Size = UDim2.fromOffset(props.W or wide, math.floor(size * 1.35))
		props.X, props.W = nil, nil
		props.ZIndex = 5
		return fitted(line(card, words, 0, size, nil, props), size, 12)
	end
	local name = foot("", q(292, 152), q(48, 24), { Name = "Title" })
	local step = q(35, 18.5)
	local stars = {}
	for i = 1, #chosen.ranks do
		stars[i] = Pack.icon("star", q(30, 16), { Name = "Star", Position = UDim2.new(0, pad + (i - 1) * step, 1, -q(216, 114)), ZIndex = 5, Parent = card })
	end
	local payW = math.floor(wide * 0.38)
	local starsW = #stars * step + q(10, 6)
	local rank = foot("", q(215, 115), q(24, 14), { Name = "Rank", X = pad + starsW, W = wide - starsW - payW - q(10, 6), TextColor3 = SOFT })
	local pay = foot("", q(223, 118), q(36, 18), { Name = "Pay", X = pad + wide - payW, W = payW, TextXAlignment = RIGHT, TextColor3 = Pack.MONEY })
	local what = foot("", q(164, 89), q(26, 14), { Name = "What" })
	local bar, fill = Pack.thin({ Name = "RankBar", Position = UDim2.new(0, pad, 1, -q(116, 66)), Size = UDim2.fromOffset(wide, q(6, 3)), ZIndex = 5, Visible = false, Parent = card })
	fill.BackgroundColor3, fill.ZIndex = Color3.fromRGB(52, 148, 255), 6
	local function button(style: string, words: string, id: string, x: number, w: number): (any, any)
		local b, word = Pack.button(style, words, q(34, 18), { Name = id, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, pad + x, 1, -q(22, 11)), Size = UDim2.fromOffset(w, h), ZIndex = 5, Parent = card })
		word.Position, word.Size = UDim2.fromOffset(q(14, 8), 0), UDim2.new(1, -q(28, 16), 1, 0)
		return b, fitted(word, q(34, 18))
	end
	local split = math.floor(wide * 0.62)
	local take = button("go", "TAKE JOB", "Take", 0, wide)
	local get, getWord = button("dark", "", "Get", 0, split - q(6, 3))
	local quit = button("dark", "QUIT", "Quit", split + q(6, 3), wide - split - q(6, 3))

	function paint()
		if not win.page.Parent then
			return
		end
		local st = state()
		for id, p in picks do
			p.glow.Visible = id == chosen.id
			p.ring.Enabled = id == chosen.id or p.on == true
			p.ring.Transparency = if id == chosen.id then 0 else 0.45
			p.tick.Visible = id == st.job
		end
		local r = rankOf(st, chosen.id)
		for i, s in stars do
			s.ImageTransparency = if i <= r then 0 else 0.6
		end
		say(rank, chosen.ranks[r])
		say(pay, UI.formatCash(JobRules.paycheck(J, chosen, r, st.double)) .. Strings.get("jobs.aMinute"))
		local mine, v = st.job == chosen.id, JobRules.vehicle(JD, chosen.id, r, JobRules.modelHere)
		take.Visible = not mine
		get.Visible = mine and v ~= nil
		quit.Visible = mine
		if v then
			say(getWord, "GET " .. v.label)
		end
		quit.Position = UDim2.new(0, pad + (if v then split + q(6, 3) else 0), 1, -q(22, 11))
		quit.Size = UDim2.fromOffset(if v then wide - split - q(6, 3) else wide, h)
		local span = if mine then st.span or 0 else 0
		bar.Visible = span > 0
		fill.Size = UDim2.fromScale(if span > 0 then math.clamp((st.into or 0) / span, 0, 1) else 0, 1)
	end
	local shown: string? = nil
	function choose(job: any)
		chosen = job
		if shown ~= job.id then
			shown = job.id
			box:ClearAllChildren()
			jobPicture(box, job.id, leftW - 4, win.h - 4)
			say(name, job.name)
			say(what, JD.Short[job.id] or JD.What[job.id] or "")
		end
		paint()
	end

	-- one question to the server at a time; a no is said in its words
	local function ask(call: () -> any): any
		if busy then
			return nil
		end
		busy = true
		local ok, res = pcall(call)
		busy = false
		if ok and type(res) == "table" and res.ok then
			return res
		end
		Audio.ui("Error")
		UI.toast((ok and type(res) == "table" and res.message) or "Try again", Pack.RED)
		return nil
	end
	M.focus(take, function()
		local job = chosen
		local res = ask(function()
			return M.job(job.id)
		end)
		if not res then
			return
		end
		Audio.ui("Confirm")
		if job.kind == "post" and not res.base then
			UI.toast(job.name .. ": follow the gold waypoint to " .. job.where .. ". You're paid while you stand at your post", Pack.GOLD)
		elseif job.id == "police" then
			UI.toast("Catch wanted players: red stars on the map", Pack.GOLD)
		elseif job.kind ~= "work" then -- (a hands-on job says it itself: client/WorkPad)
			UI.toast(job.name .. ": you're on the job. Follow the gold ring", Pack.GOLD)
		end
		-- (the start screen without a place to go to: the menu stays, or nothing would be on the screen; the job starts with the first drive)
		if M.isOpen() and not M.starting() then
			M.close()
		else
			paint()
		end
	end)
	M.focus(get, function()
		local v = JobRules.vehicle(JD, chosen.id, rankOf(state(), chosen.id), JobRules.modelHere)
		if v and ask(function()
			return if JC then JC.call("vehicle") else nil
		end) then
			UI.toast(v.label .. ": only you can drive it. It goes when you quit", Pack.GOLD)
			M.close()
		end
	end)
	M.focus(quit, function()
		local job = chosen
		if ask(function()
			return if JC then JC.call("quit", job.id) else nil
		end) then
			Audio.ui("Close")
			UI.toast("You quit: " .. job.name)
			paint()
		end
	end)
	choose(chosen)
	M.onRefresh(paint)
	M.enterCards(win.page)
end

---------------------------------------------------------------------
-- HOUSES (2026-11-04): the house standing in this server, your blueprints (the catalogue), the house settings (who can
-- come in, roommates, change house, garage, remove: HousingClient's house menu) and Legends Realty (the way there). Reads the
-- player's "HouseLot" / "HouseDesign" / "Houses" attributes (server/Houses.lua)
---------------------------------------------------------------------
local TIER_WORD = { [0] = "Low", [1] = "Mid", [2] = "High" }

local function houseCall(what: string, arg: any?): any
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local call = remotes and remotes:FindFirstChild("HouseCall")
	if not (call and call:IsA("RemoteFunction")) then
		return { ok = false }
	end
	local ok, r = pcall(function()
		return (call :: RemoteFunction):InvokeServer(what, arg)
	end)
	return if ok and type(r) == "table" then r else { ok = false }
end

local function ownedHouses(): { string }
	local out = {}
	local raw = player:GetAttribute("Houses")
	if type(raw) == "string" then
		for id in raw:gmatch("[^,]+") do
			table.insert(out, id)
		end
	end
	return out
end

function MenuPages.houses(M: any)
	local win = M.window("HOUSES")
	local gap = q(16, 8)
	-- (25 Dec: only one of the four cards had a photo, the others were one white icon on an empty card)
	local PHOTO = { Blueprints = Items.ART.blueprints, ["House Settings"] = Items.ART.house_keys, ["Find a Lot"] = Items.ART.for_sale } :: { [string]: string? }
	local function card(name: string, look: string, icon: string, iconSize: number, pos: UDim2, size: UDim2, go: () -> ()): (any, any)
		local b = Pack.card(Pack.LOOK[look], { Name = name, Position = pos, Size = size, Parent = win.page }, "TextButton")
		Pack.icon(icon, iconSize, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(18, 8), 0, q(18, 8)), ZIndex = 3, Parent = b })
		if name == "My House" and Items.ART.menu_house ~= "" then
			b.Icon.Visible = false
			new("ImageLabel", { Name = "Photo", BackgroundTransparency = 1, Image = Items.ART.menu_house, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, q(62, 26)), Size = UDim2.new(1, -q(30, 12), 1, -q(330, 150)), ZIndex = 3, Parent = b })
		end
		local pic = PHOTO[name]
		if pic then
			local wide = name == "Find a Lot"
			b.Icon.Visible = false
			new("ImageLabel", {
				Name = "Photo",
				BackgroundTransparency = 1,
				Image = pic,
				ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = if wide then Vector2.new(1, 0.5) else Vector2.new(0.5, 1),
				Position = if wide then UDim2.new(1, -q(20, 9), 0.5, 0) else UDim2.new(0.5, 0, 1, -q(16, 8)),
				Size = if wide then UDim2.new(0.38, 0, 1, -q(36, 16)) else UDim2.new(1, -q(40, 20), 1, -q(142, 68)),
				ZIndex = 3,
				Parent = b,
			})
		end
		local title = line(b, name, q(18, 8), q(32, 17.5), nil, { Name = "Title", TextWrapped = true, TextYAlignment = TOP, TextTruncate = Enum.TextTruncate.None, Size = UDim2.new(1, -(if pic then 0 else iconSize) - q(50, 24), 0, q(84, 46)) })
		M.focus(b, go)
		return b, title
	end
	local function words(b: any, y: number, h: number): any
		return line(b, "", y, q(21, 12.5), nil, { TextWrapped = true, TextYAlignment = TOP, TextTruncate = Enum.TextTruncate.None, Size = UDim2.new(1, -q(40, 20), 0, h) })
	end

	-- MY HOUSE (tall, left)
	local mine, mineTitle = card("My House", "blue", "house", q(150, 74), UDim2.new(), UDim2.fromScale(0.4, 1), function()
		local lot = player:GetAttribute("HouseLot")
		M.out(function()
			if type(lot) == "string" then
				local r = houseCall("home")
				if not r.ok then
					UI.toast(r.message or "Couldn't get you home", Pack.RED)
				end
			else
				local H = module("HousingClient")
				if H then
					if #ownedHouses() > 0 then
						H.openMenu(nil)
					else
						H.openCatalog(nil)
					end
				end
			end
		end)
	end)
	local mineWords = words(mine, 0, q(120, 60))
	mineWords.AnchorPoint = Vector2.new(0, 1)
	mineWords.Position = UDim2.new(0, mineWords.Position.X.Offset, 1, -q(112, 60))
	local low = q(16, 8)
	local _, setMine = plate(mine, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, low, 1, -low), Size = UDim2.new(1, -2 * low, 0, q(84, 46)) }, q(34, 18))

	-- BLUEPRINTS and HOUSE SETTINGS (top right)
	local x2 = UDim2.new(0.4, gap, 0, 0)
	local half = UDim2.new(0.3, -gap, 0.5, -gap / 2)
	local blue = card("Blueprints", "grey", "plan", q(96, 46), x2, half, function()
		M.out(function()
			local H = module("HousingClient")
			if H then
				H.openCatalog(nil)
			end
		end)
	end)
	local wy, wh = if PHOTO.Blueprints then q(66, 32) else q(130, 62), if PHOTO.Blueprints then q(60, 34) else q(140, 66)
	local blueWords = words(blue, wy, wh)
	local set = card("House Settings", "grey", "gear", q(96, 46), UDim2.new(0.7, gap, 0, 0), half, function()
		local lot = player:GetAttribute("HouseLot")
		M.out(function()
			local H = module("HousingClient")
			if H then
				H.openMenu(if type(lot) == "string" then lot else nil)
			end
		end)
	end)
	words(set, wy, wh).Text = "Who can come in, roommates, garage"

	-- FIND A LOT (bottom right, wide): the way to the nearest free lot for your best house (1 Jan 2027: was the way to Legends
	-- Realty, an office that isn't in Yangon); no house yet: the catalogue
	local realty = card("Find a Lot", "amber", "pin", q(110, 54), UDim2.new(0.4, gap, 0.5, gap / 2), UDim2.new(0.6, -gap, 0.5, -gap / 2), function()
		local tier = -1
		for _, id in ownedHouses() do
			local d = (Config.Houses.ById :: any)[id]
			if d and d.tier > tier then
				tier = d.tier
			end
		end
		M.out(function()
			local H = module("HousingClient")
			if H and tier >= 0 then
				Audio.ui("Confirm")
				H.findLot(tier)
			elseif H then
				H.openCatalog(nil)
			end
		end)
	end)
	line(realty, "The way to the nearest free lot for your house", q(72, 34), q(21, 12.5), nil, { TextWrapped = true, TextYAlignment = TOP, TextTruncate = Enum.TextTruncate.None, Size = if PHOTO["Find a Lot"] then UDim2.new(0.6, -q(20, 10), 0, q(76, 50)) else UDim2.new(1, -q(180, 84), 0, q(76, 36)) })
	local _, setGo = plate(realty, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, low, 1, -low), Size = UDim2.fromOffset(q(360, 190), q(72, 40)) }, q(28, 15))
	setGo("SET ROUTE", "dark")

	M.onRefresh(function()
		local lot = player:GetAttribute("HouseLot")
		local design = player:GetAttribute("HouseDesign")
		local owned = ownedHouses()
		local d = if type(design) == "string" then (Config.Houses.ById :: any)[design] else nil
		if type(lot) == "string" and d then
			mineTitle.Text = d.name
			mineWords.Text = string.format("%s tier  ·  %s\nLot %s", TIER_WORD[d.tier] or "", d.style or "", tostring(lot))
			setMine("TELEPORT HOME", "gold")
		elseif #owned > 0 then
			mineTitle.Text = "My House"
			mineWords.Text = "Nothing standing in this server yet. Put your house back, or claim a FOR SALE lot of its tier."
			setMine("PLACE MY HOUSE", "gold")
		else
			mineTitle.Text = "My House"
			mineWords.Text = "You don't own a house yet. Pick one in the house catalogue, then claim a lot."
			setMine("SEE THE HOUSES", "gold")
		end
		local n = 0
		for _, id in owned do
			if (Config.Houses.ById :: any)[id] then
				n += 1
			end
		end
		blueWords.Text = if n == 0 then "None yet  ·  open the catalogue" else string.format("%d / %d owned", n, #Config.Houses.Designs)
	end)
	M.enterCards(win.page)
end

---------------------------------------------------------------------
-- The leaderboard (2026-11-04): the J key's board, here for phones and gamepads too
---------------------------------------------------------------------
function MenuPages.leaderboard(M: any, back: (() -> ())?)
	local win = M.window("LEADERBOARD", back)
	local gap, foot = q(16, 8), q(64, 34)
	local MEDALS = { Color3.fromRGB(255, 205, 84), Color3.fromRGB(208, 214, 224), Color3.fromRGB(222, 150, 96) }
	local function board(i: number, title: string, look: string): any
		local place = cell(i, 2, 1, gap)
		place.Size += UDim2.fromOffset(0, -foot)
		local c = Pack.card(Pack.LOOK[look], place)
		c.Parent = win.page
		c.Bg.Rays.ImageTransparency = 0.72 -- (names and numbers stand on it)
		line(c, title, q(14, 7), q(30, 16))
		local list = new("Frame", { Name = "List", BackgroundTransparency = 1, Position = UDim2.fromOffset(q(20, 10), q(64, 32)), Size = UDim2.new(1, -q(40, 20), 1, -q(80, 40)), ZIndex = 3, Parent = c })
		new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
		return list
	end
	local speed, drift = board(1, "TOP SPEED", "blue"), board(2, "BEST DRIFT", "red")
	local mine = text("", q(24, 13), q(6, 3.4), { Name = "Mine", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, foot - gap), ZIndex = 3, Parent = win.page })
	local function note(list: any, words: string)
		text(words, q(24, 13), q(6, 3.4), { TextXAlignment = LEFT, TextWrapped = true, TextYAlignment = TOP, Size = UDim2.new(1, 0, 0, q(60, 32)), Parent = list })
	end
	note(speed, "Loading...")
	local function fill(list: any, rows: any, unit: string?) -- (no unit = a speed)
		for _, c in list:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		local n = 0
		local share = 1 / math.clamp(if type(rows) == "table" then #rows else 0, 6, 10) -- (a short board gets taller rows)
		for i, r in (if type(rows) == "table" then rows else {}) :: { any } do
			if type(r) == "table" and n < 10 then
				n += 1
				-- (each second row a shade darker; the first three in gold, silver and bronze)
				local row = new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = if n % 2 == 1 then 0.62 else 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, share, 0), LayoutOrder = i, Parent = list })
				new("UIPadding", { PaddingLeft = UDim.new(0, q(12, 6)), PaddingRight = UDim.new(0, q(12, 6)), Parent = row })
				text(tostring(i), q(28, 14.5), q(6, 3.4), { TextColor3 = MEDALS[n] or SOFT, TextXAlignment = LEFT, Parent = row })
				text(tostring(r.name), q(24, 12.5), q(6, 3.4), { TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(q(44, 24), 0), Size = UDim2.new(0.66, -q(44, 24), 1, 0), Parent = row })
				text(if unit then tostring(r.value) .. unit else UI.speedText(tonumber(r.value) or 0), q(24, 12.5), q(6, 3.4), { TextXAlignment = RIGHT, Parent = row })
			end
		end
		if n == 0 then
			note(list, "No one yet")
		end
	end
	task.spawn(function()
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		local call = remotes and remotes:FindFirstChild("ChallengeBoard")
		local ok, res = false, nil
		if call and call:IsA("RemoteFunction") then
			ok, res = pcall(function()
				return (call :: RemoteFunction):InvokeServer()
			end)
		end
		if not win.frame.Parent then
			return
		end
		if not (ok and type(res) == "table") then
			fill(speed, nil, "")
			mine.Text = "Couldn't load the board: try again"
			return
		end
		fill(speed, res.speed, nil)
		fill(drift, res.drift, "")
		if type(res.mine) == "table" then
			mine.Text = string.format("YOU  ·  top speed %s  ·  best drift %d  ·  longest jump %.1fs", UI.speedText(tonumber(res.mine.speed) or 0), tonumber(res.mine.drift) or 0, tonumber(res.mine.air) or 0)
		end
	end)
end

---------------------------------------------------------------------
-- The pick of 3: a new player's first car, or (18 Nov) the Robux Starter Pack's car, for a car not owned yet
---------------------------------------------------------------------
-- (24 Dec 2026) the free cars' pictures: renders of our own debadged cars (tools/ui_pack/render_shop_car.py)
MenuPages.STARTER_ART = {
	nisun_350z = "rbxassetid://95516420518313",
	bnw_330i_g20 = "rbxassetid://104768746987587",
	toyoka_ae86 = "rbxassetid://87894453944545",
}

-- (owner, 25 Dec: "when they first join game ... option for like language, Myanmar or English ... right after the loading
-- screen ... tell them that they can change language back in the settings later") Two big cards, one tap, no way round it.
-- Both languages stand on it, so nothing here is translated (NoLang). after(): what comes next
function MenuPages.language(M: any, after: () -> ())
	local win = M.window("LANGUAGE", function() end) -- (Backspace / B does nothing: it wants an answer)
	if win.x then
		win.x.Visible = false
	end
	local gap, foot = q(28, 14), q(120, 62)
	local done = false
	for i, choice in { { "my", "မြန်မာ", "ဘာသာစကား ရွေးပါ" }, { "en", "English", "Choose your language" } } do
		local place = cell(i, 2, 1, gap)
		place.Size += UDim2.fromOffset(0, -foot)
		local b = Pack.card(Pack.LOOK.blue or Pack.LOOK.grey, place, "TextButton")
		b.Name = choice[1]
		b.Parent = win.page
		local small = text(choice[3], q(32, 16), q(7, 3.6), { Name = "Ask", TextWrapped = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.2), Size = UDim2.new(1, -q(40, 20), 0, q(48, 26)), ZIndex = 4 })
		small:SetAttribute("NoLang", true)
		small.Parent = b
		-- (the language itself is the button: the same green as DRIVE on the next page)
		local _, set = plate(b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.58), Size = UDim2.new(1, -q(72, 36), 0.5, 0) }, q(76, 38))
		set(choice[2], "go")
		M.focus(b, function()
			if done then
				return
			end
			done = true
			Pack.hop(b)
			Audio.ui("Confirm")
			M.setLanguage(choice[1])
			task.delay(0.22, after)
		end)
	end
	for i, words in { "ဆက်တင်ထဲမှာ အချိန်မရွေး ပြန်ပြောင်းနိုင်ပါတယ်", "You can change this later in Settings" } do
		local t = text(words, q(27, 14), q(6, 3.4), { Name = "Later", TextWrapped = false, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((i - 1) / 2, (i - 1) * gap / 2, 1, -q(26, 14)), Size = UDim2.new(0.5, -gap / 2, 0, q(44, 24)), ZIndex = 4 })
		t:SetAttribute("NoLang", true)
		t.Parent = win.page
	end
	M.enterCards(win.page)
end

-- (25 Dec, owner: "remove anything confusing, overwhelming or unnecessarily complicated for new players") a new player's
-- first car: three pictures, a name, a few words. One tap = it is yours and you sit in it
function MenuPages.firstCar(M: any)
	local win = M.window("PICK YOUR FIRST CAR", function() end)
	if win.x then
		win.x.Visible = false
	end
	local gap = q(20, 10)
	local busy = false
	for k, choice in Config.Menu.StarterChoices do
		local useFallback = choice.fallback ~= nil and not Cars.forSale(choice.id)
		local carId = if useFallback then choice.fallback :: string else choice.id
		local spec = Cars.ById[carId]
		if not spec then
			continue
		end
		local b = Pack.card(Pack.LOOK.grey, cell(k, #Config.Menu.StarterChoices, 1, gap), "TextButton")
		b.Name = carId
		b.Parent = win.page
		local name = line(b, spec.Name, q(26, 12), q(38, 19), nil, { Name = "Title", TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.None, Size = UDim2.new(1, -q(40, 20), 0, q(48, 25)) })
		Pack.fit(name, name.TextSize, 9)
		local kit = module("MarketKit")
		local box = { Name = "Car", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.new(1, -q(12, 6), 0, q(300, 128)), Parent = b }
		local photo = kit and kit.photo(carId, nil, box)
		if photo then
			Pack.float(photo, q(8, 4))
		elseif MenuPages.STARTER_ART[carId] then
			box.BackgroundTransparency, box.Image, box.ScaleType = 1, MenuPages.STARTER_ART[carId], Enum.ScaleType.Fit
			new("ImageLabel", box)
		end
		local feel = line(b, if useFallback then choice.fallbackFeel or choice.feel else choice.feel, 0, q(26, 14), SOFT, { Name = "Feel", TextXAlignment = Enum.TextXAlignment.Center, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, q(20, 10), 1, -q(112, 58)), Size = UDim2.new(1, -q(40, 20), 0, q(36, 20)) })
		Pack.fit(feel, feel.TextSize, 9)
		local _, set = plate(b, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -q(22, 11)), Size = UDim2.new(1, -q(44, 22), 0, q(80, 42)) }, q(38, 20))
		set("DRIVE", "green")
		M.focus(b, function()
			if busy then
				return
			end
			busy = true
			Pack.hop(b)
			set("ONE MOMENT...", "off")
			local result = M.claimCar(carId)
			if result.ok then
				M.close()
				M.drive(carId)
			elseif win.frame.Parent then
				busy = false
				set("DRIVE", "green")
				UI.toast(result.message or "Try again")
			end
		end)
	end
	M.enterCards(win.page)
end

function MenuPages.claim(M: any)
	local pack = player:GetAttribute("StarterPick") == true
	if M.claimed() and not pack then
		return
	elseif not pack then
		MenuPages.firstCar(M)
		return
	end
	local owned: { [string]: boolean } = {}
	if pack then
		for _, id in M.ownedList() do
			owned[id] = true
		end
	end
	local win = M.window(if pack then "STARTER PACK" else "YOUR CAR")
	text(if pack then "One of these, yours for good." else "Pick your first car: it's free", q(27, 14), q(7, 3.8), { Name = "Hint", TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(112, 60), 0, q(34, 14)), Size = UDim2.new(1, -win.free - q(112, 60), 0, q(36, 19)), ZIndex = 3, Parent = win.frame })
	local picked: string? = nil
	local cards: { [string]: any } = {}
	local gap, foot = q(16, 8), q(108, 58)
	local confirm, setConfirm
	for k, choice in Config.Menu.StarterChoices do
		-- (a pick still waiting for its model shows its stand-in: Config.Menu.StarterChoices fallback)
		local useFallback = choice.fallback ~= nil and not Cars.forSale(choice.id)
		local carId = if useFallback then choice.fallback :: string else choice.id
		local feel = if useFallback then choice.fallbackFeel or choice.feel else choice.feel
		local spec = Cars.ById[carId]
		if not spec then
			continue
		end
		local have = owned[carId] == true
		local place = cell(k, #Config.Menu.StarterChoices, 1, gap)
		place.Size += UDim2.fromOffset(0, -foot)
		local b = Pack.card(Pack.LOOK.grey, place, "TextButton") -- (grey: every paint colour stands out on it)
		b.Name = carId
		b.Parent = win.page
		cards[carId] = b
		local name = line(b, spec.Name, q(16, 7), q(30, 16.5), nil, { Name = "Title", TextTruncate = Enum.TextTruncate.None, Size = UDim2.new(1, -q(80, 42), 0, q(38, 21)) })
		Pack.fit(name, name.TextSize, 9)
		-- the car itself; no picture yet: the colour it comes in
		local art = MenuPages.STARTER_ART[carId]
		local kit = module("MarketKit")
		local box = { Name = "Car", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, q(152, 74)), Size = UDim2.new(1, -q(20, 10), 0, q(206, 92)), Parent = b }
		local photo = kit and kit.photo(carId, nil, box)
		if photo then
			art = "photo"
			if have then
				photo.Layer1.ImageTransparency, photo.Layer2.ImageTransparency = 0.6, 0.6
			end
			Pack.float(photo, q(6, 3))
		elseif art and art ~= "" then
			local car = new("ImageLabel", { Name = "Car", BackgroundTransparency = 1, Image = art, ImageColor3 = if have then Color3.fromRGB(120, 124, 134) else Pack.WHITE, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, q(152, 74)), Size = UDim2.new(1, -q(20, 10), 0, q(206, 92)), ZIndex = 3, Parent = b })
			Pack.float(car, q(6, 3))
		end
		local paint = new("Frame", { Name = "Paint", BackgroundColor3 = spec.Color, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(20, 11), 0, q(20, 11)), Size = UDim2.fromOffset(q(34, 17), q(34, 17)), ZIndex = 3, Parent = b })
		paint.Visible = not (art and art ~= "")
		new("UIStroke", { Color = Pack.INK, Thickness = q(4, 2), LineJoinMode = Enum.LineJoinMode.Miter, Parent = paint })
		local _, setClass = Pack.classBadge(q(34, 18), { Position = UDim2.fromOffset(q(24, 12), q(66, 33)), ZIndex = 3, Parent = b })
		setClass(classOf(spec.Id))
		line(b, if have then "OWNED" else string.upper(Cars.ClassLabels[spec.Class] or spec.Class), q(68, 34), q(20, 12), SOFT, { Position = UDim2.fromOffset(q(132, 70), q(68, 34)), Size = UDim2.new(1, -q(150, 80), 0, q(30, 16)) })
		line(b, feel, q(116, 58), q(23, 13))
		local y = q(366, 169)
		for _, s in {
			{ "TOP SPEED", UI.speedShare(spec.TopSpeed), UI.speedText(spec.TopSpeed) },
			{ UI.sprintName(), UI.sprintShare(spec.ZeroToSixty), UI.sprintText(spec.ZeroToSixty) },
			{ "HANDLING", spec.Handling, string.format("%d / 100", math.floor(spec.Handling * 100 + 0.5)) },
		} do
			line(b, s[1], y, q(20, 11.5))
			line(b, s[3], y, q(20, 11.5), nil, { TextXAlignment = RIGHT })
			local x0 = q(164, 86)
			local back, fill = Pack.bar({ Position = UDim2.fromOffset(x0, y + q(8, 4)), Size = UDim2.new(1, -x0 - q(120, 66), 0, q(14, 7)), ZIndex = 3, Parent = b }, q(4, 2))
			local _ = back
			fill.ZIndex = 3
			fill.Size = UDim2.fromScale(math.clamp(s[2] :: number, 0.04, 1), 1)
			y += q(42, 18)
		end
		local pick = new("UIStroke", { Name = "Pick", Color = Pack.WHITE, Thickness = q(6, 3), LineJoinMode = Enum.LineJoinMode.Miter, Enabled = false, Parent = b })
		pick.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		local inset = math.ceil(Pack.K * 1.6)
		local glow = new("Frame", { Name = "Glow", BackgroundColor3 = Pack.PICKED, BackgroundTransparency = 0.5, BorderSizePixel = 0, Position = UDim2.fromOffset(inset, inset), Size = UDim2.new(1, -2 * inset, 1, -2 * inset), Visible = false, ZIndex = 2, Parent = b })
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.6, 0), Parent = glow })
		M.focus(b, function()
			if have then
				UI.toast("You own the " .. spec.Name .. ": pick another")
				return
			end
			picked = carId
			Pack.hop(b)
			for id, c in cards do
				c.Pick.Enabled = id == picked
				c.Glow.Visible = id == picked
			end
			setConfirm("CLAIM THE " .. string.upper(spec.Name), "gold")
		end)
	end
	confirm = Pack.new("TextButton", { Name = "Confirm", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, foot - gap), ZIndex = 3, Parent = win.page })
	local _, set = plate(confirm, { Size = UDim2.fromScale(1, 1) }, q(38, 20))
	setConfirm = set
	setConfirm("PICK A CAR ABOVE", "off")
	M.focus(confirm, function()
		if not picked then
			return
		end
		setConfirm("ONE MOMENT...", "off")
		local result = M.claimCar(picked)
		if result.ok then
			UI.popup(if pack then "STARTER PACK CAR" else "YOUR FIRST CAR", 0, Pack.GOLD)
			local id = picked
			M.close()
			M.drive(id)
		elseif win.frame.Parent then
			setConfirm(result.message or "Try again", "off")
		end
	end)
	M.enterCards(win.page)
end

return MenuPages
