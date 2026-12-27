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
local Shop = require(Shared:WaitForChild("Shop"))
local Frame = require(script.Parent:WaitForChild("Frame")) -- (2026-11-20) per-frame logic also runs with no render frames
local Cars = require(Shared:WaitForChild("Cars"))
local CarStats = require(Shared:WaitForChild("CarStats"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local GuiService = game:GetService("GuiService")
local HudSpeedo = require(script.Parent:WaitForChild("HudSpeedo"))
local Pack = require(script.Parent:WaitForChild("PackKit")) -- (24 Dec) the Myanmar City look: outlines, tiles, slants
local UIStyle = require(script.Parent:WaitForChild("UIStyle"))
local RewardFx = require(script.Parent:WaitForChild("RewardFx")) -- (24 Dec) money jumps up at your car when it is paid

local Theme = Config.Theme
local player = Players.LocalPlayer
-- (26 Dec, vault "Colour that guides the eye": one thing to find in every picture) pedals = how much fainter the glow of GAS and
-- BRAKE is while you drive (0 = never); word = the big DELIVERED and its sum, the goal light's green (nil = the money's pale
-- green); chase = the red numbers on the tiles wait until a chase is over
local EYE = { pedals = 0.6, word = Color3.fromRGB(61, 255, 143) :: Color3?, chase = true }

local UI = {}
UI.touch = { throttle = 0, brake = 0, steer = 0, handbrake = false, launch = false, launchGo = nil :: number? }
UI.onLampPress = nil :: (() -> ())? -- the phone's headlight button (Driving sets these)
UI.onLampRelease = nil :: (() -> ())?
-- (Studio: workspace attribute PreviewPhone draws the phone layout at PC size, for screenshots with
-- tools/mobile/phone_preview.luau)
UI.isTouch = (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
	or (RunService:IsStudio() and workspace:GetAttribute("PreviewPhone") == true)

-- Callbacks assigned by Main
UI.dropAt = nil :: Vector3? -- (26 Dec) the drop-off your bag goes to, the nearer of the two (client/BankClient sets it)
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
UI.onLeaderboard = nil :: (() -> ())? -- (24 Dec) the main menu's leaderboard (the J key; Main.client)
UI.onPhotoButton = nil :: (() -> ())? -- photo mode (PhotoMode)
UI.onPlatesButton = nil :: (() -> ())? -- (19 Nov) the NUMBER PLATES screen (PlateClient)
UI.onMenuButton = nil :: (() -> ())? -- the main menu (MainMenu; the MENU button replaced SETTINGS, 2026-11-02)
UI.onCashPlus = nil :: ((string?) -> ())? -- the main menu's STORE; "CASH": its cash page (the "+" beside the money)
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
	local own: { [string]: any } = {}
	for k, v in p do
		if k ~= "Height" then
			own[k] = v
		end
	end
	local f, setBadge = Pack.classBadge(h, own)
	local function set(l: string, n: number)
		setBadge(l, n, Config.CarClasses.Colors[l] or Theme.Accent)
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
	local b: TextButton = new("TextButton", base)
	Pack.skin(b, color) -- (24 Dec: the kit's picture, its colour by what it is for)
	b.Activated:Connect(Audio.click)
	return b
end

---------------------------------------------------------------------
-- Root
---------------------------------------------------------------------
local gui: ScreenGui
local hud: Frame
local overlay: Frame
local cashLabel: TextLabel
local comboLabel: TextLabel
local popupHolder: Frame
local toast: TextLabel
local levelLabel: TextLabel
local xpFill: Frame
local xpGain: TextLabel
local camToggle: TextButton
local musicToggle: TextButton
local unitsToggle: TextButton
local gearboxToggle: TextButton
local speedKmh = false
-- warning lights under the speedometer
local LAMP_GREEN = Color3.fromRGB(104, 200, 120)
local blinkL: any
local blinkR: any
local engineLamp: TextLabel
local parkLamp: TextLabel
local tcLamp: TextLabel
local lightsLamp: TextLabel
local towLamp: TextLabel? = nil
local cruiseLamp: TextLabel? = nil
local checkLamp: TextLabel? = nil
local fuelFill: Frame? = nil
local fuelBack: Frame? = nil
local fuelIcon: any = nil
local lampButton: any = nil
local lampMark: TextLabel? = nil
-- (26 Nov) declared here: the touch controls (built above its body) draw their small buttons with it
local icon: (kind: string, parent: Instance, size: number, color: Color3?) -> Frame
local BEAM_BLUE = Color3.fromRGB(96, 156, 226)
local settingsPanel: Frame
local camFxPanel: Frame
local camFx = { shake = 1, head = 1, blur = true, fov = Config.Camera.Immersive.Fov }
local refreshCamFx: () -> () = function() end
local controlsPanel: Frame? = nil
local dailyCardFrame: any = nil
local dailyCardClosed = false
local dailyCardSub: TextLabel
-- (24 Dec) the red numbers on the four tiles. UI.setBadge("Jobs", 1), 0 hides it; UI.setReady("rewards", n) = how much of
-- one kind there is to claim: Menu shows the sum (MainMenu reads UI.ready for its own numbers)
local badges: { [string]: (any) -> () } = {}
UI.ready = { daily = 0, rewards = 0 } :: { [string]: number }
UI.badgeNow = {} :: { [string]: any } -- (what each tile shows now: the main menu's bars show the same)
function UI.setBadge(tile: string, n: any)
	UI.badgeNow[tile] = n
	if badges[tile] then
		-- (25 Dec: no "7 new things" for a beginner; 26 Dec: in a chase red is the police)
		badges[tile](if (UI.isRookie and UI.isRookie()) or (EYE.chase and UI.chaseOn) then 0 else n)
	end
end
function UI.setReady(kind: string, n: number)
	UI.ready[kind] = n
	local sum = 0
	for _, v in UI.ready do
		sum += v
	end
	UI.setBadge("Menu", sum)
end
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

local toastToken = 0
local toastAt: any = nil -- the frame round it
local toastPlate: any = nil
local TOAST_Y = 0 -- its place from the top (drawing px)
local function plateSize()
	-- only as wide as its words (both are measured on the screen, so no scale matters)
	local room, words = toast.AbsoluteSize, toast.TextBounds
	if room.X > 0 and room.Y > 0 then
		local by = if UI.isTouch then 14 else 26
		toastPlate.Size = UDim2.new(math.min(1, words.X / room.X), by * 2, math.min(1, words.Y / room.Y), by)
	end
end
function UI.toast(text: string, color: Color3?)
	if UI.firstDrive then
		return -- (25 Dec: no news over a new player's first drive)
	end
	toastToken += 1
	local my = toastToken
	toast.Text = text
	toast.TextColor3 = color or Theme.Text
	-- (24 Dec) over an open window: a small panel on the window's title bar, so it never lies on what the player is doing
	local over = UI.modalOpen or Pack.isUp()
	local head = if over then Pack.headAt() else nil
	toastPlate.Visible = over
	toastPlate.ImageTransparency = 0
	toast.TextYAlignment = if over then Enum.TextYAlignment.Center else Enum.TextYAlignment.Top
	local z = toastAt.Size
	if head then
		local around = toastAt.Parent
		local k = around:FindFirstChildOfClass("UIScale")
		local at = (Pack.at(toastAt, head) - around.AbsolutePosition) / (if k then k.Scale else 1)
		toastAt.Position = UDim2.fromOffset(at.X, at.Y - z.Y.Offset * Pack.scaleNow() / 2)
	else
		toastAt.Position = UDim2.new(0.5, 0, 0, TOAST_Y * Pack.scaleNow())
	end
	-- (under the LOOT card while one is up)
	toast.Position = UDim2.fromOffset(0, if over or not Players.LocalPlayer:GetAttribute("Loot") then 0 elseif UI.isTouch then 36 else 48)
	toast.Visible = true
	toast.TextTransparency = 0
	plateSize()
	Pack.hop(toast, 0.9)
	local edge: any = toast:FindFirstChildOfClass("UIStroke")
	edge.Transparency = 0
	-- (24 Dec, kid check: long ones were gone before a 9-year-old had read them)
	task.delay(math.clamp((utf8.len(text) or 30) / 12, 2.2, 5), function()
		if my == toastToken then
			tween(toast, 0.4, { TextTransparency = 1 })
			tween(toastPlate, 0.4, { ImageTransparency = 1 })
			tween(edge, 0.3, { Transparency = 1 })
		end
	end)
end

---------------------------------------------------------------------
-- Touch controls
---------------------------------------------------------------------
local touchHolder: Frame? = nil
local touchPillParent: Frame? = nil
local touchOnFoot = true
UI.onCarKey = nil :: ((Enum.KeyCode) -> ())? -- a driving key from the phone's buttons (Driving sets it)
UI.onNitroTouch = nil :: ((boolean) -> ())? -- the N2O button held / let go (Driving sets it)
UI.showNitroButton = function(_on: boolean) end
UI.showLaunchButton = function(_on: boolean) end -- (set when the touch controls are built)
-- (27 Dec, owner: "most of the mobile players play pubg") a phone on foot, places as in PUBG Mobile (vault "2026-12-27 Phone controls -
-- like PUBG.md"): the main button's middle, drawing px from the safe corner at the bottom right (PUNCH and FIRE share it), its size
UI.MAIN = { x = 118, y = 78, size = 80 }
UI.footPad = nil :: any -- everything of ours on foot, over the whole safe area (client/Sprint, GunsClient)
UI.setSprintButton = function(_show: boolean, _on: boolean) end -- (client/Sprint: may he walk now. The main button comes and goes with it)
UI.footAction = nil :: ((string?) -> ())? -- GET IN / RIDE / GET OUT by the thumb (setAction)
UI.runSpot = nil :: ((Vector2) -> (Vector2, number))? -- (client/Sprint) where the run lock stands for a thumb that came down here
UI.runMark = function(_at: Vector2?, _lit: boolean?) end
UI.closeCarMenu = function() end
-- (the dial: away on foot, in a PC's cockpit view, and behind the car menu on a narrow phone)
local speedoOnFoot, speedoInterior, speedoAside = false, false, false
local speedoVisible: () -> ()
-- (19 Nov, owner: "the driving buttons are so messy and cant see anything while driving ... some
-- important buttons in mobile driving are missing"; his reference: Driving Empire, where 80% play on
-- phones) the middle of the screen stays clear for the car and the road. Drawn for a 375-high phone,
-- scaled up on tablets, inside the notch and Roblox's top bar (ScreenInsets):
--   bottom left:   ◀ ▶ steering (where Roblox's thumbstick sits on foot)
--   bottom right:  GAS as a tall green pedal, BRAKE as a red one, the dial (HudSpeedo) left of them, DRIFT
--                  (handbrake) over GAS, N2O with its bottle over BRAKE, ▼ ▲ paddles over the dial in sequential
--   bottom middle: the GET OUT / GET IN button (faded while moving) over camera, lights, radio and •••, the
--                  car menu with every other driving key (signals, first person, gearbox, park brake,
--                  TC, cruise, engine, reset, photo, doors, put the car away)
-- (24 Dec, owner: the approved drawing) black outlines, square tiles, drawn for a 390-high phone (Pack.scaled).
-- Roblox's own thumbstick and jump button are off in a car (touchVisible).

-- (27 Dec) the on-foot buttons are round, as the map is: its ring (our own picture), the tiles' colours and light. `b` is an empty
-- ImageButton; the finger has its whole square. Returns its face: paint(kind), press(down), show(on)
local ROUND: { [string]: { Color3 } } = {
	tile = { Color3.fromRGB(64, 77, 101), Color3.fromRGB(41, 51, 69), Color3.fromRGB(20, 25, 36) },
	red = { Color3.fromRGB(247, 88, 79), Color3.fromRGB(221, 41, 41), Color3.fromRGB(150, 20, 24) },
	pick = { Color3.fromRGB(82, 171, 253), Color3.fromRGB(35, 121, 235), Color3.fromRGB(18, 73, 165) },
}
function UI.round(b: any, kind: string): any
	local glow = Pack.piece("shadow", nil, { Name = "Glow", ImageColor3 = Color3.fromRGB(96, 178, 255), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.5, 1.5), Visible = false, ZIndex = 0, Parent = b })
	local disc = new("Frame", { Name = "Disc", BackgroundColor3 = WHITE, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = b })
	new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = disc })
	local fade = new("UIGradient", { Rotation = 90, Parent = disc })
	local light = Pack.piece("gloss", nil, { Name = "Light", Size = UDim2.fromScale(1, 1), Parent = disc })
	new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = light })
	Pack.piece("rim", nil, { Name = "Rim", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 3, 1, 3), Parent = disc })
	local face = {}
	local now = ""
	function face.paint(name: string)
		if name ~= now then
			now = name
			local c = ROUND[name]
			fade.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, c[1]), ColorSequenceKeypoint.new(0.5, c[2]), ColorSequenceKeypoint.new(1, c[3]) })
			light.ImageTransparency = if name == "tile" then 0.62 else 0.3
			glow.Visible = name == "pick"
		end
	end
	function face.press(down: boolean)
		disc.BackgroundColor3 = if down then Color3.fromRGB(150, 150, 150) else WHITE -- (pressed: darker, as the tiles)
	end
	function face.show(on: boolean)
		disc.Visible = on
	end
	face.paint(kind)
	return face
