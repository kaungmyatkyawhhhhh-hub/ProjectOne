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
	local streakDay = UI.getStreak()
	local items: { any } = {
		{ icon = "cars", look = "amber", name = "Dealer", line = string.format("Cars %d / %d", M.ownedOnSale(), #Cars.List), go = hook("onDealerButton") },
		{ icon = "gift", look = "red", name = "Rewards", line = "Free gifts and spins", ready = "rewards", go = function()
			M.out(function()
				local R = module("RewardsClient")
				if R then
					R.open()
				end
			end)
		end },
		{ icon = "day", look = "green", name = "Daily Streak", line = "Day " .. streakDay, ready = "daily", go = function()
			M.out(function()
				local G = module("GoalsClient")
				if G then
					G.open("streak")
				end
			end)
		end },
		{ icon = "phone", look = "blue", name = "Chauffeur", line = "Call your driver", go = hook("onChauffeurButton") },
		{ icon = "trophy", look = "violet", name = "Leaderboard", line = "Speed and drift", go = function()
			MenuPages.leaderboard(M, function()
				MenuPages.more(M)
			end)
		end },
		{ icon = "camera", look = "grey", name = "Photo mode", line = "Take a picture", go = function()
			M.photo()
		end },
		{ icon = "plate", look = "grey", name = "Number plates", line = "Get a new plate", go = hook("onPlatesButton") },
		{ icon = "garage", look = "grey", name = "Put car away", line = "Get it back in CARS", go = function()
			if M.starting() then
				UI.toast("Drive your car out first")
			else
				hook("onDespawnButton")()
			end
		end },
	}
	-- (27 Dec) the side you play is the first one, two cards wide: ten places in two rows
	local sides = M.sides()
	if sides then
		table.insert(items, 1, { icon = "swap", look = "blue", name = "Change side", line = "Civilian or police", go = function()
			M.openSide("more")
		end })
	end
	local gap = q(16, 8)
	for i, it in items do
		local place = if sides then cell(if i > 1 then i + 1 else 1, 5, 2, gap) else cell(i, 4, 2, gap)
		if sides and i == 1 then
			place.Size = UDim2.new(0.4, -3 * gap / 5, 0.5, -gap / 2)
		end
		local b = Pack.card(Pack.LOOK[it.look], place, "TextButton")
		b.Name = it.name
		b.Parent = win.page
		Pack.icon(it.icon, q(140, 58), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -q(44, 20)), ZIndex = 3, Parent = b })
		local title = text(it.name, q(32, 17), q(9, 5), { Name = "Title", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -q(46, 25)), Size = UDim2.new(1, 0, 0, q(40, 21)), ZIndex = 4, Parent = b })
		local small = text(it.line, q(20, 12), q(5, 3), { Name = "Line", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -q(18, 9)), Size = UDim2.new(1, 0, 0, q(26, 15)), ZIndex = 4, Parent = b })
		if sides then -- (narrower cards)
			Pack.fit(title, title.TextSize, 9)
			Pack.fit(small, small.TextSize, 9)
		end
		if it.ready then
			local _, set = Pack.badge(b, q(26, 14), { Position = UDim2.new(1, -q(14, 8), 0, q(8, 5)), ZIndex = 5 })
			M.onRefresh(function()
				set(UI.ready[it.ready] or 0)
			end)
		end
		M.focus(b, it.go)
	end
	M.enterCards(win.page)
end

---------------------------------------------------------------------
-- JOBS
---------------------------------------------------------------------
-- (1 Jan 2027, owner: "the jobs should be shown with images too, everything as texts will make the player overstimulated"):
-- a shelf of large pictures, each with the job's name and what it pays, nothing else. A touch opens one job: its picture
-- large, one line on the work, your stars in it, TAKE JOB. Taking it takes you there (server/JobTravel.lua)
local JOB_ICON = require(script.Parent:WaitForChild("MapSigns")).JOB_ICON
-- (pictures we have that fit, until the job's own shot from the game is there: ShopItems.ART job_<id>, or jobshot_<id> for one
-- that fills the card. What to shoot: build/swarm34/map/HANDOVER.md)
local JOB_STAND_IN = { cafe = "job_tea", dealer = "menu_garage", valet = "house_keys" }

-- the job's picture, filling `box`
local function jobPicture(box: any, id: string, size: number)
	local shot = Items.ART["jobshot_" .. id]
	local pic = shot or Items.ART["job_" .. id] or Items.ART[JOB_STAND_IN[id] or ""]
	if pic and pic ~= "" then
		new("ImageLabel", { Name = "Photo", BackgroundTransparency = 1, Image = pic, ScaleType = if shot then Enum.ScaleType.Crop else Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = if shot then UDim2.fromScale(1, 1) else UDim2.fromScale(0.94, 0.94), ZIndex = 3, Parent = box })
	else
		Pack.icon(JOB_ICON[id] or "jobs", size, { Name = "Drawing", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 3, Parent = box })
	end
