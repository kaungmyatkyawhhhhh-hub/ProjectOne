--[[
	Penthouse (client) - the luxury towers' effects (see server/Towers.lua)
	  * elevator fades, toasts and cash popups from the server (remote TowerFX)
	  * prompts worded for this player (owned penthouses, residents-only features)
	  * party mode: coloured lights sweeping the penthouse and a spinning mirror ball
	  * the car showcase: the resident's car, skinned and turning on its turntable
	  * the TV: a news channel, a car-stocks ticker and a music visualiser
	  * the telescope on the roof (zoomed look over the city) and the helicopter tour (a flight
	    round the city with the camera)
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Homes = require(Shared:WaitForChild("Homes"))
local Money = require(Shared:WaitForChild("Money"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local CarSkin = require(script.Parent:WaitForChild("CarSkin"))

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local Theme = Config.Theme

local COLORS = { money = Theme.Money, accent = Theme.Text, warning = Theme.Warning, danger = Theme.Danger }

---------------------------------------------------------------------
-- Prompt wording for this player
---------------------------------------------------------------------
local function ownedSet(): { [string]: boolean }
	local set = {}
	local raw = player:GetAttribute("Penthouses")
	if type(raw) == "string" then
		for id in raw:gmatch("[^,]+") do
			set[id] = true
		end
	end
	return set
end

local function word(p: Instance)
	if not p:IsA("ProximityPrompt") then
		return
	end
	local owned = ownedSet()
	local id = p:GetAttribute("Tower")
	if type(id) ~= "string" then
		return
	end
	if p:GetAttribute("BaseAction") == nil then
		p:SetAttribute("BaseAction", p.ActionText)
		p:SetAttribute("BaseObject", p.ObjectText)
	end
	local baseAction = p:GetAttribute("BaseAction") :: string
	local baseObject = p:GetAttribute("BaseObject") :: string
	if p:HasTag("TowerBuy") then
		p.ActionText = if owned[id] then "Owned" else baseAction
		p.HoldDuration = if owned[id] then 0 else 1.5
		-- (who holds an old home in this hotel pays the difference: the price at the end of the words is his own)
		local full = p:GetAttribute("Price")
		if type(full) == "number" and not owned[id] and Homes.holds(owned, id) then
			p.ObjectText = string.sub(baseObject, 1, #baseObject - #Money.cash(full)) .. Money.cash(Homes.price(owned, id))
		else
			p.ObjectText = baseObject
		end
	elseif p:HasTag("TowerOwner") then
		local words = baseObject
		if p:GetAttribute("Safe") and not owned[id] and Homes.holds(owned, id) then
			local sum = 0
			for _, r in Homes.rents(owned, id) do
				sum += r.rent
			end
			words = "Daily rent " .. Money.cash(sum)
		end
		p.ObjectText = if Homes.holds(owned, id) then words else baseObject .. " (residents only)"
	end
end

local function rewordAll()
	for _, tag in { "TowerBuy", "TowerOwner" } do
		for _, p in CollectionService:GetTagged(tag) do
			word(p)
		end
	end
end
for _, tag in { "TowerBuy", "TowerOwner" } do
	CollectionService:GetInstanceAddedSignal(tag):Connect(word)
end
player:GetAttributeChangedSignal("Penthouses"):Connect(rewordAll)
task.defer(rewordAll)

---------------------------------------------------------------------
-- Telescope and helicopter tour: the camera leaves the character for a while
---------------------------------------------------------------------
local viewing = false
local overlay: ScreenGui? = nil

local function makeOverlay(title: string, hint: string, scope: boolean): ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = "TowerView"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 20
	-- (24 Dec: at least 56 high, so the words stand on the black, not half over its edge)
	local barH = math.max(56, math.floor(workspace.CurrentCamera.ViewportSize.Y * (if scope then 0.08 else 0.11)))
	for _, top in { true, false } do
		local bar = Instance.new("Frame")
		bar.BackgroundColor3 = Color3.new(0, 0, 0)
		bar.BorderSizePixel = 0
		bar.AnchorPoint = Vector2.new(0, if top then 0 else 1)
		bar.Size = UDim2.new(1, 0, 0, barH)
		bar.Position = UDim2.fromScale(0, if top then 0 else 1)
		bar.Parent = gui
	end
	if scope then
		local ring = Instance.new("Frame")
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Position = UDim2.fromScale(0.5, 0.5)
		ring.Size = UDim2.new(0.8, 0, 1, -2 * barH - 12)
		ring.BackgroundTransparency = 1
		ring.Parent = gui
		local aspect = Instance.new("UIAspectRatioConstraint")
		aspect.Parent = ring
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = ring
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.new(0, 0, 0)
		stroke.Thickness = 900 -- everything outside the lens goes dark
		stroke.Transparency = 0.08
		stroke.Parent = ring
		for _, horiz in { true, false } do
			local hair = Instance.new("Frame")
			hair.AnchorPoint = Vector2.new(0.5, 0.5)
			hair.Position = UDim2.fromScale(0.5, 0.5)
			hair.Size = if horiz then UDim2.new(0.12, 0, 0, 1) else UDim2.new(0, 1, 0.12, 0)
			hair.BackgroundColor3 = Color3.new(1, 1, 1)
			hair.BackgroundTransparency = 0.5
			hair.BorderSizePixel = 0
			hair.Parent = gui
		end
	end
	-- (24 Dec) the kit's words and red button
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local pc = not UI.isTouch -- (a PC screen has room for bigger words)
	Pack.text(title, if pc then 24 else 17, 4, { Name = "Title", TextColor3 = Pack.WHITE, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, if pc then -34 else -28), Size = UDim2.new(1, -40, 0, if pc then 32 else 24), ZIndex = 3, Parent = gui })
	Pack.text(hint, if pc then 16 else 12, 3, { Name = "Hint", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(1, -40, 0, if pc then 24 else 18), ZIndex = 3, Parent = gui })
	Pack.button("red", "EXIT", if pc then 20 else 15, { Name = "Exit", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 8), Size = if pc then UDim2.fromOffset(130, 46) else UDim2.fromOffset(100, 40), ZIndex = 4, Parent = gui })
	gui.Parent = player:WaitForChild("PlayerGui")
	return gui
end

local function humanoid(): Humanoid?
	local char = player.Character
	return if char then char:FindFirstChildOfClass("Humanoid") else nil
end

local function endView()
	if not viewing then
		return
	end
	viewing = false
	if overlay then
		overlay:Destroy()
		overlay = nil
	end
	local hum = humanoid()
	if hum then
		hum.WalkSpeed = 16
		camera.CameraSubject = hum
	end
	camera.CameraType = Enum.CameraType.Custom
	camera.FieldOfView = 70
end

local function startView(title: string, hint: string, scope: boolean): ScreenGui
	viewing = true
	local hum = humanoid()
	if hum then
		hum.WalkSpeed = 0
	end
	camera.CameraType = Enum.CameraType.Scriptable
	local gui = makeOverlay(title, hint, scope)
	overlay = gui;
	(gui:FindFirstChild("Exit") :: ImageButton).Activated:Connect(endView)
	return gui
end

local EXIT_KEYS = { [Enum.KeyCode.X] = true, [Enum.KeyCode.Escape] = true, [Enum.KeyCode.Backspace] = true, [Enum.KeyCode.ButtonB] = true, [Enum.KeyCode.Space] = true }
UserInputService.InputBegan:Connect(function(input, processed)
	if viewing and (EXIT_KEYS[input.KeyCode] or (not processed and input.KeyCode == Enum.KeyCode.W)) then
		endView()
	end
end)

local function telescope(eye: Vector3, dir: Vector3)
	if viewing then
		return
	end
	startView("TELESCOPE", "Drag to look  ·  scroll to zoom  ·  X to stop", true)
	local yaw = math.atan2(-dir.X, -dir.Z)
	local pitch = math.asin(math.clamp(dir.Y, -1, 1))
	local yaw0 = yaw
	local fov = 16
	local dragging = false
	local conns: { RBXScriptConnection } = {}
	table.insert(conns, UserInputService.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
		end
	end))
	table.insert(conns, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
	table.insert(conns, UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			fov = math.clamp(fov - input.Position.Z * 2, 5, 35)
		elseif dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local k = fov / 900
			yaw = math.clamp(yaw - input.Delta.X * k, yaw0 - 1.4, yaw0 + 1.4)
			pitch = math.clamp(pitch - input.Delta.Y * k, -0.6, 0.25)
		end
	end))
	table.insert(conns, RunService.RenderStepped:Connect(function()
		if not viewing then
			for _, c in conns do
				c:Disconnect()
			end
			return
		end
		camera.FieldOfView = fov
		camera.CFrame = CFrame.new(eye) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)
	end))
end

local function tour(from: Vector3)
	if viewing then
		return
	end
	UI.fade(true, 0.35)
	task.wait(0.4)
	startView("HELICOPTER TOUR", "X to land", false)
	UI.fade(false, 0.6)
	local t0 = os.clock()
	local DUR = 32
	-- (2026-11-04) round the building you took off from, at its roof's height, close enough to stay in
	-- what has streamed in (it flew to the old city's middle, now empty sea 14,000 studs away)
	local center = Vector3.new(from.X, from.Y - 230, from.Z)
	local startAngle = 0
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if not viewing or t > DUR then
			conn:Disconnect()
			if viewing then
				UI.fade(true, 0.35)
				task.wait(0.4)
				endView()
				UI.fade(false, 0.5)
			end
			return
		end
		-- lift off from the helipad, then a wide slow circle round the skyline, dipping lower
		-- over the far side
		local lift = math.clamp(t / 5, 0, 1)
		local a = startAngle + t / DUR * math.pi * 2 * 0.85
		local r = 300 + 160 * math.sin(t / DUR * math.pi)
		local orbit = center + Vector3.new(math.cos(a) * r, 230 + 60 * math.sin(t * 0.35), math.sin(a) * r)
		local pos = from:Lerp(orbit, lift ^ 2 * (3 - 2 * lift))
		local look = center + Vector3.new(0, 90, 0)
		local ahead = center + Vector3.new(math.cos(a + 0.5) * r * 0.6, 120, math.sin(a + 0.5) * r * 0.6)
		local target = look:Lerp(ahead, 0.35)
		camera.FieldOfView = 62
		camera.CFrame = CFrame.lookAt(pos, target) * CFrame.Angles(0, 0, math.sin(t * 0.6) * 0.04)
	end)
end

---------------------------------------------------------------------
-- The showcase turntable's car picker (owner, 2026-10-23: "add a function to change car")
---------------------------------------------------------------------
local pickerGui: ScreenGui? = nil
local function pickShowcase(towerId: string, cars: { any }, current: any)
	if pickerGui then
		pickerGui:Destroy()
	end
	local Cars = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Cars"))
	local gui = Instance.new("ScreenGui")
	gui.Name = "ShowcasePicker"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 30
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	pickerGui = gui
	-- (24 Dec) the menu's window (it was 420 px tall: taller than a phone's screen)
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local panel = Pack.sheet(gui, "CAR ON SHOW", "", 440, if UI.isTouch then 290 else 400, 24, function()
		gui:Destroy()
	end, { Accent = "green", Icon = "garage" }).card
	local list = Instance.new("ScrollingFrame")
	list.Position = UDim2.fromOffset(16, 8)
	list.Size = UDim2.new(1, -32, 1, -16)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 5
	list.ScrollBarImageColor3 = Pack.SCROLL
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.Parent = panel
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.Parent = list
	-- (room for the picked row's line, or the list cuts it)
	Pack.new("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 10), Parent = list })
	local pickRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("TowerShowcase") :: RemoteEvent
	for _, id in cars do
		local spec = if type(id) == "string" then Cars.ById[id] else nil
		if spec then
			-- (24 Dec) a row of the kit as in the house's garage: name, class; the car on show now has the white line and glow
			local b = Pack.new("TextButton", { Name = id, Text = "", Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = Theme.PanelLight, Parent = list })
			Pack.new("UIStroke", { Color = if id == current then Pack.PICKED else Theme.Stroke, Parent = b })
			Pack.skin(b)
			local word = Pack.text(spec.Name, 15.5, 0, { TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -92, 1, 0), ZIndex = 2, Parent = b })
			Pack.fitLine(word, function()
				return Pack.textSize(15.5)
			end, 9)
			local info = UI.carInfo and UI.carInfo(id)
			UI.classBadgeFor(id, info and info.parts, { Height = 21, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), ZIndex = 2, Parent = b })
			b.Activated:Connect(function()
				pickRemote:FireServer(towerId, id)
				UI.toast(spec.Name .. " is on show")
				gui:Destroy()
			end)
		end
	end
