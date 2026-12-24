--[[
	UI (client) - dark themed interface
	  * loading screen, fades, cinematic letterbox, title card
	  * main menu
	  * garage with live 3D car preview, class tabs, stats and buy/drive
	  * HUD: level + XP bar, analog rev-counter speedometer with gear, cash tab,
	    settings / shop / gifts buttons, daily gift card, controls tab, combo
	    meter, cut-up popups, level-up banner
	  * touch controls for mobile
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Frame = require(script.Parent:WaitForChild("Frame")) -- (2026-11-20) per-frame logic also runs with no render frames
local Cars = require(Shared:WaitForChild("Cars"))
local CarStats = require(Shared:WaitForChild("CarStats"))
local CarBuilder = require(Shared:WaitForChild("CarBuilder"))
local CarSkin = require(script.Parent:WaitForChild("CarSkin"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local GuiService = game:GetService("GuiService")
local HudSpeedo = require(script.Parent:WaitForChild("HudSpeedo"))

local Theme = Config.Theme
local player = Players.LocalPlayer

local UI = {}
UI.touch = { throttle = 0, brake = 0, steer = 0, handbrake = false }
UI.onLampPress = nil :: (() -> ())? -- the phone's headlight button (Driving sets these)
UI.onLampRelease = nil :: (() -> ())?
-- (Studio: workspace attribute PreviewPhone draws the phone layout at PC size, for screenshots with
-- tools/mobile/phone_preview.luau)
UI.isTouch = (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
	or (RunService:IsStudio() and workspace:GetAttribute("PreviewPhone") == true)

-- Callbacks assigned by Main
UI.onGarageButton = nil :: (() -> ())?
UI.onCameraButton = nil :: (() -> ())?
UI.onUnitsChanged = nil :: ((string) -> ())? -- Settings: "mph" | "kmh"
UI.onGearboxChanged = nil :: ((string) -> ())? -- Settings: "Auto" | "Manual"
-- Settings > Camera: shake / head 0, 0.5, 1; blur on or off; the outside cameras' FOV
UI.onCamFxChanged = nil :: (({ shake: number, head: number, blur: boolean, fov: number }) -> ())?
UI.onDailyClaim = nil :: (() -> ())? -- asks the server to pay the daily gift
UI.onMarketButton = nil :: (() -> ())? -- opens the car stock market (MarketUI)
UI.onChauffeurButton = nil :: (() -> ())? -- opens the chauffeur phone (ChauffeurClient)
UI.onDespawnButton = nil :: (() -> ())? -- puts your car away (Main.client)
UI.onHouseButton = nil :: (() -> ())? -- the house menu (HousingClient)
UI.onGoalsButton = nil :: (() -> ())? -- the GOALS screen (GoalsClient)
UI.goalsReady = false -- the goals dot is showing (MainMenu's Goals card shows it too)
UI.onJobsButton = nil :: (() -> ())? -- (19 Nov) the main menu's JOBS tab (Main.client)
UI.onDealerButton = nil :: (() -> ())? -- (19 Nov) the dealer menu from anywhere (Main.client)
UI.onShopButton = nil :: (() -> ())? -- (19 Nov) the main menu's STORE tab (Main.client)
UI.onPhotoButton = nil :: (() -> ())? -- photo mode (PhotoMode)
UI.onPlatesButton = nil :: (() -> ())? -- (19 Nov) the NUMBER PLATES screen (PlateClient)
UI.onMenuButton = nil :: (() -> ())? -- the main menu (MainMenu; the MENU button replaced SETTINGS, 2026-11-02)
UI.onCashPlus = nil :: (() -> ())? -- the "+" on the cash pill: the main menu's STORE (2026-11-04)
-- (2026-11-03, car levels: CarUpgrades sets these) a car's level, CP and parts, and its parts screen
UI.carInfo = nil :: ((string) -> { level: number, xp: number, need: number, cp: number, parts: { [string]: string } })?
UI.onUpgrade = nil :: ((string) -> ())?

---------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------
local function new(className: string, props: { [string]: any }?, children: { Instance }?): any
	local inst = Instance.new(className)
	local parent = nil
	if props then
		for k, v in props do
			if k == "Parent" then
				parent = v
			else
				(inst :: any)[k] = v
			end
		end
	end
	if children then
		for _, c in children do
			c.Parent = inst
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function corner(r: number): UICorner
	return new("UICorner", { CornerRadius = UDim.new(0, r) })
end

local function stroke(color: Color3?, thickness: number?, transparency: number?): UIStroke
	return new("UIStroke", {
		Color = color or Theme.Stroke,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function label(props: { [string]: any }): TextLabel
	local base = {
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextColor3 = Theme.Text,
		TextSize = 16,
		Text = "",
	}
	for k, v in props do
		base[k] = v
	end
	return new("TextLabel", base)
end

local function tween(inst: Instance, time: number, props: { [string]: any }, style: Enum.EasingStyle?, dir: Enum.EasingDirection?): Tween
	local t = TweenService:Create(inst, TweenInfo.new(time, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

-- a car's class badge (2026-11-03, "car class grades"): the class letter on its colour, then the PI
-- on dark ("A | 661"), sized by its height. props: Height, Position, AnchorPoint, Parent, ZIndex,
-- LayoutOrder. Returns the badge and set(letter, pi) to change it.
local function classBadge(props: { [string]: any }?): (Frame, (string, number) -> ())
	local p = props or {}
	local h = p.Height or 24
	local z = p.ZIndex or 1
	local r = math.max(3, math.floor(h * 0.22))
	local chipW = math.floor(h * 1.25)
	local f: Frame = new("Frame", {
		Name = "ClassBadge",
		BackgroundColor3 = Color3.fromRGB(14, 15, 20),
		Size = UDim2.fromOffset(math.floor(h * 2.9), h),
		Position = p.Position or UDim2.new(),
		AnchorPoint = p.AnchorPoint or Vector2.zero,
		LayoutOrder = p.LayoutOrder or 0,
		ZIndex = z,
		Parent = p.Parent,
	}, { corner(r), stroke(Color3.new(1, 1, 1), 1, 0.72) })
	local chip = new("Frame", { BackgroundColor3 = Theme.Accent, Size = UDim2.new(0, chipW, 1, 0), ZIndex = z, Parent = f }, { corner(r) })
	-- (squares the chip's right edge where it meets the number)
	local fill = new("Frame", { BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, r, 1, 0), ZIndex = z, Parent = chip })
	local letter = label({ Text = "", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = Color3.fromRGB(14, 15, 20), Position = UDim2.fromScale(0.08, 0.14), Size = UDim2.fromScale(0.84, 0.72), ZIndex = z + 1, Parent = chip })
	local pi = label({ Text = "", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = Theme.Text, Position = UDim2.new(0, chipW + math.floor(h * 0.12), 0.18, 0), Size = UDim2.new(1, -chipW - math.floor(h * 0.28), 0.64, 0), ZIndex = z + 1, Parent = f })
	local function set(l: string, n: number)
		local c = Config.CarClasses.Colors[l] or Theme.Accent
		chip.BackgroundColor3 = c
		fill.BackgroundColor3 = c
		letter.Text = l
		pi.Text = tostring(n)
	end
	return f, set
end

-- the badge of a car (stock, or with its parts)
function UI.classBadgeFor(id: string, parts: { [string]: string }?, props: { [string]: any }?): Frame
	local f, set = classBadge(props)
	local letter, _, pi = CarStats.classOf(id, parts)
	set(letter, pi)
	return f
end

local function formatCash(n: number): string
	local s = tostring(math.floor(n))
	local formatted = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if formatted:sub(1, 1) == "," then
		formatted = formatted:sub(2)
	end
	return "$" .. formatted
end
UI.formatCash = formatCash

local function button(text: string, color: Color3, props: { [string]: any }?): TextButton
	local base = {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.PanelLight,
		Font = Enum.Font.GothamBlack,
		Text = text,
		TextColor3 = Theme.Text,
		TextSize = 18,
	}
	if props then
		for k, v in props do
			base[k] = v
		end
	end
	local b: TextButton = new("TextButton", base, { corner(8), stroke(color, 1.5, 0.2) })
	b.Activated:Connect(Audio.click)
	b.MouseEnter:Connect(function()
		tween(b, 0.12, { BackgroundColor3 = color:Lerp(Theme.PanelLight, 0.55) })
	end)
	b.MouseLeave:Connect(function()
		tween(b, 0.12, { BackgroundColor3 = Theme.PanelLight })
	end)
	return b
end

---------------------------------------------------------------------
-- Root
---------------------------------------------------------------------
local gui: ScreenGui
local hud: Frame
local overlay: Frame
local cashLabel: TextLabel
local comboFrame: Frame
local comboLabel: TextLabel
local comboBar: Frame
local popupHolder: Frame
local toast: TextLabel
local levelLabel: TextLabel
local xpFill: Frame
local xpText: TextLabel
local xpGain: TextLabel
local camToggle: TextButton
local musicToggle: TextButton
local unitsToggle: TextButton
local gearboxToggle: TextButton
local speedKmh = false
-- warning lights under the speedometer
local blinkL: TextLabel
local blinkR: TextLabel
local engineLamp: TextLabel
local parkLamp: TextLabel
local tcLamp: TextLabel
local lightsLamp: TextLabel
local towLamp: TextLabel? = nil
local cruiseLamp: TextLabel? = nil
local checkLamp: TextLabel? = nil
local lowFuelLamp: TextLabel? = nil
local fuelFill: Frame? = nil
local fuelBack: Frame? = nil
local fuelText: TextLabel? = nil
local lampButton: TextButton? = nil
local lampMark: TextLabel? = nil
local hudLevelOff = false -- (26 Nov) Settings > Level bar: HIDE
-- (26 Nov) declared here: the touch controls (built above its body) draw their small buttons with it
local icon: (kind: string, parent: Instance, size: number, color: Color3?) -> Frame
local BEAM_BLUE = Color3.fromRGB(80, 160, 255)
local settingsPanel: Frame
local camFxPanel: Frame
local camFx = { shake = 1, head = 1, blur = true, fov = Config.Camera.Immersive.Fov }
local refreshCamFx: () -> () = function() end
local dailyPanel: Frame
local controlsPanel: Frame? = nil
local controlsArrow: TextLabel? = nil
local giftDot: Frame
local dailyCardFrame: TextButton? = nil
local dailyCardClosed = false
local dailyCardTime: TextLabel
local dailyCardSub: TextLabel
local dailyCardStroke: UIStroke
local dailyPanelAmount: TextLabel
local dailyClaimBtn: TextButton
local displayedCash = 0
local targetCash = 0

local WHITE = Color3.new(1, 1, 1)

local progress = { level = 1, xp = 0, need = Config.xpForLevel(1) }
local daily = { known = false, readyAt = 0, claiming = false, shown = -1 }
-- the daily streak (owner, 2026-10-30: it replaced the flat daily gift): the day you'd claim next
-- and what it gives ("" until the server says)
local streak = { day = 1, reward = "" }
local dailyCardTitle: TextLabel

local function formatClock(seconds: number): string
	local s = math.max(0, math.ceil(seconds))
	local h = s // 3600
	local m = (s % 3600) // 60
	if h > 0 then
		return string.format("%d:%02d:%02d", h, m, s % 60)
	end
	return string.format("%02d:%02d", m, s % 60)
end

local function musicOn(): boolean
	local m = game:GetService("SoundService"):FindFirstChild("Music")
	return not (m and m:IsA("Sound") and m.Volume <= 0)
end

---------------------------------------------------------------------
-- Flash / toast
---------------------------------------------------------------------
local flashFrame: Frame? = nil
function UI.flash(color: Color3)
	if not flashFrame then
		flashFrame = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, ZIndex = 15, Parent = gui })
	end
	local f = flashFrame :: Frame
	f.BackgroundColor3 = color
	f.BackgroundTransparency = 0.6
	tween(f, 0.5, { BackgroundTransparency = 1 })
end

-- "Press F to start up": shown when you get in a car with the engine off, until it starts
-- (owner, 2026-10-17)
local startPrompt: Frame? = nil
local startPulse: RBXScriptConnection? = nil
function UI.startPrompt(show: boolean)
	if not show then
		if startPulse then
			startPulse:Disconnect()
			startPulse = nil
		end
		if startPrompt then
			local f = startPrompt
			startPrompt = nil
			tween(f, 0.25, { BackgroundTransparency = 1 })
			for _, d in f:GetDescendants() do
				if d:IsA("TextLabel") then
					tween(d, 0.25, { TextTransparency = 1, BackgroundTransparency = 1 })
				elseif d:IsA("UIStroke") then
					tween(d, 0.25, { Transparency = 1 })
				end
			end
			task.delay(0.3, function()
				f:Destroy()
			end)
		end
		return
	end
	if startPrompt or not hud then
		return
	end
	local f = new("Frame", {
		Name = "StartPrompt",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0.66, 0), -- (clear of the GET OUT pill and the cash)
		Size = UDim2.fromOffset(300, 54),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.12,
		Parent = hud,
	}, { corner(12), stroke(Theme.Accent, 1.5, 0.15) })
	local key = label({
		Text = if UI.isTouch then "START" else "F",
		TextSize = if UI.isTouch then 15 else 28,
		Font = Enum.Font.GothamBlack,
		TextColor3 = Theme.Panel,
		BackgroundColor3 = Theme.Accent,
		BackgroundTransparency = 0,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.fromOffset(if UI.isTouch then 70 else 36, 36),
		Parent = f,
	})
	corner(8).Parent = key
	label({
		Text = if UI.isTouch then "Tap to start up" else "Press F to start up",
		TextSize = 20,
		Font = Enum.Font.GothamBold,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.new(0, if UI.isTouch then 96 else 60, 0, 0),
		Size = UDim2.new(1, -70, 1, 0),
		Parent = f,
	})
	startPrompt = f
	-- a slow pulse on the key so it catches the eye
	local t0 = os.clock()
	startPulse = RunService.RenderStepped:Connect(function()
		key.BackgroundTransparency = 0.25 - 0.25 * math.cos((os.clock() - t0) * 4)
	end)
end

local toastToken = 0
function UI.toast(text: string, color: Color3?)
	toastToken += 1
	local my = toastToken
	toast.Text = text
	toast.TextColor3 = color or Theme.Text
	toast.Visible = true
	toast.TextTransparency = 0
	toast.BackgroundTransparency = 0.1
	task.delay(2.2, function()
		if my == toastToken then
			tween(toast, 0.4, { TextTransparency = 1, BackgroundTransparency = 1 })
		end
	end)
end

---------------------------------------------------------------------
-- Touch controls
---------------------------------------------------------------------
local touchHolder: Frame? = nil
local touchPillParent: Frame? = nil
local touchOnFoot = true
local touchReadout: ((number, number, string) -> ())? = nil -- speed, rev share, gear (the phone's speed box)
local touchFuel: Frame? = nil
UI.onCarKey = nil :: ((Enum.KeyCode) -> ())? -- a driving key from the phone's buttons (Driving sets it)
UI.onNitroTouch = nil :: ((boolean) -> ())? -- the N2O button held / let go (Driving sets it)
UI.showNitroButton = function(_on: boolean) end
UI.onSprintTouch = nil :: (() -> ())? -- (2026-11-26) the on-foot SPRINT button tapped (client/Sprint)
UI.setSprintButton = function(_show: boolean, _on: boolean) end -- (set when the touch controls are built)
UI.closeCarMenu = function() end
-- (19 Nov, owner: "the driving buttons are so messy and cant see anything while driving ... some
-- important buttons in mobile driving are missing"; his reference: Driving Empire, where 80% play on
-- phones) the middle of the screen stays clear for the car and the road. Drawn for a 375-high phone,
-- scaled up on tablets, inside the notch and Roblox's top bar (ScreenInsets):
--   bottom left:   ◀ ▶ steering (where Roblox's thumbstick sits on foot), the round N2O above ▶
--   bottom right:  GAS as a tall pedal, BRAKE as a wide one, a small speed box (speed, gear, revs,
--                  fuel) over BRAKE, the round DRIFT (handbrake) over GAS, ▼ ▲ round paddles in sequential
--   bottom middle: the GET OUT / GET IN pill (faded while moving) over CAM, LIGHTS, RADIO and •••, the
--                  car menu with every other driving key (signals, first person, gearbox, park brake,
--                  TC, cruise, engine, reset, photo, doors, put the car away)
-- Roblox's own thumbstick and jump button are off in a car (touchVisible).
function UI.buildTouchControls()
	local preview = RunService:IsStudio() and workspace:GetAttribute("PreviewPhone") == true
	local sg = new("ScreenGui", {
		Name = "TouchDrive",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 9, -- (under the HUD's layer: GOALS, JOB CENTER and the garage cover it)
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		Parent = gui.Parent,
	})
	local holder = new("Frame", { Name = "Drive", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 10, Parent = sg })
	touchHolder = holder
	local GREEN = Color3.fromRGB(70, 230, 110)
	local BLUE = Color3.fromRGB(110, 170, 255)
	local scales: { UIScale } = {}
	local function cluster(parent: Instance, anchor: Vector2, pos: UDim2, w: number, h: number): Frame
		local f = new("Frame", { BackgroundTransparency = 1, AnchorPoint = anchor, Position = pos, Size = UDim2.fromOffset(w, h), Parent = parent })
		table.insert(scales, new("UIScale", { Parent = f }))
		return f
	end
	local left = cluster(holder, Vector2.new(0, 1), UDim2.new(0, 14, 1, -12), 180, 150)
	local right = cluster(holder, Vector2.new(1, 1), UDim2.new(1, -14, 1, -12), 230, 204)
	-- (the middle shows on foot too: the GET IN pill lives there)
	local middle = cluster(sg, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -8), 172, 90)
	touchPillParent = middle
	local function fit()
		local h = if preview then 375 else sg.AbsoluteSize.Y
		local k = math.clamp(h / 375, 1, 1.5) -- phones as drawn, tablets up to 1.5x
		for _, s in scales do
			s.Scale = k
		end
	end
	sg:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	-- a held button in the HUD's style (dark panel, coloured outline): round = a circle
	local function touchButton(parent: Instance, text: string, pos: UDim2, size: UDim2, color: Color3, onDown: () -> (), onUp: () -> (), round: boolean?): TextButton
		local b: TextButton = new("TextButton", {
			AutoButtonColor = false,
			Text = text,
			Font = Enum.Font.GothamBlack,
			TextSize = if size.Y.Offset >= 80 then 18 else 13,
			TextColor3 = Theme.Text,
			BackgroundColor3 = Theme.Panel,
			BackgroundTransparency = 0.25,
			AnchorPoint = Vector2.new(0, 1),
			Position = pos,
			Size = size,
			Parent = parent,
		}, { if round then new("UICorner", { CornerRadius = UDim.new(1, 0) }) else corner(14), stroke(color, 2, 0.2) })
		-- (2026-11-04) the touch holding this button: it lets go when that touch ends, wherever the
		-- thumb slid to (the button's own InputEnded can miss it, and GAS or the steering stayed on)
		local held: InputObject? = nil
		b.InputBegan:Connect(function(input)
			if not held and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
				held = input
				b.BackgroundTransparency = 0
				onDown()
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if held and (input == held or (input.UserInputType == Enum.UserInputType.MouseButton1 and held.UserInputType == Enum.UserInputType.MouseButton1)) then
				held = nil
				b.BackgroundTransparency = 0.25
				onUp()
			end
		end)
		return b
	end
	-- a pedal: the same button with ridges across it and its name small at the foot
	local function pedal(parent: Instance, name: string, pos: UDim2, size: UDim2, color: Color3, onDown: () -> (), onUp: () -> ()): TextButton
		local b = touchButton(parent, "", pos, size, color, onDown, onUp)
		local ridges = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 1, -34), Parent = b }, {
			new("UIListLayout", { Padding = UDim.new(0, 7), VerticalAlignment = Enum.VerticalAlignment.Center }),
		})
		for _ = 1, math.max(3, math.floor((size.Y.Offset - 34) / 14)) do
			new("Frame", { Size = UDim2.new(1, 0, 0, 5), BackgroundColor3 = color, BackgroundTransparency = 0.55, BorderSizePixel = 0, Parent = ridges }, { corner(3) })
		end
		label({ Text = name, TextSize = 12, Font = Enum.Font.GothamBlack, TextColor3 = color, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(1, 0, 0, 16), Parent = b })
		return b
	end
	-- (2026-11-26) on foot: the round SPRINT button left of Roblox's jump button (a tap toggles it;
	-- client/Sprint switches it off when you stop walking), lit in the accent colour while on
	local sprintHolder = cluster(sg, Vector2.new(1, 1), UDim2.new(1, -104, 1, -24), 64, 64)
	sprintHolder.Visible = false
	local sprintBtn = touchButton(sprintHolder, "SPRINT", UDim2.new(0, 0, 1, 0), UDim2.fromOffset(64, 64), Theme.Accent, function()
		if UI.onSprintTouch then
			UI.onSprintTouch()
		end
	end, function() end, true)
	sprintBtn.Name = "SprintButton"
	local sprintStroke = sprintBtn:FindFirstChildOfClass("UIStroke") :: UIStroke
	local sprintShown, sprintLit = false, false
	UI.setSprintButton = function(show: boolean, on: boolean)
		show = show and hud.Visible and touchOnFoot
		if show ~= sprintShown then
			sprintShown = show
			sprintHolder.Visible = show
		end
		if on ~= sprintLit then
			sprintLit = on
			sprintBtn.BackgroundColor3 = if on then Theme.Accent:Lerp(Theme.Panel, 0.45) else Theme.Panel
			sprintStroke.Color = if on then WHITE else Theme.Accent
			sprintStroke.Thickness = if on then 3 else 2
		end
	end
	local noop = function() end
	local function key(k: Enum.KeyCode): () -> ()
		return function()
			if UI.onCarKey then
				UI.onCarKey(k)
			end
		end
	end
	-- (x from the cluster's left edge; bottom = the button's bottom above the cluster's bottom)
	local function at(x: number, bottom: number): UDim2
		return UDim2.new(0, x, 1, -bottom)
	end

	-- left: steering, the round N2O over ▶
	local steerL, steerR = false, false
	local function updSteer()
		UI.touch.steer = (if steerR then 1 else 0) - (if steerL then 1 else 0)
	end
	local sl = touchButton(left, "◀", at(0, 0), UDim2.fromOffset(86, 84), Theme.Accent, function()
		steerL = true
		updSteer()
	end, function()
		steerL = false
		updSteer()
	end)
	local sr = touchButton(left, "▶", at(94, 0), UDim2.fromOffset(86, 84), Theme.Accent, function()
		steerR = true
		updSteer()
	end, function()
		steerR = false
		updSteer()
	end)
	sl.TextSize, sr.TextSize = 32, 32
	local nitroBtn = touchButton(left, "N2O", at(110, 92), UDim2.fromOffset(56, 56), BLUE, function()
		if UI.onNitroTouch then
			UI.onNitroTouch(true)
		end
	end, function()
		if UI.onNitroTouch then
			UI.onNitroTouch(false)
		end
	end, true)
	nitroBtn.Visible = false
	UI.showNitroButton = function(on: boolean)
		nitroBtn.Visible = on
	end

	-- right: the pedals, the speed box, DRIFT and the paddles
	pedal(right, "GAS", at(146, 0), UDim2.fromOffset(84, 140), Theme.Money, function()
		UI.touch.throttle = 1
	end, function()
		UI.touch.throttle = 0
	end)
	pedal(right, "BRAKE", at(8, 0), UDim2.fromOffset(130, 80), Theme.Danger, function()
		UI.touch.brake = 1
	end, function()
		UI.touch.brake = 0
	end)
	touchButton(right, "DRIFT", at(160, 148), UDim2.fromOffset(56, 56), Theme.Accent2, function()
		UI.touch.handbrake = true
	end, function()
		UI.touch.handbrake = false
	end, true).TextSize = 11
	local box = new("Frame", {
		Name = "SpeedBox",
		AnchorPoint = Vector2.new(0, 1),
		Position = at(8, 88),
		Size = UDim2.fromOffset(130, 42),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.2,
		Parent = right,
	}, { corner(10), stroke(Theme.Stroke, 1.2, 0.2) })
	local speedText = label({ Text = "0", TextSize = 24, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.fromOffset(6, 3), Size = UDim2.fromOffset(56, 28), Parent = box })
	local unitText = label({ Text = "MPH", TextSize = 10, Font = Enum.Font.GothamBlack, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(66, 12), Size = UDim2.fromOffset(30, 14), Parent = box })
	local gearText = label({ Text = "N", TextSize = 16, Font = Enum.Font.GothamBlack, BackgroundColor3 = Theme.PanelLight, BackgroundTransparency = 0, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 5), Size = UDim2.fromOffset(26, 24), Parent = box })
	corner(6).Parent = gearText
	local revBack = new("Frame", { Position = UDim2.new(0, 8, 1, -9), Size = UDim2.new(1, -16, 0, 3), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = box }, { corner(2) })
	local revFill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = revBack }, { corner(2) })
	touchFuel = new("Frame", { Position = UDim2.new(0, 8, 1, -4), Size = UDim2.new(1, -16, 0, 2), BackgroundColor3 = GREEN, BorderSizePixel = 0, Parent = box })
	touchReadout = function(speed: number, rev: number, gear: string)
		speedText.Text = tostring(math.floor(speed + 0.5))
		unitText.Text = if speedKmh then "KM/H" else "MPH"
		gearText.Text = gear
		revFill.Size = UDim2.fromScale(math.clamp(rev, 0, 1), 1)
		revFill.BackgroundColor3 = if rev > 0.9 then Theme.Danger else Theme.Accent
	end
	-- (2026-11-08) the manual gearbox on a phone: shift paddles, down and up (shown while it's sequential)
	local shiftDown = touchButton(right, "▼", at(8, 138), UDim2.fromOffset(44, 44), BLUE, function()
		if UI.onShift then
			UI.onShift(-1)
		end
	end, noop, true)
	local shiftUp = touchButton(right, "▲", at(60, 138), UDim2.fromOffset(44, 44), BLUE, function()
		if UI.onShift then
			UI.onShift(1)
		end
	end, noop, true)
	shiftUp.Visible, shiftDown.Visible = false, false
	UI.showShiftPaddles = function(on: boolean)
		shiftUp.Visible, shiftDown.Visible = on, on
	end

	-- middle: CAM, LIGHTS, RADIO, ••• under the GET OUT pill (makePill puts it here)
	-- (26 Nov, modern-HUD study: touch targets 44 pt+, no text under 18 px over gameplay) drawn icons, not 8-10 px
	-- words: they read the same in Burmese (the LIGHTS word became a long Burmese one that didn't fit)
	local icons = new("Frame", { Name = "Icons", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.fromOffset(188, 44), Parent = holder })
	icons.Parent = middle
	local function small(kind: string, x: number, color: Color3, onDown: () -> (), onUp: (() -> ())?): TextButton
		local b = touchButton(icons, "", at(x, 0), UDim2.fromOffset(44, 44), color, onDown, onUp or noop)
		b.Name = kind
		icon(kind, b, 24)
		return b
	end
	small("camera", 0, BLUE, function()
		if UI.onCameraButton then
			UI.onCameraButton()
		end
	end)
	-- (2026-11-07) the new models' headlights: tap = next mode, hold = flash (Driving.lampPress / lampRelease)
	lampButton = small("headlight", 48, GREEN, key(Enum.KeyCode.L), function()
		if UI.onLampRelease then
			UI.onLampRelease()
		end
	end)
	-- the lamp mode as one letter in the corner (A auto, L low, H high; off = the red ring)
	lampMark = label({ Text = "", TextSize = 11, Font = Enum.Font.GothamBlack, TextColor3 = Theme.Text, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -3, 1, -1), Size = UDim2.fromOffset(12, 12), Parent = lampButton })
	small("radio", 96, BLUE, key(Enum.KeyCode.R))
	local moreBtn = small("dots", 144, Theme.Accent2, noop)

	-- the ••• car menu: a panel over the middle, in the side panels' style; ••• (now X) closes it
	local COLS, TW, TH, GAP, TOP = 5, 64, 44, 6, 26
	local panel = new("Frame", {
		Name = "CarMenu",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -52),
		Size = UDim2.fromOffset(COLS * TW + (COLS - 1) * GAP + 16, TOP + 3 * TH + 2 * GAP + 8), -- (a 4th row only for DOORS, below)
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.08,
		Active = true,
		Visible = false,
		ZIndex = 20,
		Parent = icons,
	}, { corner(14), stroke(Theme.Stroke, 1.5, 0.15) })
	label({ Text = "CAR", TextSize = 12, Font = Enum.Font.GothamBlack, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 4), Size = UDim2.new(1, -24, 0, 18), ZIndex = 21, Parent = panel })
	local slot = 0
	local function tile(text: string, color: Color3, onDown: () -> ()): TextButton
		local x, y = slot % COLS, math.floor(slot / COLS)
		slot += 1
		local b = touchButton(panel, text, UDim2.fromOffset(8 + x * (TW + GAP), TOP + TH + y * (TH + GAP)), UDim2.fromOffset(TW, TH), color, onDown, noop)
		b.TextSize = 11
		b.TextWrapped = true
		b.ZIndex = 21
		return b
	end
	tile("◀ SIGNAL", Theme.Warning, key(Enum.KeyCode.Z))
	tile("HAZARD", Theme.Warning, key(Enum.KeyCode.X))
	tile("SIGNAL ▶", Theme.Warning, key(Enum.KeyCode.C))
	tile("1ST PERSON", BLUE, key(Enum.KeyCode.V))
	tile("GEARBOX", BLUE, key(Enum.KeyCode.M))
	tile("PARK BRAKE", Theme.Danger, key(Enum.KeyCode.P))
	tile("TRACTION", Theme.Accent, key(Enum.KeyCode.T))
	-- (2026-11-07) cruise control: on / off, and + / - while it's on
	tile("CRUISE", GREEN, function()
		if UI.onCruise then
			UI.onCruise()
		end
	end)
	local plus = tile("CRUISE +", GREEN, function()
		if UI.onCruiseStep then
			UI.onCruiseStep(1)
		end
	end)
	local minus = tile("CRUISE −", GREEN, function()
		if UI.onCruiseStep then
			UI.onCruiseStep(-1)
		end
	end)
	plus.Visible, minus.Visible = false, false
	UI.showCruiseSteps = function(on: boolean)
		plus.Visible, minus.Visible = on, on
	end
	tile("ENGINE", Theme.Accent2, key(Enum.KeyCode.F))
	tile("RESET CAR", Theme.Danger, key(Enum.KeyCode.Backspace))
	tile("PHOTO", Theme.Accent, function()
		UI.closeCarMenu()
		if UI.onPhotoButton then
			UI.onPhotoButton()
		end
	end)
	tile("PUT AWAY", Theme.Danger, function()
		UI.closeCarMenu()
		if UI.onDespawnButton then
			UI.onDespawnButton()
		end
	end)
	-- (2026-11-19) number plates (PlateClient)
	tile("PLATES", Theme.Accent2, function()
		UI.closeCarMenu()
		if UI.onPlatesButton then
			UI.onPlatesButton()
		end
	end)
	-- (2026-11-08) scissor doors up / down while parked (client/CarDoors shows it on a car that has them)
	local doorsBtn = tile("DOORS", GREEN, function()
		if UI.onDoors then
			UI.onDoors()
		end
	end)
	doorsBtn.Visible = false
	UI.showDoorsButton = function(on: boolean)
		if doorsBtn.Visible ~= on then
			doorsBtn.Visible = on
			-- (19 Nov: PLATES filled row 3, so DOORS sits on a 4th row the panel grows to)
			local rows = if on then 4 else 3
			panel.Size = UDim2.fromOffset(COLS * TW + (COLS - 1) * GAP + 16, TOP + rows * TH + (rows - 1) * GAP + 8)
		end
	end
	local function setOpen(open: boolean)
		panel.Visible = open
		moreBtn.Text = if open then "X" else ""
		moreBtn.TextSize = 18
		local dots = moreBtn:FindFirstChildOfClass("Frame")
		if dots then
			dots.Visible = not open
		end
	end
	UI.closeCarMenu = function()
		setOpen(false)
	end
	moreBtn.Activated:Connect(function()
		Audio.click()
		setOpen(not panel.Visible)
	end)
end
-- the driving buttons show with the HUD, in a car; Roblox's thumbstick and jump only on foot
local function touchVisible()
	if touchHolder then
		touchHolder.Visible = hud.Visible and not touchOnFoot
		local icons = touchPillParent and touchPillParent:FindFirstChild("Icons")
		if icons then
			(icons :: Frame).Visible = touchHolder.Visible
		end
		if not touchHolder.Visible then
			UI.closeCarMenu()
		end
	end
	if UI.isTouch then
		pcall(function()
			GuiService.TouchControlsEnabled = touchOnFoot
		end)
	end
end

---------------------------------------------------------------------
-- Icons: drawn from plain frames (no image assets) on a 32x32 grid
---------------------------------------------------------------------
function icon(kind: string, parent: Instance, size: number, color: Color3?): Frame
	local k = size / 32
	local col = color or WHITE
	local canvas = new("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		Parent = parent,
	})
	local function box(x: number, y: number, w: number, h: number, radius: number?, rotation: number?): Frame
		local f = new("Frame", {
			BackgroundColor3 = col,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset((x + w / 2) * k, (y + h / 2) * k),
			Size = UDim2.fromOffset(w * k, h * k),
			Rotation = rotation or 0,
			Parent = canvas,
		})
		if radius then
			new("UICorner", { CornerRadius = if radius < 0 then UDim.new(1, 0) else UDim.new(0, radius * k), Parent = f })
		end
		return f
	end
	if kind == "menu" then
		-- the main menu: a 2 x 2 of rounded tiles, one bigger (the menu's own look)
		box(5, 5, 13, 13, 3)
		box(20, 5, 7, 13, 2.5)
		box(5, 20, 7, 7, 2.5)
		box(14, 20, 13, 7, 2.5)
	elseif kind == "gear" then
		-- eight teeth around a thick ring
		for t = 0, 7 do
			local a = math.rad(t * 45)
			box(16 + math.cos(a) * 11.5 - 3.5, 16 + math.sin(a) * 11.5 - 3.5, 7, 7, 1.5, t * 45 + 90)
		end
		local ring = box(10, 10, 12, 12, -1)
		ring.BackgroundTransparency = 1
		new("UIStroke", { Color = col, Thickness = math.max(2, 5 * k), Parent = ring })
	elseif kind == "cart" then
		box(2, 5, 7, 3, 1.5) -- handle
		box(7.5, 5, 3, 17, 1.5) -- frame post
		box(9, 9, 20, 10, 2) -- basket
		box(9, 20, 17, 3, 1.5) -- bottom rail
		box(10, 24.5, 5.5, 5.5, -1) -- wheels
		box(21, 24.5, 5.5, 5.5, -1)
	elseif kind == "car" then
		-- a car side on: cabin, body, two wheels
		box(9, 9, 13, 7, 3) -- cabin
		box(3, 14, 26, 8, 3) -- body
		box(6.5, 19.5, 7, 7, -1) -- wheels
		box(18.5, 19.5, 7, 7, -1)
	elseif kind == "gift" then
		box(4, 11, 11, 6, 1.5) -- lid (split by the ribbon gap)
		box(17, 11, 11, 6, 1.5)
		box(6, 18, 9, 11, 1.5) -- box
		box(17, 18, 9, 11, 1.5)
		box(8.5, 5, 8, 5.5, -1, 30) -- bow loops
		box(15.5, 5, 8, 5.5, -1, -30)
	elseif kind == "chart" then
		-- rising bars and a trend line (the car stock market)
		box(4, 20, 5, 8, 1)
		box(11.5, 15, 5, 13, 1)
		box(19, 18, 5, 10, 1)
		box(26, 9, 4, 19, 1)
		box(5, 9, 11, 2.6, 1.3, -32)
		box(14, 9.5, 9, 2.6, 1.3, 20)
		box(21, 7, 10, 2.6, 1.3, -38)
	elseif kind == "despawn" then
		-- a car seen from the side with a cross over it
		box(4, 14, 24, 8, 3) -- body
		box(9, 9, 13, 7, 3) -- cabin
		box(7, 20, 6, 6, -1) -- wheels
		box(19, 20, 6, 6, -1)
		box(14, 1, 3.5, 30, 1.5, 45)
		box(14, 1, 3.5, 30, 1.5, -45)
	elseif kind == "phone" then
		-- a phone with a car key on its screen (the chauffeur service)
		local body = box(8, 2, 16, 28, 3)
		body.BackgroundTransparency = 1
		new("UIStroke", { Color = col, Thickness = math.max(1.5, 3 * k), Parent = body })
		box(13, 5, 6, 1.6, 0.8) -- earpiece
		box(11.5, 11, 9, 9, -1) -- key head
		box(15, 19, 2.6, 7, 0.6) -- key blade
		box(17, 23, 2.6, 1.8, 0.4)
	elseif kind == "flag" then
		-- a chequered flag on a pole (goals)
		box(5, 3, 3, 27, 1.5) -- pole
		for r = 0, 2 do
			for c = 0, 3 do
				local cell = box(8 + c * 5.5, 4 + r * 5, 5.5, 5, 0)
				if (r + c) % 2 == 1 then
					cell.BackgroundTransparency = 0.75
				end
			end
		end
	elseif kind == "dealer" then
		-- a showroom: a flat roof on two posts over a car (the dealership)
		box(2, 3, 28, 4, 1.5)
		box(4, 7, 3, 22, 1)
		box(25, 7, 3, 22, 1)
		box(12, 14, 9, 5, 2) -- cabin
		box(9, 18, 15, 6, 2) -- body
		box(10, 22, 5, 5, -1) -- wheels
		box(18, 22, 5, 5, -1)
	elseif kind == "jobs" then
		-- a briefcase (jobs): handle, case, clasp band
		local handle = box(11, 3, 10, 7, 2)
		handle.BackgroundTransparency = 1
		new("UIStroke", { Color = col, Thickness = math.max(1.5, 3 * k), Parent = handle })
		box(3, 9, 26, 19, 3)
		local band = box(3, 16, 26, 2.4, 0)
		band.BackgroundTransparency = 0.6
		box(14, 14.5, 4, 5, 1)
	elseif kind == "camera" then
		-- (26 Nov) the camera button: a body with a lens and the top bump
		local body = box(3, 9, 26, 18, 4)
		body.BackgroundTransparency = 1
		new("UIStroke", { Color = col, Thickness = math.max(1.5, 3 * k), Parent = body })
		box(10, 5, 9, 4.5, 1.5)
		local lens = box(11, 12, 10, 10, -1)
		lens.BackgroundTransparency = 1
		new("UIStroke", { Color = col, Thickness = math.max(1.5, 2.6 * k), Parent = lens })
	elseif kind == "headlight" then
		-- the lights button: a lamp with three beams
		box(3, 8, 12, 16, -1)
		for i = 0, 2 do
			box(18, 8.5 + i * 6, 11, 3, 1.5)
		end
	elseif kind == "radio" then
		-- the radio button: a set with a speaker, two dial lines and an aerial
		local body = box(3, 11, 26, 18, 3)
		body.BackgroundTransparency = 1
		new("UIStroke", { Color = col, Thickness = math.max(1.5, 3 * k), Parent = body })
		box(7, 15, 10, 10, -1)
		box(20, 15.5, 6, 2.6, 1.3)
		box(20, 21.5, 6, 2.6, 1.3)
		box(9, 1.5, 2.6, 11, 1.3, -35)
	elseif kind == "dots" then
		-- the car menu: three dots
		for i = 0, 2 do
			box(3.5 + i * 9.5, 13, 6, 6, -1)
		end
	elseif kind == "house" then
		-- a house: a pitched roof over a body with a door (housing)
		box(2.5, 9, 17, 3.4, 1.7, -38) -- roof
		box(12.5, 9, 17, 3.4, 1.7, 38)
		local body = box(7, 14, 18, 15, 1.5)
		body.BackgroundTransparency = 1
		new("UIStroke", { Color = col, Thickness = math.max(1.5, 3 * k), Parent = body })
		box(13.5, 20, 5, 9, 1) -- door
	end
	return canvas
end

---------------------------------------------------------------------
-- HUD pieces
---------------------------------------------------------------------
local carStripSet: ((any) -> ())? = nil
local function buildSpeedometer()
	-- (owner, 2026-11-03) the speedometer is HudSpeedo: Analogue or Digital (Settings), both with
	-- the big digital speed; the warning lights stay here, in a row under it
	local gauge = HudSpeedo.build(hud, UI.isTouch)
	local size = if UI.isTouch then 120 else 224
	local lamps = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -4),
		Size = UDim2.new(0, size * 1.3, 0, math.max(14, size * 0.075)),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = gauge,
	}, {
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
		}),
	})
	local function lamp(text: string, color: Color3, order: number): TextLabel
		return label({
			Text = text,
			TextSize = math.max(10, math.floor(size * 0.055)),
			Font = Enum.Font.GothamBlack,
			TextColor3 = color,
			TextStrokeTransparency = 0.6,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromScale(0, 1),
			LayoutOrder = order,
			Visible = false,
			ZIndex = 3,
			Parent = lamps,
		})
	end
	local GREEN = Color3.fromRGB(70, 230, 110)
	blinkL = lamp("◀", GREEN, 1)
	engineLamp = lamp("ENGINE OFF", Theme.Danger, 2)
	parkLamp = lamp("(P)", Theme.Danger, 3)
	tcLamp = lamp("TC OFF", Theme.Warning, 4)
	lightsLamp = lamp("LIGHTS", GREEN, 5)
	towLamp = lamp("TOWING", Theme.Warning, 6)
	cruiseLamp = lamp("CRUISE", GREEN, 7)
	checkLamp = lamp("CHECK ENGINE", Theme.Warning, 8)
	lowFuelLamp = lamp("LOW FUEL", Theme.Warning, 9)
	blinkR = lamp("▶", GREEN, 10)
	-- (2026-11-07) the fuel gauge: a thin bar under the speedometer's warning lights
	do
		local w = math.floor(size * 0.46)
		local holder = new("Frame", { Name = "FuelGauge", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 2), Size = UDim2.fromOffset(w, 14), BackgroundTransparency = 1, Visible = false, ZIndex = 3, Parent = gauge })
		fuelText = label({ Text = "FUEL", TextSize = 10, Font = Enum.Font.GothamBold, TextStrokeTransparency = 0.6, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.fromOffset(38, 14), ZIndex = 3, Parent = holder })
		local back = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 40, 0.5, 0), Size = UDim2.new(1, -40, 0, 5), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 3, Parent = holder }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		fuelFill = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = GREEN, BorderSizePixel = 0, ZIndex = 3, Parent = back }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		fuelBack = holder
	end
	-- (2026-11-03, car levels) the car's class badge, its car level and XP bar, above the lights
	local h = if UI.isTouch then 18 else 22
	local strip = new("Frame", {
		Name = "CarStrip",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -4 - math.max(14, size * 0.075) - 6),
		Size = UDim2.fromOffset(math.floor(h * 2.9) + 8 + (if UI.isTouch then 96 else 120), h),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 3,
		Parent = gauge,
	})
	local _, setBadge = classBadge({ Height = h, ZIndex = 3, Parent = strip })
	local lvl = label({
		Text = "",
		TextSize = math.floor(h * 0.62),
		Font = Enum.Font.GothamBlack,
		TextStrokeTransparency = 0.55,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(math.floor(h * 2.9) + 8, 0),
		Size = UDim2.new(1, -math.floor(h * 2.9) - 8, 0, math.floor(h * 0.62)),
		ZIndex = 3,
		Parent = strip,
	})
	local back = new("Frame", { Position = UDim2.new(0, math.floor(h * 2.9) + 8, 1, -5), Size = UDim2.new(1, -math.floor(h * 2.9) - 8, 0, 4), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 3, Parent = strip }, { corner(2) })
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent2, BorderSizePixel = 0, ZIndex = 3, Parent = back }, { corner(2) })
	carStripSet = function(info: { [string]: any }?)
		strip.Visible = info ~= nil
		if not info then
			return
		end
		setBadge(info.letter, info.pi)
		lvl.Text = if info.level >= Config.CarLevels.Max then "CAR LV MAX" else "CAR LV " .. info.level
		fill.Size = UDim2.fromScale(if info.need > 0 then math.clamp(info.xp / info.need, 0, 1) else 1, 1)
	end