end

-- a finger's drag turns the walking camera: also one that started on PUNCH or FIRE (d = screen px)
function UI.turnCamera(d: Vector2)
	local cam = workspace.CurrentCamera
	if cam.CameraType ~= Enum.CameraType.Custom then
		return
	end
	local focus, look = cam.Focus.Position, cam.CFrame.LookVector
	local yaw = math.atan2(-look.X, -look.Z) - d.X * 0.0075
	local pitch = math.clamp(math.asin(math.clamp(look.Y, -1, 1)) - d.Y * 0.0075, -1.2, 1.2)
	cam.CFrame = CFrame.new(focus) * CFrame.fromEulerAnglesYXZ(pitch, yaw, 0) * CFrame.new(0, 0, (cam.CFrame.Position - focus).Magnitude)
end

-- on foot, as in PUBG Mobile: the main button under the right thumb, jump right over it, reload left under it, GET IN left over it; the
-- weapon bar at the bottom middle is client/GunBar's. The run lock over the stick: client/Sprint
local footOk = true -- (he may walk: no menu, no other camera)
local footVisible = function() end
local function buildFoot(sg: any, pills: any)
	local foot = new("Frame", { Name = "Foot", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = sg })
	UI.footPad = foot
	local function spot(name: string, x: number, y: number, size: number): any
		return Pack.scaled({ Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -x, 1, -y), Size = UDim2.fromOffset(size, size), Parent = foot })
	end
	local main = spot("Holder", UI.MAIN.x, UI.MAIN.y, UI.MAIN.size) -- (client/Punch puts PUNCH in it; FIRE stands in the same place)
	spot("Reload", 189, 31, 50) -- (client/GunsClient)
	footVisible = function()
		foot.Visible = hud.Visible and touchOnFoot and pills.Visible -- (a hand game and the lock card put the pills away)
		main.Visible = footOk
	end
	pills:GetPropertyChangedSignal("Visible"):Connect(function()
		footVisible()
	end)
	UI.setSprintButton = function(show: boolean)
		if show ~= footOk then
			footOk = show
			footVisible()
		end
	end

	-- GET IN, only at a car (words: client/OnFoot)
	local getIn = spot("GetInSpot", 196, 112, 62)
	getIn.Visible = false
	local b = new("ImageButton", { Name = "GetIn", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = getIn })
	local face = UI.round(b, "tile")
	local pic = Pack.icon("cars", 28, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.35), ZIndex = 2, Parent = b })
	local word = Pack.text("", 12, 3.4, { Name = "Word", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.69), Size = UDim2.new(1, 0, 0, 20), ZIndex = 2, Parent = b })
	b.InputBegan:Connect(function()
		face.press(true)
	end)
	b.InputEnded:Connect(function()
		face.press(false)
	end)
	b.Activated:Connect(function()
		Audio.click()
		if UI.onAction then
			UI.onAction()
		end
	end)
	local says: string? = nil
	UI.footAction = function(text: string?)
		if text ~= says then -- (OnFoot asks every frame)
			says = text
			getIn.Visible = text ~= nil
			face.press(false)
			if text then
				word.Text = text
				Pack.setIcon(pic, if text == "GET OUT" then "out" else "cars")
			end
		end
	end

	-- JUMP is Roblox's own button (its rules, its key), in our look and beside the main button. Roblox makes it anew and puts it back
	-- whenever it likes: we follow
	local JUMP = { x = 41, y = 95, size = 62 }
	local function dress(j: any)
		if j.Name ~= "JumpButton" or not j:IsA("ImageButton") or j:FindFirstChild("Disc") then
			return
		end
		local own = UI.round(j, "tile")
		Pack.icon("up", 34, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.47), Size = UDim2.fromScale(0.72, 0.72), ZIndex = 2, Parent = j })
		local function sit()
			local k = Pack.scaleNow()
			local at, size = UDim2.new(1, math.round(-(JUMP.x + JUMP.size / 2) * k), 1, math.round(-(JUMP.y + JUMP.size / 2) * k)), math.round(JUMP.size * k)
			if j.Position ~= at then
				j.Size = UDim2.fromOffset(size, size)
				j.Position = at
			end
			j.ImageTransparency = 1
		end
		sit()
		local links = {
			workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(sit),
			j:GetPropertyChangedSignal("Position"):Connect(sit),
			j:GetPropertyChangedSignal("ImageRectOffset"):Connect(function() -- (Roblox changes its picture while it is pressed)
				own.press(j.ImageRectOffset.X > 100)
			end),
		}
		j.Destroying:Connect(function()
			for _, l in links do
				l:Disconnect()
			end
		end)
	end
	local function look(pad: any)
		if pad.Name == "TouchGui" then
			for _, d in pad:GetDescendants() do
				dress(d)
			end
			pad.DescendantAdded:Connect(function(d: any)
				task.defer(dress, d) -- (named and placed first)
			end)
		end
	end
	for _, pad in player.PlayerGui:GetChildren() do
		look(pad)
	end
	player.PlayerGui.ChildAdded:Connect(look)

	-- the run lock: over the thumb, but under the money and the level (they end 149 down); a thumb that came down too high has it on
	-- their right. Also returns how far up it is, drawing px
	local MARK = 44
	UI.runSpot = function(from: Vector2): (Vector2, number)
		local k = Pack.scaleNow()
		local top = (149 + MARK / 2 + 3) * k
		local up = math.clamp((from.Y - top) / k, 74, 100)
		local y = from.Y - up * k
		return Vector2.new(math.max(from.X, (if y < top - 1 then 168 + MARK / 2 else MARK / 2 + 3) * k), y), up
	end
	local mark: any, markFace: any = nil, nil
	UI.runMark = function(at: Vector2?, lit: boolean?)
		if not at then
			if mark then
				mark.Visible = false
			end
			return
		end
		if not mark then
			mark = Pack.scaled({ Name = "RunLock", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(MARK, MARK), ZIndex = 5, Parent = foot })
			markFace = UI.round(mark, "tile")
			Pack.icon("lock", 24, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), ZIndex = 2, Parent = mark })
		end
		mark.Position = UDim2.fromOffset(at.X, at.Y)
		markFace.paint(if lit then "pick" else "tile")
		mark.Visible = true
	end
end