end

---------------------------------------------------------------------
-- Server messages
---------------------------------------------------------------------
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local towerFx = remotes:WaitForChild("TowerFX", 120) :: RemoteEvent?
local liftRide: { any }? = nil -- the lift ride under way (faded out till the server says "arrived")
-- (27 Dec) the server's word comes when the floor is there, the last pieces 0.1 to 0.5 s later: dark until the room has not
-- changed for a quarter of a second, 1.2 s at most
local function roomIsIn()
	local root = player.Character and player.Character.PrimaryPart
	local t0, was, still = os.clock(), -99, os.clock()
	while root and os.clock() - t0 < 1.2 and os.clock() - still < 0.25 do
		local n = #workspace:GetPartBoundsInRadius(root.Position, 45)
		if math.abs(n - was) > 2 then -- (somebody walking by is no change)
			was, still = n, os.clock()
		end
		task.wait(0.08)
	end
end
if towerFx then
	towerFx.OnClientEvent:Connect(function(info)
		if type(info) ~= "table" then
			return
		end
		local kind = info.kind
		if kind == "pickShowcase" and type(info.cars) == "table" and type(info.tower) == "string" then
			pickShowcase(info.tower, info.cars, info.current)
		elseif kind == "travel" then
			UI.fade(true, 0.25)
			-- (2026-11-04) the server waits for the floor there to stream in; never stay dark for long
			local ride = {}
			liftRide = ride
			task.delay(8, function()
				if liftRide == ride then
					liftRide = nil
					UI.fade(false, 0.4)
				end
			end)
		elseif kind == "arrived" then
			liftRide = nil
			task.delay(0.1, function()
				roomIsIn()
				if liftRide then
					return -- (the next ride has begun)
				end
				UI.fade(false, 0.4)
				if type(info.label) == "string" then
					UI.toast(info.label)
				end
			end)
		elseif kind == "toast" then
			UI.toast(tostring(info.text), COLORS[info.color] or Theme.Text)
		elseif kind == "cash" then
			UI.popup(tostring(info.text), tonumber(info.amount) or 0, Theme.Money)
		elseif kind == "bought" then
			UI.toast(tostring(info.text), Theme.Money)
			local hum = humanoid()
			if hum then
				pcall(function()
					hum:PlayEmote("cheer")
				end)
			end
		elseif kind == "cheer" or kind == "outfit" then
			local hum = humanoid()
			if hum then
				pcall(function()
					hum:PlayEmote(if kind == "cheer" then "cheer" else "dance")
				end)
			end
			if kind == "outfit" then
				UI.toast("Looking sharp")
			end
		elseif kind == "scope" and typeof(info.eye) == "Vector3" and typeof(info.dir) == "Vector3" then
			telescope(info.eye, info.dir)
		elseif kind == "tour" and typeof(info.from) == "Vector3" then
			task.spawn(tour, info.from)
		end
	end)
