--[[
	MainMenu (client)
	The Myanmar City main menu in the approved look (owner, 24 Dec 2026, "Ok good"; vault "City Legends/2026-12-24 Myanmar
	City GUI - built.md"): the logo and slanted bars over the live city, and one window at a time on top.

	  * DRIVE: back to driving, or your car out (a new player: CLAIM CAR, the pick of 3 starter cars; the pick is the
	    server's). CARS: the HUD's garage. JOBS, HOUSES, SHOP: windows. Under them Map, Goals (the GOALS screen), Settings
	    and More (dealer, rewards, daily streak, chauffeur, leaderboard, photo mode, plates, put the car away).
	  * This file: opening and closing, the windows, keys, the map and the settings. The pages: MenuPages.lua and
	    MenuShop.lua (they get `M`, below). The look: PackKit.lua.
	  * Cheap when shut: the front and the windows are built when they open and destroyed when they close; the once-a-second
	    refresh and the key listener only live while the menu is open.

	It opens from the HUD's Menu tile (no extra key, owner) and as the start screen. While it's open the game runs on and
	your car is braked and held (Driving.menuHold); the other screens under it are hidden and come back when it closes.
	Keys inside it: Enter select, arrows move, Q / E the next page, Backspace back; gamepad A / B / LB / RB.
]]

local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Strings = require(Shared:WaitForChild("Strings"))
local Cars = require(Shared:WaitForChild("Cars"))
local TravelSpots = require(Shared:WaitForChild("TravelSpots"))
local MapPlaces = require(Shared:WaitForChild("MapPlaces"))
local IsleLayout = require(Shared:WaitForChild("IsleLayout"))

local UI = require(script.Parent:WaitForChild("UI"))
local Windows = require(script.Parent:WaitForChild("Windows"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local Activities = require(script.Parent:WaitForChild("Activities"))
local Minimap = require(script.Parent:WaitForChild("Minimap"))
local WorldFx = require(script.Parent:WaitForChild("WorldFx"))
local Weather = require(script.Parent:WaitForChild("Weather"))
local LookFx = require(script.Parent:WaitForChild("LookFx"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))
local DayCycle = require(script.Parent:WaitForChild("DayCycle"))
local MenuArt = require(script.Parent:WaitForChild("MenuArt"))
local CarUpgrades = require(script.Parent:WaitForChild("CarUpgrades"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local MenuPages = require(script.Parent:WaitForChild("MenuPages")) :: any
local MenuShop = require(script.Parent:WaitForChild("MenuShop")) :: any
local SidePage = require(script.Parent:WaitForChild("SidePage")) :: any

local MainMenu = {}
-- (19 Nov) the STORE's measuring and its "!" (OffersClient): ("tab") the tab shown, ("prompted", key) a buy window
MainMenu.onStore = nil :: ((string, string?) -> ())?

local player = Players.LocalPlayer

-- the design sizes (PackKit): PC 900 high, phones 390 high. (19 Nov, owner: "the mobile interface is bad") phones have
-- their own numbers, so nothing on them is small
local PHONE = Pack.phone
local new, text = Pack.new, Pack.text
local WHITE, GOLD, INK = Pack.WHITE, Pack.GOLD, Pack.INK
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local function q(pc: number, ph: number): number
	return if PHONE then ph else pc
end

---------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------
local calm = GuiService.ReducedMotionEnabled
local function tween(inst: Instance, t: number, props: { [string]: any }, style: Enum.EasingStyle?)
	local tw = TweenService:Create(inst, TweenInfo.new(if calm then 0 else t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function hoverSound()
	Audio.play("tick", 0.1, 2.3)
end
local function selectSound()
	Audio.click()
end
local function onGamepad(): boolean
	return string.sub(UserInputService:GetLastInputType().Name, 1, 7) == "Gamepad"
end
local function onTouch(): boolean
	return not onGamepad() and (UI.isTouch or UserInputService:GetLastInputType() == Enum.UserInputType.Touch)
end

---------------------------------------------------------------------
-- State
---------------------------------------------------------------------
type Api = {
	getData: () -> any,
	refresh: () -> any,
	drive: (string) -> (),
	travel: (string) -> { ok: boolean, message: string? },
	claim: (string) -> { ok: boolean, message: string?, data: any },
	settings: { [string]: any },
	saveSettings: () -> (),
	openGoals: () -> (),
	openMarket: () -> (),
	openPhoto: () -> (),
	openCars: (() -> ())?,
	side: (string, boolean?) -> (), -- (27 Dec) a side picked; true: only tell the server
	onClosed: (() -> ())?,
}
local api: Api? = nil

local gui: ScreenGui? = nil
local root: Frame
local front: Frame? = nil -- the logo and the bars
local win: any = nil -- the open window (PackKit.window), on top of the front
local winBack: (() -> ())? = nil -- where its X goes, if not to the front
local winName = "" -- JOBS, HOUSES or STORE: the pages Q / E step through
local winTab: ((number) -> ())? = nil -- Q / E inside a window (the settings)
local direct = false -- opened straight from the HUD's Shop or Jobs tile: the X closes the menu
local isOpen = false
local startMode = false -- the start screen: no car yet (nothing to go back to)
local openedAt = 0
local TAB_PITCH = { JOBS = 1.12, HOUSES = 1.26, STORE = 1.5 } -- (A minor pentatonic steps over CL_Tab's E)
local TABS = { "JOBS", "HOUSES", "STORE" }

-- what keeps a page in step (once a second while it's open): the front's, and the open window's
local frontRefresh: { () -> () } = {}
local winRefresh: { () -> () } = {}
local function onRefresh(f: () -> ())
	table.insert(if win then winRefresh else frontRefresh, f)
	f()
end
local function refreshNow()
	for _, f in if win then winRefresh else frontRefresh do
		f()
	end
end

-- (26 Nov, TDS study: a window's cards build in top-left to bottom-right, ~40 ms apart) each card grows from 0.92
local function enterCards(page: Instance?)
	if not page or calm then
		return
	end
	task.defer(function()
		local list = {}
		for _, c in page:GetChildren() do
			if c:IsA("GuiObject") and c.Visible and c.AbsoluteSize.X > 40 and c.AbsoluteSize.Y > 30 then
				table.insert(list, c)
			end
		end
		table.sort(list, function(a, b)
			local pa, pb = a.AbsolutePosition, b.AbsolutePosition
			return pa.Y + pa.X * 0.5 < pb.Y + pb.X * 0.5
		end)
		for i, c in list do
			if i > 14 then
				break -- (a long list: the first screenful is enough)
			end
			-- (the cards' own UIScale, the press one, if they have it: two UIScales on one frame don't add up)
			local s = c:FindFirstChildOfClass("UIScale")
			if not s then
				local ns = Instance.new("UIScale")
				ns.Name = "EnterScale"
				ns.Parent = c
				s = ns
			end
			local sc = s :: UIScale
			sc.Scale = 0.92
			task.delay((i - 1) * 0.04, function()
				tween(sc, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
			end)
		end
	end)
end

-- keyboard / gamepad: the things you can move between on the front or in the open window
type Focus = { button: GuiButton, activate: () -> (), look: ((boolean) -> ())? }
local focusList: { Focus } = {}
local frontFocus: { Focus } = {}
local focused: Focus? = nil

-- quiet = chosen, but not shown as chosen (what Enter presses before you move)
local function setFocus(f: Focus?, quiet: boolean?)
	local was = focused
	if was and was ~= f and was.button.Parent and was.look then
		was.look(false)
	end
	focused = f
	if f and f.button.Parent then
		-- (only for a gamepad: with a keyboard Roblox's own UI navigation would take the arrows)
		if onGamepad() then
			GuiService.SelectedObject = f.button
		end
		if f.look and not quiet and not onTouch() then
			f.look(true)
		end
	end
end

-- the look of the chosen card: a gold frame, and it comes forward a little
local function cardLook(b: GuiButton): (boolean) -> ()
	local edge: UIStroke? = nil
	return function(on: boolean)
		if on and not edge then
			edge = new("UIStroke", { Name = "FocusStroke", Color = GOLD, Thickness = q(5, 2.5), LineJoinMode = Enum.LineJoinMode.Miter, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = b })
		end
		if edge then
			edge.Enabled = on
		end
		local s = b:FindFirstChildOfClass("UIScale")
		if s then
			tween(s, 0.12, { Scale = if on then 1.025 else 1 })
		end
	end
end

-- (2026-11-04) a double tap ran it twice (DRIVE asked for the car twice): not once the menu is shutting, and not the same
-- press again
local function press(b: GuiButton, activate: () -> (), again: number?)
	local lastPress = 0
	b.Activated:Connect(function()
		if not isOpen or os.clock() - lastPress < (again or 0.35) then
			return
		end
		lastPress = os.clock()
		selectSound()
		activate()
	end)
end

local function focusable(b: GuiButton, activate: () -> (), look: ((boolean) -> ())?): Focus
	local f: Focus = { button = b, activate = activate, look = look or cardLook(b) }
	table.insert(focusList, f)
	b.MouseEnter:Connect(function()
		if focused ~= f then
			hoverSound()
		end
		setFocus(f)
	end)
	b.SelectionGained:Connect(function()
		setFocus(f)
	end)
	press(b, activate)
	return f
end

-- the nearest focusable in a direction (arrow keys)
local function moveFocus(dir: Vector2)
	local cur = focused
	if not cur or not cur.button.Parent then
		setFocus(focusList[1])
		return
	end
	local c0 = cur.button.AbsolutePosition + cur.button.AbsoluteSize / 2
	local best, bestScore = nil, math.huge
	for _, f in focusList do
		if f ~= cur and f.button.Parent and f.button.Visible and f.button:IsDescendantOf(root) then
			local c = f.button.AbsolutePosition + f.button.AbsoluteSize / 2
			local d = c - c0
			local along = d.X * dir.X + d.Y * dir.Y
			if along > 4 then
				local across = math.abs(d.X * dir.Y - d.Y * dir.X)
				local score = along + across * 2
				if score < bestScore then
					best, bestScore = f, score
				end
			end
		end
	end
	if best then
		hoverSound()
		setFocus(best)
	end
end

local function data(): any
	return if api then api.getData() else {}
end

local function ownedList(): { string }
	local list = {}
	for _, id in data().Owned or {} do
		if Cars.ById[id] then
			table.insert(list, id)
		end
	end
	return list
end

-- how many of the cars on sale you own (retired ones you keep don't count towards the total)
local function ownedOnSale(): number
	local n = 0
	for _, id in ownedList() do
		if Cars.forSale(id) then
			n += 1
		end
	end
	return n
end

local function claimed(): boolean
	return data().Claimed ~= false
end

-- where you are now (car, on foot, or the camera)
local function here(): Vector3
	local model = Driving.getModel()
	if model and model.PrimaryPart then
		return model.PrimaryPart.Position
	end
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if hrp then
		return hrp.Position
	end
	return workspace.CurrentCamera.Focus.Position
end

---------------------------------------------------------------------
-- Windows: one at a time, over the front. Built when opened, destroyed when closed
---------------------------------------------------------------------
local closeMenu: () -> ()
local goBack: () -> ()
local M: any = {} -- what the pages get (filled in below)

-- takes the open window away (nothing comes back by itself)
local function dropWindow()
	local w = win
	if not w then
		return
	end
	GuiService.SelectedObject = nil
	setFocus(nil)
	win, winBack, winTab, winName = nil, nil, nil, ""
	table.clear(winRefresh)
	w.back:Destroy()
end

local function openWindow(title: string, back: (() -> ())?, name: string?): any
	if not win then
		frontFocus = focusList
	end
	dropWindow()
	-- (its own sound, not on the menu's own opening)
	if os.clock() - openedAt > 0.2 then
		Audio.ui("Tab", TAB_PITCH[name or ""] or 1)
	end
	setFocus(nil)
	focusList = {}
	if front then
		front.Visible = false
	end
	local w = Pack.open(root, title, function()
		goBack()
	end)
	win, winBack, winName = w, back, name or ""
	-- (a gamepad starts on the page's first button)
	task.defer(function()
		if win == w and not focused then
			setFocus(focusList[1], true)
		end
	end)
	return w
end

local function closeWindow()
	dropWindow()
	focusList = frontFocus
	if front then
		front.Visible = true
	end
	setFocus(focusList[1], true)
	refreshNow()
end

---------------------------------------------------------------------
-- The map
---------------------------------------------------------------------
-- Monaco's middle (world x, z); Yangon's when it is in the place (build step 9)
local MAP_CENTRE = if Config.activeMap() == "Yangon" then Vector2.new(34500, 31000) else Vector2.new(14300, 250)

local ICON_COLOR: { [string]: Color3 } = {
	dealership = GOLD,
	customs = Color3.fromRGB(255, 140, 60),
	bank = Color3.fromRGB(80, 220, 130),
	tower = Color3.fromRGB(170, 140, 255),
	hotel = Color3.fromRGB(255, 196, 120),
	rewards = Color3.fromRGB(255, 200, 90),
	gems = Color3.fromRGB(110, 205, 255),
	realty = Color3.fromRGB(255, 214, 120),
	home = Color3.fromRGB(120, 255, 200),
	race = Color3.fromRGB(255, 110, 60),
	delivery = Color3.fromRGB(226, 186, 120),
	beach = Color3.fromRGB(255, 220, 100),
	stadium = Color3.fromRGB(140, 220, 140),
	palace = Color3.fromRGB(214, 196, 255),
	harbour = Color3.fromRGB(110, 186, 255),
	lookout = Color3.fromRGB(190, 210, 170),
	fuel = Color3.fromRGB(120, 200, 255),
	service = Color3.fromRGB(255, 170, 90),
	police = Color3.fromRGB(70, 130, 255),
	taxi = Color3.fromRGB(240, 190, 60),
}
local function venueIcon(parent: Instance, kind: string, size: number): ImageButton
	local k2 = table.find(MenuArt.venues2, kind)
	local k = k2 or table.find(MenuArt.venues, kind) or 1
	local b: ImageButton = new("ImageButton", {
		AutoButtonColor = false,
		BackgroundColor3 = (ICON_COLOR[kind] or MapPlaces.COLOR[kind] or Color3.fromRGB(110, 116, 124)):Lerp(Pack.DARK, 0.5), -- (dull: the white sign reads, the map stays calm)
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		Image = "",
		Parent = parent,
	})
	new("UIStroke", { Color = INK, Thickness = q(4, 2), LineJoinMode = Enum.LineJoinMode.Miter, Parent = b })
	new("ImageLabel", {
		Name = "Sign",
		BackgroundTransparency = 1,
		Image = if k2 then MenuArt.menu_venues2 else MenuArt.menu_venues,
		ImageRectOffset = Vector2.new((k - 1) * 64, 0),
		ImageRectSize = Vector2.new(64, 64),
		ImageColor3 = WHITE,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.86, 0.86),
		Parent = b,
	})
	local own = ({ police = "shield", taxi = "cars" } :: any)[kind] or MapPlaces.ICON[kind] -- (26 Dec: signs from the kit, the picture row has none)
	if own then
		b.Sign:Destroy()
		Pack.icon(own, size * 0.72, { Name = "Sign", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = b })
	end
	local cell = MapPlaces.CELL[kind] -- (1 Jan 2027: pagoda, bridge, hall, park)
	if cell then
		b.Sign.Image = MapPlaces.SHEET
		b.Sign.ImageRectOffset = Vector2.new(cell * 128, 0)
		b.Sign.ImageRectSize = Vector2.new(128, 128)
	end
	return b
end

local function timeOfDay(): string
	local h = Lighting.ClockTime
	if h >= 5 and h < 10.5 then
		return "Morning"
	elseif h >= 10.5 and h < 16 then
		return "Noon"
	elseif h >= 16 and h < 19.6 then
		return "Evening"
	end
	return "Night"
end

local function district(): string
	local p = here()
	local best, bestD = if Config.activeMap() == "Yangon" then "Yangon" else "Riviera Bay", math.huge
	for _, s in TravelSpots.list() do
		if s.icon ~= "race" and s.icon ~= "delivery" and s.icon ~= "fuel" and s.icon ~= "service" then
			local d = (Vector3.new(s.cf.Position.X, 0, s.cf.Position.Z) - Vector3.new(p.X, 0, p.Z)).Magnitude
			if d < bestD then
				best, bestD = s.name, d
			end
		end
	end
	return best
end

-- the page: symbols, a card, fast travel and waypoints
local function openWorldMap()
	local w = openWindow("MAP")
	local page = w.page
	local gap, cardW = q(16, 8), q(380, 216)
	local paneW, paneH = w.w - cardW - gap, w.h
	-- when, the weather, the nearest place
	local when = text("", q(26, 12.5), q(7, 3.4), { Name = "When", TextXAlignment = RIGHT, TextTruncate = Enum.TextTruncate.AtEnd, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(112, 60), 0, q(36, 15)), Size = UDim2.new(1, -w.free - q(112, 60), 0, q(36, 18)), ZIndex = 3, Parent = w.frame })
	local pane = new("Frame", { Name = "Pane", BackgroundColor3 = Color3.fromRGB(14, 34, 58), BorderSizePixel = 0, Active = true, Size = UDim2.fromOffset(paneW, paneH), ClipsDescendants = true, Parent = page })
	-- the drawing goes with the page
	local map = new("Frame", { Name = "MapDrawing", BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 0), Parent = pane })
	local zoom = new("UIScale", { Name = "Zoom", Parent = map })
	pcall(Minimap.drawWhole, map)
	local layer = new("Frame", { Name = "Symbols", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = pane })
	Pack.piece("edge", nil, { Name = "Edge", Size = UDim2.fromScale(1, 1), ZIndex = 40, Parent = pane })
	new("UIStroke", { Color = Pack.INK, Thickness = 1, LineJoinMode = Enum.LineJoinMode.Miter, Parent = pane }) -- (the pane's own colour peeped out on a turned window)
	local cx, cz = MAP_CENTRE.X, MAP_CENTRE.Y
	local p0 = here()
	if p0.X > 10000 then
		cx, cz = p0.X, p0.Z
	end
	local scale = q(0.08, 0.055) -- (24 Dec: about 3 km across: 0.18 / 0.12 opened on a map with one sign on it)
	local maxScale = q(0.9, 0.6)
	-- filters
	local show = { venue = true, race = true, job = true }
	local function groupOf(s: TravelSpots.Spot): string
		return if s.icon == "race" then "race" elseif s.icon == "delivery" then "job" else "venue"
	end
	local spots = table.clone(TravelSpots.list())
	local homeLot = player:GetAttribute("HouseLot")
	if homeLot then
		-- your house (the server knows where) (2026-11-04: from the lot list; it looked for a "Houses"
		-- folder that isn't there, and the house itself may not be streamed in)
		for _, lot in IsleLayout.lots() do
			if lot.id == homeLot then
				table.insert(spots, { id = "home", name = "Your House", icon = "home", info = TravelSpots.INFO.home, cf = lot.frame })
				break
			end
		end
	end
	local icons: { { b: ImageButton, s: TravelSpots.Spot, f: Focus, tag: any } } = {}
	local you = Pack.icon("up", q(38, 22), { Name = "You", ImageColor3 = GOLD, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 25, Parent = layer })
	local youTag = text("You are here", q(20, 11.5), q(6, 3.2), { Name = "YouTag", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(q(200, 120), q(26, 15)), ZIndex = 25, Parent = layer })

	-- where you're going (a parcel, a race gate, your waypoint) and what is on now (a vault open, a race, the meet, a wanted
	-- player): off the edge they wait on the rim, so you see which way
	local goal = Pack.icon("pin", q(52, 32), { Name = "Goal", ImageColor3 = GOLD, AnchorPoint = Vector2.new(0.5, 1), ZIndex = 27, Visible = false, Parent = layer })
	local LIVE = { ["$"] = "coin", R = "flag", M = "cars", G = "star", ["★"] = "star" }
	local live: { any } = {}
	local pct = text("", q(22, 12.5), q(6, 3.4), { Name = "Explored", TextXAlignment = LEFT, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, q(16, 9), 1, -q(12, 6)), Size = UDim2.fromOffset(q(340, 190), q(30, 18)), ZIndex = 41, Parent = pane })

	-- the card on the right
	local card = Pack.card(Pack.LOOK.blue, { Name = "Card", Position = UDim2.fromOffset(paneW + gap, 0), Size = UDim2.fromOffset(cardW, paneH), Parent = page })
	local pad = q(20, 10)
	local fill: Frame? = nil
	local function fillCard(s: TravelSpots.Spot?)
		if fill then
			fill:Destroy()
		end
		-- (the last card's buttons leave the arrow keys' list)
		for i = #focusList, 1, -1 do
			if not focusList[i].button.Parent then
				table.remove(focusList, i)
			end
		end
		local f = new("Frame", { Name = "Fill", BackgroundTransparency = 1, Position = UDim2.fromOffset(pad, pad), Size = UDim2.new(1, -2 * pad, 1, -2 * pad), ZIndex = 3, Parent = card })
		fill = f
		local function words(t: string, y: number, h: number, size: number, props: { [string]: any }?): any
			local l = text(t, size, size * 0.27, { TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, h), ZIndex = 4, Parent = f })
			for k, v in props or {} do
				l[k] = v
			end
			return l
		end
		if not s then
			words("Pick a place", 0, q(44, 24), q(34, 18))
			words("Tap a sign on the map: see what's there, travel to it or set a waypoint.\n\nDrag to move, + and - to zoom.", q(56, 30), q(300, 170), q(22, 13))
			return
		end
		local ic = venueIcon(f, s.icon, q(76, 38))
		ic.AnchorPoint = Vector2.zero
		ic.Position = UDim2.fromOffset(q(4, 2), q(4, 2))
		ic.Active = false
		ic.Selectable = false
		ic.ZIndex = 4
		ic.Sign.ZIndex = 5
		words(s.name, 0, q(84, 42), q(30, 16), { Position = UDim2.fromOffset(q(96, 49), 0), Size = UDim2.new(1, -q(96, 49), 0, q(84, 42)), TextYAlignment = Enum.TextYAlignment.Center })
		words(s.info, q(100, 50), q(110, 48), q(21, 12.5))
		local d = (Vector3.new(s.cf.Position.X, 0, s.cf.Position.Z) - Vector3.new(here().X, 0, here().Z)).Magnitude
		words(UI.distText(d) .. " away", q(220, 100), q(32, 18), q(24, 14), { TextColor3 = Color3.fromRGB(200, 210, 232) })
		local status = words("", q(262, 120), q(70, 34), q(21, 12), { TextColor3 = Color3.fromRGB(255, 138, 138) })
		if ((player:GetAttribute("Wanted") :: number?) or 0) > 0 then
			status.Text = "Lose the police first"
		end
		local h = q(76, 46)
		if s.look then -- (a sight: drive there)
			local way, wayWord = Pack.button("gold", "SET WAYPOINT", q(28, 15), { Name = "Way", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, h), ZIndex = 4, Parent = f })
			focusable(way, function()
				Minimap.setWaypoint(s.cf.Position)
				UI.toast("Waypoint: " .. s.name .. " (on your map)", GOLD)
				wayWord.Text = "WAYPOINT SET"
			end)
			return
		end
		local go, goWord = Pack.button("gold", "FAST TRAVEL", q(32, 17), { Name = "Go", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -h - q(12, 7)), Size = UDim2.new(1, 0, 0, h), ZIndex = 4, Parent = f })
		local way, wayWord = Pack.button("dark", "SET WAYPOINT", q(28, 15), { Name = "Way", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, h), ZIndex = 4, Parent = f })
		focusable(go, function()
			if not api then
				return
			end
			goWord.Text = "TRAVELLING..."
			local result = api.travel(s.id)
			if result.ok then
				closeMenu()
			elseif f.Parent then
				goWord.Text = "FAST TRAVEL"
				status.Text = result.message or "Can't travel now"
				Audio.ui("Error")
			end
		end)
		focusable(way, function()
			Minimap.setWaypoint(s.cf.Position)
			UI.toast("Waypoint: " .. s.name .. " (on your map)", GOLD)
			wayWord.Text = "WAYPOINT SET"
		end)
	end
	fillCard(nil)

	local iconSize = q(46, 30)
	for _, s in spots do
		local b = venueIcon(layer, s.icon, iconSize)
		b.ZIndex = 21
		b.Sign.ZIndex = 22
		-- (keyboard and gamepad move between the signs too)
		local f = focusable(b, function()
			fillCard(s)
		end, function(on: boolean)
			b.ZIndex = if on then 23 else 21
			b.Sign.ZIndex = b.ZIndex + 1
			tween(b, 0.1, { Size = UDim2.fromOffset(iconSize * (if on then 1.3 else 1), iconSize * (if on then 1.3 else 1)) })
		end)
		-- (1 Jan 2027) a landmark's or mall's name under its sign, where there is room
		local tag: any = nil
		if s.big ~= nil then
			tag = text(s.name, q(17, 10.5), q(5, 2.8), { Name = "Name", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(q(230, 130), q(22, 13)), ZIndex = 20, Visible = false, Parent = layer })
		end
		table.insert(icons, { b = b, s = s, f = f, tag = tag })
	end
	local ranked = {} -- (your house, the landmarks, what you do there, the jobs, the small sights)
	for rank = 1, 4 do
		for _, it in icons do
			local r = if it.s.big or it.s.id == "home" or it.s.icon == "police" then 1 elseif it.s.look then 4 elseif it.s.icon == "delivery" then 3 else 2
			if r == rank then
				table.insert(ranked, it)
			end
		end
	end
	local named = {} -- (the big names first)
	for _, big in { true, false } do
		for _, it in icons do
			if it.tag and it.s.big == big then
				table.insert(named, it)
			end
		end
	end

	local function redraw()
		if not pane.Parent then
			return
		end
		zoom.Scale = scale
		map.Position = UDim2.fromOffset(-cx * scale + paneW / 2, -cz * scale + paneH / 2)
		Minimap.sharpen(map, cx, cz, paneW / scale) -- (2026-11-19) sharp tiles when zoomed in
		local function put(g: GuiObject, p: Vector3): boolean
			local x, y = (p.X - cx) * scale + paneW / 2, (p.Z - cz) * scale + paneH / 2
			g.Position = UDim2.fromOffset(x, y)
			return x > -20 and x < paneW + 20 and y > -20 and y < paneH + 20
		end
		for _, it in icons do
			local on = put(it.b, it.s.at or it.s.cf.Position)
			it.b.Visible = on and show[groupOf(it.s)] ~= false
		end
		-- (1 Jan 2027) signs never lie on each other: the first in `ranked` stays, the next comes when you zoom in
		for i, it in ranked do
			local a = it.b.Position
			for k = 1, if it.b.Visible then i - 1 else 0 do
				local o = ranked[k].b
				if o.Visible and math.abs(o.Position.X.Offset - a.X.Offset) < iconSize * 1.08 and math.abs(o.Position.Y.Offset - a.Y.Offset) < iconSize * 1.08 then
					it.b.Visible = false
					break
				end
			end
		end
		-- names: only where no other sign or name lies
		local laid: { Rect } = {}
		for _, it in named do
			local x, y = it.b.Position.X.Offset, it.b.Position.Y.Offset + iconSize / 2 + q(3, 1.5)
			local w2, h2 = #it.s.name * q(4.9, 2.9) + q(4, 2), q(22, 13)
			local free = it.b.Visible and x - w2 > 0 and x + w2 < paneW and y + h2 < paneH
			if free then
				for _, o in icons do
					local at = o.b.Position
					if o ~= it and o.b.Visible and math.abs(at.X.Offset - x) < w2 + iconSize / 2 and at.Y.Offset + iconSize / 2 > y and at.Y.Offset - iconSize / 2 < y + h2 then
						free = false
						break
					end
				end
			end
			if free then
				for _, r in laid do
					if x - w2 < r.Max.X and x + w2 > r.Min.X and y < r.Max.Y and y + h2 > r.Min.Y then
						free = false
						break
					end
				end
			end
			it.tag.Visible = free
			if free then
				it.tag.Position = UDim2.fromOffset(x, y)
				table.insert(laid, Rect.new(x - w2, y, x + w2, y + h2))
			end
		end
		local p = here()
		local onYou = put(you, p)
		you.Visible = onYou
		-- (24 Dec) under your arrow, or over it when a sign lies there, or not at all: never on a sign
		local yx, yy, tall = you.Position.X.Offset, you.Position.Y.Offset, q(26, 15)
		local function free(y: number): boolean
			for _, it in icons do
				local at = it.b.Position
				if it.b.Visible and math.abs(at.X.Offset - yx) < q(66, 38) + iconSize / 2 and math.abs(at.Y.Offset - y) < (tall + iconSize) / 2 then
					return false
				end
			end
			return true
		end
		local under, over = yy + q(18, 11) + tall / 2, yy - q(18, 11) - tall / 2
		local tagY = if free(under) then under elseif free(over) then over else nil
		youTag.Visible = onYou and tagY ~= nil
		youTag.Position = UDim2.fromOffset(yx, (tagY or under) - tall / 2)
		local look = workspace.CurrentCamera.CFrame.LookVector
		local model = Driving.getModel()
		if model and model.PrimaryPart then
			look = model.PrimaryPart.CFrame.LookVector
		end
		you.Rotation = math.deg(math.atan2(look.X, -look.Z))
		local function rim(g: GuiObject, at: Vector3)
			put(g, at)
			local m = q(26, 16)
			g.Position = UDim2.fromOffset(math.clamp(g.Position.X.Offset, m, paneW - m), math.clamp(g.Position.Y.Offset, m * 2, paneH - m))
			g.Visible = true
		end
		local to = Activities.getTarget() or Minimap.getWaypoint()
		if to then
			rim(goal, to)
		else
			goal.Visible = false
		end
		for _, g in live do
			g:Destroy()
		end
		table.clear(live)
		for i, e in Minimap.liveEvents() do
			if i <= 10 then
				local g = Pack.icon(LIVE[e.glyph] or "flag", q(36, 22), { Name = "Live", ImageColor3 = e.color, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 26, Parent = layer })
				rim(g, e.pos)
				table.insert(live, g)
			end
		end
	end
	-- drag and zoom (the connections go with the page)
	local conns: { RBXScriptConnection } = {}
	page.Destroying:Connect(function()
		for _, c in conns do
			c:Disconnect()
		end
	end)
	local dragging: Vector2? = nil
	local from: Vector2?, far = nil, 0
	Pack.drag(pane, function(p: Vector2, first: boolean)
		if first then
			from, far = p, 0
		elseif from then
			far = math.max(far, (p - from).Magnitude)
		end
		if dragging and not first then
			local d = (p - dragging) / (w.scale.Scale * scale)
			cx -= d.X
			cz -= d.Y
			redraw()
		end
		dragging = if first or dragging then p else nil
	end, function()
		dragging = nil
		-- (24 Dec) phones: the signs are 29 px, a finger needs 44: a tap beside one takes the nearest sign within 23 px
		if PHONE and from and far < 8 then
			local k = w.scale.Scale
			local at = (from - pane.AbsolutePosition) / k
			local best: any, bestD = nil, 23 / k
			for _, it in icons do
				local d = (Vector2.new(it.b.Position.X.Offset, it.b.Position.Y.Offset) - at).Magnitude
				if it.b.Visible and d < bestD then
					best, bestD = it, d
				end
			end
			if best then
				setFocus(best.f, true)
				selectSound()
				best.f.activate()
			end
		end
		from = nil
	end)
	table.insert(conns, UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			local m = Pack.at(pane, UserInputService:GetMouseLocation())
			local a, s = pane.AbsolutePosition, pane.AbsoluteSize
			if m.X >= a.X and m.Y >= a.Y and m.X <= a.X + s.X and m.Y <= a.Y + s.Y then
				scale = math.clamp(scale * (if input.Position.Z > 0 then 1.2 else 1 / 1.2), Minimap.fitScale(paneW), maxScale)
				redraw()
			end
		end
	end))
	-- two fingers: zoom (phones)
	local pinch = scale
	pane.TouchPinch:Connect(function(_, by: number, _, state: Enum.UserInputState)
		dragging = nil
		if state == Enum.UserInputState.Begin then
			pinch = scale
		end
		scale = math.clamp(pinch * by, Minimap.fitScale(paneW), maxScale)
		redraw()
	end)
	local side = q(64, 46)
	for k, name in { "+", "-", "me" } do
		local b = Pack.button("dark", if k == 3 then "" else name, q(44, 25), { Name = "Zoom" .. k, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(16, 8), 0, q(16, 8) + (k - 1) * (side + q(10, 6))), Size = UDim2.fromOffset(side, side), ZIndex = 41, Parent = pane })
		if k == 3 then
			Pack.icon("up", q(34, 20), { ImageColor3 = GOLD, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 42, Parent = b })
		end
		press(b, function()
			if k == 3 then
				local p = here()
				cx, cz = p.X, p.Z
			else
				scale = math.clamp(scale * (if k == 1 then 1.3 else 1 / 1.3), Minimap.fitScale(paneW), maxScale)
			end
			redraw()
		end, 0.05)
	end
	-- the filters: gold = shown
	local fw = q(150, 74)
	for k, f in { { "venue", "Places" }, { "race", "Races" }, { "job", "Jobs" } } do
		local key = f[1]
		local b, word = Pack.button("pick", f[2], q(25, 13.5), { Name = f[2], Position = UDim2.fromOffset(q(16, 8) + (k - 1) * (fw + q(10, 5)), q(16, 8)), Size = UDim2.fromOffset(fw, q(56, 46)), ZIndex = 41, Parent = pane })
		press(b, function()
			show[key] = not show[key]
			Pack.paint(b, if show[key] then "pick" else "dark")
			word.TextColor3 = if show[key] then WHITE else Color3.fromRGB(176, 181, 188)
			redraw()
		end, 0.05)
	end
	task.defer(redraw)
	onRefresh(function()
		local seen = Minimap.exploredPct()
		pct.Text = if seen then string.format("EXPLORED %.1f%%", seen) else ""
		when.Text = timeOfDay() .. "  ·  " .. (if Weather.isRaining() then "Rain" else "Clear") .. "  ·  " .. district()
		if not dragging then
			redraw()
		end
	end)
end

---------------------------------------------------------------------
-- Settings: the kinds on the left, one kind's rows on the right
---------------------------------------------------------------------
local CATS = { "GENERAL", "GRAPHICS", "CAMERA", "DRIVING", "SOUND" }
local CAT_OF = {
	["LANGUAGE"] = "GENERAL",
	["YOUR CAR"] = "GENERAL",
	["MAP"] = "GENERAL",
	["ON SCREEN"] = "GENERAL",
	["GRAPHICS"] = "GRAPHICS",
	["CAMERA"] = "CAMERA",
	["DRIVING"] = "DRIVING",
	["SOUND"] = "SOUND",
}
local fillSettings: (any, string) -> Frame

local function openSettings()
	local w = openWindow("SETTINGS")
	local gap = q(8, 6)
	local colW = q(300, 150)
	local h = math.floor((w.h - gap * (#CATS - 1)) / #CATS)
	if not PHONE then
		h = math.min(h, 74)
	end
	local bars: { [string]: any } = {}
	local shown: Frame? = nil
	local at = ""
	local function pick(cat: string)
		if cat == at then
			return
		end
		at = cat
		for name, b in bars do
			Pack.paint(b[1], if name == cat then "slant_pick" else "slant_dark")
			b[1].SliceScale = h / 128
			b[2].TextColor3 = WHITE
		end
		if shown then
			shown:Destroy()
		end
		shown = fillSettings(w, cat)
	end
	for i, name in CATS do
		local b, word = Pack.slant("dark", name, q(30, 16), { Name = name, Position = UDim2.fromOffset(0, (i - 1) * (h + gap)), Size = UDim2.fromOffset(colW, h), Parent = w.page })
		bars[name] = { b, word }
		focusable(b, function()
			pick(name)
		end, function(on: boolean)
			tween(b, 0.12, { Position = UDim2.fromOffset(if on then q(10, 0) else 0, (i - 1) * (h + gap)) })
		end)
	end
	pick(CATS[1])
	winTab = function(dir: number)
		local i = table.find(CATS, at) or 1
		pick(CATS[(i - 1 + dir) % #CATS + 1])
	end
end

fillSettings = function(w: any, cat: string): Frame
	local a = api :: Api
	local st = a.settings
	local x = q(330, 162)
	local rowW = w.w - x - q(14, 7) -- (room for the scroll bar)
	local rowH = q(68, 49)
	local list = new("ScrollingFrame", {
		Name = "Rows",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(x, 0),
		Size = UDim2.new(1, -x, 1, 0),
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = q(10, 5),
		ScrollBarImageColor3 = Pack.SCROLL,
		BorderSizePixel = 0,
		Selectable = false,
		Parent = w.page,
	})
	new("UIListLayout", { Padding = UDim.new(0, q(8, 5)), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
	local order = 0
	local on = false -- (is the part of the rows we're in shown on this page?)
	local refreshers: { () -> () } = {} -- (a graphics level changes what the rows below it show)
	local function heading(t: string)
		on = CAT_OF[t] == cat
	end
	-- a row, or nil when it isn't on this page (the helpers below then do nothing)
	local function row(label: string): Frame?
		if not on then
			return nil
		end
		order += 1
		local r = new("Frame", { Name = "Row", BackgroundColor3 = Color3.fromRGB(52, 55, 61), BackgroundTransparency = 0.45, BorderSizePixel = 0, Size = UDim2.fromOffset(rowW, rowH), LayoutOrder = order, Parent = list })
		text(label, q(25, 13.5), q(7, 3.6), { Name = "Label", TextXAlignment = LEFT, TextWrapped = true, Position = UDim2.fromOffset(q(18, 9), 0), Size = UDim2.new(1, -q(490, 250), 1, 0), Parent = r })
		return r
	end
	local ctrlW, ctrlH = q(440, 228), q(52, 42)
	local function holder(r: Frame): Frame
		return new("Frame", { Name = "Control", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -q(10, 5), 0.5, 0), Size = UDim2.fromOffset(ctrlW, ctrlH), Parent = r })
	end
	-- < value >: the arrows go through the choices
	local function stepper(r: Frame, say: () -> string, step: (number) -> ())
		local h = holder(r)
		local value = text("", q(26, 14), q(7, 3.8), { Name = "Value", Position = UDim2.fromOffset(q(72, 46), 0), Size = UDim2.new(1, -2 * q(72, 46), 1, 0), Parent = h })
		local function refresh()
			value.Text = say()
		end
		table.insert(refreshers, refresh)
		for _, d in { -1, 1 } do
			local b = Pack.button("dark", "", 10, { Name = if d < 0 then "Less" else "More", AnchorPoint = Vector2.new(if d < 0 then 0 else 1, 0), Position = UDim2.fromScale(if d < 0 then 0 else 1, 0), Size = UDim2.fromOffset(q(66, 42), ctrlH), Parent = h })
			Pack.icon(if d < 0 then "left" else "right", q(26, 16), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 2, Parent = b })
			press(b, function()
				step(d)
				refresh()
				a.saveSettings()
			end, 0.05)
		end
		refresh()
	end
	-- a row of choices: two = both shown, the picked one gold; more = a stepper
	local function choices(r: Frame?, options: { string }, current: () -> string, pick: (string) -> ())
		if not r then
			return
		end
		if #options > 2 then
			stepper(r, current, function(d: number)
				local i = table.find(options, current())
				pick(options[if i then (i - 1 + d) % #options + 1 elseif d > 0 then 1 else #options])
			end)
			return
		end
		local h = holder(r)
		local buttons = {}
		local function refresh()
			local cur = current()
			for name, b in buttons do
				Pack.paint(b[1], if name == cur then "pick" else "dark")
				b[2].TextColor3 = if name == cur then Pack.ON_GOLD else WHITE
			end
		end
		table.insert(refreshers, refresh)
		local gap = q(8, 5)
		for k, name in options do
			local b, word = Pack.button("dark", name, q(24, 13.5), { Name = name, Position = UDim2.new((k - 1) / 2, (k - 1) * gap / 2, 0, 0), Size = UDim2.new(0.5, -gap / 2, 1, 0), Parent = h })
			buttons[name] = { b, word }
			press(b, function()
				pick(name)
				refresh()
				a.saveSettings()
			end, 0.05)
		end
		refresh()
	end
	-- one button; returns its word
	local function action(r: Frame?, words: string, style: string, go: (any) -> ())
		if not r then
			return
		end
		local b, word = Pack.button(style, words, q(24, 13.5), { Name = "Button", Size = UDim2.fromScale(1, 1), Parent = holder(r) })
		press(b, function()
			go(word)
		end, 0.05)
	end
	-- a slider 0..1 (`say`: its value in words, `steps`: how many stops, 20 unless given, `idle`: true = not in use now: grey, no knob)
	local function slider(r: Frame?, get: () -> number, set: (number) -> (), say: ((number) -> string)?, steps: number?, idle: (() -> boolean)?)
		if not r then
			return
		end
		local h = holder(r)
		local wordW = q(96, 54)
		local back = new("TextButton", { Name = "Slide", AutoButtonColor = false, Text = "", BackgroundTransparency = 1, Position = UDim2.fromOffset(q(14, 9), 0), Size = UDim2.new(1, -wordW - q(28, 18), 1, 0), Parent = h })
		local _, fill = Pack.bar({ AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, q(16, 9)), Parent = back }, q(4, 2))
		local knob = Pack.piece("pick", q(4, 2), { Name = "Knob", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(q(26, 17), q(46, 32)), ZIndex = 2, Parent = back })
		local value = text("", q(24, 13), q(7, 3.6), { Name = "Value", TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, wordW, 1, 0), Parent = h })
		local function show(v: number)
			local off = idle ~= nil and idle()
			fill.Size = UDim2.fromScale(if off then 0 else v, 1)
			knob.Visible = not off
			back.Visible = not off -- (an empty rail with no knob looked broken)
			value.TextTransparency = if off then 0.45 else 0
			knob.Position = UDim2.fromScale(v, 0.5)
			value.Text = if say then say(v) else tostring(math.floor(v * 100 + 0.5)) .. "%"
		end
		show(get())
		table.insert(refreshers, function()
			show(get())
		end)
		local function at(px: number)
			local v = math.clamp((px - back.AbsolutePosition.X) / back.AbsoluteSize.X, 0, 1)
			local n = steps or 20
			v = math.floor(v * n + 0.5) / n
			set(v)
			show(v)
		end
		Pack.drag(back, function(p: Vector2)
			list.ScrollingEnabled = false -- (the finger moves the knob, not the page)
			at(p.X)
		end, function()
			list.ScrollingEnabled = true
			selectSound()
			a.saveSettings()
		end)
	end

	heading("LANGUAGE")
	-- (2026-11-19) language: AUTO follows the player's Roblox language (Burmese for my-mm); switches live
	do
		local LANG = { AUTO = "auto", ENGLISH = "en", ["မြန်မာ"] = "my" }
		choices(row("Language"), { "AUTO", "ENGLISH", "မြန်မာ" }, function()
			local s = Strings.setting()
			return if s == "en" then "ENGLISH" elseif s == "my" then "မြန်မာ" else "AUTO"
		end, function(v)
			st.Lang = LANG[v]
			Strings.setLang(LANG[v])
		end)
	end

	-- (2026-11-04) reset and the camera views, first: on a phone there's no Backspace or V
	heading("YOUR CAR")
	action(row("Stuck? Back on the road"), "RESET CAR", "gold", function()
		if not Driving.isDriving() then
			UI.toast("Get in your car first")
			return
		end
		closeMenu()
		Driving.reset()
	end)
	action(row("Camera view"), string.upper(Driving.cameraMode), "dark", function(word: any)
		Driving.toggleCamera()
		word.Text = string.upper(Driving.cameraMode)
	end)

	heading("MAP")
	choices(row("Mini map"), { "ON", "OFF" }, function()
		return if Minimap.isVisible() then "ON" else "OFF"
	end, function(v)
		Minimap.setVisible(v == "ON")
		st.Minimap = { on = v == "ON", corner = (st.Minimap and st.Minimap.corner) or "TopRight" }
	end)
	local CORNERS = { ["TOP RIGHT"] = "TopRight", ["TOP LEFT"] = "TopLeft", ["BOTTOM RIGHT"] = "BottomRight", ["BOTTOM LEFT"] = "BottomLeft" }
	choices(row("Mini map spot"), { "TOP RIGHT", "TOP LEFT", "BOTTOM RIGHT", "BOTTOM LEFT" }, function()
		local c = (st.Minimap and st.Minimap.corner) or "TopRight"
		for k, v in CORNERS do
			if v == c then
				return k
			end
		end
		return "TOP RIGHT"
	end, function(v)
		Minimap.setCorner(CORNERS[v])
		st.Minimap = { on = Minimap.isVisible(), corner = CORNERS[v] }
	end)

	heading("GRAPHICS")
	-- (28 Dec) one row for it all: AUTO keeps 60 fps by itself (client/LowEnd), a level picked here stays
	choices(row("Quality"), { "AUTO", "LOW", "MEDIUM", "HIGH", "ULTRA" }, function()
		return string.upper(LowEnd.picked())
	end, function(v)
		st.Look = false -- (the level's own values; the time of day stays as you set it)
		LowEnd.choose(st, string.sub(v, 1, 1) .. string.lower(string.sub(v, 2)))
		MainMenu.applyLevel(st)
		for _, f in refreshers do
			f()
		end
	end)
	-- (owner, 2026-11-21: "add a function to disable traffic") the NPC cars on or off (Traffic watches the attribute)
	choices(row("Traffic"), { "ON", "OFF" }, function()
		return if st.Traffic == false then "OFF" else "ON"
	end, function(v)
		st.Traffic = v == "ON"
		player:SetAttribute("TrafficOff", st.Traffic == false or nil)
	end)
	-- (2026-11-18, owner: "add render distance to the settings") how far the client builds detail
	choices(row("Render distance"), { "LOW", "MEDIUM", "HIGH", "ULTRA", "MAX" }, function()
		return string.upper(MainMenu.renderDistanceOf(st))
	end, function(v)
		st.RenderDistance = string.sub(v, 1, 1) .. string.lower(string.sub(v, 2))
		MainMenu.applyRenderDistance(st)
	end)
	-- (2026-11-06) one setting of the picture, kept in the save with the rest of the look
	local function look(key: string, value: any)
		LookFx.set(key, value)
		st.Look = LookFx.save(st.Look, key, value)
	end
	local function onOff(label: string, key: string)
		choices(row(label), { "ON", "OFF" }, function()
			return if LookFx.state[key] then "ON" else "OFF"
		end, function(v)
			look(key, v == "ON")
		end)
	end
	local function pickOne(label: string, key: string)
		local options = {}
		for _, o in Config.Look.Choices[key] do
			table.insert(options, string.upper(o))
		end
		choices(row(label), options, function()
			return string.upper(LookFx.state[key])
		end, function(v)
			look(key, string.sub(v, 1, 1) .. string.lower(string.sub(v, 2)))
		end)
	end
	local function plusMinus(label: string, key: string)
		local range = Config.Look.Sliders[key]
		slider(row(label), function()
			return (LookFx.state[key] + range) / (2 * range)
		end, function(v)
			look(key, (v - 0.5) * 2 * range)
		end, function(v)
			local n = math.floor((v - 0.5) * 200 + 0.5)
			return (if n > 0 then "+" else "") .. tostring(n)
		end)
	end
	-- (owner, 27 Dec: "only like 4 times and its morning, noon, evening, night", the weather follows the game and can't be
	-- changed) AUTO = the game's own clock, the same for everybody
	local TIMES = Config.Look.Times
	choices(row("Time of day"), { "AUTO", "MORNING", "NOON", "EVENING", "NIGHT" }, function()
		for name, h in TIMES do
			if h == LookFx.state.Time then
				return string.upper(name)
			end
		end
		return "AUTO"
	end, function(v)
		look("Time", TIMES[string.sub(v, 1, 1) .. string.lower(string.sub(v, 2))])
	end)
	onOff("Shadows", "Shadows")
	pickOne("Reflections", "Reflections")
	pickOne("Ambient light", "Ambient")
	onOff("Glow", "Glow")
	onOff("Sun rays", "Rays")
	onOff("Depth of field", "Dof")
	plusMinus("Brightness", "Brightness")
	plusMinus("Contrast", "Contrast")
	plusMinus("Saturation", "Saturation")

	heading("CAMERA")
	local function fx(): any
		return table.clone(Driving.camFx)
	end
	local function setFx(t: any)
		UI.setCamFx(t)
		if UI.onCamFxChanged then
			UI.onCamFxChanged(t) -- (Main saves it with the settings)
		end
	end
	local LEVEL = { OFF = 0, LOW = 0.5, NORMAL = 1 }
	local function levelName(v: number): string
		return if v <= 0 then "OFF" elseif v < 1 then "LOW" else "NORMAL"
	end
	choices(row("Camera shake"), { "OFF", "LOW", "NORMAL" }, function()
		return levelName(Driving.camFx.shake)
	end, function(v)
		local t = fx()
		t.shake = LEVEL[v]
		setFx(t)
	end)
	choices(row("Head movement"), { "OFF", "LOW", "NORMAL" }, function()
		return levelName(Driving.camFx.head)
	end, function(v)
		local t = fx()
		t.head = LEVEL[v]
		setFx(t)
	end)
	choices(row("Motion blur"), { "ON", "OFF" }, function()
		return if Driving.camFx.blur then "ON" else "OFF"
	end, function(v)
		local t = fx()
		t.blur = v == "ON"
		setFx(t)
	end)
	-- (26 Nov, driving-game study: a strength setting for the speed effects; Unbound's off switch ended the argument)
	choices(row("Speed effects"), { "OFF", "LOW", "NORMAL" }, function()
		return levelName(Driving.camFx.speed or 1)
	end, function(v)
		local t = fx()
		t.speed = LEVEL[v]
		setFx(t)
	end)
	do
		local r = row("Chase camera FOV")
		if r then
			stepper(r, function()
				return tostring(Driving.camFx.fov)
			end, function(d: number)
				local t = fx()
				t.fov = math.clamp(t.fov + 2 * d, Config.Camera.FovMin, Config.Camera.FovMax)
				setFx(t)
			end)
		end
	end
	choices(row("Calm motion (less shake and blur)"), { "ON", "OFF" }, function()
		local c = Driving.camFx
		return if c.shake == 0 and c.head == 0 and not c.blur then "ON" else "OFF"
	end, function(v)
		local t = fx()
		if v == "ON" then
			t.shake, t.head, t.blur = 0, 0, false
		else
			t.shake, t.head, t.blur = 1, 1, true
		end
		setFx(t)
	end)

	heading("DRIVING")
	choices(row("Speed units"), { "MPH", "KM/H" }, function()
		return if st.Units == "kmh" then "KM/H" else "MPH"
	end, function(v)
		local u = if v == "KM/H" then "kmh" else "mph"
		UI.setUnits(u)
		if UI.onUnitsChanged then
			UI.onUnitsChanged(u)
		end
	end)
	-- (2026-11-04) Q / E shift on a PC; (2026-11-08) phones get shift paddles on the screen
	do
		choices(row("Gearbox"), { "AUTO", "MANUAL" }, function()
			return if st.Gearbox == "Manual" then "MANUAL" else "AUTO"
		end, function(v)
			local mode = if v == "MANUAL" then "Manual" else "Auto"
			UI.setGearboxLabel(mode)
			if UI.onGearboxChanged then
				UI.onGearboxChanged(mode)
			end
		end)
	end
	-- (owner, 2026-11-03) the HUD speedometer: an arc rev dial or a flat rev bar, both with the big
	-- digital speed
	choices(row("Speedometer"), { "ANALOGUE", "DIGITAL" }, function()
		return if st.Speedo == "Digital" then "DIGITAL" else "ANALOGUE"
	end, function(v)
		st.Speedo = if v == "DIGITAL" then "Digital" else "Analogue"
		UI.setSpeedoStyle(st.Speedo)
	end)
	-- (2026-11-08, a million times better driving) the driver aids, each on its own: traction control and
	-- stability control (SPORT allows small slides), ABS, and the countersteer help (OFF = "Pro")
	local aids = MainMenu.aidsOf(st)
	choices(row("Traction control"), { "OFF", "SPORT", "ON" }, function()
		return string.upper(aids.TC)
	end, function(v)
		aids.TC = if v == "OFF" then "Off" elseif v == "SPORT" then "Sport" else "On"
		st.TC = aids.TC
		MainMenu.applyAids(st)
	end)
	choices(row("Stability control"), { "OFF", "SPORT", "ON" }, function()
		return string.upper(aids.ESC)
	end, function(v)
		aids.ESC = if v == "OFF" then "Off" elseif v == "SPORT" then "Sport" else "On"
		st.ESC = aids.ESC
		MainMenu.applyAids(st)
	end)
	choices(row("ABS"), { "OFF", "ON" }, function()
		return string.upper(aids.ABS)
	end, function(v)
		aids.ABS = if v == "OFF" then "Off" else "On"
		st.ABS = aids.ABS
		MainMenu.applyAids(st)
	end)
	choices(row("Countersteer help"), { "OFF (PRO)", "ON" }, function()
		return if aids.Help == "Off" then "OFF (PRO)" else "ON"
	end, function(v)
		aids.Help = if v == "ON" then "On" else "Off"
		st.Help = aids.Help
		MainMenu.applyAids(st)
	end)
	choices(row("Tyre smoke"), { "OFF", "LOW", "HIGH" }, function()
		return if st.Smoke == "Off" then "OFF" elseif st.Smoke == "Low" then "LOW" else "HIGH"
	end, function(v)
		st.Smoke = if v == "OFF" then "Off" elseif v == "LOW" then "Low" else "High"
		Driving.smoke = if v == "OFF" then 0 elseif v == "LOW" then 0.5 else 1
	end)
	choices(row("Tyre marks"), { "ON", "OFF" }, function()
		return if st.Marks == false then "OFF" else "ON"
	end, function(v)
		st.Marks = v == "ON"
		Driving.marks = v == "ON"
	end)
	heading("ON SCREEN")
	choices(row("Controls on screen"), { "SHOW", "HIDE" }, function()
		return if st.HideKeys then "HIDE" else "SHOW"
	end, function(v)
		st.HideKeys = v == "HIDE"
		UI.toggleControls(v == "SHOW")
	end)
	-- (26 Nov) HUD parts you can hide (the minimap and the controls already could)
	choices(row("Level bar"), { "SHOW", "HIDE" }, function()
		return if st.HudLevel == false then "HIDE" else "SHOW"
	end, function(v)
		st.HudLevel = v == "SHOW"
		UI.setHudPart("level", v == "SHOW")
	end)
	choices(row("Goals tracker"), { "SHOW", "HIDE" }, function()
		return if st.HudGoals == false then "HIDE" else "SHOW"
	end, function(v)
		st.HudGoals = v == "SHOW"
		UI.setHudPart("goals", v == "SHOW")
	end)

	heading("SOUND")
	slider(row("Music"), function()
		return if type(st.Music) == "number" then st.Music else 1
	end, function(v)
		st.Music = v
		Audio.setMusicLevel(v)
	end)
	slider(row("Sound effects"), function()
		return if type(st.Sfx) == "number" then st.Sfx else 1
	end, function(v)
		st.Sfx = v
		Audio.setSfxLevel(v)
	end)
	action(row("Radio"), Audio.stationName(), "dark", function(word: any)
		word.Text = Audio.nextStation()
	end)

	if cat == "GENERAL" then
		order += 1
		-- (its height is set: AutomaticSize under the window's UIScale cut the last third, the map's credit too)
		-- (28 Dec: measured, long lines fold and how often depends on the phone; a little room because the scaled letters round up)
		local credits = text(table.concat(Config.Credits, "\n"), q(17, 11.5), 0, { Name = "Credits", TextWrapped = true, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.fromOffset(rowW, #Config.Credits * q(40, 28)), LayoutOrder = order, Parent = list })
		local ask = Instance.new("GetTextBoundsParams")
		ask.Text, ask.Font, ask.Size, ask.Width = credits.Text, credits.FontFace, credits.TextSize, rowW * 0.94
		task.spawn(function() -- (the font may still be on its way: until then the tall guess above)
			local ok, box = pcall(game:GetService("TextService").GetTextBoundsAsync, game:GetService("TextService"), ask)
			if ok and credits.Parent then
				credits.Size = UDim2.fromOffset(rowW, math.ceil(box.Y * 1.08) + 8)
			end
		end)
	end
	return list
end

---------------------------------------------------------------------
-- What the bars do, and leaving the menu
---------------------------------------------------------------------
local function openClaim()
	MenuPages.claim(M)
end

-- leaves the menu for another screen; on the start screen (no car, no avatar yet) your car comes
-- out first, or you'd be left looking at the backdrop
local function outOfMenu(after: (() -> ())?)
	-- (2026-11-04) a new player picks their car first
	if startMode and not claimed() then
		openClaim()
		return
	end
	local needCar = startMode or (not Driving.isDriving() and not (player.Character and player.Character.Parent))
	local id = data().Selected
	closeMenu()
	if needCar and api and id then
		api.drive(id)
		if after then
			task.delay(2.5, after)
		end
	elseif after then
		task.delay(0.15, after) -- (26 Dec: UI.modalOpen goes off 0.1 s after the menu; at once, the DEALER card opened nothing)
	end
end

-- (27 Dec) a visit starts with a side (client/SidePage); false = the start from before
local function sides(): boolean
	return Config.SideStart == true and Config.activeMap() == "Yangon"
end
local triedCell = false
local function firstPage()
	-- (the very first visit: no choice yet, straight into a cell. Studio's one-button check starts on the road)
	if sides() and Config.FirstCell and not triedCell and not (RunService:IsStudio() and workspace:GetAttribute("FirstCellOff")) then
		triedCell = true
		task.defer(M.side, "first")
	elseif sides() then
		SidePage.open(M, "new")
	else
		openClaim()
	end
end

local function driveOut()
	if not claimed() then
		openClaim()
		return
	end
	if Driving.isDriving() then
		closeMenu()
		return
	end
	local character = player.Character
	if character and character.Parent then
		-- on foot: back to walking (the car is where you left it, F gets in)
		closeMenu()
		return
	end
	-- the start screen: your selected car out on the road
	local id = data().Selected
	closeMenu()
	if api and id then
		api.drive(id)
	end
end

-- the DRIVE bar
local function playNow()
	if startMode and sides() then
		SidePage.open(M)
	else
		driveOut()
	end
end

-- a bar of the front page, by name
local function go(name: string, tab: string?)
	if name == "CARS" then
		-- (owner, 26 Nov) CARS is the same garage as the HUD's Cars tile (closing it comes back to the menu)
		if not claimed() then
			openClaim()
		elseif api and api.openCars then
			api.openCars()
		end
	elseif name == "JOBS" then
		MenuPages.jobs(M)
	elseif name == "HOUSES" then
		MenuPages.houses(M)
	elseif name == "STORE" then
		MenuShop.open(M, tab)
	end
end

local function openPhoto()
	-- (2026-11-04) the start screen has no car to frame yet, and closing it left nothing on screen
	if startMode then
		UI.toast("Drive your car out first")
		return
	end
	closeMenu()
	if api then
		api.openPhoto()
	end
end

-- 12345 -> 12,345
local function comma(n: number): string
	local s = tostring(math.floor(n + 0.5))
	while true do
		local out, k = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2")
		s = out
		if k == 0 then
			return s
		end
	end
end

local PAGE = { JOBS = "JOBS", HOUSES = "HOUSES", SHOP = "STORE" } -- (a window's title -> the page Q / E steps through)
M.window = function(title: string, back: (() -> ())?): any
	return openWindow(title, back, PAGE[title])
end
M.onRefresh = onRefresh
M.focus = focusable
M.press = press
M.tween = tween
M.enterCards = enterCards
M.enter = function(b: GuiObject, i: number, home: UDim2)
	if calm then
		return
	end
	b.Position = home - UDim2.fromOffset(q(120, 60), 0)
	task.delay((i - 1) * 0.035, function()
		tween(b, 0.24, { Position = home }, Enum.EasingStyle.Quint)
	end)
end
M.comma = comma
M.cashText = function(): string
	local stats = player:FindFirstChild("leaderstats")
	local c = stats and stats:FindFirstChild("Cash")
	return UI.formatCash(if c and c:IsA("IntValue") then c.Value else (data().Cash or 0))
end
M.gui = function(): any
	return gui
end
M.isOpen = function(): boolean
	return isOpen
end
M.starting = function(): boolean
	return startMode
end
M.data = data
M.claimed = claimed
M.ownedList = ownedList
M.ownedOnSale = ownedOnSale
M.play = playNow
M.go = go
M.sides = sides
M.openSide = function(how: string?)
	SidePage.open(M, how)
end
M.more = function()
	MenuPages.more(M)
end
-- a side was tapped (the server's part: server/Round.lua)
M.side = function(side: string)
	if not api then
		return
	elseif side == "drive" and startMode then
		api.side(side, true)
		driveOut()
	else
		api.side(side)
	end
end
M.out = outOfMenu
M.openMap = openWorldMap
M.openSettings = openSettings
M.openClaim = openClaim
-- (25 Dec) the language page: kept with the settings, like the row in Settings > Language
M.setLanguage = function(code: string)
	if api then
		api.settings.Lang = code
		api.saveSettings()
	end
	Strings.setLang(code)
end
M.openGoals = function()
	if api then
		api.openGoals()
	end
end
M.photo = openPhoto
M.close = function()
	closeMenu()
end
M.drive = function(id: string)
	if api then
		api.drive(id)
	end
end
M.travel = function(id: string): any
	return if api then api.travel(id) else nil
end
M.claimCar = function(id: string): any
	return if api then api.claim(id) else { ok = false }
end
M.stored = function(what: string, key: string?)
	if MainMenu.onStore then
		MainMenu.onStore(what, key)
	end
end

---------------------------------------------------------------------
-- Open, close, keys
---------------------------------------------------------------------
-- the screens under the menu (HUD, touch controls, round map ...): off while it's open, or they show through the city
local hidden: { ScreenGui } = {}
local function hideOthers()
	for _, g in player:WaitForChild("PlayerGui"):GetChildren() do
		if g:IsA("ScreenGui") and g.Enabled and g.DisplayOrder < 40 and g ~= gui and g.Name ~= "TouchGui" then
			g.Enabled = false
			table.insert(hidden, g)
		end
	end
	if UI.isTouch then
		pcall(function()
			GuiService.TouchControlsEnabled = false
		end)
	end
end
local function showOthers()
	if #hidden == 0 then
		return
	end
	for _, g in hidden do
		if g.Parent then
			g.Enabled = true
		end
	end
	table.clear(hidden)
	-- (the touch controls and Roblox's thumbstick as they belong now: you may have left the car meanwhile)
	local hud = UI.screen():FindFirstChild("HUD")
	if hud then
		UI.showHud((hud :: any).Visible)
	end
end

local letGo: Windows.LetGo? = nil
local keys: RBXScriptConnection? = nil
local function onKey(input: InputObject, processed: boolean)
	-- (2026-11-04) not behind the parts screen: Backspace shut both at once
	if not isOpen or UserInputService:GetFocusedTextBox() or CarUpgrades.isOpen() or UI.overlayOpen then
		return
	end
	local k = input.KeyCode
	local tab = if k == Enum.KeyCode.Q or k == Enum.KeyCode.ButtonL1 then -1 elseif k == Enum.KeyCode.E or k == Enum.KeyCode.ButtonR1 then 1 else 0
	if tab ~= 0 then
		if winTab then
			selectSound()
			winTab(tab)
		elseif winName ~= "" then
			go(TABS[((table.find(TABS, winName) or 1) - 1 + tab) % #TABS + 1])
		elseif not win then
			moveFocus(Vector2.new(0, tab))
		end
	elseif k == Enum.KeyCode.Backspace or k == Enum.KeyCode.ButtonB then
		goBack()
	elseif processed then
		return
	elseif k == Enum.KeyCode.Return or k == Enum.KeyCode.KeypadEnter then
		if focused and focused.button.Parent then
			selectSound()
			focused.activate()
		end
	elseif k == Enum.KeyCode.Left then
		moveFocus(Vector2.new(-1, 0))
	elseif k == Enum.KeyCode.Right then
		moveFocus(Vector2.new(1, 0))
	elseif k == Enum.KeyCode.Up then
		moveFocus(Vector2.new(0, -1))
	elseif k == Enum.KeyCode.Down then
		moveFocus(Vector2.new(0, 1))
	end
end

local function dropFront()
	if front then
		front:Destroy()
		front = nil
	end
	table.clear(frontRefresh)
	frontFocus = {}
	focusList = {}
end

goBack = function()
	if win then
		local back = winBack
		if back then
			back()
		elseif direct then
			closeMenu()
		else
			selectSound()
			closeWindow()
		end
	elseif not startMode then
		closeMenu()
	end
end

closeMenu = function()
	if not isOpen or not gui then
		return
	end
	isOpen = false
	UI.startMenu = false
	direct = false
	Audio.ui("Close")
	GuiService.SelectedObject = nil
	dropWindow()
	setFocus(nil)
	dropFront()
	if keys then
		keys:Disconnect()
		keys = nil
	end
	gui.Enabled = false
	showOthers()
	Driving.menuHold = false
	-- (2026-11-04) the driving keys come back a beat later: Backspace closes this, and the same press
	-- went on to put the car back on the road
	if letGo then
		letGo(0.1)
		letGo = nil
	end
	if api and api.onClosed then
		api.onClosed()
	end
end

function MainMenu.init(a: Api)
	api = a
	local pg = player:WaitForChild("PlayerGui")
	gui = new("ScreenGui", { Name = "MainMenu", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 40, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = pg })
	-- (not Active: the pages stand on the glass behind this screen, taps go through)
	root = new("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = gui })

	-- (18 Nov) a Starter Pack bought in the shop: its car pick opens right away
	player:GetAttributeChangedSignal("StarterPick"):Connect(function()
		if player:GetAttribute("StarterPick") ~= true then
			return
		elseif isOpen then
			openClaim()
			return
		elseif not (Driving.isDriving() or player.Character) then
			return -- (still loading: the shop's card says PICK YOUR CAR)
		end
		-- (24 Dec) bought over another screen (the "to go" card at the dealer, the card while driving): that screen
		-- goes and the pick opens; before, only a line of text said to pick a car
		local ShortCash = require(script.Parent:WaitForChild("ShortCash")) :: any
		local leave = ShortCash.leave
		ShortCash.leave = nil
		if leave then
			leave()
		end
		task.wait(0.4)
		while UI.modalOpen or Pack.isUp() do
			task.wait(0.5)
		end
		if player:GetAttribute("StarterPick") == true then
			MainMenu.open(false)
			MainMenu.show("CLAIM")
		end
	end)
end

-- start: the menu as the start screen (no car out yet: nothing to close back to)
function MainMenu.open(start: boolean?)
	if start then
		DayCycle.holdMenu(true) -- (2026-11-06: the first thing a player sees is the sunset)
	end
	if not gui then
		return
	end
	dropWindow()
	dropFront()
	startMode = start == true
	direct = false
	isOpen = true
	UI.startMenu = startMode
	letGo = letGo or Windows.hold("menu") -- (it can be opened while it is open: one hold)
	if Driving.isDriving() then
		Driving.menuHold = true
	end
	if not startMode then
		hideOthers()
	end
	Audio.ui("Open")
	openedAt = os.clock()
	GuiService.SelectedObject = nil -- (the HUD's Menu tile may still hold the gamepad selection)
	local f, first = MenuPages.front(M, root)
	front = f
	frontFocus = focusList
	gui.Enabled = true
	setFocus(first, true)
	if not keys then
		keys = UserInputService.InputBegan:Connect(onKey)
	end
	-- live bits once a second, for as long as this opening lasts
	local mine = openedAt
	task.spawn(function()
		-- (the server's latest numbers; the menu doesn't wait for them)
		if api then
			pcall(api.refresh)
		end
		while isOpen and openedAt == mine do
			refreshNow()
			task.wait(1)
		end
	end)
	-- the language first, once (a player who never chose one), then a new player's car
	if startMode and api and api.settings.Lang == nil then
		task.defer(function()
			MenuPages.language(M, function()
				if not claimed() then
					firstPage()
				else
					closeWindow()
				end
			end)
		end)
	elseif not claimed() and startMode then
		task.defer(firstPage)
	end
end

function MainMenu.close()
	DayCycle.holdMenu(false)
	closeMenu()
end

function MainMenu.isOpen(): boolean
	return isOpen
end

function MainMenu.toggle()
	if isOpen then
		if not startMode then
			closeMenu()
		end
	else
		MainMenu.open(false)
	end
end

-- a page by name: the HUD's Shop and Jobs tiles (its X then closes the menu), screenshots, tests
function MainMenu.show(what: string, tab: string?) -- (tab: the shop's, "CASH")
	if not isOpen then
		return
	end
	direct = not startMode and os.clock() - openedAt < 0.1
	if table.find(TABS, what) or what == "CARS" then
		go(what, tab)
	elseif what == "MAP" then
		openWorldMap()
	elseif what == "SETTINGS" then
		openSettings()
	elseif what == "MORE" then
		MenuPages.more(M)
	elseif what == "LEADERBOARD" then
		MenuPages.leaderboard(M)
	elseif what == "SIDE" then
		SidePage.open(M, "more")
	elseif what == "CLAIM" then
		openClaim()
	end
end

-- (2026-11-08) the driver aids from the saved settings; an old save's "Driving assists" picks them (Off: all
-- the helps off but ABS, Low: Sport, Normal: all on)
function MainMenu.aidsOf(st: { [string]: any }): { TC: string, ESC: string, ABS: string, Help: string }
	local function ok(v: any): boolean
		return v == "Off" or v == "Sport" or v == "On"
	end
	local base = if st.Assist == "Off" then "Off" elseif st.Assist == "Low" then "Sport" else "On"
	return {
		TC = if ok(st.TC) then st.TC else base,
		ESC = if ok(st.ESC) then st.ESC else base,
		ABS = if st.ABS == "Off" then "Off" else "On",
		Help = if st.Help == "Off" or st.Help == "On" then st.Help else (if base == "Off" then "Off" else "On"),
	}
end

function MainMenu.applyAids(st: { [string]: any })
	local a = MainMenu.aidsOf(st)
	local function n(v: string): number
		return if v == "Off" then 0 elseif v == "Sport" then 1 else 2
	end
	Driving.tcMode = n(a.TC)
	Driving.escMode = n(a.ESC)
	Driving.abs = a.ABS ~= "Off"
	Driving.help = if a.Help == "Off" then 0 else 1
	-- (the old "assist" scale still calms phone steering at speed and the old model's drift help)
	Driving.assist = if a.ESC == "Off" then 0 elseif a.ESC == "Sport" then 0.5 else 1
end

-- (2026-11-18) Render distance: a multiplier on the client detail radii (YangonKitStream's LOADs, WorldFx's
-- LodRange lights), shared as player attribute RenderDist. High = the old distances; phones / Low graphics start on Medium.
-- (21 Nov, owner: "put option for max graphic which loads 35% of the map around u") Max = x3. A true 35% of the
-- built map is x8.1 (radius 8,140): tried in Play, 24 -> 8 FPS at 114,000 parts with a quarter of it loaded and
-- still falling, so it is not shipped. x3 = 429 tiles / 64,000 parts (Ultra: 123 / 21,000), about half Ultra's FPS.
local RENDER_MULT = { Low = 0.5, Medium = 0.75, High = 1, Ultra = 1.5, Max = 3 }
function MainMenu.renderDistanceOf(st: { [string]: any }): string
	-- (27 Nov, owner: "why is the render distance so low rn even though its max") a choice the player made wins; low-end
	-- mode (Auto drops into it under 28 fps) only sets the default. Before, it forced Low under a row still saying MAX
	if RENDER_MULT[st.RenderDistance] then
		return st.RenderDistance
	end
	local level = LowEnd.level()
	return if UI.isTouch and level ~= "Low" then "Medium" else level
end
local farView = false
function MainMenu.applyRenderDistance(st: { [string]: any })
	local mult = RENDER_MULT[MainMenu.renderDistanceOf(st)]
	player:SetAttribute("RenderDist", mult)
	-- (25 Dec) how far the server sends the map: 2048 studs, 4096 on a PC with High or more. A phone never asks for it
	local far = mult >= 1 and not UI.isTouch and not LowEnd.on
	if far ~= farView then
		farView = far
		task.spawn(function()
			local r = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("FarView", 20)
			if r and farView == far then
				(r :: RemoteEvent):FireServer(far)
			end
		end)
	end
end

-- the saved settings at start (minimap, graphics, sound)
local lastSettings: { [string]: any }? = nil
function MainMenu.applySettings(st: { [string]: any })
	lastSettings = st
	player:SetAttribute("TrafficOff", st.Traffic == false or nil) -- (21 Nov) Settings > Traffic
	MainMenu.applyRenderDistance(st)
	if type(st.Minimap) == "table" then
		Minimap.setVisible(st.Minimap.on ~= false)
		Minimap.setCorner(st.Minimap.corner or "TopRight")
	end
	WorldFx.setQuality(LowEnd.level())
	LookFx.load(st.Look, LowEnd.on)
	LowEnd.applyWorld() -- (after the saved look: low-end keeps glow / rays / depth of field off)
	UI.setSpeedoStyle(if st.Speedo == "Digital" then "Digital" else "Analogue")
	UI.setHudPart("level", st.HudLevel ~= false)
	UI.setHudPart("goals", st.HudGoals ~= false)
	MainMenu.applyAids(st)
	Driving.smoke = if st.Smoke == "Off" then 0 elseif st.Smoke == "Low" then 0.5 else 1
	Driving.marks = st.Marks ~= false
	if type(st.Music) == "number" then
		Audio.setMusicLevel(st.Music)
	end
	if type(st.Sfx) == "number" then
		Audio.setSfxLevel(st.Sfx)
	end
end
-- another level (picked, or AUTO's): the picture and the render distance follow at once
function MainMenu.applyLevel(st: { [string]: any })
	local time = LookFx.state.Time
	WorldFx.setQuality(LowEnd.level())
	LookFx.load(st.Look, LowEnd.on)
	LowEnd.applyWorld()
	LookFx.state.Time = time
	MainMenu.applyRenderDistance(st)
end
LowEnd.levelChanged(function()
	if lastSettings then
		MainMenu.applyLevel(lastSettings)
	end
end)

return MainMenu