function UI.buildTouchControls()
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
	local function cluster(parent: Instance, anchor: Vector2, pos: UDim2, w: number, h: number): any
		return Pack.scaled({ AnchorPoint = anchor, Position = pos, Size = UDim2.fromOffset(w, h), Parent = parent })
	end
	local left = cluster(holder, Vector2.new(0, 1), UDim2.new(0, 16, 1, -14), 172, 78)
	local right = cluster(holder, Vector2.new(1, 1), UDim2.new(1, -16, 1, -14), 300, 204)
	-- (the middle shows on foot too: the GET IN button lives there; it sits between the arrows and the dial)
	-- (24 Dec) as far left of the screen's middle as the arrows allow (64 to 120): ••• stood right over the number plate
	local aside = new("Frame", { Name = "Middle", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = sg })
	local function stepAside()
		local k = Pack.scaleNow()
		aside.Position = UDim2.fromOffset(-math.clamp(sg.AbsoluteSize.X / k / 2 - 296, 64, 120) * k, 0)
	end
	stepAside()
	sg:GetPropertyChangedSignal("AbsoluteSize"):Connect(stepAside)
	local middle = cluster(aside, Vector2.new(0.5, 1), UDim2.new(0.5, -7, 1, -8), 176, 92)
	touchPillParent = middle
	-- GET OUT and the tow pill: they step aside while the car menu is open
	local pills = new("Frame", { Name = "Pills", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 8, Parent = middle })
	-- a held button: style = a PackKit tile ("tile", "dark", "red", "green"), nil = only what is drawn on it
	local function touchButton(parent: Instance, text: string, pos: UDim2, size: UDim2, style: string?, onDown: () -> (), onUp: () -> ()): (any, any)
		local b: any = Pack.piece(style or "tile", nil, { Name = text, AnchorPoint = Vector2.new(0, 1), Position = pos, Size = size, Parent = parent }, "ImageButton")
		if not style then
			b.Image = ""
			b.BackgroundTransparency = 1
			b.Mat:Destroy()
		end
		local tall = size.Y.Offset >= 70
		local word = Pack.text(text, if tall then 17 else 13, if tall then 4.5 else 3.6, { Name = "Word", ZIndex = 2, Parent = b })
		-- (2026-11-04) the touch holding this button: it lets go when that touch ends, wherever the
		-- thumb slid to (the button's own InputEnded can miss it, and GAS or the steering stayed on)
		local held: InputObject? = nil
		b.InputBegan:Connect(function(input)
			if not held and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
				held = input
				b.ImageColor3 = Color3.fromRGB(170, 170, 170) -- (pressed: darker)
				onDown()
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if held and (input == held or (input.UserInputType == Enum.UserInputType.MouseButton1 and held.UserInputType == Enum.UserInputType.MouseButton1)) then
				held = nil
				b.ImageColor3 = WHITE
				onUp()
			end
		end)
		-- Studio hook: attribute TestPress true / false = a finger down / up (a test can't make a real touch)
		if RunService:IsStudio() then
			b:GetAttributeChangedSignal("TestPress"):Connect(function()
				if b:GetAttribute("TestPress") then
					onDown()
				else
					onUp()
				end
			end)
		end
		return b, word
	end
	buildFoot(sg, pills)
	-- (24 Dec, owner: "our gui looks super plain") the pedals say what they do: a glow and a line of light at the foot, GAS green,
	-- BRAKE red
	local glows = {}
	local function lit(b: any, color: Color3)
		local e = 3
		local f = new("Frame", { Name = "Lit", BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, e, 1, -e), Size = UDim2.new(1, -2 * e, 0.6, 0), ZIndex = 1, Parent = b })
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.2) }), Parent = f })
		local line = new("Frame", { Name = "Line", BackgroundColor3 = color:Lerp(WHITE, 0.45), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 2), ZIndex = 1, Parent = f })
		table.insert(glows, f)
		table.insert(glows, line)
	end
	UI.quietPedals = function(on: boolean)
		for _, g in glows do
			tween(g, 0.3, { BackgroundTransparency = if on then EYE.pedals else 0 })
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

	local function drawOn(b: any, kind: string, size: number): any
		b.Word.Text = ""
		return Pack.icon(kind, size, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 2, Parent = b })
	end

	-- left: steering
	local steerL, steerR = false, false
	local function updSteer()
		UI.touch.steer = (if steerR then 1 else 0) - (if steerL then 1 else 0)
	end
	local sl = touchButton(left, "SteerLeft", at(0, 0), UDim2.fromOffset(82, 78), "tile", function()
		steerL = true
		updSteer()
	end, function()
		steerL = false
		updSteer()
	end)
	local sr = touchButton(left, "SteerRight", at(90, 0), UDim2.fromOffset(82, 78), "tile", function()
		steerR = true
		updSteer()
	end, function()
		steerR = false
		updSteer()
	end)
	drawOn(sl, "left", 40)
	drawOn(sr, "right", 40)

	-- (27 Dec, owner: "the launch control doesnt even launch") LAUNCH, over the arrows (and over the RACE pill's place), only while the
	-- car stands still: hold it (gas and brake in one), let go = off you go, the other thumb on GAS (Driving's readInput)
	local launchBtn = touchButton(left, "LAUNCH", at(0, 136), UDim2.fromOffset(172, 48), "tile", function()
		UI.touch.launch = true
	end, function()
		UI.touch.launch, UI.touch.launchGo = false, os.clock() + 1.2
	end)
	launchBtn.Visible = false
	local stoodAt: number? = nil
	UI.showLaunchButton = function(on: boolean)
		if not on or UI.firstDrive or UI.newDriver then
			stoodAt = nil
		elseif not stoodAt then
			stoodAt = os.clock()
		end
		-- (after a moment: not at every short stop)
		local show = stoodAt ~= nil and os.clock() - stoodAt > 0.7
		if launchBtn.Visible ~= show then
			launchBtn.Visible = show
		end
	end

	-- right: the pedals, N2O over BRAKE, DRIFT over GAS, the paddles over the dial
	local gas = touchButton(right, "GAS", at(222, 0), UDim2.fromOffset(78, 112), "tile", function()
		UI.touch.throttle = 1
	end, function()
		UI.touch.throttle = 0
	end)
	local brake = touchButton(right, "BRAKE", at(130, 0), UDim2.fromOffset(84, 78), "tile", function()
		UI.touch.brake = 1
	end, function()
		UI.touch.brake = 0
	end)
	lit(gas, Color3.fromRGB(64, 214, 72))
	lit(brake, Color3.fromRGB(240, 58, 52))
	touchButton(right, "DRIFT", at(222, 120), UDim2.fromOffset(78, 48), "tile", function()
		UI.touch.handbrake = true
	end, function()
		UI.touch.handbrake = false
	end)
	local nitroBtn, nitroWord = touchButton(right, "N2O", at(130, 86), UDim2.fromOffset(84, 48), "tile", function()
		if UI.onNitroTouch then
			UI.onNitroTouch(true)
		end
	end, function()
		if UI.onNitroTouch then
			UI.onNitroTouch(false)
		end
	end)
	nitroWord.Size = UDim2.new(1, 0, 1, -12)
	-- the bottle: how much is left (Driving's nitroHud fills it)
	local _, bottle = Pack.bar({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(1, -20, 0, 6), ZIndex = 2, Parent = nitroBtn }, 2)
	bottle.UIGradient.Color = ColorSequence.new(Color3.fromRGB(190, 214, 232), Color3.fromRGB(104, 152, 196))
	bottle.ZIndex = 3
	UI.nitroFill = bottle
	nitroBtn.Visible = false
	UI.showNitroButton = function(on: boolean)
		nitroBtn.Visible = on
	end
	-- (2026-11-08) the manual gearbox on a phone: shift paddles, down and up (shown while it's sequential)
	local shiftDown = touchButton(right, "ShiftDown", at(4, 168), UDim2.fromOffset(54, 46), "tile", function()
		if UI.onShift then
			UI.onShift(-1)
		end
	end, noop)
	local shiftUp = touchButton(right, "ShiftUp", at(64, 168), UDim2.fromOffset(54, 46), "tile", function()
		if UI.onShift then
			UI.onShift(1)
		end
	end, noop)
	drawOn(shiftDown, "down", 26)
	drawOn(shiftUp, "up", 26)
	shiftUp.Visible, shiftDown.Visible = false, false
	UI.showShiftPaddles = function(on: boolean)
		shiftUp.Visible, shiftDown.Visible = on, on
	end

	-- middle: CAM, LIGHTS, RADIO, ••• under the GET OUT pill (makePill puts it here)
	-- (26 Nov, modern-HUD study: touch targets 44 pt+, no text under 18 px over gameplay) drawn icons, not 8-10 px
	-- words: they read the same in Burmese (the LIGHTS word became a long Burmese one that didn't fit)
	-- (24 Dec, the evening) on the same dark tiles as the rest: drawings alone got lost over the car
	local icons = new("Frame", { Name = "Icons", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.fromOffset(180, 46), Parent = middle })
	local function small(kind: string, x: number, onDown: () -> (), onUp: (() -> ())?): any
		local b = touchButton(icons, kind, at(x, 0), UDim2.fromOffset(42, 44), "tile", onDown, onUp or noop)
		drawOn(b, kind, 24)
		return b
	end
	small("camera", 0, function()
		if UI.onCameraButton then
			UI.onCameraButton()
		end
	end)
	-- (2026-11-07) the new models' headlights: tap = next mode, hold = flash (Driving.lampPress / lampRelease)
	lampButton = small("light", 46, key(Enum.KeyCode.L), function()
		if UI.onLampRelease then
			UI.onLampRelease()
		end
	end)
	-- the lamp mode as one letter in the corner (A auto, L low, H high) and as the drawing's colour (setLampMode)
	lampMark = Pack.text("", 12, 3, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -2, 1, -2), Size = UDim2.fromOffset(14, 14), ZIndex = 3, Parent = lampButton })
	small("radio", 92, key(Enum.KeyCode.R))
	local moreBtn = small("dots", 138, noop)
	local shutX = Pack.piece("x", nil, { Name = "Shut", Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 5, Parent = moreBtn }) -- (the windows' red cross, while the menu is open)

	-- the ••• car menu: a panel over the middle, in the side panels' style; ••• (now X) closes it
	-- (24 Dec: a dark tile with the title band; four columns, so it stands left of the dial and never under its warning
	-- lights; the last row fills the whole width, whatever is shown: placeTiles)
	local COLS, TW, TH, GAP, TOP = 4, 59, 46, 5, 24
	local PANEL_W = COLS * TW + (COLS - 1) * GAP + 16
	local panel = Pack.piece("tile", nil, {
		Name = "CarMenu",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(0.5, PANEL_W / 2, 0, -4), -- (standBeside moves it beside the dial)
		Size = UDim2.fromOffset(PANEL_W, TOP + 4 * TH + 3 * GAP + 8),
		Active = true,
		Visible = false,
		ZIndex = 20,
		Parent = icons,
	})
	Pack.slant("band", "CAR", 14, { Name = "Title", Position = UDim2.fromOffset(2, -10), Size = UDim2.fromOffset(110, 28), ZIndex = 22, Active = false, Selectable = false, Parent = panel })
	local tiles: { any } = {}
	local function placeTiles()
		local shown = {}
		for _, b in tiles do
			if b.Visible then
				table.insert(shown, b)
			end
		end
		local rows = math.max(1, math.ceil(#shown / COLS))
		for i, b in shown do
			local r = (i - 1) // COLS
			local n = if r == rows - 1 then #shown - r * COLS else COLS
			local w = (PANEL_W - 16 - (n - 1) * GAP) / n
			b.Position = UDim2.fromOffset(8 + ((i - 1) % COLS) * (w + GAP), TOP + TH + r * (TH + GAP))
			b.Size = UDim2.fromOffset(w, TH)
		end
		panel.Size = UDim2.fromOffset(PANEL_W, TOP + rows * TH + (rows - 1) * GAP + 8)
	end
	local RED_WORD = Color3.fromRGB(255, 120, 120) -- (sends the car away / back)
	local function tile(text: string, color: Color3, onDown: () -> ()): any
		local b, word = touchButton(panel, text, UDim2.fromOffset(8, TOP + TH), UDim2.fromOffset(TW, TH), "tile", onDown, noop)
		table.insert(tiles, b)
		word.TextColor3 = color
		word.Position, word.Size = UDim2.fromOffset(4, 0), UDim2.new(1, -8, 1, 0)
		-- (one English word stays on one line and gets smaller: TRACTION broke into "TRACTIO / N". More words, and Burmese, wrap)
		local function sit()
			local one = not string.find(word.Text, "[ \128-\255]")
			word.TextWrapped = not one
			word.TextSize = 12.5
			if one and word.AbsoluteSize.X > 2 and word.TextBounds.X > word.AbsoluteSize.X then
				word.TextSize = 12.5 * word.AbsoluteSize.X / word.TextBounds.X
			end
		end
		word:GetPropertyChangedSignal("Text"):Connect(sit)
		word:GetPropertyChangedSignal("AbsoluteSize"):Connect(sit)
		sit()
		b.ZIndex = 21
		return b
	end
	tile("◀ SIGNAL", WHITE, key(Enum.KeyCode.Z))
	tile("HAZARD", WHITE, key(Enum.KeyCode.X))
	tile("SIGNAL ▶", WHITE, key(Enum.KeyCode.C))
	tile("1ST PERSON", WHITE, key(Enum.KeyCode.V))
	tile("GEARBOX", WHITE, key(Enum.KeyCode.M))
	tile("PARK BRAKE", WHITE, key(Enum.KeyCode.P))
	tile("TRACTION", WHITE, key(Enum.KeyCode.T))
	-- (2026-11-07) cruise control: on / off, and + / - while it's on
	tile("CRUISE", WHITE, function()
		if UI.onCruise then
			UI.onCruise()
		end
	end)
	local plus = tile("CRUISE +", WHITE, function()
		if UI.onCruiseStep then
			UI.onCruiseStep(1)
		end
	end)
	local minus = tile("CRUISE −", WHITE, function()
		if UI.onCruiseStep then
			UI.onCruiseStep(-1)
		end
	end)
	plus.Visible, minus.Visible = false, false
	UI.showCruiseSteps = function(on: boolean)
		plus.Visible, minus.Visible = on, on
		placeTiles()
	end
	-- (24 Dec: no ENGINE tile: on a phone the engine starts by itself, and with it running F only gets you out)
	tile("PHOTO", WHITE, function()
		UI.closeCarMenu()
		if UI.onPhotoButton then
			UI.onPhotoButton()
		end
	end)
	-- (2026-11-19) number plates (PlateClient)
	tile("PLATES", WHITE, function()
		UI.closeCarMenu()
		if UI.onPlatesButton then
			UI.onPlatesButton()
		end
	end)
	-- (2026-11-08) scissor doors up / down while parked (client/CarDoors shows it on a car that has them)
	local doorsBtn = tile("DOORS", WHITE, function()
		if UI.onDoors then
			UI.onDoors()
		end
	end)
	doorsBtn.Visible = false
	UI.showDoorsButton = function(on: boolean)
		if doorsBtn.Visible ~= on then
			doorsBtn.Visible = on
			placeTiles()
		end
	end
	-- (last, in red: they send the car away)
	tile("RESET CAR", RED_WORD, key(Enum.KeyCode.Backspace))
	tile("PUT AWAY", RED_WORD, function()
		UI.closeCarMenu()
		if UI.onDespawnButton then
			UI.onDespawnButton()
		end
	end)
	placeTiles()
	-- beside the dial; on a screen too narrow for that (16:9 phones) the dial steps aside while the menu is open
	local function standBeside()
		local k = icons.AbsoluteSize.X / 180
		local gauge = hud:FindFirstChild("Speedometer") :: any
		if k <= 0 or not gauge then
			return
		end
		local middleX = icons.AbsolutePosition.X + icons.AbsoluteSize.X / 2
		local right = math.min(gauge.AbsolutePosition.X - 6 * k, sg.AbsolutePosition.X + sg.AbsoluteSize.X / 2 + 106 * k)
		local least = sg.AbsolutePosition.X + (180 + PANEL_W) * k -- (clear of the money and the steering)
		speedoAside = right < least
		panel.Position = UDim2.new(0.5, (math.max(right, least) - middleX) / k, 0, -4) -- (in GET OUT's place: over it, the panel lay on the Menu tile)
	end
	local function setOpen(open: boolean)
		if open then
			standBeside()
		else
			speedoAside = false
		end
		speedoVisible()
		panel.Visible = open
		pills.Visible = not open
		shutX.Visible = open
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
			(icons :: Frame).Visible = touchHolder.Visible and not UI.firstDrive and not UI.newDriver
		end
		-- (25 Dec) a new player's first drive: GAS, the arrows and BRAKE, nothing else
		local pills, drift = touchPillParent and touchPillParent:FindFirstChild("Pills"), touchHolder:FindFirstChild("DRIFT", true)
		if pills then
			(pills :: Frame).Visible = not UI.firstDrive
		end
		if drift then
			(drift :: any).Visible = not UI.firstDrive and not UI.newDriver
		end
		if not touchHolder.Visible then
			UI.closeCarMenu()
		end
		footVisible()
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
	-- the big digital speed. (24 Dec) over it, right-aligned: the fuel, then the warning lights
	local touch = UI.isTouch
	local gauge = HudSpeedo.build(hud, touch)
	local fuelH = if touch then 14 else 28
	local lampH = if touch then 18 else 32
	local lamps = new("Frame", {
		Name = "Lamps",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 0, 0, -fuelH - (if touch then 6 else 12)),
		Size = UDim2.fromOffset(if touch then 300 else 620, lampH),
		BackgroundTransparency = 1,
		Parent = gauge,
	}, {
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, if touch then 8 else 14),
		}),
	})
	local function lamp(text: string, color: Color3, order: number, big: boolean?): any
		return Pack.text(text, if big then (if touch then 14 else 26) elseif touch then 11.5 else 19, if big then (if touch then 4 else 7) elseif touch then 3.4 else 5.5, {
			TextColor3 = color,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromScale(0, 1),
			LayoutOrder = order,
			Visible = false,
			Parent = lamps,
		})
	end
	local function blinker(kind: string, order: number): any
		return Pack.icon(kind, if touch then 15 else 26, { ImageColor3 = LAMP_GREEN, LayoutOrder = order, Visible = false, Parent = lamps })
	end
	blinkL = blinker("left", 1)
	engineLamp = lamp("ENGINE OFF", Color3.fromRGB(255, 96, 88), 2, true) -- (the first thing a new driver must see)
	parkLamp = lamp("(P)", Theme.Danger, 3)
	tcLamp = lamp("TC OFF", Theme.Warning, 4)
	lightsLamp = lamp("LIGHTS", LAMP_GREEN, 5)
	towLamp = lamp("TOWING", Theme.Warning, 6)
	cruiseLamp = lamp("CRUISE", LAMP_GREEN, 7)
	checkLamp = lamp("CHECK ENGINE", Theme.Warning, 8)
	blinkR = blinker("right", 10)
	-- (2026-11-07) the fuel (or battery) gauge: the drawing of a pump and a bar
	fuelBack = new("Frame", { Name = "FuelGauge", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -2), Size = UDim2.fromOffset(if touch then 84 else 190, fuelH), BackgroundTransparency = 1, Visible = false, Parent = gauge })
	fuelIcon = Pack.icon("fuel", fuelH, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Parent = fuelBack })
	local _, fill = Pack.bar({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.new(1, -fuelH * 1.4, 0, if touch then 7 else 14), Parent = fuelBack })
	fill.UIGradient:Destroy() -- (its colour says how full)
	fuelFill = fill
end

-- (2026-11-03, car levels) the car's class badge, its car level and XP bar: PC over the dial's lights, a phone under
-- your own level, only while parked in a car (calm HUD)
local function buildCarStrip(wallet: any)
	local touch = UI.isTouch
	local h = if touch then 16 else 30
	local gap = math.floor(h * 2.75) + (if touch then 8 else 14)
	local strip = new("Frame", {
		Name = "CarStrip",
		AnchorPoint = if touch then Vector2.zero else Vector2.new(1, 1),
		Position = if touch then UDim2.fromOffset(2, 62) else UDim2.new(1, 0, 0, -80),
		Size = UDim2.fromOffset(gap + (if touch then 84 else 170), h),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = if touch then wallet else hud:FindFirstChild("Speedometer"),
	})
	local _, setBadge = Pack.classBadge(h, { Parent = strip })
	local lvl = Pack.text("", if touch then 11.5 else 20, if touch then 3.4 else 5.5, { TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(gap, if touch then -5 else -7), Size = UDim2.new(1, -gap, 0.6, 0), Parent = strip })
	local _, fill = Pack.bar({ Position = UDim2.new(0, gap, 1, if touch then -5 else -9), Size = UDim2.new(1, -gap, 0, if touch then 5 else 9), Parent = strip }, if touch then 1.6 else 3)
	carStripSet = function(info: { [string]: any }?)
		strip.Visible = info ~= nil
		if not info then
			return
		end
		setBadge(info.letter, info.pi, Config.CarClasses.Colors[info.letter])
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

-- (24 Dec, owner's approved drawing) your money, your level and its bar: no plates, black outlines. Phones: top left
-- under the four tiles; PC: bottom left. They stay while you drive. (24 Dec, later: the "+" is there again, but only while
-- cash packs are on sale, and gone while you drive fast)
local function buildWallet()
	local touch = UI.isTouch
	-- (19 Nov) JobsClient's job bar sits in this layer, hidden while you drive
	new("Frame", { Name = "TopBars", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = hud })
	local wallet = Pack.scaled({
		Name = "Wallet",
		AnchorPoint = if touch then Vector2.zero else Vector2.new(0, 1),
		Position = if touch then UDim2.new(0, 14, 0, 67) else UDim2.new(0, 36, 1, -32),
		Size = if touch then UDim2.fromOffset(240, 82) else UDim2.fromOffset(620, 104),
		Parent = hud,
	}, nil, if touch then Pack.topInset() else 0)
	local function row(name: string, y: number, h: number, gap: number): any
		return new("Frame", { Name = name, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, h), Parent = wallet }, {
			new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, gap) }),
		})
	end
	local auto = { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), TextXAlignment = Enum.TextXAlignment.Left }
	local cash = row("Cash", 0, if touch then 30 else 58, if touch then 8 else 16)
	cashLabel = Pack.text("$0", if touch then 24 else 50, if touch then 5.5 else 10, auto)
	cashLabel.TextColor3 = Pack.MONEY
	cashLabel.Parent = cash
	-- (26 Dec, owner: "the text pop ups like CUT UP and CLOSE are annoying and ruins the player experience") passing cars
	-- closely shows no words any more: the money counts up, and from the second pass on a small number stands beside it
	comboLabel = Pack.text("", if touch then 16 else 30, if touch then 4.5 else 7, { Name = "Combo", LayoutOrder = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), Visible = false })
	comboLabel.TextColor3 = Pack.GOLD
	comboLabel.Parent = cash
	local lvl = row("Level", if touch then 36 else 72, if touch then 18 else 32, if touch then 6 else 12)
	levelLabel = Pack.text("Level 1", if touch then 14 else 26, if touch then 4.5 else 7, auto)
	levelLabel.Parent = lvl
	local back
	back, xpFill = Pack.bar({ LayoutOrder = 1, Size = if touch then UDim2.fromOffset(96, 11) else UDim2.fromOffset(230, 22), Parent = lvl })
	xpGain = Pack.text("", if touch then 13 else 22, if touch then 4 else 6, { TextColor3 = Pack.GOLD, TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(1, 10, 0.5, 0), Size = UDim2.fromOffset(if touch then 80 else 160, 20), Parent = back })
	xpGain.UIStroke.Transparency = 1
	buildCarStrip(wallet)

	-- (19 Nov) a "2x" beside the money for owners of the 2x Cash pass (24 Dec: the dark piece, the money's green)
	local x2 = Pack.piece("tile", if touch then 1.8 else 3.2, { Name = "Cash2xBadge", LayoutOrder = 1, Size = if touch then UDim2.fromOffset(32, 21) else UDim2.fromOffset(56, 37), Visible = false, Parent = cash })
	Pack.text("2x", if touch then 13 else 23, 0, { TextColor3 = Pack.MONEY, ZIndex = 2, Parent = x2 })
	local function paint2x()
		x2.Visible = player:GetAttribute("Cash2x") == true or ((player:GetAttribute("BoostLeft") :: number?) or 0) > 0
	end
	player:GetAttributeChangedSignal("Cash2x"):Connect(paint2x)
	player:GetAttributeChangedSignal("BoostLeft"):Connect(paint2x) -- (the 1 hour boost)
	paint2x()

	if Shop.Cash[1].id ~= 0 then
		local side = if touch then 26 else 48
		local plus: any = new("ImageButton", { Name = "CashPlus", LayoutOrder = 2, BackgroundTransparency = 1, AutoButtonColor = false, Size = if touch then UDim2.fromOffset(44, 44) else UDim2.fromOffset(60, 60), Parent = cash })
		local face = Pack.piece("go", if touch then 1.6 else 2.6, { Name = "Face", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(side, side), ZIndex = 2, Parent = plus })
		Pack.text("+", side * 0.8, 0, { Position = UDim2.fromScale(0, -0.05), ZIndex = 3, Parent = face })
		plus.Activated:Connect(function()
			if UI.onCashPlus then
				UI.onCashPlus("CASH")
			end
		end)
	end

	-- the list of keys (keyboard players only): a word over the money, gone while you drive
	if touch then
		return
	end
	local ctab, ctext = Pack.button("tile", "CONTROLS", 19, { Name = "KeysButton", Position = UDim2.fromOffset(0, -58), Size = UDim2.fromOffset(150, 44), Parent = wallet })

	local rows = {
		{ "W / S", "Throttle  ·  brake / reverse" },
		{ "A / D", "Steer" },
		{ "F", if Config.Punch then "Get out / get in  ·  on foot: punch" else "Get out / get in" },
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
	-- (a dark tile with the gold title band, over the money)
	local panel = Pack.piece("tile", nil, {
		Name = "Keys",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromOffset(0, -64),
		Size = UDim2.fromOffset(560, 48 + #rows * 31),
		Active = true,
		Visible = false,
		ZIndex = 5,
		Parent = wallet,
	})
	Pack.slant("band", "CONTROLS", 26, { Name = "Title", Position = UDim2.fromOffset(-10, -22), Size = UDim2.fromOffset(250, 50), ZIndex = 7, Active = false, Selectable = false, Parent = panel })
	for i, row in rows do
		local y = 38 + (i - 1) * 31
		Pack.text(row[1], 16, 0, { TextColor3 = Pack.GOLD, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(24, y), Size = UDim2.fromOffset(130, 28), ZIndex = 6, Parent = panel })
		Pack.text(row[2], 16, 0, { FontFace = Pack.FONT_BOLD, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(160, y), Size = UDim2.new(1, -176, 0, 28), ZIndex = 6, Parent = panel })
	end
	controlsPanel = panel

	ctab.Activated:Connect(function()
		Audio.click()
		UI.toggleControls()
	end)
	ctab.MouseEnter:Connect(function()
		ctext.TextColor3 = Pack.GOLD
	end)
	ctab.MouseLeave:Connect(function()
		ctext.TextColor3 = WHITE
	end)
end

-- small dark panel with a title and a close button, used by settings + gift
local function sidePanel(title: string, height: number, anchorY: number): Frame
	local p = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, if UI.isTouch then 250 else 150, anchorY, 0),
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
	-- (24 Dec, owner's approved drawing) four square tiles, a drawn icon sticking out of each: Cars, Jobs, Shop, Menu.
	-- Everything else (dealer, goals, rewards, houses, chauffeur, put away, daily streak) opens from Menu, whose red
	-- number says how much there is to claim. Phones: a row under Roblox's own buttons; PC: a column
	local touch = UI.isTouch
	local size, gap = if touch then 52 else 92, if touch then 9 else 24
	local column = Pack.scaled({
		Name = "SideButtons",
		Position = if touch then UDim2.fromOffset(14, 6) else UDim2.fromOffset(36, 32),
		Size = if touch then UDim2.fromOffset(size * 4 + gap * 3, size) else UDim2.fromOffset(size, size * 4 + gap * 3),
		Parent = hud,
	}, nil, Pack.topInset())
	-- (each tile in the colour of the window it opens)
	local function tile(kind: string, word: string, order: number, color: string, open: () -> ()): any
		local at = (order - 1) * (size + gap)
		local b = Pack.piece(color, nil, {
			Name = word .. "Button",
			Position = if touch then UDim2.fromOffset(at, 0) else UDim2.fromOffset(0, at),
			Size = UDim2.fromOffset(size, size),
			Parent = column,
		}, "ImageButton")
		-- (Menu's three bars sit lower and smaller than the other drawings)
		local menu = kind == "menu"
		Pack.icon(kind, if touch then (if menu then 27 else 32) else (if menu then 52 else 60), { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, if touch then (if menu then 5 else 2) else (if menu then 8 else 2)), ZIndex = 2, Parent = b })
		Pack.text(word, if touch then 14 else 23, if touch then 4.5 else 7, { Name = "Word", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, if touch then -2 else -4), Size = UDim2.new(1, if touch then -4 else -8, 0, if touch then 19 else 30), ZIndex = 3, Parent = b })
		local _, set = Pack.badge(b, if touch then 12 else 22, { Position = if touch then UDim2.new(1, -2, 0, 3) else UDim2.new(1, -2, 0, 4) })
		badges[word] = set
		b.Activated:Connect(function()
			Audio.click()
			closePanels()
			open()
		end)
		return b
	end
	tile("cars", "Cars", 1, "tile", function()
		if UI.onGarageButton then
			UI.onGarageButton()
		end
	end)
	tile("jobs", "Jobs", 2, "tile", function()
		if UI.onJobsButton then
			UI.onJobsButton()
		end
	end)
	tile("shop", "Shop", 3, "tile", function()
		if UI.onShopButton then
			UI.onShopButton()
		end
	end)
	tile("menu", "Menu", 4, "tile", function()
		if UI.onMenuButton then
			UI.onMenuButton()
		else
			togglePanel(settingsPanel)
		end
	end)
	-- the shop's number: how many items this player hasn't looked at (server/Offers.lua: StoreUnseen)
	local function paintUnseen()
		UI.setBadge("Shop", tonumber(player:GetAttribute("StoreUnseen")) or 0)
	end
	player:GetAttributeChangedSignal("StoreUnseen"):Connect(paintUnseen)
	paintUnseen()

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

end

-- (24 Dec) what stands under the round map, right-aligned: the goal (GoalsClient), then one gift row, the daily streak's
-- (here) or the rewards' (RewardsClient), only when there is something to claim. It follows the map's "Bottom"
UI.fireInCar, UI.fireOnFoot = false, false -- (client/GunsClient: where a phone's chat opens / over the gift rows)
local rightStack: any = nil
function UI.rightStack(): any
	if rightStack or not hud then
		return rightStack
	end
	local touch = UI.isTouch
	local side = new("Frame", { Name = "RightSide", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), Parent = hud })
	rightStack = Pack.scaled({
		Name = "RightStack",
		AnchorPoint = Vector2.new(1, 0),
		Position = if touch then UDim2.new(1, -14, 0, 11) else UDim2.new(1, -36, 0, 20),
		Size = if touch then UDim2.fromOffset(200, 140) else UDim2.fromOffset(420, 300),
		Parent = side,
	})
	new("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, if touch then 8 else 16), Parent = rightStack })
	local function place(map: Instance?)
		local bottom = map and map:GetAttribute("Bottom")
		side.Position = UDim2.fromOffset(0, if type(bottom) == "number" then bottom else 110)
	end
	place(nil)
	task.spawn(function()
		local map = player.PlayerGui:WaitForChild("Minimap", 60)
		if map then
			place(map)
			map:GetAttributeChangedSignal("Bottom"):Connect(function()
				place(map)
			end)
		end
	end)
	return rightStack
end

-- a gift row: the drawing of a gift, a line and what you get. Returns the button, its two words
function UI.giftRow(name: string, order: number, open: () -> ()): (any, any, any)
	local touch = UI.isTouch
	local h = if touch then 46 else 74
	local b = Pack.piece("tile", nil, { Name = name, LayoutOrder = order, Size = if touch then UDim2.fromOffset(198, h) else UDim2.fromOffset(340, h), Visible = false, Parent = UI.rightStack() }, "ImageButton")
	Pack.icon("gift", h * 0.72, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.42, 0), ZIndex = 2, Parent = b })
	local x = math.floor(h * 1.05)
	local one = Pack.text("", if touch then 12 else 20, 0, { TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0, x, 0, h * 0.1), Size = UDim2.new(1, -x - h * 0.48, 0.4, 0), ZIndex = 2, Parent = b })
	local two = Pack.text("", if touch then 14.5 else 25, 0, { TextColor3 = Pack.MONEY, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0, x, 0.48, 0), Size = UDim2.new(1, -x - 8, 0.42, 0), ZIndex = 2, Parent = b })
	b.Activated:Connect(function()
		Audio.click()
		open()
	end)
	return b, one, two