end

player.CharacterRemoving:Connect(endView)

---------------------------------------------------------------------
-- Party lights, the showcase car and the TV (only near the camera)
---------------------------------------------------------------------
-- stock symbols of the makes (Bavarica Werkz, Tri-Star Silber, Enfurecido, Rosso Rampante, Apex, Horizon,
-- Stuttgart, Velocité Noir, British Vanguard, Stealth-Apex): short so the rows fit the TV
local TICKERS = { "BVWZ", "TRSS", "ENFU", "ROSSO", "APEX", "HRZN", "STGT", "VNOIR", "BRVG", "STAX" }
local HEADLINES = {
	"SPEED CAMERAS GO LIVE ON THE LEGENDS LOOP",
	"LUXURY TOWERS: PENTHOUSE PRICES HIT RECORD HIGHS",
	"NIGHT RACERS SPOTTED CUTTING UP TRAFFIC DOWNTOWN",
	"RAIN EXPECTED TO CONTINUE ALL NIGHT",
	"NEW HYPERCAR SPOTTED AT THE HARBOUR",
	"CB BANK RAISES SECURITY",
}

type Tv = { gui: SurfaceGui, pages: { Frame }, prices: { number }, ticker: TextLabel, head: TextLabel, bars: { Frame }, t: number }
local tvs: { [BasePart]: Tv } = {}

