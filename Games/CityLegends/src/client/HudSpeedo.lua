--[[
	HudSpeedo (client): the HUD speedometer, bottom right while driving, in two styles the player picks in Settings
	(owner, 2026-11-03, `City Legends/Prompts/Speedometer style setting (digital or analogue).md`).
	Look (owner, 24 Dec 2026, vault "City Legends/2026-12-24 Pack tricks GUI - drawings.md"):
	  * Analogue: the round dial: a thick gold arc for the revs, each car's own scale and red zone, the big speed, the
	    units under it, the gear in gold at the bottom.
	  * Digital: a dark tile with the gear, the big speed and a flat rev bar.
	Both: the red zone flashes at the limiter, "LC" stands in for the units while launch control is held, a small M beside
	the gear in manual. The dial is 3 pictures (face, gold arc, red arc): each arc is cut by a see-through half-plane that
	turns, in two halves, so nothing is rebuilt while you drive and a phone draws about 25 pieces.

	HudSpeedo.build(parent, isTouch) -> the holder frame ("Speedometer"; its content is in drawing px, see PackKit.scaled)
	HudSpeedo.setStyle("Analogue" | "Digital")
	HudSpeedo.setCar(redline x1000 rpm, electric)
	HudSpeedo.update(mph, gear, rpm 0..1 (1 = the redline), kmh, manual, launch)
]]

local Pack = require(script.Parent:WaitForChild("PackKit"))
local new = Pack.new

local HudSpeedo = {}

local SPEED = Color3.fromRGB(228, 232, 242)
local RED = Color3.fromRGB(255, 112, 120) -- the numbers in the red zone
local RED_FILL = Color3.fromRGB(196, 38, 51)
local GREY = Color3.fromRGB(162, 168, 176)

---------------------------------------------------------------------
-- State
---------------------------------------------------------------------
local holder: any
local style = "Analogue"
local redline = 7
local electric = false
local dialMax = 8

local analogue: any
local numbers: any -- the scale's numbers (rebuilt per car)
local goldL: any
local goldR: any
local goldLFade: any
local goldRFade: any
local redArc: any
local redFade: any
local aGear: any
local aTag: any
local aSpeed: any
local aUnits: any

local digital: any
local dGear: any
local dTag: any
local dSpeed: any
local dUnits: any
local dFill: any
local dRed: any

local shown = 0 -- the rev reading on screen (0..1 of the dial), eased
local lastClock = os.clock()
local lastSpeed = -1
local lastGear = ""
local lastUnits = ""
local lastLit = -1
local lastFlash: boolean? = nil
local lastTag: boolean? = nil

---------------------------------------------------------------------
-- Analogue
---------------------------------------------------------------------
local A0, SWEEP = 140, 260 -- degrees clockwise from the right: bottom left, round the top, to bottom right
-- a gradient that shows the half-plane up to `Rotation` - 90 degrees and hides the rest (a hair of blur at the edge)
local CUT = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.497, 0),
	NumberSequenceKeypoint.new(0.503, 1),
	NumberSequenceKeypoint.new(1, 1),
})

local function buildNumbers()
	numbers:ClearAllChildren()
	local D = analogue.Size.X.Offset
	local step = if dialMax > 10 then 2 else 1
	for v = 0, dialMax, step do
		local a = math.rad(A0 + SWEEP * v / dialMax)
		new("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Pack.FONT,
			Text = tostring(v),
			TextSize = math.max(12, Pack.textSize(D * 16 / 208)),
			TextColor3 = if v >= redline then RED else SPEED,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5 + math.cos(a) * 62 / 208, 0.5 + math.sin(a) * 62 / 208),
			Size = UDim2.fromOffset(D * 0.12, D * 0.08),
			ZIndex = 5,
			Parent = numbers,
		})
	end
	-- the red zone: from the redline to the end (always in the right half: the scale ends just past the redline)
	redFade.Rotation = (A0 + SWEEP * redline / dialMax - 90) % 360
end