end

-- the daily streak, when it is ready to claim (one tap claims it)
local function buildDailyCard()
	dailyCardFrame, dailyCardTitle, dailyCardSub = UI.giftRow("DailyCard", 2, function()
		claimDaily()
	end)
	-- closeable (owner, 2026-10-23): gone for this visit; it can still be claimed from Goals
	local d = if UI.isTouch then 30 else 40
	local row: any = dailyCardFrame
	local close: any = new("TextButton", { Name = "Close", BackgroundTransparency = 1, Text = "", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 10, 0, -10), Size = UDim2.fromOffset(d + 16, d + 16), ZIndex = 4, Parent = row })
	Pack.piece("x", nil, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(d * 0.8, d * 0.8), ZIndex = 5, Parent = close })
	close.Activated:Connect(function()
		dailyCardClosed = true
		row.Visible = false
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
	UI.goalsReady = ready
	UI.setReady("daily", if ready then 1 else 0)
	if ready then
		local amount = if streak.reward ~= "" then streak.reward else formatCash(Config.dailyReward(progress.level))
		dailyCardTitle.Text = "DAILY STREAK  ·  DAY " .. streak.day
		dailyCardSub.Text = "CLAIM  +" .. amount
	end
	-- (phones: on foot only: in the car it would sit over the pedals)
	local card = dailyCardFrame :: any
	card.Visible = ready and not daily.claiming and not dailyCardClosed and (touchOnFoot or not UI.isTouch)
		and not (player:GetAttribute("Lockup") or player:GetAttribute("RoundNew") or player:GetAttribute("Guide")) -- (27 Dec) not over the breakout or a first minute
end
for _, a in { "Lockup", "RoundNew", "Guide" } do
	player:GetAttributeChangedSignal(a):Connect(function()
		if dailyCardFrame then
			refreshDaily(true)
		end
	end)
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

	buildSpeedometer()
	buildWallet()
	buildSideButtons()
	buildDailyCard()

	local touch = UI.isTouch
	popupHolder = new("Frame", { Name = "Popups", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.38), Size = UDim2.fromOffset(500, 200), Parent = hud })
	if not touch then
		new("UIScale", { Scale = 1.35, Parent = popupHolder })
	end

	-- (2026-11-04) toasts on their own screen, over the main menu: in this one (order 10) they fell
	-- behind it (order 40), so SPAWN, the Store and Realty seemed to do nothing
	local toastGui = new("ScreenGui", { Name = "Toasts", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 70, Parent = pg })
	-- (24 Dec) outlined words under the combo's place; over a window they get the pack's panel (UI.toast)
	TOAST_Y = if touch then 108 else 196
	toastAt = Pack.scaled({ Name = "Toast", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, TOAST_Y), Size = if touch then UDim2.fromOffset(460, 44) else UDim2.fromOffset(900, 76), Parent = toastGui })
	toast = Pack.text("", if touch then 15 else 27, if touch then 5 else 8, {
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextTransparency = 1,
		Visible = false,
		ZIndex = 75, -- readable over the garage too
		Parent = toastAt,
	})
	toastPlate = Pack.piece("panel", nil, { Name = "Plate", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Visible = false, ZIndex = 74, Parent = toast })
	toast:GetPropertyChangedSignal("TextBounds"):Connect(plateSize)

	-- Overlay (fades, letterbox, title) --------------------------------
	overlay = new("Frame", { Name = "Overlay", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = gui })

	-- (24 Dec) Roblox's chat window opens over the four tiles and the money, on phones and PC: it starts closed. Its own
	-- button (or "/") opens it. Asked again only until Roblox's chat answers and is closed, all behind the loading
	-- screen: from then on it is the player's
	local StarterGui = game:GetService("StarterGui")
	task.spawn(function()
		local answered = 0
		for _ = 1, 40 do
			local ok = pcall(StarterGui.SetCore, StarterGui, "ChatActive", false)
			task.wait(0.5)
			if ok then
				answered += 1
				local known, open = pcall(StarterGui.GetCore, StarterGui, "ChatActive")
				if answered >= 3 or not (known and open == true) then
					break
				end
			end
		end
	end)
	if UI.isTouch then
		UI.buildTouchControls()
	else
		-- (24 Dec) PC: Roblox's player list opens over the round map: it starts closed. The first Tab brings it, from then
		-- on Roblox's own Tab works
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList, false)
		local tab: RBXScriptConnection
		tab = UserInputService.InputBegan:Connect(function(input)
			if input.KeyCode == Enum.KeyCode.Tab then
				tab:Disconnect()
				pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList, true)
			end
		end)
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
			Size = UDim2.fromOffset(140, 46),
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
		Size = UDim2.fromOffset(120, 46),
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
	drive: (string) -> (),
	close: (() -> ())?,
	buyCars: (() -> ())?, -- the BUY CARS button (the dealer menu)
}