end

-- the car strip over the speedometer: { letter, pi, level, xp, need } or nil to hide (CarUpgrades)
function UI.setCarHud(info: { [string]: any }?)
	if carStripSet then
		carStripSet(info)
	end
end

-- the level: a glass pill at the top, the level number in a gold badge, the XP bar beside it
-- (owner, 2026-10-24: studio-made look; it was a big pink "Level 20")
local levelBadge: TextLabel
local function buildLevelBar()
	local barWidth = if UI.isTouch then 250 else 360
	local h = if UI.isTouch then 40 else 46
	-- (19 Nov) the level bar and JobsClient's job bar share a layer, hidden on a phone while you drive
	local bars = new("Frame", { Name = "TopBars", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = hud })
	local top = new("Frame", {
		Name = "Level",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(barWidth, h),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.18,
		Parent = bars,
	}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }), stroke(Theme.Stroke, 1, 0.5) })
	-- the badge
	local badge = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 5, 0.5, 0),
		Size = UDim2.fromOffset(h - 10, h - 10),
		BackgroundColor3 = WHITE,
		Parent = top,
	}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 222, 130), Theme.Accent2), Parent = badge })
	levelBadge = label({
		Text = "1",
		TextSize = if UI.isTouch then 17 else 20,
		Font = Enum.Font.GothamBlack,
		TextColor3 = Color3.fromRGB(28, 20, 6),
		Size = UDim2.fromScale(1, 1),
		Parent = badge,
	})
	local left = h + 2
	levelLabel = label({
		Text = "LEVEL 1",
		TextSize = 12,
		Font = Enum.Font.GothamBlack,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(left, 6),
		Size = UDim2.new(0.5, 0, 0, 16),
		Parent = top,
	})
	xpText = label({
		Text = "0 / 40 XP",
		TextSize = 12,
		Font = Enum.Font.GothamBold,
		TextColor3 = Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 6),
		Size = UDim2.new(0.5, 0, 0, 16),
		Parent = top,
	})
	local back = new("Frame", {
		Position = UDim2.new(0, left, 1, -15),
		Size = UDim2.new(1, -left - 16, 0, 6),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.88,
		ClipsDescendants = true,
		Parent = top,
	}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	xpFill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = back }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 214, 110), Theme.Accent2), Parent = xpFill })
	xpGain = label({
		Text = "",
		TextSize = 14,
		Font = Enum.Font.GothamBlack,
		TextColor3 = Theme.Accent2,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTransparency = 1,
		TextStrokeTransparency = 1,
		Position = UDim2.new(1, 10, 0, 15),
		Size = UDim2.fromOffset(90, 16),
		Parent = top,
	})
