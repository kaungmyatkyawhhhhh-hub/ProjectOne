--[[
	RewardsClient (see server/Rewards.lua; owner, 2026-11-03: "Replace the casino with a rewards
	centre", "add wheel spin and super wheel spins too")
	  * the REWARDS READY row on the HUD (under the goal, only while something is ready): how many things
	    are ready; tap it for the rewards screen
	  * the rewards screen: a page per desk (DAILY, GIFTS, LEVELS, FRIENDS, CODES, PROPERTY,
	    ACHIEVEMENTS, SPIN, SUPER SPIN). The desks in Legends Rewards open their page; away from
	    the desks you can look, use a code, and set a waypoint to Legends Rewards
	  * the spins: reels of prize cards that roll and stop on the prizes (SPIN one reel, SUPER SPIN
	    three, brighter), the odds (ODDS), BUY WITH CASH / BUY WITH ROBUX (hidden where Roblox
	    restricts paid random items, or until the owner adds the Robux products)
	  * a popup, a sound and the amount on every claim
	Drawn by PackKit like the other screens (24 Dec). The server decides everything.
]]

local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SocialService = game:GetService("SocialService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local TravelSpots = require(Shared:WaitForChild("TravelSpots"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Minimap = require(script.Parent:WaitForChild("Minimap"))
local Driving = require(script.Parent:WaitForChild("Driving"))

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

local TABS = {
	{ "daily", "DAILY" },
	{ "gifts", "GIFTS" },
	{ "levels", "LEVELS" },
	{ "friends", "FRIENDS" },
	{ "codes", "CODES" },
	{ "property", "PROPERTY" },
	{ "achievements", "ACHIEVE" },
	{ "wheel", "SPIN" },
	{ "super", "SUPER SPIN" },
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

local function invoke(what: string, arg: any?): any
	if not call then
		return nil
	end
	local ok, result = pcall(function()
		return (call :: RemoteFunction):InvokeServer(what, arg)
	end)
	return if ok then result else nil
end

local function goThere()
	local spot = TravelSpots.get("rewards")
	if spot then
		Minimap.setWaypoint(spot.cf.Position)
		UI.toast("Waypoint set: Legends Rewards")
	end
end

local setState: (any) -> ()

-- a claim: ask, then a popup, a sound and the amount (or why not)
local function claim(what: string, arg: any?): any
	local result = invoke(what, arg)
	if type(result) ~= "table" then
		UI.toast("Couldn't reach the server: try again", Theme.Danger)
		return nil
	end
	if type(result.state) == "table" then
		setState(result.state)
	end
	if not result.ok then
		UI.toast(tostring(result.message or "Not ready yet"), Theme.Warning)
		if result.far then
			goThere()
		end
		return result
	end
	if not result.quiet then
		local title = if type(result.what) == "string" then result.what elseif what == "daily" then "DAY " .. tostring(result.day) .. " STREAK" else "REWARD"
		if type(result.car) == "string" then
			UI.popup(title, 0, WIN)
			UI.toast("The " .. result.car .. " is yours! It's in your CARS", GOLD)
		else
			UI.popup(title, tonumber(result.amount) or 0, WIN)
		end
		Audio.cutUp(if result.big then 12 else 6, "REWARD")
		if result.big then
			UI.flash(GOLD)
		end
	end
	return result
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
local GREY = Color3.fromRGB(190, 196, 210)
local BTN = q(84, 44) -- the button along the bottom of a page
local ROW, ROW_GAP = q(92, 48), q(12, 6)
local bodyW, bodyH = 0, 0 -- the room a page has (set when the screen opens)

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
-- a green button that is off: the same button, dark, grey words
local function lit(b: any, word: any, on: boolean, style: string?)
	Pack.paint(b, if on then style or "go" else "dark")
	word.TextColor3 = if on then Pack.WHITE else Theme.SubText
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
local function row(parent: Instance, y: number, h: number, done: boolean): any
	return Pack.piece("tile", nil, { Name = "Row", Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, -q(20, 10), 0, h), ImageTransparency = if done then 0.45 else 0, ZIndex = 2, Parent = parent })
end

-- a row with a title, a line under it, the amount and a CLAIM button (or why it's not ready)
local function claimRow(parent: Instance, y: number, title: string, sub: string, amount: string, isReady: boolean, done: boolean, onClaim: () -> ())
	local r = row(parent, y, ROW, done)
	local bw, aw, pad = q(180, 88), q(190, 88), q(20, 10)
	local room = UDim2.new(1, -bw - aw - 3 * pad, 0, q(38, 20))
	line(r, title, q(27, 14.5), if done then Theme.SubText else Pack.WHITE, { Position = UDim2.fromOffset(pad, q(8, 4)), Size = room })
	local s = text(r, sub, q(20, 11.5), GREY, { FontFace = Pack.FONT_BOLD, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(pad, q(46, 23)), Size = UDim2.new(room.X.Scale, room.X.Offset, 0, q(40, 22)) })
	Pack.fit(s, Pack.textSize(q(20, 11.5)), q(14, 9))
	line(r, amount, q(28, 15), if done then Theme.SubText else Pack.MONEY, { TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -bw - pad * 1.6, 0.5, 0), Size = UDim2.fromOffset(aw, q(40, 22)) })
	local on = isReady and not done
	local b, word = press("green", if done then "TAKEN" elseif isReady then "CLAIM" else "WAIT", q(27, 15), { Name = "Claim", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -q(11, 6), 0.5, 0), Size = UDim2.fromOffset(bw, ROW - q(22, 11)), ZIndex = 3, Parent = r })
	lit(b, word, on)
	if on then
		b.Activated:Connect(onClaim)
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
	local gap = q(14, 7)
	local days = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -BTN - q(76, 38)), Parent = body })
	for d = 1, 7 do
		local reward = s.rewards[d]
		local isNext, past, car = d == s.day, d < s.day, reward == "car"
		local c = Pack.card(Pack.LOOK[if past then "green" elseif car then "gold" elseif isNext then "cyan" else "grey"], { Name = "Day" .. d, Position = UDim2.new((d - 1) / 7, (d - 1) * gap / 7, 0, 0), Size = UDim2.new(1 / 7, -6 * gap / 7, 1, 0), Parent = days })
		line(c, "DAY " .. d, q(28, 15), nil, { TextXAlignment = CENTER, Position = UDim2.fromOffset(0, q(18, 8)), Size = UDim2.new(1, 0, 0, q(36, 19)) }, q(7, 4))
		Pack.icon(if car then "cars" else "gift", q(94, 46), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageTransparency = if past then 0.4 else 0, ZIndex = 3, Parent = c })
		line(c, if past then "✓" elseif car then "FREE CAR" else UI.formatCash(reward :: number), q(27, 14.5), if car and not past then Pack.WHITE else Pack.MONEY, { TextXAlignment = CENTER, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -q(18, 8)), Size = UDim2.new(1, -q(26, 8), 0, q(36, 19)) }, q(7, 4))
	end
	text(body, "Come back every day. Day 7 gives you a free car you don't own yet.\nMiss more than 2 days and the streak starts again at day 1.", q(21, 11.5), nil, { TextXAlignment = CENTER, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -BTN - q(6, 3)), Size = UDim2.new(1, 0, 0, q(64, 32)) })
	local b, word = wide(body, "", true)
	local busy, on = false, true
	local function tick()
		local l = left(s.readyIn)
		local now = l <= 0 and not busy
		if now ~= on then
			on = now
			lit(b, word, on)
		end
		word.Text = if busy then "..." elseif l > 0 then "DAY " .. s.day .. " READY IN " .. clock(l) else "CLAIM DAY " .. s.day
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
	line(body, "PLAYTIME TODAY: " .. clock(g.playSecs) .. "  ·  the gifts start again every day", q(21, 11.5), GREY, { Size = UDim2.new(1, 0, 0, q(30, 16)) })
	local rows = #g.play + 1 + (if g.returnReady then 1 else 0)
	local list = scroller(body, q(38, 20), 0, rows * (ROW + ROW_GAP) - ROW_GAP)
	local y = 0
	-- (the welcome back gift first: it is the one you came for)
	if g.returnReady then
		claimRow(list, y, "WELCOME BACK", "For coming back after a week away", "+" .. UI.formatCash(g.returnCash), true, false, function()
			claim("welcome")
		end)
		y += ROW + ROW_GAP
	end
	for i, p in g.play do
		local isReady = not p.got and left(p.readyIn) <= 0
		claimRow(list, y, p.minutes .. " MINUTES PLAYED", if p.got then "Taken today" elseif isReady then "Ready" else "Opens in " .. clock(left(p.readyIn)), "+" .. UI.formatCash(p.cash), isReady, p.got, function()
			claim("play", i)
		end)
		y += ROW + ROW_GAP
	end
	local weekReady = left(g.weeklyIn) <= 0
	claimRow(list, y, "WEEKLY GIFT", if weekReady then "Ready: once every 7 days" else "Next in " .. clock(left(g.weeklyIn)), "+" .. UI.formatCash(g.weekly), weekReady, false, function()
		claim("weekly")
	end)
	return nil
