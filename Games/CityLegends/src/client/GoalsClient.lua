--[[
	GoalsClient (see server/Goals.lua; owner, 2026-10-30, from the driving games research)
	  * the Legends Path tracker on the HUD: the next goal, how far you are, what it pays (tap it
	    for the full list)
	  * the GOALS screen (the GOALS side button): PATH (every goal), DAILY (today's 3 tasks and
	    when new ones come), STREAK (the 7 days, CLAIM)
	  * a popup and a sound when a goal or task is done
	The screen is the menu's window (PackKit.open, 24 Dec).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Pack = require(script.Parent:WaitForChild("PackKit"))

local GoalsClient = {}

local player = Players.LocalPlayer
local Theme = Config.Theme
local kit = UI.kit
local new = kit.new

local call: RemoteFunction? = nil
local state: { [string]: any }? = nil
local stateAt = 0 -- os.clock() when the state came (for the countdowns)

local tracker: TextButton? = nil
local trackerText: TextLabel? = nil
local trackerSub: TextLabel? = nil

local screen: Frame? = nil
local screenTab = "path"
local refreshScreen: (() -> ())? = nil

local function clock(secs: number): string
	secs = math.max(0, math.floor(secs))
	local h = math.floor(secs / 3600)
	local m = math.floor(secs % 3600 / 60)
	local s = secs % 60
	return if h > 0 then string.format("%d:%02d:%02d", h, m, s) else string.format("%d:%02d", m, s)
end

local function count(have: number, need: number): string
	local function n(x: number): string
		return if x == math.floor(x) then tostring(x) else string.format("%.1f", x)
	end
	return n(have) .. " / " .. n(need)
end

local function invoke(what: string): any
	if not call then
		return nil
	end
	local ok, result = pcall(function()
		return (call :: RemoteFunction):InvokeServer(what)
	end)
	return if ok then result else nil
end

---------------------------------------------------------------------
-- The HUD tracker: the next goal as plain outlined words under the round map, what it pays under them
-- (24 Dec, the approved drawing; the path's number and bar are on the Goals screen)
---------------------------------------------------------------------
local LINE = if UI.isTouch then 18 else 32 -- one line of the goal's words (drawing px)

-- the reward stands right under the last line of the words
local function placeReward()
	local text, sub, t = trackerText :: TextLabel, trackerSub :: TextLabel, tracker :: TextButton
	local two = text.AbsoluteSize.Y > 0 and text.TextBounds.Y > text.AbsoluteSize.Y * 0.62
	local y = (if two then 2 else 1) * LINE + (if UI.isTouch then 2 else 4)
	sub.Position = UDim2.fromOffset(0, y)
	t.Size = UDim2.new(1, 0, 0, y + (if UI.isTouch then 26 else 38)) -- (phones: a finger high)
end

local function buildTracker()
	local stack = UI.rightStack()
	if not stack then
		return
	end
	local touch = UI.isTouch
	local t: TextButton = new("TextButton", { Name = "GoalTracker", AutoButtonColor = false, Text = "", BackgroundTransparency = 1, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 60), Parent = stack })
	tracker = t
	local words = Pack.text("", if touch then 14 else 26, if touch then 3.6 else 6, { Name = "Goal", TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, 0, 0, LINE * 2 + 2), Parent = t })
	trackerText = words
	trackerSub = Pack.text("", if touch then 16 else 30, if touch then 4.5 else 7, { Name = "Pays", RichText = true, TextColor3 = Pack.MONEY, TextXAlignment = Enum.TextXAlignment.Right, Size = UDim2.new(1, 0, 0, if touch then 20 else 36), Parent = t })
	words:GetPropertyChangedSignal("TextBounds"):Connect(placeReward)
	placeReward()
	t.Activated:Connect(function()
		Audio.click()
		GoalsClient.open(if state and (state :: any).gg then "gg" else "path")
	end)
end

local function refreshTracker()
	local st = state
	if not (tracker and st) then
		return
	end
	local text, sub = trackerText :: TextLabel, trackerSub :: TextLabel
	-- (how far you are, white, only when there is something to count; then what it pays, green)
	local function show(words: string, have: number, need: number, pays: string)
		text.Text = words
		sub.Text = (if need > 1 then '<font color="#ffffff">' .. count(have, need) .. "</font>   " else "") .. pays
	end
	-- (2026-11-17) while GG Gaming Fest is live and its quest isn't done, the tracker shows the next quest step
	local gg = st.gg
	if gg and gg.done < gg.total then
		for _, step in gg.list do
			if not step.done then
				show(step.text, step.have, step.need, "+" .. step.pts .. " PTS")
				return
			end
		end
	end
	local nxt = st.next
	if nxt then
		show(nxt.text, nxt.have, nxt.need, "+" .. UI.formatCash(nxt.cash))
	else
		show("Every goal done: a true legend", 0, 0, "")
	end
end

---------------------------------------------------------------------
-- The GOALS screen
---------------------------------------------------------------------
local function closeScreen()
	if screen then
		screen:Destroy()
		screen = nil
	end
	refreshScreen = nil
end

-- phones are drawn at 390 high, PC at 900 (as the menu's pages)
local function q(pc: number, ph: number): number
	return if Pack.phone then ph else pc
end
local LEFT, RIGHT, CENTER = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right, Enum.TextXAlignment.Center

local function pays(g: any): string
	return if g.pts then "+" .. g.pts .. " PTS" else "+" .. UI.formatCash(g.cash)
end

local function bar(parent: Instance, k: number, props: { [string]: any })
	local f, fill = Pack.bar(props, q(4, 2))
	fill.Size = UDim2.fromScale(math.clamp(k, 0, 1), 1)
	f.Parent = parent
end

-- PATH (and the GG quest): two goals side by side; done ones are dim with a tick, the next one has an edge in the window's colour
local function buildPath(win: any, body: Frame, items: { any }?)
	local entries = items or (state :: any).path
	local gap, h = q(14, 7), q(112, 58)
	local list = new("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = q(10, 5),
		ScrollBarImageColor3 = Pack.SCROLL,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.fromOffset(0, math.ceil(#entries / 2) * (h + gap) - gap),
		Parent = body,
	})
	local nextOne: number? = nil
	for i, g in entries do
		local col, r = (i - 1) % 2, (i - 1) // 2
		local cell = new("Frame", { Name = "Goal" .. i, BackgroundTransparency = 1, Position = UDim2.new(col / 2, if col == 1 then -q(4, 2) else 0, 0, r * (h + gap)), Size = UDim2.new(0.5, -gap / 2 - q(8, 4), 0, h), Parent = list })
		local isNext = not g.done and not nextOne
		if isNext then
			nextOne = r
		end
		Pack.piece(if isNext then "blue" else "tile", nil, { Size = UDim2.fromScale(1, 1), ImageTransparency = if g.done then 0.45 else 0, Parent = cell })
		if isNext then
			new("Frame", { Name = "Next", BackgroundColor3 = Pack.ACCENTS.cyan, BorderSizePixel = 0, Position = UDim2.fromOffset(q(5, 2.5), q(5, 2.5)), Size = UDim2.new(0, q(10, 5), 1, -q(10, 5)), ZIndex = 2, Parent = cell })
		end
		local dim = if g.done then 0.35 else 0
		local x = q(84, 40)
		Pack.text(if g.done then "✓" else tostring(i), q(34, 17), q(7, 4), { TextColor3 = if g.done then Pack.MONEY else Pack.WHITE, Position = UDim2.fromOffset(q(14, 7), 0), Size = UDim2.new(0, x - q(20, 10), 1, 0), ZIndex = 3, Parent = cell })
		local words = Pack.text(g.text, q(26, 14), 0, { TextTransparency = dim, TextXAlignment = LEFT, Position = UDim2.fromOffset(x, q(14, 7)), Size = UDim2.new(1, -x - q(16, 8), 0, q(34, 18)), ZIndex = 3, Parent = cell })
		Pack.fitLine(words, function()
			return Pack.textSize(q(26, 14))
		end, q(16, 10))
		local low = q(62, 32)
		if not g.done then
			-- (from the right: the pay up to +$99,999,999, the count, the bar)
			bar(cell, if g.need > 0 then g.have / g.need else 0, { Position = UDim2.fromOffset(x, low + q(8, 4)), Size = UDim2.new(1, -x - q(346, 184), 0, q(16, 8)), ZIndex = 3 })
			local have = Pack.text(count(g.have, g.need), q(22, 12), 0, { TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(206, 112), 0, low), Size = UDim2.fromOffset(q(130, 64), q(32, 16)), ZIndex = 3, Parent = cell })
			Pack.fitLine(have, function()
				return Pack.textSize(q(22, 12))
			end, 9)
		end
		Pack.text(pays(g), q(26, 14), if g.done then 0 else q(6, 3.4), { TextTransparency = dim, TextColor3 = Pack.MONEY, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(16, 9), 0, low), Size = UDim2.fromOffset(q(186, 100), q(32, 16)), ZIndex = 3, Parent = cell })
	end
	-- the next goal's row near the top (CanvasPosition counts screen px)
	if nextOne then
		list.CanvasPosition = Vector2.new(0, math.max(0, nextOne - 1) * (h + gap) * win.scale.Scale)
	end
end

-- today's three tasks: three tall cards
local DAILY_LOOK = { "amber", "blue", "violet" }
local function buildDaily(body: Frame)
	local gap = q(18, 9)
	local tasks = (state :: any).tasks
	for i, t in tasks do
		local n = #tasks
		local c = Pack.card(Pack.LOOK[if t.done then "green" else DAILY_LOOK[(i - 1) % 3 + 1]], { Name = "Task" .. i, Position = UDim2.new((i - 1) / n, (i - 1) * gap / n, 0, 0), Size = UDim2.new(1 / n, -(n - 1) * gap / n, 1, 0), Parent = body })
		Pack.icon(if t.done then "star" else "flag", q(150, 62), { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, q(30, 10)), ZIndex = 3, Parent = c })
		Pack.text(t.text, q(32, 16.5), q(8, 4.4), { TextWrapped = true, Position = UDim2.fromOffset(q(20, 9), q(200, 78)), Size = UDim2.new(1, -q(40, 18), 0, q(130, 62)), ZIndex = 3, Parent = c })
		bar(c, if t.need > 0 then t.have / t.need else 0, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, q(28, 14), 1, -q(128, 62)), Size = UDim2.new(1, -q(56, 28), 0, q(22, 11)), ZIndex = 3 })
		Pack.text(if t.done then "DONE" else count(t.have, t.need), q(26, 14), q(7, 3.8), { TextColor3 = if t.done then Pack.MONEY else Pack.WHITE, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -q(156, 76)), Size = UDim2.new(1, 0, 0, q(34, 18)), ZIndex = 3, Parent = c })
		Pack.text("+" .. UI.formatCash(t.cash), q(44, 23), q(10, 5.6), { TextColor3 = Pack.MONEY, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -q(38, 18)), Size = UDim2.new(1, 0, 0, q(60, 30)), ZIndex = 3, Parent = c })
	end
