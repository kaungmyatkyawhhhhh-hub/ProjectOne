--[[
	CrateOpening (client, 24 Dec 2026): what a crate gave. The server has decided and saved it before this starts, so
	nothing here can change it, and nothing here hints at a car the player did not get.
	  * a stage in the 3D world, only on this client: a closed black room high over the camera with our own container on
	    wet ground, real lights, and the best car (the whole car, as it drives). The container lands, the car knocks,
	    then it is dark and quiet, the doors swing open, one flash in the rarity's own colour, and the car stands in front
	    of the open doors with its name. The better the car, the longer (TIER, about 2 to 5.6 s)
	  * everything is worked out from the time alone (draw(t)). SKIP or Escape = draw(the end), so the end is always the
	    same picture
	  * what the scene borrows (the camera, the light, the sky, the other screens, the car's controls) goes through put(),
	    and give() gives it all back: on OK, on Escape, when the window closes, on a reset, and after an error
	  * no car before the container is there: its pieces load when the shop opens (preload). Not there in time = the last
	    picture without a container
	  * no name before the car is there: the container keeps knocking until the car is loaded (LATE at most). A car that
	    is still not there, also after SKIP: its dark shape from the shop, until the car takes its place. Never empty ground
	  * 3x and 10x: the best car's scene once, then a card for every crate pops in, one by one
	  * low-end mode, Reduced Motion, or no container in the place: the closed container while the car loads, then the last
	    picture fades in, then the words
	The study and the shot list: vault "City Legends/2026-12-24 Crate opening - cutscene.md"
]]

local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local CrateLogic = require(Shared:WaitForChild("CrateLogic"))
local S = require(Shared:WaitForChild("Strings"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local CrateArt = require(script.Parent:WaitForChild("CrateArt"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local K = require(script.Parent:WaitForChild("MarketKit"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local UI = require(script.Parent:WaitForChild("UI"))

local new, tween = UI.kit.new, UI.kit.tween
local CrateOpening = {}

-- seconds: lead (out of the dark), drop (it falls), knocks (from inside), dark (quiet), swing (the doors), hold (the car
-- alone, before the buttons). flash = how full the one flash is. lamps = its headlights come on in the dark. glints = light
-- that catches the paint, one after the other. paper = strips of paper fly up beside the car
local TIER = {
	Common = { lead = 0.3, drop = 0, knocks = 0, dark = 0.25, swing = 0.5, hold = 1, flash = 0.22, sparks = 0 },
	Uncommon = { lead = 0.2, drop = 0.3, knocks = 1, dark = 0.3, swing = 0.5, hold = 1.1, flash = 0.3, sparks = 0 },
	Rare = { lead = 0.2, drop = 0.35, knocks = 1, dark = 0.4, swing = 0.55, hold = 1.3, flash = 0.42, sparks = 8 },
	Epic = { lead = 0.2, drop = 0.4, knocks = 2, dark = 0.5, swing = 0.6, hold = 1.5, flash = 0.52, sparks = 12, glints = 3 },
	Legendary = { lead = 0.25, drop = 0.45, knocks = 2, dark = 0.6, swing = 0.7, hold = 1.8, flash = 0.64, sparks = 20, glints = 3, paper = true },
	Mythic = { lead = 0.3, drop = 0.5, knocks = 3, dark = 0.75, swing = 0.75, hold = 1.9, flash = 0.72, sparks = 20, glints = 3, paper = true },
	Hypercar = { lead = 0.3, drop = 0.5, knocks = 3, dark = 1.3, swing = 0.9, hold = 2, flash = 0.8, sparks = 24, lamps = true, glints = 3, paper = true },
}
local KNOCK = 0.2
local OPEN = 106 -- degrees: the doors, all the way
local BEAT = 0.9 -- while the car loads: two knocks, again and again
local LOAD = 3 -- a container that is not there after this long is left out (when the car is there)
local LATE = 6 -- a car that is not there after this long: its dark shape stands there
local READ = 0.6 -- OK, SHOW ON MAP and Escape do nothing for this long after they appear: a second quick press on SKIP must
-- not close the result before it was read
local EDGE = 20 -- px between the edge of the safe screen and any word or button (a chosen button's white ring needs 5)
local NOTES = { 1, 1.189, 1.335, 1.498, 1.782 } -- the cards of 3x and 10x: rising notes
-- when card i of n comes, seconds after the reveal (many crates come faster)
local function cardAt(i, n)
	return 0.5 + (i - 1) * math.min(0.13, 1.2 / n)
end
CrateOpening.TIER = TIER
-- a glint: where on the car (of half its width, its height, half its length), on the sides the camera sees
local GLINT_PIC = "rbxassetid://15580440964" -- (a thin star with four points)
local GLINTS = { Vector3.new(0.66, 0.5, 0.86), Vector3.new(0.42, 0.95, -0.1), Vector3.new(0.94, 0.62, -0.6) }
local GLINT = 0.45 -- seconds each; GLINT_GAP between two: never more than three in a second
local GLINT_GAP = 0.34
-- the paper (the numbers of colours, the size that grows and goes again and the picture: a bought VFX pack's confetti).
-- It is thrown up at both sides of the car's tail, turns over, floats, and is gone before the buttons come
local PAPER = "rbxassetid://120290933969332"
local PAPERS = { { K.hex("#c8443c"), 10 }, { K.hex("#3f74c4"), 10 }, { K.hex("#e2b84a"), 10 }, { K.hex("#4d9c5b"), 5 }, { K.hex("#8a5fc0"), 3 } }
local PAPER_SIZE = 0.75 -- studs
local FALL, DRAG = 16, 2 -- paper: studs / s2 down, and the air (it sinks at 8 studs / s)

local HIGH = 3800 -- the stage's floor (the dealer's room is at 3000, the workshop's at 3400)
local FOV = 30
local HOLD = "CrateOpening" -- the one frame step, from the start until it closes
local BLACK = Color3.new(0, 0, 0)
local COLD = K.hex("#dfe8ff")
-- the lights: kind, where, what it looks at, range, angle, colour, how bright. With a hypercar's two headlights 7 (never
-- over 8), and only Key throws shadows. Inside and Door shine out of the container, in the rarity's colour
local LAMPS = {
	Key = { "SpotLight", Vector3.new(-15, 19, 27), Vector3.new(0, 2.5, 5), 60, 58, K.hex("#fff3e0"), 2.6 },
	Fill = { "PointLight", Vector3.new(12, 9, 30), nil, 44, nil, COLD, 0.5 },
	Rim = { "SpotLight", Vector3.new(15, 11, -5), Vector3.new(0, 2, 4), 42, 78, COLD, 2.4 },
	Inside = { "PointLight", Vector3.new(0, 5.5, -9), nil, 12, nil, COLD, 1.6 },
	Door = { "SpotLight", Vector3.new(0, 6.5, -1.5), Vector3.new(0, 0, 12), 34, 120, COLD, 2.2 },
}
-- how much more light while it lands and knocks: the doors must be easy to read before the dark
local LAND = { Key = 1.45, Fill = 5 }
-- how much more light on the car itself, by its paint: up to this for a dark one, nothing extra for a white one (it burnt out)
local SHOW = 2.2
-- the ground: dry and dark until its pictures are there and while that strong light is on (it went pale grey), then wet
local DRY, WET = K.hex("#121317"), K.hex("#3e4046")
local HEAD = { "SpotLight", Vector3.new(0, 2, 0), Vector3.new(0, 1.4, 20), 46, 44, K.hex("#eaf4ff"), 3 }
-- the sun, the sky and the haze are off in there (the clock writes them again and again: set every frame)
local NIGHT = { Brightness = 0, Ambient = BLACK, OutdoorAmbient = BLACK, EnvironmentDiffuseScale = 0, EnvironmentSpecularScale = 0, ExposureCompensation = 0 }
local HAZE = { Density = 0, Haze = 0, Glare = 0 }

-- 0 before a, 1 after b
local function part(t, a, b)
	return math.clamp((t - a) / math.max(b - a, 0.001), 0, 1)
end
local function smooth(k)
	return k * k * (3 - 2 * k)
end
local function out(k)
	return 1 - (1 - k) * (1 - k) * (1 - k)
end
local function mix(a, b, k)
	return a + (b - a) * k
end

-- the moments of a scene
function CrateOpening.times(rarity, count)
	local tier = TIER[rarity]
	local at = { land = tier.lead + tier.drop }
	at.dark = at.land + tier.knocks * KNOCK
	if tier.drop > 0 then
		at.dark = at.dark + 0.08
	end
	at.swing = at.dark + tier.dark
	at.reveal = at.swing + tier.swing
	at.stop = at.reveal + tier.hold
	if count and count > 1 then
		at.stop = math.max(at.stop, at.reveal + cardAt(count, count) + 0.48)
	end
	return at
end

---------------------------------------------------------------------
-- Loading: the container's pieces, before anybody needs them
---------------------------------------------------------------------
-- the container in the place, when all its pieces are there
local function kitThere()
	local kit = ReplicatedStorage:FindFirstChild(CrateArt.kit)
	if not kit then
		return nil
	end
	for name in pairs(CrateArt.box) do
		if not kit:FindFirstChild(name) then
			return nil
		end
	end
	return kit
end

local kitState = "none" -- "none", "loading" or "ready"
local wetState = "none" -- the same, for the pictures of the steel and the ground
-- calls done(true) when everything in the list is there, done(false) when something failed
local function load(list, done)
	task.spawn(function()
		local bad = false
		local ok = pcall(function()
			ContentProvider:PreloadAsync(list, function(_, status)
				if status == Enum.AssetFetchStatus.Failure or status == Enum.AssetFetchStatus.TimedOut then
					bad = true
				end
			end)
		end)
		done(ok and not bad)
	end)
end
-- the pictures of the ground and the steel only really load once a part that wears them is drawn: two crumbs of them stand
-- behind the shop's window for a while (without them the first crate landed on a flat grey floor)
local warmed = false
local crumbs = {}
local function warm()
	if warmed then
		return
	end
	warmed = true
	local camera = workspace.CurrentCamera
	for i, e in ipairs({ { CrateArt.floor, Enum.Material.Concrete }, { CrateArt.steel, Enum.Material.Metal } }) do
		local p = new("Part", { Name = "Warm", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Size = Vector3.new(0.25, 0.25, 0.25), Material = e[2], MaterialVariant = e[1], Color = BLACK, Parent = camera })
		crumbs[i] = p
	end
	local follow = RunService.PreRender:Connect(function()
		for i, p in ipairs(crumbs) do
			p.CFrame = camera.CFrame * CFrame.new(i * 0.6 - 0.9, 0, -14)
		end
	end)
	task.delay(12, function()
		follow:Disconnect()
		for _, p in ipairs(crumbs) do
			p:Destroy()
		end
		table.clear(crumbs)
	end)
end
-- the shop calls it when it opens. After a miss the next call tries again
function CrateOpening.preload()
	warm()
	if wetState == "none" then
		wetState = "loading"
		local list, floor = {}, nil
		pcall(function()
			local materials = game:GetService("MaterialService")
			floor = materials:FindFirstChild(CrateArt.floor)
			for _, name in ipairs({ CrateArt.floor, CrateArt.steel }) do
				local m = materials:FindFirstChild(name)
				if m then
					table.insert(list, m)
				end
			end
		end)
		-- (as instances: a script can't read a variant's pictures)
		load(list, function()
			wetState = "none"
			if floor then
				wetState = "ready" -- (also after a miss: Roblox asks for them again when it draws them)
			end
		end)
		load({ CrateArt.sky.up, CrateArt.sky.side, CrateArt.sky.down, PAPER, GLINT_PIC }, function() end)
	end
	local kit = kitThere()
	if kitState == "none" and kit then
		kitState = "loading"
		load(kit:GetChildren(), function(ok)
			kitState = "none"
			if ok then
				kitState = "ready"
			end
		end)
	end
end

---------------------------------------------------------------------
-- The stage: the room, the ground, the container, the lights
---------------------------------------------------------------------
-- origin: where its middle is in the world. Returns the folder, parts (name -> { p, home }; nil: no container),
-- lights (name -> { l, how bright }) and wet(): the ground gets its pictures once they are loaded
local function stage(origin, crate, tint, tier)
	local folder = new("Folder", { Name = "CrateStage" })
	local function block(name, size, cf, color, material)
		return new("Part", { Name = name, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = material, Color = color, Size = size, CFrame = origin * cf, Parent = folder })
	end

	-- a closed room, black whatever shines on it (the ceiling also keeps the rain off: Weather looks for a roof)
	for _, w in ipairs({
		{ 122, 1, 182, 0, 40.5, 40 },
		{ 122, 1, 182, 0, -2.5, 40 },
		{ 122, 42, 1, 0, 19, -50.5 },
		{ 122, 42, 1, 0, 19, 130.5 },
		{ 1, 42, 180, -60.5, 19, 40 },
		{ 1, 42, 180, 60.5, 19, 40 },
	}) do
		local wall = block("Wall", Vector3.new(w[1], w[2], w[3]), CFrame.new(w[4], w[5], w[6]), BLACK, Enum.Material.Neon)
		wall.CanQuery = true
	end
	-- wet concrete, black long before its edge: no line shows where the ground ends and the wall begins
	-- (the map's own concrete, dark, until its pictures are loaded: smooth plastic mirrored the lamps and lay there pale)
	local ground = block("Ground", Vector3.new(108, 1, 108), CFrame.new(0, -0.5, 8), DRY, Enum.Material.Concrete)
	local function wet()
		if wetState == "ready" and ground.MaterialVariant ~= CrateArt.floor then
			ground.Material, ground.Color, ground.MaterialVariant = Enum.Material.Concrete, WET, CrateArt.floor
		end
	end
	wet()
	local fade = new("SurfaceGui", { Name = "Fade", Face = Enum.NormalId.Top, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 4, LightInfluence = 0, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = ground })
	local dark = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.25, 0), NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(0.75, 0.6), NumberSequenceKeypoint.new(1, 1) })
	for i, e in ipairs({ { 0, 0, 0.38, 1 }, { 0, 0, 1, 0.38 }, { 1, 0, 0.38, 1 }, { 0, 1, 1, 0.38 } }) do
		new("Frame", { Name = "Edge", BackgroundColor3 = BLACK, BorderSizePixel = 0, AnchorPoint = Vector2.new(e[1], e[2]), Position = UDim2.fromScale(e[1], e[2]), Size = UDim2.fromScale(e[3], e[4]), Parent = fade }, {
			new("UIGradient", { Rotation = (i - 1) * 90, Transparency = dark }),
		})
	end

	local lights = {}
	local function lamp(name, t)
		local cf = CFrame.new(t[2])
		if t[3] then
			cf = CFrame.lookAt(t[2], t[3])
		end
		local p = block(name, Vector3.new(0.2, 0.2, 0.2), cf, BLACK, Enum.Material.SmoothPlastic)
		p.Transparency = 1
		local l = new(t[1], { Color = t[6], Range = t[4], Brightness = 0, Shadows = false, Parent = p })
		if t[5] then
			l.Angle, l.Face = t[5], Enum.NormalId.Front
		end
		lights[name] = { l = l, full = t[7], p = p }
	end
	for name, t in pairs(LAMPS) do
		lamp(name, t)
	end
	lights.Key.l.Shadows = LowEnd.on ~= true
	lights.Inside.l.Color, lights.Door.l.Color = tint, tint
	if tier.lamps then
		lamp("Head1", HEAD)
		lamp("Head2", HEAD)
	end

	local kit = kitThere()
	if not kit then
		return folder, nil, lights, wet
	end
	local paint = K.CRATE[crate] or K.CRATE.Basic
	local colors = { Walls = paint[1], DoorL = paint[1], DoorR = paint[1], Frame = paint[2] }
	local parts = {}
	for name, b in pairs(CrateArt.box) do
		if name ~= "Ground" then -- (the drawing's own ground: the wet one is there)
			local p = kit:FindFirstChild(name):Clone()
			-- (Roblox's import turns every mesh half round its own middle: this turns it back)
			local home = CFrame.new(b[1], b[2], b[3]) * CFrame.Angles(0, math.pi, 0)
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
			p.CastShadow = name ~= "Inside" and name ~= "Trim"
			p.Material, p.MaterialVariant = Enum.Material.Metal, CrateArt.steel
			p.Color = colors[name] or K.WHITE
			p.CFrame = origin * home
			p.Parent = folder
			parts[name] = { p = p, home = home }
		end
	end
	-- the light one sees in it: the back wall behind the car, and a tube along each side of the roof
	local back = CrateArt.room[2]
	for name, t in pairs({
		Light = { 0, 4.5, back + 0.4, 7.4, 7.6, 0.1 },
		TubeL = { -3.3, 8, back / 2, 0.16, 0.16, -back - 1.6 },
		TubeR = { 3.3, 8, back / 2, 0.16, 0.16, -back - 1.6 },
	}) do
		local home = CFrame.new(t[1], t[2], t[3])
		parts[name] = { p = block(name, Vector3.new(t[4], t[5], t[6]), home, K.INK, Enum.Material.Neon), home = home }
	end
	return folder, parts, lights, wet
end

-- where a point of the stage is on the screen (0 to 1), and how much of the screen's height one stud is there
local TAN = math.tan(math.rad(15))
local function seen(cf, aspect, x, y, z)
	local p = cf:PointToObjectSpace(Vector3.new(x, y, z))
	local deep = math.max(0.1, -p.Z) * TAN * 2
	return 0.5 + p.X / deep / aspect, 0.5 - p.Y / deep, 1 / deep
end

---------------------------------------------------------------------
-- The words over it
---------------------------------------------------------------------
-- "NEW" or the money back, for one result
local function outcome(r, short)
	if r.new then
		return S.get("crate.new"), K.WHITE
	end
	if short then
		return "+" .. K.short(r.back), K.GREEN
	end
	return S.get("crate.back", K.money(r.back)), K.GREEN
end

-- returns land(t): the words and the cards, `t` seconds after the reveal
local function words(page, v, W, H, edge, list, best)
	local car = list[best]
	local colors = K.RARITY[car.r]
	local many = #list > 1
	local cols = math.min(2, math.ceil(#list / 5)) -- of cards
	local left = edge
	local wide = W * 0.56
	if many then
		wide = if cols == 1 then W * 0.5 else W * 0.44
	end
	local foot = H - edge
	local rarity = K.text(page, string.upper(K.rarityName(car.r)), v.fs * 1.5, left, foot - v.fs * 1.9 - v.fn * 2.1 - v.fs * 1.9, wide, v.fs * 1.9, { Name = "Rarity", TextColor3 = colors[2], FontFace = K.HEAVY, ZIndex = 12 })
	local hold = new("Frame", { Name = "Name", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(left, foot - v.fs * 1.9 - v.fn * 1.05), Size = UDim2.fromOffset(wide, v.fn * 2.1), ZIndex = 12, Parent = page })
	local grow = new("UIScale", { Parent = hold })
	K.text(hold, Cars.get(car.id).Name, v.fn * 1.7, 0, 0, wide, v.fn * 2.1, { FontFace = K.HEAVY })
	local says = S.get("crate.waits")
	if many then
		says = "" -- (its card says it)
	elseif not car.new then
		says = S.get("crate.haveIt", '<font color="#86d688">' .. K.money(car.back) .. "</font>")
	elseif not car.waits then
		says = S.get("crate.picked", Cars.get(car.id).Name)
	end
	local line = K.text(page, says, v.fs * 1.3, left, foot - v.fs * 1.9, wide, v.fs * 1.9, { Name = "Line", RichText = true, FontFace = K.HEAVY, ZIndex = 12 })

	local cards = {}
	if many then
		local gap = v.g * 0.6
		local cw = if cols == 1 then W * 0.36 else W * 0.245
		local rows = math.ceil(#list / cols)
		local top = edge + v.bh + v.g
		local low = H - edge - v.bh - v.g -- (over the buttons)
		local rowH = math.min((low - top) / rows - gap, v.fn * 2.4)
		top = low - rows * (rowH + gap)
		for i, r in ipairs(list) do
			local c = K.RARITY[r.r]
			local box = new("Frame", { Name = "Card" .. i, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(W - edge - cw / 2 - (cols - 1 - (i - 1) // rows) * (cw + gap), top + (i - 1) % rows * (rowH + gap) + rowH / 2), Size = UDim2.fromOffset(cw, rowH), Visible = false, ZIndex = 12, Parent = page })
			local size = new("UIScale", { Parent = box })
			local f = K.card(box, 0, 0, cw, rowH, v, i == best, K.look(c[1]))
			local rightW = cw * (if cols == 1 then 0.33 else 0.45)
			local tw = cw - rightW - v.p * 2
			-- (two columns: the name has the whole line, "NEW" or the cash stands under it)
			K.text(f, Cars.get(r.id).Name, v.fn * 0.78, v.p * 0.8, rowH * 0.08, if cols == 1 then tw else cw - v.p * 1.6, rowH * 0.5, { FontFace = K.HEAVY, ZIndex = 4 })
			K.text(f, K.rarityName(r.r), v.fs, v.p * 0.8, rowH * 0.56, tw, rowH * 0.36, { TextColor3 = c[2]:Lerp(K.WHITE, 0.35), ZIndex = 4 })
			local s, col = outcome(r, cols > 1)
			K.text(f, s, if cols == 1 then v.fs * 1.3 else v.fs, cw - rightW - v.p * 0.8, rowH * (if cols == 1 then 0.15 else 0.56), rightW, rowH * (if cols == 1 then 0.7 else 0.36), { TextColor3 = col, FontFace = K.HEAVY, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4 })
			cards[i] = { box = box, size = size }
		end
	end

	return function(t)
		rarity.Visible = t >= 0.1
		-- the name comes from the front and lands
		hold.Visible = t >= 0.22
		grow.Scale = mix(1.7, 1, out(part(t, 0.22, 0.44)))
		line.Visible = t >= 0.55
		for i, c in ipairs(cards) do
			local from = cardAt(i, #cards)
			c.box.Visible = t >= from
			local k = part(t, from, from + 0.12)
			c.size.Scale = mix(0.7, 1.06, k) - 0.06 * part(t, from + 0.12, from + 0.2)
		end
	end
end

---------------------------------------------------------------------
-- The scene
---------------------------------------------------------------------
CrateOpening.MOST = 20 -- results in one scene: two columns of ten still fit a small phone

--[[ win: MarketKit's window. crate: which one. list: { { id, r, new, back, waits } } (waits: at the airport). shown(): the
results are on screen (the server may forget them). finished(showMap) when the player closes it ]]
function CrateOpening.play(win, crate, list, shown, finished)
	local v = win.v
	-- the best car: the rarest, then the one worth most, then a new one
	local best = 1
	for i, r in ipairs(list) do
		local was = list[best]
		local a, b = CrateLogic.RANK[r.r], CrateLogic.RANK[was.r]
		local worth, wasWorth = Cars.get(r.id).Price or 0, Cars.get(was.id).Price or 0
		if a > b or (a == b and (worth > wasWorth or (worth == wasWorth and r.new and not was.new))) then
			best = i
		end
	end
	local many = #list > 1
	local car = list[best]
	local colors = K.RARITY[car.r]
	local tier, at = TIER[car.r], CrateOpening.times(car.r, #list)
	local tint = colors[1]
	local rim = tint:Lerp(K.WHITE, 0.45)
	CrateOpening.preload() -- (again after a miss)
	for _, p in ipairs(crumbs) do
		p.Transparency = 0.99 -- (the shop's window is gone: they hung in the air as two dark squares, still drawn so they still load)
	end

	-- the words and the buttons, in the window's own screen; the 3D world shows through
	local layer = new("Frame", { Name = "Opening", BackgroundColor3 = K.INK, BackgroundTransparency = 1, BorderSizePixel = 0, Active = true, Position = UDim2.fromOffset(-200, 0), Size = UDim2.new(1, 400, 1, 0), ZIndex = 200, Parent = win.gui })
	-- the same sizes as in the window: `page` is the screen inside the notch
	local k = win.scale.Scale
	local room = win.gui.AbsoluteSize
	local W, H = room.X / k, room.Y / k
	local page = new("Frame", { Name = "Page", BackgroundTransparency = 1, Position = UDim2.fromOffset(200, 0), Size = UDim2.fromOffset(W, H), ZIndex = 12, Parent = layer })
	new("UIScale", { Scale = k, Parent = page })
	local edge = math.max(v.p, EDGE / k)
	local landWords = words(page, v, W, H, edge, list, best)

	local open, ended, told, broken = true, false, false, false
	local still = false -- the short version: no landing, no doors
	local bare = false -- no moving lights on the glass (the short version has none, the last picture neither)
	local finish = nil

	-----------------------------------------------------------------
	-- What the scene borrows, and gives back
	-----------------------------------------------------------------
	local undo = {}
	local function put(o, key, value)
		local was = o[key]
		table.insert(undo, function()
			o[key] = was
		end)
		o[key] = value
	end
	-- everything back as it was, the last thing first (a second call does nothing)
	local function give()
		while #undo > 0 do
			pcall(table.remove(undo))
		end
	end
	-- an error in the scene: the camera and the controls come back, and what the crate gave still stands there, on black
	local function safe(f, ...)
		if broken then
			return
		end
		local ok, err = pcall(f, ...)
		if ok then
			return
		end
		broken = true
		warn("[CrateOpening] " .. tostring(err))
		give()
		if open then
			layer.BackgroundTransparency = 0
			finish()
		end
	end

	-----------------------------------------------------------------
	-- The set
	-----------------------------------------------------------------
	local camera = workspace.CurrentCamera
	local origin, folder, parts, lights, wet, ground = nil, nil, nil, nil, nil, nil
	local glass, shade, cover = nil, nil, nil
	local seam, burst, flash, dust, lamps, sparks, glints, papers = nil, nil, nil, {}, {}, {}, {}, {}
	local atmosphere = nil
	local shot = { cf = nil, look = nil } -- the camera
	local night = table.clone(NIGHT)

	local function build()
		local reset = Players.LocalPlayer.CharacterRemoving:Connect(function()
			win.close()
		end)
		table.insert(undo, function()
			reset:Disconnect()
		end)
		-- straight over the camera: the streets round it stay loaded
		local eye = camera.CFrame.Position
		origin = CFrame.new(math.floor(eye.X), HIGH, math.floor(eye.Z))

		for _, key in ipairs({ "CameraType", "FieldOfView", "CFrame", "Focus" }) do
			put(camera, key, camera[key])
		end
		put(Driving, "cameraHold", true)
		put(Driving, "menuHold", true)
		-- the other screens, and the window under the words
		for _, g in ipairs(win.gui.Parent:GetChildren()) do
			if g:IsA("ScreenGui") and g ~= win.gui and g.Enabled and g.DisplayOrder < win.gui.DisplayOrder then
				put(g, "Enabled", false)
			end
		end
		for _, o in ipairs(win.gui:GetChildren()) do
			if o:IsA("GuiObject") and o ~= layer and o.Visible then
				put(o, "Visible", false)
			end
		end
		Pack.hide(win.pack.back, true)
		table.insert(undo, function()
			Pack.hide(win.pack.back, false)
		end)
		-- the light of the world outside
		for key, value in pairs(night) do
			put(Lighting, key, value)
		end
		for _, e in ipairs(Lighting:GetChildren()) do
			if e:IsA("BlurEffect") or e:IsA("DepthOfFieldEffect") or e:IsA("ColorCorrectionEffect") or e:IsA("SunRaysEffect") then
				if e.Enabled then
					put(e, "Enabled", false)
				end
			elseif e:IsA("Atmosphere") then
				atmosphere = e
				for key, value in pairs(HAZE) do
					put(e, key, value)
				end
			elseif e:IsA("Sky") and not LowEnd.on then
				put(e, "Parent", nil)
			end
		end

		folder, parts, lights, wet = stage(origin, crate, tint, tier)
		ground = folder:FindFirstChild("Ground")
		table.insert(undo, function()
			folder:Destroy()
		end)
		if not LowEnd.on then
			local side = CrateArt.sky.side
			local sky = new("Sky", { Name = "CrateLamps", SkyboxUp = CrateArt.sky.up, SkyboxDn = CrateArt.sky.down, SkyboxLf = side, SkyboxRt = side, SkyboxFt = side, SkyboxBk = side, CelestialBodiesShown = false, StarCount = 0, Parent = Lighting })
			table.insert(undo, function()
				sky:Destroy()
			end)
		end
		folder.Parent = workspace

		-- light on the glass, under the words: a screen of its own, over the whole display
		glass = new("ScreenGui", { Name = "CrateLight", ResetOnSpawn = false, DisplayOrder = win.gui.DisplayOrder - 1, ScreenInsets = Enum.ScreenInsets.None, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = win.gui.Parent })
		table.insert(undo, function()
			glass:Destroy()
		end)
		still = K.calm() or parts == nil
		bare = still
		-- black at the foot, under the words
		shade = new("Frame", { Name = "Foot", BackgroundColor3 = K.INK, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.5), ZIndex = 6, Parent = glass }, {
			new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.6, 0.3), NumberSequenceKeypoint.new(1, 0.05) }) }),
		})
		-- black over the whole picture (veil())
		cover = new("Frame", { Name = "Cover", BackgroundColor3 = BLACK, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 8, Parent = glass })
		if still then
			return
		end
		-- the moving lights (only the ones this scene uses)
		seam = K.art("Glow", { Name = "Seam", AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = colors[2], ZIndex = 4, Parent = glass })
		burst = K.art("Glow", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = colors[2], ZIndex = 5, Parent = glass })
		flash = new("Frame", { Name = "Flash", BackgroundColor3 = tint, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 9, Parent = glass })
		if tier.drop > 0 then
			for i = 1, 2 do
				dust[i] = K.art("Dust", { AnchorPoint = Vector2.new(0.5, 0.8), ImageColor3 = K.hex("#8d8f98"), ZIndex = 4, Parent = glass })
			end
		end
		if tier.lamps then
			for i = 1, 2 do
				lamps[i] = K.art("Flare", { Name = "Lamp", AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = K.hex("#eaf4ff"), ZIndex = 5, Parent = glass })
			end
		end
		for i = 1, tier.sparks do
			sparks[i] = K.art("Spark", { AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = colors[2]:Lerp(K.WHITE, 0.3), ZIndex = 5, Parent = glass })
		end
		for i = 1, tier.glints or 0 do
			glints[i] = new("ImageLabel", { Name = "Glint", BackgroundTransparency = 1, Image = GLINT_PIC, AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = colors[2]:Lerp(K.WHITE, 0.6), Visible = false, ZIndex = 5, Parent = glass })
		end
		if tier.paper then
			for _, c in ipairs(PAPERS) do
				for i = 1, c[2] do
					if not Pack.phone or i % 3 > 0 then -- (a small screen: two thirds of it)
						table.insert(papers, { color = c[1], o = new("ImageLabel", { Name = "Paper", BackgroundTransparency = 1, Image = PAPER, AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 4, Parent = glass }) })
					end
				end
			end
		end
	end

	-- the car, made behind the closed doors. loaded: all its pictures are there. ghost: its dark shape, in its place.
	-- ready: one of the two can be shown
	local model, tall, long, broad, carAt = nil, 4, 14, 6, nil
	local loaded, ready = false, false
	local ghost, halo = nil, nil
	-- "away" (far under the room, till the container stands there), "inside" or "front"
	local function placeCar(where)
		if where == "front" and not loaded then
			where = "away" -- (never half a car: the ghost stands there)
		end
		if model and not model.Parent and (not parts or kitState == "ready") then
			model.Parent = folder -- (never before the container; what is in the picture loads first)
		end
		if carAt == where then
			return
		end
		local x, y, z = 0, tall / 2, 3 + long / 2
		if where == "away" then
			y = -200
		elseif where == "inside" then
			y, z = CrateArt.room[1] + tall / 2, -10.3
		end
		if model then
			carAt = where
			model:PivotTo(origin * CFrame.new(x, y, z) * CFrame.Angles(0, math.pi, 0))
		end
		for i = 1, 2 do
			local l = lights["Head" .. i]
			if l and where ~= "away" then
				l.p.CFrame = origin * CFrame.new((i * 2 - 3) * broad * 0.36, y - tall * 0.04, z + long / 2 + 0.3) * CFrame.lookAt(Vector3.new(0, 0, 0), Vector3.new(0, -0.06, 1))
			end
		end
	end
	-- the car did not come in time: the shop's dark car, in front of a light in the rarity's colour
	local function standIn()
		if ready then
			return
		end
		ready = true
		halo = K.art("Glow", { Name = "GhostLight", AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = tint, ImageTransparency = 0.35, Visible = false, ZIndex = 2, Parent = glass })
		ghost = K.art("Car", { Name = "Ghost", ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 3, Parent = glass })
	end
	-- a light at k of its full strength
	local function shine(name, much)
		local l = lights[name]
		if l then
			l.l.Brightness = l.full * much
			l.l.Enabled = much > 0.002
		end
	end
	-- black over the picture: 1 = all black
	local black = 1
	local function veil(much)
		black = math.clamp(much, 0, 1)
		cover.Visible = black > 0
		cover.BackgroundTransparency = 1 - black
	end
	-- the container never came: the last picture goes without it
	local function dropBox()
		for _, p in pairs(parts) do
			p.p:Destroy()
		end
		parts = nil
		still = true
	end

	local lastDoor = nil
	local stir = 0 -- seconds of extra knocking, while the car loads
	local function draw(t)
		local size = glass.AbsoluteSize
		local aspect = size.X / math.max(1, size.Y)
		local high = size.Y
		local after = t - at.reveal -- since the reveal
		local shows = after >= 0
		if shows or t >= at.dark then
			wet() -- (when they came late: in the dark, or with the cut to the car)
		end

		-- the light: it goes out for the quiet moment
		local dim = part(t, 0, tier.lead) * (1 - 0.94 * smooth(part(t, at.dark - 0.05, at.dark + 0.12)))
		local glow = smooth(part(t, at.swing, at.reveal)) -- the light from inside
		dim = math.max(dim, glow * 0.3)
		if shows then
			dim, glow = 1, 1
		end
		night.Ambient = BLACK:Lerp(K.hex("#1c1e26"), dim)
		night.EnvironmentSpecularScale = dim * 0.6
		lights.Rim.l.Color = COLD
		if shows then
			night.EnvironmentSpecularScale = 1
			lights.Rim.l.Color = rim
		end
		if LowEnd.on then
			night.EnvironmentSpecularScale = 0 -- (the town's sky stays there: nothing may mirror it)
		end
		local lands = 1 - part(t, at.dark - 0.05, at.dark + 0.12)
		if ground and ground.MaterialVariant == CrateArt.floor then
			ground.Color = WET:Lerp(DRY, lands * 0.5)
		end
		local more = 1
		if shows then
			local c = Cars.get(car.id).Color
			more = math.clamp(1 + (0.95 - (c.R * 0.3 + c.G * 0.59 + c.B * 0.11)) * 3, 1, SHOW)
		end
		shine("Key", dim * mix(1, LAND.Key, lands) * more)
		shine("Fill", dim * mix(1, LAND.Fill, lands) * more)
		shine("Rim", dim)
		local out0 = glow
		if not parts then
			out0 = 0
		end
		shine("Inside", out0)
		shine("Door", out0)

		-- the camera: closer and closer to the doors, then a cut to the car, low, and slowly back
		local pos, look
		if not shows then
			local near = smooth(part(t, 0, at.swing))
			local push = smooth(part(t, at.swing - 0.1, at.reveal))
			pos = Vector3.new(mix(mix(13, 3.5, near), 0.6, push), mix(mix(4, 3.4, near), 3.6, push), mix(mix(34, 24, near), 15, push))
			look = Vector3.new(mix(0.5, 0, near), 4.2, mix(-3, 0, near))
		else
			local back = out(part(after, 0, tier.hold))
			pos = Vector3.new(mix(8.5, 14.5, back), mix(1.7, 4.8, back), mix(5, 7, back) + long * 1.4)
			look = Vector3.new(0, mix(tall * 0.55, tall * 0.42, back), 3 + long * 0.42)
		end
		-- (a narrow screen stands further back, and so does the car beside the cards: more of them, further)
		local away = math.clamp(1.7 / aspect, 1, 3)
		if many and shows then
			away = away * (if #list > 5 then 1.4 else 1.14)
		end
		pos = look + (pos - look) * away
		local cf = CFrame.lookAt(pos, look)
		if shows then
			-- the car over the words, and left of the cards
			local far = (pos - look).Magnitude * TAN * 2
			local side = 0
			if many then
				side = far * aspect * (if #list > 5 then 0.17 else 0.075)
			end
			cf = cf * CFrame.new(side, -far * 0.1, 0)
		end
		-- it lands: a short shake that dies away
		local hit = part(t, at.land, at.land + 0.28)
		if tier.drop > 0 and hit > 0 and hit < 1 then
			cf = cf * CFrame.new(0, math.sin(hit * 19) * 0.22 * (1 - hit), 0)
		end
		shot.cf, shot.look = origin * cf, origin * CFrame.new(look)

		-- the container: it falls, rocks with every knock, its doors turn
		if parts then
			local fall = part(t, tier.lead, at.land)
			local up = 0
			if tier.drop > 0 then
				up = 17 * (1 - fall * fall)
			end
			local rock = 0
			local function knock(i, now, from)
				local n = part(now, from, from + KNOCK * 0.8)
				if n > 0 and n < 1 then
					local way = 1
					if i % 2 == 0 then
						way = -1
					end
					rock = way * math.sin(n * math.pi * 2) * 0.012 * (1 - n) * (1 + i * 0.35)
				end
			end
			for i = 1, tier.knocks do
				knock(i, t, at.land + 0.08 + (i - 1) * KNOCK)
			end
			if stir > 0 and not shows then
				knock(1, stir % BEAT, 0.1)
				knock(2, stir % BEAT, 0.1 + KNOCK)
			end
			local all = origin * CFrame.new(0, up, 0) * CFrame.Angles(0, 0, rock)
			local ajar = 0
			if tier.lamps then
				ajar = 70 * smooth(part(t, at.swing - 0.85, at.swing - 0.1)) -- (they creak open in the dark: two headlights)
			end
			local angle = mix(ajar, OPEN, out(part(t, at.swing, at.reveal)))
			local state = up * 100 + rock * 1000 + angle
			if state ~= lastDoor then
				lastDoor = state
				for name, p in pairs(parts) do
					local side = 0
					if name == "DoorL" or name == "SteelL" then
						side = -1
					elseif name == "DoorR" or name == "SteelR" then
						side = 1
					end
					if side == 0 then
						p.p.CFrame = all * p.home
					else
						local hinge = CFrame.new(side * CrateArt.hinge[1], 0, -CrateArt.hinge[2])
						p.p.CFrame = all * hinge * CFrame.Angles(0, side * math.rad(angle), 0) * hinge:Inverse() * p.home
					end
				end
			end
			parts.Light.p.Color = BLACK:Lerp(tint, glow * 0.6)
			parts.TubeL.p.Color = BLACK:Lerp(tint:Lerp(K.WHITE, 0.6), glow)
			parts.TubeR.p.Color = parts.TubeL.p.Color
			-- (the lit back wall goes out behind the car: then one sees the steel box, darker and darker to the back)
			parts.Light.p.Transparency = part(after, 0.05, 0.6)
		end
		if shows then
			placeCar("front")
		elseif t >= at.land and (loaded or t < at.swing) then
			placeCar("inside") -- (the doors never open on half a car)
		else
			placeCar("away")
		end
		shade.BackgroundTransparency = 1 - part(after, 0, 0.3)
		if ghost then
			local gx, gy, gu = seen(cf, aspect, 0, tall * 0.5, 3 + long / 2)
			local wide = gu * high * 11.5
			ghost.Visible, halo.Visible = shows, shows
			ghost.Position, halo.Position = UDim2.fromScale(gx, gy), UDim2.fromScale(gx, gy)
			ghost.Size, halo.Size = UDim2.fromOffset(wide, wide * 290 / 504), UDim2.fromOffset(wide * 1.5, wide * 0.95)
		end

		-- its headlights, in the dark, and on when it stands outside
		local on = part(t, at.swing - 0.34, at.swing - 0.24)
		shine("Head1", on)
		shine("Head2", on)
		if bare then
			return
		end
		-- light between the doors: at every knock, and when they start to open
		local x, y, unit = seen(cf, aspect, 0, 4.4, 0.1)
		local leak = 0
		for i = 1, tier.knocks do
			local from = at.land + 0.08 + (i - 1) * KNOCK
			local n = part(t, from, from + KNOCK)
			if n > 0 and n < 1 then
				leak = math.sin(n * math.pi) * (0.35 + 0.2 * i)
			end
		end
		if stir > 0 and not shows then
			leak = 0.55 * math.sin(part(stir % BEAT, 0.1, 0.1 + KNOCK * 2) * math.pi)
		end
		local opens = part(t, at.swing, at.reveal)
		if not tier.lamps then
			leak = math.max(leak, part(t, at.swing, at.swing + 0.08) * (1 - part(opens, 0.05, 0.4)))
		end
		local gap = 2 * CrateArt.hinge[1] * (1 - math.cos(math.rad(OPEN) * out(opens)))
		seam.Visible = leak > 0.01 and not shows
		seam.Position = UDim2.fromScale(x, y)
		seam.Size = UDim2.fromOffset(unit * high * (1.1 + gap * 1.2), unit * high * 10)
		seam.ImageTransparency = 1 - math.min(1, leak)
		-- the light grows in the doors, turns into the one flash, and goes out over the car
		local grows = part(t, at.swing + 0.1, at.reveal)
		burst.Visible = grows > 0 and not shows
		burst.Position = UDim2.fromScale(x, y)
		burst.Size = UDim2.fromOffset(high * mix(0.2, 1.9, grows * grows), high * mix(0.2, 1.9, grows * grows))
		burst.ImageTransparency = 1 - 0.8 * grows
		local full = part(t, at.reveal - 0.14, at.reveal) * tier.flash
		if shows then
			full = tier.flash * (1 - out(part(after, 0, 0.45)))
		end
		flash.Visible = full > 0.004
		flash.BackgroundTransparency = 1 - full
		-- dust where it lands
		local puff = part(t, at.land, at.land + 0.55)
		for i, d in ipairs(dust) do
			local side = i * 2 - 3
			local dx, dy, du = seen(cf, aspect, side * (4 + 3 * out(puff)), 0, 0.5)
			d.Visible = puff > 0 and puff < 1
			d.Position = UDim2.fromScale(dx, dy)
			d.Size = UDim2.fromOffset(du * high * mix(3, 8, out(puff)), du * high * mix(1.6, 4.4, out(puff)))
			d.ImageTransparency = mix(0.45, 1, puff)
		end
		for i, l in ipairs(lamps) do
			local side = i * 2 - 3
			local lx, ly, lu = seen(cf, aspect, side * broad * 0.36, CrateArt.room[1] + tall * 0.46, -10.3 + long / 2)
			l.Visible = on > 0 and not shows
			l.Position = UDim2.fromScale(lx, ly)
			local wide = lu * high * mix(1, 4.2, on)
			l.Size = UDim2.fromOffset(wide, wide)
			l.ImageTransparency = 1 - 0.9 * on
		end
		-- sparks out of the doors
		local flies = part(after, 0, 1)
		for i, s in ipairs(sparks) do
			local a = i * 2.39996
			local fast = 0.32 + 0.3 * ((i * 7) % 10) / 10
			local far = 0.07 + fast * out(flies)
			local dx, dy = math.cos(a) * far, math.sin(a) * far * 0.8 + 0.22 * flies * flies
			s.Visible = shows and flies < 1
			s.Position = UDim2.new(x, dx * high, y - 0.04, dy * high)
			s.Rotation = math.deg(math.atan2(math.sin(a) * 0.8 + 0.5 * flies, math.cos(a)))
			s.Size = UDim2.fromOffset(high * 0.11 * (1 - flies * 0.7), high * 0.013)
			s.ImageTransparency = flies * flies
		end
		-- the lamps catch its paint, here and there
		for i, g in ipairs(glints) do
			local n = part(after, 0.3 + (i - 1) * GLINT_GAP, 0.3 + (i - 1) * GLINT_GAP + GLINT)
			local up = math.sin(n * math.pi)
			local where = GLINTS[i]
			local gx, gy, gu = seen(cf, aspect, where.X * broad / 2, where.Y * tall, 3 + long / 2 + where.Z * long / 2)
			g.Visible = up > 0.01 and not ghost
			g.Position = UDim2.fromScale(gx, gy)
			g.Size = UDim2.fromOffset(gu * high * 1.4 * up, gu * high * 1.4 * up)
			g.Rotation = 12 + 20 * n
			g.ImageTransparency = 1 - 0.95 * up
		end
		-- the paper
		local gone = 1 - smooth(part(after, tier.hold - 0.55, tier.hold - 0.1))
		local slow = 1 - math.exp(-DRAG * math.max(after, 0))
		for i, q in ipairs(papers) do
			local r1, r2, r3 = (i * 0.61803) % 1, (i * 0.75488) % 1, (i * 0.56984) % 1
			local side = i % 2 * 2 - 1
			local vx, vy, vz = side * (2 - 11 * r1), 11 + 13 * r2, 1 + 12 * r3
			local px = side * (broad / 2 + 1.5) + vx * slow / DRAG + 0.35 * math.sin(after * 3 + i)
			local py = 1 + (vy + FALL / DRAG) * slow / DRAG - FALL / DRAG * math.max(after, 0)
			local pz = 3.5 + vz * slow / DRAG
			local qx, qy, qu = seen(cf, aspect, px, math.max(py, 0.1), pz)
			local turn = math.cos(after * (5 + 5 * r2) + i)
			local wide = qu * high * PAPER_SIZE * math.min(1, after / 0.12) * gone
			q.o.Visible = shows and wide > 0.5
			q.o.Position = UDim2.fromScale(qx, qy)
			q.o.Size = UDim2.fromOffset(wide, wide * math.max(0.15, math.abs(turn)))
			q.o.Rotation = i * 47 + after * side * (60 + 90 * r3)
			q.o.ImageColor3 = BLACK:Lerp(q.color, 0.55 + 0.45 * math.abs(turn))
		end
	end

	-- the sounds, each at its moment. Nothing sounds in the dark (but the engine of a hypercar)
	local cues = {}
	local function cue(when, f)
		table.insert(cues, { t = when, f = f })
	end
	if tier.drop > 0 then
		cue(tier.lead * 0.5, function()
			Audio.whoosh(0.4, 1.1)
		end)
		cue(at.land, function()
			Audio.play("ThudHeavy", 0.7, 0.85)
		end)
	end
	for i = 1, tier.knocks do
		cue(at.land + 0.08 + (i - 1) * KNOCK, function()
			Audio.play("ThudSoft", 0.45 + 0.1 * i, 1 + 0.08 * i)
		end)
	end
	if tier.lamps then
		cue(at.swing - 0.34, function()
			Audio.engineStart(layer)
		end)
	end
	cue(at.swing, function()
		Audio.whoosh(0.7, 0.8)
	end)
	if tier.sparks > 0 then
		cue(at.reveal, function()
			Audio.boom(0.3 + 0.5 * tier.flash)
		end)
	end
	-- the note of the name: a small one for a small find
	local note = "Confirm"
	if tier.sparks > 0 then
		note = "LevelUp"
	end
	cue(at.reveal + 0.22, function()
		Audio.ui(note)
	end)
	if many then
		for i = 1, #list do
			cue(at.reveal + cardAt(i, #list), function()
				Audio.ui("Tab", NOTES[math.ceil(i * #NOTES / #list)])
			end)
		end
	end

	-----------------------------------------------------------------
	-- The end: the buttons, at the right (the words are at the left)
	-----------------------------------------------------------------
	local skip = nil
	local since = nil -- when the buttons of the end appeared
	-- the one way out for taps, keys and the gamepad
	local function done(showMap)
		if not open or not since or os.clock() - since < READ then
			return
		end
		open = false
		win.back = nil
		give()
		layer:Destroy()
		finished(showMap)
	end
	local function tell()
		if not told then
			told = true
			shown()
		end
	end
	finish = function()
		if ended or not open then
			return
		end
		ended = true
		if skip then
			skip.b:Destroy()
		end
		safe(function()
			-- (SKIP may come before the container, and before the car)
			if parts and kitState ~= "ready" then
				dropBox()
			end
			standIn()
			bare = true -- (nothing moves any more)
			draw(at.stop)
			veil(0)
			for _, group in ipairs({ dust, lamps, sparks, glints, { seam, burst, flash } }) do
				for _, o in pairs(group) do
					o:Destroy()
				end
			end
			for _, q in ipairs(papers) do
				q.o:Destroy()
			end
		end)
		landWords(99)
		tell()
		since = os.clock()
		local anyWaits = false
		for _, r in ipairs(list) do
			if r.waits then
				anyWaits = true
			end
		end
		local bw = v.bw * 1.9
		local y = H - edge - v.bh
		local ok = K.button(page, W - edge - bw, y, bw, v.bh, v, "gold", S.get("crate.ok"), "", function()
			done(false)
		end)
		Pack.hop(ok.b)
		if anyWaits then
			local map = K.button(page, W - edge - bw * 2 - v.g, y, bw, v.bh, v, "dark", S.get("plates.waypoint"), "", function()
				done(true)
			end)
			Pack.hop(map.b)
		end
	end
	local function jump()
		if not ended and open then
			-- (the sounds that are left don't come: one, for the car)
			cues = {}
			Audio.ui(note)
			finish()
		end
	end
	-- Escape: first to the end, then away
	win.back = function()
		if ended then
			done(false)
		else
			jump()
		end
		return true
	end
	-- the window closes in the middle, or the player resets: nothing stays, and the shop shows the result the next time
	layer.Destroying:Connect(function()
		open = false
		give()
	end)

	-----------------------------------------------------------------
	-- Go
	-----------------------------------------------------------------
	safe(build)
	if broken then
		return
	end
	task.spawn(function()
		task.wait()
		if not open or broken then
			return
		end
		local m = K.carModel(car.id, true)
		if not m then
			safe(standIn)
			return
		end
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("Light") then
				d:Destroy() -- (the stage has its own)
			end
		end
		safe(function()
			model, carAt = m, nil
			tall, long, broad = m:GetAttribute("Height") or 4, m:GetAttribute("Length") or 14, m:GetAttribute("Width") or 6
			placeCar("away")
			table.insert(undo, function()
				m:Destroy()
			end)
		end)
		-- (a car whose pieces failed to load is not there either: it asks again)
		while open and not broken do
			local good, all = 0, 0
			pcall(function()
				ContentProvider:PreloadAsync({ m }, function(_, status)
					all = all + 1
					if status == Enum.AssetFetchStatus.Success then
						good = good + 1
					end
				end)
			end)
			if good >= all * 0.8 then
				break
			end
			task.wait(1)
		end
		task.wait(0.1) -- (a few frames to draw it the first time)
		if not open or broken then
			return
		end
		safe(function()
			loaded, ready = true, true
			if ghost then
				-- it came late: it takes the place of its shape
				local old = { ghost, halo }
				ghost, halo = nil, nil
				for _, o in ipairs(old) do
					tween(o, 0.3, { ImageTransparency = 1 })
				end
				task.delay(0.35, function()
					for _, o in ipairs(old) do
						o:Destroy()
					end
				end)
			end
			if ended then
				draw(at.stop)
			end
		end)
	end)

	local sounded = 0 -- the knocks of the waiting that have sounded
	local function knockOn(dt)
		if not GuiService.ReducedMotionEnabled then
			stir = stir + dt
			local n = math.floor(stir / BEAT) * 2
			if stir % BEAT >= 0.1 + KNOCK then
				n = n + 2
			elseif stir % BEAT >= 0.1 then
				n = n + 1
			end
			if n > sounded then
				sounded = n
				Audio.play("ThudSoft", 0.55, 1 + 0.08 * (n % 2))
			end
		end
	end

	skip = K.button(page, W - edge - v.bw * 1.4, edge, v.bw * 1.4, v.bh, v, "dark", S.get("crate.skip"), "", jump)
	landWords(-1)
	safe(draw, 0)

	local t, clock, size = 0, 0, glass.AbsoluteSize
	-- the short version: black, the closed container while the car loads, black, the last picture, and then the words
	local last = nil -- seconds since the last picture stands there
	local function short(dt)
		if last then
			last = last + dt
			if last > 0.2 then -- (the car is drawn for the first time behind the black)
				veil(black - dt / 0.4)
			end
			if black <= 0 then
				Audio.ui(note)
				finish()
			end
		elseif ready then
			veil(black + dt / 0.15)
			if black >= 1 then
				last = 0
				draw(at.stop)
			end
		elseif parts and kitState == "ready" and clock > 0.3 then
			veil(black - dt / 0.4)
			knockOn(dt)
			draw(at.land)
		end
	end
	local function play(dt)
		if ended then
			return
		end
		clock = clock + dt
		-- (a slow frame makes the scene slower, it never jumps over a moment)
		dt = math.min(dt, 0.1)
		if clock >= LATE then
			standIn()
		end
		if parts and kitState ~= "ready" then
			if clock < LOAD or not ready then
				return -- black: the container is still loading
			end
			dropBox()
		end
		if still then
			short(dt)
			return
		end
		if black > 0 then
			veil(0)
		end
		if t + dt >= at.dark - 0.06 and (not ready or (stir > 0 and stir % BEAT < 0.1 + KNOCK * 2)) then
			knockOn(dt) -- the car is still loading: it knocks on
			draw(t)
			return
		end
		if stir > 0 then
			stir = 0
		end
		t = t + dt
		while cues[1] and cues[1].t <= t do
			table.remove(cues, 1).f()
		end
		if t >= at.reveal then
			tell()
		end
		if t >= at.stop then
			finish()
		else
			draw(t)
			landWords(t - at.reveal)
		end
	end
	-- the last step of a frame: no other camera and no clock comes after it
	local function frame(dt)
		play(dt)
		if broken then
			return
		end
		if ended then
			wet() -- (its pictures may come after the end)
			if glass.AbsoluteSize ~= size then
				draw(at.stop) -- (the screen was turned or resized)
			end
		end
		size = glass.AbsoluteSize
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = FOV
		camera.CFrame = shot.cf
		camera.Focus = shot.look
		for key, value in pairs(night) do
			if Lighting[key] ~= value then
				Lighting[key] = value
			end
		end
		if atmosphere then
			for key, value in pairs(HAZE) do
				if atmosphere[key] ~= value then
					atmosphere[key] = value
				end
			end
		end
	end
	if broken then
		return
	end
	pcall(function()
		RunService:UnbindFromRenderStep(HOLD)
	end)
	table.insert(undo, function()
		RunService:UnbindFromRenderStep(HOLD)
	end)
	RunService:BindToRenderStep(HOLD, Enum.RenderPriority.Last.Value + 1, function(dt)
		safe(frame, dt)
	end)
end

return CrateOpening