end

-- a plain row of a long list: words left, money right
local LINE_H, LINE_GAP = q(66, 36), q(10, 5)
local function listRow(list: Instance, i: number, words: string, color: Color3, amount: string, done: boolean)
	local r = row(list, (i - 1) * (LINE_H + LINE_GAP), LINE_H, done)
	local pad, aw = q(20, 10), q(210, 104)
	line(r, words, q(25, 13.5), color, { Position = UDim2.fromOffset(pad, 0), Size = UDim2.new(1, -aw - 3 * pad, 1, 0) })
	line(r, amount, q(27, 14.5), if done then Theme.SubText else Pack.MONEY, { TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -pad, 0, 0), Size = UDim2.new(0, aw, 1, 0) })
end

local function pageLevels(body: Frame): (() -> ())?
	local lv = (state :: any).levels
	local head = q(64, 34)
	text(body, string.format("Every level you reach pays %s x the level here, and every %dth level opens a chest of %s x the level.", UI.formatCash(lv.cash), lv.every, UI.formatCash(lv.chest)), q(21, 11.5), GREY, { TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, 0, 0, head) })
	local n = #lv.list
	if n == 0 then
		text(body, "Nothing waiting. Level up to earn level rewards (you're level " .. lv.level .. ")", q(26, 14), nil, { TextXAlignment = CENTER, Position = UDim2.fromOffset(0, head), Size = UDim2.new(1, 0, 1, -head - BTN) })
	else
		local list = scroller(body, head + q(6, 3), BTN + q(14, 7), n * (LINE_H + LINE_GAP) - LINE_GAP)
		for i, l in lv.list do
			listRow(list, i, "LEVEL " .. l.level .. (if l.chest > 0 then "   ·   CHEST" else ""), if l.chest > 0 then Pack.GOLD else Pack.WHITE, "+" .. UI.formatCash(l.cash + l.chest), false)
		end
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
	local y = 0
	claimRow(body, y, "FRIEND BONUS", if f.friendTaken then "Taken today" elseif f.friendReady then "A friend is in your server" else "Play in the same server as a friend (once a day)", "+" .. UI.formatCash(f.friendCash), f.friendReady, f.friendTaken, function()
		claim("friend")
	end)
	y += ROW + ROW_GAP
	claimRow(body, y, "INVITE GIFT", if f.invites > 0 then "Your friend joined from your invite" else "Invite a friend: when they join for the first time, you both get this", "+" .. UI.formatCash(f.inviteCash), f.invites > 0, false, function()
		claim("invite")
	end)
	y += ROW + ROW_GAP
	if f.group then
		claimRow(body, y, "GROUP GIFT", if f.groupGot then "Taken" elseif f.groupReady then "Thanks for joining the group" else "Join the game's group on Roblox (one time)", "+" .. UI.formatCash(f.groupCash), f.groupReady, f.groupGot, function()
			claim("group")
		end)
	end
	local inv = press("go", "INVITE FRIENDS", q(36, 19), { Name = "Invite", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, BTN), Parent = body })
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
	text(body, "Got a code? Type it here (it works once). New codes come with updates.", q(23, 12.5), GREY, { Size = UDim2.new(1, 0, 0, q(64, 34)) })
	local field = Pack.piece("tile", nil, { Name = "Field", Position = UDim2.fromOffset(0, q(76, 40)), Size = UDim2.new(1, 0, 0, q(104, 54)), Parent = body })
	local box: TextBox = new("TextBox", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = "ENTER CODE",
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
	local b = press("green", "REDEEM", q(36, 19), { Name = "Redeem", Position = UDim2.fromOffset(0, q(194, 101)), Size = UDim2.new(1, 0, 0, BTN), Parent = body })
	local busy = false
	b.Activated:Connect(function()
		if busy or #box.Text < 4 then
			return
		end
		busy = true
		local r = claim("code", box.Text)
		if type(r) == "table" and r.ok then
			box.Text = ""
		end
		busy = false
	end)
	return nil
end

local function pageProperty(body: Frame): (() -> ())?
	local p = (state :: any).property
	local y = 0
	local anyReady = false
	local pad, aw = q(20, 10), q(210, 104)
	local function money(title: string, sub: string, amount: string, good: boolean)
		local r = row(body, y, ROW, false)
		local w = if amount ~= "" then -aw - 3 * pad else -2 * pad
		line(r, title, q(27, 14.5), nil, { Position = UDim2.fromOffset(pad, q(8, 4)), Size = UDim2.new(1, w, 0, q(38, 20)) })
		local s = text(r, sub, q(20, 11.5), GREY, { FontFace = Pack.FONT_BOLD, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(pad, q(46, 23)), Size = UDim2.new(1, w, 0, q(40, 22)) })
		Pack.fit(s, Pack.textSize(q(20, 11.5)), q(14, 9))
		if amount ~= "" then
			line(r, amount, q(28, 15), if good then Pack.MONEY else Theme.SubText, { TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -pad, 0, 0), Size = UDim2.new(0, aw, 1, 0) })
		end
		y += ROW + ROW_GAP
	end
	if #p.rent == 0 then
		text(body, "No penthouse yet. A penthouse's wall safe pays rent every day: collect it here or at the safe.", q(22, 12), GREY, { Size = UDim2.new(1, 0, 0, q(64, 34)) })
		y = q(72, 38)
	end
	for _, r in p.rent do
		local isReady = left(r.readyIn) <= 0
		anyReady = anyReady or isReady
		money(r.name, if isReady then "The safe is full" else "Refills in " .. clock(left(r.readyIn)), "+" .. UI.formatCash(r.rent), isReady)
	end
	local suite = p.suite
	money("HOTEL SUITE", if suite then suite.name .. " pays " .. UI.formatCash(suite.perMinute) .. " every minute you play, straight into your cash" else "Buy a suite at the Novotel Yangon Max: it pays every minute you play", "", false)
	local b = wide(body, if anyReady then "COLLECT RENT" else "NO SAFE READY", anyReady)
	if anyReady then
		b.Activated:Connect(function()
			claim("rent")
		end)
	end
	return nil