end

local function buildCashTab()
	local width = if UI.isTouch then 160 else 240
	local height = if UI.isTouch then 32 else 46
	-- the pill extends below the screen edge so only its top corners round
	-- (19 Nov) phones: small, top right (Roblox's top bar has nothing there), the minimap under it
	local tab = new("Frame", {
		Name = "Cash",
		AnchorPoint = if UI.isTouch then Vector2.new(1, 0) else Vector2.new(0.5, 1),
		Position = if UI.isTouch then UDim2.new(1, -14, 0, 6) else UDim2.new(0.5, 0, 1, 14),
		Size = UDim2.fromOffset(width, height + (if UI.isTouch then 0 else 14)),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.12,
		Parent = hud,
	}, { corner(14), stroke(Theme.Stroke, 1.5, 0.15) })
	new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0.5, 0, 0, 2), BackgroundColor3 = Theme.Money, BorderSizePixel = 0, Parent = tab }, { corner(1) })
	cashLabel = label({
		Text = "$0",
		TextSize = if UI.isTouch then 24 else 30,
		Font = Enum.Font.GothamBlack,
		TextColor3 = Theme.Money,
		Size = UDim2.new(1, -16, 0, height),
		Position = UDim2.fromOffset(8, 0),
		Parent = tab,
	})
	new("UIStroke", { Color = Color3.fromRGB(0, 30, 14), Thickness = 1.5, Transparency = 0.3, Parent = cashLabel })
	-- (2026-11-04, owner's HUD reference: "the cash in a pill with a +") a round + at the pill's
	-- right end opens the main menu's STORE
	cashLabel.Size = UDim2.new(1, -16 - height, 0, height)
	local plusSize = height - 12
	local plus: TextButton = new("TextButton", {
		Name = "CashPlus",
		AutoButtonColor = false,
		Text = "+",
		Font = Enum.Font.GothamBlack,
		TextSize = math.floor(plusSize * 0.8),
		TextColor3 = Color3.fromRGB(8, 30, 16),
		BackgroundColor3 = Theme.Money,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -7, 0, 6),
		Size = UDim2.fromOffset(plusSize, plusSize),
		Parent = tab,
	}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	plus.Activated:Connect(function()
		Audio.click()
		if UI.onCashPlus then
			UI.onCashPlus()
		end
	end)
	-- (19 Nov) a small gold "2x" on the pill's left end for owners of the 2x Cash pass
	local x2: Frame = new("Frame", {
		Name = "Cash2xBadge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 2, 0, if UI.isTouch then 4 else 6),
		Size = UDim2.fromOffset(if UI.isTouch then 26 else 32, if UI.isTouch then 16 else 19),
		BackgroundColor3 = Theme.Accent2,
		Visible = false,
		ZIndex = 3,
		Parent = tab,
	}, { corner(6), stroke(Theme.Background, 1.5, 0) })
	label({ Text = "2x", TextSize = if UI.isTouch then 12 else 14, Font = Enum.Font.GothamBlack, TextColor3 = Color3.fromRGB(20, 22, 34), Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = x2 })
	local function paint2x()
		x2.Visible = player:GetAttribute("Cash2x") == true
	end
	player:GetAttributeChangedSignal("Cash2x"):Connect(paint2x)
	paint2x()

	-- controls hint tab next to the cash (keyboard players only)
	if UI.isTouch then
		return
	end
	local ctab: TextButton = new("TextButton", {
		AutoButtonColor = false,
		Text = "",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0.5, width / 2 + 8, 1, 14),
		Size = UDim2.fromOffset(124, 30 + 14),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.12,
		Parent = hud,
	}, { corner(10), stroke(Theme.Stroke, 1.5, 0.15) })
	label({
		Text = "CONTROLS",
		TextSize = 12,
		Font = Enum.Font.GothamBlack,
		TextColor3 = Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -14, 0, 30),
		Parent = ctab,
	})
	controlsArrow = label({
		Text = "▲",
		TextSize = 10,
		TextColor3 = Theme.SubText,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 0),
		Size = UDim2.fromOffset(14, 30),
		Parent = ctab,
	})

	local rows = {
		{ "W / S", "Throttle  ·  brake / reverse" },
		{ "A / D", "Steer" },
		{ "F", "Start the car · get out / get in" },
		{ "SHIFT + F", "Scissor doors up / down (when parked)" },
		{ "Q / E", "Shift down / up (manual)" },
		{ "L SHIFT", "Clutch" },
		{ "P", "Handbrake on / off" },
		{ "SPACE", "Handbrake while held (drift)" },
		{ "T", "Traction control on / off" },
		{ "L", "Lights on / off" },
		{ "Z / X / C", "Left blinker · hazards · right blinker" },
		{ "V", "First person  (SHIFT + V: other views)" },
		{ "RIGHT MOUSE", "Hold and move: look around the car" },
		{ "R", "Radio: next station" },
		{ "BACKSPACE", "Reset car to road" },
		{ "SHIFT + P", "Free camera (also O)" },
		{ "G", "My cars" },
		{ "K", "Car stock market" },
		{ "M", "Automatic / sequential (in a car) · music on foot" },
	}
	if not Config.Market.Enabled then
		for i, row in rows do
			if row[1] == "K" then
				table.remove(rows, i)
				break
			end
		end
	end
	local panel = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -56),
		Size = UDim2.fromOffset(380, 44 + #rows * 28),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.1,
		Visible = false,
		ZIndex = 5,
		Parent = hud,
	}, {
		corner(12),
		stroke(Theme.Stroke, 1.5, 0.1),
		new("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }),
		new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	label({ Text = "CONTROLS", TextSize = 13, Font = Enum.Font.GothamBlack, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 0, ZIndex = 5, Parent = panel })
	for i, row in rows do
		local r = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), LayoutOrder = i, ZIndex = 5, Parent = panel })
		local chip = new("Frame", { Size = UDim2.fromOffset(86, 22), BackgroundColor3 = Theme.PanelLight, ZIndex = 5, Parent = r }, { corner(6), stroke(Theme.Stroke, 1, 0.2) })
		label({ Text = row[1], TextSize = 12, Font = Enum.Font.GothamBlack, Size = UDim2.fromScale(1, 1), ZIndex = 6, Parent = chip })
		label({ Text = row[2], TextSize = 13, Font = Enum.Font.GothamMedium, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(98, 0), Size = UDim2.new(1, -98, 1, 0), ZIndex = 5, Parent = r })
	end
	controlsPanel = panel

	ctab.Activated:Connect(function()
		Audio.click()
		UI.toggleControls()
	end)
	ctab.MouseEnter:Connect(function()
		tween(ctab, 0.12, { BackgroundColor3 = Theme.PanelLight })
	end)
	ctab.MouseLeave:Connect(function()
		tween(ctab, 0.12, { BackgroundColor3 = Theme.Panel })
	end)
end

-- small dark panel with a title and a close button, used by settings + gift
local function sidePanel(title: string, height: number, anchorY: number): Frame
	local p = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, if UI.isTouch then 76 else 96, anchorY, 0),
		Size = UDim2.fromOffset(270, height),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.06,
		Visible = false,
		ZIndex = 5,
		Parent = hud,
	}, { corner(12), stroke(Theme.Stroke, 1.5, 0.1) })
	label({ Text = title, TextSize = 16, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -60, 0, 22), ZIndex = 5, Parent = p })
	local close = button("×", Theme.Danger, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(28, 28), TextSize = 13, ZIndex = 6, Parent = p })
	close.Activated:Connect(function()
		p.Visible = false
	end)
	return p
end

local function closePanels()
	settingsPanel.Visible = false
	camFxPanel.Visible = false
	dailyPanel.Visible = false
end

local function togglePanel(p: Frame)
	local show = not p.Visible
	closePanels()
	p.Visible = show
	if show then
		local final = p.Position
		p.Position = final - UDim2.fromOffset(14, 0)
		tween(p, 0.2, { Position = final }, Enum.EasingStyle.Quint)
	end
end

local function dailyLeft(): number
	return if daily.known then daily.readyAt - os.clock() else math.huge
end

local claimDaily: () -> ()

