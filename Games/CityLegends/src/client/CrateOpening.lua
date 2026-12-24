--[[
	CrateOpening (client, 24 Dec 2026): what a crate gave. The server has decided and saved it before this starts, so
	nothing here can change it, and nothing here hints at a car the player did not get.
	  * one 3D stage for the whole screen: our own container on the ground, and the best car inside it. The container
	    lands, the car knocks, then it is dark and quiet, the doors swing open, one flash in the rarity's own colour, and
	    the car stands in front of the open doors with its name. The better the car, the longer (TIER, about 2 to 5.6 s)
	  * everything on the stage is worked out from the time alone (draw(t)). SKIP or Escape = draw(the end), so the end is
	    always the same picture. One frame connection runs while the scene does, and it is gone after it
	  * OPEN 5: the best car's scene once, then the five cards pop in one by one
	  * low-end mode, Reduced Motion, or no container in the place: the last picture fades in, nothing moves
	The study and the shot list: vault "City Legends/2026-12-24 Crate opening - cutscene.md"
]]

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local CrateLogic = require(Shared:WaitForChild("CrateLogic"))
local S = require(Shared:WaitForChild("Strings"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local CrateArt = require(script.Parent:WaitForChild("CrateArt"))
local K = require(script.Parent:WaitForChild("MarketKit"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local UI = require(script.Parent:WaitForChild("UI"))

local new, tween = UI.kit.new, UI.kit.tween
local CrateOpening = {}

-- seconds: lead (out of the dark), drop (it falls), knocks (from inside), dark (quiet), swing (the doors), hold (the car
-- alone, before the buttons). flash = how full the one flash is. lamps = its headlights come on in the dark
local TIER = {
	Common = { lead = 0.3, drop = 0, knocks = 0, dark = 0.25, swing = 0.5, hold = 1, flash = 0.22, sparks = 0 },
	Uncommon = { lead = 0.2, drop = 0.3, knocks = 1, dark = 0.3, swing = 0.5, hold = 1.1, flash = 0.3, sparks = 0 },
	Rare = { lead = 0.2, drop = 0.35, knocks = 1, dark = 0.4, swing = 0.55, hold = 1.3, flash = 0.42, sparks = 8 },
	Epic = { lead = 0.2, drop = 0.4, knocks = 2, dark = 0.5, swing = 0.6, hold = 1.5, flash = 0.52, sparks = 12 },
	Legendary = { lead = 0.25, drop = 0.45, knocks = 2, dark = 0.6, swing = 0.7, hold = 1.8, flash = 0.64, sparks = 20 },
	Mythic = { lead = 0.3, drop = 0.5, knocks = 3, dark = 0.75, swing = 0.75, hold = 1.9, flash = 0.72, sparks = 20 },
	Hypercar = { lead = 0.3, drop = 0.5, knocks = 3, dark = 1.3, swing = 0.9, hold = 2, flash = 0.8, sparks = 24, lamps = true },
}
local KNOCK = 0.2
local OPEN = 106 -- degrees: the doors, all the way
local WAIT = 1 -- the dark lasts at most this much longer when the car is still loading
local NOTES = { 1, 1.189, 1.335, 1.498, 1.782 } -- the cards of OPEN 5: rising notes
CrateOpening.TIER = TIER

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
function CrateOpening.times(rarity, many)
	local tier = TIER[rarity]
	local at = { land = tier.lead + tier.drop }
	at.dark = at.land + tier.knocks * KNOCK
	if tier.drop > 0 then
		at.dark = at.dark + 0.08
	end
	at.swing = at.dark + tier.dark
	at.reveal = at.swing + tier.swing
	at.stop = at.reveal + tier.hold
	if many then
		at.stop = math.max(at.stop, at.reveal + 1.5)
	end
	return at
end

---------------------------------------------------------------------
-- The stage: the container, the ground, the car, the light
---------------------------------------------------------------------
-- view, camera, parts (name -> { part, where it stands }), or no parts when the container isn't in the place
local function stage(layer, crate)
	local view = new("ViewportFrame", {
		Name = "Stage",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		LightDirection = Vector3.new(-0.5, -1, -0.6),
		ZIndex = 3,
		Parent = layer,
	})
	local camera = new("Camera", { FieldOfView = 30, Parent = view })
	view.CurrentCamera = camera
	local kit = ReplicatedStorage:FindFirstChild(CrateArt.kit)
	if not kit then
		return view, camera, nil
	end
	local paint = K.CRATE[crate] or K.CRATE.Basic
	local colors = { Walls = paint[1], DoorL = paint[1], DoorR = paint[1], Frame = paint[2] }
	local parts = {}
	for name, b in pairs(CrateArt.box) do
		local mesh = kit:FindFirstChild(name)
		if not mesh then
			return view, camera, nil
		end
		local p = mesh:Clone()
		local home = CFrame.new(b[1], b[2], b[3])
		p.Color = colors[name] or K.WHITE
		p.CFrame = home
		p.Parent = view
		parts[name] = { p = p, home = home }
	end
	-- the light in it: the back wall behind the car, and a tube along each side of the roof
	local function light(name, x, y, z, sx, sy, sz)
		local home = CFrame.new(x, y, z)
		parts[name] = { p = new("Part", { Name = name, Anchored = true, Material = Enum.Material.Neon, Color = K.INK, Size = Vector3.new(sx, sy, sz), CFrame = home, Parent = view }), home = home }
	end
	local back = CrateArt.room[2]
	light("Light", 0, 4.5, back + 0.4, 7.4, 7.6, 0.1)
	light("TubeL", -3.3, 8, back / 2, 0.16, 0.16, -back - 1.6)
	light("TubeR", 3.3, 8, back / 2, 0.16, 0.16, -back - 1.6)
	return view, camera, parts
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
local function outcome(r)
	if r.new then
		return S.get("crate.new"), K.GREEN
	end
	return S.get("crate.back", K.money(r.back)), K.GOLD_TEXT
end

-- returns land(t): the words and the cards, `t` seconds after the reveal
local function words(page, v, W, H, list, best)
	local car = list[best]
	local colors = K.RARITY[car.r]
	local many = #list > 1
	local left = v.p * 1.6
	local wide = W * 0.56
	if many then
		wide = W * 0.5
	end
	local foot = H - v.p * 1.3
	local rarity = K.text(page, string.upper(K.rarityName(car.r)), v.fs * 1.5, left, foot - v.fs * 1.9 - v.fn * 2.1 - v.fs * 1.9, wide, v.fs * 1.9, { Name = "Rarity", TextColor3 = colors[2], FontFace = K.HEAVY, ZIndex = 12 })
	local hold = new("Frame", { Name = "Name", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(left, foot - v.fs * 1.9 - v.fn * 1.05), Size = UDim2.fromOffset(wide, v.fn * 2.1), ZIndex = 12, Parent = page })
	local grow = new("UIScale", { Parent = hold })
	K.text(hold, Cars.get(car.id).Name, v.fn * 1.7, 0, 0, wide, v.fn * 2.1, { FontFace = K.HEAVY })
	local says, color = S.get("crate.waits"), K.GREEN
	if many then
		says = "" -- (its card says it)
	elseif not car.new then
		says, color = S.get("crate.haveIt", K.money(car.back)), K.GOLD_TEXT
	elseif not car.waits then
		says = S.get("crate.picked", Cars.get(car.id).Name)
	end
	local line = K.text(page, says, v.fs * 1.3, left, foot - v.fs * 1.9, wide, v.fs * 1.9, { Name = "Line", TextColor3 = color, FontFace = K.HEAVY, ZIndex = 12 })

	local cards = {}
	if many then
		local cw = W * 0.36
		local top = v.bh + v.g * 2
		local low = H - v.bh - v.p * 1.5 - v.g -- (over the buttons)
		local rowH = math.min((low - top) / #list - v.g * 0.6, v.fn * 2.4)
		top = low - #list * (rowH + v.g * 0.6)
		for i, r in ipairs(list) do
			local c = K.RARITY[r.r]
			local box = new("Frame", { Name = "Card" .. i, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(W - v.p - cw / 2, top + (i - 1) * (rowH + v.g * 0.6) + rowH / 2), Size = UDim2.fromOffset(cw, rowH), Visible = false, ZIndex = 12, Parent = page })
			local size = new("UIScale", { Parent = box })
			local f = K.card(box, 0, 0, cw, rowH, v, i == best, K.look(c[1]))
			local rightW = cw * 0.33
			local tw = cw - rightW - v.p * 2
			K.text(f, Cars.get(r.id).Name, v.fn * 0.78, v.p * 0.8, rowH * 0.08, tw, rowH * 0.5, { FontFace = K.HEAVY, ZIndex = 4 })
			K.text(f, K.rarityName(r.r), v.fs, v.p * 0.8, rowH * 0.56, tw, rowH * 0.36, { TextColor3 = c[2]:Lerp(K.WHITE, 0.35), ZIndex = 4 })
			local s, col = outcome(r)
			K.text(f, s, v.fs * 1.3, cw - rightW - v.p * 0.8, rowH * 0.15, rightW, rowH * 0.7, { TextColor3 = col, FontFace = K.HEAVY, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4 })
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
			local from = 0.5 + (i - 1) * 0.13
			c.box.Visible = t >= from
			local k = part(t, from, from + 0.12)
			c.size.Scale = mix(0.7, 1.06, k) - 0.06 * part(t, from + 0.12, from + 0.2)
		end
	end
end

---------------------------------------------------------------------
-- The scene
---------------------------------------------------------------------
--[[ win: MarketKit's window. crate: which one. list: { { id, r, new, back, waits } } (waits: at the airport). shown(): the
results are on screen (the server may forget them). finished(showMap) when the player closes it ]]
function CrateOpening.play(win, crate, list, shown, finished)
	local v = win.v
	local best = 1
	for i, r in ipairs(list) do
		local a, b = CrateLogic.RANK[r.r], CrateLogic.RANK[list[best].r]
		if a > b or (a == b and r.new and not list[best].new) then
			best = i
		end
	end
	local many = #list > 1
	local car = list[best]
	local colors = K.RARITY[car.r]
	local tier, at = TIER[car.r], CrateOpening.times(car.r, many)

	-- over the whole screen, a phone's notch side too
	local layer = new("Frame", { Name = "Opening", BackgroundColor3 = K.INK, BorderSizePixel = 0, Active = true, Position = UDim2.fromOffset(-200, 0), Size = UDim2.new(1, 400, 1, 0), ZIndex = 200, Parent = win.gui })
	local view, camera, parts = stage(layer, crate)
	local calm = K.calm() or parts == nil
	local tint = colors[1]
	local halo = K.art("Glow", { AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = tint, ZIndex = 2, Parent = layer })
	-- black at the foot, under the words
	local shade = new("Frame", { Name = "Foot", BackgroundColor3 = K.INK, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.5), ZIndex = 6, Parent = layer }, {
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.6, 0.3), NumberSequenceKeypoint.new(1, 0.05) }) }),
	})
	-- the same sizes as in the window: `page` is the screen inside the notch
	local k = win.scale.Scale
	local room = win.gui.AbsoluteSize
	local W, H = room.X / k, room.Y / k
	local page = new("Frame", { Name = "Page", BackgroundTransparency = 1, Position = UDim2.fromOffset(200, 0), Size = UDim2.fromOffset(W, H), ZIndex = 12, Parent = layer })
	new("UIScale", { Scale = k, Parent = page })
	local landWords = words(page, v, W, H, list, best)

	-- the moving lights (only the ones this scene uses)
	local seam, burst, flash, dust, lamps, sparks = nil, nil, nil, {}, {}, {}
	if not calm then
		seam = K.art("Glow", { Name = "Seam", AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = colors[2], ZIndex = 4, Parent = layer })
		burst = K.art("Glow", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = colors[2], ZIndex = 5, Parent = layer })
		flash = new("Frame", { Name = "Flash", BackgroundColor3 = tint, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 9, Parent = layer })
		if tier.drop > 0 then
			for i = 1, 2 do
				dust[i] = K.art("Dust", { AnchorPoint = Vector2.new(0.5, 0.8), ImageColor3 = K.hex("#8d8f98"), ZIndex = 4, Parent = layer })
			end
		end
		if tier.lamps then
			for i = 1, 2 do
				lamps[i] = K.art("Flare", { Name = "Lamp", AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = K.hex("#eaf4ff"), ZIndex = 5, Parent = layer })
			end
		end
		for i = 1, tier.sparks do
			sparks[i] = K.art("Spark", { AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = colors[2]:Lerp(K.WHITE, 0.3), ZIndex = 5, Parent = layer })
		end
	end

	-- the car, made behind the closed doors
	local model, tall, long, broad, carAt = nil, 4, 14, 6, nil
	local ready = false
	local shadow = {}
	-- "away" (far under the ground, till the container stands there), "inside" or "front"
	local function placeCar(where)
		if not model or carAt == where then
			return
		end
		carAt = where
		local turn = CFrame.Angles(0, math.pi, 0)
		if where == "away" then
			model:PivotTo(CFrame.new(0, -200, 0))
		elseif where == "inside" then
			model:PivotTo(CFrame.new(0, CrateArt.room[1] + tall / 2, -10.3) * turn)
		else
			model:PivotTo(CFrame.new(0, tall / 2, 3 + long / 2) * turn)
			-- its shadow: thin dark sheets, each a little smaller (a ViewportFrame has no shadows)
			for i = 1, 6 do
				if not shadow[i] then
					shadow[i] = new("Part", { Name = "Shadow", Anchored = true, Material = Enum.Material.SmoothPlastic, Color = Color3.new(0, 0, 0), Transparency = 0.8, Parent = view })
				end
				shadow[i].Size = Vector3.new(broad * (1.3 - i * 0.09), 0.02, long * (1.13 - i * 0.04))
				shadow[i].CFrame = CFrame.new(0, i * 0.06, 3 + long / 2)
			end
		end
	end

	local lastDoor = nil
	local function draw(t)
		local size = layer.AbsoluteSize
		local aspect = size.X / math.max(1, size.Y)
		local high = size.Y
		local after = t - at.reveal -- since the reveal
		local shows = after >= 0

		-- the light: it goes out for the quiet moment
		local dim = part(t, 0, tier.lead) * (1 - 0.94 * smooth(part(t, at.dark - 0.05, at.dark + 0.12)))
		local glow = smooth(part(t, at.swing, at.reveal)) -- the light from inside
		dim = math.max(dim, glow * 0.5)
		if shows then
			dim, glow = 1, 1
		end
		view.Ambient = K.INK:Lerp(K.hex("#c4c4ce"), dim)
		view.LightColor = K.INK:Lerp(K.hex("#fff8ec"), dim)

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
		-- (a narrow screen stands further back, and so does the car beside the five cards)
		local away = math.max(1, 1.7 / aspect)
		if many and shows then
			away = away * 1.14
		end
		pos = look + (pos - look) * away
		local cf = CFrame.lookAt(pos, look)
		if shows then
			-- the car over the words, and left of the cards
			local far = (pos - look).Magnitude * TAN * 2
			local side = 0
			if many then
				side = far * aspect * 0.075
			end
			cf = cf * CFrame.new(side, -far * 0.1, 0)
		end
		-- it lands: a short shake that dies away
		local hit = part(t, at.land, at.land + 0.28)
		if tier.drop > 0 and hit > 0 and hit < 1 then
			cf = cf * CFrame.new(0, math.sin(hit * 19) * 0.22 * (1 - hit), 0)
		end
		camera.CFrame = cf

		-- the container: it falls, rocks with every knock, its doors turn
		if parts then
			local fall = part(t, tier.lead, at.land)
			local up = 0
			if tier.drop > 0 then
				up = 17 * (1 - fall * fall)
			end
			local rock = 0
			for i = 1, tier.knocks do
				local from = at.land + 0.08 + (i - 1) * KNOCK
				local n = part(t, from, from + KNOCK * 0.8)
				if n > 0 and n < 1 then
					local way = 1
					if i % 2 == 0 then
						way = -1
					end
					rock = way * math.sin(n * math.pi * 2) * 0.012 * (1 - n) * (1 + i * 0.35)
				end
			end
			local all = CFrame.new(0, up, 0) * CFrame.Angles(0, 0, rock)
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
					if name == "Ground" then
						p.p.CFrame = p.home
					elseif side == 0 then
						p.p.CFrame = all * p.home
					else
						local hinge = CFrame.new(side * CrateArt.hinge[1], 0, -CrateArt.hinge[2])
						p.p.CFrame = all * hinge * CFrame.Angles(0, side * math.rad(angle), 0) * hinge:Inverse() * p.home
					end
				end
			end
			parts.Light.p.Color = K.INK:Lerp(tint, glow * 0.85)
			parts.TubeL.p.Color = K.INK:Lerp(tint:Lerp(K.WHITE, 0.6), glow)
			parts.TubeR.p.Color = parts.TubeL.p.Color
			parts.Inside.p.Color = K.WHITE:Lerp(tint, glow * 0.7)
			parts.Ground.p.Color = K.WHITE:Lerp(tint, glow * 0.45)
		end
		if shows then
			placeCar("front")
		elseif t >= at.land then
			placeCar("inside")
		else
			placeCar("away")
		end

		-- the glow behind the container
		local x, y, unit = seen(cf, aspect, 0, 4.4, -8)
		halo.Position = UDim2.fromScale(x, y)
		halo.Size = UDim2.fromOffset(unit * high * 46, unit * high * 34)
		halo.ImageTransparency = 1 - 0.55 * glow
		shade.BackgroundTransparency = 1 - part(after, 0, 0.3)

		if not calm then
			-- light between the doors: at every knock, and when they start to open
			x, y, unit = seen(cf, aspect, 0, 4.4, 0.1)
			local leak = 0
			for i = 1, tier.knocks do
				local from = at.land + 0.08 + (i - 1) * KNOCK
				local n = part(t, from, from + KNOCK)
				if n > 0 and n < 1 then
					leak = math.sin(n * math.pi) * (0.35 + 0.2 * i)
				end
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
			-- its headlights, in the dark
			local on = part(t, at.swing - 0.34, at.swing - 0.24)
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
		end
		landWords(after)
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
			cue(at.reveal + 0.5 + (i - 1) * 0.13, function()
				Audio.ui("Tab", NOTES[i] or NOTES[#NOTES])
			end)
		end
	end

	-- the end: the buttons, at the right (the words are at the left)
	local open, ended, told = true, false, false
	local frames, skip = nil, nil
	local function done(showMap)
		if not open then
			return
		end
		open = false
		win.back = nil
		layer:Destroy()
		finished(showMap)
	end
	local function tell()
		if not told then
			told = true
			shown()
		end
	end
	local function finish()
		if ended or not open then
			return
		end
		ended = true
		if frames then
			frames:Disconnect()
			frames = nil
		end
		if skip then
			skip.b:Destroy()
		end
		draw(at.stop)
		for _, group in ipairs({ dust, lamps, sparks, { seam, burst, flash } }) do
			for _, o in pairs(group) do
				o:Destroy()
			end
		end
		calm = true -- (they are gone: nothing moves any more)
		tell()
		local anyWaits = false
		for _, r in ipairs(list) do
			if r.waits then
				anyWaits = true
			end
		end
		local bw = v.bw * 1.9
		local y = H - v.p * 1.5 - v.bh
		local ok = K.button(page, W - v.p - bw, y, bw, v.bh, v, "gold", S.get("crate.ok"), "", function()
			done(false)
		end)
		Pack.hop(ok.b)
		if anyWaits then
			local map = K.button(page, W - v.p - bw * 2 - v.g, y, bw, v.bh, v, "dark", S.get("plates.waypoint"), "", function()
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
	layer.Destroying:Connect(function()
		open = false
		if frames then
			frames:Disconnect()
			frames = nil
		end
	end)

	task.spawn(function()
		task.wait()
		if not open then
			return
		end
		local m = K.carModel(car.id)
		if not m then
			ready = true
			return
		end
		if not open then
			m:Destroy()
			return
		end
		model = m
		tall, long, broad = m:GetAttribute("Height") or 4, m:GetAttribute("Length") or 14, m:GetAttribute("Width") or 6
		m.Parent = view
		if ended then
			draw(at.stop) -- (the car came after SKIP)
		else
			placeCar("away")
		end
		pcall(function()
			ContentProvider:PreloadAsync({ m })
		end)
		ready = true
	end)

	if calm then
		-- the last picture, out of the dark
		Audio.ui(note)
		finish()
		local wash = new("Frame", { BackgroundColor3 = K.INK, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = layer })
		tween(wash, 0.5, { BackgroundTransparency = 1 })
		task.delay(0.55, function()
			wash:Destroy()
		end)
		return
	end
	skip = K.button(page, W - v.p - v.bw * 1.4, v.p, v.bw * 1.4, v.bh, v, "dark", S.get("crate.skip"), "", jump)
	local t, waited = 0, 0
	draw(0)
	frames = RunService.RenderStepped:Connect(function(dt)
		-- (a slow frame makes the scene slower, it never jumps over a moment)
		dt = math.min(dt, 0.1)
		if not ready and t + dt >= at.swing and waited < WAIT then
			waited = waited + dt -- the car is still loading: the dark lasts a little longer
			return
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
		end
	end)
end

return CrateOpening
