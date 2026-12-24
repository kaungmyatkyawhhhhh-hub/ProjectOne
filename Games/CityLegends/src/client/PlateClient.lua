--[[
	PlateClient (19 Nov 2026): the NUMBER PLATES screen (server: PlateShop, shared: Plates).
	Opens from the phone car menu (PLATES), Optima Werkz (NUMBER PLATES button) and the Plate
	Office counter (PlateOpen). The menu's window (PackKit.sheet) on the right side, so your car stays in view.
	  * THIS CAR: its plate drawn big, < > to pick another of your cars, ROLL NEW PLATE
	  * PLATE OFFICE: type a number or tap an idea -> price + why -> CLAIM (only at the office;
	    elsewhere a waypoint button)
	  * MY PLATES: every plate you own: PUT ON this car, SELL for half of what you paid
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Plates = require(Shared:WaitForChild("Plates"))
local S = require(Shared:WaitForChild("Strings"))

-- why a plate costs what it does, each reason in the player's language
local function reasons(why: { string }): string
	local out = {}
	for i, w in why do
		out[i] = S.tr(w)
	end
	return table.concat(out, ", ")
end
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))

local PlateClient = {}

local Theme = Config.Theme
local player = Players.LocalPlayer
local gui: ScreenGui? = nil
local busy = false
local bringBack: (() -> ())? = nil -- the screens that were on before this one

local function new(className: string, props: { [string]: any }, parent: Instance?): any
	local o = Instance.new(className)
	for k, v in props do
		(o :: any)[k] = v
	end
	o.Parent = parent
	return o
end

local function money(n: number): string
	return UI.formatCash(n)
end

local function remote(): RemoteFunction?
	local f = ReplicatedStorage:FindFirstChild("Remotes")
	return f and f:FindFirstChild("PlateCall") :: RemoteFunction?
end

local function ask(...): any
	local call = remote()
	if not call then
		return nil
	end
	local ok, r = pcall(call.InvokeServer, call, ...)
	return if ok and type(r) == "table" then r else nil
end

function PlateClient.close()
	if gui then
		gui:Destroy()
		gui = nil
		if bringBack then
			bringBack()
			bringBack = nil
		end
	end
end

