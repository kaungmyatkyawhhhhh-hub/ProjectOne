--[[
	SidePage (client, 27 Dec 2026; owner: "i want the game to be like jailbreak"): CHOOSE YOUR SIDE. Two big photo cards,
	BREAK OUT and POLICE, and a low one under them, JUST DRIVE. The whole card is the button: one tap = you are in the game.
	  * a new player gets it after the language page (no way round it); DRIVE on the start screen opens it for everybody else;
	    in the game it is Menu > More > Change side (your side now: outline and glow)
	  * what a tap does: MainMenu's M.side -> Main.client's menuApi.side -> server/Round.lua. Off switch: Config.SideStart
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay"))
local Items = require(script.Parent:WaitForChild("ShopItems"))

local SidePage = {}
SidePage.onOpen = nil :: (() -> ())?
SidePage.shown = false
local player = Players.LocalPlayer
local new, text = Pack.new, Pack.text
local SOFT = Color3.fromRGB(214, 218, 224)

-- our own in-game photos. "" = not taken yet: STAND_IN, a cut-out picture we already have
SidePage.SidePics = {
	out = "", -- wide 3:2, fills the card: what counts in the middle, the words lie over the lowest third
	police = "", -- the same
	drive = "", -- wide 2:1, the left end of the low card
}
local STAND_IN = { out = Items.ART.cash3, police = Items.ART.job_police, drive = Items.ART.menu_garage }

local function q(pc: number, ph: number): number
	return if Pack.phone then ph else pc
end

-- a sound of our own when it is in (shared/SoundBank or ConfigSounds), else one the game has
function SidePage.sound(key: string, volume: number, instead: () -> ())
	if SoundPlay.has(key) or (Config.Sounds :: any)[key] then
		Audio.play(key, volume)
	else
		instead()
	end
end
local SOUND: { [string]: () -> () } = {
	out = function()
		SidePage.sound("SideOut", 0.8, function()
			Audio.play("RobBolt", 0.7, 0.7)
		end)
	end,
	police = function()
		SidePage.sound("SidePolice", 0.7, function()
			local s = Audio.play("Siren", 0.22)
			task.delay(1.1, function()
				if s.Parent then
					s:Stop()
				end
			end)
		end)
	end,
	drive = function()
		SidePage.sound("SideDrive", 0.6, function()
			Audio.play("EngineStart", 0.4)
		end)
	end,
}

local function photo(card: any, id: string, area: UDim2, props: { [string]: any })
	local pic = SidePage.SidePics[id]
	local whole = pic ~= ""
	local p = new("ImageLabel", { Name = "Photo", BackgroundTransparency = 1, Image = if whole then pic else STAND_IN[id], ScaleType = if whole then Enum.ScaleType.Crop else Enum.ScaleType.Fit })
	if whole then
		p.Position, p.Size = UDim2.fromOffset(1, 1), area
	else
		for k, v in props do
			p[k] = v
		end
	end
	p.Parent = card
end

local function chosen(card: any)
	new("UIStroke", { Name = "Pick", Color = Pack.WHITE, Thickness = q(6, 3), LineJoinMode = Enum.LineJoinMode.Miter, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = card })
	local e = math.ceil(Pack.K * 1.6)
	local glow = new("Frame", { Name = "Glow", BackgroundColor3 = Pack.PICKED, BorderSizePixel = 0, Position = UDim2.fromOffset(e, e), Size = UDim2.new(1, -2 * e, 1, -2 * e), ZIndex = 2, Parent = card })
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.55), Parent = glow })
end

function SidePage.current(): string
	return if player:GetAttribute("Officer") then "police" elseif player:GetAttribute("Side") == "out" then "out" else "drive"
end

-- how: "new" = no way round it; "more" = in the game, from the MORE page; nil = DRIVE on the start screen
function SidePage.open(M: any, how: string?)
	SidePage.shown = true
	if SidePage.onOpen then
		SidePage.onOpen() -- (client/RoundClient: the prison comes in meanwhile)
	end
	local back = nil
	if how == "new" then
		back = function() end
	elseif how == "more" then
		back = M.more
	end
	local win = M.window("CHOOSE YOUR SIDE", back)
	if how == "new" and win.x then
		win.x.Visible = false
	end
	local now = if how == "more" and not M.starting() then SidePage.current() else nil
	local gap, foot = q(24, 12), q(132, 66)
	local done = false
	local function button(id: string, card: any)
		card.Name = id
		card.Parent = win.page
		if id == now then
			chosen(card)
		end
		M.focus(card, function()
			if done then
				return
			end
			done = true
			Pack.hop(card)
			if id == now then
				Audio.ui("Confirm")
				M.play()
				return
			end
			SOUND[id]()
			task.delay(0.22, M.side, id)
		end)
	end
	for i, c in { { "out", "BREAK OUT", "Get out, rob, get away", "go" }, { "police", "POLICE", "Catch robbers, get paid", "blue" } } do
		local card = Pack.card(Pack.LOOK.grey, { Position = UDim2.new((i - 1) / 2, (i - 1) * gap / 2, 0, 0), Size = UDim2.new(0.5, -gap / 2, 1, -foot - gap) }, "TextButton")
		photo(card, c[1], UDim2.new(1, -2, 1, -2), { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, q(16, 6)), Size = UDim2.new(0.9, 0, 1, -q(200, 98)) })
		local dark = new("Frame", { Name = "Shade", BackgroundColor3 = Pack.INK, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 1, 1, -1), Size = UDim2.new(1, -2, 0.6, 0), Parent = card })
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.2), Parent = dark })
		local line = text(c[3], q(28, 14.5), q(6, 3.6), { Name = "Line", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -q(134, 67)), Size = UDim2.new(1, -q(40, 20), 0, q(38, 20)), ZIndex = 4, Parent = card })
		Pack.fit(line, line.TextSize, 9)
		local plate = Pack.piece(c[4], nil, { Name = "Plate", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -q(24, 12)), Size = UDim2.new(1, -q(48, 24), 0, q(100, 50)), ZIndex = 4, Parent = card })
		text(c[2], q(52, 27), q(9, 5), { Name = "Title", ZIndex = 5, Parent = plate })
		button(c[1], card)
	end
	local low = Pack.card(Pack.LOOK.grey, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, foot) }, "TextButton")
	photo(low, "drive", UDim2.new(0, q(264, 132), 1, -2), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, q(30, 16), 0.5, 0), Size = UDim2.new(0, q(230, 116), 1, -q(12, 6)) })
	local x = q(290, 146)
	text("JUST DRIVE", q(42, 22), q(8, 4.4), { Name = "Title", TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0, x, 0.5, -q(46, 23)), Size = UDim2.new(1, -x - q(20, 10), 0, q(52, 27)), ZIndex = 4, Parent = low })
	text("Your car, the whole city", q(25, 13), q(5, 3.2), { Name = "Line", TextColor3 = SOFT, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0, x, 0.5, q(8, 4)), Size = UDim2.new(1, -x - q(20, 10), 0, q(34, 18)), ZIndex = 4, Parent = low })
	button("drive", low)
	M.enterCards(win.page)
end

return SidePage