local garageFrame: Frame? = nil

-- (also true while the dealer menu is open: driving and walking keys stay off behind it)
UI.modalOpen = false
UI.overlayOpen = false -- (24 Dec) a MarketKit window lies over a menu: the menu under it leaves the keys alone
function UI.isGarageOpen(): boolean
	return garageFrame ~= nil or UI.modalOpen == true
end

function UI.closeGarage()
	if garageFrame then
		garageFrame:Destroy()
		garageFrame = nil
	end
end

-- MY CARS: the cars you own (buying is at the dealer). The page itself is CarsPage
function UI.openGarage(data: GarageData, callbacks: GarageCallbacks)
	Audio.ui("Open")
	UI.closeGarage()
	garageFrame = (require(script.Parent:WaitForChild("CarsPage")) :: any).open(data, callbacks, gui)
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

-- fires after the player's cash changed: a shop screen that is open paints its prices again
-- (a Robux buy or a paycheck can come in while it stands there)
UI.cashChanged = Instance.new("BindableEvent")

function UI.getCash(): number
	return targetCash
end

-- (24 Dec) money comes in: coins jump to it from what was pressed (or from the pay's own words), a rising tick each
local function coinsFrom(from: any)
	local w = Pack.last
	local own = if w and w:IsDescendantOf(player.PlayerGui) then w:FindFirstChild("Cash", true) else nil
	Pack.fly(from, own or cashLabel, function(i: number)
		Audio.play("tick", 0.25, 1.3 + i * 0.09)
	end)
end

function UI.setCash(amount: number, instant: boolean?)
	if not instant and amount >= targetCash + 100 and os.clock() - UIStyle.pressedAt < 2.5 then
		UIStyle.pressedAt = -99 -- (once a press)
		coinsFrom(UIStyle.pressed)
	end
	local moved = amount ~= targetCash
	targetCash = amount
	if instant then
		displayedCash = amount
		cashLabel.Text = formatCash(amount)
	end
	if moved then
		UI.cashChanged:Fire()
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
-- (24 Dec, the approved drawing: the four tiles, the money, the level, the goal's words, the map and the dial stay)
-- (25 Dec) three lists now, one rule: CALM while the car moves; FIRST on a new player's first drive (client/Guide: only the
-- money, the dial and the buttons it teaches); ROOKIE below level 6 (what a beginner has no use for yet)
local CALM = { RewardsPill = true, DailyCard = true, KeysButton = true, Cash2xBadge = true, CashPlus = true, CarStrip = true } -- (found anywhere in the HUD)
local FIRST = { SideButtons = true, TopBars = true, Level = true, FuelGauge = true, Keys = true, RewardsPill = true, DailyCard = true, KeysButton = true, Cash2xBadge = true, CashPlus = true, CarStrip = true }
local ROOKIE = { RewardsPill = true, Cash2xBadge = true, CashPlus = true, CarStrip = true }
-- (27 Dec) CELL while a new player's first visit is in the prison (client/JailClient): the map, the card and PUNCH are left
local CELL = { SideButtons = true, Cash = true, Level = true, TopBars = true, RewardsPill = true, DailyCard = true, KeysButton = true }
-- (27 Dec, seen in a Play: 14 things to press the first time he sat in his car) NEWDRIVER from his first car to his first robbery: the
-- pedals, the arrows, GET OUT, the money, the map and the dial; the rest hops in when he has his first loot (client/RoundClient)
local NEWDRIVER = { SideButtons = true, TopBars = true, Level = true, Keys = true, RewardsPill = true, DailyCard = true, KeysButton = true, Cash2xBadge = true, CashPlus = true, CarStrip = true }
local LISTS = { Cash = true } -- every name of all of them
for _, list in { CALM, FIRST, ROOKIE, CELL, NEWDRIVER } do
	for n in list do
		LISTS[n] = true
	end
end
local ROOKIE_LEVEL = 6 -- (the first drive alone gives two or three levels)
local calmOn, rookie = false, false
UI.firstDrive = false
UI.firstCell = false
UI.newDriver = false
UI.startMenu = false -- (MainMenu: the start screen is up)
local held: { [GuiObject]: boolean } = {} -- hidden by these lists: what the rest of the game wants it to be
local watched: { [GuiObject]: boolean } = {}
local lastSpeedAt = 0
local function refreshHidden()
	if not hud then
		return
	end
	for n in LISTS do
		local g = hud:FindFirstChild(n, true) :: any
		if g and g:IsA("GuiObject") then
			local hide = (calmOn and CALM[n]) or (UI.firstDrive and FIRST[n]) or (rookie and ROOKIE[n]) or (UI.firstCell and CELL[n]) or (UI.newDriver and NEWDRIVER[n])
			if hide and held[g] == nil then
				held[g] = g.Visible
				if not watched[g] then
					watched[g] = true
					g:GetPropertyChangedSignal("Visible"):Connect(function()
						if held[g] ~= nil and g.Visible then
							held[g] = true
							g.Visible = false
						end
					end)
				end
				g.Visible = false
			elseif not hide and held[g] ~= nil then
				local want = held[g]
				held[g] = nil
				if n == "TopBars" then
					want = not touchMoving and not UI.chaseOn
				end
				g.Visible = want
			end
		end
	end
end
-- (the glow of the pedals draws the eye off the road; on the first drive it is what teaches them)
local function dimPedals()
	if UI.quietPedals then
		UI.quietPedals(calmOn and not UI.firstDrive)
	end
end
local function setCalm(on: boolean)
	if on ~= calmOn then
		calmOn = on
		refreshHidden()
		dimPedals()
	end
end
-- (the four tiles come in one after the other: the first time they are seen)
local function tilesIn()
	local tiles = hud and hud:FindFirstChild("SideButtons", true)
	for i, b in (if tiles then tiles:GetChildren() else {}) do
		if b:IsA("ImageButton") then
			Pack.hop(b, 0.4, i * 0.07)
		end
	end
end
-- a new player's first drive: everything it doesn't teach is away, and news waits until it is over
function UI.setFirstDrive(on: boolean)
	if on == UI.firstDrive then
		return
	end
	UI.firstDrive = on
	hud:SetAttribute("FirstDrive", on or nil) -- (Minimap)
	refreshHidden()
	dimPedals()
	touchVisible()
	if not on then
		tilesIn()
	end
end
function UI.setNewDriver(on: boolean)
	if on == UI.newDriver then
		return
	end
	UI.newDriver = on
	refreshHidden()
	touchVisible()
	if not on then
		tilesIn()
	end
end
function UI.setFirstCell(on: boolean)
	if on == UI.firstCell then
		return
	end
	UI.firstCell = on
	refreshHidden()
	if not on then
		tilesIn()
	end
end
task.spawn(function()
	-- out of the car (no speed coming in): the full HUD again
	while true do
		task.wait(0.5)
		if UI.firstDrive or UI.firstCell or rookie then
			refreshHidden() -- (a part built meanwhile)
		end
		if calmOn and os.clock() - lastSpeedAt > 0.6 then
			touchMoving = false
			setCalm(false)
			local bars = hud and hud:FindFirstChild("TopBars")
			if bars then
				(bars :: Frame).Visible = not UI.chaseOn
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
	for tile, n in table.clone(UI.badgeNow) do
		UI.setBadge(tile, n)
	end
	local bars = hud and hud:FindFirstChild("TopBars")
	if bars then
		(bars :: Frame).Visible = not on and not touchMoving
	end
end

function UI.setSpeed(mph: number, frac: number, gear: string, rpm: number, launch: boolean?, manual: boolean?)
	HudSpeedo.update(mph, gear, rpm, speedKmh, if manual ~= nil then manual else manualBox, launch == true)
	lastSpeedAt = os.clock()
	-- (19 Nov phones, 27 Nov every device) the job bar goes while you drive (back when you stop), the
	-- GET OUT button fades and the calm HUD hides the rest, so the road stays clear
	local moving = math.abs(mph) > (if touchMoving then 4 else 8)
	if moving ~= touchMoving then
		touchMoving = moving
		local bars = hud:FindFirstChild("TopBars")
		if bars then
			(bars :: Frame).Visible = not moving and not UI.chaseOn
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
		local lvl = hud and hud:FindFirstChild("Level", true)
		if lvl then
			(lvl :: Frame).Visible = on
		end
	elseif part == "goals" then
		UI.hudGoalsOff = not on
	end
end

-- (26 Nov) nothing at the top middle (the job bar hides while you drive): the guide pill takes the top edge then
function UI.topBarsHidden(): boolean
	local bars = hud and hud:FindFirstChild("TopBars")
	local job = bars and bars:FindFirstChild("JobBar")
	return bars ~= nil and not ((bars :: Frame).Visible and job and (job :: any).Visible)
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

-- a car's top speed, its sprint time and what that sprint is called, in the units of Settings: every car screen uses these
function UI.speedText(mph: number): string
	return if speedKmh then string.format("%d KM/H", math.floor(mph * 1.609 + 0.5)) else string.format("%d MPH", math.floor(mph + 0.5))
end
function UI.sprintText(zeroToSixty: number): string
	return string.format("%.1f s", if speedKmh then zeroToSixty * 1.06 else zeroToSixty) -- (0-100 km/h = 62 mph)
end
-- a distance on the ground, in the units of Settings (26 Dec: metres here, feet there). 1 stud = 0.35 m, as the speedometer
function UI.distText(studs: number): string
	local m = math.max(0, studs) * 0.35
	if speedKmh then
		return if m >= 995 then string.format("%.1f km", m / 1000) else string.format("%d m", math.floor(m / 10 + 0.5) * 10)
	end
	return if m >= 160 then string.format("%.1f mi", m / 1609) else string.format("%d ft", math.floor(m * 3.28 / 10 + 0.5) * 10)
end
function UI.sprintName(): string
	return if speedKmh then "0-100 KM/H" else "0-60 MPH"
end
-- how full a car's bars are: the same on every car screen (25 Dec: one car had three different 0-60 bars)
function UI.speedShare(mph: number): number
	return math.clamp(mph / 298, 0.04, 1)
end
function UI.sprintShare(zeroToSixty: number): number
	return math.clamp((10.5 - zeroToSixty) / 8.5, 0.04, 1)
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
local fuelBattery: boolean? = nil
function UI.setFuel(share: number?, electric: boolean?)
	if not fuelBack then
		return
	end
	local back = fuelBack :: Frame
	back.Visible = share ~= nil
	if not share then
		return
	end
	local low = share <= Config.Fuel.Low
	local fill = fuelFill :: Frame
	fill.Size = UDim2.fromScale(math.clamp(share, 0, 1), 1)
	fill.BackgroundColor3 = if low then Pack.RED elseif share <= 0.35 then Pack.GOLD else Pack.WHITE
	if electric ~= fuelBattery then
		fuelBattery = electric
		Pack.setIcon(fuelIcon, if electric then "bolt" else "fuel")
	end
	-- (low: the bar and its drawing turn red; the words LOW FUEL said the same thing twice)
	fuelIcon.ImageColor3 = if low then Color3.fromRGB(255, 120, 120) else WHITE
end

function UI.setLampMode(mode: string?)
	-- (phones: the lamp drawing itself is green / blue while they burn, see setIndicators; "A" = automatic)
	if lampMark then
		lampMark.Text = if mode == "auto" then "A" else ""
	end
end

-- (24 Dec) what each warning light shows now: some of these run every frame, so a light is only touched when it changes
-- (in Burmese a rewritten word was also translated and fitted again each time)
local lampNow: { [any]: any } = {}
local function showLamp(lamp: any, on: boolean, words: string?)
	if words and lampNow.tc ~= words then
		lampNow.tc = words
		lamp.Text = words
	end
	if lampNow[lamp] ~= on then
		lampNow[lamp] = on
		lamp.Visible = on
	end
end

-- the car's warning lights: { ignition, engine, manual, park, tc, lights, blinker }
function UI.setIndicators(t: { [string]: any })
	if not engineLamp then
		return
	end
	engineLamp.Visible = t.ignition == true and t.engine ~= true
	parkLamp.Visible = t.park == true
	lampNow.off = t.tc == false
	showLamp(tcLamp, t.tc == false, "TC OFF")
	local lit = t.lights == true and t.ignition == true
	local beam = if t.beam == "high" then BEAM_BLUE else LAMP_GREEN
	if lampButton then
		lampButton.Icon.ImageColor3 = if lit then beam else WHITE
	else
		lightsLamp.Visible = lit
		lightsLamp.TextColor3 = beam
	end
	UI.setGearboxLabel(if t.manual then "Manual" else "Auto")
end

-- (2026-11-08) traction / stability control working: the TC lamp flashes "TC" (it stays "TC OFF" when it's off)
function UI.setTcWorking(on: boolean)
	if tcLamp and not lampNow.off and not UI.firstDrive then
		showLamp(tcLamp, on and (os.clock() % 0.24) < 0.12, if on then "TC" else nil)
	end
end

function UI.setBlink(left: boolean, right: boolean)
	if blinkL then
		showLamp(blinkL, left)
		showLamp(blinkR, right)
	end
end

-- on foot: the speedometer and the pedals go away (the rest of the HUD stays)
function speedoVisible()
	local speedo = hud and hud:FindFirstChild("Speedometer")
	if speedo and speedo:IsA("GuiObject") then
		-- (24 Dec: phones have the dial too, left of BRAKE, and keep it in the cockpit: the car's own is too small there)
		speedo.Visible = not speedoOnFoot and not speedoAside and (UI.isTouch or not speedoInterior)
	end
end
function UI.setOnFoot(onFoot: boolean)
	speedoOnFoot = onFoot
	speedoVisible()
	-- (2026-11-04) the pedals go too: on foot they sat on the walking thumb and Roblox's jump button
	touchOnFoot = onFoot
	touchVisible()
	refreshDaily(true)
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
-- (24 Dec) phones: a dark tile with gold words; PC: a gold key and outlined words (the whole line can be clicked)
type Pill = { b: any, key: any, text: any, now: string?, keyNow: string? }
local actionPill: Pill? = nil
pillFade = function(moving: boolean)
	local p = actionPill
	if p then
		local k = if moving then 0.55 else 0
		local plate = p.key or p.b
		plate.ImageTransparency = k
		p.text.TextTransparency = k
		if p.key then
			p.key.Word.TextTransparency = k
			p.text.UIStroke.Transparency = k
		end
	end
end
local towPill: Pill? = nil
local pcPills: any = nil
local function makePill(name: string, line: number, tap: () -> ()): Pill
	local b: any, key: any, words: any
	if UI.isTouch and touchPillParent then
		-- (19 Nov) bottom middle over camera / lights / radio / ••• (buildTouchControls), the trailer's above it
		b, words = Pack.button("tile", "", 15, { Name = name, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, 42 - line * 50), Size = UDim2.fromOffset(150, 46), ZIndex = 8, Parent = touchPillParent:FindFirstChild("Pills") })
	else
		-- (owner, 2026-11-03: "move the Get out button, it's in the way") at the bottom, left of the dial (and of the
		-- nitro bottle under it), off the middle of the road
		if not pcPills then
			pcPills = Pack.scaled({ Name = "Pills", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -352, 1, -108), Size = UDim2.fromOffset(420, 110), Parent = gui })
		end
		b = new("TextButton", { Name = name, AutoButtonColor = false, Text = "", BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, -line * 56), Size = UDim2.fromOffset(0, 48), ZIndex = 8, Parent = pcPills }, {
			new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12) }),
		})
		key = Pack.piece("gold", 4, { Name = "Key", Size = UDim2.fromOffset(46, 46), ZIndex = 8, Parent = b })
		Pack.text("F", 25, 0, { Name = "Word", TextColor3 = Pack.ON_GOLD, ZIndex = 9, Parent = key })
		words = Pack.text("", 25, 7, { LayoutOrder = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), ZIndex = 9, Parent = b })
	end
	b.Visible = false
	b.Activated:Connect(function()
		Audio.click()
		tap()
	end)
	return { b = b, key = key, text = words }
