-- StandBoards (25 Dec 2026, lifting): the North Star stand's boards in the look of the North Star page (IconMenus: brushed steel, gold rims, green = buy).
-- Client only. The old boards stay in the place: switch = the attribute SteelBoards on Workspace.Gym.NorthStarStandV6 (true = these, anything else = the old ones).
-- It only DRAWS. StandV6Client says what the pad sells; words and numbers are the page's own (IconMenus.Limited.Perks), prices are Roblox's (ShopPrices).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = script.Parent.Parent
local Limiteds = require(Shared.Config.Limiteds)
local Auras = require(Shared.Config.Auras)
local ShopPrices = require(Shared.ShopPrices)
local UI = script.Parent
local M = require(UI.IconMenus)
local Paint = require(UI.IconMenus.Paint)
local Page = require(UI.IconMenus.Limited)
local Glow = require(UI.Glow)
local Kit = require(UI.Kit)
local Pieces = require(UI.Pieces)
local LEFT = Enum.TextXAlignment.Left
local SHOW = { star_blue = true, coins = true, treadmill = true, auto = true } -- the big ones; the page has them all
local ROWS = 3

local StandBoards = {}
local drawn = {} -- [screen name] = { gui, sign }

local function price(item): string?
	local n = item and ShopPrices.Live(item.product)
	return n and Kit.Format(n) or nil
end
-- draws one board when what it says has changed. px = the board's size, 100 to a stud
local function board(V6: Instance, name: string, old: string, sharp: number, sign: string, draw)
	local screen = V6:FindFirstChild(name, true)
	local was = screen and screen:FindFirstChild(old)
	if not (screen and was) then return end
	was.Enabled = false
	local d = drawn[name]
	if d and d.gui.Parent == screen and d.sign == sign then return end
	if d then d.gui:Destroy() end
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face, gui.SizingMode, gui.PixelsPerStud = "Steel", was.Face, Enum.SurfaceGuiSizingMode.PixelsPerStud, 100 * sharp
	gui.LightInfluence, gui.Brightness, gui.MaxDistance, gui.ZOffset = was.LightInfluence, was.Brightness, was.MaxDistance, was.ZOffset
	local w, h = screen.Size.X * 100, screen.Size.Y * 100
	local root = Glow.New("Frame", { Name = "Root", Size = UDim2.fromOffset(w, h) }, gui)
	Glow.New("UIScale", { Scale = sharp }, root)
	draw(root, w, h)
	gui.Parent = screen
	drawn[name] = { gui = gui, sign = sign }
end
-- a price with the Robux sign, in the middle of its button
local function robux(face: Instance, text: string, size: number, y: number, w: number)
	local wide = #text * size * 0.45
	local at = w / 2 - (wide + size * 1.1) / 2 + size -- (icon + number together sit in the middle)
	M.Text(face, text, size, at + size * 0.1, y, wide + size, nil, LEFT, { Name = "Price" })
	Pieces.Icon("robux", M.Color.White, { Name = "Robux", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromOffset(at, y + size * 0.5), Size = UDim2.fromOffset(size, size), ZIndex = 29000, Parent = face }):SetAttribute("KeepColor", true)
end
local function artOf(item): string
	if item.art then return item.art end
	local own = require(Shared.Config.NorthStarArt).aura
	if item.key == "NorthStar" and own then return own end
	local aura = item.aura and Auras.ById[item.aura]
	return aura and aura.Icon or ""
end
local function nameOf(item): string return item.page and item.page.name or item.name end

