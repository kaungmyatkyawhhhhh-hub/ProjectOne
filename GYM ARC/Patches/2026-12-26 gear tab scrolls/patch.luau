-- GEAR TAB SCROLLS (26 Dec, menus). Coach Dex > GEAR: Champion and Diamond stood outside the window, nobody could reach them.
-- Run in Edit (with the Founder lock). It checks every old text first and writes nothing if one is missing or there twice.
-- Way back: UNDO = true. One script: StarterPlayerScripts.PumpShopClient. Paths of the gear tour stay the same.
local UNDO = false
local EDITS = {
	{ -- 1. the rows' frame scrolls sideways; same place, same card size (it only reaches 8 px higher and 4 px lower, for the glow and the scroll bar)
		[[
local gearRows = New("Frame", { Name = "GearRows", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -(STRIP_H + 4)), Visible = false, Parent = modal.body }, {
	New("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	New("UIPadding", { PaddingLeft = UDim.new(0, TILE_GLOW), PaddingRight = UDim.new(0, TILE_GLOW), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2) }),
})
local function gearTile(]],
		[[
-- (26 Dec: five levels don't fit) both rows scroll sideways together. It opens on the next level to buy, with half a card
-- peeking before it; the picked card and the card Coach Dex's tour points at always come into view.
local gearRows = New("ScrollingFrame", { Name = "GearRows", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, -TILE_GLOW),
	Size = UDim2.new(1, 0, 1, TILE_GLOW - STRIP_H), ScrollBarThickness = 4, ScrollBarImageColor3 = Colors.Muted, CanvasSize = UDim2.new(),
	ScrollingDirection = Enum.ScrollingDirection.X, Visible = false, Parent = modal.body }, {
	New("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	New("UIPadding", { PaddingLeft = UDim.new(0, TILE_GLOW), PaddingRight = UDim.new(0, TILE_GLOW), PaddingTop = UDim.new(0, 2 + TILE_GLOW), PaddingBottom = UDim.new(0, 6) }),
})
-- at = where it is scrolled to, width = all of it, spots[card] = its left and right edge (layout px; CanvasPosition is screen px)
local gearView = { at = 0, width = 0, px = 0, factor = 0, picked = nil, spots = {} }
function gearView.scale(): number
	return if gearView.width > 0 then gearRows.AbsoluteCanvasSize.X / gearView.width else 0
end
function gearView.apply()
	local factor = gearView.scale()
	if factor <= 0 then return end
	gearView.factor = factor
	local most = math.max(0, gearRows.AbsoluteCanvasSize.X - gearRows.AbsoluteWindowSize.X)
	gearView.px = math.floor(math.clamp(gearView.at * factor, 0, most) + 0.5)
	if math.abs(gearRows.CanvasPosition.X - gearView.px) > 1 then gearRows.CanvasPosition = Vector2.new(gearView.px, 0) end
end
function gearView.show(name: string) -- (moves only when a part of it is outside)
	local spot, factor = gearView.spots[name], gearView.scale()
	if not spot or factor <= 0 then return end
	local at, room = gearRows.CanvasPosition.X / factor, gearRows.AbsoluteWindowSize.X / factor
	if spot[1] < at - 1 then
		gearView.at = math.max(0, spot[1] - TILE_GLOW)
	elseif spot[2] > at + room + 1 then
		gearView.at = spot[2] + TILE_GLOW - room
	else
		return
	end
	gearView.apply()
end
gearRows:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(gearView.apply) -- (the window's size settles while it opens)
gearRows:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
	local factor = gearView.scale()
	if factor > 0 and math.abs(factor - gearView.factor) < 0.001 and math.abs(gearRows.CanvasPosition.X - gearView.px) > 1 then
		gearView.at = gearRows.CanvasPosition.X / factor -- (a finger or the wheel moved it)
		gearView.px = gearRows.CanvasPosition.X
	end
end)
task.spawn(function()
	local Spotlight = require(Shared.UI.Spotlight)
	while true do
		task.wait(0.1)
		local at = gearRows.Visible and modal.isOpen() and Spotlight.Pointed()
		if at and at:IsDescendantOf(gearRows) then
			while at.Parent and at.Parent.Parent ~= gearRows do at = at.Parent end
			gearView.show(at.Name)
		end
	end
end)
local function gearTile(]],
	},
	{ -- 2. how wide all of it is
		[[
local function renderGear()
	for _, child in ipairs(gearRows:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end
]],
		[[
local function renderGear(opened: boolean)
	for _, child in ipairs(gearRows:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end
	local count, most = {}, 0
	for _, entry in ipairs(entries.Gear) do
		count[entry.gear] = (count[entry.gear] or 0) + 1
		most = math.max(most, count[entry.gear])
	end
	gearView.width = 2 * TILE_GLOW + GEAR_LABEL_W + most * (12 + GEAR_TILE_W)
	gearView.spots = { Label = { 0, TILE_GLOW + GEAR_LABEL_W } }
	gearRows.CanvasSize = UDim2.fromOffset(gearView.width, 0)
]],
	},
	{ -- 3. a row is as wide as its cards
		[[BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0.5, -3), Parent = gearRows }, {]],
		[[BackgroundTransparency = 1, Size = UDim2.new(0, gearView.width - 2 * TILE_GLOW, 0.5, -3), Parent = gearRows }, {]],
	},
	{ -- 4. where each card is; what to show
		[[
				n += 1
				gearTile(row, entry, n)
			end
		end
	end
end
]],
		[[
				n += 1
				gearTile(row, entry, n)
				local left = TILE_GLOW + GEAR_LABEL_W + 12 + (n - 1) * (GEAR_TILE_W + 12)
				gearView.spots[entry.key] = { left, left + GEAR_TILE_W, n }
			end
		end
	end
	local spot = gearView.spots[picked.Gear]
	if opened then
		gearView.at = if spot and spot[3] > 1 then spot[1] - 12 - GEAR_TILE_W / 2 else 0
		gearView.apply()
	elseif gearView.picked ~= picked.Gear then
		gearView.show(picked.Gear)
	end
	gearView.picked = picked.Gear
end
]],
	},
	{ -- 5. opened = this tab was not the one shown before
		"\t\trenderGear()\n",
		"\t\trenderGear(keepScroll == nil)\n",
	},
}

local function count(text: string, part: string): (number, number?, number?)
	local n, from, first, last = 0, 1, nil, nil
	while true do
		local a, b = string.find(text, part, from, true)
		if not a then return n, first, last end
		n += 1
		if n == 1 then first, last = a, b end
		from = b + 1
	end
end
local function patched(source: string, undo: boolean): string
	for i, edit in ipairs(EDITS) do
		local old, new = edit[if undo then 2 else 1], edit[if undo then 1 else 2]
		local n, a, b = count(source, old)
		assert(n == 1, ("edit %d: old text found %d times, nothing written"):format(i, n))
		source = string.sub(source, 1, a - 1) .. new .. string.sub(source, b + 1)
	end
	return source
end
if game == nil then return { patched = patched, EDITS = EDITS } end -- (test.luau)

local target = game:GetService("StarterPlayer").StarterPlayerScripts.PumpShopClient
local source = patched(target.Source, UNDO)
assert(loadstring(source), "does not compile, nothing written")
target.Source = source
return ("PumpShopClient ok, %d characters"):format(#source)