end

-- the seven days and CLAIM. Returns what keeps its countdown right
local function buildStreak(body: Frame): () -> ()
	local s = (state :: any).streak
	local gap, btnH = q(14, 7), q(92, 48)
	local days = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -btnH - q(76, 38)), Parent = body })
	for d = 1, 7 do
		local reward = s.rewards[d]
		local isNext, past, car = d == s.day, d < s.day, reward == "car"
		local c = Pack.card(Pack.LOOK[if past then "green" elseif car then "gold" elseif isNext then "cyan" else "grey"], { Name = "Day" .. d, Position = UDim2.new((d - 1) / 7, (d - 1) * gap / 7, 0, 0), Size = UDim2.new(1 / 7, -6 * gap / 7, 1, 0), Parent = days })
		Pack.text("DAY " .. d, q(28, 15), q(7, 4), { Position = UDim2.fromOffset(0, q(18, 8)), Size = UDim2.new(1, 0, 0, q(36, 19)), ZIndex = 3, Parent = c })
		Pack.icon(if car then "cars" else "gift", q(104, 50), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), ImageTransparency = if past then 0.4 else 0, ZIndex = 3, Parent = c })
		local pay = Pack.text(if past then "✓" elseif car then "FREE CAR" else UI.formatCash(reward :: number), q(28, 15), q(7, 4), { TextColor3 = if car and not past then Pack.WHITE else Pack.MONEY, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -q(18, 8)), Size = UDim2.new(1, -q(16, 8), 0, q(36, 19)), ZIndex = 3, Parent = c })
		Pack.fitLine(pay, function()
			return Pack.textSize(q(28, 15))
		end, q(16, 9))
	end
	Pack.text("Come back every day. Day 7 gives you a free car you don't own yet.\nMiss more than 2 days and the streak starts again at day 1.", q(21, 11.5), 0, { TextWrapped = true, TextXAlignment = CENTER, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -btnH - q(6, 3)), Size = UDim2.new(1, 0, 0, q(64, 32)), Parent = body })
	local claim, word = Pack.button("green", "", q(38, 20), { Name = "Claim", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(0.6, 0, 0, btnH), Parent = body })
	local ink = word:FindFirstChildOfClass("UIStroke")
	local busy = false
	local look = "green"
	local function tick()
		local left = (s.readyIn or 0) - (os.clock() - stateAt)
		local now = if left > 0 or busy then "off" else "green"
		if now ~= look then
			look = now
			Pack.paint(claim, now)
			word.TextColor3 = if now == "off" then Theme.SubText else Pack.WHITE
			if ink then
				ink.Enabled = now == "green"
			end
		end
		word.Text = if busy then "..." elseif left > 0 then "DAY " .. s.day .. " READY IN " .. clock(left) else "CLAIM DAY " .. s.day
	end
	claim.Activated:Connect(function()
		if busy or (s.readyIn or 0) - (os.clock() - stateAt) > 0 then
			return
		end
		busy = true
		tick()
		GoalsClient.claimStreak()
		busy = false
	end)
	tick()
	return tick