local function buildSideButtons()
	local size = if UI.isTouch then 40 else 64
	-- (2026-11-04) on a phone seven in one column ran off the top (MENU under Roblox's own icon) and
	-- down under the steering buttons. (19 Nov, owner's Driving Empire reference) a slim column at the
	-- far left again, under Roblox's top bar and above the steering: 40 px icons, five of them (the
	-- car's DESPAWN is PUT AWAY in the phone's ••• car menu)
	-- (19 Nov, DEALER / SHOP / JOBS added: 8-9 icons) a column fills top down and wraps into a
	-- second one: 5 high on a phone (above the steering), 6 on PC
	local gap = if UI.isTouch then 4 else 10
	local column = new("Frame", {
		Name = "SideButtons",
		AnchorPoint = if UI.isTouch then Vector2.zero else Vector2.new(0, 0.5),
		Position = if UI.isTouch then UDim2.fromOffset(10, 52) else UDim2.new(0, 20, 0.5, 0),
		Size = UDim2.fromOffset(size, size),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		Parent = hud,
	}, {
		new("UIGridLayout", {
			CellSize = UDim2.fromOffset(size, size),
			CellPadding = UDim2.fromOffset(gap, gap),
			FillDirection = Enum.FillDirection.Vertical,
			FillDirectionMaxCells = if UI.isTouch then 5 else 6,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	local function sideButton(kind: string, caption: string, order: number): TextButton
		local b: TextButton = new("TextButton", {
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = order,
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = Theme.Panel,
			BackgroundTransparency = 0.12,
			Parent = column,
		}, { corner(if UI.isTouch then 10 else 14) })
		local st = stroke(Theme.Stroke, 1.5, 0.1)
		st.Parent = b
		local iconArea = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, if UI.isTouch then 0 else -12), Parent = b })
		icon(kind, iconArea, size * (if UI.isTouch then 0.55 else 0.48))
		if not UI.isTouch then
			label({ Text = caption, TextSize = 9, Font = Enum.Font.GothamBlack, TextColor3 = Theme.SubText, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(1, 0, 0, 10), Parent = b })
		end
		b.Activated:Connect(Audio.click)
		b.MouseEnter:Connect(function()
			tween(b, 0.12, { BackgroundColor3 = Theme.PanelLight })
			tween(st, 0.12, { Color = Theme.Accent })
		end)
		b.MouseLeave:Connect(function()
			tween(b, 0.12, { BackgroundColor3 = Theme.Panel })
			tween(st, 0.12, { Color = Theme.Stroke })
		end)
		return b
	end

	-- (owner, 2026-11-02: SETTINGS became MENU, the big-tile main menu; settings live in it)
	-- (owner, 2026-11-21: "put menu at first, shop at second, cars at 3rd, dealer at 4th, goals at 5th, chaffuer at 6th")
	local settingsBtn = sideButton("menu", "MENU", 1)
	settingsBtn.Name = "MenuButton"
	-- (owner, 2026-10-23: the SHOP became CARS, your own cars; new ones are sold at the dealership)
	local shopBtn = sideButton("car", "CARS", 3)
	-- (owner, 2026-10-30: GIFTS became GOALS: Legends Path, daily tasks and the daily streak)
	local giftBtn = sideButton("flag", "GOALS", 5)
	giftBtn.Visible = false -- (owner, 2026-11-21: "nvm put goals and chauffeur in the menu"): the main menu's Goals card; its dot sits on MENU
	local marketBtn = sideButton("chart", "MARKET", 7)
	marketBtn.Visible = Config.Market.Enabled == true
	marketBtn.Activated:Connect(function()
		closePanels()
		if UI.onMarketButton then
			UI.onMarketButton()
		end
	end)
	-- owner (2026-10-23): "add a function to despawn car"
	local despawnBtn = sideButton("despawn", "DESPAWN", 8)
	despawnBtn.Visible = false -- (owner, 2026-11-21: "remove despawn and replace it with cars in the side buttons")
	despawnBtn.Activated:Connect(function()
		closePanels()
		if UI.onDespawnButton then
			UI.onDespawnButton()
		end
	end)
	-- (owner, 2026-10-29: housing like Driving Empire's, a house button on the HUD)
	local houseBtn = sideButton("house", "HOUSE", 9)
	houseBtn.Activated:Connect(function()
		closePanels()
		if UI.onHouseButton then
			UI.onHouseButton()
		end
	end)
	-- (19 Nov, owner: make the dealership and the store easy to find) DEALER opens the dealer menu
	-- from anywhere, SHOP the main menu's STORE tab; column order Dealer, Shop, Jobs, then the rest
	local dealerBtn = sideButton("dealer", "DEALER", 4)
	dealerBtn.Name = "DealerButton"
	dealerBtn.Activated:Connect(function()
		closePanels()
		if UI.onDealerButton then
			UI.onDealerButton()
		end
	end)
	local storeBtn = sideButton("cart", "SHOP", 2)
	storeBtn.Name = "ShopButton"
	storeBtn.Activated:Connect(function()
		closePanels()
		if UI.onShopButton then
			UI.onShopButton()
		end
	end)
	-- "!" while the store has an item this player hasn't looked at (server/Offers.lua: StoreUnseen)
	local storeDot: Frame = new("Frame", {
		Name = "New",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -5, 0, 5),
		Size = UDim2.fromOffset(15, 15),
		BackgroundColor3 = Theme.Danger,
		ZIndex = 3,
		Parent = storeBtn,
	}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }), stroke(Theme.Background, 2, 0) })
	label({ Text = "!", TextSize = 12, Font = Enum.Font.GothamBlack, Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = storeDot })
	local function paintStoreDot()
		storeDot.Visible = (tonumber(player:GetAttribute("StoreUnseen")) or 0) > 0
	end
	player:GetAttributeChangedSignal("StoreUnseen"):Connect(paintStoreDot)
	paintStoreDot()
	-- (19 Nov, owner: jobs like Southwest Florida) JOBS: the main menu's JOBS tab
	local jobsBtn = sideButton("jobs", "JOBS", 10)
	jobsBtn.Activated:Connect(function()
		closePanels()
		if UI.onJobsButton then
			UI.onJobsButton()
		end
	end)
	-- (owner, 2026-11-20: "only add the important buttons. 9 buttons is alot"): CARS, HOUSE and JOBS are tabs of
	-- MENU, so their buttons are hidden: one column of Dealer, Shop, Menu, Goals, Chauffeur, Despawn
	houseBtn.Visible, jobsBtn.Visible = false, false -- (21 Nov: CARS is back in the column, DESPAWN is out)
	local chauffeurBtn = sideButton("phone", "CHAUFFEUR", 6)
	chauffeurBtn.Visible = false -- (owner, 2026-11-21: "nvm put goals and chauffeur in the menu"): the main menu's Chauffeur card
	chauffeurBtn.Activated:Connect(function()
		closePanels()
		if UI.onChauffeurButton then
			UI.onChauffeurButton()
		end
	end)
	giftDot = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -6, 0, 6),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = Theme.Danger,
		Visible = false,
		ZIndex = 3,
		Parent = settingsBtn, -- (21 Nov: GOALS moved into the menu, so MENU carries its dot)
	}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }), stroke(Theme.Background, 2, 0) })

	-- settings: camera + music toggles (same actions as C and M)
	settingsPanel = sidePanel("SETTINGS", 360, if UI.isTouch then 0.4 else 0.5)
	label({ Text = table.concat(Config.Credits, "\n"), TextSize = 10, Font = Enum.Font.GothamMedium, TextColor3 = Theme.SubText, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(16, 314), Size = UDim2.new(1, -32, 0, 38), ZIndex = 5, Parent = settingsPanel })
	local function settingRow(name: string, key: string, y: number, panel: Frame?): TextButton
		local parent = panel or settingsPanel
		label({ Text = name, TextSize = 14, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(16, y), Size = UDim2.fromOffset(110, 32), ZIndex = 5, Parent = parent })
		if not UI.isTouch and key ~= "" then
			label({ Text = "[" .. key .. "]", TextSize = 11, Font = Enum.Font.GothamBold, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(84, y), Size = UDim2.fromOffset(40, 32), ZIndex = 5, Parent = parent })
		end
		return button("", Theme.Accent, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, y), Size = UDim2.fromOffset(120, 32), TextSize = 13, TextColor3 = Theme.Accent, ZIndex = 6, Parent = parent })
	end

	-- Settings > Camera (owner, 2026-10-29): its own panel, opened from the settings
	camFxPanel = sidePanel("CAMERA", 236, if UI.isTouch then 0.4 else 0.5)
	local LEVELS = { [0] = "OFF", [0.5] = "LOW", [1] = "NORMAL" }
	local function nextLevel(v: number): number
		return if v >= 1 then 0 elseif v >= 0.5 then 1 else 0.5
	end
	local shakeBtn = settingRow("Shake", "", 52, camFxPanel)
	local headBtn = settingRow("Head move", "", 96, camFxPanel)
	local blurBtn = settingRow("Motion blur", "", 140, camFxPanel)
	label({ Text = "FOV", TextSize = 14, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(16, 184), Size = UDim2.fromOffset(110, 32), ZIndex = 5, Parent = camFxPanel })
	local fovMinus = button("-", Theme.Accent, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -104, 0, 184), Size = UDim2.fromOffset(32, 32), TextSize = 16, TextColor3 = Theme.Accent, ZIndex = 6, Parent = camFxPanel })
	local fovValue = label({ Text = "", TextSize = 14, Font = Enum.Font.GothamBlack, TextColor3 = Theme.Accent, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -52, 0, 184), Size = UDim2.fromOffset(52, 32), ZIndex = 6, Parent = camFxPanel })
	local fovPlus = button("+", Theme.Accent, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 184), Size = UDim2.fromOffset(32, 32), TextSize = 16, TextColor3 = Theme.Accent, ZIndex = 6, Parent = camFxPanel })
	refreshCamFx = function()
		shakeBtn.Text = LEVELS[camFx.shake] or "NORMAL"
		headBtn.Text = LEVELS[camFx.head] or "NORMAL"
		blurBtn.Text = if camFx.blur then "ON" else "OFF"
		fovValue.Text = tostring(camFx.fov)
		for _, b in { shakeBtn, headBtn, blurBtn } do
			b.TextColor3 = if (b:GetAttribute("En") or b.Text) == "OFF" then Theme.SubText else Theme.Accent -- (En: LangUI's English)
		end
	end
	local function changed()
		refreshCamFx()
		if UI.onCamFxChanged then
			UI.onCamFxChanged(table.clone(camFx))
		end
	end
	shakeBtn.Activated:Connect(function()
		camFx.shake = nextLevel(camFx.shake)
		changed()
	end)
	headBtn.Activated:Connect(function()
		camFx.head = nextLevel(camFx.head)
		changed()
	end)
	blurBtn.Activated:Connect(function()
		camFx.blur = not camFx.blur
		changed()
	end)
	for _, pair in { { fovMinus, -2 }, { fovPlus, 2 } } do
		(pair[1] :: TextButton).Activated:Connect(function()
			camFx.fov = math.clamp(camFx.fov + (pair[2] :: number), Config.Camera.FovMin, Config.Camera.FovMax)
			changed()
		end)
	end
	refreshCamFx()
	local camFxOpen = settingRow("Camera FX", "", 228)
	camFxOpen.Text = "SET UP"
	-- photo mode (owner, 2026-10-30, from the research)
	local photoOpen = settingRow("Photo mode", "O", 272)
	photoOpen.Text = "OPEN"
	photoOpen.Activated:Connect(function()
		closePanels()
		if UI.onPhotoButton then
			UI.onPhotoButton()
		end
	end)
	camFxOpen.Activated:Connect(function()
		settingsPanel.Visible = false
		camFxPanel.Visible = true
	end)
	camToggle = settingRow("Camera", "V", 52)
	camToggle.Text = "IMMERSIVE"
	-- the radio (owner, 2026-10-30: stations by genre): tap for the next station, M turns it off and on
	musicToggle = settingRow("Radio", "M", 96)
	local function refreshMusic()
		local on = musicOn()
		musicToggle.Text = if on then Audio.stationName() else "OFF"
		musicToggle.TextColor3 = if on then Theme.Accent else Theme.SubText
	end
	refreshMusic()
	unitsToggle = settingRow("Speed", "", 140)
	unitsToggle.Text = if speedKmh then "KM/H" else "MPH"
	unitsToggle.Activated:Connect(function()
		local units = if speedKmh then "mph" else "kmh"
		UI.setUnits(units)
		if UI.onUnitsChanged then
			UI.onUnitsChanged(units)
		end
	end)
	gearboxToggle = settingRow("Gearbox", "M", 184)
	gearboxToggle.Text = "AUTO"
	gearboxToggle.Activated:Connect(function()
		local mode = if (gearboxToggle:GetAttribute("En") or gearboxToggle.Text) == "AUTO" then "Manual" else "Auto" -- (En: LangUI's English)
		UI.setGearboxLabel(mode)
		if UI.onGearboxChanged then
			UI.onGearboxChanged(mode)
		end
	end)
	camToggle.Activated:Connect(function()
		if UI.onCameraButton then
			UI.onCameraButton()
		end
	end)
	musicToggle.Activated:Connect(function()
		local name = Audio.nextStation()
		refreshMusic()
		UI.toast(if name == "OFF" then "Radio off" else "RADIO · " .. name, Theme.Accent)
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.M then
			task.defer(refreshMusic) -- Audio handles the key itself
		end
	end)

	-- daily gift panel
	dailyPanel = sidePanel("DAILY GIFT", 196, if UI.isTouch then 0.4 else 0.5)
	local giftArea = new("Frame", { Position = UDim2.fromOffset(16, 48), Size = UDim2.fromOffset(64, 64), BackgroundColor3 = Theme.Warning:Lerp(Theme.Panel, 0.75), ZIndex = 5, Parent = dailyPanel }, { corner(12), stroke(Theme.Warning, 1.5, 0.4) })
	icon("gift", giftArea, 38, Theme.Warning)
	dailyPanelAmount = label({ Text = "$0", TextSize = 26, Font = Enum.Font.GothamBlack, TextColor3 = Theme.Money, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(94, 52), Size = UDim2.new(1, -104, 0, 30), ZIndex = 5, Parent = dailyPanel })
	label({ Text = "Free cash every 24 hours.\nGrows with your level.", TextSize = 12, Font = Enum.Font.GothamMedium, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(94, 84), Size = UDim2.new(1, -104, 0, 30), ZIndex = 5, Parent = dailyPanel })
	dailyClaimBtn = button("CLAIM", Theme.Money, { Position = UDim2.new(0, 16, 1, -62), Size = UDim2.new(1, -32, 0, 46), TextSize = 18, ZIndex = 6, Parent = dailyPanel })
	dailyClaimBtn.Activated:Connect(function()
		claimDaily()
	end)

	settingsBtn.Activated:Connect(function()
		closePanels()
		if UI.onMenuButton then
			UI.onMenuButton()
		else
			togglePanel(settingsPanel)
		end
	end)
	shopBtn.Activated:Connect(function()
		closePanels()
		if UI.onGarageButton then
			UI.onGarageButton()
		end
	end)
	giftBtn.Activated:Connect(function()
		closePanels()
		if UI.onGoalsButton then
			UI.onGoalsButton()
		else
			togglePanel(dailyPanel)
		end
	end)
end

-- "DAILY GIFT" offer card on the right with the countdown to the next gift
local function buildDailyCard()
	local w = if UI.isTouch then 176 else 212
	local h = if UI.isTouch then 70 else 84
	local card: TextButton = new("TextButton", {
		Name = "DailyCard",
		AutoButtonColor = false,
		Text = "",
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.08,
		Parent = hud,
	}, { corner(14) })
	dailyCardFrame = card
	-- PC: bottom left, clear of the rev counter (beside the side buttons when they reach that far
	-- down); touch: top right under the minimap, on foot only (setOnFoot): on a 375-high phone it lay
	-- on DRIFT and GAS, and a press opened the gift
	local function place()
		local cam = workspace.CurrentCamera
		local vp = if cam then cam.ViewportSize else Vector2.new(1280, 720)
		if UI.isTouch then
			local map = player.PlayerGui:FindFirstChild("Minimap")
			local bottom = if map then map:GetAttribute("Bottom") else nil
			card.AnchorPoint = Vector2.new(1, 0)
			card.Position = UDim2.new(1, -14, 0, (if type(bottom) == "number" then bottom else 190) + 10)
		else
			local sideBottom = vp.Y * 0.5 + 217
			card.AnchorPoint = Vector2.new(0, 1)
			card.Position = UDim2.new(0, if vp.Y - 20 - h > sideBottom + 8 then 20 else 104, 1, -20)
		end
	end
	place()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(place)
	end
	task.spawn(function()
		local map = player.PlayerGui:WaitForChild("Minimap", 60)
		if map then
			place()
			map:GetAttributeChangedSignal("Bottom"):Connect(place)
		end
	end)
	new("UIGradient", {
		Rotation = 0,
		Color = ColorSequence.new(Theme.Warning:Lerp(Theme.Panel, 0.72), Theme.Panel),
		Parent = card,
	})
	dailyCardStroke = stroke(Theme.Warning, 1.5, 0.35)
	dailyCardStroke.Parent = card
	local iconBox = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(h - 22, h - 22),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0.4,
		Parent = card,
	}, { corner(10) })
	icon("gift", iconBox, (h - 22) * 0.62, Theme.Warning)
	local textX = h - 2
	dailyCardTitle = label({ Text = "DAILY STREAK", TextSize = if UI.isTouch then 11 else 13, Font = Enum.Font.GothamBlack, TextColor3 = Theme.Warning, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0, textX, 0, 8), Size = UDim2.new(1, -textX - 8, 0, 16), Parent = card })
	dailyCardTime = label({ Text = "--:--", TextSize = if UI.isTouch then 22 else 28, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0, textX, 0.5, -14), Size = UDim2.new(1, -textX - 8, 0, 30), Parent = card })
	dailyCardSub = label({ Text = "", TextSize = if UI.isTouch then 10 else 12, Font = Enum.Font.GothamBold, TextColor3 = Theme.Money, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0, textX, 1, -22), Size = UDim2.new(1, -textX - 8, 0, 16), Parent = card })
	card.Activated:Connect(function()
		Audio.click()
		claimDaily()
	end)
	-- closeable (owner, 2026-10-23): gone for this visit; the GIFTS button still opens the gift
	local close = button("X", Theme.Danger, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -4, 0, 4), Size = UDim2.fromOffset(if UI.isTouch then 24 else 22, if UI.isTouch then 24 else 22), TextSize = 11, ZIndex = 3, Parent = card })
	close.Activated:Connect(function()
		dailyCardClosed = true
		card.Visible = false
	end)
	card.MouseEnter:Connect(function()
		tween(card, 0.12, { BackgroundColor3 = Theme.PanelLight })
	end)
	card.MouseLeave:Connect(function()
		tween(card, 0.12, { BackgroundColor3 = Theme.Panel })
	end)
end

