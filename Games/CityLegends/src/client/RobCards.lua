--[[
	RobCards (26 Dec 2026): the pay card of every robbery and car job, and the car jobs' lock (robberies: client/HandGames).
	  * lock(l, onTap): a marker runs along a bar, tap while it is on the green. l = { k, n, t0, zone, half, sweep };
	    onTap(t) asks the server and gives back its answer (nil / false: the tap didn't count, the marker runs on)
	  * pay(title, rows, cash, next): what a finished job paid, line by line; next = { words, go } is the button under it
	Moved out of client/CarJobsClient.lua, where the first version was built.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local D = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CarJobData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local TopRow = require(script.Parent:WaitForChild("TopRow"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Driving = require(script.Parent:WaitForChild("Driving"))

local RobCards = {}

local player = Players.LocalPlayer
local touch = UI.isTouch
local MINUS = Color3.fromRGB(255, 142, 132) -- (Pack.RED is too dark for small words)
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right

-- phones are drawn at 390 high, PC at 900
local function q(pc: number, ph: number): number
	return if touch then ph else pc
end

function RobCards.covered(): boolean
	return UI.modalOpen or Pack.isUp() or UI.firstDrive == true or player.PlayerGui:FindFirstChild("PhotoMode") ~= nil
end

---------------------------------------------------------------------
-- the lock
---------------------------------------------------------------------
local card: any = nil
local now: any = nil -- the lock on the card
local ask: ((number) -> any)? = nil
local stop: { RBXScriptConnection } = {}
local green: any, marker: any, tries = nil, nil, {} :: { any }
local pillsOff: any = nil -- (the GET IN button of your own car: it waits while the lock is open)
local stillAt: number? = nil -- (tapped: the marker stands where it was until the server's answer)

function RobCards.unlock()
	for _, c in stop do
		c:Disconnect()
	end
	table.clear(stop)
	if card then
		card:Destroy()
		card = nil
	end
	if pillsOff then
		pillsOff.Visible = true
		pillsOff = nil
	end
	stillAt, now = nil, nil
end

RobCards.hands = false -- (client/HandGames is open)
function RobCards.isLock(): boolean
	return card ~= nil or RobCards.hands
end

local function place(at: number)
	marker.Position = UDim2.fromScale(at, 0.5)
end

local function tap()
	local l = now
	local t = workspace:GetServerTimeNow()
	if not card or not l or stillAt or t < l.t0 then
		return
	end
	local at = D.mark(t, l.t0, l.sweep)
	stillAt = at
	place(at)
	local good = math.abs(at - l.zone) <= l.half + D.Slack
	if good then
		Audio.ui("Confirm", 0.9 + l.k * 0.12)
		tries[l.k].Size = UDim2.fromScale(1, 1)
	else
		Audio.ui("Error")
		Pack.hop(card:FindFirstChild("Face")) -- (not the card itself: its scale is the screen's)
	end
	marker.ImageColor3 = if good then Pack.MONEY else Pack.RED
	task.spawn(function()
		local res = if ask then (ask :: any)(t) else nil
		if not res and card and now == l then
			stillAt = nil -- (it didn't count: the marker runs on)
			marker.ImageColor3 = Pack.WHITE
			for i, fill in tries do
				fill.Size = UDim2.fromScale(if i < l.k then 1 else 0, 1)
			end
		end
	end)
end

local function build(n: number)
	local pills = player.PlayerGui:FindFirstChild("Pills", true)
	if pills and pills.Visible then
		pills.Visible = false
		pillsOff = pills
	end
	local w, h = q(620, 344), q(188, 112)
	card = Pack.scaled({ Name = "LockCard", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -q(60, 14)), Size = UDim2.fromOffset(w, h), Parent = UI.screen() })
	local face = Pack.strip({ Name = "Face", Size = UDim2.fromScale(1, 1), Parent = card }, "ImageButton")
	Pack.setLine(face, Color3.fromRGB(255, 190, 84))
	local side = q(22, 12)
	table.clear(tries)
	for i = 1, n do
		local gap = q(10, 6)
		local each = (w - 2 * side - (n - 1) * gap) / n
		local _, fill = Pack.bar({ Accent = "green", Position = UDim2.fromOffset(side + (i - 1) * (each + gap), q(18, 10)), Size = UDim2.fromOffset(each, q(10, 6)), ZIndex = 2, Parent = face })
		fill.ZIndex = 3
		tries[i] = fill
	end
	local bar, fill = Pack.bar({ Accent = "green", Position = UDim2.fromOffset(side, q(48, 27)), Size = UDim2.new(1, -2 * side, 0, q(38, 24)), ZIndex = 2, Parent = face })
	fill.ZIndex = 3
	green = fill
	marker = Pack.icon("down", q(58, 34), { Name = "Marker", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 5, Parent = bar })
	local b = Pack.button("green", "NOW!", q(34, 20), { Name = "Tap", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -q(16, 8)), Size = UDim2.new(1, -2 * side, 0, q(72, 44)), ZIndex = 3, Parent = face })
	if not touch then
		local key = Pack.piece("gold", 4, { Name = "Key", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Size = UDim2.fromOffset(48, 48), ZIndex = 5, Parent = b })
		Pack.text(if UserInputService.GamepadEnabled and not UserInputService.KeyboardEnabled then "X" else "E", 26, 0, { TextColor3 = Pack.ON_GOLD, ZIndex = 6, Parent = key })
	end
	-- (the press itself, not the let-go: the moment counts. The whole card is the target)
	for _, o in { face, b } do
		table.insert(stop, o.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				tap()
			end
		end))
	end
	table.insert(stop, UserInputService.InputBegan:Connect(function(input, processed)
		if (input.KeyCode == Enum.KeyCode.E and not processed) or input.KeyCode == Enum.KeyCode.ButtonX then
			tap()
		end
	end))
	table.insert(stop, RunService.RenderStepped:Connect(function()
		if now and not stillAt then
			place(D.mark(workspace:GetServerTimeNow(), now.t0, now.sweep))
		end
	end))
end

function RobCards.lock(l: any, onTap: (number) -> any)
	local n = l.n or 3
	if card and #tries ~= n then
		RobCards.unlock()
	end
	now, ask = l, onTap
	if not card then
		build(n)
	end
	for i, fill in tries do
		fill.Size = UDim2.fromScale(if i < l.k then 1 else 0, 1)
	end
	green.Position = UDim2.fromScale(l.zone - l.half, 0)
	green.Size = UDim2.fromScale(l.half * 2, 1)
	marker.ImageColor3 = Pack.WHITE
	stillAt = nil
end

---------------------------------------------------------------------
-- the pay card
---------------------------------------------------------------------
-- (under the police stars while they count)
local function payTop(): number
	return if ((player:GetAttribute("Wanted") :: number?) or 0) > 0 then q(170, 66) else q(120, 10)
end

function RobCards.pay(title: string, rows: { { any } }, cash: number, next: { words: string, go: () -> () }?)
	local mid, w = Pack.mid(q(520, 300))
	local line, head, foot = q(38, 19), q(70, 36), if next then q(84, 44) else 0
	local c = Pack.scaled({ Name = "PayCard", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, mid, 0, payTop()), Size = UDim2.fromOffset(w, head + #rows * line + q(14, 8) + foot), Parent = UI.screen() })
	TopRow.add("Pay", c)
	local face = Pack.strip({ Name = "Face", Size = UDim2.fromScale(1, 1), Parent = c }, "TextButton")
	Pack.setLine(face, Pack.MONEY)
	local side = q(24, 14)
	local function word(words: string, y: number, h: number, size: number, out: number, color: Color3, align: any): any
		return Pack.text(words, size, out, { TextColor3 = color, TextXAlignment = align, Position = UDim2.fromOffset(side, y), Size = UDim2.new(1, -2 * side, 0, h), ZIndex = 3, Parent = face })
	end
	word(title, q(8, 4), head - q(12, 6), q(26, 14.5), q(6, 3.6), Pack.WHITE, LEFT)
	local total = word("", q(8, 4), head - q(12, 6), q(40, 21), q(8, 4.5), Pack.MONEY, RIGHT)
	for i, r in rows do
		local y = head + (i - 1) * line
		word(r[1], y, line, q(22, 12), 0, Pack.WHITE, LEFT)
		word((if r[2] < 0 then "-" else "+") .. UI.formatCash(math.abs(r[2])), y, line, q(22, 12), 0, if r[2] < 0 then MINUS else Pack.WHITE, RIGHT)
	end
	local function gone()
		if c.Parent then
			c:Destroy()
		end
	end
	if next then
		local b, words = Pack.button("green", next.words, q(24, 14), { Name = "Next", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -q(14, 8)), Size = UDim2.new(1, -2 * side, 0, q(66, 40)), ZIndex = 4, Parent = face })
		Pack.fitLine(words, function()
			return Pack.textSize(q(24, 14))
		end)
		b.Activated:Connect(function()
			Audio.ui("Confirm")
			gone()
			next.go()
		end)
	end
	-- (counted up once)
	task.spawn(function()
		local t0 = os.clock()
		while c.Parent do
			local k = math.min(1, (os.clock() - t0) / 0.8)
			total.Text = UI.formatCash(math.floor(cash * k))
			if k >= 1 then
				break
			end
			task.wait()
		end
	end)
	Audio.ui("Cash")
	face.Activated:Connect(gone)
	task.spawn(function()
		local ends = os.clock() + (if next then 10 else 7)
		while c.Parent and os.clock() < ends do
			c.Visible = not RobCards.covered()
			c.Position = UDim2.new(0.5, mid, 0, payTop())
			if Driving.isDriving() and Driving.getSpeed() > 40 then
				break -- (you are off again: nothing over the road)
			end
			task.wait(0.25)
		end
		gone()
	end)
end

return RobCards
