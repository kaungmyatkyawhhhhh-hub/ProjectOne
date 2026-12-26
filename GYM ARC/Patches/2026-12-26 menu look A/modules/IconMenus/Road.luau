-- IconMenus.Road (25 Dec, owner on the drawing: "Yes, build it"; switch IconRoad): ONE road. Your Growth Spurts, then the Hall of Fame, then its stars (the old Star Track). Drawing: Art/UIKit/rework_25dec.
-- Before the last spurt no Hall and no star is on it; whoever has a star already keeps seeing them. It only DRAWS: what a stop opens comes from Config/Progression, the stars from Config/HallOfFame.
local Shared = script.Parent.Parent.Parent
local M = require(script.Parent)
local Glow = require(script.Parent.Parent.Glow)
local Kit = require(script.Parent.Parent.Kit)
local Progression = require(Shared.Config.Progression)
local HallOfFame = require(Shared.Config.HallOfFame)
local C, LEFT = M.Color, Enum.TextXAlignment.Left
local Road = {}
local WIDE, STEP, HIGH = 141, 150, 214 -- a card, from card to card, how high (stage px): half a card looks out at the right, so you see it goes on

------------------------------------------------------------------ what is on the road
-- the picture of a thing that opens, best first: { part of its id, picture }
local KINDS = { { "^Gym", "barbell" }, { "^Beat", "shield" }, { "^Skin", "gifts" }, { "^Show", "trophy" }, { "^TrainerSlot", "whistle" }, { "^LockTrainer", "whistle" }, { "^LockGenetics", "dna" }, { "^LockAuras", "star_fire" }, { "^Division", "trophy" },
	{ "^LockSupp", "shaker" }, { "^LockItems", "gymbag" }, { "^LockDaily", "calendar" }, { "^LockCrew", "flag" }, { "^LockPoses", "screen" }, { "^StarterGym", "dumbbell" }, { "", "chest_open" } }
local GIFT = { "gift_red", "gift_green", "gift_purple" }
-- "Beat Benny (x1.10 strength)" -> "Beat Benny", "CLAY skin" -> "Clay skin"
local function plain(text: string): string
	text = string.gsub(text, "%s*%b()", "")
	return (string.gsub(text, "^(%u)(%u+) skin$", function(a, b) return a .. string.lower(b) .. " skin" end))
end
local function opens(stop): (string, string)
	local list, skins = {}, 0
	for order, item in ipairs(stop.items) do
		for rank, kind in ipairs(KINDS) do
			if string.find(item.id, kind[1]) then
				table.insert(list, { rank = rank, order = order, art = kind[2], text = plain(item.text) })
				if kind[1] == "^Skin" then skins += 1 end
				break
			end
		end
	end
	table.sort(list, function(a, b) return if a.rank ~= b.rank then a.rank < b.rank else a.order < b.order end)
	if #list == 0 then return "bolt", "You grow taller!" end
	local art = list[1].art
	if art == "gifts" and skins == 1 then art = GIFT[stop.n % 3 + 1] end
	return art, list[1].text .. (if list[2] then " and " .. list[2].text else "")
