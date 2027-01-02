--!strict
--[[
	CrewClient (client, 2 Jan 2027): the radio of your department (server/Crew, shared/CrewData). It exists only while a colleague is in
	this server: alone you never see it.
	  keyboard: J opens the four words, a click says one. Phone: the radio sign under the job line, or a touch on a call that comes in
	  a call that comes in: one line at the top with the callsign, the radio's crackle; "help" and "follow me" stand on both maps for
	  a minute (client/MapSigns.crew). A touch on that line answers "on my way" and leads you there
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Data = require(Shared:WaitForChild("CrewData"))
local Strings = require(Shared:WaitForChild("Strings")) :: any
local Pack = require(script.Parent:WaitForChild("PackKit")) :: any
local UI = require(script.Parent:WaitForChild("UI")) :: any
local Audio = require(script.Parent:WaitForChild("Audio")) :: any
local Ask = require(script.Parent:WaitForChild("Ask")) :: any
local TopRow = require(script.Parent:WaitForChild("TopRow")) :: any
local MapSigns = require(script.Parent:WaitForChild("MapSigns")) :: any
local Minimap = require(script.Parent:WaitForChild("Minimap")) :: any

local CrewClient = {}
local player = Players.LocalPlayer
local KEY = Enum.KeyCode.J
local radio: RemoteEvent? = nil
local words: any, line: any, sign: any = nil, nil, nil
local lineAt: Vector3? = nil
local token, saidAt = 0, -math.huge

-- somebody of your department is here
function CrewClient.mates(): boolean
	local dept = player:GetAttribute("Dept")
	if dept then
		for _, p in Players:GetPlayers() do
			if p ~= player and p:GetAttribute("Dept") == dept then
				return true
			end
		end
	end
	return false
end

local function shut()
	if words then
		words.Visible = false
	end
end
local function say(id: string)
	shut()
	if not radio or os.clock() - saidAt < Data.Gap then
		Audio.ui("Error")
		return
	end
	saidAt = os.clock()
	radio:FireServer(id)
end

local function open()
	if words and words.Visible then
		shut()
		return
	end
	if not CrewClient.mates() or UI.modalOpen or Pack.isUp() then
		return
	end
	local touch = UI.isTouch
	local w, h, gap = if touch then 118 else 168, if touch then 40 else 44, if touch then 6 else 8
	if not words then
		local f = Pack.scaled({
			Name = "CrewWords", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, if touch then 0.5 else 0.66),
			Size = UDim2.fromOffset(w * 4 + gap * 3, h), Visible = false, ZIndex = 30, Parent = UI.screen(),
		})
		for i, id in Data.Talk do
			local b = Pack.button(if id == "help" then "red" else "dark", Strings.get("crew." .. id), if touch then 13 else 17, {
				Name = id, Position = UDim2.fromOffset((i - 1) * (w + gap), 0), Size = UDim2.fromOffset(w, h), ZIndex = 31, Parent = f,
			})
			b.Activated:Connect(function()
				say(id)
			end)
		end
		words = f
	end
	words.Visible = true
	Pack.hop(words, 0.92)
	Audio.click()
	token += 1
	local my = token
	task.delay(6, function()
		if my == token then
			shut()
		end
	end)
end

local hearToken = 0
local function hear(m: any)
	if type(m) ~= "table" or not table.find(Data.Talk, m.id) then
		return
	end
	local mine = m.user == player.UserId
	Audio.play("WorkRadio", if mine then 0.5 else 0.9)
	if typeof(m.at) == "Vector3" and not mine then
		MapSigns.crew(m.user, tostring(m.who), m.at, os.clock() + Data.Sign)
	elseif m.id == "done" then
		MapSigns.crew(m.user, "", nil, 0)
	end
	if not line then
		local touch = UI.isTouch
		local b = Pack.scaled({
			Name = "CrewLine", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, if touch then 52 else 96),
			Size = UDim2.fromOffset(if touch then 330 else 560, if touch then 34 else 44), Visible = false, ZIndex = 20, Parent = UI.screen(),
		})
		local t = Pack.text("", if touch then 15 else 23, if touch then 4 else 6, { Name = "Word", Size = UDim2.fromScale(1, 1), ZIndex = 21, Parent = b })
		local hit = Instance.new("TextButton")
		hit.Name, hit.Text, hit.BackgroundTransparency, hit.Size, hit.ZIndex, hit.Parent = "Answer", "", 1, UDim2.fromScale(1, 1), 22, b
		hit.Activated:Connect(function()
			if lineAt then
				Minimap.setWaypoint(lineAt)
				lineAt = nil
				b.Visible = false
				say("coming")
			end
		end)
		TopRow.add("Radio", b)
		line = b
	end
	lineAt = if mine then nil else m.at
	local t = line.Word
	t.Text = (if mine then Strings.get("crew.you") else tostring(m.sign or m.who)) .. ": " .. Strings.get("crew." .. m.id) .. (if lineAt then "  ›  " .. Strings.get("crew.answer") else "")
	t.TextColor3 = if m.id == "help" then Pack.GOLD else Pack.WHITE
	Pack.fit(t, if UI.isTouch then 15 else 23)
	line.Visible = true
	Pack.hop(line, 0.9)
	hearToken += 1
	local my = hearToken
	task.delay(if lineAt then 9 else 4, function()
		if my == hearToken and line then
			line.Visible = false
		end
	end)
end

function CrewClient.init()
	if not Config.Jobs.Crew then
		return
	end
	radio = Ask.remote("CrewRadio") :: RemoteEvent?
	if not radio then
		return
	end
	radio.OnClientEvent:Connect(hear)
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == KEY then
			open()
		end
	end)
	if UI.isTouch then
		-- the sign under the job line, only with a colleague here
		local s = Pack.scaled({ Name = "CrewSign", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 150, 0, 4), Size = UDim2.fromOffset(44, 44), Visible = false, ZIndex = 12, Parent = UI.screen() })
		Pack.icon("radio", 24, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 13, Parent = s })
		local hit = Instance.new("TextButton")
		hit.Name, hit.Text, hit.BackgroundTransparency, hit.Size, hit.ZIndex, hit.Parent = "Open", "", 1, UDim2.fromScale(1, 1), 14, s
		hit.Activated:Connect(open)
		sign = s
		task.spawn(function()
			while true do
				sign.Visible = CrewClient.mates() and not UI.modalOpen and not Pack.isUp()
				task.wait(1)
			end
		end)
	end
end

return CrewClient