-- keeps every daily-gift widget in step with the countdown (cheap: only
-- touches text when the shown second changes)
local function refreshDaily(force: boolean?)
	local left = dailyLeft()
	local ready = daily.known and left <= 0
	local shown = if ready then 0 elseif daily.known then math.ceil(left) else -2
	if not force and shown == daily.shown then
		return
	end
	daily.shown = shown
	local amount = if streak.reward ~= "" then streak.reward else formatCash(Config.dailyReward(progress.level))
	dailyCardTitle.Text = "DAILY STREAK  ·  DAY " .. streak.day
	dailyPanelAmount.Text = amount
	giftDot.Visible = ready
	UI.goalsReady = ready
	if ready then
		dailyCardTime.Text = "READY!"
		dailyCardTime.TextColor3 = Theme.Money
		dailyCardSub.Text = "CLAIM  +" .. amount
		dailyClaimBtn.Text = if daily.claiming then "..." else "CLAIM"
		dailyClaimBtn.TextColor3 = Theme.Money
	else
		dailyCardTime.Text = if daily.known then formatClock(left) else "--:--"
		dailyCardTime.TextColor3 = Theme.Text
		dailyCardSub.Text = "NEXT  " .. amount
		dailyClaimBtn.Text = if daily.known then "READY IN " .. formatClock(left) else "..."
		dailyClaimBtn.TextColor3 = Theme.SubText
	end
end

claimDaily = function()
	if daily.claiming then
		return
	end
	local left = dailyLeft()
	if not daily.known or left > 0 then
		UI.toast(if daily.known then "Day " .. streak.day .. " of your streak opens in " .. formatClock(left) else "Your streak isn't ready yet", Theme.SubText)
		return
	end
	local cb = UI.onDailyClaim
	if not cb then
		return
	end
	daily.claiming = true
	refreshDaily(true)
	task.spawn(function()
		local ok, err = pcall(cb)
		if not ok then
			warn("[CityLegends] daily claim failed:", err)
		end
		daily.claiming = false
		refreshDaily(true)
	end)
end

function UI.init()
	local pg = player:WaitForChild("PlayerGui")
	gui = new("ScreenGui", {
		Name = "CityLegendsUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 10,
		Parent = pg,
	})

	-- HUD ------------------------------------------------------------
	hud = new("Frame", { Name = "HUD", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = gui })

	buildLevelBar()
	buildSpeedometer()
	buildCashTab()
	buildSideButtons()
	buildDailyCard()

	-- combo (under the level bar)
	comboFrame = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 84),
		Size = UDim2.fromOffset(260, 66),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.15,
		Visible = false,
		Parent = hud,
	}, { corner(10), stroke(Theme.Accent2, 1.5, 0.1) })
	comboLabel = label({ Text = "x1 COMBO", TextSize = 28, Font = Enum.Font.GothamBlack, TextColor3 = Theme.Accent2, Size = UDim2.new(1, 0, 0, 44), Position = UDim2.fromOffset(0, 4), Parent = comboFrame })
	local comboBack = new("Frame", { Position = UDim2.new(0, 16, 1, -14), Size = UDim2.new(1, -32, 0, 5), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = comboFrame }, { corner(3) })
	comboBar = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Accent2, BorderSizePixel = 0, Parent = comboBack }, { corner(3) })

	popupHolder = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.38), Size = UDim2.fromOffset(500, 200), Parent = hud })

	-- (2026-11-04) toasts on their own screen, over the main menu: in this one (order 10) they fell
	-- behind it (order 40), so SPAWN, the Store and Realty seemed to do nothing
	local toastGui = new("ScreenGui", { Name = "Toasts", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 70, Parent = pg })
	toast = label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 162),
		Size = UDim2.fromOffset(420, 40),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.1,
		TextSize = 16,
		TextTransparency = 1,
		Visible = false,
		ZIndex = 75, -- readable over the garage too
		Parent = toastGui,
	})
	corner(8).Parent = toast

	-- Overlay (fades, letterbox, title) --------------------------------
	overlay = new("Frame", { Name = "Overlay", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = gui })

	if UI.isTouch then
		UI.buildTouchControls()
	end

	refreshDaily(true)
	local dailyTick = 0
	Frame.Connect(function(dt)
		if displayedCash ~= targetCash then
			local diff = targetCash - displayedCash
			local step = math.max(1, math.abs(diff) * math.min(1, dt * 8))
			if math.abs(diff) <= step then
				displayedCash = targetCash
			else
				displayedCash += math.sign(diff) * step
			end
			cashLabel.Text = formatCash(displayedCash)
		end
		dailyTick += dt
		if dailyTick >= 0.2 then
			dailyTick = 0
			refreshDaily()
		end
		if hud.Visible then
			-- breathe the card outline while a gift is waiting
			dailyCardStroke.Transparency = if daily.shown == 0 then 0.25 + 0.25 * math.sin(os.clock() * 4) else 0.35
		end
	end)
end

---------------------------------------------------------------------
-- Loading / fades / cinematic
---------------------------------------------------------------------
-- Safety net (Playbook: SKIP after ~5 s): a SKIP button shows after 5 seconds and the screen
-- always goes after LOADING_MAX, even if something is still loading behind it. Once skipped, it
-- stays away until the startup step that showed it is over (the next hideLoading).
-- (owner, 2026-11-03: "add a loading screen to finish loading the map so that players dont need to
-- play with loading map and lag"): it used to go after 10 s whatever; now Main.client keeps it up
-- until the map round the player has streamed in (waitForMap), so the cap is only for a stuck load
local loadingFrame: Frame? = nil
local loadingSkipped = false
-- (owner, 2026-11-21: "i am stuck in black screen after skipping loading") while Main.client's startup holds the
-- screen (no menu to show yet), SKIP / LOADING_MAX keep it up with an honest status line instead of baring the view
local loadingHold = false
local loadingSkipAsked = false
local LOADING_SKIP_AFTER = 5
local LOADING_MAX = 45
-- the loading screen shows the whole map behind the title (owner, 2026-10-30, in place of the intro
-- film); Minimap draws it: returns the middle and size of the part to fit on screen
local loadingMap: ((Frame) -> (Vector2, Vector2))? = nil
local LOADING_WATER = Color3.fromRGB(14, 34, 58)

local function addLoadingMap(f: Frame)
	local draw = loadingMap
	if not draw then
		return
	end
	local holder = new("Frame", { Name = "Map", BackgroundColor3 = LOADING_WATER, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ClipsDescendants = true, ZIndex = 100, Parent = f })
	local pivot = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 0), Parent = holder })
	local zoom = new("UIScale", { Parent = pivot })
	local map = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 0), Parent = pivot })
	local ok, middle, size = pcall(draw, map)
	if not ok or typeof(middle) ~= "Vector2" or typeof(size) ~= "Vector2" then
		holder:Destroy()
		return
	end
	map.Position = UDim2.fromOffset(-middle.X, -middle.Y)
	local screen = holder.AbsoluteSize
	if screen.X < 10 then
		screen = Vector2.new(1280, 720)
	end
	local fit = math.min(screen.X / size.X, screen.Y / size.Y) * 1.05
	zoom.Scale = fit
	-- a slow push in while it loads, and a shade along the bottom so the title reads
	tween(zoom, 24, { Scale = fit * 1.2 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	local shade = new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.15, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 50, Parent = holder })
	new("UIGradient", {
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.85), NumberSequenceKeypoint.new(0.55, 0.8), NumberSequenceKeypoint.new(1, 0) }),
		Rotation = 90,
		Parent = shade,
	})
end

-- (owner, 2026-11-02: "switch the loading screen to those city cinematic photos like the start
-- menu"): with this on, the loading screen is see-through over the city, which Main.client films
-- in slow cinematic shots; only a shade, the title and the status stay on top
local loadingCinematic = false
function UI.setLoadingCinematic(on: boolean)
	loadingCinematic = on
end

-- what draws the map behind the loading screen (Main.client gives Minimap.drawWhole)
function UI.setLoadingMap(draw: (Frame) -> (Vector2, Vector2))
	if loadingCinematic then
		return
	end
	loadingMap = draw
	if loadingFrame and not loadingFrame:FindFirstChild("Map") then
		addLoadingMap(loadingFrame)
	end
end
-- the game's logo (24 Dec: Myanmar City; vault "City Legends/Pack tricks GUI 24 Dec/Logo"): with the car, and words only
UI.LOGO = "rbxassetid://101645256596285"
UI.LOGO_WORDS = "rbxassetid://99124446834448"

function UI.showLoading(text: string)
	if loadingSkipped then
		return
	end
	if loadingFrame then
		if not loadingSkipAsked then
			(loadingFrame:FindFirstChild("Status") :: TextLabel).Text = text
		end
		return
	end
	local f = new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = if loadingCinematic then 1 else 0, Size = UDim2.fromScale(1, 1), ZIndex = 100, Parent = gui })
	if loadingCinematic then
		-- a film look: dark along the bottom (the title reads) and a little at the top
		local shade = new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 100, Parent = f })
		new("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.55),
				NumberSequenceKeypoint.new(0.22, 1),
				NumberSequenceKeypoint.new(0.6, 1),
				NumberSequenceKeypoint.new(1, 0.05),
			}),
			Rotation = 90,
			Parent = shade,
		})
	else
		addLoadingMap(f)
	end
	-- (the title sits low, under the map)
	-- (the approved logo, 24 Dec: 40% of the screen's height, at most 300 px)
	local logo = new("ImageLabel", { Name = "Logo", Image = UI.LOGO, ScaleType = Enum.ScaleType.Fit, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -84), Size = UDim2.fromScale(0.6, 0.4), ZIndex = 101, Parent = f })
	new("UISizeConstraint", { MaxSize = Vector2.new(600, 300), Parent = logo })
	label({ Name = "Status", Text = text, TextSize = 14, TextColor3 = Theme.SubText, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -60), Size = UDim2.fromOffset(600, 20), ZIndex = 101, Parent = f })
	local bar = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -44), Size = UDim2.fromOffset(220, 3), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, ZIndex = 101, Parent = f })
	local fill = new("Frame", { Size = UDim2.fromScale(0.3, 1), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, ZIndex = 102, Parent = bar })
	task.spawn(function()
		while fill.Parent do
			fill.Position = UDim2.fromScale(-0.3, 0)
			tween(fill, 0.9, { Position = UDim2.fromScale(1, 0) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			task.wait(1)
		end
	end)
	loadingFrame = f
	local function skip()
		if loadingFrame == f and loadingHold then
			loadingSkipAsked = true;
			(f:FindFirstChild("Status") :: TextLabel).Text = "Still loading the city..."
			local b = f:FindFirstChild("Skip")
			if b then
				b:Destroy()
			end
		elseif loadingFrame == f then
			f:Destroy()
			loadingFrame = nil
			loadingSkipped = true
		end
	end
	task.delay(LOADING_SKIP_AFTER, function()
		if loadingFrame ~= f or loadingSkipAsked then
			return
		end
		local b = button("SKIP", Theme.Accent, {
			Name = "Skip",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -20, 1, -20),
			Size = UDim2.fromOffset(140, 42),
			ZIndex = 101,
		})
		b.Parent = f
		b.Activated:Connect(skip)
	end)
	task.delay(LOADING_MAX, skip)
end

-- still on screen (not skipped, not hidden)
function UI.loadingVisible(): boolean
	return loadingFrame ~= nil
end

-- on screen and nobody asked to skip: the waits a SKIP may cut short (the map settling) look at this
function UI.loadingWaiting(): boolean
	return loadingFrame ~= nil and not loadingSkipAsked
end

-- startup's hold (see loadingHold): on from the top of Main.client until the main menu can open
function UI.setLoadingHold(on: boolean)
	loadingHold = on
end
function UI.loadingHeld(): boolean
	return loadingHold
end

function UI.hideLoading()
	loadingSkipped = false
	loadingSkipAsked = false
	if loadingFrame then
		loadingFrame:Destroy()
		loadingFrame = nil
	end
end

local fadeFrame: Frame? = nil
function UI.fade(toBlack: boolean, duration: number)
	if not fadeFrame then
		fadeFrame = new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 90, Parent = gui })
	end
	local f = fadeFrame :: Frame
	local t = tween(f, duration, { BackgroundTransparency = if toBlack then 0 else 1 }, Enum.EasingStyle.Sine)
	-- (owner, 2026-11-20: a locked / minimised PC gives 0 render frames) never wait on the tween alone: if it
	-- hasn't ended 0.25 s after its time, go on (Main.client's startup and every car spawn wait here)
	local done = false
	t.Completed:Once(function()
		done = true
	end)
	local by = os.clock() + duration + 0.25
	while not done and os.clock() < by do
		task.wait()
	end
	if not done then
		f.BackgroundTransparency = if toBlack then 0 else 1
	end
end

local barTop: Frame? = nil
local barBottom: Frame? = nil
function UI.letterbox(visible: boolean)
	if not barTop then
		barTop = new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), ZIndex = 30, Parent = overlay })
		barBottom = new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 0), ZIndex = 30, Parent = overlay })
	end
	local h = if visible then UDim2.fromScale(1, 0.12) else UDim2.fromScale(1, 0)
	tween(barTop :: Frame, 0.6, { Size = h })
	tween(barBottom :: Frame, 0.6, { Size = h })
end

local titleFrame: Frame? = nil
function UI.showTitle(text: string, subtitle: string)
	if titleFrame then
		titleFrame:Destroy()
	end
	local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 40, Parent = overlay })
	titleFrame = f
	local title = label({
		Text = text,
		Font = Enum.Font.GothamBlack,
		TextSize = 96,
		TextTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.46),
		Size = UDim2.fromScale(1, 0.18),
		TextScaled = true,
		ZIndex = 41,
		Parent = f,
	})
	new("UITextSizeConstraint", { MaxTextSize = 120, Parent = title })
	new("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Theme.Accent),
			ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(1, Theme.Accent2),
		}),
		Parent = title,
	})
	local glow = new("UIStroke", { Color = Theme.Accent2, Thickness = 3, Transparency = 1, Parent = title })
	local line = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.56), Size = UDim2.new(0, 0, 0, 2), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, ZIndex = 41, Parent = f })
	local sub = label({
		Text = subtitle,
		Font = Enum.Font.GothamBold,
		TextSize = 18,
		TextColor3 = Theme.SubText,
		TextTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.6),
		Size = UDim2.fromScale(1, 0.05),
		ZIndex = 41,
		Parent = f,
	})
	title.Size = UDim2.fromScale(1.6, 0.24)
	tween(title, 1.2, { TextTransparency = 0, Size = UDim2.fromScale(1, 0.18) }, Enum.EasingStyle.Quint)
	tween(glow, 1.6, { Transparency = 0.55 })
	task.delay(0.5, function()
		tween(line, 0.8, { Size = UDim2.new(0.34, 0, 0, 2) }, Enum.EasingStyle.Quint)
		tween(sub, 0.8, { TextTransparency = 0 })
	end)
end

function UI.hideTitle()
	if titleFrame then
		local f = titleFrame
		titleFrame = nil
		for _, d in f:GetDescendants() do
			if d:IsA("TextLabel") then
				tween(d, 0.5, { TextTransparency = 1 })
			elseif d:IsA("Frame") then
				tween(d, 0.5, { BackgroundTransparency = 1 })
			elseif d:IsA("UIStroke") then
				tween(d, 0.5, { Transparency = 1 })
			end
		end
		task.delay(0.6, function()
			f:Destroy()
		end)
	end
end

---------------------------------------------------------------------
-- Cinematic extras (used by the intro)
---------------------------------------------------------------------
local vignetteFrame: Frame? = nil
function UI.vignette(visible: boolean)
	if not vignetteFrame then
		local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 25, Parent = overlay })
		-- four soft edges built from gradients (no image assets needed)
		for _, spec in { { 0, UDim2.fromScale(1, 0.35), UDim2.fromScale(0, 0), 90 }, { 1, UDim2.fromScale(1, 0.35), UDim2.fromScale(0, 0.65), -90 }, { 2, UDim2.fromScale(0.3, 1), UDim2.fromScale(0, 0), 0 }, { 3, UDim2.fromScale(0.3, 1), UDim2.fromScale(0.7, 0), 180 } } do
			local edge = new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = spec[2], Position = spec[3], ZIndex = 25, Parent = f })
			new("UIGradient", {
				Rotation = spec[4],
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) }),
				Parent = edge,
			})
		end
		vignetteFrame = f
	end
	local vf = vignetteFrame :: Frame
	vf.Visible = visible
end

local whiteFrame: Frame? = nil
function UI.whiteFlash(strength: number, duration: number?)
	if not whiteFrame then
		whiteFrame = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 85, Parent = gui })
	end
	local f = whiteFrame :: Frame
	f.BackgroundTransparency = 1 - math.clamp(strength, 0, 1)
	tween(f, duration or 0.45, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
end

local captionFrame: Frame? = nil
-- Lower-left location card that types itself out
function UI.caption(title: string, sub: string)
	UI.hideCaption()
	local f = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 60, 0.86, -10), Size = UDim2.fromOffset(600, 80), ZIndex = 42, Parent = overlay })
	captionFrame = f
	local bar = new("Frame", { BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Size = UDim2.new(0, 3, 0, 0), ZIndex = 42, Parent = f })
	local t1 = label({ Text = title, Font = Enum.Font.GothamBlack, TextSize = 30, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(16, 4), Size = UDim2.new(1, -16, 0, 34), MaxVisibleGraphemes = 0, ZIndex = 42, Parent = f })
	local t2 = label({ Text = sub, Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(16, 42), Size = UDim2.new(1, -16, 0, 20), MaxVisibleGraphemes = 0, ZIndex = 42, Parent = f })
	tween(bar, 0.35, { Size = UDim2.new(0, 3, 0, 64) }, Enum.EasingStyle.Quint)
	task.spawn(function()
		for i = 1, #title do
			if not t1.Parent then
				return
			end
			t1.MaxVisibleGraphemes = i
			task.wait(0.045)
		end
		for i = 1, #sub do
			if not t2.Parent then
				return
			end
			t2.MaxVisibleGraphemes = i
			task.wait(0.022)
		end
	end)
end

function UI.hideCaption()
	if captionFrame then
		local f = captionFrame
		captionFrame = nil
		for _, d in f:GetDescendants() do
			if d:IsA("TextLabel") then
				tween(d, 0.35, { TextTransparency = 1 })
			elseif d:IsA("Frame") then
				tween(d, 0.35, { BackgroundTransparency = 1 })
			end
		end
		task.delay(0.4, function()
			f:Destroy()
		end)
	end
end

