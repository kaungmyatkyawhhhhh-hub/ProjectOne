--[[
	CrateOpening (client, 24 Dec 2026): what a crate gave. The server has decided and saved it before this starts.
	  * the scene (about 2 s): the container drops in, light in the best rarity's colour shows between the doors, they
	    swing open, the light fills the screen once, and the real car stands there. SKIP goes straight to the car
	  * low-end mode or Reduced Motion: no scene, the result fades in
	  * OPEN 5: the best car big, all five in a list
	One flash in the whole scene, one 3D car, only tweens (no loop runs).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local CrateLogic = require(Shared:WaitForChild("CrateLogic"))
local S = require(Shared:WaitForChild("Strings"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local CrateArt = require(script.Parent:WaitForChild("CrateArt"))
local K = require(script.Parent:WaitForChild("MarketKit"))
local UI = require(script.Parent:WaitForChild("UI"))

local new, tween = UI.kit.new, UI.kit.tween
local CrateOpening = {}

local CENTER = { TextXAlignment = Enum.TextXAlignment.Center }
local function mid(props)
	local out = { TextXAlignment = CENTER.TextXAlignment }
	for k, val in pairs(props) do
		out[k] = val
	end
	return out
end

-- "NEW" or the money back, for one result
local function outcome(r)
	if r.new then
		return S.get("crate.new"), K.GREEN
	end
	return S.get("crate.back", K.money(r.back)), K.GOLD_TEXT
end

local function resultPage(win, page, list, best, done)
	local v, W, H = win.v, win.W, win.H
	local car = list[best]
	local colors = K.RARITY[car.r]
	local many = #list > 1
	local anyWaits = false
	for _, r in ipairs(list) do
		if r.waits then
			anyWaits = true
		end
	end
	local listW = 0
	if many then
		listW = math.floor(W * 0.42)
	end
	local carW = W - listW
	if many then
		carW = carW - v.g
	end
	local buttonsY = H - v.bh - v.g * 0.5
	-- the car
	K.glow(page, colors[1], -W, H * 0.14, W * 3, H * 0.6) -- (over the whole screen: no edges)
	K.rays(page, colors[1], carW / 2, H * 0.52, W * 2.6)
	K.car(page, car.id, 0, v.fn * 2.6 + v.fs, carW, buttonsY - v.fn * 2.6 - v.fs * 3.2)
	K.text(page, string.upper(K.rarityName(car.r)), v.fs * 1.3, 0, v.g * 0.5, carW, v.fs * 1.7, mid({ TextColor3 = colors[2], FontFace = K.HEAVY }))
	K.text(page, Cars.get(car.id).Name, v.fn * 1.5, 0, v.g * 0.5 + v.fs * 1.7, carW, v.fn * 1.9, mid({ FontFace = K.HEAVY }))
	if not many then
		local line, color = S.get("crate.waits"), K.GREEN
		if not car.new then
			line, color = S.get("crate.haveIt", K.money(car.back)), K.GOLD_TEXT
		elseif not car.waits then
			line = S.get("crate.picked", Cars.get(car.id).Name)
		end
		K.text(page, line, v.fs * 1.25, 0, buttonsY - v.fs * 2.1, carW, v.fs * 1.8, mid({ TextColor3 = color }))
	else
		-- all of them
		local x = carW + v.g
		local rowH = (buttonsY - v.g * 2) / #list - v.g * 0.5
		for i, r in ipairs(list) do
			local c = K.RARITY[r.r]
			local y = v.g * 0.5 + (i - 1) * (rowH + v.g * 0.5)
			local f = K.card(page, x, y, listW, rowH, v, i == best)
			new("Frame", { BackgroundColor3 = c[1], BorderSizePixel = 0, Position = UDim2.fromOffset(v.p * 0.7, rowH * 0.18), Size = UDim2.fromOffset(4, rowH * 0.64), Parent = f }, { K.corner(2) })
			local tx = v.p * 0.7 + 4 + v.p * 0.8
			local rightW = listW * 0.32
			K.text(f, Cars.get(r.id).Name, v.fn * 0.76, tx, rowH * 0.1, listW - tx - rightW - v.p, rowH * 0.46, { FontFace = K.HEAVY })
			K.text(f, K.rarityName(r.r), v.fs, tx, rowH * 0.54, listW - tx - rightW - v.p, rowH * 0.36, { TextColor3 = c[2] })
			local says, color = outcome(r)
			K.text(f, says, v.fs * 1.25, listW - rightW - v.p, rowH * 0.2, rightW, rowH * 0.6, { TextColor3 = color, FontFace = K.HEAVY, TextXAlignment = Enum.TextXAlignment.Right })
		end
	end
	-- the buttons: in the middle, off both thumbs
	local bw = v.bw * 2
	if anyWaits then
		K.button(page, W / 2 - bw - v.g / 2, buttonsY, bw, v.bh, v, "dark", S.get("plates.waypoint"), "", function()
			done(true)
		end)
		K.button(page, W / 2 + v.g / 2, buttonsY, bw, v.bh, v, "gold", S.get("crate.ok"), "", function()
			done(false)
		end)
	else
		K.button(page, (W - bw) / 2, buttonsY, bw, v.bh, v, "gold", S.get("crate.ok"), "", function()
			done(false)
		end)
	end
end

--[[ win: MarketKit's window. crate: which one. list: { { id, r, new, back, waits } } (waits: at the airport). shown(): the results are on screen (the
server may forget them). finished(showMap) when the player closes it ]]
function CrateOpening.play(win, crate, list, shown, finished)
	local v, W, H = win.v, win.W, win.H
	local best = 1
	for i, r in ipairs(list) do
		local a, b = CrateLogic.RANK[r.r], CrateLogic.RANK[list[best].r]
		if a > b or (a == b and r.new and not list[best].new) then
			best = i
		end
	end
	local colors = K.RARITY[list[best].r]
	local layer = new("Frame", { Name = "Opening", BackgroundColor3 = K.INK, BackgroundTransparency = 1, BorderSizePixel = 0, Active = true, Position = UDim2.fromOffset(-W, -H), Size = UDim2.fromOffset(W * 3, H * 3), ZIndex = 20, Parent = win.root })
	tween(layer, 0.2, { BackgroundTransparency = 0 })
	local page = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(W, H), Size = UDim2.fromOffset(W, H), Parent = layer })
	local open = true
	local onResult = false

	local function done(showMap)
		if not open then
			return
		end
		open = false
		win.back = nil
		layer:Destroy()
		finished(showMap)
	end
	local function result()
		if onResult or not layer.Parent then
			return
		end
		onResult = true
		page:ClearAllChildren()
		resultPage(win, page, list, best, done)
		Audio.ui("LevelUp")
		shown()
		-- the light that filled the screen goes out over the car
		local wash = new("Frame", { BackgroundColor3 = colors[1], BackgroundTransparency = 0.15, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 9, Parent = layer })
		if K.calm() then
			wash.BackgroundColor3 = K.INK
		end
		tween(wash, 0.5, { BackgroundTransparency = 1 })
		task.delay(0.55, function()
			wash:Destroy()
		end)
	end
	-- Escape: first to the result, then away
	win.back = function()
		if onResult then
			done(false)
		else
			result()
		end
		return true
	end

	if K.calm() then
		result()
		return
	end

	-- the scene
	local cw, ch = H * 0.92, H * 0.62
	local cx, cy = (W - cw) / 2, (H - ch) / 2
	local halo = K.glow(page, colors[1], -W, cy - ch * 0.2, W * 3, ch * 1.4)
	halo.Visible = false
	local box, doors, inside = K.container(page, crate, cx, cy, cw, ch)
	-- inside: light from the back wall, a floor, the dark shape of a car
	local light = new("Frame", { BackgroundColor3 = K.WHITE, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 2, Parent = inside }, {
		new("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, colors[1]:Lerp(K.INK, 0.55)),
				ColorSequenceKeypoint.new(0.28, colors[1]),
				ColorSequenceKeypoint.new(0.5, colors[2]:Lerp(K.WHITE, 0.45)),
				ColorSequenceKeypoint.new(0.72, colors[1]),
				ColorSequenceKeypoint.new(1, colors[1]:Lerp(K.INK, 0.55)),
			}),
		}),
	})
	new("Frame", { BackgroundColor3 = K.INK, BackgroundTransparency = 0.45, BorderSizePixel = 0, Position = UDim2.fromScale(0, 0.8), Size = UDim2.fromScale(1, 0.2), Parent = light })
	if CrateArt.sheet ~= "" then
		K.darkCar(light, cw * 0.14, ch * 0.36, cw * 0.66, ch * 0.48)
	end
	local seam = new("Frame", { BackgroundColor3 = colors[2], BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0, 3, 1, 0), ZIndex = 6, Parent = inside })
	K.button(page, W - v.bw * 1.2, v.g * 0.5, v.bw * 1.2, v.bh, v, "plain", S.get("crate.skip"), "", result)
	box.Position = UDim2.fromOffset(cx, cy - H * 0.5)
	task.spawn(function()
		local function still()
			return layer.Parent ~= nil and not onResult
		end
		tween(box, 0.35, { Position = UDim2.fromOffset(cx, cy) }, Enum.EasingStyle.Bounce)
		Audio.whoosh(0.5, 1)
		task.wait(0.45)
		if not still() then
			return
		end
		tween(seam, 0.7, { BackgroundTransparency = 0, Size = UDim2.new(0, math.max(6, cw * 0.03), 1, 0) }, Enum.EasingStyle.Sine)
		for i = 1, 3 do
			local side = 1
			if i % 2 == 0 then
				side = -1
			end
			tween(box, 0.11, { Position = UDim2.fromOffset(cx + side * i * 1.5, cy) }, Enum.EasingStyle.Sine)
			task.wait(0.12)
			tween(box, 0.11, { Position = UDim2.fromOffset(cx, cy) }, Enum.EasingStyle.Sine)
			task.wait(0.12)
			if not still() then
				return
			end
		end
		-- the doors turn on their outer sides: they get narrow and dark
		seam.Visible = false
		halo.Visible = true
		light.Visible = true
		Audio.whoosh(0.7, 0.8)
		for _, door in ipairs(doors) do
			tween(door, 0.6, { Size = UDim2.fromScale(0.06, 1), BackgroundColor3 = K.hex("#8a8f9c") }, Enum.EasingStyle.Quint)
		end
		task.wait(0.45)
		if not still() then
			return
		end
		local fill = new("Frame", { BackgroundColor3 = colors[1], BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 8, Parent = layer })
		tween(fill, 0.3, { BackgroundTransparency = 0.15 }, Enum.EasingStyle.Sine)
		task.wait(0.32)
		fill:Destroy()
		result()
	end)
end

return CrateOpening
