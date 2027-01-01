--[[
	RewardsClient (see server/Rewards.lua; owner, 2026-11-03: "Replace the casino with a rewards
	centre", "add wheel spin and super wheel spins too")
	  * the REWARDS READY row on the HUD (under the goal, only while something is ready): how many things
	    are ready; tap it for the rewards screen
	  * the rewards screen: a page per desk (DAILY, GIFTS, LEVELS, FRIENDS, CODES, PROPERTY,
	    ACHIEVEMENTS, SPIN, SUPER SPIN). The desks in Legends Rewards open their page; (25 Dec)
	    everything can be claimed anywhere: a player bought 5 spins and couldn't use them without driving there
	  * the spins: reels of prize cards that roll and stop on the prizes (SPIN one reel, SUPER SPIN
	    three, brighter), the odds (ODDS), BUY WITH CASH / BUY WITH ROBUX (hidden where Roblox
	    restricts paid random items, or until the owner adds the Robux products)
	  * a popup, a sound and the amount on every claim
	Drawn by PackKit like the other screens (24 Dec). The server decides everything. What is ready has its CLAIM (or the
	outline) and a red number on its page's tab; what is taken is quiet with a tick; what still takes time shows a clock.
	The streak's cards and the outline are GoalsClient's (days, mark).
]]

local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SocialService = game:GetService("SocialService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local Config = require(Shared:WaitForChild("Config"))
local Shop = require(Shared:WaitForChild("Shop"))
local Strings = require(Shared:WaitForChild("Strings"))
local Ask = require(script.Parent:WaitForChild("Ask"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local GoalsClient = require(script.Parent:WaitForChild("GoalsClient"))
local MarketKit = require(script.Parent:WaitForChild("MarketKit"))
local Items = require(script.Parent:WaitForChild("ShopItems"))
local PartArt = require(script.Parent:WaitForChild("PartArt"))

local RewardsClient = {}

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local Theme = Config.Theme
local kit = UI.kit
local new, tween = kit.new, kit.tween

local GOLD = Pack.GOLD -- (legendary wins only)
local WIN = Theme.Money
local call: RemoteFunction? = nil
local state: { [string]: any }? = nil
local stateAt = 0

local pill: any = nil
local pillText: TextLabel? = nil

local screen: Frame? = nil
local screenTab = "daily"
local refreshScreen: (() -> ())? = nil
local spinning = false
local previewSpin: (() -> ())? = nil -- (Studio previews: the open spin page's SPIN)

-- (24 Dec) a phone shows the first five or six and the rest by scrolling: the spins stand near the top
local TABS = {
	{ "daily", "DAILY" },
	{ "gifts", "GIFTS" },
	{ "wheel", "SPIN" },
	{ "super", "SUPER SPIN" },
	{ "levels", "LEVELS" },
	{ "friends", "FRIENDS" },
	{ "codes", "CODES" },
	{ "property", "PROPERTY" },
	{ "achievements", "ACHIEVE" },
}

local function clock(secs: number): string
	secs = math.max(0, math.floor(secs))
	local d = math.floor(secs / 86400)
	local h = math.floor(secs % 86400 / 3600)
	local m = math.floor(secs % 3600 / 60)
	local s = secs % 60
	if d > 0 then
		return string.format("%dd %dh", d, h)
	end
	return if h > 0 then string.format("%d:%02d:%02d", h, m, s) else string.format("%d:%02d", m, s)
end

local function left(secs: number?): number
	return (secs or 0) - (os.clock() - stateAt)
end

-- the claims waiting on each page (counted like the server's `ready`)
local function waiting(st: any): { [string]: number }
	local n: { [string]: number } = {}
	local function add(id: string, on: any)
		if on then
			n[id] = (n[id] or 0) + 1
		end
	end
	add("daily", st.daily and left(st.daily.readyIn) <= 0)
	for _, p in st.gifts.play do
		add("gifts", not p.got and left(p.readyIn) <= 0)
	end
	add("gifts", left(st.gifts.weeklyIn) <= 0)
	add("gifts", st.gifts.returnReady)
	add("levels", #st.levels.list > 0)
	add("friends", st.friends.friendReady)
	add("friends", st.friends.invites > 0)
	add("friends", st.friends.groupReady)
	for _, r in st.property.rent do
		if left(r.readyIn) <= 0 then
			add("property", true)
			break
		end
	end
	for id, w in st.wheels do
		add(id, left(w.freeIn) <= 0 or (w.spins or 0) > 0)
	end
	return n
end

-- (1 Jan 2027: one question at a time; the server refuses two within 0.35 s)
local asking, lastAsk = false, -9
local function invoke(what: string, arg: any?): any
	if what == "state" then
		return Ask.any(call, what, arg)
	end
	while asking or os.clock() - lastAsk < 0.45 do
		task.wait()
	end
	asking, lastAsk = true, os.clock()
	local result = Ask.any(call, what, arg)
	asking = false
	return result
end

local setState: (any) -> ()
local redraw: () -> ()
local shownKey: (any) -> string

local function cheer(title: string, amount: number, big: boolean?)
	UI.popup(title, amount, WIN)
	Audio.cutUp(if big then 12 else 6, "REWARD")
	if big then
		UI.flash(GOLD)
	end
end

-- (1 Jan 2027, owner: "claiming things ... takes time") the gifts whose amount the state already tells: FAST marks one as taken in a state
-- and says what it pays (nil: it isn't waiting there). Only what is shown: the server alone pays, and its answer puts it right
local FAST: { [string]: (any, any) -> (number?, string?, boolean?) } = {
	play = function(st, i)
		local p = st.gifts.play[i]
		if not p or p.got or p.readyIn > 0 then
			return nil -- (our own clock ran out: the server has to say it)
		end
		p.got = true
		return p.cash, p.minutes .. " MINUTE GIFT"
	end,
	weekly = function(st)
		if st.gifts.weeklyIn > 0 then
			return nil
		end
		st.gifts.weeklyIn = Config.Rewards.WeeklyEvery + os.clock() - stateAt
		return st.gifts.weekly, "WEEKLY GIFT"
	end,
	welcome = function(st)
		if not st.gifts.returnReady then
			return nil
		end
		st.gifts.returnReady = false
		return st.gifts.returnCash, "WELCOME BACK"
	end,
	levels = function(st)
		local lv, chest = st.levels, false
		if #lv.list == 0 then
			return nil
		end
		for _, l in lv.list do
			chest = chest or l.chest > 0
		end
		local total = lv.total
		lv.list, lv.total = {}, 0
		return total, if chest then "LEVEL CHEST" else "LEVEL REWARDS", chest
	end,
	friend = function(st)
		local f = st.friends
		if not f.friendReady or f.friendTaken then
			return nil
		end
		f.friendReady, f.friendTaken = false, true
		return f.friendCash, "FRIEND BONUS"
	end,
	invite = function(st)
		local f = st.friends
		local n = f.invites
		if n <= 0 then
			return nil
		end
		f.invites = 0
		return f.inviteCash * n, "INVITE GIFT"
	end,
	group = function(st)
		local f = st.friends
		if not f.groupReady or f.groupGot then
			return nil
		end
		f.groupReady, f.groupGot = false, true
		return f.groupCash, "GROUP GIFT"
	end,
}
local pending: { { what: string, arg: any } } = {} -- (asked for, not answered yet: a state from the server meanwhile still has them waiting)
local function applied(st: any): any
	for _, p in pending do
		if FAST[p.what](st, p.arg) then
			st.ready = math.max(0, (st.ready or 0) - 1)
		end
	end
	return st
end
local function quick(what: string, arg: any?): boolean
	local st = state :: any
	local amount, title, big = nil, nil, nil
	if st then
		amount, title, big = FAST[what](st, arg)
	end
	if not amount then
		return false
	end
	st.ready = math.max(0, (st.ready or 0) - 1)
	local mine = { what = what, arg = arg }
	table.insert(pending, mine)
	redraw()
	cheer(title :: string, amount, big)
	task.spawn(function()
		local result: any = nil
		for _ = 1, 4 do
			result = invoke(what, arg)
			if type(result) ~= "table" or result.ok or result.state then
				break
			end
			task.wait(0.5) -- ("One moment...")
		end
		local ok = type(result) == "table" and result.ok
		local now = if type(result) == "table" then result.state else nil
		if type(now) ~= "table" then
			local r = invoke("state")
			now = if type(r) == "table" then r.state else nil
		end
		table.remove(pending, table.find(pending, mine) or 0)
		if type(now) == "table" and not (ok and screen and shownKey(applied(now)) == shownKey(state)) then -- (as shown already: not drawn twice)
			setState(now)
		end
		if not ok then
			UI.toast(if type(result) == "table" then tostring(result.message or "Not ready yet") else "Couldn't reach the server: try again", if type(result) == "table" then Theme.Warning else Theme.Danger)
		end
	end)
	return true
end

-- a claim: ask, then a popup, a sound and the amount (or why not)
local slow = false
local function claim(what: string, arg: any?): any
	if FAST[what] and quick(what, arg) then
		return nil
	end
	if slow then
		UI.toast("One moment...", Theme.Warning)
		return nil
	end
	slow = true
	local result = invoke(what, arg)
	slow = false
	if type(result) ~= "table" then
		UI.toast("Couldn't reach the server: try again", Theme.Danger)
		return nil
	end
	if type(result.state) == "table" then
		setState(result.state)
	end
	if not result.ok then
		UI.toast(tostring(result.message or "Not ready yet"), Theme.Warning)
		return result
	end
	if not result.quiet then
		local title = if type(result.what) == "string" then result.what elseif what == "daily" then "DAY " .. tostring(result.day) .. " STREAK" else "REWARD"
		if type(result.car) == "string" then
			UI.popup(title, 0, WIN)
			UI.toast("The " .. result.car .. " is yours! It's in your CARS", GOLD)
		else
			cheer(title, tonumber(result.amount) or 0, result.big)
			return result
		end
		Audio.cutUp(if result.big then 12 else 6, "REWARD")
		if result.big then
			UI.flash(GOLD)
		end
	end
	return result
end
-- (1 Jan 2027) a button whose answer only the server knows: "..." on it from the press on
local function during(word: any, ask: () -> ())
	local was = word.Text
	word.Text = "..."
	ask()
	if word.Parent then
		word.Text = was
	end
end

---------------------------------------------------------------------
-- The HUD row under the goal (24 Dec): only when a reward is ready, and not together with the daily streak's
-- row (one at a time). The Menu tile's red number counts them too; the countdown is on the rewards screen
---------------------------------------------------------------------
local function buildPill()
	local p, one, two = UI.giftRow("RewardsPill", 3, function()
		RewardsClient.open(nil)
	end)
	one.Text = "REWARDS"
	two.Text = "CLAIM"
	pill, pillText = p, one
end

local shownReady = -1
local function refreshPill()
	local st = state
	local p = pill
	if not (p and st) then
		return
	end
	local ready = st.ready or 0
	if ready ~= shownReady then
		shownReady = ready
		UI.setReady("rewards", ready)
		local text = pillText :: TextLabel
		text.Text = if ready > 0 then string.format("REWARDS READY  ·  %d", ready) else "REWARDS"
	end
	-- (phones: on foot only, in the car it would sit over the pedals)
	local show = ready > 0 and not UI.goalsReady and not (UI.isTouch and Driving.isDriving())
	if p:GetAttribute("Want") ~= show then
		p:SetAttribute("Want", show) -- (the calm HUD may hide it meanwhile: only write a change)
		p.Visible = show
	end
end

---------------------------------------------------------------------
-- The screen's pages
---------------------------------------------------------------------
-- (24 Dec) everything is drawn by PackKit: phones at 390 high, PC at 900 (as the Goals screen)
local function q(pc: number, ph: number): number
	return if Pack.phone then ph else pc
end
local LEFT, RIGHT, CENTER = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right, Enum.TextXAlignment.Center
local GREY = Color3.fromRGB(196, 201, 207)
local BTN = q(84, 48) -- the button along the bottom of a page (phones: 46 is a finger's 44 px at the smallest)
local ROW, ROW_GAP = q(92, 54), q(12, 6)
local bodyW, bodyH = 0, 0 -- the room a page has (set when the screen opens)
local screenK = 1 -- the window's scale (CanvasPosition counts screen px)
local mark = GoalsClient.mark

-- words that a clock writes: only when they change (each write is translated and measured again)
local said: { [any]: string } = setmetatable({}, { __mode = "k" }) :: any
local function say(l: any, t: string)
	if said[l] ~= t then
		said[l] = t
		l.Text = t
	end
end

-- words that wrap
local function text(parent: Instance, t: string, size: number, color: Color3?, props: { [string]: any }?, outline: number?): any
	local l = Pack.text(t, size, outline or 0, { TextColor3 = color or Pack.WHITE, TextXAlignment = LEFT, TextWrapped = true, ZIndex = 3 })
	for k, v in props or {} do
		l[k] = v
	end
	l.Parent = parent
	return l
end
-- one line, smaller instead of cut
local function line(parent: Instance, t: string, size: number, color: Color3?, props: { [string]: any }?, outline: number?): any
	local l = text(parent, t, size, color, props, outline)
	Pack.fitLine(l, function()
		return Pack.textSize(size)
	end, q(14, 9))
	return l
end
-- a button of the kit whose words shrink to fit
local function press(style: string, words: string, size: number, props: { [string]: any }): (any, any)
	local b, word = Pack.button(style, words, size, props)
	word.Position = UDim2.fromOffset(q(10, 5), 0)
	word.Size = UDim2.new(1, -q(20, 10), 1, 0)
	Pack.fitLine(word, function()
		return Pack.textSize(size)
	end, q(14, 9))
	b.Activated:Connect(Audio.click)
	return b, word
end
-- a green button that is off: the same button in grey
local function lit(b: any, word: any, on: boolean, style: string?)
	Pack.paint(b, if on then style or "go" else "off")
	word.TextColor3 = if on then Pack.WHITE else Color3.fromRGB(204, 210, 220) -- (the words of every button that is off)
end
-- the big button along the bottom of a page
local function wide(parent: Instance, words: string, on: boolean): (any, any)
	local b, word = press("green", words, q(36, 19), { Name = "Main", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, BTN), ZIndex = 2, Parent = parent })
	lit(b, word, on)
	return b, word
end
-- a list that scrolls, from y down to `low` px over the bottom
local function scroller(parent: Instance, y: number, low: number, high: number): any
	return new("ScrollingFrame", { Name = "List", Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 1, -y - low), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = q(10, 5), ScrollBarImageColor3 = Pack.SCROLL, ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.fromOffset(0, high), ZIndex = 2, Parent = parent })
end
local QUIET = 0.45 -- how see-through a claimed thing is
local function row(parent: Instance, y: number, h: number, done: boolean?): any
	local bar = if parent:IsA("ScrollingFrame") then q(20, 10) else 0 -- (room for the scroll bar)
	return Pack.piece("tile", nil, { Name = "Row", Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, -bar, 0, h), ImageTransparency = if done then QUIET else 0, ZIndex = 2, Parent = parent })
end

-- a row: its icon, a title, a line under it, the amount, and at its end what is the matter: CLAIM, a clock (`wait` = the
-- seconds left at the state) or a tick (taken: the whole row is quiet). `refill` = seconds, told in the line. Returns what keeps its clock right
type RowOf = { icon: string, photo: string?, title: string?, sub: string?, refill: number?, amount: string?, wait: number?, done: boolean?, off: boolean?, claim: (() -> ())? }
local function infoRow(parent: Instance, y: number, h: number, o: RowOf): (() -> ())?
	-- (25 Dec: a card, not the buttons' tile, which looked like something to press; a photo when there is one)
	local bar = if parent:IsA("ScrollingFrame") then q(20, 10) else 0
	local r = Pack.card(Pack.LOOK[if o.done then "dark" elseif o.claim then "green" else "grey"], { Name = "Row", Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, -bar, 0, h), ZIndex = 2, Parent = parent })
	local dim = if o.done then QUIET else 0
	local pad, ic = q(20, 10), if o.photo then math.min(h - q(8, 4), q(96, 56)) else q(50, 27)
	if o.photo then
		new("ImageLabel", { Name = "Photo", BackgroundTransparency = 1, Image = Items.ART[o.photo], ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, pad + ic * 0.55, 0.5, 0), Size = UDim2.fromOffset(ic, ic), ImageTransparency = dim, ZIndex = 3, Parent = r })
	else
		Pack.icon(o.icon, ic, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, pad + ic * 0.55, 0.5, 0), ImageTransparency = dim, ZIndex = 3, Parent = r })
	end
	local x = pad + ic * 1.1 + pad
	-- the end of the row, the amount left of it
	local bw = if o.claim or o.wait or o.done then q(180, 92) else 0
	local aw = if o.amount then q(190, 86) else 0
	local tick: (() -> ())? = nil
	if o.claim then
		local b = press("go", "CLAIM", q(27, 15), { Name = "Claim", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -q(11, 4), 0.5, 0), Size = UDim2.fromOffset(bw, math.min(h - q(22, 8), q(84, 48))), ZIndex = 3, Parent = r })
		b.Activated:Connect(o.claim)
	elseif o.done then
		Pack.icon("check", q(42, 22), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -bw / 2 - q(11, 4), 0.5, 0), ImageTransparency = dim, ZIndex = 3, Parent = r })
	elseif o.wait then
		local ci = q(32, 17)
		Pack.icon("clock", ci, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(1, -bw + q(4, 2), 0.5, 0), ImageColor3 = GREY, ZIndex = 3, Parent = r })
		local t = line(r, clock(left(o.wait)), q(25, 13.5), GREY, { Name = "Clock", Position = UDim2.new(1, -bw + q(4, 2) + ci * 1.35, 0, 0), Size = UDim2.new(0, bw - ci * 1.35 - q(16, 8), 1, 0) })
		tick = function()
			say(t, clock(left(o.wait)))
		end
	end
	if o.amount then
		line(r, o.amount, q(28, 15), if o.done then Pack.WHITE elseif o.off then Theme.SubText else Pack.MONEY, { TextTransparency = dim, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -bw - pad * (if bw > 0 then 1.5 else 1), 0, 0), Size = UDim2.new(0, aw, 1, 0) })
	end
	-- the words: the title over the row's middle, what explains it under that
	local room = -x - bw - aw - pad * 2.5
	local th, size = q(36, 19), q(21, 12)
	local sub = if o.refill then "Refills in " .. clock(left(o.refill)) else o.sub
	if o.title then
		line(r, o.title, q(27, 14.5), nil, { TextTransparency = dim, Position = if sub then UDim2.new(0, x, 0.5, -th) else UDim2.fromOffset(x, 0), Size = if sub then UDim2.new(1, room, 0, th) else UDim2.new(1, room, 1, 0) })
	end
	if sub then
		local top = if o.title then math.floor(h / 2) + q(3, 1) else q(8, 4)
		local s = text(r, sub, size, GREY, { FontFace = Pack.FONT_BOLD, TextTransparency = dim, TextYAlignment = if o.title then Enum.TextYAlignment.Top else Enum.TextYAlignment.Center, Position = UDim2.fromOffset(x, top), Size = UDim2.new(1, room, 1, -top - q(6, 3)) })
		Pack.fit(s, Pack.textSize(size), q(14, 9))
		if o.refill then
			tick = function()
				say(s, "Refills in " .. clock(left(o.refill)))
			end
		end
	end
	return tick
