--[[
	HouseClient - the island houses (see server/Houses.lua)
	  * prompts for this player: "Buy" / "Move in" on free plots, owner-only prompts on your house
	  * the cars in the gallery bays: skinned when you come close
	  * the garage setup panel: pick the car that stands in each bay
	  * "Drive" on a bay car: the car spawns on the driveway and you drive off
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Cars = require(Shared:WaitForChild("Cars"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local CarSkin = require(script.Parent:WaitForChild("CarSkin"))

local HouseClient = {}

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local Theme = Config.Theme
local COLORS = { money = Theme.Money, accent = Theme.Text, warning = Theme.Warning, danger = Theme.Danger }

local houses: { [string]: Instance } = {} -- plot id -> house model
local call: RemoteFunction? = nil

---------------------------------------------------------------------
-- Prompts worded and shown for this player
---------------------------------------------------------------------
local function ownedKinds(): { [string]: boolean }
	local set = {}
	local raw = player:GetAttribute("Houses")
	if type(raw) == "string" then
		for id in raw:gmatch("[^,]+") do
			set[id] = true
		end
	end
	return set
end

-- (2026-11-04) is this player a roommate in that house (the server's Roommates attribute)
local function isMate(house: Instance): boolean
	local raw = house:GetAttribute("Roommates")
	if type(raw) == "string" then
		for id in raw:gmatch("%d+") do
			if tonumber(id) == player.UserId then
				return true
			end
		end
	end
	return false
end

local function word(p: Instance)
	if not p:IsA("ProximityPrompt") then
		return
	end
	local plotId = p:GetAttribute("Plot")
	local house = if type(plotId) == "string" then houses[plotId] else nil
	if not house then
		return
	end
	local owner = house:GetAttribute("Owner")
	if p:HasTag("HouseBuy") then
		local kind = house:GetAttribute("Kind")
		p.Enabled = owner == nil
		local moving = type(kind) == "string" and ownedKinds()[kind] == true
		p.ActionText = if moving then "Move in" else "Buy"
		p.HoldDuration = if moving then 0.4 else 1.5
	elseif p:HasTag("HouseOwner") then
		-- (the mailbox's house menu is for roommates too)
		p.Enabled = owner == player.UserId or (p.Name == "HouseMenu" and isMate(house))
	elseif p:HasTag("HouseVisitor") then
		-- the doorbell: for everyone but the owner and roommates
		p.Enabled = owner ~= player.UserId and not isMate(house)
	end
end

local function rewordAll()
	for _, tag in { "HouseBuy", "HouseOwner", "HouseVisitor" } do
		for _, p in CollectionService:GetTagged(tag) do
			word(p)
		end
	end
end

local function addHouse(model: Instance)
	local id = model:GetAttribute("Plot")
	if type(id) ~= "string" then
		return
	end
	houses[id] = model
	model:GetAttributeChangedSignal("Owner"):Connect(rewordAll)
	model:GetAttributeChangedSignal("Roommates"):Connect(rewordAll)
	task.defer(rewordAll)
end

---------------------------------------------------------------------
-- The garage setup panel
---------------------------------------------------------------------
local gui: ScreenGui? = nil

local function closePanel()
	if gui then
		gui:Destroy()
		gui = nil
	end
end

-- (24 Dec) everything in the window is drawn by PackKit
local function label(parent: Instance, text: string, size: number, color: Color3): any
	local l = Pack.text(text, size, 0, { TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left, Parent = parent })
	Pack.fitLine(l, function()
		return Pack.textSize(size)
	end, 9)
	return l
end

local function carName(id: string): string
	local spec = Cars.ById[id]
	return if spec then spec.Name else id
end

local function openPanel(plotId: string)
	local remote = call
	if not remote then
		return
	end
	local ok, state = pcall(function()
		return remote:InvokeServer("garage", plotId)
	end)
	if not ok or type(state) ~= "table" or not state.ok then
		UI.toast("Only the owner can set up this garage", Theme.Warning)
		return
	end
	closePanel()
	local bays: { string } = state.bays
	local owned: { string } = state.owned
	table.sort(owned, function(a, b)
		return Cars.get(a).Price > Cars.get(b).Price
	end)
	local selected = 1

	local screen = Instance.new("ScreenGui")
	screen.Name = "HouseGarage"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = 20
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui = screen

	-- (24 Dec) the menu's window round the same two lists
	local panel = Pack.sheet(screen, "GARAGE", "Pick a bay, then the car that stands in it", 800, if UI.isTouch then 390 else 460, 72, closePanel, { Accent = "green", Icon = "garage" }).card

	local function column(x: number, w: number): ScrollingFrame
		local f = Instance.new("ScrollingFrame")
		f.Position = UDim2.new(x, if x == 0 then 16 else 8, 0, 72)
		f.Size = UDim2.new(w, -24, 1, -88)
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.ScrollBarThickness = 5
		f.ScrollBarImageColor3 = Pack.SCROLL
		f.AutomaticCanvasSize = Enum.AutomaticSize.Y
		f.CanvasSize = UDim2.new()
		f.Parent = panel
		local list = Instance.new("UIListLayout")
		list.Padding = UDim.new(0, 6)
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Parent = f
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 8)
		pad.PaddingBottom = UDim.new(0, 8)
		pad.PaddingLeft = UDim.new(0, 8)
		pad.PaddingRight = UDim.new(0, 12)
		pad.Parent = f
		return f
	end
	local left = column(0, 0.45)
	local right = column(0.45, 0.55)

	local bayButtons: { any } = {}
	local carButtons: { [string]: any } = {} -- [car id, "" = none] = its row
	-- a row of the kit: a car's name and its class (as in MY CARS); picked = a white line and a soft glow (PackKit.skin
	-- shows both while the line is a strong colour). tag = the bay's number
	local function row(parent: Instance, order: number, tag: string?): any
		local b = Pack.new("TextButton", { Text = "", LayoutOrder = order, Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = Theme.PanelLight, Parent = parent })
		Pack.new("UIStroke", { Name = "Line", Color = Theme.Stroke, Parent = b })
		Pack.skin(b)
		b.Activated:Connect(Audio.click)
		if tag then
			local h = label(b, tag, 15, Color3.fromRGB(196, 201, 207))
			h.Position = UDim2.fromOffset(13, 0)
			h.Size = UDim2.new(0, 26, 1, 0)
		end
		local t = label(b, "", 15.5, Pack.WHITE)
		t.Name = "Text"
		t.Position = UDim2.fromOffset(if tag then 44 else 14, 0)
		t.Size = UDim2.new(1, if tag then -122 else -92, 1, 0)
		return b
	end
	local function fill(b: any, id: string, none: string)
		if b:GetAttribute("Car") == id then
			return
		end
		b:SetAttribute("Car", id)
		local t = b:FindFirstChild("Text") :: TextLabel
		t.Text = if id ~= "" then carName(id) else none
		t.TextColor3 = if id ~= "" then Pack.WHITE else Color3.fromRGB(196, 201, 207)
		local old = b:FindFirstChild("ClassBadge")
		if old then
			old:Destroy()
		end
		if Cars.ById[id] then
			local info = UI.carInfo and UI.carInfo(id)
			UI.classBadgeFor(id, info and info.parts, { Height = 21, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), ZIndex = 3, Parent = b })
		end
	end

	local function paint()
		for k, b in bayButtons do
			fill(b, bays[k], "Empty")
			b.Line.Color = if k == selected then Pack.PICKED else Theme.Stroke
		end
		-- (and the car that stands in the picked bay)
		for id, b in carButtons do
			b.Line.Color = if id == bays[selected] then Pack.PICKED else Theme.Stroke
		end
	end

	-- (the garage's bays first, then the driveway's spots under a line of their own)
	local inside = if type(state.garage) == "number" then state.garage else #bays
	for k = 1, #bays do
		if k == inside + 1 then
			local h = label(left, "DRIVEWAY", 13.5, Color3.fromRGB(196, 201, 207))
			h.LayoutOrder = k * 2 - 1
			h.Size = UDim2.new(1, 0, 0, 22)
		end
		local b = row(left, k * 2, tostring(if k > inside then k - inside else k))
		bayButtons[k] = b
		b.Activated:Connect(function()
			selected = k
			paint()
		end)
	end

	local busy = false
	local function assign(carId: string)
		if busy then
			return
		end
		busy = true
		local okSet, result = pcall(function()
			return remote:InvokeServer("setBay", { plot = plotId, bay = selected, car = carId })
		end)
		busy = false
		if okSet and type(result) == "table" and result.ok and type(result.bays) == "table" then
			bays = result.bays
			if selected < #bays then
				selected += 1
			end
			paint()
		else
			UI.toast(if okSet and type(result) == "table" and result.message then tostring(result.message) else "Could not change the bay", Theme.Danger)
		end
	end

	local function carRow(id: string, order: number)
		local b = row(right, order)
		fill(b, id, "Empty bay")
		carButtons[id] = b
		b.Activated:Connect(function()
			assign(id)
		end)
	end
	carRow("", 0)
	for k, id in owned do
		carRow(id, k)
	end
	paint()
	screen.Parent = player:WaitForChild("PlayerGui")
end

---------------------------------------------------------------------
-- Start
---------------------------------------------------------------------
-- onDrive: Main's own "drive this car" (spawns the car and attaches the controls)
function HouseClient.init(onDrive: (string) -> ())
	for _, m in CollectionService:GetTagged("IslandHouse") do
		addHouse(m)
	end
	CollectionService:GetInstanceAddedSignal("IslandHouse"):Connect(addHouse)
	for _, tag in { "HouseBuy", "HouseOwner", "HouseVisitor" } do
		CollectionService:GetInstanceAddedSignal(tag):Connect(word)
	end
	player:GetAttributeChangedSignal("Houses"):Connect(rewordAll)
	task.defer(rewordAll)

	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	call = remotes:WaitForChild("HouseCall", 60) :: RemoteFunction?
	local fx = remotes:WaitForChild("HouseFx", 60) :: RemoteEvent?
	if fx then
		fx.OnClientEvent:Connect(function(info)
			if type(info) ~= "table" then
				return
			end
			if info.kind == "toast" then
				UI.toast(tostring(info.text), COLORS[info.color] or Theme.Text)
			elseif info.kind == "bought" then
				UI.toast(tostring(info.text), Theme.Money)
				UI.popup("HOUSE BOUGHT", tonumber(info.amount) or 0, Theme.Money)
			elseif info.kind == "garage" and type(info.plot) == "string" then
				openPanel(info.plot)
			elseif info.kind == "drive" and type(info.id) == "string" then
				closePanel()
				onDrive(info.id)
			end
		end)
	end

	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and gui and input.KeyCode == Enum.KeyCode.Escape then
			closePanel()
		end
	end)

	-- the cars in the bays: the smooth body when you come close
	local skinned: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
	local acc = 0
	RunService.Heartbeat:Connect(function(dt: number)
		acc += dt
		if acc < 0.5 then
			return
		end
		acc = 0
		local camPos = camera.CFrame.Position
		for _, car in CollectionService:GetTagged("HouseShowcase") do
			if car:IsA("Model") and car.Parent and not skinned[car] and (car:GetPivot().Position - camPos).Magnitude < 420 then
				skinned[car] = true
				task.spawn(function()
					local okSkin, err = pcall(CarSkin.apply, car, false)
					if not okSkin then
						warn("[CityLegends] house car skin failed:", err)
					end
				end)
			end
		end
	end)
end

return HouseClient
