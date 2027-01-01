--!strict
--[[
	RearScreens (1 Jan 2027): the live screens behind the front seats of the big Tri-Stars. They show the car you sit in, also as a
	passenger: TRIP (speed, distance, time), MAP (our own map, the car in the middle) and RADIO (tap: the next station), and a
	key for the bounce (client/HopKey). Only the car you look out of has them: two screens, ten updates a second.
	Places in studs from the middle of the steering wheel, 1 cm in front of the glass, measured in the model (flat, facing back).
]]
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local Config = require(Shared:WaitForChild("Config"))
local Strings = require(Shared:WaitForChild("Strings"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local CarScreens = require(script.Parent:WaitForChild("CarScreens")) :: any
local HopKey = require(script.Parent:WaitForChild("HopKey"))
local UI = require(script.Parent:WaitForChild("UI"))

local RearScreens = {}
RearScreens.Cars = {
	bentz_s680 = { w = 0.8, h = 0.455, at = { Vector3.new(0, 0.34, 2.796), Vector3.new(2.408, 0.34, 2.796) } },
	bentz_gls = { w = 0.74, h = 0.4, at = { Vector3.new(0, 0.255, 2.898), Vector3.new(2.415, 0.255, 2.898) } },
} :: { [string]: { w: number, h: number, at: { Vector3 } } }

-- the glass between the seats (owner, 1 Jan 2027: "also the screen at the between the 2 front seats"): a tablet on the rear
-- armrest and the strip under the rear vents. glass = the part it lies on (the page follows it, wherever the cabin sits)
type Pad = { kind: string, w: number, h: number, glass: string, face: Vector3, up: Vector3, off: Vector3? }
RearScreens.Pads = {
	bentz_s680 = {
		{ kind = "tablet", w = 0.43, h = 0.33, glass = "Body_Cabin_PadRear", face = Vector3.new(0, 1, 0), up = Vector3.new(0, 0, -1), off = Vector3.new(0, 0, -0.05) },
	},
	bentz_gls = {
		{ kind = "tablet", w = 0.54, h = 0.335, glass = "Body_Cabin_PadRear", face = Vector3.new(0, 0.978, 0.208), up = Vector3.new(0, 0.208, -0.978) },
		{ kind = "strip", w = 0.462, h = 0.088, glass = "Body_Cabin_PadConsole", face = Vector3.new(0, 0.452, 0.892), up = Vector3.new(0, 0.892, -0.452) },
	},
} :: { [string]: { Pad } }
RearScreens.Colors = {
	Color3.fromRGB(168, 64, 232), Color3.fromRGB(58, 120, 255), Color3.fromRGB(56, 208, 220),
	Color3.fromRGB(255, 148, 52), Color3.fromRGB(238, 64, 64), Color3.fromRGB(240, 236, 228),
}
RearScreens.onColor = function(_c: Color3) end -- (CabinLife: the line of light takes it)

local W = 800
local BG, CARD, FG, DIM, ROSE = Color3.fromRGB(13, 12, 15), Color3.fromRGB(31, 28, 33), Color3.fromRGB(244, 240, 238), Color3.fromRGB(168, 160, 164), Color3.fromRGB(226, 164, 132)
local ICON = { trip = 28, map = 2, radio = 0, hop = 43 } -- (client/CarScreens' sheet, 8 in a row, 128 px each)
type Screen = { part: Part, gui: SurfaceGui, page: string, pages: { [string]: Frame }, tabs: { [string]: ImageButton }, set: { [string]: TextLabel }, map: (number, number, number) -> () }
local car: Model? = nil
local screens: { Screen } = {}
local trip = { dist = 0, t0 = 0, last = nil :: Vector3? }

local function make(class: string, parent: Instance, x: number, y: number, w: number, h: number, color: Color3?, round: number?): any
	local o = Instance.new(class) :: any
	o.BorderSizePixel = 0
	o.Position, o.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	o.BackgroundTransparency = if color then 0 else 1
	if color then
		o.BackgroundColor3 = color
	end
	if round then
		local k = Instance.new("UICorner")
		k.CornerRadius = UDim.new(0, round)
		k.Parent = o
	end
	o.Parent = parent
	return o
end

local function text(parent: Instance, s: string, x: number, y: number, w: number, h: number, size: number, c: Color3, weight: Enum.FontWeight?, al: Enum.TextXAlignment?): TextLabel
	local t = make("TextLabel", parent, x, y, w, h)
	t.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", weight or Enum.FontWeight.Medium)
	t.Text, t.TextSize, t.TextColor3 = s, size, c
	t.TextXAlignment = al or Enum.TextXAlignment.Left
	return t
end

local function icon(o: any, name: string)
	o.Image = CarScreens.PIC.icons
	o.ImageRectOffset, o.ImageRectSize = Vector2.new(ICON[name] % 8 * 128, ICON[name] // 8 * 128), Vector2.new(128, 128)
end

-- our own map pictures, only moved (as client/CarScreens does): north up, the car in the middle
local function mapOn(f: Frame, w: number, h: number): (number, number, number) -> ()
	local m = script.Parent:FindFirstChild("YangonMapArt")
	local ok, art = pcall(function()
		return (require :: any)(m)
	end)
	local arrow = make("ImageLabel", f, w / 2 - 30, h / 2 - 30, 60, 60)
	arrow.ZIndex, arrow.ImageColor3 = 3, ROSE
	icon(arrow, "map")
	if not ok or type(art) ~= "table" or not art.detail then
		return function(_, _, head)
			arrow.Rotation = head
		end
	end
	local d, k, at = art.detail, w / 1400, {} -- (1,400 studs from side to side)
	for _, t in d.tiles do
		at[t.col * 100 + t.row] = t.image
	end
	local tw, th = d.tileStuds.X * k, d.tileStuds.Y * k
	local pics = {}
	for i = 1, 4 do
		pics[i] = make("ImageLabel", f, 0, 0, math.ceil(tw) + 1, math.ceil(th) + 1)
	end
	return function(x, z, head)
		arrow.Rotation = head
		local cx, cz = (x - d.x0) * k, (z - d.z0) * k
		local c0, r0 = (cx - w / 2) // tw, (cz - h / 2) // th
		for i, p in pics do
			local c, r = c0 + (i - 1) % 2, r0 + (i - 1) // 2
			local image = if c >= 0 and r >= 0 then at[c * 100 + r] else nil
			p.Visible = image ~= nil
			if image then
				p.Image = image
				p.Position = UDim2.fromOffset(math.floor(c * tw - cx + w / 2), math.floor(r * th - cz + h / 2))
			end
		end
	end
end

local function open(s: Screen, page: string)
	s.page = page
	for name, f in s.pages do
		f.Visible = name == page
		s.tabs[name].ImageColor3 = if name == page then ROSE else DIM
	end
end

local function build(part: Part, H: number, hop: boolean): Screen
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Adornee, gui.Face = "RearScreen", part, Enum.NormalId.Back
	gui.SizingMode, gui.CanvasSize = Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(W, H)
	gui.LightInfluence, gui.MaxDistance, gui.ResetOnSpawn, gui.ClipsDescendants = 0, 12, false, true
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") -- (buttons on a surface only answer from here)
	local root = make("Frame", gui, 0, 0, W, H, BG)
	local s: Screen = { part = part, gui = gui, page = "", pages = {}, tabs = {}, set = {}, map = function() end }
	local side, body = 128, H
	local names = if hop then { "trip", "map", "radio", "hop" } else { "trip", "map", "radio" }
	make("Frame", root, 0, 0, side, H, CARD)
	for i, name in names do
		local step = H / #names
		local b = make("ImageButton", root, side / 2 - 36, (i - 0.5) * step - 36, 72, 72)
		icon(b, name)
		b.ImageColor3 = DIM
		b.Activated:Connect(function()
			if name == "hop" then
				HopKey.press()
			else
				Audio.play("HopKey", 0.25, 1.3)
				open(s, name)
			end
		end)
		s.tabs[name] = b
		if name ~= "hop" then
			s.pages[name] = make("Frame", root, side, 0, W - side, body)
			s.pages[name].ClipsDescendants = true
		end
	end
	local w, left, B = W - side, 44, Enum.FontWeight.Bold
	local p = s.pages.trip
	s.set.speed = text(p, "", left, H * 0.1, 320, H * 0.36, H * 0.4, FG, B)
	s.set.unit = text(p, "", left + 330, H * 0.27, 240, H * 0.16, H * 0.12, ROSE)
	make("Frame", p, left, H * 0.56, w - left * 2, 3, ROSE)
	for i, key in { "dist", "time", "clock" } do
		local x = left + (i - 1) * 204
		text(p, Strings.get("rear." .. key), x, H * 0.62, 200, H * 0.1, H * 0.075, DIM)
		s.set[key] = text(p, "", x, H * 0.72, 200, H * 0.16, H * 0.13, FG)
	end
	s.map = mapOn(s.pages.map, w, H)
	p = s.pages.radio
	local note = make("ImageLabel", p, left, H * 0.22, H * 0.3, H * 0.3)
	icon(note, "radio")
	note.ImageColor3 = ROSE
	text(p, Strings.get("rear.radio"), left + H * 0.38, H * 0.2, 400, H * 0.12, H * 0.08, DIM)
	s.set.station = text(p, "", left + H * 0.38, H * 0.32, w - H * 0.4 - left, H * 0.18, H * 0.13, FG, B)
	local nextOne = make("TextButton", p, left, H * 0.66, w - left * 2, H * 0.2, CARD, 14)
	nextOne.FontFace, nextOne.TextSize, nextOne.TextColor3 = s.set.station.FontFace, H * 0.085, FG
	nextOne.Text = Strings.get("rear.next")
	nextOne.Activated:Connect(function()
		Audio.play("HopKey", 0.25, 1.3)
		Audio.nextStation()
	end)
	return s
end

local pads: { { part: Part, gui: SurfaceGui } } = {}
local temps = { 22, 23.5 } -- left, right; kept while you play
local showTemp: { { TextLabel } } = { {}, {} }
local clocks: { TextLabel } = {}
local picked = 1
local function warmer(side: number, by: number)
	temps[side] = math.clamp(temps[side] + by, 16, 28)
	for _, t in showTemp[side] do
		t.Text = string.format("%.1f°", temps[side])
	end
end

local function pad(c: Model, root: BasePart, row: Pad)
	local glass: BasePart? = nil
	for _, d in c:GetDescendants() do
		if d:GetAttribute("SrcName") == row.glass and d:IsA("BasePart") then
			glass = d
			break
		end
	end
	if not glass then
		return
	end
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "RearGlass", Vector3.new(row.w, row.h, 0.004), 1
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow, part.Massless = false, false, false, false, true
	local face = row.face.Unit
	part.CFrame = root.CFrame * CFrame.lookAlong(root.CFrame:PointToObjectSpace(glass.Position) + face * 0.03 + (row.off or Vector3.zero), -face, row.up) -- (the back looks at the seats)
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1, weld.Parent = root, part, part
	part.Parent = c
	local H = math.floor(W * row.h / row.w)
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Adornee, gui.Face = "RearPad", part, Enum.NormalId.Back
	gui.SizingMode, gui.CanvasSize = Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(W, H)
	gui.LightInfluence, gui.MaxDistance, gui.ResetOnSpawn, gui.ClipsDescendants = 0, 12, false, true
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local back = make("Frame", gui, 0, 0, W, H, BG)
	local B, mid = Enum.FontWeight.Bold, Enum.TextXAlignment.Center
	if row.kind == "strip" then
		table.insert(showTemp[1], text(back, "", 50, 0, 230, H, 92, FG, B))
		table.insert(showTemp[2], text(back, "", W - 280, 0, 230, H, 92, FG, B, Enum.TextXAlignment.Right))
		table.insert(clocks, text(back, "", W / 2 - 110, 0, 220, H, 66, ROSE, nil, mid))
	else
		for side = 1, 2 do
			local x = (side - 1) * W / 2
			table.insert(showTemp[side], text(back, "", x, 34, W / 2, 130, 118, FG, B, mid))
			for i, by in { -0.5, 0.5 } do
				local b = make("TextButton", back, x + 46 + (i - 1) * 160, 180, 148, 100, CARD, 18)
				b.FontFace, b.TextSize, b.TextColor3 = Font.new("rbxasset://fonts/families/BuilderSans.json", B), 84, ROSE
				b.Text = if by < 0 then "−" else "+"
				b.Activated:Connect(function()
					Audio.play("HopKey", 0.25, 1.3)
					warmer(side, by)
				end)
			end
		end
		local rings: { UIStroke } = {}
		for i, color in RearScreens.Colors do
			local b = make("TextButton", back, 52 + (i - 1) * 118, 344, 104, 104, color, 52)
			b.Text, b.AutoButtonColor = "", false
			local ring = Instance.new("UIStroke")
			ring.Color, ring.Thickness, ring.Enabled = FG, 8, i == picked
			ring.ApplyStrokeMode, ring.Parent = Enum.ApplyStrokeMode.Border, b
			rings[i] = ring
			b.Activated:Connect(function()
				Audio.play("HopKey", 0.25, 1.15)
				picked = i
				for k, other in rings do
					other.Enabled = k == i
				end
				RearScreens.onColor(color)
			end)
		end
	end
	table.insert(pads, { part = part, gui = gui })
end

function RearScreens.clear()
	for _, p in pads do
		p.gui:Destroy()
		p.part:Destroy()
	end
	pads, showTemp, clocks = {}, { {}, {} }, {}
	for _, s in screens do
		s.gui:Destroy()
		s.part:Destroy()
	end
	screens, car = {}, nil
end

local function start(c: Model, root: BasePart, mount: Vector3, row: any)
	car = c
	trip = { dist = 0, t0 = os.clock(), last = nil }
	for i, at in row.at do
		local p = Instance.new("Part")
		p.Name, p.Size, p.Transparency = "RearGlass", Vector3.new(row.w, row.h, 0.004), 1
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = false, false, false, false, true
		p.CFrame = root.CFrame * CFrame.new(mount + at)
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = root, p, p
		p.Parent = c
		local s = build(p, math.floor(W * row.h / row.w), true)
		open(s, if i == 1 then "trip" else "map")
		table.insert(screens, s)
	end
	local id = c:GetAttribute("CarId")
	for _, padRow in RearScreens.Pads[if type(id) == "string" then Cars.modelOf(id) else ""] or {} do
		pad(c, root, padRow)
	end
	warmer(1, 0)
	warmer(2, 0)
end

local function put(t: TextLabel, v: string)
	if t.Text ~= v then
		t.Text = v
	end
end

-- c = the car you look out of (nil: none). Called ten times a second by client/CabinLife
function RearScreens.show(c: Model?, _seat: number)
	local id = if c then c:GetAttribute("CarId") else nil
	local row = if type(id) == "string" then RearScreens.Cars[Cars.modelOf(id)] else nil
	local root = if c then c.PrimaryPart else nil
	local mount = if c then c:GetAttribute("SteerMount") else nil
	if not (c and row and root and typeof(mount) == "CFrame") then
		if car then
			RearScreens.clear()
		end
		return
	end
	if car ~= c or not screens[1].part.Parent then
		RearScreens.clear()
		start(c, root, mount.Position, row)
	end
	local pos = root.Position
	local moved = if trip.last then (pos - trip.last).Magnitude else 0
	trip.dist += if moved < 100 then moved else 0 -- (put somewhere else: not driven)
	trip.last = pos
	local v = root.AssemblyLinearVelocity
	local speed, unit = UI.speedText(Vector3.new(v.X, 0, v.Z).Magnitude * Config.STUDS_TO_MPH):match("^(%S+)%s*(.*)$")
	local on, h = os.clock() - trip.t0, Lighting.ClockTime
	local look = root.CFrame.LookVector
	local head = math.deg(math.atan2(look.X, -look.Z))
	for _, t in clocks do
		put(t, string.format("%d:%02d", h // 1, h * 60 // 1 % 60))
	end
	for _, s in screens do
		if s.page == "trip" then
			put(s.set.speed, speed or "0")
			put(s.set.unit, unit or "")
			put(s.set.dist, UI.distText(trip.dist))
			put(s.set.time, string.format("%d:%02d", on // 60, on // 1 % 60))
			put(s.set.clock, string.format("%d:%02d", h // 1, h * 60 // 1 % 60))
		elseif s.page == "map" then
			s.map(pos.X, pos.Z, head)
		else
			put(s.set.station, Audio.stationName())
		end
		s.tabs.hop.ImageColor3 = if c:GetAttribute("Hop") then ROSE else DIM
	end
end

return RearScreens