end

local function showPill(pill: Pill, text: string?, key: string?)
	-- (OnFoot asks every frame: only a change is written)
	if pill.now == text and pill.keyNow == key then
		return
	end
	pill.now, pill.keyNow = text, key
	pill.b.Visible = text ~= nil
	if text then
		pill.text.Text = text
		if pill.key then
			pill.key.Word.Text = key or "F"
		end
	end
end

function UI.setAction(text: string?, key: string?)
	if not gui then
		return
	end
	if not actionPill then
		actionPill = makePill("ActionPill", 0, function()
			if UI.onAction then
				UI.onAction()
			end
		end)
	end
	local foot = if touchOnFoot then UI.footAction else nil -- (27 Dec: a phone on foot has it by the thumb)
	showPill(actionPill :: Pill, if foot then nil else text, key)
	if UI.footAction then
		UI.footAction(if foot then text else nil)
	end
end

function UI.setTowAction(text: string?, key: string?)
	if not gui then
		return
	end
	if not towPill then
		towPill = makePill("TowPill", 1, function()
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
type Streak = { f: Frame, a: number, r: number, len: number, wide: number? }
local streaks: { Streak } = {}
local streaksOff = true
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
	if k <= 0.01 then
		if not streaksOff then
			streaksOff = true
			for _, st in streaks do
				st.f.BackgroundTransparency = 1
			end
		end
		return
	end
	streaksOff = false
	for _, st in streaks do
		local f = st.f
		st.r += dt * (0.5 + 0.9 * k)
		if st.r > 1.08 then
			st.r = 0.8
			st.a = speedRng:NextNumber(0, math.pi * 2)
			st.len = speedRng:NextNumber(0.08, 0.16)
			st.wide = nil
		end
		local life = math.clamp((st.r - 0.8) / 0.28, 0, 1)
		local dx, dy = math.cos(st.a), math.sin(st.a)
		f.Position = UDim2.fromScale(0.5 + dx * st.r * 0.62, 0.5 + dy * st.r * 0.62)
		local wide = st.len * (0.5 + k * 0.5) * 0.62
		if not st.wide or math.abs(wide - st.wide) > 0.002 then -- (its turn and length: new with each streak, then only as the speed changes)
			st.wide = wide
			f.Size = UDim2.new(wide, 0, 0, 3)
			f.Rotation = math.deg(st.a)
		end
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
	panel.Visible = if show == nil then not panel.Visible else show
end

-- Level + XP bar. `gained` (optional) flashes "+N XP" next to the bar.
local xpToken = 0
-- the level, XP and XP needed shown in the HUD (the dealer menu's level box reads it)
function UI.getProgress(): (number, number, number)
	return progress.level, progress.xp, progress.need
end

function UI.isRookie(): boolean
	return rookie
end
function UI.setProgress(level: number, xp: number, need: number, gained: number?)
	local levelChanged = level ~= progress.level
	if rookie ~= (level < ROOKIE_LEVEL) then
		rookie = not rookie
		refreshHidden()
		for tile, n in table.clone(UI.badgeNow) do
			UI.setBadge(tile, n)
		end
	end
	progress.level = level
	progress.xp = xp
	progress.need = math.max(1, need)
	levelLabel.Text = "Level " .. level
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
		local edge = (xpGain :: any).UIStroke
		xpGain.TextTransparency = 0
		edge.Transparency = 0
		xpGain.Position = UDim2.new(1, 10, 0.5, 7)
		tween(xpGain, 0.25, { Position = UDim2.new(1, 10, 0.5, 0) }, Enum.EasingStyle.Back)
		task.delay(0.9, function()
			if my == xpToken then
				tween(xpGain, 0.5, { TextTransparency = 1 })
				tween(edge, 0.5, { Transparency = 1 })
			end
		end)
	end
end

function UI.getLevel(): number
	return progress.level
end

-- the daily streak: the day you'd claim next, its reward ("$12,000" / "FREE CAR"), seconds until then
function UI.setStreak(day: number, reward: string, readyIn: number)
	streak.day = day
	streak.reward = reward
	UI.setDaily(readyIn)
end

-- the streak's day you claim next (the main menu's MORE page)
function UI.getStreak(): number
	return streak.day
end

-- seconds until the next daily gift (0 = ready now)
function UI.setDaily(readyIn: number)
	daily.known = true
	daily.readyAt = os.clock() + math.max(0, readyIn)
	refreshDaily(true)
end

local comboRun = 0
function UI.setCombo(combo: number)
	comboRun += 1
	local run = comboRun
	comboLabel.Visible = combo > 1
	if combo > 1 then
		comboLabel.Text = "x" .. combo
		task.delay(Config.Economy.ComboWindow, function()
			if comboRun == run then
				comboLabel.Visible = false
			end
		end)
	end
end

-- (2026-11-06) several at once (a race, a level, a goal) landed on top of each other: now they wait their turn
-- (25 Dec) news (pay, a level, goals) stands in a line: the pay first, then the level, then the goals, the same
-- words added up into one, each up long enough to read and gone before the next
local POPUP_STAY, POPUP_GAP = 1.4, 1.6
type News = { text: string, amount: number, color: Color3, rank: number, level: number?, note: string? } -- (note: what it was for, the line on top while it shows)
local news: { News } = {} -- those that still wait
local newsUp = false
local showPopup: (string, number, Color3) -> ()
local showLevel: (number, number) -> ()

local function addNews(n: News)
	for _, o in news do
		if (n.level and o.level) or (not n.level and not o.level and o.text == n.text) then
			o.amount += n.amount
			o.level = n.level
			o.note = n.note or o.note
			return
		end
	end
	table.insert(news, n)
	if newsUp then
		return
	end
	newsUp = true
	task.spawn(function()
		task.wait(0.25) -- (one delivery's pay, level and goals all come within a moment)
		while #news > 0 do
			-- (25 Dec: a new player's first drive has the screen to itself; 26 Dec: so have the start screen, loading and a fade)
			local covered = -1
			while true do
				-- (26 Dec: and so has a robbery's pay card)
				if UI.startMenu or loadingFrame or (news[1].level and UI.modalOpen) or UI.screen():FindFirstChild("PayCard", true) or UI.bigWords or (fadeFrame and fadeFrame.BackgroundTransparency < 0.6) then
					covered = os.clock()
				end
				if not UI.firstDrive and os.clock() - covered >= 0.6 then
					break
				end
				task.wait(0.1)
			end
			local at = 1
			for i = 2, #news do
				if news[i].rank < news[at].rank then
					at = i
				end
			end
			local one = table.remove(news, at) :: News
			if one.level then
				task.spawn(showLevel, one.level, one.amount)
				task.wait(2.5)
			else
				if one.note then
					task.spawn(UI.toast, one.note, one.color) -- (25 Dec: it came at once, on top of the LEVEL card)
				end
				task.spawn(showPopup, one.text, one.amount, one.color)
				task.wait(POPUP_GAP)
			end
		end
		newsUp = false
	end)
end

-- rank: nothing = news, 3 = news that lets the rest go first (goals)
function UI.popup(text: string, amount: number, color: Color3, rank: number?, note: string?)
	addNews({ text = text, amount = amount, color = color, rank = rank or 1, note = note })
end

-- (26 Dec) something went into the bag: the sound and the flying cash. The sum stands on the loot card already
function UI.gotLoot(amount: number)
	Audio.ui("Cash")
	RewardFx.cash(amount)
end

function UI.levelUp(level: number, reward: number)
	addNews({ text = "", amount = reward, color = Pack.MONEY, rank = 2, level = level })
end

showPopup = function(text: string, amount: number, color: Color3)
	local holder: Frame = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.62), Size = UDim2.fromOffset(500, 70), Parent = popupHolder })
	local stay = POPUP_STAY
	local paid = color == Theme.Money and EYE.word -- (pale green on a pale evening sky was not seen)
	local main = label({ Text = text, TextSize = 34, Font = Enum.Font.GothamBlack, TextColor3 = paid or color, Size = UDim2.new(1, 0, 0, 40), Parent = holder })
	local edge = new("UIStroke", { Color = Pack.INK, Thickness = if UI.isTouch then 3 else 4, Parent = main })
	local money = label({ Text = if amount > 0 then "+" .. formatCash(amount) else "", TextSize = 24, Font = Enum.Font.GothamBlack, TextColor3 = paid or Theme.Money, Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 28), Parent = holder })
	money.Visible = amount > 0 -- (a popup with nothing paid: just the words)
	-- (26 Nov) money in: the coin sound. Only money-coloured popups (pay, delivery, heist, paycheck): cut-ups are
	-- coloured by kind and already have Audio.cutUp
	if amount > 0 and color == Theme.Money then
		Audio.ui("Cash")
		RewardFx.cash(amount)
		UI.shine(money, 0.12, 0.5)
		task.delay(0.35, coinsFrom, money)
	end
	local moneyEdge = new("UIStroke", { Color = Pack.INK, Thickness = 3, Parent = money })
	main.TextSize = 50
	tween(main, 0.25, { TextSize = 34 }, Enum.EasingStyle.Back)
	tween(holder, stay + 0.7, { Position = UDim2.fromScale(0.5, 0.52) }, Enum.EasingStyle.Quad)
	task.delay(stay, function()
		for _, t in { main, money } do
			tween(t, 0.3, { TextTransparency = 1 })
		end
		for _, s in { edge, moneyEdge } do
			tween(s, 0.22, { Transparency = 1 })
		end
	end)
	task.delay(stay + 0.35, function()
		holder:Destroy()
	end)
