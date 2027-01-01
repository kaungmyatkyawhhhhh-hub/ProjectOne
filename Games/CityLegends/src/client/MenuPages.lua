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
local JOB_ICON = { delivery = "parcel", taxi = "cars", bus = "bus", police = "star", tea = "cup", fuel = "fuel", dealer = "key", mall = "bag", cafe = "cup", epc = "bolt", fire = "flame", janitor = "house" }

function MenuPages.jobs(M: any)
	local win = M.window("JOBS")
	local JC = module("JobsClient")
	local J = Config.Jobs
	local JD = require(Shared:WaitForChild("JobsData")) :: any
	local JobRules = require(Shared:WaitForChild("JobRules")) :: any
	local gap = q(16, 8)
	local paints: { () -> () } = {}
	local function paintAll()
		for _, p in paints do
			p()
		end
	end
	-- (4 jobs in the release: one row of tall cards; more = two rows of small ones)
	local tall = #J.List <= 4
	-- (the one green button: the job he knows best, a new player the first; none while he has one)
	local function suggested(st: any): string?
		local best, top = nil, 0
		for _, job in J.List do
			local r = (st.ranks and st.ranks[job.id]) or 1
			if r > top then
				best, top = job.id, r
			end
		end
		return if st.job then nil else best
	end
	for k, job in J.List do
		local b = Pack.card(Pack.LOOK.grey, cell(k, 4, if tall then 1 else math.ceil(#J.List / 4), gap), "TextButton")
		b.Name = job.id
		b.Parent = win.page
		local title, rankLine, payLine, payWord, whatLine
		local here: any = nil
		if tall then
			-- (24 Dec) a studio photo of the work, the name, the pay as the biggest word, one short line
			local pic = Items.ART["job_" .. job.id] or ""
			local shot: any = if pic ~= "" then new("ImageLabel", { Name = "Photo", BackgroundTransparency = 1, Image = pic, ScaleType = Enum.ScaleType.Fit }) else Pack.icon(JOB_ICON[job.id] or "jobs", q(150, 62), {})
			shot.AnchorPoint, shot.Position, shot.ZIndex = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, q(18, 6)), 3
			if pic ~= "" then
				shot.Size = UDim2.new(1, -q(16, 6), 0, q(190, 92))
				Pack.float(shot, q(5, 2.5))
			end
			shot.Parent = b
			here = require(script.Parent:WaitForChild("GoalsClient")).mark(b, Pack.MONEY)
			here.Visible = false
			local top = q(216, 102)
			-- (one under the other, each as tall as its words: Burmese and the narrow phones take more lines)
			local words = new("Frame", { Name = "Words", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(q(12, 5), top), Size = UDim2.new(1, -q(24, 10), 1, -top - q(92, 51)), ZIndex = 3, Parent = b })
			new("UIListLayout", { Padding = UDim.new(0, q(8, 2)), SortOrder = Enum.SortOrder.LayoutOrder, Parent = words })
			local n = 0
			local function para(t: string, size: number, color: Color3?): any
				n += 1
				return line(words, t, 0, size, color, { TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, math.floor(size * 1.2)), LayoutOrder = n })
			end
			title = para(job.name, if PHONE and win.w < 690 then 16.5 else q(36, 19))
			payLine = para("", q(56, 28), Pack.MONEY)
			payWord = para("", q(22, 12))
			whatLine = para(JD.Short[job.id] or JD.What[job.id] or "", q(22, 12))
			rankLine = para("", q(21, 11.5), SOFT)
		else
			Pack.icon(JOB_ICON[job.id] or "jobs", q(76, 34), { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(14, 6), 0, q(14, 6)), ZIndex = 3, Parent = b })
			title = line(b, job.name, q(16, 7), q(28, 15.5), nil, { Size = UDim2.new(1, -q(116, 54), 0, q(36, 20)) })
			rankLine = line(b, "", q(54, 27), q(20, 12), SOFT, { Size = UDim2.new(1, -q(116, 54), 0, q(26, 16)) })
			payLine = line(b, "", q(96, 44), q(22, 12.5), Pack.MONEY)
			line(b, job.where, q(128, 60), q(19, 11.5))
			whatLine = line(b, JD.Short[job.id] or JD.What[job.id] or "", q(156, 75), q(18, 11.5))
		end
		title.Name = "Title"
		local low, h = q(14, 7), if tall then q(72, 42) else q(62, 34)
		local btn, set = plate(b, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -low, 1, -low), Size = UDim2.new(1, -2 * low, 0, h) }, if tall then q(30, 16.5) else q(28, 15))
		-- the job's vehicle (field jobs, on this job only): a button of its own, left of QUIT
		local v = JD.Vehicles[job.id]
		local vb: any = nil
		if v then
			vb = Pack.button("go", "GET " .. v.label, if tall then q(28, 15) else q(20, 12), { Name = "Vehicle", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, low, 1, if tall then -low - h - q(10, 6) else -low), Size = if tall then UDim2.new(1, -2 * low, 0, h) else UDim2.new(0.56, -low, 0, h), Visible = false, ZIndex = 5, Parent = b })
			M.press(vb, function()
				local res = JC and JC.call("vehicle")
				if type(res) == "table" and res.ok then
					UI.toast(v.label .. ": only you can drive it. It goes when you quit", Pack.GOLD)
					M.close()
				else
					UI.toast((type(res) == "table" and res.message) or "Try again", Pack.RED)
				end
			end)
		end
		table.insert(paints, function()
			local st = if JC then JC.getState() else {}
			local mine = st.job == job.id
			local r = (st.ranks and st.ranks[job.id]) or 1
			local rank = string.format("R%d/%d  %s", r, #job.ranks, job.ranks[r])
			rankLine.Text = if mine and tall then "WORKING" else rank
			rankLine.TextColor3 = if mine and tall then Pack.MONEY else SOFT
			local pay, per = UI.formatCash(JobRules.paycheck(J, job, r, st.double)), "a minute" .. (if st.double then " (Double Pay)" elseif job.kind == "post" then " at the post" else " + pay per task") -- (Config.Jobs.PaycheckSeconds: 60)
			payLine.Text = if tall then pay else pay .. " " .. per
			if tall then
				payWord.Text = per
				payWord.Visible = not (mine and v)
				here.Visible = mine
			end
			set(if mine then "QUIT" else "TAKE JOB", if suggested(st) == job.id then "gold" else "dark")
			if vb then
				vb.Visible = mine
				if tall then
					whatLine.Visible = not mine -- (the vehicle's button is there)
				else
					btn.Size = if mine then UDim2.new(0.44, -low - q(8, 4), 0, h) else UDim2.new(1, -2 * low, 0, h)
				end
			end
		end)
		M.focus(b, function()
			if not JC then
				return
			end
			local mine = JC.getState().job == job.id
			local res = JC.call(if mine then "quit" else "take", job.id)
			if type(res) == "table" and res.ok then
				if mine then
					UI.toast("You quit: " .. job.name)
				elseif job.kind == "post" then
					UI.toast(job.name .. ": follow the gold waypoint to " .. job.where .. ". You're paid while you stand at your post", Pack.GOLD)
					M.close()
				elseif res.base then
					-- (26 Dec) the server has put you at the job's base, in its car
					UI.toast(if job.id == "police" then "Catch wanted players: red stars on the map" elseif job.kind == "work" then JD.What[job.id] else job.name .. ": you're on the job. Follow the gold ring", Pack.GOLD)
					M.close()
				elseif job.id == "police" and (Driving.isDriving() or player.Character) then
					-- (24 Dec) already in the city: straight into the patrol car
					task.wait(0.3)
					local got = JC.call("vehicle")
					if type(got) == "table" and got.ok then
						UI.toast("Catch wanted players: red stars on the map", Pack.GOLD)
						M.close()
					else
						UI.toast((type(got) == "table" and got.message) or "Try again", Pack.RED)
					end
				else
					UI.toast(job.name .. ": you're on the job" .. (if v then ". Tap GET " .. v.label .. " for your vehicle" else ". Follow the gold ring"), Pack.GOLD)
				end
				if win.frame.Parent then
					paintAll()
				end
			else
				UI.toast((type(res) == "table" and res.message) or "Try again", Pack.RED)
			end
		end)
	end
	M.onRefresh(paintAll)
	M.enterCards(win.page)
end

---------------------------------------------------------------------
-- HOUSES (2026-11-04): the house standing in this server, your blueprints (the catalogue), the house settings (who can
-- come in, roommates, change house, garage, remove: HousingClient's house menu) and Legends Realty (fast travel). Reads the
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
	local PHOTO = { Blueprints = Items.ART.blueprints, ["House Settings"] = Items.ART.house_keys, ["Legends Realty"] = Items.ART.for_sale } :: { [string]: string? }
	local function card(name: string, look: string, icon: string, iconSize: number, pos: UDim2, size: UDim2, go: () -> ()): (any, any)
		local b = Pack.card(Pack.LOOK[look], { Name = name, Position = pos, Size = size, Parent = win.page }, "TextButton")
		Pack.icon(icon, iconSize, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(18, 8), 0, q(18, 8)), ZIndex = 3, Parent = b })
		if name == "My House" and Items.ART.menu_house ~= "" then
			b.Icon.Visible = false
			new("ImageLabel", { Name = "Photo", BackgroundTransparency = 1, Image = Items.ART.menu_house, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, q(62, 26)), Size = UDim2.new(1, -q(30, 12), 1, -q(330, 150)), ZIndex = 3, Parent = b })
		end
		local pic = PHOTO[name]
		if pic then
			local wide = name == "Legends Realty"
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

	-- LEGENDS REALTY (bottom right, wide): fast travel to the agency
	local realty = card("Legends Realty", "amber", "pin", q(110, 54), UDim2.new(0.4, gap, 0.5, gap / 2), UDim2.new(0.6, -gap, 0.5, -gap / 2), function()
		local r = M.travel("realty")
		if r and r.ok then
			M.close()
		else
			UI.toast((r and r.message) or "Can't travel right now", Pack.RED)
		end
	end)
	line(realty, "Buy a house, then claim a FOR SALE lot  ·  fast travel there", q(72, 34), q(21, 12.5), nil, { TextWrapped = true, TextYAlignment = TOP, TextTruncate = Enum.TextTruncate.None, Size = if PHOTO["Legends Realty"] then UDim2.new(0.6, -q(20, 10), 0, q(76, 50)) else UDim2.new(1, -q(180, 84), 0, q(76, 36)) })
	local _, setGo = plate(realty, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, low, 1, -low), Size = UDim2.fromOffset(q(360, 190), q(72, 40)) }, q(28, 15))
	setGo("FAST TRAVEL", "dark")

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
			mineWords.Text = "You don't own a house yet. Pick one at Legends Realty, then claim a lot."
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