-- Big title: chromatic split layers converge, letters reveal one by one,
-- then a glow pulse and the subtitle slides in.
function UI.cinematicTitle(text: string, subtitle: string)
	if titleFrame then
		titleFrame:Destroy()
	end
	local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 40, Parent = overlay })
	titleFrame = f
	local function layer(color: Color3, z: number, offset: number): TextLabel
		local l = label({
			Text = text,
			Font = Enum.Font.GothamBlack,
			TextScaled = true,
			TextColor3 = color,
			TextTransparency = if z == 43 then 0 else 0.35,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, offset, 0.46, 0),
			Size = UDim2.fromScale(0.9, 0.17),
			MaxVisibleGraphemes = 0,
			ZIndex = z,
			Parent = f,
		})
		new("UITextSizeConstraint", { MaxTextSize = 130, Parent = l })
		return l
	end
	local cyan = layer(Theme.Accent, 41, -14)
	local pink = layer(Theme.Accent2, 42, 14)
	local main = layer(Color3.new(1, 1, 1), 43, 0)
	new("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(200, 250, 255)),
			ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 200, 230)),
		}),
		Parent = main,
	})
	local glow = new("UIStroke", { Color = Theme.Accent2, Thickness = 4, Transparency = 1, Parent = main })
	local line = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.565), Size = UDim2.new(0, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 41, Parent = f })
	new("UIGradient", { Color = ColorSequence.new(Theme.Accent, Theme.Accent2), Parent = line })
	local sub = label({ Text = subtitle, Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = Color3.fromRGB(200, 204, 220), TextTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.62), Size = UDim2.fromScale(1, 0.05), ZIndex = 41, Parent = f })

	task.spawn(function()
		local n = utf8.len(text) or #text
		for i = 1, n do
			if not f.Parent then
				return
			end
			cyan.MaxVisibleGraphemes = i
			pink.MaxVisibleGraphemes = i
			main.MaxVisibleGraphemes = i
			task.wait(0.055)
		end
		-- converge the colour split into the white title
		tween(cyan, 0.7, { Position = UDim2.fromScale(0.5, 0.46), TextTransparency = 0.75 }, Enum.EasingStyle.Quint)
		tween(pink, 0.7, { Position = UDim2.fromScale(0.5, 0.46), TextTransparency = 0.75 }, Enum.EasingStyle.Quint)
		tween(glow, 0.25, { Transparency = 0.2 })
		task.wait(0.25)
		tween(glow, 1.2, { Transparency = 0.65 })
		tween(line, 0.9, { Size = UDim2.new(0.36, 0, 0, 2) }, Enum.EasingStyle.Quint)
		sub.Position = UDim2.fromScale(0.5, 0.65)
		tween(sub, 0.9, { TextTransparency = 0, Position = UDim2.fromScale(0.5, 0.62) }, Enum.EasingStyle.Quint)
	end)
end

local skipBtn: TextButton? = nil
function UI.showSkip(onSkip: () -> ())
	local b = button("SKIP  ▶", Theme.Accent, {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -24, 1, -24),
		Size = UDim2.fromOffset(120, 38),
		TextSize = 15,
		ZIndex = 45,
		BackgroundTransparency = 0.2,
		Parent = overlay,
	})
	b.Activated:Connect(onSkip)
	skipBtn = b
end

function UI.hideSkip()
	if skipBtn then
		skipBtn:Destroy()
		skipBtn = nil
	end
end

---------------------------------------------------------------------
-- Main menu
---------------------------------------------------------------------
local menuFrame: Frame? = nil
function UI.showMainMenu(cash: number, onPlay: () -> ())
	UI.hideMainMenu()
	local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = gui })
	menuFrame = f
	local shade = new("Frame", { BackgroundColor3 = Theme.Background, Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, ZIndex = 5, Parent = f })
	new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(0.55, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 0,
		Parent = shade,
	})
	local panel = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 70, 0.5, -170), Size = UDim2.fromOffset(520, 360), ZIndex = 6, Parent = f })
	label({ Text = "NIGHT  ·  CITY  ·  TRAFFIC", TextColor3 = Theme.Accent, TextSize = 14, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 20), ZIndex = 6, Parent = panel })
	local title = label({ Text = "CITY\nLEGENDS", TextSize = 84, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 170), LineHeight = 0.9, ZIndex = 6, Parent = panel })
	new("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Theme.Accent2), Rotation = 90, Parent = title })
	label({ Text = "Cut up through traffic. Get paid. Become a legend.", TextColor3 = Theme.SubText, TextSize = 16, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(0, 200), Size = UDim2.new(1, 0, 0, 22), ZIndex = 6, Parent = panel })
	local play = button("PLAY", Theme.Accent, { Position = UDim2.fromOffset(0, 246), Size = UDim2.fromOffset(240, 54), TextSize = 22, ZIndex = 6, Parent = panel })
	play.BackgroundColor3 = Theme.Accent:Lerp(Theme.PanelLight, 0.7)
	label({ Text = "LEVEL " .. progress.level .. "   ·   CASH  " .. formatCash(cash), TextColor3 = Theme.Money, TextSize = 16, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(0, 314), Size = UDim2.new(1, 0, 0, 22), ZIndex = 6, Parent = panel })
	play.Activated:Connect(function()
		onPlay()
	end)
	panel.Position = UDim2.new(0, 40, 0.5, -170)
	for _, d in panel:GetDescendants() do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			local tt = d.TextTransparency
			d.TextTransparency = 1
			tween(d, 0.8, { TextTransparency = tt })
		end
	end
	tween(panel, 0.8, { Position = UDim2.new(0, 70, 0.5, -170) }, Enum.EasingStyle.Quint)
end

function UI.hideMainMenu()
	if menuFrame then
		menuFrame:Destroy()
		menuFrame = nil
	end
end

---------------------------------------------------------------------
-- Garage
---------------------------------------------------------------------
export type GarageData = { Cash: number, Owned: { string }, Selected: string, Level: number? }
export type GarageCallbacks = {
	buy: (string) -> { ok: boolean, message: string, data: GarageData? },
	-- a 5-minute test drive of a car you don't own (dealer only)
	testDrive: ((string) -> { ok: boolean, message: string? })?,
	drive: (string) -> (),
	close: (() -> ())?,
	-- true at the dealership: every car, to buy; otherwise "my cars": only the ones you own
	dealer: boolean?,
	focus: string?, -- the car to show first (a turntable's car at the dealership)
}

local garageFrame: Frame? = nil
local previewConn: RBXScriptConnection? = nil

-- (also true while the dealer menu is open: driving and walking keys stay off behind it)
UI.modalOpen = false
UI.overlayOpen = false -- (24 Dec) a MarketKit window lies over a menu: the menu under it leaves the keys alone
function UI.isGarageOpen(): boolean
	return garageFrame ~= nil or UI.modalOpen == true
end

function UI.closeGarage()
	if previewConn then
		previewConn:Disconnect()
		previewConn = nil
	end
	if garageFrame then
		garageFrame:Destroy()
		garageFrame = nil
	end
end

function UI.openGarage(data: GarageData, callbacks: GarageCallbacks)
	Audio.ui("Open")
	UI.closeGarage()
	local owned: { [string]: boolean } = {}
	for _, id in data.Owned do
		owned[id] = true
	end
	local cash = data.Cash
	local selectedId = data.Selected
	local classFilter = "ALL"
	local level = data.Level or 1
	-- owner (2026-10-23): the HUD's CARS shows only the cars you have; buying is at the dealership
	local dealer = callbacks.dealer == true
	if dealer and callbacks.focus and Cars.ById[callbacks.focus] then
		selectedId = callbacks.focus :: string
	elseif not dealer and not owned[selectedId] then
		selectedId = data.Owned[1] or Cars.StarterId
	end
	-- how a car not owned yet can be had: "buy", "level" (opens at a higher level) or "market"
	-- the player's brand levels (Brands on the server: the "BrandLevels" attribute)
	local brandLevels: { [string]: number } = {}
	do
		local raw = player:GetAttribute("BrandLevels")
		if type(raw) == "string" then
			local ok, t = pcall(function()
				return game:GetService("HttpService"):JSONDecode(raw)
			end)
			if ok and type(t) == "table" then
				brandLevels = t
			end
		end
	end
	local function access(id: string): (string, number)
		if Cars.isMarketOnly(id) then
			return "market", 0
		end
		local need = CarStats.requiredLevel(id)
		if level < need then
			return "level", need
		end
		return "buy", 0
	end

	local f = new("Frame", { BackgroundColor3 = Theme.Background, BackgroundTransparency = 0.08, Size = UDim2.fromScale(1, 1), ZIndex = 60, Parent = gui })
	garageFrame = f
	-- (2026-11-04) a small screen gets this same layout, scaled (as in CarUpgrades): at phone size DRIVE
	-- lay on the car's name, UPGRADE on the list, and the numbers ran off the screen
	local cam = workspace.CurrentCamera
	local page = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 61, Parent = f })
	local pageScale = new("UIScale", { Parent = page })
	local function fit()
		local vp = cam.ViewportSize
		local k = math.min(1, vp.X / 1000, vp.Y / 600)
		pageScale.Scale = k
		page.Size = UDim2.fromOffset(vp.X / k, vp.Y / k)
	end
	fit()
	local fitConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	f.Destroying:Connect(function()
		fitConn:Disconnect()
	end)
	local small = pageScale.Scale < 1

	-- header
	local header = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(40, 40), Size = UDim2.new(1, -80, 0, 50), ZIndex = 61, Parent = page })
	label({ Text = if dealer then Config.Dealership.Name else "MY CARS", TextSize = 38, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(0.5, 0, 1, 0), ZIndex = 61, Parent = header })
	label({
		Text = if dealer then "NEW CARS · BUY HERE, DRIVE OUT OF THE BAY" else "NEW CARS ARE SOLD AT " .. Config.Dealership.Name .. ", THE DEALERSHIP",
		TextSize = 12,
		Font = Enum.Font.GothamBold,
		TextColor3 = Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(40, 86),
		Size = UDim2.new(0.6, 0, 0, 14),
		ZIndex = 61,
		Parent = page,
	})
	local cashText = label({ Text = formatCash(cash), TextColor3 = Theme.Money, TextSize = 26, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -60, 0, 0), Size = UDim2.new(0.4, 0, 1, 0), ZIndex = 61, Parent = header })
	if callbacks.close then
		local close = button("×", Theme.Danger, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 4), Size = UDim2.fromOffset(42, 42), TextSize = 18, ZIndex = 61, Parent = header })
		close.Activated:Connect(function()
			UI.closeGarage();
			(callbacks.close :: () -> ())()
		end)
	end

	-- tabs
	local tabs = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(40, 104), Size = UDim2.new(0.36, 0, 0, 32), ZIndex = 61, Parent = page }, {
		new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }),
	})

	-- list
	local list = new("ScrollingFrame", {
		Position = UDim2.fromOffset(40, 146),
		Size = UDim2.new(0.36, 0, 1, -186),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Theme.Accent,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 61,
		Parent = page,
	}, {
		corner(10),
		stroke(Theme.Stroke, 1, 0.2),
		new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 12) }),
	})

	-- detail panel
	local detail = new("Frame", { Position = UDim2.new(0.36, 64, 0, 104), Size = UDim2.new(0.64, -104, 1, -144), BackgroundColor3 = Theme.Panel, BackgroundTransparency = 0.1, ZIndex = 61, Parent = page }, { corner(12), stroke(Theme.Stroke, 1, 0.2) })
	local viewport = new("ViewportFrame", {
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.new(1, -24, 0.56, 0),
		BackgroundColor3 = Color3.fromRGB(34, 37, 46),
		Ambient = Color3.fromRGB(165, 168, 182),
		LightColor = Color3.fromRGB(255, 250, 244),
		LightDirection = Vector3.new(-0.55, -1, -0.5),
		ZIndex = 62,
		Parent = detail,
	}, { corner(10) })
	-- a studio backdrop, lighter at the top (the gradient tints the car too, so it stays light:
	-- it was dark blue and the car could hardly be seen)
	new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(196, 200, 212)), Rotation = 90, Parent = viewport })
	local vpCam = new("Camera", { FieldOfView = 34, Parent = viewport })
	viewport.CurrentCamera = vpCam

	local nameText = label({ Text = "", TextSize = 34, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0, 24, 0.56, 22), Size = UDim2.new(0.6, 0, 0, 38), ZIndex = 62, Parent = detail })
	local classText = label({ Text = "", TextSize = 14, TextColor3 = Theme.Accent, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0, 24 + 82, 0.56, 62), Size = UDim2.new(0.6, -82, 0, 18), ZIndex = 62, Parent = detail })
	-- (2026-11-03) the class badge (with the car's parts) under the name, its car level beside it
	local badge, setBadge = classBadge({ Height = 22, Position = UDim2.new(0, 24, 0.56, 60), ZIndex = 62, Parent = detail })
	local _ = badge

	-- (stops short of the DRIVE button, which sits bottom right: on a small screen it hid the numbers)
	local statsHolder = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 24, 0.56, 92), Size = UDim2.new(1, -24 - 230 - 24 - 20, 0, 110), ZIndex = 62, Parent = detail }, {
		new("UIListLayout", { Padding = UDim.new(0, 10) }),
		new("UISizeConstraint", { MaxSize = Vector2.new(440, math.huge) }),
	})
	local function statRow(name: string): (TextLabel, Frame)
		local row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), ZIndex = 62, Parent = statsHolder })
		label({ Text = name, TextSize = 12, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(0.5, 0, 0, 14), ZIndex = 62, Parent = row })
		local value = label({ Text = "", TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0.5, 0, 0, 14), ZIndex = 62, Parent = row })
		local back = new("Frame", { Position = UDim2.fromOffset(0, 19), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, ZIndex = 62, Parent = row }, { corner(3) })
		local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, ZIndex = 63, Parent = back }, { corner(3) })
		new("UIGradient", { Color = ColorSequence.new(Theme.Accent, Theme.Accent2), Parent = fill })
		return value, fill
	end
	local topVal, topFill = statRow("TOP SPEED")
	local accVal, accFill = statRow("0 - 60 MPH")
	local hanVal, hanFill = statRow("HANDLING")

	local priceText = label({ Text = "", TextSize = 28, Font = Enum.Font.GothamBlack, TextColor3 = Theme.Money, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0.56, 24), Size = UDim2.new(0.35, 0, 0, 34), ZIndex = 62, Parent = detail })
	local actionBtn = button("DRIVE", Theme.Accent, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -24, 1, -24), Size = UDim2.fromOffset(230, 56), TextSize = 22, ZIndex = 62, Parent = detail })
	local msgText = label({ Text = "", TextSize = 14, TextColor3 = Theme.Danger, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -24, 1, -88), Size = UDim2.new(0.4, 0, 0, 18), ZIndex = 62, Parent = detail })
	-- (owner, 2026-10-30: test drives at the dealership, from the research)
	local testBtn = button("TEST DRIVE", Theme.Accent2, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -266, 1, -24), Size = UDim2.fromOffset(170, 56), TextSize = 16, TextColor3 = Theme.Accent2, Visible = false, ZIndex = 62, Parent = detail })
	-- (2026-11-03) the car's parts screen (CarUpgrades), for a car you own ((2026-11-04) a small screen:
	-- over DRIVE, or it lies on the numbers)
	local upgradeBtn = button("UPGRADE", Theme.Accent2, { AnchorPoint = Vector2.new(1, 1), Position = if small then UDim2.new(1, -24, 1, -88) else UDim2.new(1, -266, 1, -24), Size = if small then UDim2.fromOffset(230, 44) else UDim2.fromOffset(170, 56), TextSize = 16, TextColor3 = Theme.Accent2, Visible = false, ZIndex = 62, Parent = detail })

	local previewModel: Model? = nil
	local previewLen = 14
	local spin = 0
	local function setPreview(spec: Cars.CarSpec)
		if previewModel then
			previewModel:Destroy()
		end
		-- no cabin: it's hidden under imported cars anyway, and every part costs frames
		local m = CarBuilder.build(spec, { anchored = true, interior = false })
		CarSkin.apply(m, true)
		m:PivotTo(CFrame.new(0, (m:GetAttribute("Height") :: number) / 2, 0))
		local floor = new("Part", { Anchored = true, Size = Vector3.new(60, 0.2, 60), CFrame = CFrame.new(0, -0.1, 0), Color = Color3.fromRGB(26, 26, 34), Material = Enum.Material.SmoothPlastic, Reflectance = 0.2 })
		floor.Parent = m
		m.Parent = viewport
		previewModel = m
		previewLen = m:GetAttribute("Length") :: number
	end
	-- the camera circles the car (moving hundreds of car parts every frame is what lagged)
	previewConn = RunService.RenderStepped:Connect(function(dt)
		spin += dt * 0.45
		if previewModel then
			local d = previewLen * 1.63
			vpCam.CFrame = CFrame.lookAt(Vector3.new(math.cos(spin) * d, previewLen * 0.42, math.sin(spin) * d), Vector3.new(0, 1.6, 0))
		end
	end)

	local rows: { [string]: TextButton } = {}
	local refreshList: () -> ()

	local function showDetail(id: string)
		selectedId = id
		local spec = Cars.get(id)
		setPreview(spec)
		nameText.Text = Cars.upper(spec.Name)
		local info = if owned[id] and UI.carInfo then UI.carInfo(id) else nil
		local letter, _, pi = CarStats.classOf(id, info and info.parts)
		setBadge(letter, pi)
		classText.Text = Cars.ClassLabels[spec.Class] .. (if info then string.format("   ·   CAR LV %d   ·   %d CP", info.level, info.cp) else "")
		upgradeBtn.Visible = owned[id] == true and UI.onUpgrade ~= nil
		topVal.Text = spec.TopSpeed .. " MPH"
		topFill.Size = UDim2.fromScale(spec.TopSpeed / 290, 1)
		accVal.Text = string.format("%.1f s", spec.ZeroToSixty)
		accFill.Size = UDim2.fromScale(math.clamp((9 - spec.ZeroToSixty) / 7, 0.05, 1), 1)
		hanVal.Text = math.floor(spec.Handling * 100) .. " / 100"
		hanFill.Size = UDim2.fromScale(spec.Handling, 1)
		msgText.Text = ""
		testBtn.Visible = dealer == true and callbacks.testDrive ~= nil and not owned[id] and not Cars.isMarketOnly(id)
		if owned[id] then
			priceText.Text = "OWNED"
			priceText.TextColor3 = Theme.Accent
			actionBtn.Text = if dealer then "DRIVE OUT" else "DRIVE"
		else
			local how, need = access(id)
			if how == "market" then
				priceText.Text = "MARKET ONLY"
				priceText.TextColor3 = Theme.Warning
				actionBtn.Text = "CAR MARKET"
				local prev = Cars.previous(id)
				local ps = if prev then Cars.ById[prev] else nil
				msgText.Text = "Find a Showroom one on the car market (K)" .. (if ps and not owned[prev :: string] then " · own the " .. ps.Name .. " first" else "")
				msgText.TextColor3 = Theme.SubText
			elseif how == "level" then
				priceText.Text = formatCash(spec.Price)
				priceText.TextColor3 = Theme.SubText
				actionBtn.Text = "LEVEL " .. need
				msgText.Text = "Unlocks at level " .. need .. " (you're level " .. level .. ")"
				msgText.TextColor3 = Theme.SubText
			else
				priceText.Text = if spec.Price == 0 then "FREE" else formatCash(spec.Price)
				priceText.TextColor3 = if cash >= spec.Price then Theme.Money else Theme.Danger
				actionBtn.Text = "BUY"
				msgText.TextColor3 = Theme.Danger
			end
		end
		for rid, row in rows do
			local st = row:FindFirstChildOfClass("UIStroke")
			if st then
				st.Color = if rid == id then Theme.Accent else Theme.Stroke
			end
		end
	end

	upgradeBtn.Activated:Connect(function()
		local fn = UI.onUpgrade
		if fn and owned[selectedId] then
			fn(selectedId)
		end
	end)
	testBtn.Activated:Connect(function()
		local id = selectedId
		local fn = callbacks.testDrive
		if not fn or owned[id] then
			return
		end
		testBtn.Text = "..."
		local result = fn(id)
		testBtn.Text = "TEST DRIVE"
		if result.ok then
			UI.closeGarage()
			UI.toast("Test drive: 5 minutes in the " .. Cars.get(id).Name .. " (it pays less)", Theme.Accent2)
		else
			msgText.Text = result.message or "No test drive right now"
			msgText.TextColor3 = Theme.Danger
		end
	end)

	actionBtn.Activated:Connect(function()
		local id = selectedId
		if owned[id] then
			UI.closeGarage()
			callbacks.drive(id)
			return
		end
		local how = access(id)
		if how == "market" then
			UI.closeGarage()
			if UI.onMarketButton then
				UI.onMarketButton()
			end
			return
		elseif how == "level" then
			return
		end
		actionBtn.Text = "..."
		local result = callbacks.buy(id)
		if result.ok and result.data then
			cash = result.data.Cash
			for _, oid in result.data.Owned do
				owned[oid] = true
			end
			cashText.Text = formatCash(cash)
			UI.setCash(cash)
			refreshList()
			showDetail(id)
			UI.toast(result.message, Theme.Money)
		else
			showDetail(id)
			msgText.Text = result.message
		end
	end)

	refreshList = function()
		for _, child in list:GetChildren() do
			if child:IsA("TextButton") or child.Name == "SeriesHeader" then
				child:Destroy()
			end
		end
		table.clear(rows)
		-- brands (owner, 2026-10-22: "fit each car into the brands"), then each brand's series, both in
		-- the order of their cheapest car; cars in series order
		local function firstOrder(series: any): number
			local best = math.huge
			for _, id in series.Ids do
				local sp = Cars.ById[id]
				if sp then
					best = math.min(best, sp.Price * 1000 + sp.Order)
				end
			end
			return best
		end
		local brands: { { name: string, order: number, series: { any } } } = {}
		local brandOf: { [string]: { name: string, order: number, series: { any } } } = {}
		for _, series in Cars.AllSeries do
			local name = series.Brand or series.Name
			local b = brandOf[name]
			if not b then
				b = { name = name, order = math.huge, series = {} }
				brandOf[name] = b
				table.insert(brands, b)
			end
			table.insert(b.series, series)
			b.order = math.min(b.order, firstOrder(series))
		end
		table.sort(brands, function(a, b)
			return a.order < b.order
		end)
		local order = 0
		for _, brand in brands do
			table.sort(brand.series, function(a, b)
				return firstOrder(a) < firstOrder(b)
			end)
			local brandShown = false
			for _, series in brand.series do
				local members = {}
				for _, id in series.Ids do
					local sp = Cars.ById[id]
					if sp and (classFilter == "ALL" or sp.Class == classFilter) and ((dealer and Cars.forSale(id)) or owned[id]) then
						table.insert(members, sp)
					end
				end
				if #members == 0 then
					continue
				end
				if not brandShown then
					brandShown = true
					order += 1
					local bl = tonumber(brandLevels[brand.name]) or 1
					label({
						Name = "SeriesHeader",
						Text = brand.name .. (if bl > 1 then "  ·  BRAND LV " .. bl else ""),
						TextSize = 18,
						Font = Enum.Font.GothamBlack,
						TextColor3 = Theme.Accent,
						TextXAlignment = Enum.TextXAlignment.Left,
						Size = UDim2.new(1, 0, 0, 30),
						LayoutOrder = order,
						ZIndex = 62,
						Parent = list,
					})
				end
				-- the series' own heading (left out when the brand has one series named like the brand)
				if #brand.series > 1 or series.Name ~= brand.name then
					order += 1
					label({
						Name = "SeriesHeader",
						Text = "   " .. series.Name,
						TextSize = 13,
						Font = Enum.Font.GothamBlack,
						TextColor3 = Theme.SubText,
						TextXAlignment = Enum.TextXAlignment.Left,
						Size = UDim2.new(1, 0, 0, 22),
						LayoutOrder = order,
						ZIndex = 62,
						Parent = list,
					})
				end
				for _, spec in members do
					order += 1
					local how, need = access(spec.Id)
					local locked = not owned[spec.Id] and how ~= "buy"
					local row: TextButton = new("TextButton", {
						AutoButtonColor = false,
						Text = "",
						Size = UDim2.new(1, 0, 0, 58),
						BackgroundColor3 = Theme.PanelLight,
						BackgroundTransparency = if locked then 0.35 else 0,
						LayoutOrder = order,
						ZIndex = 62,
						Parent = list,
					}, { corner(8), stroke(Theme.Stroke, 1.5, 0) })
					new("Frame", { Size = UDim2.new(0, 4, 1, -16), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = spec.Color, BorderSizePixel = 0, ZIndex = 63, Parent = row }, { corner(2) })
					label({ Text = (if locked then "🔒 " else "") .. spec.Name, TextSize = 17, Font = Enum.Font.GothamBlack, TextColor3 = if locked then Theme.SubText else Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(22, 9), Size = UDim2.new(0.6, 0, 0, 20), ZIndex = 63, Parent = row })
					label({ Text = Cars.ClassLabels[spec.Class] .. "  ·  " .. spec.TopSpeed .. " MPH", TextSize = 12, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(22, 32), Size = UDim2.new(0.6, 0, 0, 16), ZIndex = 63, Parent = row })
					-- (2026-11-03) the class badge on the right, the tag left of it
					local info = if owned[spec.Id] and UI.carInfo then UI.carInfo(spec.Id) else nil
					UI.classBadgeFor(spec.Id, info and info.parts, { Height = 24, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), ZIndex = 63, Parent = row })
					local tag, tagColor
					if owned[spec.Id] then
						tag, tagColor = if info then "LV " .. info.level else "OWNED", Theme.Accent
					elseif how == "market" then
						tag, tagColor = "MARKET", Theme.Warning
					elseif how == "level" then
						tag, tagColor = "LVL " .. need, Theme.SubText
					else
						tag = if spec.Price == 0 then "FREE" else formatCash(spec.Price)
						tagColor = if cash >= spec.Price then Theme.Money else Theme.SubText
					end
					label({
						Text = tag,
						TextSize = 15,
						Font = Enum.Font.GothamBlack,
						TextColor3 = tagColor,
						TextXAlignment = Enum.TextXAlignment.Right,
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -90, 0.5, 0),
						Size = UDim2.new(0.3, 0, 0, 20),
						ZIndex = 63,
						Parent = row,
					})
					row.Activated:Connect(function()
						Audio.click()
						showDetail(spec.Id)
					end)
					rows[spec.Id] = row
				end
			end
		end
	end

	local tabButtons: { [string]: TextButton } = {}
	local function setTab(name: string)
		classFilter = name
		for n, b in tabButtons do
			b.TextColor3 = if n == name then Theme.Background else Theme.SubText
			b.BackgroundColor3 = if n == name then Theme.Accent else Theme.PanelLight
		end
		refreshList()
		if rows[selectedId] then
			showDetail(selectedId)
		end
	end
	local tabNames = { "ALL" }
	for _, c in Cars.Classes do
		table.insert(tabNames, c)
	end
	for _, n in tabNames do
		local text = if n == "ALL" then "ALL" else Cars.ClassLabels[n]
		local b: TextButton = new("TextButton", {
			AutoButtonColor = false,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 32),
			BackgroundColor3 = Theme.PanelLight,
			Font = Enum.Font.GothamBlack,
			Text = text,
			TextSize = 12,
			TextColor3 = Theme.SubText,
			ZIndex = 62,
			Parent = tabs,
		}, { corner(6), new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }) })
		b.Activated:Connect(function()
			Audio.click()
			setTab(n)
		end)
		tabButtons[n] = b
	end

	setTab("ALL")
	showDetail(selectedId)