local function buildAnalogue(D: number)
	analogue = new("Frame", {
		Name = "Analogue",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(D, D),
		BackgroundTransparency = 1,
		Parent = holder,
	})
	local flat = Pack.IDS.dialFace == ""
	local face = new("ImageLabel", {
		Name = "Face",
		Image = Pack.IDS.dialFace,
		BackgroundColor3 = Pack.DARK,
		BackgroundTransparency = if flat then 0 else 1,
		Size = UDim2.fromScale(1, 1),
		Parent = analogue,
	})
	if flat then
		new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = face })
	end
	-- half of the dial at a time: a turning cut can only hide one side
	local function half(right: boolean): any
		return new("Frame", { BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromScale(if right then 0.5 else 0, 0), Size = UDim2.fromScale(0.5, 1), ZIndex = 2, Parent = analogue })
	end
	local function arc(parent: any, right: boolean, image: string, z: number): (any, any)
		local i = new("ImageLabel", { BackgroundTransparency = 1, Image = image, Position = UDim2.fromScale(if right then -1 else 0, 0), Size = UDim2.fromScale(2, 1), ZIndex = z, Parent = parent })
		return i, new("UIGradient", { Transparency = CUT, Rotation = 230, Parent = i })
	end
	local l, r = half(false), half(true)
	redArc, redFade = arc(r, true, Pack.IDS.dialRed, 2)
	goldL, goldLFade = arc(l, false, Pack.IDS.dialGold, 3)
	goldR, goldRFade = arc(r, true, Pack.IDS.dialGold, 3)
	goldR.Visible = false
	numbers = new("Frame", { Name = "Numbers", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = analogue })
	local function word(size: number, y: number, stroke: number, props: { [string]: any }): any
		props.AnchorPoint = Vector2.new(0.5, 0.5)
		props.Position = props.Position or UDim2.fromScale(0.5, (y + 4) / 208)
		props.Size = UDim2.fromScale(0.6, size / 208)
		props.ZIndex = 6
		props.Parent = analogue
		return Pack.text("", D * size / 208, D * stroke / 208, props)
	end
	aSpeed = word(54, 98, 7, { FontFace = Pack.FONT_WIDE })
	aUnits = word(17, 132, 0, { TextColor3 = SPEED })
	aUnits.TextSize = math.max(12, aUnits.TextSize)
	aGear = word(34, 170, 5, { FontFace = Pack.FONT_WIDE, TextColor3 = Pack.GOLD })
	aTag = word(17, 170, 4, { TextColor3 = Pack.WHITE, Position = UDim2.fromScale(0.62, 174 / 208), Text = "M", Visible = false })
	aTag.TextSize = math.max(12, aTag.TextSize)
end

---------------------------------------------------------------------
-- Digital
---------------------------------------------------------------------
local function buildDigital(W: number, H: number)
	digital = Pack.piece("tile", nil, {
		Name = "Digital",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(W, H),
		Visible = false,
		Parent = holder,
	})
	dGear = Pack.text("N", H * 0.46, H * 0.09, { FontFace = Pack.FONT_WIDE, TextColor3 = Pack.GOLD, Position = UDim2.fromScale(0.05, 0.1), Size = UDim2.fromScale(0.2, 0.56), ZIndex = 3, Parent = digital })
	dTag = Pack.text("M", H * 0.17, 0, { Position = UDim2.fromScale(0.21, 0.1), Size = UDim2.fromScale(0.1, 0.24), Visible = false, ZIndex = 3, Parent = digital })
	dSpeed = Pack.text("0", H * 0.52, H * 0.09, { FontFace = Pack.FONT_WIDE, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.fromScale(0.26, 0.1), Size = UDim2.fromScale(0.46, 0.56), ZIndex = 3, Parent = digital })
	dUnits = Pack.text("MPH", H * 0.17, 0, { TextColor3 = SPEED, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromScale(0.75, 0.34), Size = UDim2.fromScale(0.22, 0.24), ZIndex = 3, Parent = digital })
	for _, t in { dTag, dUnits } do
		t.TextSize = math.max(12, t.TextSize)
	end
	local bar
	bar, dFill = Pack.bar({ Position = UDim2.new(0, H * 0.12, 1, -H * 0.24), Size = UDim2.new(1, -H * 0.24, 0, H * 0.12), ZIndex = 2, Parent = digital }, Pack.K * 0.7)
	dFill.ZIndex = 3
	dRed = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), BackgroundColor3 = RED_FILL, BorderSizePixel = 0, ZIndex = 2, Parent = bar })
end

---------------------------------------------------------------------
-- API
---------------------------------------------------------------------
local function layout()
	local a = style == "Analogue"
	analogue.Visible = a
	digital.Visible = not a
	holder.Size = if a then analogue.Size else digital.Size
end

