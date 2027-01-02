--[[
	TopRow (client, 1 Jan 2027, owner: "the text is covered by the loot text"): who stands where in the middle of the screen's top.
	Every line there is named in ORDER and added once; nobody works out another one's place any more.
	  fixed   the plates: stars, chase clock, catch bar, LOOT, the prison card, the pay card. They never move
	  others  each has its own place (where it was made). Is something in the way there, it goes under it. The first in ORDER
	          chooses first. No room above LIMIT (the road is there): it waits, unseen, until there is
	TopRow.add(name, frame, words?)   frame: in an unscaled parent, anchored at its own top or middle; words: its label, when that is what
	                                  shows and hides. A frame that is destroyed is forgotten
	TopRow.waits(name)                it has no room now
	TopRow.covers(x, y, w, h)         is something of it there (px of the whole screen)
	TopRow.stack(list, gap, limit)    the sums alone, no gui (tested)
]]

local RunService = game:GetService("RunService")
local Pack = require(script.Parent:WaitForChild("PackKit"))

local TopRow = {}

local FIXED = { Stars = true, Timer = true, Catch = true, Lockup = true, Loot = true, Pay = true }
-- what to do now goes first: Sedona's clock, a robbery's words, the trolley's blocks; then big news, a level or a goal, a result, a
-- drift, small news
TopRow.ORDER = { "Clock", "Title", "Blocks", "Banner", "Band", "Result", "Drift", "Radio", "Toast" }
TopRow.LIMIT = if Pack.phone then 0.6 else 0.5 -- of the screen's height (the road; and what you got pops up under it: UI.popup)
local GAP = if Pack.phone then 4 else 8 -- drawing px
local AWAY = -4000

type Item = { top: number, high: number, fixed: boolean?, y: number? }
-- the list in the order they choose; gives each its y (nil: it waits)
function TopRow.stack(list: { Item }, gap: number, limit: number)
	local there: { Item } = {}
	for _, a in list do
		if a.fixed then
			a.y = a.top
			table.insert(there, a)
		end
	end
	for _, a in list do
		if not a.fixed then
			local y, again = a.top, true
			while again do
				again = false
				for _, b in there do
					local by = b.y :: number
					if y < by + b.high + gap and y + a.high + gap > by then
						y, again = by + b.high + gap, true
					end
				end
			end
			a.y = if y + a.high <= limit then y else nil
			if a.y then
				table.insert(there, a)
			end
		end
	end
end

type Entry = { name: string, frame: any, words: any, scale: number, off: number, wait: boolean, skip: (() -> boolean)? }
local entries: { Entry } = {}
local boxes: { { number } } = {} -- what shows now: x, y, w, h

-- the whole-screen gui it shows in (nil: it doesn't show)
local function shows(e: Entry): any
	local w = e.words
	if w and (not w.Visible or w.Text == "" or w.TextTransparency > 0.95) then
		return nil
	end
	local up = e.frame
	while up do
		if up:IsA("GuiObject") then
			if not up.Visible then
				return nil
			end
		elseif up:IsA("LayerCollector") then
			return if up.Enabled then up else nil
		end
		up = up.Parent
	end
	return nil
end

local function high(e: Entry): number
	-- (small news: as high as its words, the frame has room for two lines)
	return if e.name == "Toast" then e.words.TextBounds.Y + 2 else e.frame.AbsoluteSize.Y
end

local function step()
	local k = Pack.scaleNow()
	table.clear(boxes)
	local cam = workspace.CurrentCamera
	local list, who = {}, {}
	for i = #entries, 1, -1 do
		if not entries[i].frame.Parent then
			table.remove(entries, i)
		end
	end
	local moving = false
	for _, e in entries do
		local gui = if e.skip and e.skip() then nil else shows(e)
		if gui then
			local f = e.frame
			local roof = gui.AbsolutePosition.Y -- (the top edge of the screen: they all ignore the bar of Roblox)
			local item: any = { fixed = FIXED[e.name], high = high(e), roof = roof }
			if item.fixed then
				item.top = f.AbsolutePosition.Y - roof
			else
				local p = f.Parent
				item.top = p.AbsolutePosition.Y - roof + e.scale * p.AbsoluteSize.Y + e.off * k - f.AnchorPoint.Y * f.AbsoluteSize.Y
				moving = true
			end
			table.insert(list, item)
			who[item] = e
		else
			e.wait = false
		end
	end
	if moving then
		TopRow.stack(list, GAP * k, cam.ViewportSize.Y * TopRow.LIMIT)
	end
	for _, item in list do
		local e = who[item]
		local f = e.frame
		local y = if item.fixed then item.top else item.y
		e.wait = y == nil
		if not item.fixed then
			local at = if y then y + item.roof - f.Parent.AbsolutePosition.Y + f.AnchorPoint.Y * f.AbsoluteSize.Y else AWAY
			local p = f.Position
			if p.Y.Scale ~= 0 or math.abs(p.Y.Offset - at) > 0.5 then
				f.Position = UDim2.new(p.X.Scale, p.X.Offset, 0, math.floor(at + 0.5))
			end
		end
		if y then
			table.insert(boxes, { f.AbsolutePosition.X, y, f.AbsoluteSize.X, item.high })
		end
	end
end
TopRow.step = step

local running = false
function TopRow.add(name: string, frame: any, words: any?, skip: (() -> boolean)?)
	local p = frame.Position
	table.insert(entries, { name = name, frame = frame, words = words, scale = p.Y.Scale, off = p.Y.Offset / Pack.scaleNow(), wait = false, skip = skip })
	local function rank(e: Entry): number
		return if FIXED[e.name] then 0 else table.find(TopRow.ORDER, e.name) :: number
	end
	table.sort(entries, function(a, b)
		return rank(a) < rank(b)
	end)
	if not running then
		running = true
		RunService:BindToRenderStep("TopRow", Enum.RenderPriority.Last.Value, step)
	end
end

function TopRow.waits(name: string): boolean
	for _, e in entries do
		if e.name == name and e.wait then
			return true
		end
	end
	return false
end

function TopRow.covers(x: number, y: number, w: number, h: number): boolean
	for _, b in boxes do
		if x < b[1] + b[3] and x + w > b[1] and y < b[2] + b[4] and y + h > b[2] then
			return true
		end
	end
	return false
end

return TopRow