end

function MenuPages.jobs(M: any)
	local win = M.window("JOBS")
	local JC = module("JobsClient")
	local J = Config.Jobs
	local JD = require(Shared:WaitForChild("JobsData")) :: any
	local JobRules = require(Shared:WaitForChild("JobRules")) :: any
	local mark = require(script.Parent:WaitForChild("GoalsClient")).mark
	local function state(): any
		return if JC then JC.getState() else {}
	end
	local function rankOf(st: any, id: string): number
		return (st.ranks and st.ranks[id]) or 1
	end
	local function payOf(st: any, job: any): string
		return UI.formatCash(JobRules.paycheck(J, job, rankOf(st, job.id), st.double))
	end
	local paints: { () -> () } = {}
	local function paintAll()
		for _, p in paints do
			p()
		end
	end

	-- the shelf: one row to push along on a phone, two rows on a PC
	local gap, edge = q(18, 9), math.ceil(Pack.K)
	local rows = q(2, 1)
	local cols = math.ceil(#J.List / rows)
	local cardH = math.floor((win.h - 2 * edge - q(0, 6) - (rows - 1) * gap) / rows)
	local cardW = if PHONE then 206 else math.floor((win.w - 2 * edge - (cols - 1) * gap) / cols)
	local shelf = new("ScrollingFrame", {
		Name = "Shelf",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.fromOffset(cols * (cardW + gap) - gap + 2 * edge, 0),
		ScrollingDirection = Enum.ScrollingDirection.X,
		ScrollBarThickness = q(0, 4),
		ScrollBarImageColor3 = Pack.SCROLL,
		ZIndex = 2,
		Parent = win.page,
	})
	local one: any = nil -- the open job's page
	local open: (any) -> ()
	local list = table.clone(J.List)
	local now = state().job
	table.sort(list, function(a, b) -- (your own job first)
		local x, y = a.id == now, b.id == now
		if x ~= y then
			return x
		end
		return table.find(J.List, a) < table.find(J.List, b)
	end)
	local later = Pack.later(shelf) -- (1 Jan 2027: the first cards at once, the rest over the next frames)
	for k, job in list do
		later(function()
		local c, r = (k - 1) % cols, (k - 1) // cols
		local b = Pack.card(Pack.LOOK.grey, { Name = job.id, Position = UDim2.fromOffset(edge + c * (cardW + gap), edge + r * (cardH + gap)), Size = UDim2.fromOffset(cardW, cardH), ZIndex = 2, Parent = shelf }, "TextButton")
		local low = q(104, 60)
		local box = new("Frame", { Name = "Picture", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -low), ZIndex = 3, Parent = b })
		jobPicture(box, job.id, q(150, 96))
		local title = line(b, job.name, 0, q(32, 18), nil, { Name = "Title", Position = UDim2.new(0, q(18, 10), 1, -low + q(6, 2)), Size = UDim2.new(1, -q(36, 20), 0, q(42, 24)) })
		Pack.fit(title, title.TextSize, q(20, 12))
		local pay = line(b, "", 0, q(30, 17), Pack.MONEY, { Name = "Pay", Position = UDim2.new(0, q(18, 10), 1, -q(50, 31)), Size = UDim2.new(1, -q(36, 20), 0, q(38, 22)) })
		local mine = mark(b, Pack.MONEY)
		local glow = new("ImageLabel", { Name = "Glow", BackgroundTransparency = 1, Image = Pack.IDS.soft, ImageColor3 = Pack.MONEY, ImageTransparency = 0.6, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.fromScale(1.3, 1), ZIndex = 2, Parent = box })
		table.insert(paints, function()
			local st = state()
			pay.Text = payOf(st, job) .. Strings.get("jobs.aMinute")
			mine.Visible = st.job == job.id
			glow.Visible = mine.Visible
		end)
		paints[#paints]()
		M.focus(b, function()
			open(job)
		end)
		end)
	end

	-- one job
	function open(job: any)
		if one then
			one:Destroy()
		end
		shelf.Visible = false
		Audio.ui("Open", 1.1)
		local f = new("Frame", { Name = "One", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = win.page })
		one = f
		local picW = math.floor(win.w * 0.5)
		local pic = Pack.card(Pack.LOOK.grey, { Name = "Big", Size = UDim2.fromOffset(picW, win.h), ZIndex = 2, Parent = f })
		local box = new("Frame", { Name = "Picture", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4), ZIndex = 3, Parent = pic })
		jobPicture(box, job.id, q(340, 150))
		local back = Pack.button("dark", "", q(24, 13), { Name = "Back", Position = UDim2.fromOffset(q(16, 8), q(16, 8)), Size = UDim2.fromOffset(q(64, 46), q(64, 46)), ZIndex = 6, Parent = pic })
		Pack.icon("left", q(38, 26), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 7, Parent = back })
		M.focus(back, function()
			Audio.ui("Close")
			one = nil
			f:Destroy()
			shelf.Visible = true
			paintAll()
		end)
		local side = new("Frame", { Name = "Side", BackgroundTransparency = 1, Position = UDim2.fromOffset(picW + q(34, 16), 0), Size = UDim2.new(1, -picW - q(34, 16), 1, 0), ZIndex = 3, Parent = f })
		local wide = { Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, q(70, 34)) }
		local name = line(side, job.name, 0, q(54, 27), nil, wide)
		Pack.fit(name, name.TextSize, q(28, 15))
		-- your rank as stars
		local y = q(86, 40)
		local stars = {}
		for i = 1, #job.ranks do
			stars[i] = Pack.icon("star", q(34, 19), { Name = "Star", Position = UDim2.fromOffset((i - 1) * q(42, 23), y), ZIndex = 4, Parent = side })
		end
		local rank = line(side, "", y, q(26, 14), SOFT, { Name = "Rank", Position = UDim2.fromOffset(#job.ranks * q(42, 23) + q(10, 5), y + q(4, 2)), Size = UDim2.new(1, -#job.ranks * q(42, 23) - q(10, 5), 0, q(34, 19)) })
		line(side, JD.What[job.id] or "", q(146, 70), q(28, 15), nil, { Name = "What", Position = UDim2.fromOffset(0, q(146, 70)), Size = UDim2.new(1, 0, 0, q(120, 58)), TextWrapped = true, TextYAlignment = TOP, TextTruncate = Enum.TextTruncate.None })
		local payY = q(290, 134)
		local pay = line(side, "", payY, q(46, 24), Pack.MONEY, { Name = "Pay", Position = UDim2.fromOffset(0, payY), Size = UDim2.new(0.62, 0, 0, q(60, 31)) })
		local h = q(84, 48)
		local go, goWord = Pack.button("go", "TAKE JOB", q(36, 19), { Name = "Take", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, h), ZIndex = 4, Parent = side })
		local quit = Pack.button("dark", "QUIT", q(30, 16), { Name = "Quit", AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.new(0.38, -q(7, 4), 0, h), ZIndex = 4, Visible = false, Parent = side })
		local v = JD.Vehicles[job.id]
		local function paint()
			if one ~= f then
				return
			end
			local st = state()
			local r = rankOf(st, job.id)
			for i, s in stars do
				s.ImageTransparency = if i <= r then 0 else 0.72
			end
			rank.Text = job.ranks[r]
			pay.Text = payOf(st, job) .. Strings.get("jobs.aMinute")
			local mine = st.job == job.id
			quit.Visible = mine
			go.Visible = not mine or v ~= nil
			go.Size = UDim2.new(if mine then 0.62 else 1, if mine then -q(7, 4) else 0, 0, h)
			quit.Size = UDim2.new(if v then 0.38 else 1, if v then -q(7, 4) else 0, 0, h)
			local says = if mine and v then "GET " .. v.label else "TAKE JOB"
			if go:GetAttribute("Says") ~= says then
				go:SetAttribute("Says", says)
				goWord.Text = says
			end
		end
		table.insert(paints, paint)
		M.focus(go, function()
			if not JC then
				return
			elseif state().job == job.id then
				local res = JC.call("vehicle")
				if type(res) == "table" and res.ok then
					UI.toast(v.label .. ": only you can drive it. It goes when you quit", Pack.GOLD)
					M.close()
				else
					Audio.ui("Error")
					UI.toast((type(res) == "table" and res.message) or "Try again", Pack.RED)
				end
				return
			end
			local res = M.job(job.id)
			if type(res) == "table" and res.ok then
				Audio.ui("Confirm")
				if job.kind == "post" and not res.base then
					UI.toast(job.name .. ": follow the gold waypoint to " .. job.where .. ". You're paid while you stand at your post", Pack.GOLD)
					M.close()
				elseif job.id == "police" then
					UI.toast("Catch wanted players: red stars on the map", Pack.GOLD)
				elseif job.kind == "work" then
					UI.toast(JD.What[job.id], Pack.GOLD)
				else
					UI.toast(job.name .. ": you're on the job. Follow the gold ring", Pack.GOLD)
				end
				if f.Parent then
					paintAll()
				end
			else
				Audio.ui("Error")
				UI.toast((type(res) == "table" and res.message) or "Try again", Pack.RED)
			end
		end)
		M.focus(quit, function()
			local res = if JC then JC.call("quit", job.id) else nil
			if type(res) == "table" and res.ok then
				Audio.ui("Close")
				UI.toast("You quit: " .. job.name)
				paintAll()
			else
				Audio.ui("Error")
				UI.toast((type(res) == "table" and res.message) or "Try again", Pack.RED)
			end
		end)
		paint()
	end
	M.onRefresh(paintAll)
	M.enterCards(shelf)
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