function HudSpeedo.build(parent: Instance, touch: boolean): Frame
	local D = if touch then 118 else 290
	-- (phones: left of BRAKE, as drawn)
	holder = Pack.scaled({ Name = "Speedometer", AnchorPoint = Vector2.new(1, 1), Position = if touch then UDim2.new(1, -198, 1, -8) else UDim2.new(1, -32, 1, -28), Size = UDim2.fromOffset(D, D), Parent = parent })
	buildAnalogue(D)
	buildDigital(if touch then 150 else 330, if touch then 66 else 124)
	buildNumbers()
	dRed.Size = UDim2.fromScale(1 - redline / dialMax, 1)
	layout()
	-- Studio test hook (Claude's screenshots): workspace attribute PreviewSpeedo switches the style
	if game:GetService("RunService"):IsStudio() then
		workspace:GetAttributeChangedSignal("PreviewSpeedo"):Connect(function()
			local v = workspace:GetAttribute("PreviewSpeedo")
			if type(v) == "string" then
				HudSpeedo.setStyle(v)
			end
		end)
	end
	return holder
end

function HudSpeedo.setStyle(s: string)
	style = if s == "Digital" then "Digital" else "Analogue"
	if holder then
		layout()
		lastSpeed, lastGear, lastUnits, lastLit, lastFlash = -1, "", "", -1, nil
	end
end

function HudSpeedo.getStyle(): string
	return style
end

function HudSpeedo.setCar(redlineK: number, isElectric: boolean)
	electric = isElectric
	redline = math.clamp(redlineK, 3, 20)
	dialMax = math.ceil(redline + 0.6)
	if holder then
		buildNumbers()
		dRed.Size = UDim2.fromScale(1 - redline / dialMax, 1)
		lastLit, lastFlash = -1, nil
	end
end

function HudSpeedo.update(mph: number, gear: string, rpm: number, kmh: boolean, manual: boolean, launch: boolean)
	if not holder then
		return
	end
	local now = os.clock()
	local dt = math.clamp(now - lastClock, 0, 0.1)
	lastClock = now
	-- the reading: rpm 1 = the redline; eased so it never jitters
	local target = math.clamp(rpm, 0, 1.04) * redline / dialMax
	shown += (target - shown) * math.min(1, dt * 18)
	local limiter = rpm >= 0.97 and not electric
	local flashOff = limiter and (now * 10) % 2 < 1
	-- the speed: every frame, only when it changes (no flicker)
	local vi = math.floor(math.abs(mph) * (if kmh then 1.609 else 1) + 0.5)
	if vi ~= lastSpeed then
		lastSpeed = vi
		local t = tostring(math.min(vi, 999))
		aSpeed.Text = t
		dSpeed.Text = t
		-- (three figures: a little smaller, clear of the dial's own numbers)
		local size = Pack.textSize(analogue.Size.X.Offset * (if #t > 2 then 44 else 54) / 208)
		if aSpeed.TextSize ~= size then
			aSpeed.TextSize = size
		end
	end
	local units = if launch then "LC" elseif kmh then "KM/H" else "MPH"
	if units ~= lastUnits then
		lastUnits = units
		aUnits.Text = units
		dUnits.Text = units
		aUnits.TextColor3 = if launch then Pack.GOLD else SPEED
		dUnits.TextColor3 = aUnits.TextColor3
	end
	local g = if electric and gear ~= "R" and gear ~= "N" then "D" else gear
	if g ~= lastGear then
		lastGear = g
		aGear.Text = g
		dGear.Text = g
		local col = if g == "R" then RED elseif g == "N" then GREY else Pack.GOLD
		aGear.TextColor3 = col
		dGear.TextColor3 = col
	end
	local tag = manual and not electric
	if tag ~= lastTag then
		lastTag = tag
		aTag.Visible = tag
		dTag.Visible = tag
	end
	-- (half a degree is less than a pixel on the dial: nothing is written for a smaller move)
	local lit = math.floor(math.clamp(shown, 0, 1) * SWEEP * 2 + 0.5) / 2
	if lit ~= lastLit then
		lastLit = lit
		if style == "Analogue" then
			local a = A0 + lit
			local left = (math.min(a, 270) + 90) % 360
			if goldLFade.Rotation ~= left then
				goldLFade.Rotation = left
			end
			-- (most frames the needle only moves inside one half: the pictures themselves are left alone)
			if goldL.Visible ~= (lit > 0.5) then
				goldL.Visible = lit > 0.5
			end
			if goldR.Visible ~= (a > 270) then
				goldR.Visible = a > 270
			end
			if a > 270 then
				goldRFade.Rotation = (a + 90) % 360
			end
		else
			dFill.Size = UDim2.fromScale(lit / SWEEP, 1)
		end
	end
	if flashOff ~= lastFlash then
		lastFlash = flashOff
		redArc.Visible = not flashOff
		dRed.Visible = not flashOff
		goldR.ImageTransparency = if flashOff then 0.5 else 0
	end
end

return HudSpeedo