end

-- Big "LEVEL UP" banner (shown over everything, even the garage)
local levelUpFrame: any = nil
local levelUp = { level = 0, reward = 0, at = -9 }
showLevel = function(level: number, reward: number)
	levelUp = { level = level, reward = reward, at = os.clock() }
	if levelUpFrame then
		levelUpFrame:Destroy()
	end
	local pay = if reward > 0 then "+" .. formatCash(reward) else nil
	levelUpFrame = Pack.band(gui, "LEVEL " .. level .. "!", pay, "grey", if UI.isTouch then 0.42 else 0.34, 2.2)
	levelUpFrame.Size = if UI.isTouch then UDim2.fromOffset(300, 58) else UDim2.fromOffset(740, 118) -- (clear of the goal under the map)
	for _, w in levelUpFrame:GetChildren() do
		if w:IsA("TextLabel") and w.Text == pay then
			w.TextColor3 = Pack.MONEY
		end
	end
	UI.flash(Theme.Accent2)
	Audio.ui("LevelUp") -- (26 Nov: the night-drive stinger; the music steps back under it)
end

-- (27 Dec) the police banner (YOU ARE A CRIMINAL, BUSTED) stood on top of the LEVEL band: news waits while it is up, and a level
-- that nobody had time to read comes back after it
function UI.setBigWords(on: boolean)
	UI.bigWords = on
	if on and levelUpFrame and levelUpFrame.Parent then
		levelUpFrame:Destroy()
		levelUpFrame = nil
		if os.clock() - levelUp.at < 1.3 then
			addNews({ text = "", amount = levelUp.reward, color = Pack.MONEY, rank = 2, level = levelUp.level })
		end
	end
end

-- (24 Nov) a popup or a toast is on screen: the new-player guide's hint waits (never stacked)
function UI.messageShowing(): boolean
	return newsUp or (popupHolder ~= nil and popupHolder:FindFirstChildOfClass("Frame") ~= nil) or (toast ~= nil and toast.Visible and toast.TextTransparency < 0.5)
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