end

---------------------------------------------------------------------
-- HUD
---------------------------------------------------------------------
function UI.showHud(visible: boolean)
	hud.Visible = visible
	touchVisible()
	if not visible then
		closePanels()
	end
end

function UI.getCash(): number
	return targetCash
end

function UI.setCash(amount: number, instant: boolean?)
	targetCash = amount
	if instant then
		displayedCash = amount
		cashLabel.Text = formatCash(amount)
	end
end

-- mph, speed fraction of top speed (unused), gear ("N", "R", "1".."7"), rpm 0..1 (1 = the car's
-- redline), launch control held, manual gearbox
local manualBox = false
local touchMoving = false -- (since 27 Nov on every device, not only phones: "moving" for the calm HUD)
local pillFade = function(_moving: boolean) end -- (set with the pills, below)

-- (27 Nov, owner: TorqX "look polished", ~15 HUD panels while driving) the calm driving screen: while the car moves
-- only the speedometer, cash, minimap and messages you must act on stay; these HUD parts hide and come back exactly
-- as they were when you stop (or leave the car). Other code may show / hide them meanwhile: that wish is kept for later.
local CALM = { "GoalTracker", "RewardsPill", "DailyCard", "SideButtons" }
local CALM_DEEP = { "Cash2xBadge", "CarStrip" } -- (found anywhere in the HUD)
local calmWant: { [GuiObject]: boolean } = {}
local calmOwn = false
local calmOn = false
local lastSpeedAt = 0
local function calmParts(): { GuiObject }
	local out = {}
	if not hud then
		return out
	end
	for _, n in CALM do
		local g = hud:FindFirstChild(n)
		if g and g:IsA("GuiObject") then
			table.insert(out, g)
		end
	end
	for _, n in CALM_DEEP do
		local g = hud:FindFirstChild(n, true)
		if g and g:IsA("GuiObject") then
			table.insert(out, g)
		end
	end
	-- the keys-list button next to the cash (unnamed TextButton right under the HUD)
	for _, c in hud:GetChildren() do
		if c:IsA("TextButton") and c.Name == "TextButton" then
			table.insert(out, c)
		end
	end
	return out
end
local function setCalm(on: boolean)
	if on == calmOn then
		return
	end
	calmOn = on
	calmOwn = true
	if on then
		for _, g in calmParts() do
			if calmWant[g] == nil then
				calmWant[g] = g.Visible
				g:GetPropertyChangedSignal("Visible"):Connect(function()
					if calmOwn then
						return
					end
					calmWant[g] = g.Visible
					if calmOn and g.Visible then
						calmOwn = true
						g.Visible = false
						calmOwn = false
					end
				end)
			else
				calmWant[g] = g.Visible
			end
			g.Visible = false
		end
	else
		for g, want in calmWant do
			if g.Parent then
				g.Visible = want
			end
		end
	end
	calmOwn = false
end
task.spawn(function()
	-- out of the car (no speed coming in): the full HUD again
	while true do
		task.wait(0.5)
		if calmOn and os.clock() - lastSpeedAt > 0.6 then
			touchMoving = false
			setCalm(false)
			local bars = hud and hud:FindFirstChild("TopBars")
			if bars then
				(bars :: Frame).Visible = not hudLevelOff and not UI.chaseOn
			end
			pillFade(false)
		end
	end
end)

-- (24 Dec) wanted or in the lockup: the level and job bars make room for the stars / the lockup card (client/Police.lua)
UI.chaseOn = false
function UI.setChase(on: boolean)
	if on == UI.chaseOn then
		return
	end
	UI.chaseOn = on
	local bars = hud and hud:FindFirstChild("TopBars")
	if bars then
		(bars :: Frame).Visible = not on and not touchMoving and not hudLevelOff
	end
end

function UI.setSpeed(mph: number, frac: number, gear: string, rpm: number, launch: boolean?, manual: boolean?)
	HudSpeedo.update(mph, gear, rpm, speedKmh, if manual ~= nil then manual else manualBox, launch == true)
	lastSpeedAt = os.clock()
	if touchReadout then
		touchReadout(if speedKmh then mph * 1.609 else mph, frac, gear)
	end
	-- (19 Nov phones, 27 Nov every device) the level and job bars go while you drive (back when you stop), the
	-- GET OUT pill fades and the calm HUD hides the rest, so the road stays clear
	local moving = math.abs(mph) > (if touchMoving then 4 else 8)
	if moving ~= touchMoving then
		touchMoving = moving
		local bars = hud:FindFirstChild("TopBars")
		if bars then
			(bars :: Frame).Visible = not moving and not hudLevelOff and not UI.chaseOn
		end
		pillFade(moving)
		setCalm(moving)
	end
end