end

local function pageAchievements(body: Frame): (() -> ())?
	local a = (state :: any).achievements
	if not a then
		return nil
	end
	line(body, string.format("LEGENDS PATH: %d OF %d DONE  ·  each goal pays the moment you finish it", a.done, a.total), q(21, 11.5), GREY, { Size = UDim2.new(1, 0, 0, q(30, 16)) })
	local list = scroller(body, q(38, 20), 0, #a.path * (LINE_H + LINE_GAP) - LINE_GAP)
	local first: number? = nil
	for i, g in a.path do
		listRow(list, i, (if g.done then "✓  " else "") .. g.text, if g.done then Theme.SubText else Pack.WHITE, "+" .. UI.formatCash(g.cash), g.done)
		if not g.done and not first then
			first = i
		end
	end
	if first then
		list.CanvasPosition = Vector2.new(0, math.max(0, (first - 2) * (LINE_H + LINE_GAP)) * Pack.scaleNow()) -- (it counts screen px)
	end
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

-- one prize card, a piece of the kit (a strip holds 34, so it stays light): cash dark with green letters, the rare cash
-- green, a car gold, a jewel, a part or an extra spin a tile with its icon. `name` is the won car's or jewel's name
local function card(parent: Instance, y: number, o: any, name: string?): any
	local isCar = o.car == true
	local isPart = o.part ~= nil
	local isFlex = o.flex == true
	local isSpin = o.spin == true
	local plain = not (isCar or isPart or isFlex or isSpin)
	local bigOne = plain and (o.percent or 100) <= 2
	local c = Pack.piece(if isCar then "money" elseif bigOne then "go" elseif plain then "dark" else "tile", nil, { Name = "Prize", Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, CARD_H), ZIndex = 2, Parent = parent })
	local x = q(16, 8)
	if not plain then
		Pack.icon(if isCar then "cars" elseif isPart then "engine" elseif isFlex then "gem" else "star", q(62, 31), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, x, 0.5, 0), ZIndex = 3, Parent = c })
		x += q(80, 40)
	end
	local words = if plain then cashText(o.cash or 0) else name or (if isCar then "FREE CAR" elseif isPart then string.upper(tostring(o.part)) .. " PART" elseif isFlex then "JEWEL" else "+1 SPIN")
	local size = if plain then q(46, 24) else q(30, 16)
	local color = if bigOne or isCar then Pack.WHITE elseif plain then Pack.MONEY else Pack.WHITE
	local t = text(c, words, size, color, { TextXAlignment = if plain then CENTER else LEFT, Position = UDim2.fromOffset(x, q(10, 5)), Size = UDim2.new(1, -x - q(14, 7), 1, -q(20, 10)) }, size * 0.25)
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