local function buildTv(part: BasePart): Tv
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.LightInfluence = 0
	gui.Brightness = 1.4
	gui.CanvasSize = Vector2.new(640, 352)
	gui.Parent = part
	local pages: { Frame } = {}
	local function page(bg: Color3): Frame
		local f = Instance.new("Frame")
		f.Size = UDim2.fromScale(1, 1)
		f.BackgroundColor3 = bg
		f.BorderSizePixel = 0
		f.Visible = false
		f.Parent = gui
		table.insert(pages, f)
		return f
	end
	local function text(parent: Frame, t: string, size: number, pos: UDim2, sz: UDim2, color: Color3, font: Enum.Font?): TextLabel
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Position = pos
		l.Size = sz
		l.Text = t
		l.TextSize = size
		l.Font = font or Enum.Font.GothamBold
		l.TextColor3 = color
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextWrapped = true
		l.Parent = parent
		return l
	end
	-- 1: news
	local news = page(Color3.fromRGB(12, 14, 26))
	local strip = Instance.new("Frame")
	strip.BackgroundColor3 = Color3.fromRGB(200, 20, 40)
	strip.BorderSizePixel = 0
	strip.Size = UDim2.new(1, 0, 0, 46)
	strip.Position = UDim2.new(0, 0, 1, -46)
	strip.ClipsDescendants = true -- (the scrolling ticker stays inside the red bar)
	strip.Parent = news
	news.ClipsDescendants = true
	text(news, "MYANMAR CITY NEWS", 30, UDim2.fromOffset(28, 22), UDim2.new(1, -56, 0, 40), Color3.new(1, 1, 1), Enum.Font.GothamBlack)
	text(news, "LIVE", 18, UDim2.new(1, -90, 0, 28), UDim2.fromOffset(60, 24), Color3.fromRGB(255, 70, 90))
	local head = text(news, HEADLINES[1], 34, UDim2.fromOffset(28, 110), UDim2.new(1, -56, 0, 150), Color3.fromRGB(235, 238, 245), Enum.Font.GothamBlack)
	local ticker = text(strip, "", 20, UDim2.fromOffset(0, 10), UDim2.new(3, 0, 0, 26), Color3.new(1, 1, 1))
	ticker.TextWrapped = false
	-- 2: car stocks
	local market = page(Color3.fromRGB(8, 12, 16))
	text(market, "CAR STOCKS", 28, UDim2.fromOffset(28, 18), UDim2.new(1, -56, 0, 36), Theme.Money, Enum.Font.GothamBlack)
	local prices: { number } = {}
	for i, name in TICKERS do
		prices[i] = 50 + (i * 37) % 160
		local row = text(market, name, 20, UDim2.fromOffset(28 + ((i - 1) // 5) * 300, 70 + ((i - 1) % 5) * 52), UDim2.fromOffset(280, 40), Color3.fromRGB(220, 224, 235))
		row.Name = "Row" .. i
		row.RichText = true
	end
	-- 3: music visualiser
	local viz = page(Color3.fromRGB(6, 4, 14))
	text(viz, "NIGHT DRIVE FM", 26, UDim2.fromOffset(28, 18), UDim2.new(1, -56, 0, 36), Theme.Accent2, Enum.Font.GothamBlack)
	local bars: { Frame } = {}
	for i = 1, 24 do
		local b = Instance.new("Frame")
		b.AnchorPoint = Vector2.new(0, 1)
		b.BorderSizePixel = 0
		b.BackgroundColor3 = Theme.Accent:Lerp(Theme.Accent2, i / 24)
		b.Position = UDim2.new(0, 28 + (i - 1) * 24, 1, -30)
		b.Size = UDim2.fromOffset(16, 40)
		b.Parent = viz
		table.insert(bars, b)
	end
	return { gui = gui, pages = pages, prices = prices, ticker = ticker, head = head, bars = bars, t = 0 }
end

local function tickTv(part: BasePart, tv: Tv, dt: number)
	tv.t += dt
	local ch = math.clamp((part:GetAttribute("Channel") :: number?) or 1, 1, #tv.pages)
	for i, p in tv.pages do
		p.Visible = i == ch
	end
	if ch == 1 then
		tv.head.Text = HEADLINES[math.floor(tv.t / 6) % #HEADLINES + 1]
		local parts = {}
		for i, name in TICKERS do
			table.insert(parts, string.format("%s  %.2f", name, tv.prices[i]))
		end
		tv.ticker.Text = table.concat(parts, "     ·     ")
		tv.ticker.Position = UDim2.fromOffset(640 - (tv.t * 90) % 2600, 10)
	elseif ch == 2 then
		for i, name in TICKERS do
			local change = (math.noise(i * 3.1, tv.t * 0.05) * 6)
			tv.prices[i] = math.max(5, tv.prices[i] * (1 + change * dt * 0.02))
			local row = tv.pages[2]:FindFirstChild("Row" .. i) :: TextLabel?
			if row then
				local col = if change >= 0 then "#3DFF8F" else "#FF4D5E"
				row.Text = string.format('%s   <font color="%s">%.2f  %s%.1f%%</font>', name, col, tv.prices[i], if change >= 0 then "+" else "", change)
			end
		end
	else
		for i, b in tv.bars do
			local h = 30 + 220 * math.abs(math.noise(i * 0.7, tv.t * 2.2))
			b.Size = UDim2.fromOffset(16, h)
		end
	end
end

local skinned: { [Model]: boolean } = {}
local partyBase: { [Instance]: Color3 } = {}
-- (28 Dec) cars and TVs near enough, looked up twice a second: every TV of the city was asked 60 times a second
local nearCars: { Model }, nearTvs: { BasePart }, nearWait = {}, {}, 0
local function findNear(camPos: Vector3)
	table.clear(nearCars)
	table.clear(nearTvs)
	for _, car in CollectionService:GetTagged("TowerShowcase") do
		if car:IsA("Model") and (car:GetPivot().Position - camPos).Magnitude < 550 then
			table.insert(nearCars, car)
		end
	end
	for _, part in CollectionService:GetTagged("TowerTV") do
		if part:IsA("BasePart") and (part.Position - camPos).Magnitude < 260 then
			table.insert(nearTvs, part)
		end
	end
end
local partyWait, partyLit = 0, false -- (FPS, 2026-11-07: looks for a party twice a second, not every frame)

RunService.RenderStepped:Connect(function(dt: number)
	local camPos = camera.CFrame.Position
	local now = os.clock()
	nearWait -= dt
	if nearWait <= 0 then
		nearWait = 0.5
		findNear(camPos)
	end
	-- party mode: which towers are partying (and close enough to see)
	local partying: { [string]: boolean } = {}
	partyWait -= dt
	local partyNow = partyWait <= 0 or partyLit
	if partyNow then
		partyWait = 0.5
		for _, m in CollectionService:GetTagged("TowerPenthouse") do
			if m:IsA("Model") and m:GetAttribute("Party") == true then
				local pivot = m:GetPivot().Position
				if (Vector3.new(pivot.X, camPos.Y, pivot.Z) - camPos).Magnitude < 400 then
					partying[m:GetAttribute("TowerId") :: string] = true
				end
			end
		end
	end
	for _, holder in if partyNow then CollectionService:GetTagged("TowerPartyLamp") else {} do
		local l = holder:FindFirstChild("PartyLight")
		if l and l:IsA("PointLight") then
			local i = (holder:GetAttribute("Index") :: number?) or 0
			if partying[holder:GetAttribute("Tower") :: string] then
				l.Color = Color3.fromHSV((now * 0.25 + i / 6) % 1, 0.85, 1)
				l.Brightness = 2 + math.sin(now * 8 + i) * 1.2
			elseif l.Brightness ~= 0 then
				l.Brightness = 0
			end
		end
	end
	for _, strip in if partyNow then CollectionService:GetTagged("TowerPartyStrip") else {} do
		if strip:IsA("BasePart") then
			partyBase[strip] = partyBase[strip] or strip.Color
			strip.Color = if partying[strip:GetAttribute("Tower") :: string] then Color3.fromHSV((now * 0.4) % 1, 0.9, 1) else partyBase[strip]
		end
	end
	for _, ball in if partyNow then CollectionService:GetTagged("TowerMirrorBall") else {} do
		if ball:IsA("BasePart") and partying[ball:GetAttribute("Tower") :: string] then
			ball.CFrame = ball.CFrame * CFrame.Angles(0, dt * 1.6, 0)
		end
	end
	partyLit = next(partying) ~= nil
	-- showcase cars: skinned when you come close, turning slowly while you're near
	for _, car in nearCars do
		if not car:IsA("Model") or not car.Parent then
			continue
		end
		local d = (car:GetPivot().Position - camPos).Magnitude
		if d < 450 and not skinned[car] then
			skinned[car] = true
			task.spawn(function()
				local ok, err = pcall(CarSkin.apply, car, false)
				if not ok then
					warn("[CityLegends] showcase car skin failed:", err)
				end
			end)
		end
		if d < 260 and not car:GetAttribute("NoSpin") then
			car:PivotTo(car:GetPivot() * CFrame.Angles(0, dt * 0.25, 0))
		end
	end
	-- TVs
	for _, part in nearTvs do
		if part:IsA("BasePart") and (part.Position - camPos).Magnitude < 160 then
			local tv = tvs[part]
			if not tv then
				tv = buildTv(part)
				tvs[part] = tv
			end
			tickTv(part, tv, dt)
		end
	end
end)

---------------------------------------------------------------------
-- The hotel's own outside (one big mesh) runs through these penthouses:
-- whoever stands inside does not see it. Nobody else notices.
---------------------------------------------------------------------
local SHELLS = { sedona = { "Sedona35", "inya" }, novotel = { "NovotelYangonMax" } }
local ROOM = Vector3.new(84, 24, 42)

local function shell(path: { string }): Instance?
	local at: Instance? = Config.mapRoot():FindFirstChild("Landmarks")
	for _, name in path do
		at = at and at:FindFirstChild(name)
	end
	return at
end

local function inside(name: string): boolean
	local landmarks = Config.mapRoot():FindFirstChild("Landmarks")
	local homes = landmarks and landmarks:FindFirstChild("Homes36")
	local home = homes and homes:FindFirstChild(name)
	local solid = home and home:FindFirstChild("Floor", true)
	if not solid then
		return false
	end
	local p = solid.CFrame:PointToObjectSpace(camera.CFrame.Position)
	return math.abs(p.X) < ROOM.X / 2 + 12 and math.abs(p.Y) < ROOM.Y and math.abs(p.Z) < ROOM.Z / 2 + 12
end

task.spawn(function()
	local hidden: { [string]: boolean } = {}
	while true do
		task.wait(0.4)
		for name, path in SHELLS do
			local now = inside(name)
			if now or hidden[name] then -- (again and again while inside: parts stream in)
				hidden[name] = now
				local at = shell(path)
				if at then
					for _, d in at:GetDescendants() do
						if d:IsA("BasePart") then
							d.LocalTransparencyModifier = if now then 1 else 0
						end
					end
				end
			end
		end
	end
end)