end

function GoalsClient.open(tab: string?)
	if screen then
		closeScreen()
		if not tab then
			return
		end
	end
	if not state then
		local st = invoke("state")
		if type(st) == "table" then
			state = st
			stateAt = os.clock()
		else
			UI.toast("Goals are still loading: try again", Theme.Warning)
			return
		end
	end
	screenTab = tab or screenTab
	local win = Pack.open(UI.screen(), "GOALS", closeScreen)
	local back = win.back
	screen = back
	-- the tabs, beside the title
	local tabs = { { "path", "PATH" }, { "daily", "DAILY" }, { "streak", "STREAK" } }
	-- (2026-11-17) the GG Quest's tab while GG Gaming Fest is live
	if (state :: any).gg then
		table.insert(tabs, 1, { "gg", "GG QUEST" })
	elseif screenTab == "gg" then
		screenTab = "path"
	end
	local gap = q(12, 6)
	local free = win.frame.Size.X.Offset - win.free - q(100, 52)
	local tw = math.min(q(190, 96), math.floor((free - q(300, 118)) / #tabs) - gap) -- (the words beside them keep their room)
	local buttons: { [string]: { any } } = {}
	local ticker: (() -> ())? = nil
	local info = Pack.text("", q(26, 13), 0, { Name = "Info", TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(126, 58), 0, q(26, 11)), Size = UDim2.fromOffset(free - #tabs * (tw + gap) - q(28, 7), q(50, 24)), ZIndex = 3, Parent = win.frame })
	Pack.fitLine(info, function()
		return Pack.textSize(q(26, 13))
	end, q(18, 9))
	local function show(which: string)
		screenTab = which
		for id, b in buttons do
			Pack.paint(b[1], if id == which then "tab" else "dark", nil, "cyan")
		end
		win.page:ClearAllChildren()
		ticker = nil
		local st = state :: any
		local note = ""
		if which == "path" then
			buildPath(win, win.page)
			note = if Pack.phone then st.done .. " / " .. st.total else string.format("LEGENDS PATH: %d OF %d DONE", st.done, st.total)
		elseif which == "gg" and st.gg then
			buildPath(win, win.page, st.gg.list)
			note = st.gg.pts .. " PTS"
		elseif which == "daily" then
			buildDaily(win.page)
			ticker = function()
				info.Text = "NEW TASKS IN " .. clock((st.tasksIn or 0) - (os.clock() - stateAt))
			end
		else
			ticker = buildStreak(win.page)
		end
		info.Text = note
		if ticker then
			ticker()
		end
	end
	for i, t in tabs do
		local b, word = Pack.button("dark", t[2], q(28, 14), { Name = "Tab_" .. t[1], Position = UDim2.fromOffset(win.free + (i - 1) * (tw + gap), q(16, 3)), Size = UDim2.fromOffset(tw, q(70, 38)), ZIndex = 3, Parent = win.frame })
		buttons[t[1]] = { b, word }
		b.Activated:Connect(function()
			Audio.click()
			show(t[1])
		end)
	end
	refreshScreen = function()
		show(screenTab)
	end
	show(screenTab)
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

---------------------------------------------------------------------
-- The streak (also claimed from the streak card on the HUD: Main.client's UI.onDailyClaim)
---------------------------------------------------------------------
function GoalsClient.claimStreak()
	if UI.onDailyClaim then
		UI.onDailyClaim()
	end
end

-- the streak card and the GOALS dot follow the state
local function applyStreak()
	local st = state
	if not st then
		return
	end
	local s = st.streak
	local reward = s.rewards[s.day]
	UI.setStreak(s.day, if reward == "car" then "FREE CAR" else UI.formatCash(reward), (s.readyIn or 0) - (os.clock() - stateAt))
end

local function setState(st: any)
	local before = state
	state = st
	stateAt = os.clock()
	refreshTracker()
	applyStreak()
	-- (the open list is rebuilt only when something in it changed: no jumping while you scroll)
	if refreshScreen and screen then
		local changed = not before or before.done ~= st.done or screenTab ~= "path"
		if changed then
			refreshScreen()
		end
	end
end

-- the Legends Path for the main menu: goals done, how many, the next one ({ text, have, need, cash })
function GoalsClient.getState(): (number, number, any)
	local st = state
	if not st then
		return 0, 0, nil
	end
	return st.done or 0, st.total or 0, st.next
end

function GoalsClient.init()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	call = remotes:WaitForChild("GoalsCall", 30) :: RemoteFunction?
	local push = remotes:WaitForChild("GoalsPush", 30) :: RemoteEvent?
	buildTracker()
	UI.onGoalsButton = function()
		GoalsClient.open(nil)
	end
	if push then
		push.OnClientEvent:Connect(function(msg: any)
			if type(msg) ~= "table" then
				return
			end
			if msg.kind == "state" and type(msg.state) == "table" then
				setState(msg.state)
			elseif msg.kind == "done" then
				local what = if msg.what == "task" then "DAILY TASK DONE" elseif msg.what == "gg" then "GG QUEST +" .. tostring(msg.pts) .. " PTS" elseif msg.what == "ggwrap" then "GGFEST LOOK UNLOCKED" else "GOAL DONE"
				UI.popup(what, tonumber(msg.cash) or 0, Theme.Money)
				UI.toast(tostring(msg.text), Theme.Money)
				Audio.cutUp(8, "goal")
			end
		end)
	end
	task.spawn(function()
		local st = invoke("state")
		if type(st) == "table" then
			setState(st)
		end
	end)
	-- a race / delivery / duel card takes the tracker's spot under the minimap while it shows
	task.spawn(function()
		while true do
			task.wait(0.4)
			local t = tracker
			local hudGui = player.PlayerGui:FindFirstChild("ActivitiesHUD")
			local card = hudGui and hudGui:FindFirstChild("RunCard", true)
			if t then
				-- (24 Dec) in the car on a phone too: it is only words now, right under the map
				t.Visible = state ~= nil and not (card and (card :: Frame).Visible) and not UI.hudGoalsOff
			end
		end
	end)
end

return GoalsClient