local function pageWheel(body: Frame, id: string): (() -> ())?
	local w = (state :: any).wheels[id]
	if not w then
		return nil
	end
	local super = id == "super"
	local n = if super then 3 else 1
	-- the stage: one card of the kit; the spins you have on the left, the reels on the right
	local inset, stageH = q(18, 9), bodyH - BTN - q(16, 8)
	local leftW = q(250, 122)
	local stage = Pack.card(Pack.LOOK[if super then "violet" else "blue"], { Name = "Stage", Size = UDim2.fromOffset(bodyW, stageH), Parent = body })
	local count = line(stage, "0", q(96, 46), Pack.WHITE, { TextXAlignment = CENTER, Position = UDim2.fromOffset(inset, q(18, 6)), Size = UDim2.fromOffset(leftW - 2 * inset, q(110, 52)) }, q(18, 9))
	line(stage, "SPINS LEFT", q(24, 12.5), nil, { TextXAlignment = CENTER, Position = UDim2.fromOffset(inset, q(128, 58)), Size = UDim2.fromOffset(leftW - 2 * inset, q(32, 17)) })
	local freeLbl = text(stage, "", q(21, 11.5), GREY, { TextXAlignment = CENTER, Position = UDim2.fromOffset(inset, q(172, 80)), Size = UDim2.fromOffset(leftW - 2 * inset, q(84, 44)) })
	local oddsBtn = press("dark", "ODDS", q(26, 14), { Name = "Odds", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromOffset(inset, stageH - inset), Size = UDim2.fromOffset(leftW - 2 * inset, q(72, 38)), ZIndex = 3, Parent = stage })
	-- the reels
	local colH = stageH - 2 * inset
	local reelsArea = new("Frame", { Name = "Reels", BackgroundTransparency = 1, Position = UDim2.fromOffset(leftW, inset), Size = UDim2.fromOffset(bodyW - leftW - inset, colH), ZIndex = 3, Parent = stage })
	local edge = math.ceil(Pack.K) + q(5, 3)
	local strips: { any } = {}
	for r = 1, n do
		local gap = q(14, 7)
		local col = Pack.piece("dark", nil, { Name = "Reel" .. r, Position = UDim2.new((r - 1) / n, (r - 1) * gap / n, 0, 0), Size = UDim2.new(1 / n, -(n - 1) * gap / n, 1, 0), Parent = reelsArea })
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
	-- fill a strip with random cards, the given prize (if any) at slot `at`; returns the prize card
	local function fill(r: number, at: number?, prize: any?): Frame?
		local strip = strips[r]
		strip:ClearAllChildren()
		local won: Frame? = nil
		for i = 1, STRIP do
			local y = (i - 1) * (CARD_H + CARD_GAP)
			if at and i == at and prize then
				local o = w.odds[prize.index] or randomOdd(w.odds)
				local shown = if prize.car then { car = true } elseif prize.flex then { flex = true } elseif prize.part then { part = prize.part } elseif prize.spin then { spin = true } else { cash = prize.cash, percent = o.percent }
				won = card(strip, y, shown, prize.car or prize.flex or prize.part)
			else
				card(strip, y, randomOdd(w.odds), nil)
			end
		end
		return won
	end
	for r = 1, n do
		fill(r, nil, nil)
		strips[r].Position = UDim2.fromOffset(0, offsetFor(3))
	end
	-- the odds (Roblox's rule: shown before you spin)
	local oddsPanel: any = nil
	local function toggleOdds()
		if oddsPanel then
			oddsPanel:Destroy()
			oddsPanel = nil
			return
		end
		-- (24 Dec) two columns, so every line stays big enough on a phone
		local op = Pack.piece("dark", nil, { Name = "OddsPanel", Active = true, Position = UDim2.fromOffset(leftW, inset), Size = UDim2.fromOffset(bodyW - leftW - inset, colH), ZIndex = 8, Parent = stage })
		oddsPanel = op
		local pad, head = q(24, 12), q(52, 27)
		line(op, "THE ODDS  ·  " .. (if n > 1 then "each of the 3 reels" else "the reel"), q(26, 14), Pack.WHITE, { Position = UDim2.fromOffset(pad, q(10, 5)), Size = UDim2.new(1, -2 * pad, 0, q(38, 20)) })
		local per = math.ceil(#w.odds / 2)
		local lineH = math.min(q(52, 28), (colH - head - q(12, 6)) / per)
		for k, o in w.odds do
			local prize = if o.car then "A free car (or " .. UI.formatCash(o.carCash or 0) .. ")" elseif o.flex then "A Gems Museum jewel (or " .. UI.formatCash(o.flexCash or 0) .. ")" elseif o.part then "A free " .. tostring(o.part) .. " part" elseif o.spin then "One more spin" else UI.formatCash(o.cash)
			local col, at = (k - 1) // per, (k - 1) % per
			local pw = q(90, 44)
			-- (the second column holds the long names: jewel, part, car)
			local from, share = if col == 0 then 0 else 0.4, if col == 0 then 0.4 else 0.6
			line(op, prize, q(23, 12.5), nil, { Position = UDim2.new(from, pad, 0, head + at * lineH), Size = UDim2.new(share, -2 * pad - pw, 0, lineH) })
			line(op, tostring(o.percent) .. "%", q(23, 12.5), Pack.MONEY, { TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(from + share, -pad, 0, head + at * lineH), Size = UDim2.fromOffset(pw, lineH) })
		end
	end
	oddsBtn.Activated:Connect(toggleOdds)
	-- the buttons under the stage
	local gap = q(14, 7)
	local spin, spinWord = press("go", "SPIN", q(36, 19), { Name = "Spin", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(0.42, -gap / 2, 0, BTN), Parent = body })
	local buyRow = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.new(0.58, -gap / 2, 0, BTN), Parent = body })
	local hasRobux, hasCash = w.productId ~= 0, w.cashPrice ~= nil -- (server Rewards CASH_SPINS)
	if w.canBuy and (hasRobux or hasCash) then
		local buyCash = if not hasCash then nil else press("green", "BUY 1  ·  " .. cashText(w.cashPrice), q(27, 14.5), { Name = "BuyCash", Size = UDim2.new(if hasRobux then 0.5 else 1, if hasRobux then -gap / 2 else 0, 1, 0), Parent = buyRow })
		if buyCash then
			buyCash.Activated:Connect(function()
				if not spinning then
					claim("buy", id)
				end
			end)
		end
		if hasRobux then
			local buyRobux, robuxWord = press("green", "BUY 1  ·  ROBUX", q(27, 14.5), { Name = "BuyRobux", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(if hasCash then 0.5 else 1, if hasCash then -gap / 2 else 0, 1, 0), Parent = buyRow })
			-- the price from Roblox (never typed in: Playbook)
			local robuxText = "ROBUX"
			task.spawn(function()
				local ok, info = pcall(function()
					return MarketplaceService:GetProductInfo(w.productId, Enum.InfoType.Product)
				end)
				if ok and info and info.PriceInRobux then
					robuxText = "R$ " .. tostring(info.PriceInRobux)
					if buyRobux.Parent then
						robuxWord.Text = "BUY 1  ·  " .. robuxText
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
				MarketplaceService:PromptProductPurchase(player, w.productId)
			end)
		end
	else
		line(buyRow, "Free spins only", q(25, 13.5), GREY, { TextXAlignment = CENTER })
	end
	local spinOn = true
	local function tick()
		local freeIn = left(w.freeIn)
		local spins = (w.spins or 0) + (if freeIn <= 0 then 1 else 0)
		count.Text = tostring(spins)
		freeLbl.Text = if freeIn <= 0 then "A FREE SPIN IS READY" else "NEXT FREE SPIN\n" .. clock(freeIn)
		spinWord.Text = if spinning then "SPINNING..." elseif spins > 0 then (if freeIn <= 0 then "SPIN (FREE)" else "SPIN") else "NO SPINS LEFT"
		local can = spins > 0 and not spinning
		if can ~= spinOn then
			spinOn = can
			lit(spin, spinWord, can)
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
		if oddsPanel then
			oddsPanel:Destroy()
			oddsPanel = nil
		end
		spinning = true
		tick()
		local result = invoke("spin", id)
		if type(result) ~= "table" or not result.ok or type(result.reels) ~= "table" then
			spinning = false
			if type(result) == "table" then
				UI.toast(tostring(result.message or "Can't spin now"), Theme.Warning)
				if result.far then
					goThere()
				end
			end
			tick()
			return
		end
		-- each reel rolls from the top of a fresh strip down to its prize, stopping one by one
		local stopAt = STRIP - 2
		local done = 0
		for r = 1, n do
			local prize = result.reels[r]
			local won = fill(r, stopAt, prize)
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
local KEEP_PAGE = { codes = true, levels = true, achievements = true, wheel = true, super = true }
local function shownKey(st: any): string
	local w = st.wheels or {}
	return table.concat({
		tostring(st.ready),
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
	local tabW, tabGap, gap = q(236, 118), q(8, 4), q(24, 10)
	bodyW, bodyH = win.w - tabW - gap, win.h
	local goW, xRoom = q(220, 112), q(122, 56)
	local go = press("dark", "WAYPOINT", q(26, 14), { Name = "Waypoint", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -xRoom, 0, q(16, 3)), Size = UDim2.fromOffset(goW, q(70, 38)), ZIndex = 3, Parent = win.frame })
	go.Activated:Connect(goThere)
	local info = line(win.frame, "", q(24, 12.5), nil, { Name = "Info", TextXAlignment = RIGHT, Position = UDim2.fromOffset(win.free + q(10, 5), q(26, 11)), Size = UDim2.new(1, -win.free - xRoom - goW - q(26, 13), 0, q(50, 24)) })
	local body = new("Frame", { Name = "Body", BackgroundTransparency = 1, Position = UDim2.fromOffset(tabW + gap, 0), Size = UDim2.fromOffset(bodyW, bodyH), Parent = win.page })
	local tabButtons: { [string]: { any } } = {}
	local ticker: (() -> ())? = nil
	local function show(which: string, moves: boolean?)
		screenTab = which
		for id, b in tabButtons do
			Pack.paint(b[1], if id == which then "pick" else "dark", nil, "cyan")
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
		local st = state :: any
		info.Text = string.format("%d READY  ·  claim at Legends Rewards", st.ready or 0)
	end
	local tabH = (bodyH - (#TABS - 1) * tabGap) / #TABS
	for i, t in TABS do
		local b, word = press("dark", t[2], q(26, 13.5), { Name = "Tab_" .. t[1], Position = UDim2.fromOffset(0, (i - 1) * (tabH + tabGap)), Size = UDim2.fromOffset(tabW, tabH), Parent = win.page })
		tabButtons[t[1]] = { b, word }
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
	state = st
	stateAt = os.clock()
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
				UI.toast(string.format("Playtime gift ready (%d minutes): claim it at Legends Rewards", tonumber(msg.minutes) or 0))
				Audio.cutUp(4, "GIFT")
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
