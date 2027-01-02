--!strict
--[[
	KeyList (client, 2 Jan 2027, owner, with a picture of another game: "on the right side it shows the controls and that controls
	gui on right side doesnt even bother players. we should have like that too for keyboard players"): a slim list on the right
	edge, between the round map and the dial: the key, and a white drawing of what it does. Only in a car, only with a keyboard;
	phones, gamepads and open windows never see it. A row only stands there when the key does something in THIS car
	(Q / E with a manual gearbox, SHIFT with a bottle). A pressed key lights up for a moment. Settings: "Controls on screen".
	  KeyList.start(o)   o.info() -> { manual, nitro, electric } or nil when not driving, o.hidden() -> true: switched off,
	                     o.mapLow() -> true: the round map stands over the dial
]]
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Pack = require(script.Parent:WaitForChild("PackKit")) :: any
local UI = require(script.Parent:WaitForChild("UI")) :: any

local KeyList = {}

local K = Enum.KeyCode
type Row = { keys: { Enum.KeyCode }, word: string, icon: string, when: string? }
local ROWS: { Row } = {
	{ keys = { K.F }, word = "F", icon = "out" },
	{ keys = { K.Space }, word = "SPACE", icon = "brake" },
	{ keys = { K.LeftShift, K.B }, word = "SHIFT", icon = "nitro", when = "nitro" },
	{ keys = { K.Z, K.X, K.C }, word = "Z X C", icon = "signals" },
	{ keys = { K.V }, word = "V", icon = "camera" },
	{ keys = { K.L }, word = "L", icon = "light" },
	{ keys = { K.R }, word = "R", icon = "radio" },
	{ keys = { K.U }, word = "U", icon = "siren", when = "siren" }, -- (a police or fire car's emergency lights)
	{ keys = { K.M }, word = "M", icon = "gearbox", when = "gears" },
	{ keys = { K.Q, K.E }, word = "Q E", icon = "gear", when = "manual" },
	{ keys = { K.G }, word = "G", icon = "cars" },
	{ keys = { K.J }, word = "J", icon = "player", when = "team" }, -- (the department's radio: only with a colleague here)
}
local HIGH, WIDE = 27, 96 -- drawing px on a 900 px high screen
local OVER_DIAL = 296 -- from the bottom edge to the lowest row (the corner over the round dial is free)

function KeyList.start(o: { info: () -> { [string]: boolean }?, hidden: () -> boolean, mapLow: () -> boolean })
	if UI.isTouch then
		return
	end
	local list = Pack.scaled({
		Name = "KeyList",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 0, 1, -OVER_DIAL),
		Size = UDim2.fromOffset(WIDE, HIGH),
		Visible = false,
		Parent = UI.screen(),
	})
	UI.keysShown = function(): boolean
		return list.Visible
	end
	-- a soft dark ground that is gone towards the road: white reads on a white wall too
	local ground = Instance.new("Frame")
	ground.BackgroundColor3, ground.BorderSizePixel, ground.Size = Pack.INK, 0, UDim2.fromScale(1, 1)
	local fade = Instance.new("UIGradient")
	fade.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 0.72), NumberSequenceKeypoint.new(1, 0.5) })
	fade.Parent = ground
	ground.Parent = list

	local made: { { row: Row, frame: any, word: any, icon: any, line: any } } = {}
	for _, row in ROWS do
		local f = Instance.new("Frame")
		f.Name, f.BackgroundTransparency, f.Size = row.icon, 1, UDim2.new(1, 0, 0, HIGH)
		local word = Pack.text(row.word, 15, 0, { TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -40, 1, 0), ZIndex = 2, Parent = f })
		local icon = Pack.icon(row.icon, 20, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -21, 0.5, 0), ZIndex = 2, Parent = f })
		local line = Instance.new("Frame")
		line.BackgroundColor3, line.BackgroundTransparency, line.BorderSizePixel = Color3.new(1, 1, 1), 0.78, 0
		line.AnchorPoint, line.Position, line.Size = Vector2.new(1, 1), UDim2.fromScale(1, 1), UDim2.new(1, -24, 0, 1)
		line.Parent = f
		f.Parent = list
		table.insert(made, { row = row, frame = f, word = word, icon = icon, line = line })
	end

	local was = ""
	local function look()
		local info = if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and not Pack.phone and not o.hidden() and not UI.isGarageOpen() and not Pack.isUp() then o.info() else nil
		if not info then
			list.Visible = false
			return
		end
		list.Visible = true
		-- (the round map can stand over the dial: then the list stands beside the map)
		local corner = if o.mapLow() then 262 else 0
		local team = (require(script.Parent:WaitForChild("CrewClient")) :: any).mates()
		local now = (if team then "t" else "") .. (if UI.emergencyCar then "s" else "") .. (if info.nitro then "n" else "") .. (if info.manual then "m" else "") .. (if info.electric then "e" else "") .. corner .. Pack.scaleNow()
		if now == was then
			return
		end
		was = now
		info.gears = not info.electric
		info.manual = info.manual and not info.electric
		info.team = team
		info.siren = UI.emergencyCar == true
		local y, last = 0, nil :: any
		for _, m in made do
			local on = m.row.when == nil or info[m.row.when] == true
			m.frame.Visible = on
			if on then
				m.frame.Position = UDim2.fromOffset(0, y)
				m.line.Visible = true
				y += HIGH
				last = m
			end
		end
		if last then
			last.line.Visible = false
		end
		list.Size = UDim2.fromOffset(WIDE, y)
		list.Position = UDim2.new(1, -corner * Pack.scaleNow(), 1, -OVER_DIAL * Pack.scaleNow())
	end

	UserInputService.InputBegan:Connect(function(input)
		if not list.Visible or UserInputService:GetFocusedTextBox() then
			return
		end
		for _, m in made do
			if table.find(m.row.keys, input.KeyCode) then
				m.word.TextColor3, m.icon.ImageColor3 = Pack.GOLD, Pack.GOLD
				task.delay(0.18, function()
					m.word.TextColor3, m.icon.ImageColor3 = Pack.WHITE, Color3.new(1, 1, 1)
				end)
			end
		end
	end)

	local t = 1
	RunService.Heartbeat:Connect(function(dt: number)
		t += dt
		if t >= 0.25 then -- (four looks a second, nothing per frame)
			t = 0
			look()
		end
	end)
end

return KeyList