end
local function times(exp: number): string return (string.gsub(string.format("%.2f", 1 + exp), "%.?0+$", "")) .. "x EXP" end
local function star(n: number)
	local now, before = HallOfFame.Perks(n), HallOfFame.Perks(n - 1)
	local short, art, words = "More EXP", "star_blue", { times(now.exp) }
	if now.coins > before.coins then
		short = "+" .. math.floor(now.coins * 100 + 0.5) .. "% coins"
		table.insert(words, short)
	end
	for _, reward in ipairs(HallOfFame.TrackRow(n).rewards) do
		if string.find(reward.text, " aura$") then
			art, short = "star_fire", "New aura"
			table.insert(words, 2, reward.text)
		elseif not string.find(reward.text, "Alter") then table.insert(words, reward.text) end
	end
	return { id = "Star" .. n, star = n, name = "Star " .. n, line = short, art = art, says = table.concat(words, ", ", 1, math.min(#words, 2)) }
end
-- -> the stops in order, and the number of the one you are on. A stop: { id, name, line, art, says, spurt or star = its number }
function Road.List(data): ({ any }, number)
	local spurts, stars = tonumber(data.growthSpurts) or 0, HallOfFame.StarsOf(data)
	local list, at = {}, 1
	for _, stop in ipairs(Progression.Stops()) do
		if stop.kind == "start" or stop.kind == "spurt" then
			local art, says = opens(stop)
			table.insert(list, { id = stop.id, spurt = stop.n, name = if stop.kind == "start" then "Start" else "Spurt " .. stop.n, line = (string.gsub(Progression.HeightText(stop), " %(.+%)$", "")), art = art, says = says })
			if stop.n <= spurts then at = #list end
		end
	end
	if stars > 0 or HallOfFame.Qualified(data) then
		table.insert(list, { id = "HallOfFame", star = 1, hall = true, name = "Hall of Fame", line = "Star 1", art = "crown", says = "Your statue, " .. times(HallOfFame.Perks(1).exp) .. ", gold bars. You keep everything!" })
		for n = 2, math.max(HallOfFame.TrackLength, stars + 3) do table.insert(list, star(n)) end
		for i, one in ipairs(list) do if one.star and one.star <= stars then at = i end end
	end
	return list, at
end

------------------------------------------------------------------ the window
-- ctx: data(), share(spurt) -> 0..1 of the way to that spurt, train(), hall()
function Road.Start(ctx)
	local modal = Kit.Modal({ name = "RoadPage", title = "Your road", icon = "star", width = 770, height = 290 })
	local api, picked, place, toStars
	-- how far the next stop is, and what its button does: share or nil, state word, button word, button
	local function next_(one, data): (number?, string?, string?, (() -> ())?)
		if one.hall then
			if HallOfFame.CanEnter(data) then return nil, "Ready!", "Go", ctx.hall end
			return nil, nil, nil, nil
		end
		if one.star then
			if type(data.fame) == "table" and data.fame.legend == true then return (HallOfFame.TrainProgress(data)), nil, "Train", ctx.train end
			return nil, "Next", nil, nil
		end
		local share = ctx.share(one.spurt)
		if share >= 1 then return nil, "Ready!", "Grow", ctx.train end
		return share, nil, "Train", ctx.train
	end
	local function draw(stage: Frame)
		local data = ctx.data()
		if not data then return end
		local list, at = Road.List(data)
		local hallAt
		for i, one in ipairs(list) do if one.hall then hallAt = i end end
		local now = picked and list[picked] and picked or math.min(at + 1, #list)
		-- the road
		local grid = Glow.New("ScrollingFrame", { Name = "Road", Position = UDim2.fromOffset(16, 58), Size = UDim2.fromOffset(812, 240), ScrollBarThickness = 5, ScrollBarImageColor3 = C.Quiet, ScrollBarImageTransparency = 0.2,
			ScrollingDirection = Enum.ScrollingDirection.X, ClipsDescendants = true, CanvasSize = UDim2.fromOffset(#list * STEP + 14, 0) }, stage)
		local made = {}
		local function card(i: number)
			local one = list[i]
			local x = 10 + (i - 1) * STEP
			if i < #list then
				local link = Glow.New("Frame", { Name = "Link", BackgroundColor3 = Color3.fromHex("#06070A"), BackgroundTransparency = 0, Position = UDim2.fromOffset(x + WIDE - 2, 106), Size = UDim2.fromOffset(STEP - WIDE + 4, 12) }, grid)
				Glow.New("Frame", { Name = "On", BackgroundColor3 = if i < at then (if M.A then Color3.fromHex("#4BE07F") else C.Gold) else Color3.fromHex("#3A4152"), BackgroundTransparency = 0, Position = UDim2.fromOffset(0, 3), Size = UDim2.new(1, 0, 0, 6) }, link)
			end
			local isNext = i == at + 1
			local far = i > at + 1
			local face = M.Card(grid, one.id, x, 8, WIDE, HIGH, M.Of(if isNext then "best" else "Row"), isNext, function()
				api.click()
				picked = if isNext then nil else i
				api.refresh()
			end, { at = { WIDE / 2, 66 }, picked = i == (picked or at), calm = far })
			M.Icon(face, one.art, (WIDE - 88) / 2, 18, 88, { Name = "Picture", ImageTransparency = if far then 0.45 else 0 })
			M.Text(face, one.name, if #one.name > 10 then 19 else 24, 5, 118, WIDE - 10, if far then C.Quiet else nil, nil, { Name = "Name" })
			M.Text(face, one.line, 18, 5, 146, WIDE - 10, if far then C.Quiet else C.Coin, nil, { Name = "Line" })
			if i < at then M.Text(face, "Reached", 20, 5, 176, WIDE - 10, C.Quiet, nil, { Name = "State" })
			elseif i == at then M.Text(face, "You!", 27, 5, 173, WIDE - 10, nil, nil, { Name = "State" })
			elseif far then M.Lock(face, WIDE / 2 - 14, 173, 28)
			else
				local share, word = next_(one, data)
				if share then
					local _, set = M.Bar(face, false, 12, 176, WIDE - 24, 22)
					set(share)
					M.Text(face, math.floor(share * 100) .. "%", 18, 12, 180, WIDE - 24, nil, nil, { Name = "State" })
				elseif word then M.Text(face, word, 25, 5, 174, WIDE - 10, nil, nil, { Name = "State" })
				else M.Lock(face, WIDE / 2 - 14, 173, 28) end
			end
		end
		-- (only the cards near the screen are made: the road with all its stars is long)
		local screen = Glow.Screen()
		local k = M.Fit(screen) * screen.unit
		local function scale(): number return if grid.AbsoluteSize.X > 0 then grid.AbsoluteSize.X / 812 else k end
		local function near()
			local from = math.floor(place / STEP)
			for i = math.max(1, from), math.min(#list, from + 7) do
				if not made[i] then
					made[i] = true
					card(i)
				end
			end
		end
		if not place then place = math.max(0, ((if toStars and hallAt then math.max(hallAt, at) else at) - 2) * STEP) end
		place = math.min(place, math.max(0, #list * STEP + 14 - 812))
		near()
		local ready = false
		grid:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			if not ready or not grid.Parent then return end
			place = grid.CanvasPosition.X / scale()
			near()
		end)
		task.defer(function()
			if not grid.Parent then return end
			grid.CanvasPosition = Vector2.new(place * scale(), 0)
			ready = true
		end)
		-- below: what the picked stop gives, and the one button
		local one = list[now]
		local isNext = now == at + 1
		local _, _, word, go = nil, nil, nil, nil
		if isNext then _, _, word, go = next_(one, data) end
		local face = M.Card(stage, "Band", 26, 303, 792, 72, M.Of("Row"), false, nil, { at = { 42, 36 } })
		M.Icon(face, one.art, 10, 5, 62, { Name = "Picture" })
		local room = 792 - 88 - (if go then 190 else 16)
		M.Text(face, (if isNext then "Next: " else "") .. one.name, 26, 84, 10, room, nil, LEFT, { Name = "What" })
		M.Text(face, one.says, 19, 84, 42, room, C.Coin, LEFT, { Name = "Gives" })
		if go and word then
			M.Button(face, "Main", "green", word, 25, 792 - 178, 12, 166, 46, function()
				api.click()
				modal.close()
				go()
			end)
		end
	end
	api = M.Window(modal, { name = "Road", title = "Your Road", art = "star_blue", key = function()
		local data = ctx.data()
		if not data then return "" end
		local spurts = tonumber(data.growthSpurts) or 0
		local fame = type(data.fame) == "table" and data.fame.legend == true
		return `{spurts} {HallOfFame.StarsOf(data)} {HallOfFame.Qualified(data)} {HallOfFame.CanEnter(data)} {picked} {if fame then math.floor(HallOfFame.TrainProgress(data) * 100) else math.floor(ctx.share(spurts + 1) * 100)}`
	end, draw = draw, closed = function() picked, place = nil, nil end })
	return { modal = modal, refresh = api.refresh, open = function(stars: boolean?)
		if modal.isOpen() then return end
		picked, place, toStars = nil, nil, stars == true
		modal.open()
		api.open()
	end }
end
return Road