-- key = what the pad sells to you now (nil = you have it all), packKey = the whole set
function StandBoards.Paint(V6: Instance, key: string?, packKey: string)
	local on = V6:GetAttribute("SteelBoards") == true
	local ember = V6:FindFirstChild("Ember", true) -- (the orange strips lie over the gold bar)
	if ember then ember.LocalTransparencyModifier = if on then 1 else 0 end
	if not on then
		for name, d in pairs(drawn) do
			for _, was in ipairs(d.gui.Parent and d.gui.Parent:GetChildren() or {}) do if was:IsA("SurfaceGui") and was ~= d.gui then was.Enabled = true end end
			d.gui:Destroy()
			drawn[name] = nil
		end
		return
	end
	local item = Limiteds.ByKey[key or packKey]
	if not item then return end
	local parts = Limiteds.PartsOf(item)
	local first = parts[1]
	local state = ReplicatedStorage:GetAttribute("Limited_" .. item.key .. "_State")
	local count = nil -- a set has as many left as the part with the fewest
	for _, part in ipairs(parts) do
		local n = tonumber(ReplicatedStorage:GetAttribute("Limited_" .. part.key .. "_Left"))
		if n then count = math.min(count or n, n) end
	end
	local sec = if item.endsAt then math.floor(item.endsAt - workspace:GetServerTimeNow()) else 0
	local open = state == "on" and sec > 0
	local days = math.floor(sec / 86400)
	local time = if not open then "" elseif days > 0 then days .. (if days == 1 then " day left" else " days left") else "Gone in " .. Page.Clock(sec)
	local left = if open and count then Kit.Format(count) .. " left" else ""
	local cost = open and price(item) or nil
	local saving = key and item.includes and open and ShopPrices.Saving(item) or nil
	local names = {}
	for _, part in ipairs(parts) do table.insert(names, nameOf(part)) end
	local what = table.concat(names, " + ")
	local stop = if not key then "Yours!" elseif state == "soldout" then "Sold out" elseif state == "ended" or sec <= 0 then "Over" elseif state == nil then "Loading" else "Not on sale"
	local green = key ~= nil and open

	board(V6, "HeaderScreen", "HeaderGui", 1, table.concat({ item.key, time, left, tostring(cost), tostring(saving), tostring(key) }, "|"), function(root, w, h)
		-- (the sign's top left corner is cut off: the gold bar starts after it, like the page's)
		Paint.Window(Glow.New("Frame", { Name = "Window", Position = UDim2.fromOffset(26, 112), Size = UDim2.fromOffset(w - 52, h - 138) }, root))
		Paint.Band(Glow.New("Frame", { Name = "Band", Position = UDim2.fromOffset(112, 26), Size = UDim2.fromOffset(w - 138, 128) }, root), Paint.Of("title"))
		local pic = M.Icon(root, artOf(first), 124, 20, 136, { Name = "TitleIcon" })
		local crop = first.page and first.page.title
		if crop then pic.ImageRectOffset, pic.ImageRectSize = Vector2.new(crop[1], crop[2]), Vector2.new(crop[3], crop[3]) end
		Glow.New("UICorner", { CornerRadius = UDim.new(1, 0) }, pic)
		M.Text(root, first.dropName or first.name, 104, 280, 42, w - 320, nil, LEFT, { Name = "Title" })
		M.Text(root, time, 66, 60, 200, 440, M.Color.Coin, LEFT, { Name = "Time" })
		M.Text(root, left, 66, 60, 330, 440, nil, LEFT, { Name = "Left" })
		M.Text(root, what, 64, 520, 164, 510, nil, nil, { Name = "What" })
		if saving then
			local tag = Glow.New("Frame", { Name = "Save", Position = UDim2.fromOffset(625, 234), Size = UDim2.fromOffset(300, 62) }, root)
			M.Plate(tag, "red", 62)
			M.Text(tag, "Save " .. Kit.Format(saving), 56, 0, 4, 300)
		end
		local face = Glow.New("Frame", { Name = "Cost", Position = UDim2.fromOffset(540, 306), Size = UDim2.fromOffset(470, 126) }, root)
		M.Plate(face, if green then "green" else "off", 126)
		if green and cost then robux(face, cost, 80, 25, 470) else M.Text(face, if green then "See price" else stop, 66, 10, 32, 450) end
	end)

	local perks = {}
	for _, perk in ipairs(Page.Perks(item)) do if SHOW[perk[1]] and #perks < ROWS then table.insert(perks, perk) end end
	local words = {}
	for _, perk in ipairs(perks) do table.insert(words, perk[4]) end
	board(V6, "SideScreen", "PerksGui", 1.6, table.concat(words, "|"), function(root, w, h)
		local top, gap = 50, 6
		M.Text(root, "You get", 40, 40, 8, w - 80, M.Color.Coin, nil, { Name = "Head" })
		local high = math.min((h - top - 6 - gap * (#perks - 1)) / math.max(#perks, 1), 200) -- (few perks: taller cards, the word under a big icon)
		for i, perk in ipairs(perks) do
			local face = M.Card(root, "Perk" .. i, 10, top + (i - 1) * (high + gap), w - 20, high, M.Of("Row"), false, nil, { at = { if high >= 130 then 56 else 50, high / 2 } })
			-- (two lines: the number in gold, the word in white, so they read from across the room)
			local number, word = string.match(perk[4], "^(%S+) (.+)$")
			if high >= 130 then
				M.Icon(face, perk[1], 6, high / 2 - 50, 100)
				M.Text(face, number or perk[4], 70, 108, high / 2 - 64, w - 132, M.Color.Coin, nil, { Name = "Number" })
				M.Text(face, word or "", 52, 108, high / 2 + 8, w - 132, nil, nil, { Name = "Word" })
			else
				M.Icon(face, perk[1], 8, (high - 84) / 2, 84)
				M.Text(face, number or perk[4], 50, 98, high / 2 - 48, w - 124, M.Color.Coin, nil, { Name = "Number" })
				M.Text(face, word or "", 42, 98, high / 2 + 4, w - 124, nil, nil, { Name = "Word" })
			end
		end
	end)

	board(V6, "BuyScreen", "BuyGui", 1.6, table.concat({ item.key, tostring(green), tostring(cost), stop }, "|"), function(root, w, h)
		local face = Glow.New("Frame", { Name = "Buy", Position = UDim2.fromOffset(10, 6), Size = UDim2.fromOffset(w - 20, h - 16) }, root)
		M.Plate(face, if green then "green" else "off", h - 16)
		if green and cost then
			M.Text(face, if item.includes then "Buy" else "Buy " .. nameOf(item), 42, 8, 6, w - 36, nil, nil, { Name = "Word" })
			robux(face, cost, 58, 52, w - 20)
		else
			M.Text(face, if green then "Buy" else stop, 46, 8, 36, w - 36, nil, nil, { Name = "Word" })
		end
	end)
end

return StandBoards