end
-- several rows' clocks in one
local function together(ticks: { () -> () }): () -> ()
	return function()
		for _, t in ticks do
			t()
		end
	end
end

local function pageDaily(body: Frame): (() -> ())?
	local st = state :: any
	local s = st.daily
	if not s then
		text(body, "Loading...", q(26, 14), GREY, { TextXAlignment = CENTER })
		return nil
	end
	-- (the same seven cards as GOALS > STREAK)
	local days = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -BTN - q(76, 38)), Parent = body })
	local outline = GoalsClient.days(days, s)
	text(body, "Come back every day. Day 7 gives you a free car, or cash if you own it.\nMiss more than 2 days and the streak starts again at day 1.", q(21, 11.5), nil, { TextXAlignment = CENTER, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -BTN - q(6, 3)), Size = UDim2.new(1, 0, 0, q(64, 32)) })
	local b, word = wide(body, "", true)
	local busy, on = false, true
	local function tick()
		local l = left(s.readyIn)
		local now = l <= 0 and not busy
		if now ~= on then
			on = now
			lit(b, word, on)
		end
		outline(l <= 0)
		say(word, if busy then "..." elseif l > 0 then "DAY " .. s.day .. " READY IN " .. clock(l) else "CLAIM DAY " .. s.day)
	end
	b.Activated:Connect(function()
		if busy or left(s.readyIn) > 0 then
			return
		end
		busy = true
		tick()
		claim("daily")
		busy = false
	end)
	tick()
	return tick