-- (26 Nov, TDS study: a diagonal shine sweeps across a reward once) a white band glides over a card or a title.
-- A copy on top (a title already wearing a UIGradient can't take a second one), gone when it has passed
function UI.shine(target: GuiObject, delay: number?, time: number?)
	if GuiService.ReducedMotionEnabled then
		return
	end
	task.delay(delay or 0, function()
		if not target.Parent then
			return
		end
		local o: GuiObject
		local strong = 0.15
		if target:IsA("TextLabel") or target:IsA("TextButton") then
			local t = target :: TextLabel
			o = new("TextLabel", {
				BackgroundTransparency = 1,
				Text = t.Text,
				RichText = t.RichText,
				FontFace = t.FontFace,
				TextSize = t.TextSize,
				TextScaled = t.TextScaled,
				TextWrapped = t.TextWrapped,
				TextXAlignment = t.TextXAlignment,
				TextYAlignment = t.TextYAlignment,
				TextColor3 = WHITE,
				Size = UDim2.fromScale(1, 1),
				ZIndex = t.ZIndex + 1,
				Parent = t,
			})
		else
			strong = 0.6
			o = new("Frame", { BackgroundColor3 = WHITE, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = target.ZIndex + 1, Parent = target })
			local c = target:FindFirstChildOfClass("UICorner")
			if c then
				c:Clone().Parent = o
			end
		end
		local g = new("UIGradient", {
			Rotation = 20,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.4, 1),
				NumberSequenceKeypoint.new(0.5, strong),
				NumberSequenceKeypoint.new(0.6, 1),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Offset = Vector2.new(-1, 0),
			Parent = o,
		})
		local tw = tween(g, time or 0.7, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
		tw.Completed:Connect(function()
			o:Destroy()
		end)
	end)
end

-- (26 Nov) Settings > Level bar / Goals tracker (HUD parts the player can hide; FH5 / Unbound let you)
UI.hudGoalsOff = false -- (GoalsClient reads it)
function UI.setHudPart(part: string, on: boolean)
	if part == "level" then
		hudLevelOff = not on
		local bars = hud and hud:FindFirstChild("TopBars")
		if bars then
			(bars :: Frame).Visible = on and not touchMoving and not UI.chaseOn
		end
	elseif part == "goals" then
		UI.hudGoalsOff = not on
	end
end

-- (26 Nov) on a phone the level / job bars hide while you drive: the guide pill takes the top edge then
function UI.topBarsHidden(): boolean
	local bars = hud and hud:FindFirstChild("TopBars")
	return bars ~= nil and not (bars :: Frame).Visible
end

-- the car's own rev scale (CarStats.redline, x1000 rpm), when a car is attached
function UI.setSpeedoCar(redline: number, electric: boolean)
	HudSpeedo.setCar(redline, electric)
end

-- Settings > Speedometer: "Analogue" | "Digital" (instant, even while driving)
function UI.setSpeedoStyle(style: string)
	HudSpeedo.setStyle(style)
end

-- Settings: "mph" | "kmh" on the HUD speedometer and the settings button
function UI.setUnits(units: string)
	speedKmh = units == "kmh"
	if unitsToggle then
		unitsToggle.Text = if speedKmh then "KM/H" else "MPH"
	end
end

function UI.setGearboxLabel(mode: string)
	if gearboxToggle then
		gearboxToggle.Text = if mode == "Manual" then "MANUAL" else "AUTO"
	end
	manualBox = mode == "Manual"
end

-- the new models' headlight button (phones) and its mode: nil hides it
function UI.setTowing(on: boolean)
	if towLamp then
		towLamp.Visible = on
	end
end

-- (2026-11-07) cruise control: the set speed (mph), nil when it's off. The phone's buttons show with it
UI.onCruise = nil :: (() -> ())?
UI.onCruiseStep = nil :: ((number) -> ())?
function UI.setCruise(mph: number?, kmh: boolean?)
	if cruiseLamp then
		cruiseLamp.Visible = mph ~= nil
		if mph then
			cruiseLamp.Text = "CRUISE " .. math.floor((if kmh then mph * 1.609 else mph) + 0.5)
		end
	end
	if UI.showCruiseSteps then
		UI.showCruiseSteps(mph ~= nil)
	end
end

-- the check engine light: 0 off, 1 steady, 2 flashing
local checkState = 0
function UI.setCheckEngine(level: number)
	checkState = level
	if checkLamp then
		checkLamp.Visible = level > 0
	end
end
task.spawn(function()
	while true do
		task.wait(0.35)
		if checkLamp and checkState == 2 then
			checkLamp.Visible = not checkLamp.Visible
		end
	end
end)

-- the fuel gauge: 0..1, nil hides it
function UI.setFuel(share: number?, electric: boolean?)
	if not fuelBack then
		return
	end
;
	(fuelBack :: Frame).Visible = share ~= nil
	if touchFuel then
		touchFuel.Visible = share ~= nil
		touchFuel.Size = UDim2.new(math.clamp(share or 0, 0, 1), -16 * math.clamp(share or 0, 0, 1), 0, 2)
		touchFuel.BackgroundColor3 = if share and share <= Config.Fuel.Low then Theme.Warning else Color3.fromRGB(70, 230, 110)
	end
	if not share then
		if lowFuelLamp then
			lowFuelLamp.Visible = false
		end
		return
	end
	local low = share <= Config.Fuel.Low;
	(fuelFill :: Frame).Size = UDim2.fromScale(math.clamp(share, 0, 1), 1);
	(fuelFill :: Frame).BackgroundColor3 = if low then Theme.Warning else Color3.fromRGB(70, 230, 110);
	(fuelText :: TextLabel).Text = if electric then "BATT" else "FUEL"
	if lowFuelLamp then
		lowFuelLamp.Visible = low
		lowFuelLamp.Text = if electric then "LOW BATTERY" else "LOW FUEL"
	end
end

function UI.setLampMode(mode: string?)
	if lampButton then
		-- (19 Nov: a tile in the phone's car menu, always there; L's plain on / off without a mode)
		if lampMark then
			lampMark.Text = if mode == "auto" then "A" elseif mode == "low" then "L" elseif mode == "high" then "H" else ""
		end
		local stroke = lampButton:FindFirstChildWhichIsA("UIStroke")
		if stroke then
			stroke.Color = if mode == "high" then BEAM_BLUE elseif mode == "off" then Theme.Danger else Color3.fromRGB(70, 230, 110)
		end
	end
end

-- the car's warning lights: { ignition, engine, manual, park, tc, lights, blinker }
function UI.setIndicators(t: { [string]: any })
	if not engineLamp then
		return
	end
	engineLamp.Visible = t.ignition == true and t.engine ~= true
	parkLamp.Visible = t.park == true
	tcLamp:SetAttribute("Off", t.tc == false)
	tcLamp.Text = "TC OFF"
	tcLamp.Visible = t.tc == false
	lightsLamp.Visible = t.lights == true and t.ignition == true
	lightsLamp.TextColor3 = if t.beam == "high" then BEAM_BLUE else Color3.fromRGB(70, 230, 110)
	UI.setGearboxLabel(if t.manual then "Manual" else "Auto")
end

-- (2026-11-08) traction / stability control working: the TC lamp flashes "TC" (it stays "TC OFF" when it's off)
function UI.setTcWorking(on: boolean)
	if not tcLamp or tcLamp:GetAttribute("Off") then
		return
	end
	if on then
		tcLamp.Text = "TC"
		tcLamp.Visible = (os.clock() % 0.24) < 0.12
	elseif (tcLamp:GetAttribute("En") or tcLamp.Text) == "TC" then
		tcLamp.Text = "TC OFF"
		tcLamp.Visible = false
	end
end

function UI.setBlink(left: boolean, right: boolean)
	if blinkL then
		blinkL.Visible = left
		blinkR.Visible = right
	end
end

-- on foot: the speedometer and the pedals go away (the rest of the HUD stays)
local speedoOnFoot, speedoInterior = false, false
local function speedoVisible()
	local speedo = hud and hud:FindFirstChild("Speedometer")
	if speedo and speedo:IsA("GuiObject") then
		-- (19 Nov) phones: no dial over the road, the speed box over BRAKE shows the speed
		speedo.Visible = not speedoOnFoot and not speedoInterior and not UI.isTouch
	end
end
function UI.setOnFoot(onFoot: boolean)
	speedoOnFoot = onFoot
	speedoVisible()
	-- (2026-11-04) the pedals go too: on foot they sat on the walking thumb and Roblox's jump button
	touchOnFoot = onFoot
	touchVisible()
	if UI.isTouch and dailyCardFrame and not dailyCardClosed then
		dailyCardFrame.Visible = onFoot
	end
end

-- the context action pill (bottom right): "[Y] GET OUT", "[Y] GET IN", "[E] ROB THE VAULT" ...
-- clicking or tapping it does the same as the key (UI.onAction)
UI.onAction = nil :: (() -> ())?
UI.onTowAction = nil :: (() -> ())? -- (2026-11-07) the trailer's own pill, above that one
UI.showCruiseSteps = nil :: ((boolean) -> ())?
UI.onDoors = nil :: (() -> ())? -- (2026-11-08) the phone's DOORS button (client/CarDoors)
UI.onShift = nil :: ((number) -> ())? -- (2026-11-08) the phone's shift paddles (client/Driving): +1 up, -1 down
UI.showShiftPaddles = function(_on: boolean) end -- (set when the touch controls are built)
UI.showDoorsButton = nil :: ((boolean) -> ())?
type Pill = { b: TextButton, key: TextLabel, text: TextLabel }
local actionPill: Pill? = nil
pillFade = function(moving: boolean)
	if actionPill then
		actionPill.b.BackgroundTransparency = if moving then 0.6 else 0.15
		actionPill.text.TextTransparency = if moving then 0.5 else 0
	end
end
local towPill: Pill? = nil
local function makePill(name: string, liftY: number, leftX: number, tap: () -> ()): Pill
	do
		local b: TextButton = new("TextButton", {
			Name = name,
			AutoButtonColor = false,
			Text = "",
			AnchorPoint = if UI.isTouch then Vector2.new(0.5, 1) else Vector2.new(1, 1),
			-- (19 Nov) phones: bottom middle over CAM / LIGHTS / RADIO / ••• (buildTouchControls), the
			-- trailer's pill above it
			-- (owner, 2026-11-03: "move the Get out button, it's in the way") a slim pill on the right,
			-- above the speedometer and its warning lights, under the minimap's cards; on phones above
			-- the steering buttons on the right, clear of the speedometer in the middle. (2026-11-04) PC:
			-- 28 higher, over the car strip (class badge + car level) that sits above the analogue dial
			Position = if UI.isTouch then UDim2.new(0.5, 0, 0, 40 - liftY) else UDim2.new(1, -24, 1, -24 - 224 - 34 - 28 - liftY),
			Size = UDim2.fromOffset(if UI.isTouch then 150 else 168, if UI.isTouch then 40 else 40),
			BackgroundColor3 = Theme.Panel,
			BackgroundTransparency = 0.15,
			Visible = false,
			ZIndex = 8,
			Parent = if UI.isTouch and touchPillParent then touchPillParent else gui,
		}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }), stroke(Theme.Stroke, 1.2, 0.2) })
		local kh = if UI.isTouch then 26 else 28
		local keyLabel = label({
			Text = "F",
			TextSize = 16,
			Font = Enum.Font.GothamBlack,
			TextColor3 = Theme.Panel,
			BackgroundColor3 = Theme.Accent,
			BackgroundTransparency = 0,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 6, 0.5, 0),
			Size = UDim2.fromOffset(kh, kh),
			ZIndex = 9,
			Parent = b,
		})
		corner(8).Parent = keyLabel
		local textLabel = label({
			Text = "",
			TextSize = if UI.isTouch then 13 else 14,
			Font = Enum.Font.GothamBlack,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(kh + 14, 0),
			Size = UDim2.new(1, -(kh + 18), 1, 0),
			ZIndex = 9,
			Parent = b,
		})
		b.Activated:Connect(function()
			Audio.click()
			tap()
		end)
		return { b = b, key = keyLabel, text = textLabel }
	end
end

local function showPill(pill: Pill, text: string?, key: string?)
	if not text then
		pill.b.Visible = false
		return
	end
	pill.b.Visible = true
	pill.text.Text = text
	pill.key.Text = if UI.isTouch then "▶" else (key or "F")
end

function UI.setAction(text: string?, key: string?)
	if not gui then
		return
	end
	if not actionPill then
		actionPill = makePill("ActionPill", 0, 0, function()
			if UI.onAction then
				UI.onAction()
			end
		end)
	end
	showPill(actionPill :: Pill, text, key)
end

function UI.setTowAction(text: string?, key: string?)
	if not gui then
		return
	end
	if not towPill then
		-- (on a phone beside the other one: above it is the minimap)
		towPill = makePill("TowPill", 46, 140, function()
			if UI.onTowAction then
				UI.onTowAction()
			end
		end)
	end
	showPill(towPill :: Pill, text, key)
end

-- speed lines: thin streaks rushing in from the screen edges at speed (0 = off .. 1 = flat out)
local speedRng = Random.new()
-- (owner, 2026-11-03: "realistic wind blur, not cartoon lines") the hard white lines are gone: a
-- few soft, see-through streaks at the outer edge only, each fading in and out as it drifts outward
-- (no flicker), feathered at both ends and along its width
type Streak = { f: Frame, a: number, r: number, len: number }
local streaks: { Streak } = {}
local lastStreak = os.clock()
function UI.setSpeedLines(k: number)
	if not gui then
		return
	end
	if UI.isTouch then
		k *= 0.4 -- (19 Nov) a phone's small screen: a hint of speed, not streaks over the road
	end
	if #streaks == 0 then
		if k <= 0 then
			return
		end
		local holder = new("Frame", { Name = "SpeedLines", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 0, Parent = gui })
		for i = 1, 12 do
			local f = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(235, 240, 248),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				Parent = holder,
			})
			-- feathered: clear at both ends, faint in the middle
			new("UIGradient", {
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1) }),
				Parent = f,
			})
			new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
			streaks[i] = { f = f, a = speedRng:NextNumber(0, math.pi * 2), r = speedRng:NextNumber(0.8, 1.05), len = speedRng:NextNumber(0.08, 0.16) }
		end
	end
	local now = os.clock()
	local dt = math.min(now - lastStreak, 0.1)
	lastStreak = now
	for _, st in streaks do
		local f = st.f
		if k <= 0.01 then
			f.BackgroundTransparency = 1
			continue
		end
		st.r += dt * (0.5 + 0.9 * k)
		if st.r > 1.08 then
			st.r = 0.8
			st.a = speedRng:NextNumber(0, math.pi * 2)
			st.len = speedRng:NextNumber(0.08, 0.16)
		end
		local life = math.clamp((st.r - 0.8) / 0.28, 0, 1)
		local dx, dy = math.cos(st.a), math.sin(st.a)
		f.Position = UDim2.fromScale(0.5 + dx * st.r * 0.62, 0.5 + dy * st.r * 0.62)
		f.Size = UDim2.new(st.len * (0.5 + k * 0.5) * 0.62, 0, 0, 3)
		f.Rotation = math.deg(st.a)
		f.BackgroundTransparency = 1 - k * 0.22 * math.sin(life * math.pi)
	end
end

-- Settings > Camera: show the saved values (no callback)
function UI.setCamFx(fx: { shake: number, head: number, blur: boolean, fov: number })
	camFx = table.clone(fx)
	refreshCamFx()
end

function UI.setCameraLabel(mode: string)
	camToggle.Text = string.upper(mode)
	-- (the in-car view keeps the car's own working cluster: no HUD speedometer over it)
	speedoInterior = mode == "Interior"
	speedoVisible()
end

function UI.toggleControls(show: boolean?)
	local panel = controlsPanel
	if not panel then
		return
	end
	local visible = if show == nil then not panel.Visible else show
	panel.Visible = visible
	if controlsArrow then
		controlsArrow.Text = if visible then "▼" else "▲"
	end
end

-- Level + XP bar. `gained` (optional) flashes "+N XP" next to the bar.
local xpToken = 0
-- the level, XP and XP needed shown in the HUD (the dealer menu's level box reads it)
function UI.getProgress(): (number, number, number)
	return progress.level, progress.xp, progress.need
end

function UI.setProgress(level: number, xp: number, need: number, gained: number?)
	local levelChanged = level ~= progress.level
	progress.level = level
	progress.xp = xp
	progress.need = math.max(1, need)
	levelLabel.Text = "LEVEL " .. level
	levelBadge.Text = tostring(level)
	xpText.Text = string.format("%d / %d XP", math.floor(xp), math.floor(progress.need))
	local frac = math.clamp(xp / progress.need, 0, 1)
	xpToken += 1
	local my = xpToken
	if levelChanged then
		-- fill up, then restart from empty for the new level
		tween(xpFill, 0.25, { Size = UDim2.fromScale(1, 1) })
		task.delay(0.3, function()
			if my == xpToken then
				xpFill.Size = UDim2.fromScale(0, 1)
				tween(xpFill, 0.4, { Size = UDim2.fromScale(frac, 1) })
			end
		end)
		refreshDaily(true) -- the gift grows with level
	else
		tween(xpFill, 0.3, { Size = UDim2.fromScale(frac, 1) })
	end
	if gained and gained > 0 then
		xpGain.Text = "+" .. gained .. " XP"
		xpGain.TextTransparency = 0
		xpGain.TextStrokeTransparency = 0.5
		xpGain.Position = UDim2.new(1, 10, 0, 22)
		tween(xpGain, 0.25, { Position = UDim2.new(1, 10, 0, 15) }, Enum.EasingStyle.Back)
		task.delay(0.9, function()
			if my == xpToken then
				tween(xpGain, 0.5, { TextTransparency = 1, TextStrokeTransparency = 1 })
			end
		end)
	end
end

function UI.getLevel(): number
	return progress.level
end

-- Big "LEVEL UP" banner (shown over everything, even the garage)
local levelUpFrame: Frame? = nil
function UI.levelUp(level: number, reward: number)
	if levelUpFrame then
		levelUpFrame:Destroy()
	end
	local f = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 212),
		Size = UDim2.fromOffset(520, 150),
		BackgroundTransparency = 1,
		ZIndex = 70, -- above the garage too
		Parent = gui,
	})
	levelUpFrame = f
	local scale = new("UIScale", { Scale = 0.4, Parent = f })
	local title = label({ Text = "LEVEL UP!", TextSize = 64, Font = Enum.Font.GothamBlack, Size = UDim2.new(1, 0, 0, 70), ZIndex = 71, Parent = f })
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, WHITE),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(255, 222, 140)),
			ColorSequenceKeypoint.new(1, Theme.Accent2),
		}),
		Parent = title,
	})
	local glow = new("UIStroke", { Color = Color3.fromRGB(30, 20, 0), Thickness = 3, Transparency = 0.1, Parent = title })
	local sub = label({ Text = "Level " .. level, TextSize = 26, Font = Enum.Font.GothamBlack, TextColor3 = Theme.Text, Position = UDim2.fromOffset(0, 72), Size = UDim2.new(1, 0, 0, 30), ZIndex = 71, Parent = f })
	local subStroke = new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 2, Transparency = 0.4, Parent = sub })
	local cash = label({ Text = if reward > 0 then "+" .. formatCash(reward) else "", TextSize = 24, Font = Enum.Font.GothamBlack, TextColor3 = Theme.Money, Position = UDim2.fromOffset(0, 104), Size = UDim2.new(1, 0, 0, 28), ZIndex = 71, Parent = f })
	local cashStroke = new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 2, Transparency = 0.4, Parent = cash })
	tween(scale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
	UI.shine(title, 0.35, 0.8)
	UI.flash(Theme.Accent2)
	Audio.ui("LevelUp") -- (26 Nov: the night-drive stinger; the music steps back under it)
	UI.toast("Level " .. level .. " reached!" .. (if reward > 0 then "  +" .. formatCash(reward) else ""), Theme.Accent2)
	task.delay(2.6, function()
		if levelUpFrame ~= f then
			return
		end
		tween(scale, 0.5, { Scale = 1.15 })
		for _, l in { title, sub, cash } do
			tween(l, 0.5, { TextTransparency = 1 })
		end
		for _, st in { glow, subStroke, cashStroke } do
			tween(st, 0.5, { Transparency = 1 })
		end
		task.delay(0.55, function()
			f:Destroy()
			if levelUpFrame == f then
				levelUpFrame = nil
			end
		end)
	end)
end

-- the daily streak: the day you'd claim next, its reward ("$12,000" / "FREE CAR"), seconds until then
function UI.setStreak(day: number, reward: string, readyIn: number)
	streak.day = day
	streak.reward = reward
	UI.setDaily(readyIn)
end

-- seconds until the next daily gift (0 = ready now)
function UI.setDaily(readyIn: number)
	daily.known = true
	daily.readyAt = os.clock() + math.max(0, readyIn)
	refreshDaily(true)
end

local comboExpire = 0
function UI.setCombo(combo: number)
	if combo <= 0 then
		comboFrame.Visible = false
		comboExpire = 0
		return
	end
	comboFrame.Visible = true
	comboLabel.Text = "x" .. combo .. " COMBO"
	comboExpire = os.clock() + Config.Economy.ComboWindow
	comboLabel.TextSize = 36
	tween(comboLabel, 0.25, { TextSize = 28 }, Enum.EasingStyle.Back)
end

Frame.Connect(function()
	if comboFrame and comboFrame.Visible then
		local left = comboExpire - os.clock()
		if left <= 0 then
			comboFrame.Visible = false
		else
			comboBar.Size = UDim2.fromScale(left / Config.Economy.ComboWindow, 1)
		end
	end
end)

-- (2026-11-06) several at once (a race, a level, a goal) landed on top of each other: now they wait
-- their turn
local POPUP_GAP = 0.55
local popupFree = 0
local showPopup: (string, number, Color3) -> ()
function UI.popup(text: string, amount: number, color: Color3)
	local now = os.clock()
	local wait = popupFree - now
	popupFree = math.max(now, popupFree) + POPUP_GAP
	if wait > 0 then
		task.delay(wait, showPopup, text, amount, color)
	else
		showPopup(text, amount, color)
	end
end

showPopup = function(text: string, amount: number, color: Color3)
	local holder = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.6), Size = UDim2.fromOffset(500, 70), Parent = popupHolder })
	local main = label({ Text = text, TextSize = 34, Font = Enum.Font.GothamBlack, TextColor3 = color, Size = UDim2.new(1, 0, 0, 40), Parent = holder })
	new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 2, Transparency = 0.4, Parent = main })
	local money = label({ Text = if amount > 0 then "+" .. formatCash(amount) else "", TextSize = 24, Font = Enum.Font.GothamBlack, TextColor3 = Theme.Money, Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 28), Parent = holder })
	money.Visible = amount > 0 -- (a popup with nothing paid: just the words)
	-- (26 Nov) money in: the coin sound. Only money-coloured popups (pay, delivery, heist, paycheck): cut-ups are
	-- coloured by kind and already have Audio.cutUp
	if amount > 0 and color == Theme.Money then
		Audio.ui("Cash")
		UI.shine(money, 0.12, 0.5)
	end
	new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 2, Transparency = 0.4, Parent = money })
	main.TextSize = 50
	tween(main, 0.25, { TextSize = 34 }, Enum.EasingStyle.Back)
	tween(holder, 1.4, { Position = UDim2.fromScale(0.5, 0.1) }, Enum.EasingStyle.Quad)
	task.delay(0.8, function()
		tween(main, 0.6, { TextTransparency = 1 })
		tween(money, 0.6, { TextTransparency = 1 })
	end)
	task.delay(1.5, function()
		holder:Destroy()
	end)
end

-- (24 Nov) a popup or a toast is on screen: the new-player guide's hint waits (never stacked)
function UI.messageShowing(): boolean
	return (popupHolder ~= nil and #popupHolder:GetChildren() > 0) or (toast ~= nil and toast.Visible and toast.TextTransparency < 0.5)
end

-- the UI kit for other screens (housing): the same buttons, labels, corners and strokes as here
UI.kit = {
	classBadge = classBadge,
	new = new,
	label = label,
	button = button,
	corner = corner,
	stroke = stroke,
	tween = tween,
	icon = icon,
}
function UI.screen(): ScreenGui
	return gui
end

return UI
