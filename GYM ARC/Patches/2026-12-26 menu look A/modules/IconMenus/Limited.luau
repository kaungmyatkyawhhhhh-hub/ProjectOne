-- IconMenus.Limited (25 Dec, owner on the drawing: "Yes, build it"; switch IconLimited): the page of a limited set (North Star now, the next set later). Drawing: Art/NorthStar/shop_page_25dec.
-- You on the left, what it gives in the middle, what you can buy on the right. It only DRAWS: LimitedShop hands over what is sold, owned and left, Roblox's prices and the one buy path (ctx).
-- Names and pictures come from Config/Limiteds, numbers from Config/Auras and Limiteds.Perks. The character in the frame is Shared/UI/LimitedLive (lifting's half).
local Shared = script.Parent.Parent.Parent
local M = require(script.Parent)
local IconArt = require(game:GetService("ReplicatedStorage").Shared.Config.IconArt)
local Glow = require(script.Parent.Parent.Glow)
local Kit = require(script.Parent.Parent.Kit)
local Pieces = require(script.Parent.Parent.Pieces)
local Auras = require(Shared.Config.Auras)
local Limiteds = require(Shared.Config.Limiteds)
local C, LEFT = M.Color, Enum.TextXAlignment.Left
local GREEN = Color3.fromHex("#7DFF9A")
local TOP, HIGH = 64, 308 -- the three columns, stage px
local Limited = {}

------------------------------------------------------------------ what it gives: { icon, big word, small line, one short line for a long list }
local function pct(x: number): string return "+" .. math.floor(x * 100 + 0.5) .. "%" end
local function times(x: number): string return (string.gsub(string.format("%.1f", x), "%.0$", "")) .. "x" end
function Limited.Perks(item): { any }
	local out = {}
	local function add(...) table.insert(out, { ... }) end
	if item.includes then
		for _, part in ipairs(Limiteds.PartsOf(item)) do
			for _, perk in ipairs(Limited.Perks(part)) do if perk[1] ~= "star_fire" then table.insert(out, perk) end end
		end
		return out
	end
	local looksOnly = Limiteds.NewSalesCosmetic and Limiteds.NewSalesCosmetic[item.key]
	local p = if looksOnly then nil else item.aura and Auras.Perks[item.aura] or Limiteds.Perks[item.key]
	local more = if looksOnly then nil else item.aura and (Auras :: any)[item.aura] -- (what an aura does besides its perks: coins that multiply, the light for people near you)
	if type(more) ~= "table" then more = nil end
	if p then
		-- (EXP is added to your other boosts, so it says +100%, never 2x)
		if p.exp then add("star_blue", pct(p.exp) .. " EXP", "every rep", pct(p.exp) .. " EXP") end
		if more and more.coins then add("coins", times(more.coins) .. " Coins", "always", times(more.coins) .. " Coins") elseif p.coins then add("coins", pct(p.coins) .. " Coins", "always", pct(p.coins) .. " Coins") end
		if p.all then add("star_blue", pct(p.all), "everything", pct(p.all) .. " Everything") end
		if p.progress then add("dna", pct(p.progress), "faster spurts", pct(p.progress) .. " Spurts") end
		if p.showPrize then add("trophy", pct(p.showPrize), "show prizes", pct(p.showPrize) .. " Prizes") end
		if more and more.starlight then add("heart", pct(more.starlight.exp) .. " EXP", "with friends", pct(more.starlight.exp) .. " Friends") end
		if p.maxStamina then add("treadmill", pct(p.maxStamina), "more stamina", pct(p.maxStamina) .. " Stamina") end
		if p.autoRep then add(IconArt.For("perk:auto", "auto"), pct(p.autoRep), "faster Auto Rep", pct(p.autoRep) .. " Auto Rep") end
		if p.boostTime then add("clock", pct(p.boostTime), "longer boosts", pct(p.boostTime) .. " Boosts") end
	end
	if #out == 0 and not looksOnly then
		for _, line in ipairs(item.lines or {}) do if string.find(line[2], "%d") then add("star_blue", line[2], line[1], line[2] .. " " .. line[1]) end end
	end
	if #out < 5 then add("star_fire", "Glow", "on every rep", "Glow") end
	return out
end

------------------------------------------------------------------ words
local KIND = { Aura = "Aura", Gauntlets = "Gloves" }
local function nameOf(item): string return if item.includes then (if #item.includes == 2 then "Both" else "All " .. #item.includes) else item.page and item.page.name or item.name end
function Limited.Clock(sec: number): string
	local d, h, m = sec // 86400, sec % 86400 // 3600, sec % 3600 // 60
	return if d > 0 then `{d}d {h}h` elseif h > 0 then `{h}h {m}m` else math.max(m, 1) .. " min"
end
-- what an item's button says: text, with the Robux sign?, its look, may it be tapped?
function Limited.Button(ctx, item): (string, boolean, string, boolean)
	local state = ctx.state(item)
	if ctx.left(item) <= 0 or state == "ended" then return "Over", false, "off", false end
	if state == "soldout" then return "Sold out", false, "off", false end
	if state == nil then return "Loading", false, "off", false end
	if state ~= "on" then return "Not on sale", false, "off", false end
	local price = ctx.live(item)
	if price then return Kit.Format(price), true, "green", true end
	return "See price", false, "green", true -- (Roblox has not told the price yet: its own window shows it before you pay)
end

------------------------------------------------------------------ the window
-- ctx: items() -> the set (packs last), state(item), left(item) seconds, serial(item) -> your number, live(item), saving(item), art(item), buy(item)
function Limited.Start(ctx)
	local modal = Kit.Modal({ name = "LimitedPage", title = "Limited", icon = "star", width = 540, height = 262, displayOrder = 32, allowWhileTraining = true })
	local api, stage, page, picked = nil, nil, {}, nil
	local live = nil
	local function letGo()
		if live then pcall(function() live:Destroy() end) end
		live = nil
	end
	-- a pack is only for someone who has none of its parts
	local function shown(): { any }
		local list = {}
		for _, item in ipairs(ctx.items()) do
			local any = false
			for _, part in ipairs(if item.includes then Limiteds.PartsOf(item) else {}) do any = any or ctx.serial(part) ~= nil end
			if not any then table.insert(list, item) end
		end
		return list
	end
	local function pictureOf(parent: Instance, item, x: number, y: number, s: number, gone: boolean?): ImageLabel
		local image = M.Icon(parent, ctx.art(item), x, y, s, { Name = "Picture", ImageTransparency = if gone then 0.45 else 0, ImageRectOffset = Vector2.new(60, 60), ImageRectSize = Vector2.new(904, 904) }) -- (without the picture's own soft edge)
		Glow.New("UICorner", { CornerRadius = UDim.new(0, 5) }, image)
		return image
	end

	local paint
	local function pick(item)
		if picked == item then return end
		api.click()
		picked = item
		paint()
	end
	local function hero()
		letGo()
		page.you:ClearAllChildren()
		local parts = Limiteds.PartsOf(picked)
		if not M.A then Glow.New("ImageLabel", { Name = "Light", Image = Glow.Art.soft, ImageColor3 = Color3.fromHex("#FFC27A"), ImageTransparency = 0.45, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(161, 130), Size = UDim2.fromOffset(330, 330), ZIndex = 1 }, page.you) end
		if picked.page and picked.page.snow or parts[1].page and parts[1].page.snow then
			for _, at in ipairs({ { 38, 22, 5 }, { 47, 30, 4 }, { 88, 60, 4 }, { 268, 34, 5 }, { 296, 76, 4 }, { 20, 120, 4 }, { 304, 150, 5 }, { 240, 14, 3 } }) do
				Glow.New("ImageLabel", { Name = "Snow", Image = Glow.Art.pill, ImageTransparency = 0.25, Position = UDim2.fromOffset(at[1], at[2]), Size = UDim2.fromOffset(at[3], at[3]), ZIndex = 2 }, page.you)
			end
		end
		local source = script.Parent.Parent:FindFirstChild("LimitedLive")
		local item, you = picked, page.you
		local function instead() -- no character: the item's own picture (also when drawing fails a moment later)
			if page.you ~= you or picked ~= item or you:FindFirstChild("Picture") then return end
			local words = you:FindFirstChild("Words")
			if words then words:Destroy() end
			pictureOf(you, item, 41, 12, 240).ZIndex = 3
		end
		local ok, made = false, "not in the game"
		if source then
			ok, made = pcall(function() return require(source).Show(page.you, parts, { still = Glow.Still(), phone = Glow.Screen().phone, failed = instead }) end)
		end
		if ok and made then live = made else
			if source then warn("IconMenus.Limited character: " .. tostring(made)) end
			instead()
			return
		end
		local dark = Glow.New("Frame", { Name = "Dark", BackgroundColor3 = Color3.new(), BackgroundTransparency = 0, Position = UDim2.new(0, 0, 1, -44), Size = UDim2.new(1, 0, 0, 44), ZIndex = 4 }, page.you)
		Glow.New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.45), NumberSequenceKeypoint.new(1, 0.25) }) }, dark)
		local word = Glow.New("Frame", { Name = "Words", Position = UDim2.new(0, 0, 1, -34), Size = UDim2.new(1, 0, 0, 34), ZIndex = 5 }, page.you)
		M.Text(word, "This is you!", 21, 0, 6, 322)
	end
	local function perks()
		page.perks:ClearAllChildren()
		local list = Limited.Perks(picked)
		local gap = if #list > 5 then 4 else 7
		local h = math.min((HIGH - gap * (#list - 1)) / math.max(#list, 1), 72)
		for i, perk in ipairs(list) do
			local y = (i - 1) * (h + gap)
			local s = if #list > 5 then 27 else 44
			local face = M.Card(page.perks, "Perk" .. i, 0, y, 186, h, M.Of("Row"), false, nil, { at = { 28, h / 2 }, calm = false })
			M.Icon(face, IconArt.Small(perk[1]), if #list > 5 then 9 else 7, (h - s) / 2, s)
			if #list > 5 then
				M.Text(face, perk[4], 17, 42, h / 2 - 8.5, 140, C.Coin, LEFT, { Name = "Word" })
			else
				M.Text(face, perk[2], 22.5, 56, h / 2 - 19, 126, C.Coin, LEFT, { Name = "Word" })
				M.Text(face, perk[3], 15, 56, h / 2 + 5, 126, nil, LEFT, { Name = "Line" })
			end
		end
	end
	local function buyButton(face: Instance, item, x: number, y: number, w: number, h: number)
		local text, robux, art, can = Limited.Button(ctx, item)
		local size = if robux then 23 elseif #text > 8 then 19 else 21
		local button, label = M.Button(face, "Buy", art, text, size, x, y, w, h, if can then function()
			api.once("buy" .. item.key, function() ctx.buy(item) end)
		end else nil)
		if robux then
			label.Position += UDim2.fromOffset(13, 0)
			Pieces.Icon("robux", C.White, { Name = "Robux", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.5, 5 - #text * size * 0.27, 0.5, 0), Size = UDim2.fromOffset(23, 23), ZIndex = label.ZIndex, Parent = label.Parent }):SetAttribute("KeepColor", true)
		end
		return button
	end
	local function offers()
		page.offers:ClearAllChildren()
		local list = shown()
		local gap = 9
		local h = math.min((HIGH - gap * (#list - 1)) / math.max(#list, 1), 149.5)
		for i, item in ipairs(list) do
			local mine = ctx.serial(item)
			local gone = not mine and not select(4, Limited.Button(ctx, item))
			local face = M.Card(page.offers, item.key, 0, (i - 1) * (h + gap), 260, h, M.Of(if item.includes then "best" else "Row"), false, function() pick(item) end, { picked = item == picked, at = false, calm = gone })
			local s = math.min(h - 14, 112)
			pictureOf(face, item, 7, (h - s) / 2, s, gone)
			local x = s + 14
			local w = 260 - x - 9
			local bh = if h > 120 then 42 else 36
			local by = h - bh - 11
			local extra = math.max(by - 51, 0) / 2 -- (a high card: name and line in the middle of their room)
			M.Text(face, nameOf(item), if M.A and h < 120 then 22 else 24, x, (if M.A and h < 120 then 3 else 7) + extra, w, nil, nil, { Name = "Name" })
			local save = item.includes and not gone and ctx.saving(item)
			if save then
				local tag = Glow.New("Frame", { Name = "Save", Position = UDim2.fromOffset(x + w / 2 - 48, (if M.A and h < 120 then 28 else 31) + extra), Size = UDim2.fromOffset(96, 19) }, face)
				M.Plate(tag, "red", 19)
				M.Text(tag, "Save " .. Kit.Format(save), 15, 0, 3, 96)
			else
				local names = {}
				for _, part in ipairs(if item.includes then Limiteds.PartsOf(item) else {}) do table.insert(names, nameOf(part)) end
				M.Text(face, if mine and mine ~= 0 then "Your number: " .. mine elseif #names > 0 then table.concat(names, " + ") else KIND[item.kind] or item.kind or "", 15, x, 33 + extra, w, nil, nil, { Name = "Line" })
			end
			if mine then M.Text(face, "Yours!", 25, x, by + 6, w, GREEN, nil, { Name = "Owned" }) else buyButton(face, item, x, by, w, bh) end
		end
	end
	local function head()
		local sec, left = ctx.left(picked), select(2, ctx.state(picked))
		page.time.Text = M.Caps(if sec > 0 then "Gone in " .. Limited.Clock(sec) else "Over")
		page.count.Text = if left and sec > 0 then M.Caps(Kit.Format(left) .. " left") else ""
	end
	-- draws only what changed (your character stays while a price or the number left changes)
	paint = function()
		if not stage or not stage.Parent then return end
		local list = shown()
		if #list == 0 then return end
		if not table.find(list, picked) then -- (you just bought a part of the pack: show what is still for sale)
			picked = list[1]
			for _, item in ipairs(list) do if not ctx.serial(item) then picked = item break end end
		end
		local GuiService = game:GetService("GuiService")
		local on = GuiService.SelectedObject
		local name = on and on:IsDescendantOf(page.offers) and (if on.Name == "Buy" then on:FindFirstAncestorWhichIsA("GuiButton") else on).Name
		head()
		if page.shows ~= picked then
			page.shows = picked
			perks()
			hero()
		end
		local sign = { picked.key }
		for _, item in ipairs(list) do
			local text = Limited.Button(ctx, item)
			table.insert(sign, `{item.key} {text} {ctx.serial(item)} {item.includes and ctx.saving(item)}`)
		end
		local now = table.concat(sign, "|")
		if now ~= page.sign then
			page.sign = now
			offers()
			local again = name and page.offers:FindFirstChild(name)
			if again then GuiService.SelectedObject = again end
		end
	end
	local function draw(on: Frame)
		letGo()
		stage, page = on, {}
		local first = ctx.items()[1]
		-- the gold bar: the set's picture, its name, how long and how many (they start after Roblox's own buttons on a phone)
		local band = stage:FindFirstChild("Band")
		local x = if band then band.Position.X.Offset else 108
		local icon = stage:FindFirstChild("TitleIcon")
		if icon then
			icon.Image = ctx.art(first)
			local crop = first.page and first.page.title
			if crop then icon.ImageRectOffset, icon.ImageRectSize = Vector2.new(crop[1], crop[2]), Vector2.new(crop[3], crop[3]) end
			Glow.New("UICorner", { CornerRadius = UDim.new(1, 0) }, icon)
		end
		local old = stage:FindFirstChild("Title")
		if old then old.Parent = nil end
		local from = math.max(x + 68 + 186, 438)
		local small = from > 520
		if small then from = math.max(x + 68 + 150, 520) end
		local wide = 774 - from
		M.Text(stage, first.dropName or first.name, if M.A then (if small then 34 else 42) elseif small then 28 else 36, if M.A then x + 16 else x + 68, if M.A then (if small then 10 else 6) elseif small then 13 else 9, from - x - (if M.A then 26 else 78), if M.A then M.OnBar else nil, LEFT, { Name = "Title" })
		local dark = Glow.New("Frame", { Name = "Dark", Position = UDim2.fromOffset(from, 8), Size = UDim2.fromOffset(wide, 39) }, stage)
		M.Mini(dark)
		local size = if small then 16.5 else 20
		page.time = M.Text(dark, "", size, 10, 19.5 - size / 2, wide * 0.6 - 10, C.Coin, nil, { Name = "Time" })
		page.count = M.Text(dark, "", size, wide * 0.6, 19.5 - size / 2, wide * 0.4 - 10, nil, nil, { Name = "Left" })
		local frame = M.Card(stage, "You", 24, TOP, 330, HIGH, M.Of("Row"), false, nil, { at = false })
		page.you = Glow.New("Frame", { Name = "Hero", ClipsDescendants = true, Position = UDim2.fromOffset(4, 5), Size = UDim2.fromOffset(322, 298) }, frame)
		page.perks = Glow.New("Frame", { Name = "Perks", Position = UDim2.fromOffset(364, TOP), Size = UDim2.fromOffset(186, HIGH) }, stage)
		page.offers = Glow.New("Frame", { Name = "Offers", Position = UDim2.fromOffset(560, TOP), Size = UDim2.fromOffset(260, HIGH) }, stage)
		paint()
	end
	local first = ctx.items()[1]
	api = M.Window(modal, { name = "Limited", title = " ", art = ctx.art(first), key = function() return "" end, draw = draw, closed = function()
		letGo()
		stage, page = nil, {}
	end })
	task.spawn(function() -- (the time, and an item whose time is over)
		while true do
			task.wait(1)
			if modal.isOpen() then paint() end
		end
	end)
	local out = { modal = modal, paint = function() if modal.isOpen() then paint() end end }
	function out.open(key: string?)
		local list = shown()
		picked = list[1]
		for _, item in ipairs(list) do if item.key == key then picked = item end end
		if modal.isOpen() then paint() else modal.open() end
		if modal.isOpen() then api.open() end -- (does nothing when it is drawn; a title screen that switched this window's screen on by itself must not leave it empty)
	end
	return out
end
return Limited