end

local function pageGifts(body: Frame): (() -> ())?
	local g = (state :: any).gifts
	local played = line(body, "", q(21, 12), GREY, { Size = UDim2.new(1, 0, 0, q(30, 17)) })
	-- what is ready first, then what still takes time, the taken ones last
	local ready: { RowOf }, later: { RowOf }, done: { RowOf } = {}, {}, {}
	if g.returnReady then
		table.insert(ready, { icon = "gift", photo = "cash3", title = "WELCOME BACK", sub = "For coming back after a week away", amount = "+" .. UI.formatCash(g.returnCash), claim = function()
			claim("welcome")
		end })
	end
	for i, p in g.play do
		local o: RowOf = { icon = "steer", photo = if i <= 2 then "cash1" elseif i <= 4 then "cash2" else "cash3", title = p.minutes .. " MINUTES PLAYED", amount = "+" .. UI.formatCash(p.cash) }
		if p.got then
			o.done, o.sub = true, "Taken today"
			table.insert(done, o)
		elseif left(p.readyIn) <= 0 then
			o.claim = function()
				claim("play", i)
			end
			table.insert(ready, o)
		else
			o.wait = p.readyIn
			table.insert(later, o)
		end
	end
	local weekly: RowOf = { icon = "day", photo = "cash4", title = "WEEKLY GIFT", amount = "+" .. UI.formatCash(g.weekly) }
	if left(g.weeklyIn) <= 0 then
		weekly.sub = "Ready: once every 7 days"
		weekly.claim = function()
			claim("weekly")
		end
		table.insert(ready, weekly)
	else
		weekly.wait = g.weeklyIn
		table.insert(later, weekly)
	end
	local top = q(40, 23)
	local list = scroller(body, top, 0, (#ready + #later + #done) * (ROW + ROW_GAP) - ROW_GAP)
	local ticks = {
		function()
			say(played, "PLAYTIME TODAY: " .. clock(g.playSecs - left(0)) .. "  ·  the gifts start again every day")
		end,
	}
	local y = 0
	for _, group in { ready, later, done } do
		for _, o in group do
			local tick = infoRow(list, y, ROW, o)
			if tick then
				table.insert(ticks, tick)
			end
			y += ROW + ROW_GAP
		end
	end
	return together(ticks)
end

-- a plain row of a long list: an icon (a tick, a chest, a lock), the words, the money at the right
local LINE_H, LINE_GAP = q(66, 38), q(10, 5)
local function listRow(list: Instance, i: number, icon: string?, words: string, amount: string, done: boolean): any
	local r = row(list, (i - 1) * (LINE_H + LINE_GAP), LINE_H, done)
	local pad, aw, ic = q(20, 10), q(210, 104), q(34, 18)
	local dim = if done then QUIET else 0
	if icon then
		Pack.icon(icon, ic, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, pad + ic / 2, 0.5, 0), ImageTransparency = dim, ZIndex = 3, Parent = r })
	end
	local x = pad + ic + q(18, 9)
	line(r, words, q(25, 13.5), nil, { TextTransparency = dim, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -x - aw - 2 * pad, 1, 0) })
	line(r, amount, q(27, 14.5), if done then Pack.WHITE else Pack.MONEY, { TextTransparency = dim, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -pad, 0, 0), Size = UDim2.new(0, aw, 1, 0) })
	return r
end

