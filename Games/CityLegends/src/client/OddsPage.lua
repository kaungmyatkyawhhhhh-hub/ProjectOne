--[[
	OddsPage (client, 24 Dec 2026): the ODDS page of the crates: every chance, how many cars each rarity has, and the
	rules in plain words. Every number is read from shared/CrateRules (and SkyfreightRules), nothing is typed here.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local CrateLogic = require(Shared:WaitForChild("CrateLogic"))
local CrateRules = require(Shared:WaitForChild("CrateRules"))
local SkyfreightRules = require(Shared:WaitForChild("SkyfreightRules"))
local S = require(Shared:WaitForChild("Strings"))
local K = require(script.Parent:WaitForChild("MarketKit"))
local UI = require(script.Parent:WaitForChild("UI"))

local new = UI.kit.new
local OddsPage = {}

-- list: the crates to choose from. pity: { crate = { tier = counter } }. back(): to the shop
function OddsPage.show(win, crate, list, pity, back)
	local v, W, H = win.v, win.W, win.bodyH
	local body = win.newBody()
	local rule = CrateRules.Cash[crate] or SkyfreightRules
	local pools = CrateLogic.pools(Cars.List)
	win.setTitle(S.get("odds.title"))

	-- BACK and one button per crate
	local x = 0
	K.button(body, 0, 0, v.bw, v.bh, v, "plain", S.get("odds.back"), "", back)
	x = v.bw + v.g
	local bw = math.min((W - x - (#list - 1) * v.g) / #list, v.bw * 2.2)
	for _, other in ipairs(list) do
		local kind = "plain"
		if other == crate then
			kind = "gold"
		end
		K.button(body, x, 0, bw, v.bh, v, kind, S.get("crate.name." .. other), "", function()
			if other ~= crate then
				OddsPage.show(win, other, list, pity, back)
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
	local rowH = math.min((h - gap * (#rows - 1)) / #rows, v.bh * 1.25)
	for i, name in ipairs(rows) do
		local c = K.RARITY[name]
		local f = K.card(body, 0, top + (i - 1) * (rowH + gap), leftW, rowH, v)
		new("Frame", { BackgroundColor3 = c[1], BorderSizePixel = 0, Position = UDim2.fromOffset(v.p * 0.7, rowH * 0.18), Size = UDim2.fromOffset(4, rowH * 0.64), Parent = f }, { K.corner(2) })
		local tx = v.p * 0.7 + 4 + v.p * 0.8
		K.text(f, K.rarityName(name), v.fn * 0.8, tx, rowH * 0.12, leftW * 0.42, rowH * 0.76, { FontFace = K.HEAVY, TextColor3 = c[2] })
		local n = #pools[name]
		local cars = S.get("odds.cars", n)
		if n == 1 then
			cars = S.get("odds.car")
		end
		K.text(f, cars, v.fs * 1.1, leftW * 0.5, rowH * 0.12, leftW * 0.22, rowH * 0.76, { TextColor3 = K.GREY })
		K.text(f, string.format("%g%%", rule.odds[name]), v.fn, leftW * 0.72, rowH * 0.1, leftW * 0.28 - v.p, rowH * 0.8, { FontFace = K.HEAVY, TextXAlignment = Enum.TextXAlignment.Right })
	end

	-- right: the rules in words
	local percent = math.floor(CrateRules.DupRefund * 100 + 0.5)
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
	table.insert(lines, S.get("odds.dup", percent))
	table.insert(lines, S.get("odds.sell", percent))
	table.insert(lines, S.get("odds.airport"))
	local rx = leftW + v.g
	local f = K.card(body, rx, top, W - rx, h, v)
	local lineH = (h - v.p * 1.4) / #lines
	for i, str in ipairs(lines) do
		local y = v.p * 0.7 + (i - 1) * lineH
		new("Frame", { BackgroundColor3 = K.GOLD, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(v.p, y + lineH / 2), Size = UDim2.fromOffset(4, 4), Parent = f }, { K.corner(2) })
		K.text(f, str, v.fs * 1.1, v.p + 12, y, W - rx - 2 * v.p - 12, lineH - 2, { FontFace = K.MEDIUM, TextColor3 = K.hex("#e1e5ee") })
	end
end

return OddsPage
