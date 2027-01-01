--[[
	BaseClient (client, 1 Jan 2027): the criminal base on this player's screen (server/CriminalBase.lua decides, numbers: shared/BaseData.lua).
	  * the two roller doors: the leaf rolls up here, on every player's own machine (the server only says open or shut)
	  * the board: which robberies are open now, readable from the car; a tap on a line sets the way there
	  * his own trophies on the wall: dark until the first bag of that kind came home, then bronze, silver, gold
	  * the words when he is hidden, when he was seen, when police stand outside
	Nothing runs while the building is not there (it streams in).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local B = require(Shared:WaitForChild("BaseData"))
local CD = require(Shared:WaitForChild("CrimeData"))
local Strings = require(Shared:WaitForChild("Strings"))
local Who = require(Shared:WaitForChild("Who"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local RobClient = require(script.Parent:WaitForChild("RobClient"))

local BaseClient = {}

local player = Players.LocalPlayer
local Theme = Config.Theme
local GREEN, GREY = Pack.MONEY, Color3.fromRGB(196, 200, 206)

local function here(): Vector3?
	local foot = Who.foot(player)
	local root = foot or Driving.getRoot()
	return root and root.Position
end

---------------------------------------------------------------------
-- The doors
---------------------------------------------------------------------
type Leaf = { part: BasePart, wall: BasePart?, up: number, top: CFrame, size: Vector3 }
local leaves: { [number]: Leaf } = {}

local function pose(l: Leaf)
	local high = math.max(0.7, l.size.Y * (1 - l.up))
	l.part.Size = Vector3.new(l.size.X, high, l.size.Z)
	l.part.CFrame = l.top * CFrame.new(0, -high / 2, 0)
end

-- (the same question as server/CriminalBase.mayOpen: his own wheels don't wait for the answer to come back)
local function mine(i: number, pos: Vector3?): boolean
	if not pos or player:GetAttribute("Officer") or player:GetAttribute("Lockup") then
		return false
	end
	if not (player:GetAttribute("Criminal") or player:GetAttribute("Loot")) then
		return false
	end
	local x, y, z = B.to(pos)
	return math.abs(x - B.Doors[i]) < B.Door.Half and y > -4 and y < B.Top and z > B.Door.Z and z < B.Door.Z + B.Door.Out
end

local function moveDoors(m: Instance, dt: number)
	for i in B.Doors do
		local part = m:FindFirstChild("DoorLeaf" .. i) :: BasePart?
		local l = leaves[i]
		if not part then
			leaves[i] = nil
			continue
		end
		local open = workspace:GetAttribute("BaseDoor" .. i) == true
		if not l or l.part ~= part then
			l = { part = part, wall = m:FindFirstChild("DoorWall" .. i) :: BasePart?, up = if open then 1 else 0, top = part.CFrame * CFrame.new(0, part.Size.Y / 2, 0), size = part.Size }
			leaves[i] = l
			pose(l)
		end
		local goal = if open then 1 else 0
		if l.up ~= goal then
			l.up = if open then math.min(1, l.up + dt / B.Door.Up) else math.max(0, l.up - dt / B.Door.Down)
			pose(l)
		end
	end
end

---------------------------------------------------------------------
-- The board
---------------------------------------------------------------------
type Row = { name: any, state: any, button: any, go: (() -> ())? }
local rows: { Row } = {}
local board: any = nil

local function clock(left: number): string
	local s = math.max(0, math.ceil(left))
	return string.format("%d:%02d", s // 60, s % 60)
end

local function surface(name: string, part: BasePart, w: number, h: number, far: number): any
	return Pack.new("SurfaceGui", { Name = name, Adornee = part, Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(w, h), LightInfluence = 0, Brightness = 1.4, MaxDistance = far, ResetOnSpawn = false, Parent = player.PlayerGui })
end

local function buildBoard(part: BasePart)
	board = surface("BaseBoard", part, 900, 450, 130)
	Pack.text(Strings.tr("OPEN NOW"), 54, 3, { Name = "Title", Position = UDim2.fromOffset(34, 14), Size = UDim2.fromOffset(832, 66), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Pack.WHITE, Parent = board })
	table.clear(rows)
	local n = #CD.Places + 2 -- (and the truck, the ATMs)
	local h = 350 / n
	for i = 1, n do
		local b = Pack.new("TextButton", { Name = "Row" .. i, BackgroundTransparency = 1, Text = "", Position = UDim2.fromOffset(34, 88 + (i - 1) * h), Size = UDim2.fromOffset(832, h - 4), Parent = board })
		local name = Pack.text("", 42, 3, { Size = UDim2.new(0.62, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Pack.WHITE, Parent = b })
		local state = Pack.text("", 42, 3, { Position = UDim2.fromScale(0.62, 0), Size = UDim2.fromScale(0.38, 1), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = GREEN, Parent = b })
		local row: Row = { name = name, state = state, button = b }
		rows[i] = row
		b.Activated:Connect(function()
			if row.go then
				Audio.ui("Confirm")
				row.go()
			else
				Audio.ui("Error")
			end
		end)
	end
end

local function fill(i: number, name: string, left: number?, words: string, go: (() -> ())?)
	local r = rows[i]
	r.name.Text = Strings.tr(name)
	r.state.Text = if left then clock(left) else Strings.tr(words)
	r.state.TextColor3 = if left then GREY else GREEN
	r.name.TextTransparency = if left then 0.35 else 0
	r.go = go
end

local function pin(p: any): () -> ()
	return function()
		RobClient.goTo(p.pos, "Rob_" .. p.id)
		UI.toast("The arrow shows the way", Theme.Money)
	end
end

local function readBoard(pos: Vector3)
	local now = workspace:GetServerTimeNow()
	for i, p in CD.Places do
		local at = workspace:GetAttribute("Rob_" .. p.id)
		local shut = type(at) == "number" and at > now
		fill(i, p.name, if shut then (at :: number) - now else nil, "OPEN", if shut then nil else pin(p))
	end
	-- the truck drives: no pin, the map shows it
	local out, nextAt = workspace:GetAttribute("TruckStart"), workspace:GetAttribute("TruckNext")
	fill(#CD.Places + 1, "Cash truck", if out == nil and type(nextAt) == "number" then nextAt - now else nil, "ON THE ROAD", nil)
	local best, bestD, open, first = nil, math.huge, 0, math.huge
	for _, a in CD.Atms do
		local at = workspace:GetAttribute("Rob_" .. a.id)
		if type(at) == "number" and at > now then
			first = math.min(first, at)
		else
			open += 1
			local d = Vector3.new(a.pos.X - pos.X, 0, a.pos.Z - pos.Z).Magnitude
			if d < bestD then
				best, bestD = a, d
			end
		end
	end
	fill(#CD.Places + 2, "ATMs", if best then nil else first - now, open .. " / " .. #CD.Atms, if best then pin(best) else nil)
end

---------------------------------------------------------------------
-- His trophies
---------------------------------------------------------------------
local shelf: any = nil
local counts: { [string]: any } = {}

local function bags(): { [string]: number }
	local t = {}
	for kind, n in string.gmatch((player:GetAttribute("BaseBags") :: string?) or "", "(%a+)=(%d+)") do
		t[kind] = tonumber(n)
	end
	return t
end

local function showTrophies(m: Instance)
	local t = bags()
	for _, kind in B.Kinds do
		local n = t[kind] or 0
		local rank = B.rank(n)
		local color = if rank > 0 then B.Ranks[rank].color else B.Bare
		local part = m:FindFirstChild("Trophy_" .. kind) :: BasePart?
		if part and part.Color ~= color then
			part.Color = color
		end
		local label = counts[kind]
		if label then
			local goal = B.Ranks[math.min(rank + 1, #B.Ranks)].at
			label.Text = if rank >= #B.Ranks then tostring(n) else n .. " / " .. goal
			label.TextColor3 = if rank > 0 then color else GREY
		end
	end
end

local function buildShelf(part: BasePart)
	shelf = surface("BaseShelf", part, 1100, 60, 90)
	for i, kind in B.Kinds do
		counts[kind] = Pack.text("", 46, 3, { Name = kind, Position = UDim2.fromScale((i - 1) / #B.Kinds, 0), Size = UDim2.fromScale(1 / #B.Kinds, 1), Parent = shelf })
	end
end

---------------------------------------------------------------------
-- What he hears about it
---------------------------------------------------------------------
local function onEvent(m: any)
	if type(m) ~= "table" then
		return
	end
	if m.kind == "trophy" and B.Names[m.id] then
		local rank = B.Ranks[B.rank(tonumber(m.n) or 0)]
		if m.up and rank then
			-- (after the pay card's own sound)
			task.delay(1.2, function()
				SoundPlay.play("BaseTrophy", 1)
				UI.popup(rank.name .. " TROPHY · " .. string.upper(B.Names[m.id]), 0, rank.color)
			end)
		end
	elseif m.kind == "home" then
		Audio.ui("Confirm")
		UI.toast(if m.on then "You start in the hideout from now on" else "You start in the street again", Theme.Money)
	end
end

local function onSafe()
	local safe = player:GetAttribute("BaseSafe")
	if safe == "cool" then
		SoundPlay.play("BaseSafe", 1)
		UI.toast("Hidden: nobody can catch you in here", Theme.Money)
	elseif safe == "wait" then
		UI.toast("They saw you go in: stay hidden a moment", Theme.Warning)
	end
end

function BaseClient.init()
	if not B.On or Config.activeMap() ~= "Yangon" then
		return
	end
	task.spawn(function()
		local remotes = ReplicatedStorage:WaitForChild("Remotes", 60)
		local event = remotes and remotes:WaitForChild("BaseEvent", 60)
		if not event then
			return -- (the building isn't in this map: the server left it out)
		end
		(event :: RemoteEvent).OnClientEvent:Connect(onEvent)
		player:GetAttributeChangedSignal("BaseSafe"):Connect(onSafe)
		local model: Instance? = nil
		local warned = { -math.huge, -math.huge }
		for i, x in B.Doors do
			workspace:GetAttributeChangedSignal("BaseDoor" .. i):Connect(function()
				if model then
					local up = workspace:GetAttribute("BaseDoor" .. i) == true
					local key = if up then "BaseDoorUp" else "BaseDoorDown"
					SoundPlay.play(key, 1, 1, B.from(x, 7, B.Door.Z))
				end
			end)
			workspace:GetAttributeChangedSignal("BaseCop" .. i):Connect(function()
				local pos = here()
				if workspace:GetAttribute("BaseCop" .. i) and pos and B.inside(pos) and not player:GetAttribute("Officer") and os.clock() - warned[i] > 20 then
					warned[i] = os.clock()
					SoundPlay.play("BaseWatch", 1)
					UI.toast(if i == 1 then "Police outside the first door" else "Police outside the second door", Theme.Danger)
				end
			end)
		end
		RunService.Heartbeat:Connect(function(dt)
			if model then
				moveDoors(model, dt)
			end
		end)
		local tick = 0
		while true do
			task.wait(0.1)
			tick += 1
			if tick % 5 == 1 or (model and not model.Parent) then
				local root: any = Config.mapRoot()
				local marks = root and root:FindFirstChild("Landmarks")
				local now = marks and marks:FindFirstChild("CriminalBase")
				if now ~= model then
					model = now
					table.clear(leaves)
					for _, g in { board, shelf } do
						g:Destroy()
					end
					board, shelf = nil, nil
					table.clear(counts)
				end
			end
			local m, pos = model, here()
			if not m then
				continue
			end
			for i in B.Doors do
				local wall = m:FindFirstChild("DoorWall" .. i) :: BasePart?
				if wall then
					local solid = not (workspace:GetAttribute("BaseDoor" .. i) == true or mine(i, pos))
					if wall.CanCollide ~= solid then
						wall.CanCollide = solid
					end
				end
			end
			if tick % 5 ~= 0 then
				continue
			end
			local seen = (workspace.CurrentCamera.CFrame.Position - B.At).Magnitude < 180
			local part, edge = m:FindFirstChild("Board") :: BasePart?, m:FindFirstChild("ShelfText") :: BasePart?
			if seen and part and not board then
				buildBoard(part)
			end
			if seen and edge and not shelf then
				buildShelf(edge)
			end
			if seen and board then
				readBoard(pos or B.At)
			end
			if seen then
				showTrophies(m)
			end
			local spot = m:FindFirstChild("HomeSpot")
			local prompt = spot and spot:FindFirstChild("BaseHome") :: any
			if prompt then
				local on = not player:GetAttribute("Officer")
				if prompt.Enabled ~= on then
					prompt.Enabled = on
				end
				local words = if player:GetAttribute("BaseHome") then "Start in the street again" else "Start here from now on"
				if prompt:GetAttribute("Says") ~= words then
					prompt:SetAttribute("Says", words)
					prompt.ActionText = words
				end
			end
		end
	end)
end

return BaseClient