local function pageLevels(body: Frame): (() -> ())?
	local lv = (state :: any).levels
	local head = q(64, 34)
	text(body, string.format("Every level you reach pays %s x the level here, and every %dth level opens a chest of %s x the level.", UI.formatCash(lv.cash), lv.every, UI.formatCash(lv.chest)), q(21, 12), GREY, { TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, 0, 0, head) })
	-- (nothing waiting: the next levels and what they will pay, locked)
	local n = #lv.list
	local rows = lv.list
	if n == 0 then
		rows = {}
		for l = lv.level + 1, lv.level + lv.every do
			table.insert(rows, { level = l, cash = lv.cash * l, chest = if l % lv.every == 0 then lv.chest * l else 0 })
		end
	end
	local list = scroller(body, head + q(6, 3), BTN + q(14, 7), #rows * (LINE_H + LINE_GAP) - LINE_GAP)
	for i, l in rows do
		local chest = l.chest > 0
		listRow(list, i, if chest then "crate" elseif n == 0 then "lock" else "upgrade", "LEVEL " .. l.level .. (if chest then "   ·   CHEST" else ""), "+" .. UI.formatCash(l.cash + l.chest), n == 0)
	end
	local b = wide(body, if n > 0 then "CLAIM " .. UI.formatCash(lv.total) else "NOTHING TO CLAIM", n > 0)
	if n > 0 then
		b.Activated:Connect(function()
			claim("levels")
		end)
	end
	return nil
end

local function pageFriends(body: Frame): (() -> ())?
	local f = (state :: any).friends
	local rows: { RowOf } = {
		{ icon = "player", photo = "cash1", title = "FRIEND BONUS", done = f.friendTaken, sub = if f.friendTaken then "Taken today" elseif f.friendReady then "A friend is in your server" else "Play in the same server as a friend (once a day)", amount = "+" .. UI.formatCash(f.friendCash), claim = if f.friendReady and not f.friendTaken then function()
			claim("friend")
		end else nil },
		{ icon = "chat", photo = "cash2", title = "INVITE GIFT", sub = if f.invites > 0 then "Your friend joined from your invite" else "Invite a friend: when they join for the first time, you both get this", amount = "+" .. UI.formatCash(f.inviteCash), claim = if f.invites > 0 then function()
			claim("invite")
		end else nil },
	}
	if f.group then
		table.insert(rows, { icon = "star", photo = "cash3", title = "GROUP GIFT", done = f.groupGot, sub = if f.groupReady or f.groupGot then "Thanks for joining the group" else "Join the game's group on Roblox (one time)", amount = "+" .. UI.formatCash(f.groupCash), claim = if f.groupReady and not f.groupGot then function()
			claim("group")
		end else nil })
	end
	-- (25 Dec) tall cards side by side: a photo, what it is, how to get it, what it pays
	local gap = q(16, 8)
	local w, h = math.floor((bodyW - (#rows - 1) * gap) / #rows), bodyH - BTN - gap
	local any = false
	for i, o in rows do
		local c = Pack.card(Pack.LOOK[if o.done then "dark" elseif o.claim then "green" else "cyan"], { Name = "Gift" .. i, Position = UDim2.fromOffset((i - 1) * (w + gap), 0), Size = UDim2.fromOffset(w, h), Parent = body })
		local dim, side = if o.done then QUIET else 0, q(22, 10)
		local low = if o.claim then q(84, 48) + q(12, 6) else 0 -- (the CLAIM button's room)
		local photoH = h - q(228, 118) - low
		new("ImageLabel", { Name = "Photo", BackgroundTransparency = 1, Image = Items.ART[o.photo :: string], ScaleType = Enum.ScaleType.Fit, ImageTransparency = dim, Position = UDim2.fromOffset(side, q(14, 7)), Size = UDim2.new(1, -2 * side, 0, photoH), ZIndex = 3, Parent = c })
		local y = q(14, 7) + photoH + q(6, 3)
		line(c, o.title :: string, q(30, 15.5), nil, { TextXAlignment = CENTER, TextTransparency = dim, Position = UDim2.fromOffset(side, y), Size = UDim2.new(1, -2 * side, 0, q(38, 20)) }, q(7, 4))
		local s = text(c, o.sub :: string, q(21, 12), nil, { FontFace = Pack.FONT_BOLD, TextXAlignment = CENTER, TextTransparency = dim, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(side, y + q(42, 22)), Size = UDim2.new(1, -2 * side, 0, q(82, 44)) })
		Pack.fit(s, Pack.textSize(q(21, 12)), q(14, 9))
		line(c, o.amount :: string, q(34, 18), if o.done then nil else Pack.MONEY, { TextXAlignment = CENTER, TextTransparency = dim, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, side, 1, -q(12, 5) - low), Size = UDim2.new(1, -2 * side, 0, q(42, 21)) }, q(7, 4))
		if o.done then
			Pack.icon("check", q(64, 34), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, q(14, 7) + photoH / 2), ZIndex = 4, Parent = c })
		elseif o.claim then
			local b = press("go", "CLAIM", q(30, 16), { Name = "Claim", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -q(12, 5)), Size = UDim2.new(1, -2 * side, 0, q(84, 48)), ZIndex = 3, Parent = c })
			b.Activated:Connect(o.claim)
			any = true
		end
	end
	-- (one green thing to press: the claim, when there is one)
	local inv = press(if any then "dark" else "go", "INVITE FRIENDS", q(36, 19), { Name = "Invite", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, BTN), Parent = body })
	inv.Activated:Connect(function()
		local ok, can = pcall(function()
			return SocialService:CanSendGameInviteAsync(player)
		end)
		if ok and can then
			pcall(function()
				SocialService:PromptGameInvite(player)
			end)
		else
			UI.toast("Invites aren't available right now", Theme.Warning)
		end
	end)
	return nil
end

