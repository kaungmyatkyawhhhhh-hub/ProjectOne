--[[
	PlayerDots (client, 27 Dec 2026; owner: "make it so that u can see players on map"): the other players on the round map
	(client/Minimap) and on the menu's big map (MainMenu's MAP page). Where they are comes from server/PlayerDots; somebody
	close by is drawn where his car or body really is. Off switch: Config.PlayerDots.On.
	  * the sign and its colour are the side: blue shield = police, red star = wanted, orange lock = in prison, white = the
	    others. A friend has a thin gold edge. The signs are the kit's own (LOOK)
	  * the round map's rim holds the police while you are wanted, and the wanted while you are police; the others leave it
	  * the big map: a small arrow shows where he looks. Point at a dot (phone: tap it) for name, side and car; a tap on it
	    also gives FOLLOW: the pin and the big arrow go with him until you are there, take another pin or he leaves
	  * a dot glides from one message to the next. The dots are made once and used again; nothing runs while no map shows
	Minimap calls Minimap.dots every frame it shows and Minimap.onWhole when a whole map is drawn.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Cars = require(Shared:WaitForChild("Cars"))
local DotData = require(Shared:WaitForChild("DotData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Activities = require(script.Parent:WaitForChild("Activities"))
local Minimap = require(script.Parent:WaitForChild("Minimap"))

local PlayerDots = {}
local player = Players.LocalPlayer

local rgb = Color3.fromRGB
-- side -> the kit's sign, its colour, its word
local LOOK: { [number]: { icon: string, color: Color3, word: string } } = {
	[DotData.POLICE] = { icon = "shield", color = rgb(84, 150, 255), word = "Police" },
	[DotData.WANTED] = { icon = "star", color = rgb(255, 72, 64), word = "Criminal" },
	[DotData.PRISON] = { icon = "lock", color = rgb(255, 150, 50), word = "Prisoner" },
	[DotData.FREE] = { icon = "player", color = Pack.WHITE, word = "Civilian" },
}
local ORDER = { DotData.POLICE, DotData.WANTED, DotData.PRISON, DotData.FREE }
local FRIEND, EDGE = rgb(255, 204, 60), 1.28 -- (the gold edge: the same sign, this much bigger, behind it)

local JUMP = 600 -- studs in one message: a fast travel, no gliding
local NEAR = 600 -- studs from the camera: his real car or body
local TRUST = 300 -- ...unless it is this far from what the server says
local FOLLOW_STEP = 8 -- studs before the pin moves on

local function q(pc: number, phone: number): number
	return if UI.isTouch then phone else pc
end

type Mark = { box: Frame, sign: any, edge: any, arrow: any?, size: number, key: string, x: number, y: number, h: number, on: boolean }
type Dot = {
	p: Player,
	x: number, -- the last message
	z: number,
	h: number,
	fx: number, -- where he was shown when it came
	fz: number,
	t0: number,
	every: number,
	sx: number, -- where he is shown now
	sz: number,
	sh: number,
	seen: number,
	side: number,
	stars: number,
	foot: boolean,
	inside: boolean,
	gone: boolean,
	friend: boolean,
	root: BasePart?,
	round: Mark?,
	big: Mark?,
}
local dots: { [Player]: Dot } = {}
local count = 0
local bySlot: { [number]: Player } = {}
local lastNumber, lastAt = -1, 0
local call: RemoteEvent
local cop, hunted = false, false

---------------------------------------------------------------------
-- What the server says
---------------------------------------------------------------------
local function ownerOf(slot: number): Player?
	local p = bySlot[slot]
	if p and p.Parent and p:GetAttribute("Dot") == slot then
		return p
	end
	bySlot[slot] = nil
	for _, other in Players:GetPlayers() do
		if other:GetAttribute("Dot") == slot then
			bySlot[slot] = other
			return other
		end
	end
	return nil
end

local function rootOf(d: Dot): BasePart?
	if d.foot then
		local character = d.p.Character
		return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	end
	local cars = workspace:FindFirstChild("PlayerCars")
	local car = cars and cars:FindFirstChild(d.p.Name)
	return if car and car:IsA("Model") then car.PrimaryPart else nil
end

local function heard(slot: number, x: number, z: number, h: number, side: number, stars: number, foot: boolean, inside: boolean, gone: boolean)
	local p = ownerOf(slot)
	if not p or p == player then
		return
	end
	local now = os.clock()
	local d = dots[p]
	if not d then
		if count >= DotData.MAX then
			return
		end
		count += 1
		local new: Dot = {
			p = p, x = x, z = z, h = h, fx = x, fz = z, t0 = now, every = 1, sx = x, sz = z, sh = DotData.degrees(h), seen = now,
			side = side, stars = stars, foot = foot, inside = inside, gone = gone, friend = false, root = nil, round = nil, big = nil,
		}
		d = new
		dots[p] = d
		task.spawn(function()
			local ok, yes = pcall(player.IsFriendsWithAsync, player, p.UserId)
			new.friend = ok and yes == true
		end)
	elseif math.abs(x - d.x) + math.abs(z - d.z) > JUMP or d.gone then
		d.fx, d.fz, d.sx, d.sz = x, z, x, z
	elseif x ~= d.x or z ~= d.z then
		-- (a little longer than the wait for the next one: he never stops in between)
		d.fx, d.fz = d.sx, d.sz
		d.every = math.clamp(now - d.t0, 0.4, 1.1) * 1.1
		d.t0 = now
	end
	d.x, d.z, d.h, d.side, d.stars, d.foot, d.inside, d.gone = x, z, h, side, stars, foot, inside, gone
	d.root = if inside then nil else rootOf(d)
end

---------------------------------------------------------------------
-- Following somebody
---------------------------------------------------------------------
local followed: Player? = nil
local pin: Vector3? = nil

local function unfollow(keepPin: boolean?)
	if pin then
		if Activities.guideTo == pin then
			Activities.guideTo = nil
		end
		if Minimap.getWaypoint() == pin and not keepPin then
			Minimap.setWaypoint(nil)
		end
	end
	followed, pin = nil, nil
end

local function movePin(d: Dot)
	local to = Vector3.new(d.x, 0, d.z)
	local free = Activities.guideTo == nil or Activities.guideTo == pin
	pin = to
	Minimap.setWaypoint(to, true)
	if free and not Activities.getTarget() then -- (a delivery or a race has the arrow for itself)
		Activities.guideTo = to
	end
end

local function follow(d: Dot)
	unfollow()
	followed = d.p
	movePin(d)
end

-- after every message
local function stepFollow()
	if not followed then
		return
	end
	local d = dots[followed]
	if Minimap.getWaypoint() ~= pin then
		unfollow(true) -- (he is there, or took another pin)
	elseif not d or d.gone then
		unfollow()
	elseif pin and math.abs(pin.X - d.x) + math.abs(pin.Z - d.z) > FOLLOW_STEP then
		movePin(d)
	end
end

local function onDots(b: buffer)
	local number, now = DotData.number(b), os.clock()
	if now - lastAt < 5 and (number - lastNumber) % 256 > 128 then
		return -- (an older one that came late)
	end
	lastNumber, lastAt = number, now
	DotData.unpack(b, heard)
	stepFollow()
end

---------------------------------------------------------------------
-- The dots
---------------------------------------------------------------------
-- where he is shown at `now`
local function glide(d: Dot, now: number)
	local dt = now - d.seen
	if dt <= 0 then
		return
	end
	d.seen = now
	local k = math.min((now - d.t0) / d.every, 1)
	local x, z = d.fx + (d.x - d.fx) * k, d.fz + (d.z - d.fz) * k
	local root = d.root
	if root and root.Parent then
		local at, eye = root.Position, workspace.CurrentCamera.CFrame.Position
		if math.abs(at.X - eye.X) + math.abs(at.Z - eye.Z) < NEAR and math.abs(at.X - d.x) + math.abs(at.Z - d.z) < TRUST then
			x, z = at.X, at.Z
		end
	end
	local soft = math.min(dt * 10, 1)
	d.sx += (x - d.sx) * soft
	d.sz += (z - d.sz) * soft
	d.sh += ((DotData.degrees(d.h) - d.sh + 180) % 360 - 180) * soft
end

local function newMark(parent: Instance, size: number, z: number, arrow: boolean): Mark
	local middle, half = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	local box = Pack.new("Frame", { Name = "Dot", BackgroundTransparency = 1, AnchorPoint = middle, Size = UDim2.fromOffset(size, size), Visible = false, ZIndex = z, Parent = parent })
	return {
		box = box,
		-- (the same sign, bigger, behind it: a gold edge in the sign's own shape)
		edge = Pack.icon("player", size * EDGE, { Name = "Friend", ImageColor3 = FRIEND, AnchorPoint = middle, Position = half, Visible = false, ZIndex = z, Parent = box }),
		arrow = if arrow then Pack.icon("up", size * 0.78, { Name = "Heading", AnchorPoint = middle, ZIndex = z, Parent = box }) else nil,
		sign = Pack.icon("player", size, { Name = "Sign", AnchorPoint = middle, Position = half, ZIndex = z + 1, Parent = box }),
		size = size, key = "", x = 0, y = 0, h = -1000, on = false,
	}
end

local function paint(m: Mark, d: Dot)
	local key = d.side .. (if d.friend then "f" else "")
	if m.key == key then
		return
	end
	m.key = key
	local l = LOOK[d.side]
	Pack.setIcon(m.sign, l.icon)
	Pack.setIcon(m.edge, l.icon)
	m.sign.ImageColor3 = l.color
	m.edge.Visible = d.friend
	if m.arrow then
		m.arrow.ImageColor3 = l.color
	end
end

-- marks of players who left: `left` until they are hidden, then `spare` for the next player
local left: { Mark }, spare: { Mark }, spareBig: { Mark } = {}, {}, {}

---------------------------------------------------------------------
-- The round map (Minimap's frame)
---------------------------------------------------------------------
local function roundFrame(layer: Frame, place: (GuiObject, Vector3, boolean) -> (), hide: (GuiObject) -> ())
	for i = #left, 1, -1 do
		hide(left[i].box)
		table.insert(spare, table.remove(left) :: Mark)
	end
	if count == 0 then
		return
	end
	local now = os.clock()
	for _, d in dots do
		local m = d.round
		if d.gone then
			if m then
				hide(m.box)
			end
			continue
		end
		glide(d, now)
		if not m then
			m = table.remove(spare) or newMark(layer, q(15, 11), 25, false)
			d.round = m
		end
		paint(m :: Mark, d)
		place((m :: Mark).box, Vector3.new(d.sx, 0, d.sz), hunted and d.side == DotData.POLICE or cop and d.side == DotData.WANTED)
	end
end

---------------------------------------------------------------------
-- The big map
---------------------------------------------------------------------
-- the card at a dot: name, side and car; with `full` the FOLLOW button too
local function newCard(pane: Frame): any
	local w, pad = q(290, 176), q(14, 8)
	local nameH, lineH, goH = q(32, 18), q(26, 15), q(54, 44)
	local card = Pack.piece("tile", nil, { Name = "Who", Active = true, Visible = false, ZIndex = 43, Parent = pane })
	local name = Pack.text("", q(25, 14), q(6, 3.4), { Name = "PlayerName", TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(pad, pad * 0.7), Size = UDim2.fromOffset(w - 2 * pad, nameH), ZIndex = 44, Parent = card })
	local side = Pack.text("", q(20, 12), 0, { Name = "Side", TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(pad, pad * 0.7 + nameH), Size = UDim2.fromOffset(w * 0.4, lineH), ZIndex = 44, Parent = card })
	local car = Pack.text("", q(18, 12), 0, { Name = "Car", TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(w * 0.4, pad * 0.7 + nameH), Size = UDim2.fromOffset(w * 0.6 - pad, lineH), TextColor3 = rgb(200, 206, 214), ZIndex = 44, Parent = card })
	local stars = {}
	for i = 1, 5 do
		stars[i] = Pack.icon("star", q(17, 11), { Name = "Star", ImageColor3 = LOOK[DotData.WANTED].color, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(w - pad - (i - 0.5) * q(20, 12.5), pad * 0.7 + nameH / 2), Visible = false, ZIndex = 44, Parent = card })
	end
	local top = pad * 1.4 + nameH + lineH
	local go, goWord = Pack.button("go", "FOLLOW", q(26, 15), { Name = "Follow", Position = UDim2.fromOffset(pad, top), Size = UDim2.fromOffset(w - 2 * pad, goH), ZIndex = 44, Parent = card })
	return { box = card, name = name, side = side, car = car, stars = stars, go = go, goWord = goWord, w = w, low = top, high = top + goH + pad, key = "" }
end

local function fillCard(c: any, d: Dot, full: boolean)
	local cars = if d.foot then nil else workspace:FindFirstChild("PlayerCars")
	local model = cars and cars:FindFirstChild(d.p.Name)
	local id = model and model:GetAttribute("CarId")
	local spec = if type(id) == "string" then Cars.ById[id] else nil
	local on = followed == d.p
	local key = string.format("%d %d %d %s %s %s", d.p.UserId, d.side, d.stars, tostring(id), tostring(full), tostring(on))
	if c.key == key then
		return
	end
	c.key = key
	c.name.Text = d.p.DisplayName
	c.side.Text = LOOK[d.side].word
	c.side.TextColor3 = LOOK[d.side].color
	c.car.Text = if spec then spec.Name else ""
	for i, s in c.stars do
		s.Visible = i <= d.stars
	end
	c.name.Size = UDim2.fromOffset(c.w - q(28, 16) - (if d.stars > 0 then d.stars * q(20, 12.5) + 4 else 0), q(32, 18))
	c.go.Visible = full
	Pack.paint(c.go, if on then "dark" else "go")
	c.goWord.Text = if on then "STOP" else "FOLLOW"
	c.box.Size = UDim2.fromOffset(c.w, if full then c.high else c.low)
end

-- what the colours mean; made with the first dot, the friends' row with the first friend
local function newLegend(pane: Frame): any
	local row, pad, w = q(29, 17), q(12, 6), q(158, 84)
	local tile = Pack.piece("tile", nil, { Name = "Legend", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -q(16, 8), 1, -q(16, 8)), Size = UDim2.fromOffset(w, #ORDER * row + 2 * pad), ZIndex = 41, Parent = pane })
	local function line(i: number, icon: string, color: Color3, word: string): (any, any)
		local y = pad + (i - 0.5) * row
		local sign = Pack.icon(icon, q(20, 12), { ImageColor3 = color, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(pad + q(12, 7), y), ZIndex = 43, Parent = tile })
		local x = pad + q(32, 18)
		local t = Pack.text(word, q(19, 11.5), 0, { TextXAlignment = Enum.TextXAlignment.Left, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w - x - q(8, 4), row), ZIndex = 43, Parent = tile })
		return sign, t
	end
	for i, side in ORDER do
		line(i, LOOK[side].icon, LOOK[side].color, LOOK[side].word)
	end
	return {
		box = tile,
		friend = function()
			tile.Size = UDim2.fromOffset(w, (#ORDER + 1) * row + 2 * pad)
			local sign = line(#ORDER + 1, "player", Pack.WHITE, "Friend")
			Pack.icon("player", q(20, 12) * EDGE, { ImageColor3 = FRIEND, AnchorPoint = Vector2.new(0.5, 0.5), Position = sign.Position, ZIndex = 42, Parent = tile })
		end,
	}
end

local function openBig(map: Frame)
	local pane = map.Parent
	if map.Name ~= "MapDrawing" or not (pane and pane:IsA("Frame")) then
		return -- (the loading screen's map)
	end
	local zoom = map:FindFirstChildOfClass("UIScale")
	local w, h = pane.Size.X.Offset, pane.Size.Y.Offset
	if not zoom or w <= 0 then
		return
	end
	call:FireServer(true)
	local size = q(26, 17)
	local layer = Pack.new("Frame", { Name = "Players", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 21, Parent = pane })
	local card: any, legend: any = nil, nil
	local friendRow = false
	local picked: Dot? = nil

	local function nearest(at: Vector2, reach: number): Dot?
		local best, bestD = nil :: Dot?, reach * reach
		for _, d in dots do
			local m = d.big
			if m and m.on then
				local dx, dy = m.x - at.X, m.y - at.Y
				local far = dx * dx + dy * dy
				if far < bestD then
					best, bestD = d, far
				end
			end
		end
		return best
	end
	-- a place in screen px -> the pane's own px
	local function inPane(p: Vector2): Vector2
		return (p - pane.AbsolutePosition) * (w / math.max(pane.AbsoluteSize.X, 1))
	end
	local function onCard(at: Vector2): boolean
		if not (card and card.box.Visible) then
			return false
		end
		local p, s = card.box.Position, card.box.Size
		return at.X > p.X.Offset and at.Y > p.Y.Offset and at.X < p.X.Offset + s.X.Offset and at.Y < p.Y.Offset + s.Y.Offset
	end

	-- a tap (not a drag): the dot under it, or none
	local from: Vector2?, far = nil, 0
	Pack.drag(pane, function(p: Vector2, first: boolean)
		if first then
			from, far = p, 0
		elseif from then
			far = math.max(far, (p - from).Magnitude)
		end
	end, function()
		if from and far < 8 and count > 0 then
			local at = inPane(from)
			if not onCard(at) then
				local d = nearest(at, q(20, 26))
				if d and d ~= picked then
					Audio.click()
				end
				picked = d
			end
		end
		from = nil
	end)

	local function place(m: Mark, d: Dot, x: number, y: number)
		if math.abs(m.x - x) >= 0.25 or math.abs(m.y - y) >= 0.25 then
			m.x, m.y = x, y
			m.box.Position = UDim2.fromOffset(x, y)
		end
		if math.abs(m.h - d.sh) >= 2 then
			m.h = d.sh
			local a, r = math.rad(d.sh), size * 0.84
			m.arrow.Position = UDim2.new(0.5, math.sin(a) * r, 0.5, -math.cos(a) * r)
			m.arrow.Rotation = d.sh
		end
	end

	local frame = RunService.RenderStepped:Connect(function()
		local s = zoom.Scale
		if count == 0 or s == 1 then -- (alone, or the page has not placed its map yet)
			if legend then
				legend.box.Visible = false
			end
			if card then
				card.box.Visible = false
			end
			return
		end
		legend = legend or newLegend(pane)
		legend.box.Visible = true
		local now = os.clock()
		local ox, oy = map.Position.X.Offset, map.Position.Y.Offset
		local edge = size * 0.5
		for _, d in dots do
			local m = d.big
			if not m then
				m = table.remove(spareBig) or newMark(layer, size, 21, true)
				d.big = m
			end
			glide(d, now)
			local x, y = d.sx * s + ox, d.sz * s + oy
			local on = not d.gone and x > edge and x < w - edge and y > edge and y < h - edge
			if on ~= m.on then
				m.on = on
				m.box.Visible = on
			end
			if on then
				paint(m, d)
				place(m, d, x, y)
			end
			if d.friend and not friendRow then
				friendRow = true
				legend.friend()
			end
		end
		-- the card: the dot that was tapped, else the one under the cursor
		if picked and dots[picked.p] ~= picked then
			picked = nil
		end
		local who, full = picked, true
		if not who and not UI.isTouch then
			who, full = nearest(inPane(Pack.at(pane, UserInputService:GetMouseLocation())), 20), false
		end
		local m = who and who.big
		if who and m and m.on then
			if not card then
				card = newCard(pane)
				card.go.Activated:Connect(function()
					local d = picked
					if not d then
						return
					end
					if followed == d.p then
						Audio.ui("Tab", 0.85)
						unfollow()
					else
						Audio.ui("Tab", 1.2)
						follow(d)
					end
				end)
			end
			fillCard(card, who, full)
			local cw, ch = card.box.Size.X.Offset, card.box.Size.Y.Offset
			local gap = size * 1.5
			local x = math.clamp(m.x - cw / 2, 4, math.max(4, w - cw - 4))
			local y = if m.y - gap - ch > 4 then m.y - gap - ch else math.min(m.y + gap, h - ch - 4)
			card.box.Position = UDim2.fromOffset(x, y)
			card.box.Visible = true
		elseif card then
			card.box.Visible = false
		end
	end)
	map.Destroying:Once(function()
		frame:Disconnect()
		for _, d in dots do
			d.big = nil
		end
		table.clear(spareBig)
		call:FireServer(false)
	end)
end

---------------------------------------------------------------------
-- Start
---------------------------------------------------------------------
local function sides()
	cop = player:GetAttribute("Officer") ~= nil
	hunted = ((player:GetAttribute("Wanted") :: number?) or 0) > 0
end

function PlayerDots.init()
	if not (Config.PlayerDots and Config.PlayerDots.On) then
		return
	end
	task.spawn(function()
		-- (no remotes = the server has them off: the maps stay as they were)
		local remotes = ReplicatedStorage:WaitForChild("Remotes", 60)
		local event = remotes and remotes:WaitForChild("Dots", 60) :: UnreliableRemoteEvent?
		local open = remotes and remotes:WaitForChild("DotsOpen", 60) :: RemoteEvent?
		if not event or not open then
			return
		end
		call = open
		sides()
		player:GetAttributeChangedSignal("Officer"):Connect(sides)
		player:GetAttributeChangedSignal("Wanted"):Connect(sides)
		Players.PlayerRemoving:Connect(function(p: Player)
			local d = dots[p]
			if not d then
				return
			end
			dots[p] = nil
			count -= 1
			if d.round then
				table.insert(left, d.round)
			end
			local m = d.big
			if m then
				m.on, m.box.Visible = false, false
				table.insert(spareBig, m)
			end
			if followed == p then
				unfollow()
			end
		end)
		event.OnClientEvent:Connect(onDots)
		open.OnClientEvent:Connect(onDots)
		Minimap.dots = roundFrame
		Minimap.onWhole = openBig
		open:FireServer(false) -- (hello)
	end)
end

return PlayerDots
