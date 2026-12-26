-- IconMenus.Xmas: the whole Christmas window: Days, Prizes, Climb, Present. Prices, chances and what a tap does come from AdventClient (ctx).
-- The Saturday drop has no tab of its own any more: there is only one, and it is open, so it stands in Prizes (24 Dec; "SAT 12 DEC" was the day it opened).
local M = require(script.Parent)
local Paint = require(script.Parent.Paint)
local Pieces = require(script.Parent.Parent.Pieces)
local C = M.Color
local LEFT = Enum.TextXAlignment.Left
local Xmas = {}
Xmas.Tabs = { { id = "Calendar", text = "Days", art = "calendar" }, { id = "Rewards", text = "Prizes", art = "gifts" }, { id = "Climb", text = "Climb", art = "trophy" }, { id = "Present", text = "Present", art = "gift_red" } }

-- a green button with the Robux sign and a price
local function robux(parent: Instance, name: string, price: number, size: number, x: number, y: number, w: number, h: number, fn: () -> ())
	local b, word = M.Button(parent, name, "green", tostring(price), size, x, y, w, h, fn)
	local s = math.floor(size * 0.95)
	word.Position += UDim2.fromOffset(s / 2 + 1, 0)
	Pieces.Icon("robux", Color3.new(1, 1, 1), { Name = "Robux", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, -size * 0.29 * #tostring(price) - 2, 0.5, -2), Size = UDim2.fromOffset(s, s), ZIndex = word.ZIndex, Parent = word.Parent })
	return b
end
local asked = {} -- (you tapped Get: the big band comes when it is yours)
-- one prize you get for candy canes. it: id, name, image, perk, price, color, state = "soon" | "save" | "ready" | "mine" | "worn", left (soon), step (Climb)
local function prize(stage: Instance, api, ctx, it, x: number, w: number, have: number)
	local face = M.Card(stage, "Prize" .. it.id, x, 66, w, 308, M.Of("Prize"), true, nil, { calm = it.state == "soon", ready = it.state == "ready", at = { w / 2, 78 } })
	local pic = M.Icon(face, it.image, (w - 146) / 2, 8, 146)
	if it.step then M.Text(face, tostring(it.step), 42, 12, 10, 44, nil, LEFT) end
	M.Text(face, it.name, 26, 8, 158, w - 16)
	M.Text(face, it.perk, 18, 8, 192, w - 16)
	if it.state == "save" or it.state == "ready" then
		local _, set = M.Bar(face, it.state == "ready", 18, 220, w - 36, 16)
		set(have / it.price)
		M.Text(face, if it.state == "ready" then "Ready!" else ctx.format(math.min(have, it.price)) .. " / " .. ctx.format(it.price), 16, 18, 220, w - 36)
	end
	if asked[it.id] and (it.state == "mine" or it.state == "worn") then
		asked[it.id] = nil
		if M.Skin() then require(script.Parent.Motion).Band(it.name .. "!", M.Of("best")) end
	end
	local function go()
		api.once("prize" .. it.id, function()
			if it.state == "ready" then asked[it.id] = true end
			ctx.use(it.id)
		end)
	end
	local by, bh = 246, 50
	if it.state == "soon" then M.Button(face, "Soon", "off", "In " .. it.left, 22, 16, by, w - 32, bh)
	elseif it.state == "worn" then
		local _, word = M.Button(face, "TakeOff" .. it.id, "glass", "Wearing", 24, 16, by, w - 32, bh, go)
		M.Icon(word.Parent, "check", w - 78, 8, 32)
	elseif it.state == "mine" then M.Button(face, "Wear" .. it.id, "green", "Wear", 28, 16, by, w - 32, bh, go)
	else
		local text = (if it.state == "ready" then "Get  " else "") .. ctx.format(it.price)
		local _, word = M.Button(face, "Get" .. it.id, if it.state == "ready" then "green" else "glass", text, 26, 16, by, w - 32, bh, go)
		word.Position -= UDim2.fromOffset(17, 0)
		M.Icon(word.Parent, "cane", (w - 32) / 2 + #text * 7 - 10, 6, 36)
	end
	ctx.seen(it.id, face, pic)
end
local function prizes(stage: Instance, api, ctx, list, width: number)
	local w = (width - 8 * (#list - 1)) / math.max(#list, 1)
	for i, it in ipairs(list) do prize(stage, api, ctx, it, 24 + (i - 1) * (w + 8), w, ctx.canes()) end
end
local function rewards(stage: Instance, api, ctx)
	-- (what is for sale: canes, the pass, a present for a friend; nothing for sale = the prizes take the whole page)
	local x, w, packs, pass = 556, 272, ctx.packs(), ctx.pass()
	local none = #packs == 0 and not pass and not ctx.gift
	prizes(stage, api, ctx, ctx.prizes(), if none then 804 else 524)
	for i, p in ipairs(packs) do
		local face = M.Card(stage, "Pack" .. p.key, x, 66 + (i - 1) * 62, w, 56, M.Of("CanePack"), false, nil, { at = false })
		M.Icon(face, "cane", 8, 5, 46)
		M.Text(face, "+" .. ctx.format(p.canes), 24, 58, if p.more then 8 else 18, 100, nil, LEFT)
		if p.more then M.Text(face, p.more .. "% more", 16, 58, 34, 100, C.Coin, LEFT) end
		robux(face, "Buy" .. p.key, p.price, 20, 164, 8, 98, 40, function()
			api.click()
			p.buy()
		end)
	end
	if pass then
		local face = M.Card(stage, "PackPass", x, 252, w, 62, M.Of("BigPass"), true, nil, { at = false })
		M.Icon(face, "starwings", 4, 8, 46)
		M.Text(face, "Holiday Pass", 16, 52, 10, 118, nil, LEFT)
		M.Text(face, "2x canes", 16, 52, 34, 100, nil, LEFT)
		if pass.mine then M.Icon(face, "check", 214, 10, 42) else robux(face, "BuyPass", pass.price, 19, 176, 11, 88, 40, function()
			api.click()
			pass.buy()
		end) end
	end
	if ctx.gift then
		local _, word = M.Button(stage, "Gift", "glass", "Gift a friend", 20, x, 322, w, 50, function()
			api.click()
			ctx.gift()
		end)
		M.Icon(word.Parent, "gift_red", 10, 5, 38)
	end
end
local function present(stage: Instance, api, ctx)
	local P, have = ctx.present, ctx.canes()
	local got = P.got() -- (what came out of the last one)
	local w = 296
	local face = M.Card(stage, "Star", 24, 66, w, 308, if got then M.Rare(got.rarity) else M.Of("StarPresent"), true, nil, { at = { w / 2, 100 } })
	local pic = M.Icon(face, if got then got.art else "gift_red", (w - 158) / 2, 14, 158)
	M.Text(face, if got then got.text else "Star Present", if got then 22 else 28, 10, 184, w - 20, nil, nil, { TextWrapped = true, Size = UDim2.fromOffset(w - 20, 56) })
	local enough = have >= P.price
	local text = (if got then "Again  " else "Open  ") .. P.price
	local _, word = M.Button(face, "Main", if enough then "green" else "glass", text, 26, 16, 246, w - 32, 50, function() api.once("present", P.open) end)
	word.Position -= UDim2.fromOffset(17, 0)
	M.Icon(word.Parent, "cane", (w - 32) / 2 + #text * 7 - 10, 6, 36)
	P.seen(pic)
	for i, r in ipairs(P.list) do
		local x, y = 328 + (i - 1) % 2 * 252, 66 + (i - 1) // 2 * 95
		local f = M.Card(stage, "In" .. i, x, y, 248, 89, M.Rare(r.rarity), false, nil, { at = { 44, 44 } })
		M.Icon(f, if M.A and r.art == "tub" and string.find(r.text, "^Pump") then "pump" else r.art, 8, 11, 66)
		M.Text(f, r.text, 16, 77, 9, 108, nil, LEFT, { TextWrapped = true, Size = UDim2.fromOffset(108, 64), TextYAlignment = Enum.TextYAlignment.Center })
		M.Text(f, r.chance, 23, 184, 32, 58, M.Rare(r.rarity))
	end
	M.Text(stage, "Same chances for everyone", 16, 328, 355, 500, C.Quiet)
end
-- ctx: canes(), format(n), prizes(), climb() (lists for `prize`), use(id), seen(id, face, picture), packs(), pass(), gift(), present; and: modal, tab(), openTab(id), days, state(day), canes(), prize (day 24's name), open(day), openAll(), how(), invite(), inviteCanes
function Xmas.Start(ctx)
	-- (25 Dec) card and present in turn: a present never has the colour of its card, and every row starts with the next pair
	local PAIR = { "gift_green", "gift_red", "gift_purple" }
	local api
	local function ready(): number
		local n = 0
		for day = 1, ctx.days do if ctx.state(day) == "ready" then n += 1 end end
		return n
	end
	api = M.Window(ctx.modal, { name = "Xmas", title = "Xmas", art = "calendar", color = "xmas", small = true, tabs = Xmas.Tabs, tab = ctx.tab,
		pick = function(id)
			ctx.openTab(id)
			api.refresh()
		end,
		key = function()
			local out = { tostring(ctx.canes()), if ctx.tab() == "Calendar" then ctx.left() else ctx.now() }
			for day = 1, ctx.days do table.insert(out, string.sub(ctx.state(day), 1, 1)) end
			return table.concat(out)
		end,
		draw = function(stage)
			M.Icon(stage, "cane", 684, 10, 38)
			M.Text(stage, if M.A then ctx.format(ctx.canes()) else tostring(ctx.canes()), 22, 722, 19, 54, nil, LEFT)
			local tab = ctx.tab()
			if tab == "Rewards" then return rewards(stage, api, ctx) elseif tab == "Climb" then return prizes(stage, api, ctx, ctx.climb(), 804) elseif tab == "Present" then return present(stage, api, ctx) end
			local n, newest = ready(), 0
			for day = 1, ctx.days - 1 do if ctx.state(day) == "ready" then newest = day end end
			for day = 1, ctx.days - 1 do
				local state = ctx.state(day)
				local hot = state == "ready"
				local x, y = 24 + (day - 1) % 6 * 88, 66 + (day - 1) // 6 * 78
				local present, done = PAIR[((day - 1) % 6 + (day - 1) // 6) % 3 + 1], state == "claimed"
				local face = M.Card(stage, "Day" .. day, x, y, 82, 72, M.Of("Calendar"), hot, if state == "claimed" then nil else function()
					if hot then api.once("day" .. day, function() ctx.open(day) end) else ctx.open(day) end
				end, { calm = not hot, ready = hot, at = false, picked = day == newest })
				M.Icon(face, present, if hot then 15 else 11, if hot then -6 else 2, if hot then 54 else 62, { ImageTransparency = if done then 0.55 elseif hot then 0 else 0.25 })
				M.Text(face, tostring(day), 17, if M.Skin() then 9 else 7, 6, 40, nil, LEFT)
				if hot and M.Skin() then M.Go(face, "Open!", 17, 6, 44, 70, 23) elseif hot then M.Text(face, "Open!", 18, 2, 49, 78)
				elseif state == "claimed" then M.Icon(face, "check", 17, 12, 48) else M.Lock(face, 56, 44, 21) end
			end
			if n >= 2 then
				local b = M.Button(stage, "OpenAll", "green", "Open\nall " .. n, 19, 464, 304, 82, 62, function() api.once("all", ctx.openAll) end)
				local word = b:FindFirstChild("Word", true)
				word.Size = UDim2.new(1, -8, 0, 50)
			end
			local state = ctx.state(ctx.days)
			local last = M.Card(stage, "Day" .. ctx.days, 562, 66, 266, 308, M.Of("BigDay"), true, nil, { at = { 133, 88 } })
			M.Text(last, tostring(ctx.days), 46, 14, 10, 90, nil, LEFT)
			M.Icon(last, "gifts", 58, 14, 150)
			M.Text(last, ctx.prize, 29, 8, 166, 250, C.Sky)
			M.Button(last, "How", "glass", "?", 20, 220, 10, 36, 34, function()
				api.click()
				ctx.how()
			end)
			if state == "ready" then M.Button(last, "Main", "green", "Open!", 30, 16, 202, 234, 50, function() api.once("last", function() ctx.open(ctx.days) end) end)
			else M.Button(last, "Wait", "off", if state == "claimed" then "Opened!" else ctx.left(), 25, 16, 202, 234, 50) end
			local _, word = M.Button(last, "Invite", "glass", "Invite  +" .. ctx.inviteCanes, 18, 16, 260, 234, 40, function()
				api.click()
				ctx.invite()
			end)
			M.Icon(word.Parent, "cane", 186, 4, 32)
		end })
	return api
end
return Xmas