local function pageCodes(body: Frame): (() -> ())?
	-- (25 Dec) the field first (a phone's keyboard covers the lower half), then the button, then what codes are, with a photo
	local fieldH, gap = q(104, 54), q(14, 7)
	local field = Pack.card(Pack.LOOK.dark, { Name = "Field", Size = UDim2.new(1, 0, 0, fieldH), Parent = body }) -- (dark, sunk: not a button)
	local cardY = fieldH + BTN + 2 * gap
	local about = Pack.card(Pack.LOOK.cyan, { Name = "About", Position = UDim2.fromOffset(0, cardY), Size = UDim2.new(1, 0, 1, -cardY), Parent = body })
	new("ImageLabel", { Name = "Photo", BackgroundTransparency = 1, Image = Items.ART.cash3, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, q(24, 12), 0.5, 0), Size = UDim2.new(0.36, 0, 1, -q(24, 12)), ZIndex = 3, Parent = about })
	text(about, "Got a code? Type it here (it works once). New codes come with updates.", q(28, 15), nil, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.36, q(56, 28), 0.5, 0), Size = UDim2.new(0.64, -q(80, 40), 1, -q(24, 12)) })
	Pack.icon("ticket", q(60, 31), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, q(24, 12), 0.5, 0), ImageColor3 = GREY, ZIndex = 3, Parent = field })
	local box: TextBox = new("TextBox", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = Strings.get("rew.enterCode"), -- (LangUI leaves text boxes alone)
		PlaceholderColor3 = Theme.SubText,
		TextColor3 = Pack.WHITE,
		FontFace = Pack.FONT,
		TextSize = Pack.textSize(q(40, 21)),
		ClearTextOnFocus = false,
		ZIndex = 3,
		Parent = field,
	})
	box:GetPropertyChangedSignal("Text"):Connect(function()
		local clean = string.upper((string.gsub(box.Text, "[^%w]", "")))
		if #clean > 20 then
			clean = string.sub(clean, 1, 20)
		end
		if clean ~= box.Text then
			box.Text = clean
		end
	end)
	local b, word = press("off", "REDEEM", q(36, 19), { Name = "Redeem", Position = UDim2.fromOffset(0, fieldH + gap), Size = UDim2.new(1, 0, 0, BTN), Parent = body })
	local function typed()
		lit(b, word, #box.Text >= 4)
	end
	box:GetPropertyChangedSignal("Text"):Connect(typed)
	typed()
	local busy = false
	b.Activated:Connect(function()
		if busy or #box.Text < 4 then
			return
		end
		busy = true
		during(word, function()
			local r = claim("code", box.Text)
			if type(r) == "table" and r.ok then
				box.Text = ""
			end
		end)
		busy = false
	end)
	return nil
end

local function pageProperty(body: Frame): (() -> ())?
	local p = (state :: any).property
	local rows: { RowOf } = {}
	local anyReady = false
	if #p.rent == 0 then
		table.insert(rows, { icon = "house", photo = "house_keys", sub = "No penthouse yet. A penthouse's wall safe pays rent every day: collect it here or at the safe." })
	end
	for _, r in p.rent do
		local isReady = left(r.readyIn) <= 0
		anyReady = anyReady or isReady
		table.insert(rows, { icon = "house", photo = "house_keys", title = r.name, sub = if isReady then "The safe is full" else nil, refill = if isReady then nil else r.readyIn, amount = "+" .. UI.formatCash(r.rent), off = not isReady })
	end
	local suite = p.suite
	table.insert(rows, { icon = "key", photo = "house_keys", title = "HOTEL SUITE", sub = if suite then suite.name .. " pays " .. UI.formatCash(suite.perMinute) .. " every minute you play, straight into your cash" else "Buy a suite at the Novotel Yangon Max: it pays every minute you play" })
	local h = q(110, 62)
	local list = scroller(body, 0, BTN + q(14, 7), #rows * (h + ROW_GAP) - ROW_GAP)
	local ticks = {}
	for i, o in rows do
		local tick = infoRow(list, (i - 1) * (h + ROW_GAP), h, o)
		if tick then
			table.insert(ticks, tick)
		end
	end
	local b, word = wide(body, if anyReady then "COLLECT RENT" else "NO SAFE READY", anyReady)
	if anyReady then
		b.Activated:Connect(function()
			during(word, function()
				claim("rent")
			end)
		end)
	end
	return together(ticks)
end

local function pageAchievements(body: Frame): (() -> ())?
	local a = (state :: any).achievements
	if not a then
		return nil
	end
	line(body, string.format("LEGENDS PATH: %d OF %d DONE  ·  each goal pays the moment you finish it", a.done, a.total), q(21, 12), GREY, { Size = UDim2.new(1, 0, 0, q(30, 17)) })
	local list = scroller(body, q(40, 23), 0, #a.path * (LINE_H + LINE_GAP) - LINE_GAP)
	local first: number? = nil
	for i, g in a.path do
		if not g.done then
			first = i
			break
		end
	end
	if first then
		list.CanvasPosition = Vector2.new(0, math.max(0, (first - 2) * (LINE_H + LINE_GAP)) * screenK)
	end
	Pack.rows(list, #a.path, LINE_H + LINE_GAP, bodyH, screenK, function(i)
		local g = a.path[i]
		local r = listRow(list, i, if g.done then "check" else "flag", g.text, "+" .. UI.formatCash(g.cash), g.done)
		if i == first then
			mark(r)
		end
	end)
	return nil
end

-- the spins (owner, 2026-11-03: reels of prize cards like a wheelspin, the SUPER one more exciting):
-- columns of cards that roll and stop one after the other on the prizes the server picked
local CARD_H, CARD_GAP = q(116, 60), q(10, 5)
local STRIP = 34 -- cards in a rolling strip (the prize is the last but two)

local function cashText(n: number): string
	if n >= 1000000 then
		return string.format("$%gM", n / 1000000)
	elseif n >= 1000 then
		return string.format("$%gK", n / 1000)
	end
	return UI.formatCash(n)
end

-- the best prize of a wheel (the only gold one): the rarest of its odds, but a part has its rarity's colour already
local function bestOf(odds: { any }): any
	local best: any = nil
	for _, o in odds do
		if o.part == nil and (best == nil or o.percent < best.percent) then
			best = o
		end
	end
	return best
end
-- a won car's photo by its name, when it has one
local function wonCar(name: string, props: { [string]: any }): any
	for _, spec in Cars.List do
		if spec.Name == name then
			return MarketKit.photo(spec.Id, nil, props)
		end
	end
	return nil
end

local CAR_PHOTO = "rbxassetid://70548021556826" -- (the Apex AE86, as on the streak's day 7)
local JEWEL_PHOTO = "rbxassetid://92024004672157" -- (the gem shop's signet ring)

-- one prize card, a piece of the kit (a strip holds 34, so it stays light): the dark button with green money or a white
-- icon and white words; a part has its rarity's line and colour, the best prize the gold outline. `name` is the won car's
-- or jewel's name, w = the reel's width
local function card(parent: Instance, y: number, o: any, name: string?, best: boolean, w: number): any
	local isCar = o.car == true
	local isPart = o.part ~= nil
	local plain = not (isCar or isPart or o.flex == true or o.spin == true)
	local c = Pack.piece("dark", nil, { Name = "Prize", Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, CARD_H), ZIndex = 2, Parent = parent })
	local rarity = if isPart then MarketKit.RARITY[o.part] else nil
	if best then
		mark(c, Pack.GOLD)
	elseif rarity then
		new("Frame", { Name = "Line", BackgroundColor3 = rarity[1], BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, q(4, 2), 1, -q(3, 1.5)), Size = UDim2.new(1, -q(8, 4), 0, q(5, 2.5)), ZIndex = 2, Parent = c })
	end
	local tight = w < q(260, 130) -- (three reels on a small phone)
	local size = if plain then q(46, 24) elseif tight then q(26, 13) else q(30, 16)
	local words = if plain then cashText(o.cash or 0) else name or (if isCar then "FREE CAR" elseif isPart then string.upper(tostring(o.part)) .. " PART" elseif o.flex then "JEWEL" else "+1 SPIN")
	local color = if best then Pack.GOLD elseif plain then Pack.MONEY elseif rarity then rarity[2] else Pack.WHITE
	-- (SPIN's one reel is wide: the icon and its words stay together in the middle, like the money)
	local box = math.min(w, q(330, 165))
	local x = (w - box) / 2 + q(14, if tight then 5 else 8)
	local d = if tight then q(44, 22) else q(62, 30)
	-- (24 Dec) a studio photo of the prize, as high as the row; a won car its own
	local at = { Name = "Photo", Position = UDim2.new(0, x - q(7, 4), 0, q(6, 3)), Size = UDim2.new(0, box * 0.5, 1, -q(12, 6)), Parent = c }
	local photo = if isCar and name then wonCar(name, at) else nil
	local pic = if plain then Items.ART[if (o.cash or 0) < 2000 then "cash1" elseif o.cash < 10000 then "cash2" else "cash3"] elseif isCar then CAR_PHOTO elseif isPart then PartArt.Photo.turbo elseif o.flex then JEWEL_PHOTO else nil
	if not photo and pic then
		photo = new("ImageLabel", { BackgroundTransparency = 1, Image = pic, ScaleType = Enum.ScaleType.Fit, ZIndex = 3 })
		for key, v in at do
			photo[key] = v
		end
	end
	if photo then
		x += math.floor(box * 0.5)
	else
		Pack.icon(if isCar then "cars" elseif isPart then "engine" elseif o.flex then "gem" else "ticket", d, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, x, 0.5, 0), ZIndex = 3, Parent = c })
		x += math.floor(d * 1.14) + q(14, if tight then 4 else 8)
	end
	local t = text(c, words, size, color, { Position = UDim2.fromOffset(x, q(8, 4)), Size = UDim2.new(1, -x - q(10, 5), 1, -q(16, 8)) }, size * 0.25)
	Pack.fit(t, Pack.textSize(size), q(14, 9))
	return c
end

-- a random prize by the odds (for the cards rolling past)
local function randomOdd(odds: { any }): any
	local roll = math.random() * 100
	for _, o in odds do
		roll -= o.percent
		if roll <= 0 then
			return o
		end
	end
	return odds[1]
end

-- (25 Dec) what each wheel stopped on: the page is drawn again after a spin, and a random card between the arrows
-- read as another prize than the one paid ("$20K" after $1,800)
local lastReels: { [string]: { any } } = {}

local function pageWheel(body: Frame, id: string): (() -> ())?
	local w = (state :: any).wheels[id]
	if not w then
		return nil
	end
	local super = id == "super"
	local n = if super then 3 else 1
	-- the stage: one card of the kit; the spins you have on the left, the reels on the right
	local inset, stageH = q(18, 9), bodyH - BTN - q(16, 8)
	local leftW = math.min(q(250, 122), math.floor(bodyW * 0.22))
	local stage = Pack.card(Pack.LOOK.grey, { Name = "Stage", Size = UDim2.fromOffset(bodyW, stageH), Parent = body })
	local count = line(stage, "0", q(96, 46), Pack.WHITE, { TextXAlignment = CENTER, Position = UDim2.fromOffset(inset, q(18, 6)), Size = UDim2.fromOffset(leftW - 2 * inset, q(110, 52)) }, q(18, 9))
	local countSub = line(stage, "SPINS LEFT", q(24, 12.5), nil, { TextXAlignment = CENTER, Position = UDim2.fromOffset(inset, q(128, 58)), Size = UDim2.fromOffset(leftW - 2 * inset, q(32, 17)) })
	local freeLbl = text(stage, "", q(21, 12), GREY, { TextXAlignment = CENTER, Position = UDim2.fromOffset(inset, q(172, 78)), Size = UDim2.fromOffset(leftW - 2 * inset, q(84, 44)) })
	local oddsBtn = press("dark", "ODDS", q(26, 14), { Name = "Odds", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromOffset(inset, stageH - inset), Size = UDim2.fromOffset(leftW - 2 * inset, q(72, 46)), ZIndex = 3, Parent = stage })
	-- the reels
	local colH = stageH - 2 * inset
	local reelsArea = new("Frame", { Name = "Reels", BackgroundTransparency = 1, Position = UDim2.fromOffset(leftW, inset), Size = UDim2.fromOffset(bodyW - leftW - inset, colH), ZIndex = 3, Parent = stage })
	local edge = math.ceil(Pack.K) + q(5, 3)
	local reelGap = q(14, 7)
	local cardW = (bodyW - leftW - inset - (n - 1) * reelGap) / n - 2 * edge
	local best = bestOf(w.odds)
	local strips: { any } = {}
	for r = 1, n do
		local col = Pack.piece("tile", nil, { Name = "Reel" .. r, Position = UDim2.new((r - 1) / n, (r - 1) * reelGap / n, 0, 0), Size = UDim2.new(1 / n, -(n - 1) * reelGap / n, 1, 0), Parent = reelsArea })
		local hole = new("Frame", { Name = "Hole", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(edge, edge), Size = UDim2.new(1, -2 * edge, 1, -2 * edge), ZIndex = 2, Parent = col })
		local strip = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, STRIP * (CARD_H + CARD_GAP)), Parent = hole })
		table.insert(strips, strip)
	end
	-- the arrows either side of the middle line
	for side, kind in { [0] = "right", [1] = "left" } do
		Pack.icon(kind, q(46, 24), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(side, 0.5), ImageColor3 = Pack.WHITE, ZIndex = 5, Parent = reelsArea })
	end
	-- where a strip sits so its card i (1-based) is in the middle of the column
	local function offsetFor(i: number): number
		return (colH - 2 * edge) / 2 - ((i - 1) * (CARD_H + CARD_GAP) + CARD_H / 2)
	end
	-- (1 Jan 2027) one card of a strip: a random one, or the given prize. The cards in sight are made with the page, the others over the
	-- next frames (it was 34 a reel at once, and all of them again at every spin)
	local made: { { any } } = {}
	local function put(r: number, i: number, prize: any?): any
		local strip, y = strips[r], (i - 1) * (CARD_H + CARD_GAP)
		if made[r][i] then
			made[r][i]:Destroy()
		end
		local o = prize and w.odds[prize.index] or randomOdd(w.odds)
		local shown = if not prize then o elseif prize.car then { car = true } elseif prize.flex then { flex = true } elseif prize.part then { part = prize.part } elseif prize.spin then { spin = true } else { cash = prize.cash, percent = o.percent }
		made[r][i] = card(strip, y, shown, if prize then prize.car or prize.flex or prize.part else nil, o == best, cardW)
		return made[r][i]
	end
	local function rest(r: number, i: number)
		if not made[r][i] then
			put(r, i)
		end
	end
	local seen = math.min(STRIP, 3 + math.ceil(colH / 2 / (CARD_H + CARD_GAP)))
	for r = 1, n do
		made[r] = {}
		local prize = if lastReels[id] then lastReels[id][r] else nil
		for i = 1, seen do
			local c = put(r, i, if i == 3 then prize else nil)
			if i == 3 and prize and not c:FindFirstChild("Mark") then
				mark(c)
			end
		end
		strips[r].Position = UDim2.fromOffset(0, offsetFor(3))
	end
	local later = Pack.later(body)
	for i = seen + 1, STRIP do
		for r = 1, n do
			later(function()
				rest(r, i)
			end)
		end
	end
	-- the odds (Roblox's rule: shown before you spin)
	local oddsPanel: any = nil
	local function closeOdds()
		if oddsPanel then
			oddsPanel:Destroy()
			oddsPanel = nil
			reelsArea.Visible = true
			Pack.paint(oddsBtn, "dark")
		end
	end
	local function toggleOdds()
		if oddsPanel then
			closeOdds()
			return
		end
		-- (24 Dec) two columns, so every line stays big enough on a phone
		local op = Pack.piece("tile", nil, { Name = "OddsPanel", Active = true, Position = UDim2.fromOffset(leftW, inset), Size = UDim2.fromOffset(bodyW - leftW - inset, colH), ZIndex = 8, Parent = stage })
		oddsPanel = op
		reelsArea.Visible = false
		Pack.paint(oddsBtn, "pick")
		local pad, head = q(24, 10), q(52, 27)
		line(op, "THE ODDS  ·  " .. (if n > 1 then "each of the 3 reels" else "the reel"), q(26, 14), Pack.WHITE, { Position = UDim2.fromOffset(pad, q(10, 5)), Size = UDim2.new(0.6, -2 * pad, 0, q(38, 20)) })
		local function words(o: any): string
			return if o.car then "A free car (or " .. UI.formatCash(o.carCash or 0) .. ")" elseif o.flex then "A Gems Museum jewel (or " .. UI.formatCash(o.flexCash or 0) .. ")" elseif o.part then "A free " .. tostring(o.part) .. " part" elseif o.spin then "One more spin" else UI.formatCash(o.cash)
		end
		local rows = new("Frame", { Name = "Rows", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 9, Parent = op })
		-- DETAILS: every car, jewel and part it can be, with the chance of each (Roblox's rule for paid random items)
		local details: any = nil
		local more, moreWord = press("dark", "DETAILS", q(24, 13), { Name = "Details", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(10, 5), 0, q(6, 3)), Size = UDim2.fromOffset(q(190, 104), q(46, 30)), ZIndex = 10, Parent = op })
		more.Activated:Connect(function()
			if details then
				details:Destroy()
				details = nil
				rows.Visible, moreWord.Text = true, "DETAILS"
				return
			end
			local got = invoke("names", id)
			if details or not op.Parent or type(got) ~= "table" or not got.names then
				return
			end
			rows.Visible, moreWord.Text = false, "BACK"
			local full, from = bodyW - leftW - inset, q(58, 36) -- (under the button)
			details = new("ScrollingFrame", { Name = "All", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, from), Size = UDim2.fromOffset(full, colH - from - q(8, 4)), CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = q(8, 4), ScrollBarImageColor3 = Pack.SCROLL, ZIndex = 9, Parent = op })
			local y, cols, hh, lh = 0, 3, q(40, 22), q(32, 18)
			local cw = (full - 2 * pad) / cols
			for k, o in w.odds do
				local names = got.names[k] or {}
				if #names > 0 then
					line(details, words(o), q(24, 13), Pack.GOLD, { Position = UDim2.fromOffset(pad, y), Size = UDim2.fromOffset(cw * 2, hh), ZIndex = 9 })
					line(details, string.format("%.5g%% each", o.percent / #names), q(24, 13), Pack.WHITE, { TextXAlignment = RIGHT, Position = UDim2.fromOffset(pad + cw * 2, y), Size = UDim2.fromOffset(cw - q(12, 6), hh), ZIndex = 9 })
					for i, name in names do
						line(details, name, q(20, 11.5), GREY, { Position = UDim2.fromOffset(pad + ((i - 1) % cols) * cw, y + hh + ((i - 1) // cols) * lh), Size = UDim2.fromOffset(cw - q(12, 6), lh), ZIndex = 9 })
					end
					y += hh + math.ceil(#names / cols) * lh + q(14, 7)
				end
			end
			line(details, "Chances are rounded, so they may not add up to exactly 100%", q(20, 11.5), GREY, { Position = UDim2.fromOffset(pad, y), Size = UDim2.fromOffset(full - 2 * pad, lh), ZIndex = 9 })
			details.CanvasSize = UDim2.fromOffset(0, y + lh + q(10, 5))
		end)
		local per = math.ceil(#w.odds / 2)
		local lineH = math.min(q(52, 28), (colH - head - q(12, 6)) / per)
		for k, o in w.odds do
			local prize = words(o)
			local col, at = (k - 1) // per, (k - 1) % per
			local pw = q(90, 38)
			-- (the second column holds the long names: jewel, part, car)
			local from, share = if col == 0 then 0 else 0.38, if col == 0 then 0.38 else 0.62
			local rarity = if o.part then MarketKit.RARITY[o.part] else nil
			line(rows, prize, q(23, 12.5), if o == best then Pack.GOLD elseif rarity then rarity[2] else GREY, { Position = UDim2.new(from, pad, 0, head + at * lineH), Size = UDim2.new(share, -2 * pad - pw, 0, lineH) })
			line(rows, string.format("%.5g%%", o.percent), q(23, 12.5), Pack.WHITE, { TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(from + share, -pad, 0, head + at * lineH), Size = UDim2.fromOffset(pw, lineH) })
		end
	end
	oddsBtn.Activated:Connect(toggleOdds)
	-- the buttons under the stage
	local gap = q(14, 7)
	local spin, spinWord = press("go", "SPIN", q(36, 19), { Name = "Spin", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(0.6, -gap / 2, 0, BTN), Parent = body })
	local buyRow = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.new(0.4, -gap / 2, 0, BTN), Parent = body })
	local hasRobux, hasCash = w.productId ~= 0, w.cashPrice ~= nil -- (server Rewards CASH_SPINS)
	-- (one green button: SPIN; buying is the second choice, and the green one when no spin is left)
	local buyFirst: any = nil
	if w.canBuy and (hasRobux or hasCash) then
		local buyCash: any, buyCashWord: any = nil, nil
		if hasCash then
			buyCash, buyCashWord = press("dark", "BUY 1  ·  " .. cashText(w.cashPrice), q(27, 14.5), { Name = "BuyCash", Size = UDim2.new(if hasRobux then 0.5 else 1, if hasRobux then -gap / 2 else 0, 1, 0), Parent = buyRow })
		end
		buyFirst = buyCash
		if buyCash then
			buyCash.Activated:Connect(function()
				if not spinning then
					during(buyCashWord, function()
						claim("buy", id)
					end)
				end
			end)
		end
		if hasRobux then
			local buyRobux, robuxWord = press("dark", Shop.Spins .. " SPINS  ·  ROBUX", q(27, 14.5), { Name = "BuyRobux", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(if hasCash then 0.5 else 1, if hasCash then -gap / 2 else 0, 1, 0), Parent = buyRow })
			buyFirst = buyFirst or buyRobux
			-- the price from Roblox (never typed in: Playbook)
			local robuxText = "ROBUX"
			task.spawn(function()
				local ok, info = pcall(function()
					return MarketplaceService:GetProductInfo(w.productId, Enum.InfoType.Product)
				end)
				if ok and info and info.PriceInRobux then
					robuxText = utf8.char(0xE002) .. " " .. tostring(info.PriceInRobux)
					if buyRobux.Parent then
						robuxWord.Text = Shop.Spins .. " SPINS  ·  " .. robuxText
					end
				end
			end)
			-- (owner rule: the odds are on screen before a Robux buy) the first tap opens them
			buyRobux.Activated:Connect(function()
				if not oddsPanel then
					toggleOdds()
					robuxWord.Text = "ODDS SHOWN  ·  BUY " .. robuxText
					return
				end
				task.spawn(function()
					ReplicatedStorage.Remotes.OfferCall:InvokeServer("prompted", "spin", "wheel")
				end)
				MarketplaceService:PromptProductPurchase(player, w.productId)
			end)
		end
	else
		line(buyRow, "Free spins only", q(25, 13.5), GREY, { TextXAlignment = CENTER })
	end
	local spinOn, buyLook = true, "dark"
	local function tick()
		local freeIn = left(w.freeIn)
		local spins = (w.spins or 0) + (if freeIn <= 0 then 1 else 0)
		say(count, tostring(spins))
		say(countSub, if spins == 1 and Strings.lang() == "en" then "SPIN LEFT" else "SPINS LEFT") -- (Burmese has one word for both)
		say(freeLbl, if freeIn <= 0 then "" else "NEXT FREE SPIN\n" .. clock(freeIn))
		say(spinWord, if spinning then "SPINNING..." elseif spins > 0 then (if freeIn <= 0 then "SPIN (FREE)" else "SPIN") else "NO SPINS LEFT")
		local can = spins > 0 and not spinning
		if can ~= spinOn then
			spinOn = can
			lit(spin, spinWord, can)
		end
		local want = if spins > 0 or spinning then "dark" else "go"
		if buyFirst and want ~= buyLook then
			buyLook = want
			Pack.paint(buyFirst, want)
		end
	end
	local function doSpin()
		if spinning then
			return
		end
		if left(w.freeIn) > 0 and (w.spins or 0) <= 0 then
			UI.toast("No spins left: buy one, or wait for the free spin", Theme.Warning)
			return
		end
		closeOdds()
		spinning = true
		tick()
		local result = invoke("spin", id)
		if type(result) ~= "table" or not result.ok or type(result.reels) ~= "table" then
			spinning = false
			if type(result) == "table" then
				UI.toast(tostring(result.message or "Can't spin now"), Theme.Warning)
			end
			tick()
			return
		end
		-- each reel rolls from the top of a fresh strip down to its prize, stopping one by one
		local stopAt = STRIP - 2
		local done = 0
		for r = 1, n do
			local prize = result.reels[r]
			for i = seen + 1, STRIP do
				rest(r, i)
			end
			local won = put(r, stopAt, prize)
			local strip = strips[r]
			strip.Position = UDim2.fromOffset(0, offsetFor(3))
			local last = 3
			local conn = strip:GetPropertyChangedSignal("Position"):Connect(function()
				local passed = math.floor((offsetFor(3) - strip.Position.Y.Offset) / (CARD_H + CARD_GAP))
				if passed ~= last then
					last = passed
					Audio.play("tick", 0.3, 1.3 + r * 0.1)
				end
			end)
			local t = tween(strip, 2.4 + r * 0.7, { Position = UDim2.fromOffset(0, offsetFor(stopAt)) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			t.Completed:Connect(function()
				conn:Disconnect()
				done += 1
				-- the card that won pops
				if won then
					if not won:FindFirstChild("Mark") then
						mark(won)
					end
					local sc = new("UIScale", { Scale = 1, Parent = won })
					tween(sc, 0.15, { Scale = 1.12 }).Completed:Connect(function()
						tween(sc, 0.25, { Scale = 1 })
					end)
				end
				Audio.cutUp(4 + r * 2, "REEL")
				if prize and (prize.car or prize.flex or prize.part or (w.odds[prize.index] and w.odds[prize.index].percent <= 2)) then
					UI.flash(GOLD)
				end
			end)
		end
		while done < n and screen do
			task.wait(0.1)
		end
		task.wait(0.4)
		if type(result.car) == "string" then
			UI.toast("You won the " .. result.car .. "! It's in your CARS", GOLD)
		end
		for _, rr in result.reels do
			if type(rr.flex) == "string" then
				UI.toast("You won the " .. rr.flex .. "! Wear it from the Gems Museum", WIN)
			elseif type(rr.part) == "string" then
				UI.toast("You won the " .. rr.part .. "! It's in My Parts at the workshop", WIN)
			elseif rr.spin then
				UI.toast("+1 " .. (if super then "SUPER SPIN" else "SPIN"), WIN)
			end
		end
		UI.popup(if super then "SUPER SPIN" else "SPIN", tonumber(result.amount) or 0, WIN)
		Audio.cutUp(if result.big then 12 else 8, "SPIN")
		if result.big then
			UI.flash(GOLD)
		end
		spinning = false
		lastReels[id] = result.reels
		if type(result.state) == "table" then
			setState(result.state)
		end
	end
	spin.Activated:Connect(doSpin)
	previewSpin = doSpin
	tick()
	return tick
end

---------------------------------------------------------------------
-- The screen
---------------------------------------------------------------------
local function closeScreen()
	if screen then
		screen:Destroy()
		screen = nil
	end
	refreshScreen = nil
end

-- (2026-11-04) the pages with something you're in the middle of: a list you've scrolled, a code half
-- typed, the odds open. The server's push every 30 s leaves these as they are, unless what they show
-- changed. It keeps the old state, clocks included, so their countdowns stay right
local KEEP_PAGE = { codes = true, gifts = true, levels = true, achievements = true, wheel = true, super = true }
shownKey = function(st: any): string
	local w = st.wheels or {}
	local taken = 0 -- (a new day opens the playtime gifts again)
	for _, p in if st.gifts then st.gifts.play else {} do
		taken += if p.got then 1 else 0
	end
	return table.concat({
		tostring(st.ready),
		tostring(taken),
		tostring(st.levels and st.levels.total),
		tostring(st.achievements and st.achievements.done),
		tostring(w.wheel and w.wheel.spins),
		tostring(w.super and w.super.spins),
	}, "|")
end

function RewardsClient.open(tab: string?)
	if screen then
		closeScreen()
		if not tab then
			return
		end
	end
	if not state then
		local r = invoke("state")
		if type(r) == "table" and type(r.state) == "table" then
			setState(r.state)
		else
			UI.toast("Rewards are still loading: try again", Theme.Warning)
			return
		end
	end
	screenTab = tab or screenTab
	-- (24 Dec) the kit's window: the pages down the left, the picked one beside them
	local win = Pack.open(UI.screen(), "REWARDS", closeScreen, nil, { Accent = "cyan", Icon = "gift" })
	local back = win.back
	screen = back
	screenK = win.scale.Scale
	local tabW, tabGap, gap = q(236, 118), q(8, 5), q(24, 10)
	bodyW, bodyH = win.w - tabW - gap, win.h
	local xRoom = q(122, 58)
	local info = line(win.frame, "", q(24, 12.5), nil, { Name = "Info", TextXAlignment = RIGHT, Position = UDim2.fromOffset(win.free + q(10, 5), q(26, 11)), Size = UDim2.new(1, -win.free - xRoom - q(26, 13), 0, q(50, 24)) })
	local body = new("Frame", { Name = "Body", BackgroundTransparency = 1, Position = UDim2.fromOffset(tabW + gap, 0), Size = UDim2.fromOffset(bodyW, bodyH), Parent = win.page })
	local tabButtons: { [string]: { any } } = {}
	local ticker: (() -> ())? = nil
	local function show(which: string, moves: boolean?)
		screenTab = which
		local st = state :: any
		local ready = waiting(st)
		for id, b in tabButtons do
			Pack.paint(b[1], if id == which then "pick" else "dark")
			b[2](ready[id] or 0)
		end
		body:ClearAllChildren()
		if moves then
			Pack.fresh() -- (the new page's cards pop in; not when the server only sent new numbers)
		end
		ticker = nil
		local builders: { [string]: (Frame) -> (() -> ())? } = {
			daily = pageDaily,
			gifts = pageGifts,
			levels = pageLevels,
			friends = pageFriends,
			codes = pageCodes,
			property = pageProperty,
			achievements = pageAchievements,
			wheel = function(b2)
				return pageWheel(b2, "wheel")
			end,
			super = function(b2)
				return pageWheel(b2, "super")
			end,
		}
		local fn = builders[which]
		if fn then
			ticker = fn(body)
		end
		info.Text = if (st.ready or 0) > 0 then string.format("%d READY", st.ready) else ""
	end
	-- the pages' names, as in SETTINGS. Phones: each a finger high, so the list scrolls
	local bar = q(0, 4)
	local tabH = math.max(q(0, 46), (bodyH - (#TABS - 1) * tabGap) / #TABS)
	local tabs = new("ScrollingFrame", { Name = "Tabs", Size = UDim2.fromOffset(tabW, bodyH), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = bar, ScrollBarImageColor3 = Pack.SCROLL, ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.fromOffset(0, #TABS * (tabH + tabGap) - tabGap), Parent = win.page })
	for i, t in TABS do
		local b, word = press("dark", t[2], q(26, 13.5), { Name = "Tab_" .. t[1], Position = UDim2.fromOffset(0, (i - 1) * (tabH + tabGap)), Size = UDim2.fromOffset(tabW - bar * 1.5, tabH), Parent = tabs })
		word.TextXAlignment = LEFT
		word.Position = UDim2.fromOffset(q(18, 9), 0)
		word.Size = UDim2.new(1, -q(66, 33), 1, 0)
		Pack.fitLine(word, function()
			return Pack.textSize(q(26, 13.5))
		end, 9)
		local _, set = Pack.badge(b, q(20, 11), { Position = UDim2.new(1, -q(26, 13), 0.5, 0) })
		tabButtons[t[1]] = { b, set }
		if t[1] == screenTab then
			tabs.CanvasPosition = Vector2.new(0, math.clamp(i * (tabH + tabGap) - bodyH * 0.6, 0, math.max(0, #TABS * (tabH + tabGap) - tabGap - bodyH)) * screenK)
		end
		b.Activated:Connect(function()
			show(t[1], true)
		end)
	end
	refreshScreen = function()
		-- (2026-11-04) CODES shows no state: a claim's answer wiped a mistyped code before you could fix it
		if not spinning and screenTab ~= "codes" then
			show(screenTab)
		end
	end
	show(screenTab, true)
	local conn: RBXScriptConnection
	conn = RunService.Heartbeat:Connect(function()
		if not back.Parent then
			conn:Disconnect()
			return
		end
		if ticker then
			ticker()
		end
	end)
end

setState = function(st: any)
	stateAt = os.clock()
	state = applied(st)
	redraw()
end
redraw = function()
	refreshPill()
	if refreshScreen and screen then
		refreshScreen()
	end
end

function RewardsClient.init()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	call = remotes:WaitForChild("RewardsCall", 30) :: RemoteFunction?
	local push = remotes:WaitForChild("RewardsPush", 30) :: RemoteEvent?
	buildPill()
	if push then
		push.OnClientEvent:Connect(function(msg: any)
			if type(msg) ~= "table" then
				return
			end
			if msg.kind == "state" and type(msg.state) == "table" then
				local keep = screen ~= nil and state ~= nil and KEEP_PAGE[screenTab] == true and shownKey(msg.state) == shownKey(state)
				if not keep then
					setState(msg.state)
				end
			elseif msg.kind == "gift" then
				task.spawn(function()
					-- (25 Dec: it lay over a new player's first minute; it tells them after that)
					local me = game:GetService("Players").LocalPlayer
					while me:GetAttribute("Guide") or me:GetAttribute("RoundNew") or UI.modalOpen do
						task.wait(1)
					end
					UI.toast(string.format("Playtime gift ready (%d minutes): open REWARDS in the menu", tonumber(msg.minutes) or 0))
					Audio.cutUp(4, "GIFT")
				end)
			elseif msg.kind == "bought" then
				UI.popup(tostring(msg.what or "SPIN"), 0, WIN)
				Audio.cutUp(6, "BOUGHT")
			end
		end)
	end
	task.spawn(function()
		local r = invoke("state")
		if type(r) == "table" and type(r.state) == "table" then
			setState(r.state)
		end
	end)
	-- the desks open their page
	ProximityPromptService.PromptTriggered:Connect(function(p: ProximityPrompt)
		if CollectionService:HasTag(p, "RewardsDesk") then
			local tab = p:GetAttribute("Tab")
			RewardsClient.open(if type(tab) == "string" then tab else "daily")
		end
	end)
	-- Studio previews (Claude's screenshots): workspace attribute PreviewRewards = a page to open
	if RunService:IsStudio() then
		workspace:GetAttributeChangedSignal("PreviewRewards"):Connect(function()
			local t = workspace:GetAttribute("PreviewRewards")
			if type(t) == "string" then
				RewardsClient.open(t)
			end
		end)
		workspace:GetAttributeChangedSignal("PreviewSpin"):Connect(function()
			if workspace:GetAttribute("PreviewSpin") and previewSpin then
				task.spawn(previewSpin :: () -> ())
			end
		end)
	end
	-- the row comes and goes (in / out of the car, the daily streak claimed)
	task.spawn(function()
		while true do
			task.wait(0.5)
			refreshPill()
		end
	end)
end

return RewardsClient
