--[[
	OddsPage (client, 24 Dec 2026): the ODDS page of the crates: the chance of each rarity, then either every car that can come
	out with its own chance (Roblox's rule for paid random items, 25 Dec: every outcome, before the buy) or the rules in plain
	words. Every number is read from shared/CrateRules (and SkyfreightRules), nothing is typed here.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local CrateLogic = require(Shared:WaitForChild("CrateLogic"))
local CrateRules = require(Shared:WaitForChild("CrateRules"))
local SkyfreightRules = require(Shared:WaitForChild("SkyfreightRules"))
local S = require(Shared:WaitForChild("Strings"))
local K = require(script.Parent:WaitForChild("MarketKit"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local UI = require(script.Parent:WaitForChild("UI"))

local new = UI.kit.new
local OddsPage = {}

-- a chance in words: five digits that count, as many as Roblox asks for ("3.8667%", "0.083333%")
local function percent(n)
	return string.format("%.5g%%", n)
end

-- every car of the crate under its rarity, with the chance of each
local function theCars(f, v, w, h, rows, odds, pools, full)
	local scroll = new("ScrollingFrame", { Name = "Cars", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(w, h), CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = math.max(4, v.g * 0.5), ScrollBarImageColor3 = Pack.SCROLL, ZIndex = 3, Parent = f })
	local x, y = v.p, v.p * 0.6
	local cw = (w - 2 * v.p - v.g) / 2
	local hh, lh = v.fn * 1.35, v.fs * 1.45
	for _, name in ipairs(rows) do
		local c = K.RARITY[name]
		local chance = odds[name] or 0
		local each = S.get("odds.each", percent(chance / #pools[name]))
		if full[name] then
			each = S.get("odds.haveAll", percent(chance))
		end
		K.text(scroll, K.rarityName(name), v.fn * 0.85, x, y, cw * 0.7, hh, { FontFace = K.HEAVY, TextColor3 = c[2]:Lerp(K.WHITE, 0.25), ZIndex = 3 })
		K.text(scroll, each, v.fs * 1.15, x + cw * 0.7, y, 2 * cw + v.g - cw * 0.7, hh, { TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3 })
		y = y + hh
		for i, id in ipairs(pools[name]) do
			K.text(scroll, Cars.get(id).Name, v.fs, x + ((i - 1) % 2) * (cw + v.g), y + math.floor((i - 1) / 2) * lh, cw, lh, { FontFace = K.MEDIUM, TextColor3 = K.hex("#e4e8f1"), ZIndex = 3 })
		end
		y = y + math.ceil(#pools[name] / 2) * lh + v.g
	end
	K.text(scroll, S.get("odds.rounded"), v.fs * 0.9, x, y, w - 2 * v.p, lh * 1.8, { FontFace = K.MEDIUM, TextColor3 = K.GREY, TextWrapped = true, ZIndex = 3 })
	scroll.CanvasSize = UDim2.fromOffset(0, y + lh * 1.8 + v.p * 0.5)
end

-- list: the crates to choose from. state: the server's (pity, sky). back(): to the shop
function OddsPage.show(win, crate, list, state, back, rulesTab)
	local v, W, H = win.v, win.W, win.fullH
	local body = win.newBody()
	win.foot(false)
	local rule = CrateRules.Cash[crate] or SkyfreightRules
	local pity = state.pity
	local odds = CrateLogic.now(rule, pity[crate] or {})
	local pools, full = CrateLogic.pools(Cars.List), {}
	if rule.NoDoubles then
		pools, full = state.sky.left, state.sky.full -- (what this player can still get)
	end
	win.setTitle(S.get("odds.title"))

	-- BACK and one button per crate
	local x = 0
	K.button(body, 0, 0, v.bw, v.bh, v, "plain", S.get("odds.back"), "", back)
	x = v.bw + v.g
	local bw = math.min((W - x - (#list - 1) * v.g) / #list, v.bw * 2.2)
	for _, other in ipairs(list) do
		local kind = "plain"
		if other == crate then
			kind = "pick"
		end
		K.button(body, x, 0, bw, v.bh, v, kind, S.get("crate.name." .. other), "", function()
			if other ~= crate then
				OddsPage.show(win, other, list, state, back, rulesTab)
			end
		end)
		x = x + bw + v.g
	end

	-- left: the chances
	local top = v.bh + v.g
	local h = H - top
	local leftW = math.floor((W - v.g) * 0.47)
	local rows = {}
	for _, name in ipairs(CrateLogic.ORDER) do
		if (rule.odds[name] or 0) > 0 then
			table.insert(rows, name)
		end
	end
	local gap = v.g * 0.6
	local rowH = (h - gap * (#rows - 1)) / #rows
	for i, name in ipairs(rows) do
		local c = K.RARITY[name]
		local f = K.card(body, 0, top + (i - 1) * (rowH + gap), leftW, rowH, v, false, K.look(c[1]))
		local tx = v.p * 1.2
		K.text(f, K.rarityName(name), v.fn * 0.8, tx, rowH * 0.12, leftW * 0.42, rowH * 0.76, { FontFace = K.HEAVY, ZIndex = 3 })
		local n = #pools[name]
		local cars = S.get("odds.cars", n)
		if n == 1 then
			cars = S.get("odds.car")
		end
		K.text(f, cars, v.fs * 1.1, leftW * 0.5, rowH * 0.12, leftW * 0.22, rowH * 0.76, { TextColor3 = c[2]:Lerp(K.WHITE, 0.35), ZIndex = 3 })
		K.text(f, string.format("%g%%", odds[name] or 0), v.fn, leftW * 0.72, rowH * 0.1, leftW * 0.28 - v.p, rowH * 0.8, { FontFace = K.HEAVY, ZIndex = 3, TextXAlignment = Enum.TextXAlignment.Right })
	end

	-- right: every car, or the rules in words
	local rx = leftW + v.g
	local tw = (W - rx - v.g) / 2
	for i, key in ipairs({ "odds.carsTab", "odds.rulesTab" }) do
		local on = (i == 2) == (rulesTab == true)
		K.button(body, rx + (i - 1) * (tw + v.g), top, tw, v.bh * 0.8, v, if on then "pick" else "plain", S.get(key), "", function()
			if not on then
				OddsPage.show(win, crate, list, state, back, i == 2)
			end
		end)
	end
	local ty = top + v.bh * 0.8 + v.g
	local f = K.card(body, rx, ty, W - rx, H - ty, v)
	h = H - ty
	if not rulesTab then
		theCars(f, v, W - rx, h, rows, odds, pools, full)
		return
	end
	local share = math.floor(CrateRules.DupRefund * 100 + 0.5)
	local lines = { S.get("odds.same") }
	if rule.pity then
		for _, tier in ipairs({ "Legendary", "Hypercar" }) do
			local limit = rule.pity[tier]
			if limit then
				table.insert(lines, S.get("odds.pity." .. tier, limit, CrateLogic.left(rule, pity[crate] or {}, tier)))
			end
		end
		table.insert(lines, S.get("odds.onTop"))
	end
	if rule.NoDoubles then
		table.insert(lines, S.get("odds.noDup", share))
		table.insert(lines, S.get("crate.noSell"))
	else
		table.insert(lines, S.get("odds.dup", share))
		table.insert(lines, S.get("odds.sell", share))
	end
	table.insert(lines, S.get("odds.airport"))
	local lineH = (h - v.p * 1.4) / #lines
	for i, str in ipairs(lines) do
		local y = v.p * 0.7 + (i - 1) * lineH
		new("Frame", { BackgroundColor3 = K.GOLD, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(v.p, y + lineH / 2), Size = UDim2.fromOffset(v.g * 0.7, v.g * 0.7), Rotation = 45, ZIndex = 3, Parent = f })
		K.text(f, str, v.fs * 1.1, v.p + v.g * 1.8, y, W - rx - 2 * v.p - v.g * 1.8, lineH - 2, { TextColor3 = K.hex("#e4e8f1"), ZIndex = 3 })
	end
end

return OddsPage