function PlateClient.open()
	if (gui and gui.Parent) or busy then
		return
	end
	busy = true
	local state = ask("state")
	busy = false
	if not (state and state.ok) or (gui and gui.Parent) then
		UI.toast(S.get("common.noServerShort"), Theme.Warning)
		return
	end
	bringBack = Pack.alone()
	local screen = new("ScreenGui", { Name = "NumberPlates", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 45, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))
	gui = screen
	-- (24 Dec) the menu's window, on the right: your car stays in view on the left
	local win = Pack.sheet(screen, S.get("plates.title"), "", 430, if UI.isTouch then 370 else 600, 76, PlateClient.close, { Accent = "blue", Icon = "plate" })
	Pack.side(win)
	local panel, sub = win.card, win.sub
	local GREY = Color3.fromRGB(190, 196, 210)
	local LEFT = Enum.TextXAlignment.Left
	local list = new("ScrollingFrame", {
		Position = UDim2.fromOffset(18, 76),
		Size = UDim2.new(1, -36, 1, -90),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = Pack.SCROLL,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, panel)
	new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	local pick = 1 -- index into state.cars
	for i, c in state.cars do
		if c.id == state.current then
			pick = i
		end
	end
	local order = 0
	local function nextOrder(): number
		order += 1
		return order
	end
	-- (24 Dec) everything here is drawn by PackKit
	local function heading(t: string)
		Pack.text(t, 14, 0, { Name = "Heading", TextXAlignment = LEFT, TextColor3 = GREY, Size = UDim2.new(1, -6, 0, 20), LayoutOrder = nextOrder(), Parent = list })
	end
	local function line(t: string, color: Color3?): TextLabel
		return Pack.text(t, 12.5, 0, { Name = "Line", FontFace = Pack.FONT_BOLD, TextWrapped = true, TextXAlignment = LEFT, TextColor3 = color or Pack.WHITE, Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(), Parent = list })
	end
	-- one line that gets smaller instead of being cut
	local function shrink(t: any, size: number): any
		Pack.fitLine(t, function()
			return Pack.textSize(size)
		end, 9)
		return t
	end
	-- style: "green" (pay), "dark", "red" (sell)
	local function button(style: string, t: string, parent: Instance?, size: UDim2?): (any, any)
		local b, word = Pack.button(style, t, 15, { Size = size or UDim2.new(1, -6, 0, 42), LayoutOrder = nextOrder(), Parent = parent or list })
		word.Size = UDim2.new(1, -16, 1, 0)
		word.Position = UDim2.fromOffset(8, 0)
		shrink(word, 15)
		b.Activated:Connect(Audio.click)
		return b, word
	end
	-- a drawn plate in a box of width w (real 2.2 : 1)
	local function plateBox(parent: Instance, text: string, w: number, lo: number?): Frame
		local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(w, math.floor(w / 2.2)), LayoutOrder = lo or nextOrder() }, parent)
		Plates.draw(f, text, "private")
		return f
	end

	local rebuild: () -> ()
	local function apply(r: any, okText: string?)
		if r and r.ok then
			if r.state then
				state = r.state
			end
			if okText then
				UI.toast(okText, Theme.Money)
			end
			if r.state and type(r.state.cash) == "number" then
				UI.setCash(r.state.cash)
			end
			rebuild()
		else
			UI.toast(if r and r.message then r.message else S.get("common.cantNow"), Theme.Warning)
		end
	end

	rebuild = function()
		for _, c in list:GetChildren() do
			if not c:IsA("UIListLayout") then
				c:Destroy()
			end
		end
		order = 0
		sub.Text = if state.office then S.get("plates.atOffice") else S.get("common.youHave", money(state.cash or 0))
		local car = state.cars[pick]
		-- THIS CAR (no car yet: no empty heading)
		if car then
			heading(S.get("plates.thisCar"))
			local row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -6, 0, 40), LayoutOrder = nextOrder() }, list)
			local prev = button("dark", "", row, UDim2.fromOffset(48, 40))
			local nxt = button("dark", "", row, UDim2.fromOffset(48, 40))
			nxt.AnchorPoint = Vector2.new(1, 0)
			nxt.Position = UDim2.fromScale(1, 0)
			Pack.icon("left", 24, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 3, Parent = prev })
			Pack.icon("right", 24, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 3, Parent = nxt })
			shrink(Pack.text(car.name, 16, 0, { Name = "Car", Position = UDim2.fromOffset(54, 0), Size = UDim2.new(1, -108, 1, 0), Parent = row }), 16)
			prev.Activated:Connect(function()
				pick = (pick - 2) % #state.cars + 1
				rebuild()
			end)
			nxt.Activated:Connect(function()
				pick = pick % #state.cars + 1
				rebuild()
			end)
			local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -6, 0, 100), LayoutOrder = nextOrder() }, list)
			local big = plateBox(holder, car.plate or "- - -", 220) -- (no plate yet: it gets one on its first drive)
			big.AnchorPoint = Vector2.new(0.5, 0)
			big.Position = UDim2.fromScale(0.5, 0)
			if car.plate then
				local value, why = Plates.price(car.plate)
				if value and value > Plates.BASE then
					line(S.get("plates.worth", money(value), reasons(why)), Pack.MONEY)
				end
			end
			if player:GetAttribute("CratesOff") ~= true then -- (where paid random items aren't allowed: no roll)
				line(S.get("plates.odds"), GREY)
				button("green", S.get("plates.roll", money(Plates.ROLL_COST))).Activated:Connect(function()
					local r = ask("roll", car.id)
					apply(r, r and r.ok and (if r.lucky then S.get("plates.lucky", r.plate, r.lucky) else S.get("plates.rolled", r.plate)) or nil)
				end)
			end
		end

		-- PLATE OFFICE
		heading(S.get("plates.office"))
		if not state.office then
			line(S.get("plates.officeOnly"), GREY)
			button("dark", S.get("plates.waypoint")).Activated:Connect(function()
				local Minimap = require(script.Parent:WaitForChild("Minimap")) :: any
				if typeof(state.officeAt) == "Vector3" then
					Minimap.setWaypoint(state.officeAt)
					UI.toast(S.get("common.waypointSet", S.get("plates.officeName")))
				end
			end)
		else
			local field = Pack.piece("tile", 2.5, { Name = "Field", Size = UDim2.new(1, -6, 0, 44), LayoutOrder = nextOrder(), Parent = list })
			local box = new("TextBox", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				FontFace = Pack.FONT,
				PlaceholderText = "9E-9999",
				PlaceholderColor3 = Theme.SubText,
				Text = "",
				TextSize = 26,
				TextColor3 = Pack.WHITE,
				ClearTextOnFocus = false,
			}, field)
			local quote = line(S.get("plates.hint"), GREY)
			local claimBtn, claimWord = button("dark", S.get("plates.check"))
			-- CLAIM is green, CHECK is dark
			local function claimLook(words: string, ready: boolean)
				Pack.paint(claimBtn, if ready then "green" else "dark") -- (dark = CHECK, the second choice)
				claimWord.TextColor3 = if ready then Pack.WHITE else Color3.fromRGB(200, 205, 218)
				claimWord.Text = words
			end
			local want: string? = nil
			local function check(text: string)
				local r = ask("quote", text)
				if not (r and r.ok) then
					want = nil
					quote.Text = if r and r.message then r.message else S.get("plates.hint")
					quote.TextColor3 = Theme.Warning
					claimLook(S.get("plates.check"), false)
					return
				end
				box.Text = r.plate
				quote.Text = S.get("plates.quote", money(r.price), reasons(r.why))
				if r.free then
					want = r.plate
					quote.TextColor3 = Pack.MONEY
					claimLook(S.get("plates.claim", money(r.price)), true)
				else
					want = nil
					quote.Text ..= "  ·  " .. S.get("plates.taken")
					quote.TextColor3 = Theme.Danger
					claimLook(S.get("plates.check"), false)
				end
			end
			box.FocusLost:Connect(function()
				if #box.Text > 0 then
					check(box.Text)
				end
			end)
			claimBtn.Activated:Connect(function()
				if want and car then
					local r = ask("claim", want, car.id)
					apply(r, r and r.ok and S.get("plates.claimed", r.plate, money(r.cost or 0)) or nil)
				elseif #box.Text > 0 then
					check(box.Text)
				end
			end)
			heading(S.get("plates.ideas"))
			local grid = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder() }, list)
			new("UIGridLayout", { CellSize = UDim2.fromOffset(108, 70), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
			for k, t in Plates.ideas(Random.new(), 6) do
				local cell = Pack.piece("tile", 2.5, { Name = "Idea", LayoutOrder = k, Parent = grid }, "ImageButton")
				local p = plateBox(cell, t, 92, 0)
				p.Position = UDim2.fromOffset(8, 4)
				shrink(Pack.text(money(Plates.price(t) :: number), 12.5, 0, { Name = "Price", TextColor3 = Pack.MONEY, Position = UDim2.new(0, 4, 1, -23), Size = UDim2.new(1, -8, 0, 19), Parent = cell }), 12.5)
				cell.Activated:Connect(function()
					Audio.click()
					check(t)
				end)
			end
		end

		-- MY PLATES
		heading(S.get("plates.mine"))
		local names = {}
		for _, c in state.cars do
			names[c.id] = c.name
		end
		local shown = 0
		for _, b in state.bag do
			-- (bought plates, plus this car's free one: the free plates of your other cars show with the < > picker)
			if (b.paid or 0) <= 0 and not (car and b.car == car.id) then
				continue
			end
			shown += 1
			local row = Pack.piece("tile", 2.5, { Name = "Plate", Size = UDim2.new(1, -6, 0, 74), LayoutOrder = nextOrder(), Parent = list })
			local p = plateBox(row, b.plate, 100, 0)
			p.Position = UDim2.fromOffset(8, 14)
			shrink(Pack.text(if b.car then S.get("plates.on", names[b.car] or b.car) else S.get("plates.spare"), 13, 0, { Name = "On", TextXAlignment = LEFT, Position = UDim2.fromOffset(118, 7), Size = UDim2.new(1, -128, 0, 20), Parent = row }), 13)
			local btns = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(116, 30), Size = UDim2.new(1, -126, 0, 36) }, row)
			new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, btns)
			if car and b.car ~= car.id then
				local put = button("dark", S.get("plates.putOn"), btns, UDim2.new(0.44, -3, 1, 0))
				put.Activated:Connect(function()
					apply(ask("move", b.plate, car.id), S.get("plates.moved", b.plate))
				end)
			end
			if (b.paid or 0) > 0 then
				local sell = button("red", S.get("plates.sell", money(math.floor(b.paid * Plates.SELL_SHARE))), btns, UDim2.new(0.56, -3, 1, 0))
				sell.Activated:Connect(function()
					local r = ask("sell", b.plate)
					apply(r, r and r.ok and S.get("plates.sold", b.plate, money(r.refund or 0)) or nil)
				end)
			end
		end
		if shown == 0 then
			line("No plates yet: your car gets one on its first drive", GREY)
		end
	end
	rebuild()
end

function PlateClient.init()
	task.spawn(function()
		local remotes = ReplicatedStorage:WaitForChild("Remotes", 30)
		local ev = remotes and remotes:WaitForChild("PlateOpen", 30) :: RemoteEvent?
		if ev then
			ev.OnClientEvent:Connect(function()
				PlateClient.open()
			end)
		end
	end)
	UI.onPlatesButton = PlateClient.open
end

return PlateClient
