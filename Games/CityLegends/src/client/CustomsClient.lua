--[[
	CustomsClient
	Optima Werkz on the client (owner, 2026-10-23: "make the game ... cooler"):
	  * paints every car that carries a "Custom" look (Customs.lua puts it on as JSON): paint and
	    finish on the body's paint parts, a second colour, window tint, an underglow under the car,
	    rim colour, headlight colour and the number plate. It works on the skin CarSkin builds: the
	    procedural bodies' Paint / Accent / Glass / Rim layers, and on imported models the parts
	    whose names say paint or colour (SrcName), their windows and their wheels. Everyone's
	    client does this, so everyone sees everyone's look.
	  * the tuning screen: stop in the tuning bay and the action pill says CUSTOMISE (Y). The camera
	    circles the car, every pick shows on the car at once, the total is worked out per change
	    and by the car's tier, BUY saves it (CustomsCall), the X puts the saved look back.
	  * (2026-11-03, car levels) the looks can be paid with the car's Car Points too (the second BUY:
	    Config.CarLevels.LookCp per change)
	  * (24 Dec) a window of PackKit on the right: six tabs down its left side, each with its price, one page at a
	    time, RESET / BUY with CP / BUY under it. Beside the car: PERFORMANCE PARTS (the car's parts screen, through
	    UI.onUpgrade) and NUMBER PLATES (PlateClient)
	  * (1 Jan 2027) CustomsClient.open(host): the same window round the car in the workshop (client/Workshop, tab PAINT), from
	    CARS or Legends Service, for any car you own. The workshop keeps its camera and its car; only the window is ours
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
-- the paint screen's colour wheel picture (tools/ui_art/colour_wheel.py, 2026-12-07)
local WHEEL_IMAGE = "rbxassetid://122969265570789"

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Cars = require(Shared:WaitForChild("Cars"))
local Plates = require(Shared:WaitForChild("Plates"))
local Strings = require(Shared:WaitForChild("Strings"))
local UI = require(script.Parent:WaitForChild("UI"))
local Windows = require(script.Parent:WaitForChild("Windows"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local OnFoot = require(script.Parent:WaitForChild("OnFoot"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local MarketKit = require(script.Parent:WaitForChild("MarketKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local CarFinish = require(script.Parent:WaitForChild("CarFinish"))

local CustomsClient = {}

local CU = Config.Customs
local Theme = Config.Theme
local player = Players.LocalPlayer

type Look = { [string]: any }

---------------------------------------------------------------------
-- Painting a car
---------------------------------------------------------------------
local function rgb(v: any): Color3?
	if type(v) ~= "table" then
		return nil
	end
	return Color3.fromRGB(tonumber(v[1]) or 0, tonumber(v[2]) or 0, tonumber(v[3]) or 0)
end

local function decode(model: Model): Look
	local raw = model:GetAttribute("Custom")
	if type(raw) ~= "string" then
		return {}
	end
	local ok, look = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	return if ok and type(look) == "table" then look else {}
end

-- which kind of part a skin part is: "paint", "accent", "glass", "rim" or nil
local function isInterior(n: string): boolean
	return n:find("interior") ~= nil or n:find("^int[%s%._]") ~= nil or n:find("[%s%._]int[%s%._]") ~= nil
end
local function kindOf(p: BasePart): string?
	local name = p.Name
	if name:sub(1, 9) == "SkinPaint" then
		return "paint"
	elseif name:sub(1, 10) == "SkinAccent" then
		return "accent"
	elseif name:sub(1, 9) == "SkinGlass" then
		return "glass"
	elseif name:sub(1, 7) == "SkinRim" or name:sub(1, 9) == "SkinWheel" then
		return "rim"
	end
	if p:GetAttribute("Window") then
		return "glass"
	end
	local src = p:GetAttribute("SrcName")
	if type(src) ~= "string" then
		return nil
	end
	local n = src:lower()
	if n:sub(1, 10) == "seethrough" or (n:find("window") and not isInterior(n)) then
		return "glass"
	end
	if isInterior(n) then
		return nil
	end
	if n:find("kuzov") then
		return "paint"
	end
	for _, w in { "caliper", "disc", "inner", "spoke", "engine", "trim", "plastic", "glass", "badge", "chrome", "black", "metal", "neon", "light", "lamp", "seat" } do
		if n:find(w, 1, true) then
			return nil
		end
	end
	if n:find("color_2") or n:find("colour_2") or n:find("paint_2") or n:find("paint2") or n:find("paintb") or n:find("stripe") then
		return "accent"
	end
	if n:find("paint") or n:find("color") or n:find("colour") then
		return "paint"
	end
	return nil
end

-- (27 Dec 2026, owner: "some of the cars top color cant be changed") the roofs no name gives away. roof = follows the
-- second colour, paint = follows the paint (the Bugottis' bodies). A part is named by its mesh or picture id, as in
-- build/repair/parts/<car>.txt (tools/cars/test_roofs.py checks them). soft = a fabric top: colour only, no paint shine.
-- A roof cut out of a bigger mesh (tools/cars/carfix/roofs, CarFix27) carries the attribute RoofSkin and is then the
-- only one: SVJ 63, Urus, GT3, M4, M5 F90 and Pur Sport stand here without a roof, because before the cut their seats,
-- wing or diffuser would change too. stripes = the car's own red lines stay as they are
type Roof = { roof: { string }?, paint: { string }?, soft: boolean?, stripes: boolean? }
local ROOFS: { [string]: Roof } = {
	bnw_m3_e92 = { roof = { "110386647397352" } },
	bnw_m3_f80 = { roof = { "127280853461250" } },
	ferrara_599 = { roof = { "105569073655463" } },
	lambrini_lp560 = { roof = { "92124535587175" }, soft = true },
	lambrini_performante = { roof = { "101945992323100" }, soft = true },
	lambrini_sto = { roof = { "101693589371272" } },
	lambrini_svj = { roof = { "128429250482173" } },
	lambrini_svj63 = { stripes = true },
	bugotti_chiron = { paint = { "133441260787337" } },
	bugotti_chiron_pursport = { paint = { "109059792773632" } },
	bugotti_chiron_supersport = { paint = { "85164287842373" } },
	bugotti_veyron = { paint = { "73526342982230" } },
	-- (black upper body and doors over a coloured lower one)
	bugotti_veyron_sport = { paint = { "77836550115118" }, roof = { "106574091592216", "80623903607137", "76644739263419" } },
	-- (body and doors; its roof is glass in a frame)
	bugotti_veyron_top = { paint = { "106574091592216", "112992805662204", "98028664080939" }, roof = { "97793706988377" } },
}

-- what each part looked like before any look was put on (to go back)
type Orig = { color: Color3, material: Enum.Material, variant: string, reflectance: number, transparency: number, texture: string?, sa: Instance? }
local originals: { [BasePart]: Orig } = setmetatable({}, { __mode = "k" }) :: any

local function remember(p: BasePart): Orig
	local o = originals[p]
	if not o then
		local tex: string? = nil
		if p:IsA("MeshPart") then
			local ok, t = pcall(function()
				return (p :: MeshPart).TextureID
			end)
			tex = if ok then t else nil
		end
		o = {
			color = p.Color,
			material = p.Material,
			variant = p.MaterialVariant,
			reflectance = p.Reflectance,
			transparency = p.Transparency,
			texture = tex,
			sa = p:FindFirstChildOfClass("SurfaceAppearance"),
		}
		originals[p] = o
	end
	return o
end

local function restore(p: BasePart)
	local o = originals[p]
	if not o then
		return
	end
	p.Color = o.color
	p.Material = o.material
	p.MaterialVariant = o.variant
	p.Reflectance = o.reflectance
	p.Transparency = o.transparency
	if p:IsA("MeshPart") and o.texture then
		pcall(function()
			(p :: MeshPart).TextureID = o.texture :: string
		end)
	end
	if o.sa and o.sa.Parent ~= p then
		o.sa.Parent = p
	end
end

-- a solid colour on a part (its texture and surface look come off; they come back on restore)
local function solid(p: BasePart, c: Color3)
	local o = remember(p)
	p.Color = c
	if p:IsA("MeshPart") and o.texture and o.texture ~= "" then
		pcall(function()
			(p :: MeshPart).TextureID = ""
		end)
	end
	if o.sa then
		o.sa.Parent = nil
	end
end

local FINISH = {
	gloss = { Enum.Material.SmoothPlastic, 0.14 },
	matte = { Enum.Material.SmoothPlastic, 0 },
	metallic = { Enum.Material.SmoothPlastic, 0.32 },
	satin = { Enum.Material.SmoothPlastic, 0.05 },
}

-- the wheel parts that are rims: on an imported model the biggest piece of each wheel is the tyre
local function rimParts(skin: Instance): { BasePart }
	local out = {}
	local byTire: { [Instance]: { BasePart } } = {}
	for _, d in skin:GetChildren() do
		if d:IsA("BasePart") then
			if d.Name:sub(1, 7) == "SkinRim" then
				table.insert(out, d)
			elseif d.Name:sub(1, 9) == "SkinWheel" then
				local w = d:FindFirstChildOfClass("WeldConstraint")
				local tire = if w then w.Part0 else nil
				if tire then
					byTire[tire] = byTire[tire] or {}
					table.insert(byTire[tire], d)
				end
			end
		end
	end
	for _, list in byTire do
		local biggest, size = nil, -1
		for _, p in list do
			local m = math.max(p.Size.X, p.Size.Y, p.Size.Z)
			if m > size then
				biggest, size = p, m
			end
		end
		for _, p in list do
			if p ~= biggest then
				table.insert(out, p)
			end
		end
	end
	return out
end

-- the parts ROOFS names on this car: "roof" or "paint"
local function roofParts(skin: Instance, car: Roof?): { [BasePart]: string }
	local out: { [BasePart]: string } = {}
	local cut = false
	for _, d in skin:GetDescendants() do
		if d:IsA("MeshPart") and d:GetAttribute("RoofSkin") then
			out[d] = "roof"
			cut = true
		end
	end
	if not car then
		return out
	end
	for _, d in skin:GetDescendants() do
		local move = d:GetAttribute("Move") -- (a wiper cut out of the body isn't body colour, the wing is)
		if not d:IsA("MeshPart") or out[d] or (move and move ~= "Wing") then
			continue
		end
		local o = originals[d]
		-- (CutMoves and CarFix27 give new meshes and take pictures off: the old ids stand in attributes)
		for _, v in {
			d.MeshId,
			d:GetAttribute("MeshBeforeMove") or "",
			d:GetAttribute("MeshFix27") or "",
			d:GetAttribute("TexFix27") or "",
			if o then o.texture or "" else d.TextureID,
		} do
			local id = tostring(v):match("%d+") or ""
			if car.paint and table.find(car.paint, id) then
				out[d] = "paint"
			elseif car.roof and not cut and table.find(car.roof, id) then
				out[d] = "roof"
			end
		end
	end
	return out
end

local function underglow(model: Model, color: Color3?)
	local root = model.PrimaryPart
	local glow = model:FindFirstChild("CustomGlow") :: BasePart?
	if not color or not root then
		if glow then
			glow:Destroy()
		end
		return
	end
	if not glow then
		local width = (model:GetAttribute("Width") :: number?) or 6
		local length = (model:GetAttribute("Length") :: number?) or 14
		local height = (model:GetAttribute("Height") :: number?) or 4
		local g = Instance.new("Part")
		g.Name = "CustomGlow"
		g.Size = Vector3.new(math.max(1, width - 1.4), 0.08, math.max(2, length - 3))
		g.Material = Enum.Material.Neon
		g.Transparency = 0.25
		g.CanCollide = false
		g.CanQuery = false
		g.CanTouch = false
		g.Massless = true
		g.CastShadow = false
		g.CFrame = root.CFrame * CFrame.new(0, -height / 2 + 0.25, 0)
		local w = Instance.new("WeldConstraint")
		w.Part0 = root
		w.Part1 = g
		w.Parent = g
		local light = Instance.new("PointLight")
		light.Range = 14
		light.Brightness = 2.4
		light.Shadows = false
		light.Parent = g
		g.Parent = model
		glow = g
	end
	local gl = glow :: BasePart
	gl.Color = color
	local light = gl:FindFirstChildOfClass("PointLight")
	if light then
		light.Color = color
	end
end

-- puts a look on a car (an empty look puts the car back as it came)
local function paintCar(model: Model, look: Look)
	local skin = model:FindFirstChild("Skin")
	local paint = rgb(look.paint)
	local accent = rgb(look.accent)
	local rim = rgb(look.rim)
	local finish = FINISH[look.finish or ""]
	local tint = CU.TintLevels[(tonumber(look.tint) or 0) + 1] or 0
	if skin then
		local rims: { [BasePart]: boolean } = {}
		for _, p in rimParts(skin) do
			rims[p] = true
		end
		local id = model:GetAttribute("CarId")
		local car = if type(id) == "string" then ROOFS[Cars.modelOf(id)] else nil
		local factory = if type(id) == "string" then CarFinish.FACTORY[Cars.modelOf(id)] else nil
		local roofs = roofParts(skin, car)
		for _, d in skin:GetDescendants() do
			if not d:IsA("BasePart") then
				continue
			end
			local kind = if rims[d] then "rim" else roofs[d] or kindOf(d)
			if kind == nil or (kind == "rim" and not rims[d]) or (kind == "accent" and car and car.stripes) then
				continue
			end
			restore(d)
			local coat = if kind == "roof" then accent else paint
			local shine = look.finish or factory or "gloss"
			if coat and shine == "gloss" and (roofs[d] or d:GetAttribute("PbrPaint")) then
				coat = CarFinish.tone(coat)
			end
			if roofs[d] and coat then
				-- (its picture, carbon weave or black comes off; STOCK puts it back)
				solid(d, coat)
				if kind == "paint" or not (car and car.soft) then
					d.Material = Enum.Material.SmoothPlastic
					d.MaterialVariant = CarFinish.VARIANT[look.finish or factory or "gloss"] or CarFinish.VARIANT.gloss
					d.Reflectance = 0
				end
			elseif kind == "paint" then
				if coat then
					solid(d, coat)
				end
				if finish then
					remember(d)
					local variant = if d:GetAttribute("PbrPaint") then CarFinish.VARIANT[look.finish :: string] else nil
					if variant then
						d.MaterialVariant = variant -- (the new imports: real gloss, satin or metal flake)
					else
						d.Material = finish[1]
						d.Reflectance = finish[2]
					end
				end
			elseif kind == "accent" and accent then
				solid(d, accent)
			elseif kind == "glass" and tint > 0 and not d:GetAttribute("InsideClear") then
				local o = remember(d)
				d.Color = o.color:Lerp(Color3.fromRGB(8, 10, 12), tint)
				d.Transparency = math.clamp(o.transparency - tint * 0.5, 0.08, 1)
			elseif kind == "rim" and rim then
				-- (2026-11-08) wheel kit v2: only the painted face (spokes, cap, its blur) takes the colour, as a tint on
				-- its own surface (the lip, barrel, nuts, brakes and tyre keep theirs)
				local role = d:GetAttribute("WheelRole")
				if role then
					if role == "Face" or role == "Cap" or role == "Blur" then
						local s = d:FindFirstChildOfClass("SurfaceAppearance")
						if s then
							if s:GetAttribute("StockTint") == nil then
								s:SetAttribute("StockTint", s.Color)
							end
							s.Color = rim
						end
					end
				else
					solid(d, rim)
					d.Reflectance = 0.25
				end
			elseif kind == "rim" and not rim and d:GetAttribute("WheelRole") then
				local s = d:FindFirstChildOfClass("SurfaceAppearance")
				local stock = if s then s:GetAttribute("StockTint") else nil
				if s and typeof(stock) == "Color3" then
					s.Color = stock
				end
			end
		end
	end
	-- the number plate's text
	local plate = model:GetAttribute("Plate")
	if type(plate) == "string" then
		local kind = model:GetAttribute("PlateKind")
		for _, d in model:GetDescendants() do -- (front and back since 2026-11-19)
			if d.Name == "PlateText" and d:IsA("BasePart") then
				Plates.redraw(d, plate, if type(kind) == "string" then kind else nil) -- (2026-11-19 Myanmar plates)
			end
		end
	end
	-- headlights
	local head = CU.Headlights[look.head or "white"] or CU.Headlights.white
	local hc = Color3.fromRGB(head[1], head[2], head[3])
	for _, d in model:GetDescendants() do
		if (d:IsA("SpotLight") and d.Name ~= "TailRoadGlow") or (d:IsA("SurfaceLight") and d.Parent and d.Parent.Name:lower():find("head")) then
			(d :: Light).Color = hc
		end
	end
	underglow(model, rgb(look.glow))
end

-- every car with a look: painted once its skin is on, again when the look changes
local watched: { [Model]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local preview: { [Model]: Look } = setmetatable({}, { __mode = "k" }) :: any -- the tuning screen's look

local function refresh(model: Model)
	if model.Parent then
		paintCar(model, preview[model] or decode(model))
	end
end

local function watch(model: Model)
	if watched[model] then
		return
	end
	watched[model] = true
	model:GetAttributeChangedSignal("Custom"):Connect(function()
		refresh(model)
	end)
	model:GetAttributeChangedSignal("Plate"):Connect(function()
		refresh(model)
	end)
end

local function onSkin(skin: Instance)
	local model = skin.Parent
	if not (model and model:IsA("Model")) then
		return
	end
	-- (the skin fills in over a moment; paint it then, and again in case it was slow)
	task.delay(0.6, function()
		if model:GetAttribute("CarId") ~= nil then
			watch(model) -- (a look bought later shows straight away)
		end
		if model:GetAttribute("Custom") ~= nil or preview[model] then
			watch(model)
			refresh(model)
		end
	end)
	task.delay(2.5, function()
		if model:GetAttribute("Custom") ~= nil then
			watch(model)
			refresh(model)
		end
	end)
end

---------------------------------------------------------------------
-- The tuning screen
---------------------------------------------------------------------
local call: RemoteFunction? = nil
local gui: ScreenGui? = nil

-- (the paint shop's lamps, seen from the camera: +X right, +Z towards it)
local PAINT_LAMPS = {
	{ at = Vector3.new(-9, 12, 15), bright = 2.2, color = Color3.fromRGB(255, 250, 242) },
	{ at = Vector3.new(14, 8, 9), bright = 1.1, color = Color3.fromRGB(236, 243, 255) },
	{ at = Vector3.new(2, 13, -15), bright = 1.6, color = Color3.fromRGB(236, 243, 255) },
}

local function bayCF(): CFrame?
	local b = workspace:GetAttribute("CustomsBay")
	return if typeof(b) == "CFrame" then b else nil
end

local function inBay(car: Model): boolean
	local b = bayCF()
	if not b then
		return false
	end
	local d = car:GetPivot().Position - b.Position
	return Vector3.new(d.X, 0, d.Z).Magnitude <= CU.BayRadius
end

local function copy(look: Look): Look
	return HttpService:JSONDecode(HttpService:JSONEncode(look))
end

local function same(a: any, b: any): boolean
	if type(a) == "table" and type(b) == "table" then
		return a[1] == b[1] and a[2] == b[2] and a[3] == b[3]
	end
	return a == b
end

local money = UI.formatCash

local function new(className: string, props: { [string]: any }, parent: Instance?): any
	local o = Instance.new(className)
	for k, v in props do
		(o :: any)[k] = v
	end
	o.Parent = parent
	return o
end

-- the sizes are the phone's px; a PC draws them 1.85 times as big
local function q(n: number): number
	return if Pack.phone then n else math.floor(n * 1.85 + 0.5)
end

-- a round spot (the colour wheel's knob and its shade)
local function disc(size: UDim2, color: Color3, parent: Instance): any
	local f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = size, BackgroundColor3 = color, BorderSizePixel = 0 }, parent)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, f)
	return f
end

local function close()
	if gui then
		gui:Destroy()
		gui = nil
	end
end

-- (2026-11-04) waiting for the server: a second tap on CUSTOMISE opened a second screen, and the
-- first could never be shut
local opening = false
-- the workshop: its car, what it does when the window is there (share = how much of the screen's width it takes), with a finger's
-- drag, with a look that was bought, when the player wants the parts, when he leaves, when the server says no
export type Host = { car: Model, carId: string, ready: (number) -> (), turn: (number) -> (), painted: (Look) -> (), parts: () -> (), leave: () -> (), fail: (string) -> () }
local shut: (() -> ())? = nil -- ends the window in the workshop
local function open(host: Host?)
	if gui or opening or not call then
		return
	end
	local car: any = if host then host.car else Driving.getModel()
	local root: any = if host then host.car.PrimaryPart else Driving.getRoot()
	if not (car and root) then
		return
	end
	opening = true
	local asked, state = pcall(function()
		return (call :: RemoteFunction):InvokeServer("state", if host then host.carId else nil)
	end)
	opening = false
	if host and not car.Parent then
		return -- (the workshop was shut while the server answered)
	end
	if not asked or type(state) ~= "table" or not state.ok then
		local why = if asked and type(state) == "table" and state.message then state.message else "Can't open Optima Werkz now"
		if host then
			host.fail(why)
		else
			UI.toast(why, Theme.Warning)
		end
		return
	end
	local saved: Look = if type(state.look) == "table" then state.look else {}
	local look: Look = copy(saved)
	local mult = tonumber(state.mult) or 1
	local cash = tonumber(state.cash) or 0
	local cp = tonumber(state.cp) or 0
	local carId = tostring(state.carId)
	preview[car] = look
	watch(car)
	refresh(car)

	-- hold the car and turn the camera round it
	local conns: { RBXScriptConnection } = {}
	local finish: () -> ()
	-- (24 Dec) the lift's posts stood between the camera and the car: what stands round the bay is hidden while this is open
	local hidden: { BasePart } = {}
	local bay = if host then nil else bayCF()
	if bay then
		local op = OverlapParams.new()
		op.FilterType = Enum.RaycastFilterType.Exclude
		op.FilterDescendantsInstances = { car }
		for _, p in workspace:GetPartBoundsInBox(bay * CFrame.new(0, 8.4, 0), Vector3.new(34, 16, 34), op) do
			local s = p.Size
			if p.Transparency < 1 and math.max(s.X, s.Y, s.Z) < 32 and p:FindFirstAncestor("LegendsCustoms") and p.Position.Y - s.Y / 2 > bay.Position.Y - 2 and s.Y > 0.3 then
				p.LocalTransparencyModifier = 1
				table.insert(hidden, p)
			end
		end
	end
	Driving.inputEnabled = false
	Driving.cameraHold = true
	local letGo = Windows.hold("customs") -- (2026-11-06: Y and F got you out of the car behind this screen)
	local camera = workspace.CurrentCamera
	local angle = 0.6
	local away = 17
	local camRay = RaycastParams.new()
	camRay.FilterType = Enum.RaycastFilterType.Exclude
	local skip: { Instance } = { car, workspace.CurrentCamera } -- (our own window stands in the camera)
	table.move(hidden, 1, #hidden, 3, skip)
	camRay.FilterDescendantsInstances = skip
	local dragging = false
	local win: any = nil
	-- (26 Dec: under the shop's roof a white car looked grey-brown) three white lamps go round with the camera, on this screen only
	local rig = Instance.new("Part")
	rig.Name = "PaintLamps"
	rig.Anchored, rig.CanCollide, rig.CanQuery, rig.CanTouch, rig.CastShadow = true, false, false, false, false
	rig.Transparency, rig.Size = 1, Vector3.one
	for _, l in PAINT_LAMPS do
		local at = Instance.new("Attachment")
		at.CFrame = CFrame.lookAt(l.at, Vector3.new(0, 1, 0))
		local s = Instance.new("SpotLight")
		s.Color, s.Brightness, s.Range, s.Angle, s.Face, s.Shadows = l.color, l.bright, 44, 70, Enum.NormalId.Front, false
		s.Parent = at
		at.Parent = rig
	end
	rig.Parent = if host then nil else workspace -- (the workshop has its own lamps)
	local camConn = RunService.RenderStepped:Connect(function(dt)
		if host or Driving.workshopOpen then
			-- (PERFORMANCE PARTS: the workshop has the camera. 31 Dec: before the car check, or this screen ended under the
			-- workshop, which then put the held camera back for ever)
			return
		end
		if not car.Parent or not root.Parent then
			finish()
			return
		end
		rig.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, angle, 0)
		if not dragging then
			angle += dt * 0.22
		end
		-- (24 Dec) turned a little aside, so the car stands in the middle of what the window leaves free, and further off the
		-- less room there is (a wall behind the camera brings it nearer)
		local view = camera.ViewportSize
		local free = if win then math.clamp(win.frame.AbsolutePosition.X / view.X, 0.3, 1) else 1
		local c = root.Position + Vector3.new(0, 1.5 - 5.5 * (1 - free), 0)
		local way = Vector3.new(math.sin(angle), 0.32, math.cos(angle))
		local want = 17 + 9 * (1 - free)
		local wall = workspace:Raycast(c + Vector3.new(0, 1.5, 0), way * (want + 1), camRay)
		if wall then
			want = math.clamp(wall.Distance / way.Magnitude - 1, 12, want)
		end
		away += (want - away) * math.min(1, dt * 5)
		local pos = c + way * away
		local aside = math.atan((1 - free) * math.tan(math.rad(27.5)) * view.X / view.Y)
		camera.CFrame = CFrame.lookAt(pos, c) * CFrame.Angles(0, -aside, 0)
		camera.FieldOfView = 55
	end)
	local dragConn = UserInputService.InputChanged:Connect(function(input)
		if host then
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				host.turn(input.Delta.X)
			end
		elseif dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			angle -= input.Delta.X * 0.008
		elseif input.UserInputType == Enum.UserInputType.Touch and dragging then
			angle -= input.Delta.X * 0.01
		end
	end)
	local downConn = UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = true
		end
	end)
	local upConn = UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	-- the driving screen goes away while this one is open (its buttons lay under the window)
	local bringBack = if host then function() end else Pack.alone()
	local screen = new("ScreenGui", { Name = "LegendsCustoms", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 40, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))
	gui = screen
	win = Pack.open(screen, string.upper(CU.Name), function()
		Audio.click()
		finish()
		if host then
			host.leave()
		end
	end, { w = q(440), h = if Pack.phone then 352 else 770 }, { Icon = "wheel" })
	Pack.side(win) -- (drag beside the window: the car turns)
	local GREY = Color3.fromRGB(196, 201, 207)
	local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
	-- one line of the kit's letters in the box x, y, w, h, smaller instead of cut
	local function line(parent: Instance, words: string, size: number, x: number, y: number, w: number, h: number, props: { [string]: any }?): any
		local t = Pack.text(words, size, 0, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 3, Parent = parent })
		for k, v in props or {} do
			t[k] = v
		end
		Pack.fitLine(t, function()
			return Pack.textSize(size)
		end, if Pack.phone then 9.5 else 14)
		return t
	end
	-- what you can pay with, at the right of the title bar
	local barH = win.bar.Size.Y.Offset
	local right = math.floor(barH * 1.24)
	local cashW = math.min(win.frame.Size.X.Offset - win.free - right, q(180))
	local cashLine = line(win.frame, money(cash), q(16), 0, 0, cashW, q(21), { Name = "Cash", FontFace = Pack.FONT, TextColor3 = Pack.MONEY, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -right, 0, q(4)) })
	local cpLine = line(win.frame, cp .. " CP", q(12), 0, 0, cashW, q(15), { Name = "CarPoints", TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -right, 0, q(25)) })

	-- beside the car: its parts and its number plate, screens of their own
	local links = Pack.scaled({ Name = "Links", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, q(16), 1, -q(12)), Size = UDim2.fromOffset(q(186), q(122)), ZIndex = 2, Parent = win.back })
	line(links, "Drag to turn the car", q(13), 0, 0, q(186), q(20))
	MarketKit.button(links, 0, q(24), q(186), q(46), { fb = q(14) }, "dark", "PERFORMANCE PARTS  ›", "", function()
		if host then
			finish()
			host.parts()
		elseif UI.onUpgrade then
			UI.onUpgrade(carId)
		end
	end)
	MarketKit.button(links, 0, q(76), q(186), q(46), { fb = q(14) }, "dark", Strings.get("plates.customsButton"), "", function()
		require(script.Parent:WaitForChild("PlateClient")).open()
	end)

	local W, H = win.w, win.h
	local gap, footH, railW = q(8), q(46), q(88)
	local x0 = railW + gap
	local CW, CH = W - x0, H - footH - gap
	local page = new("Frame", { Name = "Tab", BackgroundTransparency = 1, Position = UDim2.fromOffset(x0, 0), Size = UDim2.fromOffset(CW, CH), ZIndex = 2 }, win.page)

	local function cost(): number
		local sum = 0
		for k, price in CU.Prices do
			if not same(look[k], saved[k]) then
				sum += price
			end
		end
		return math.floor(sum * mult)
	end
	-- the same changes in Car Points (Config.CarLevels.LookCp)
	local function cpCost(): number
		local sum = 0
		for k in CU.Prices do
			if not same(look[k], saved[k]) then
				sum += Config.CarLevels.LookCp[k] or 1
			end
		end
		return sum
	end
	local refreshers: { () -> () } = {} -- (of the page that is open)
	local buy: (string) -> ()
	local changed: () -> ()
	-- under the page: back to what it was, pay with the car's points, pay with money (the green one)
	local resetW, cpW = q(66), q(98)
	local buyW = CW - resetW - cpW - 2 * q(6)
	local resetBtn = MarketKit.button(win.page, x0, H - footH, resetW, footH, { fb = q(13) }, "off", "RESET", "", function()
		look = copy(saved)
		changed()
	end)
	local cpBtn = MarketKit.button(win.page, x0 + resetW + q(6), H - footH, cpW, footH, { fb = q(15) }, "off", "BUY", "", function()
		buy("cp")
	end)
	local buyBtn = MarketKit.button(win.page, W - buyW, H - footH, buyW, footH, { fb = q(15) }, "off", "BUY", "", function()
		buy("cash")
	end)
	Pack.shine(buyBtn.b)
	changed = function()
		preview[car] = look
		refresh(car)
		local c = cost()
		local n = cpCost()
		local some = c > 0
		resetBtn.set(if some then "dark" else "off")
		cpBtn.set(if some and n <= cp then "dark" else "off", if some then "BUY" else "BUY CP", if some then n .. " CP" else "")
		buyBtn.set(if some and c <= cash then "gold" else "off", if some then "BUY" else "NO CHANGES", if some then money(c) else "")
		cpBtn.small.TextColor3 = if n > cp then Theme.Danger else Pack.WHITE
		buyBtn.small.TextColor3 = if c > cash then Theme.Danger else Pack.WHITE
		local light = buyBtn.b:FindFirstChild("Shine")
		if light then
			light.Visible = some and c <= cash
		end
		for _, f in refreshers do
			f()
		end
	end

	-- the picked one: an outline and a soft glow
	local function pickedMark(parent: any, fill: number): any
		local f = new("Frame", { Name = "Picked", BackgroundColor3 = Pack.PICKED, BackgroundTransparency = fill, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 4 }, parent)
		new("UIStroke", { Color = Pack.PICKED, Thickness = q(2), LineJoinMode = Enum.LineJoinMode.Miter }, f)
		local glow = new("Frame", { Name = "Glow", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, f)
		new("UIStroke", { Color = Pack.PICKED, Transparency = 0.65, Thickness = q(4), LineJoinMode = Enum.LineJoinMode.Round }, glow)
		return f
	end
	local function choice(b: any, art: any, fill: number, isOn: () -> boolean, pick: () -> ())
		local mark: any = nil
		table.insert(refreshers, function()
			local on = isOn()
			if on and not mark then
				mark = pickedMark(art, fill)
			elseif mark then
				mark.Visible = on
			end
		end)
		b.Activated:Connect(function()
			Audio.click()
			pick()
			changed()
		end)
	end
	-- a colour to pick: the colour itself under the kit's glass (the finger's area is the whole cell)
	local function swatch(parent: Instance, x: number, y: number, w: number, h: number, color: Color3, isOn: () -> boolean, pick: () -> ())
		local b = new("ImageButton", { Name = "Colour", BackgroundTransparency = 1, AutoButtonColor = false, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 2 }, parent)
		local e = q(3)
		local art = new("Frame", { Name = "Art", BackgroundColor3 = color, BorderSizePixel = 0, Position = UDim2.fromOffset(e, e), Size = UDim2.new(1, -2 * e, 1, -2 * e), ZIndex = 2 }, b)
		Pack.piece("sheen", nil, { Name = "Sheen", ImageTransparency = 0.35, Size = UDim2.fromScale(1, 1), Parent = art })
		Pack.piece("edge", nil, { Name = "Edge", Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = art })
		choice(b, art, 1, isOn, pick)
	end
	-- a dark tile with a word; draw(tile, side): what stands left of the word, in a square of that size
	local function tile(parent: Instance, x: number, y: number, w: number, h: number, words: string, isOn: () -> boolean, pick: () -> (), draw: ((any, number) -> ())?)
		local e = q(2)
		local b = Pack.piece("tile", nil, { Name = words, Position = UDim2.fromOffset(x + e, y + e), Size = UDim2.fromOffset(w - 2 * e, h - 2 * e), ZIndex = 2, Parent = parent }, "ImageButton")
		local pad = q(6)
		local side = h - 2 * e - 2 * pad
		if draw then
			local box = new("Frame", { Name = "Sample", BackgroundTransparency = 1, Position = UDim2.fromOffset(pad, pad), Size = UDim2.fromOffset(side, side), ZIndex = 3 }, b)
			draw(box, side)
		end
		local tx = if draw then pad + side + q(8) else pad
		line(b, words, q(14), tx, 0, w - 2 * e - tx - pad, h - 2 * e, { FontFace = Pack.FONT, TextXAlignment = if draw then LEFT else Enum.TextXAlignment.Center })
		choice(b, b, 0.84, isOn, pick)
	end
	-- a small sample of paint or glass, drawn with one fade
	local function sample(box: any, fade: ColorSequence, turn: number)
		local f = new("Frame", { BackgroundColor3 = Pack.WHITE, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 3 }, box)
		new("UIGradient", { Color = fade, Rotation = turn }, f)
		Pack.piece("edge", nil, { Name = "Edge", Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = f })
	end
	local function stops(...): ColorSequence
		local keys = {}
		local list = { ... }
		for k = 1, #list, 2 do
			table.insert(keys, ColorSequenceKeypoint.new(list[k], list[k + 1]))
		end
		return ColorSequence.new(keys)
	end

	-- a colour of the look (paint / accent) as hue, saturation, brightness, and setting it back
	local function hsvOf(key: string): (number, number, number)
		local c = rgb(look[key]) or Color3.fromRGB(180, 30, 30)
		return c:ToHSV()
	end
	local function setHsvOf(key: string, h: number?, s: number?, v: number?)
		local h0, s0, v0 = hsvOf(key)
		local c = Color3.fromHSV(h or h0, s or s0, math.max(0.05, v or v0))
		look[key] = { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) }
	end
	-- (owner, 2026-12-07: "make it so that u can choose ur own color in the colorwheel") a colour wheel: drag on it for
	-- the hue (round) and the strength (middle = white, rim = full colour); under it a bar from black to that colour for
	-- how bright it is, and the colour's name. The wheel picture: tools/ui_art/colour_wheel.py (hue as Color3.fromHSV:
	-- 0 = red at the right, counter-clockwise)
	local function colourWheel(key: string, x: number, w: number)
		local d = math.min(w, CH - q(74))
		local wheel = new("ImageButton", { Name = "Wheel", Size = UDim2.fromOffset(d, d), Position = UDim2.fromOffset(x + (w - d) / 2, 0), BackgroundTransparency = 1, Image = WHEEL_IMAGE, AutoButtonColor = false, ZIndex = 2 }, page)
		local shade = disc(UDim2.fromScale(1, 1), Color3.new(0, 0, 0), wheel)
		shade.BackgroundTransparency = 1
		local knob = disc(UDim2.fromOffset(q(22), q(22)), Color3.new(0, 0, 0), wheel)
		knob.BackgroundTransparency = 0.45
		knob.ZIndex = 2
		disc(UDim2.fromOffset(q(19), q(19)), Pack.WHITE, knob)
		local inner = disc(UDim2.fromOffset(q(13), q(13)), Pack.WHITE, knob)
		inner.ZIndex = 2
		Pack.drag(wheel, function(pos: Vector2)
			local c = wheel.AbsolutePosition + wheel.AbsoluteSize / 2
			local dv = pos - c
			local r = wheel.AbsoluteSize.X / 2 - 2
			local h = (math.atan2(-dv.Y, dv.X) / (2 * math.pi)) % 1
			local sat = math.clamp(dv.Magnitude / math.max(1, r), 0, 1)
			local _, _, v = hsvOf(key)
			if look[key] == nil then
				v = 1 -- (stock paint: start at full brightness)
			end
			setHsvOf(key, h, sat, v)
			changed()
		end)
		-- (the finger's area is higher than the bar)
		local slide = new("ImageButton", { Name = "Bright", BackgroundTransparency = 1, AutoButtonColor = false, Position = UDim2.fromOffset(x + q(6), d + q(4)), Size = UDim2.fromOffset(w - q(12), q(46)), ZIndex = 2 }, page)
		local _, ramp = Pack.bar({ AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, q(14)), Parent = slide })
		ramp.Size = UDim2.fromScale(1, 1)
		local fade = ramp:FindFirstChildOfClass("UIGradient")
		fade.Rotation = 0
		local grip = Pack.piece("pick", nil, { Name = "Knob", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(q(15), q(30)), ZIndex = 3, Parent = slide })
		Pack.drag(slide, function(pos: Vector2)
			setHsvOf(key, nil, nil, math.clamp((pos.X - slide.AbsolutePosition.X) / math.max(1, slide.AbsoluteSize.X), 0, 1))
			changed()
		end)
		local name = line(page, "", q(13), x, d + q(52), w, q(20), { Name = "ColourName" })
		table.insert(refreshers, function()
			local c = rgb(look[key])
			local h, sat, v = hsvOf(key)
			knob.Visible = c ~= nil
			shade.BackgroundTransparency = if c then math.clamp(v, 0, 1) else 1 -- (the wheel darkens with the bar)
			fade.Color = ColorSequence.new(Color3.new(0, 0, 0), if c then Color3.fromHSV(h, sat, 1) else GREY)
			grip.Position = UDim2.fromScale(if c then v else 1, 0.5)
			local words = ""
			if c then
				local a = h * 2 * math.pi
				knob.Position = UDim2.fromScale(0.5 + math.cos(a) * sat * 0.48, 0.5 - math.sin(a) * sat * 0.48)
				inner.BackgroundColor3 = c
				words = string.format("#%02X%02X%02X", look[key][1], look[key][2], look[key][3])
				for _, p in CU.Palette do
					if same(look[key], { p[2], p[3], p[4] }) then
						words = p[1]
					end
				end
			end
			name.Text = words
		end)
	end

	-- PAINT and 2ND COLOUR: the ready colours at the left, your own on the wheel at the right
	local function colourPage(key: string)
		local cell, cols = q(46), 4
		local listW = cols * cell + q(6)
		local top = q(46)
		local list = new("ScrollingFrame", { Name = "Colours", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromOffset(listW, CH), CanvasSize = UDim2.fromOffset(0, top + math.ceil(#CU.Palette / cols) * cell), ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = q(4), ScrollBarImageColor3 = Pack.SCROLL, ZIndex = 2 }, page)
		tile(list, q(1), 0, cols * cell - q(2), top, "STOCK", function()
			return look[key] == nil
		end, function()
			look[key] = nil
		end)
		for k, c in CU.Palette do
			local v = { c[2], c[3], c[4] }
			local row = (k - 1) // cols
			swatch(list, (k - 1) % cols * cell, top + row * cell, cell, cell, Color3.fromRGB(v[1], v[2], v[3]), function()
				return same(look[key], v)
			end, function()
				look[key] = { v[1], v[2], v[3] }
			end)
			if same(look[key], v) then
				list.CanvasPosition = Vector2.new(0, math.max(0, (top + (row + 1.5) * cell - CH) * win.scale.Scale)) -- (the colour it has is in sight)
			end
		end
		colourWheel(key, listW + q(6), CW - listW - q(6))
	end

	-- a column of tiles over the whole page: { word, is it the picked one, pick it, its sample }
	local function rows(items: { any })
		local h = math.min(q(56), math.floor(CH / #items))
		for k, it in items do
			tile(page, 0, (k - 1) * h, CW, h, it[1], it[2], it[3], it[4])
		end
	end
	local function finishPage()
		local c = rgb(look.paint) or Color3.fromRGB(150, 156, 164)
		local light, dark = c:Lerp(Pack.WHITE, 0.75), c:Lerp(Pack.INK, 0.5)
		local FADE: { [string]: { any } } = {
			gloss = { stops(0, light, 0.34, c:Lerp(Pack.WHITE, 0.25), 0.36, c, 1, dark), 70 },
			satin = { stops(0, c:Lerp(Pack.WHITE, 0.3), 1, c:Lerp(Pack.INK, 0.2)), 70 },
			matte = { stops(0, c, 1, c), 0 },
			metallic = { stops(0, dark, 0.3, c, 0.45, light, 0.6, c, 1, dark), 45 },
		}
		local finishes = { { "STOCK", nil }, { "GLOSS", "gloss" }, { "MATTE", "matte" }, { "METALLIC", "metallic" } }
		if CarFinish.hasPaint(carId) then
			table.insert(finishes, 3, { "SATIN", "satin" }) -- (2026-11-06: the new models)
		end
		local items = {}
		for _, f in finishes do
			local id = f[2]
			table.insert(items, { f[1], function()
				return look.finish == id
			end, function()
				look.finish = id
			end, function(box: any, side: number)
				if id then
					sample(box, FADE[id][1], FADE[id][2])
				else
					Pack.icon("cars", side * 0.86, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 3, Parent = box })
				end
			end })
		end
		rows(items)
	end
	local function tintPage()
		local items = {}
		for k, name in { "NONE", "LIGHT", "DARK", "LIMO" } do
			local level = k - 1
			table.insert(items, { name, function()
				return (look.tint or 0) == level
			end, function()
				look.tint = if level > 0 then level else nil
			end, function(box: any)
				-- (the street through that window)
				local t = (CU.TintLevels[k] or 0) * 0.92
				sample(box, stops(0, Color3.fromRGB(186, 210, 226):Lerp(Pack.INK, t), 0.55, Color3.fromRGB(226, 232, 234):Lerp(Pack.INK, t), 0.57, Color3.fromRGB(92, 104, 96):Lerp(Pack.INK, t), 1, Color3.fromRGB(70, 74, 78):Lerp(Pack.INK, t)), 90)
			end })
		end
		rows(items)
	end
	-- colours in rows of `cols` from cell `from` on
	local function colours(key: string, list: { any }, y: number, cols: number, h: number, from: number)
		local w = math.floor(CW / cols)
		for k, c in list do
			local at = from + k - 1
			swatch(page, at % cols * w, y + at // cols * h, w, h, Color3.fromRGB(c[1], c[2], c[3]), function()
				return same(look[key], c)
			end, function()
				look[key] = { c[1], c[2], c[3] }
			end)
		end
	end
	local function rimPage()
		tile(page, q(1), 0, math.floor(CW / 4) * 4 - q(2), q(48), "STOCK", function()
			return look.rim == nil
		end, function()
			look.rim = nil
		end)
		colours("rim", { { 200, 204, 210 }, { 20, 20, 22 }, { 70, 74, 80 }, { 200, 160, 70 }, { 160, 100, 60 }, { 236, 236, 232 }, { 176, 16, 20 }, { 24, 70, 160 } }, q(48), 4, q(66), 0)
	end
	local function lightsPage()
		local function heading(words: string, price: number, y: number)
			line(page, words, q(13.5), q(2), y, CW * 0.65, q(20), { Name = "Heading", FontFace = Pack.FONT, TextXAlignment = LEFT })
			line(page, money(price * mult), q(12.5), CW * 0.67, y, CW * 0.33 - q(4), q(20), { Name = "Price", TextColor3 = Pack.MONEY, TextXAlignment = RIGHT })
		end
		heading("HEADLIGHTS", CU.Prices.head, 0)
		local w = math.floor(CW / 3)
		for k, h in { { "WHITE", nil, "white" }, { "WARM", "warm", "warm" }, { "ICE", "ice", "ice" } } do
			local id = h[2]
			local c = CU.Headlights[h[3] :: string]
			tile(page, (k - 1) * w, q(22), w, q(48), h[1] :: string, function()
				return look.head == id
			end, function()
				look.head = id
			end, function(box: any, side: number)
				Pack.icon("light", side * 0.86, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = Color3.fromRGB(c[1], c[2], c[3]), ZIndex = 3, Parent = box })
			end)
		end
		heading("UNDERGLOW", CU.Prices.glow, q(80))
		local cw = math.floor(CW / 5)
		tile(page, 0, q(102), cw, q(48), "OFF", function()
			return look.glow == nil
		end, function()
			look.glow = nil
		end)
		colours("glow", { { 0, 200, 255 }, { 140, 60, 255 }, { 255, 40, 60 }, { 40, 255, 120 }, { 255, 255, 255 }, { 255, 70, 170 }, { 255, 140, 30 }, { 40, 90, 255 } }, q(102), 5, q(48), 1)
	end

	-- the tabs down the left side, each with what a change costs on this car
	local PAGES: { any } = {
		{ "PAINT", CU.Prices.paint, function()
			colourPage("paint")
		end },
		{ "FINISH", CU.Prices.finish, finishPage },
		{ "2ND COLOUR", CU.Prices.accent, function()
			colourPage("accent")
		end },
		{ "TINT", CU.Prices.tint, tintPage },
		{ "RIMS", CU.Prices.rim, rimPage },
		{ "LIGHTS", nil, lightsPage },
	}
	-- (31 Dec) every window is dark from the factory now: nothing left to sell, except on the few cars with older glass
	for _, d in car:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("InsideClear") then
			table.remove(PAGES, 4)
			break
		end
	end
	local tabs: { any } = {}
	local shown = 0
	local function show(n: number)
		if n == shown then
			return
		end
		shown = n
		table.clear(refreshers)
		page:ClearAllChildren()
		for k, t in tabs do
			t.set(if k == n then "pick" else "dark")
			t.small.TextColor3 = if k == n then Pack.WHITE else Pack.MONEY
		end
		PAGES[n][3]()
		changed()
	end
	local tabGap = q(3)
	local tabH = (H - (#PAGES - 1) * tabGap) / #PAGES
	for k, p in PAGES do
		tabs[k] = MarketKit.button(win.page, 0, (k - 1) * (tabH + tabGap), railW, tabH, { fb = q(13.5) }, "dark", p[1], if p[2] then money(p[2] * mult) else "", function()
			show(k)
		end)
	end

	local busy = false
	local finished = false
	finish = function()
		if finished then
			return
		end
		finished = true
		camConn:Disconnect()
		dragConn:Disconnect()
		downConn:Disconnect()
		upConn:Disconnect()
		for _, c in conns do
			c:Disconnect()
		end
		for _, p in hidden do
			p.LocalTransparencyModifier = 0
		end
		rig:Destroy()
		preview[car] = nil
		shut = nil
		if not host then
			refresh(car)
		elseif car.Parent then
			paintCar(car, saved) -- (what was only tried on comes off)
		end
		Driving.inputEnabled = true
		Driving.cameraHold = false
		letGo()
		bringBack()
		close()
	end
	if host then
		shut = finish
	end
	buy = function(pay: string)
		if busy then
			return
		end
		if cost() <= 0 then
			UI.toast("Nothing changed", Theme.Warning)
			return
		end
		busy = true
		local result = (call :: RemoteFunction):InvokeServer("buy", look, pay, if host then host.carId else nil)
		busy = false
		if finished then
			if host and type(result) == "table" and result.ok then
				host.painted(result.look) -- (shut before the server had answered: bought all the same)
			end
			return
		end
		if type(result) == "table" and result.ok then
			saved = if type(result.look) == "table" then result.look else copy(look)
			look = copy(saved)
			cash = tonumber(result.cash) or cash
			if pay == "cp" then
				cp -= tonumber(result.cpCost) or 0
			end
			if host then
				-- (the workshop stays open for the next thing to paint; the cash goes down and the button says NO CHANGES)
				Audio.ui("Confirm")
				UI.setCash(cash)
				cashLine.Text, cpLine.Text = money(cash), cp .. " CP"
				host.painted(saved)
				changed()
				return
			end
			if pay == "cp" then
				UI.toast("Optima Werkz: " .. tostring(result.cpCost) .. " CP", Theme.Accent2)
			else
				UI.toast("Optima Werkz: " .. money(tonumber(result.cost) or 0), Theme.Money)
			end
			finish()
		else
			UI.toast(if type(result) == "table" and result.message then result.message else "Couldn't save that", Theme.Warning)
		end
	end
	show(1)
	if host then
		host.ready(win.frame.Size.X.Offset * win.scale.Scale / math.max(1, workspace.CurrentCamera.ViewportSize.X))
	end
end
CustomsClient.open = open

-- is the paint screen on (the one in the bay lies under the workshop then)
function CustomsClient.isOpen(): boolean
	return gui ~= nil
end

-- the workshop shuts: its paint window goes with it (the bay's own stays)
function CustomsClient.shut()
	if shut then
		shut()
	end
end

-- (the dealer menu paints its preview car in the colour picked before buying)
CustomsClient.paintCar = paintCar

function CustomsClient.init()
	task.spawn(function()
		call = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CustomsCall", 120) :: RemoteFunction?
	end)
	-- paint every car that has a look (and the ones already there)
	workspace.DescendantAdded:Connect(function(d)
		if d.Name == "Skin" and d:IsA("Model") then
			onSkin(d)
		end
	end)
	for _, d in workspace:GetDescendants() do
		if d.Name == "Skin" and d:IsA("Model") then
			onSkin(d)
		end
	end
	-- the action pill: CUSTOMISE in the tuning bay (the hotel's valet keeps its own)
	local prev = OnFoot.driveAction
	OnFoot.driveAction = function(): (string?, (() -> ())?)
		local car = Driving.getModel()
		if car and not gui and inBay(car) then
			return "PAINT & PARTS", function()
				task.spawn(open)
			end
		end
		if prev then
			return prev()
		end
		return nil, nil
	end
end

return CustomsClient
