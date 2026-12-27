-- IconMenus.Items: what you own. Tap a card = the big picture, its facts and its buttons on the right. InventoryClient makes the entries and does the work.
local M = require(script.Parent)
local Shared = script.Parent.Parent.Parent
local IconArt = require(Shared.Config.IconArt)
local C = M.Color
local Items = {}
local ACT = { Use = "Use!", Equip = "Wear", Unequip = "Take off", Hide = "Hide", Show = "Show" }
local STAT = { ["EXP"] = "star_blue", ["Coins"] = "coins", ["Rep speed"] = "bolt", ["Stamina regen"] = "treadmill", ["Max stamina"] = "treadmill", ["Luck"] = IconArt.For("stat:Luck", "gifts"), ["Lasts"] = "clock", ["Time"] = "clock",
	["Holds up to"] = "barbell" }

local SHORT = { TitanSerum = "Titan", MonsterMix = if M.A then "Auto Mix" else "Monster", BeastFormula = "Beast", StaminaSupp = if M.A then "Recovery" else "Recover", ElitePreWorkout = "Pump", GainsSupp = if M.A then "Gains" else "EXP mix", GymMeal = "Meal", Shake = "Shake" }
-- (bright look) each food has its own colour, here and in the item bar
local function boostOf(entry): string? return string.match(entry.key, "^boost:(.+)$") end
function Items.Name(entry): string return SHORT[boostOf(entry) or ""] or entry.name or "" end

-- a boost's three facts: { picture, word }
function Items.Facts(item): { { string } }
	local fx = item.effects or {}
	local out = {}
	local function add(art, text) if #out < 3 then table.insert(out, { art, text }) end end
	local function more(m) return if m >= 2 then "x" .. math.floor(m * 10 + 0.5) / 10 else "+" .. math.floor((m - 1) * 100 + 0.5) .. "%" end
	if item.refill or item.shake then add("treadmill", "Full") end
	if item.shake then add("star_blue", string.match(item.short or "", "[%+x][%d%.]+%%?") or "EXP") end
	if fx.gains then add("star_blue", more(fx.gains)) end
	if fx.coins then add("coins", more(fx.coins)) end
	if fx.repSpeed then add("bolt", more(fx.repSpeed)) end
	if fx.repAdd then add("bolt", "x" .. fx.repAdd) end
	if fx.staminaCost then add("treadmill", "-" .. math.floor((1 - fx.staminaCost) * 100 + 0.5) .. "%") end
	if fx.endless then add("treadmill", "No rest") end
	local lasts = item.duration and string.gsub(item.duration, " s$", " sec") or (item.seconds and math.floor(item.seconds / 60 + 0.5) .. " min")
	if lasts then
		while #out > 2 do table.remove(out) end
		add("clock", lasts)
	end
	return out
end

-- ctx: modal, close, tabs (Items, Auras, Bars, Ranks), tab(), pickTab(id), entries(tab) -> list, locked(tab), coach(), boost(id) -> Config/Boosts item, icon(entry, parent, props) for a picture of the kit
function Items.Start(ctx)
	local ART = { Items = "shaker", Auras = "star_fire", Bars = "barbell", Ranks = "trophy" }
	local WORD = { Items = "Bag" } -- (food and gear, skins, shirts)
	local picked = {} -- tab -> entry key
	local tabs = {}
	for _, tab in ipairs(ctx.tabs) do table.insert(tabs, { id = tab.id, text = WORD[tab.id] or tab.text, art = ART[tab.id] }) end

	local function colorOf(entry): Color3
		if boostOf(entry) then return M.Of("Snack") end
		if entry.glow then return entry.glow end -- (an aura keeps its own colour: it tells which one it is)
		if entry.tier then return M.Of("Bars") end
		if entry.rank then return M.Of("Ranks") end
		return M.Of("Snack")
	end
	local function picture(parent, entry, x, y, s)
		if M.A then -- (look A: a real product is slimmer than the old round icons, so it is drawn bigger; the meal is wide: its number stays free)
			if s == 104 then x, y, s = if boostOf(entry) == "GymMeal" then 13 else 22, if boostOf(entry) == "GymMeal" then 3 else -5, if boostOf(entry) == "GymMeal" then 116 else 120
			elseif s == 124 then x, y, s = 71, -22, 134 end
		end
		local art = IconArt.Item[boostOf(entry) or ""]
		local props = { ImageTransparency = if entry.dim then 0.5 else 0, ImageColor3 = entry.imageColor or Color3.new(1, 1, 1) }
		if art then return M.Icon(parent, art, x, y, s, props) end
		if entry.key == "roll" then return M.Icon(parent, "star_fire", x, y, s, props) end
		local own = IconArt.For(entry.key, if M.A and string.sub(entry.key, 1, 5) == "rank:" then (if entry.rank then "rank_" .. tostring(entry.rank.id) else "lock") else nil) -- (look A: every bar and every rank its own)
		if own then return M.Icon(parent, own, x, y, s, props) end
		if M.Skin() and ctx.tab() == "Bars" then return M.Icon(parent, "barbell", x, y, s, props) end -- (the old bar pictures have specks round them that show on a bright card)
		if entry.image and entry.image ~= "" then return M.Icon(parent, entry.image, x, y, s, props) end
		if entry.rank or string.sub(entry.key, 1, 5) == "rank:" then return M.Icon(parent, "trophy", x, y, s, props) end
		return ctx.icon(entry, parent, { Name = "Icon", Position = UDim2.fromOffset(x + s * 0.1, y + s * 0.1), Size = UDim2.fromOffset(s * 0.8, s * 0.8) })
	end
	-- three facts, each one picture and one short word
	local function facts(entry): { { any } }
		local id = boostOf(entry)
		local out = {}
		if id then
			return Items.Facts(ctx.boost(id) or {})
		else
			for _, row in ipairs(entry.tip and entry.tip.rows or {}) do
				if #out < 3 then
					local art = STAT[row.label] or (if string.find(row.label, "strength", 1, true) then "dumbbell" else "star_blue")
					table.insert(out, { art, row.value })
				end
			end
			if entry.sub and not entry.rank and #out < 3 then table.insert(out, { "barbell", entry.sub }) end
		end
		return out
	end
	local function list(): { any } return ctx.entries(ctx.tab()) end
	local function wearing(entry): boolean return entry.equipped == true and entry.tape == "Wearing" end -- (a skin: it covers all of you, so its card says it in a word)
	local function chosen(entries)
		local key = picked[ctx.tab()]
		for _, entry in ipairs(entries) do if entry.key == key then return entry end end
		if ctx.tab() ~= "Items" then for _, entry in ipairs(entries) do if entry.equipped then return entry end end end
		return entries[1]
	end
	-- the one line worth reading: how long it still runs, its price, its number; without facts, what it does
	local function note(entry, count: number): string
		local tip = entry.tip or {}
		if entry.rank then return "" end
		for _, line in ipairs(tip.lines or {}) do
			local left, price = string.match(line, "^Running: (.+) left"), string.match(line, "^([%d,%.]+) coins at")
			if left then return "On for " .. left end
			if price then return "Price: " .. price .. " coins" end
		end
		local number = string.match(tip.title or "", "#%d+$")
		if number then return "Yours is " .. number end
		if count > 0 then return "" end
		for _, line in ipairs(tip.lines or {}) do if line ~= "" then return line end end
		return ""
	end
	local at = Vector2.zero
	local api
	api = M.Window(ctx.modal, { name = "Items", title = "Items", art = IconArt.Button.Items, tabs = tabs, tab = ctx.tab, close = ctx.close,
		pick = function(id)
			if ctx.locked(id) then return end
			at = Vector2.zero
			ctx.pickTab(id)
			api.refresh()
		end,
		key = function()
			local out = { tostring(picked[ctx.tab()]) }
			for _, e in ipairs(list()) do table.insert(out, table.concat({ e.key, tostring(e.count), e.main and e.main.text or "", e.chip and e.chip.text or "", e.chip2 and e.chip2.text or "", tostring(e.equipped), tostring(e.dim), e.sub or "" }, "~")) end
			local now = chosen(list())
			if now then table.insert(out, note(now, 1)) end
			if ctx.tab() == "Ranks" then table.insert(out, (ctx.rank())) end
			return table.concat(out, "|")
		end,
		draw = function(stage)
			local entries = list()
			if #entries == 0 then
				M.Icon(stage, IconArt.Button.Items, 342, 78, 160)
				M.Text(stage, "Nothing here yet!", 34, 172, 244, 500)
				M.Button(stage, "Main", "green", "Go to Coach Dex", 24, 282, 302, 280, 54, function()
					api.click()
					ctx.coach()
				end)
				return
			end
			local now = chosen(entries)
			local cols, rows = 3, math.ceil(#entries / 3)
			local grid = require(script.Parent.Parent.Glow).New("ScrollingFrame", { Name = "Grid", Position = UDim2.fromOffset(14, 56), Size = UDim2.fromOffset(534, if M.Skin() then 323 else 332), ScrollBarThickness = if rows > 2 then 5 else 0,
				ScrollBarImageColor3 = C.Quiet, ScrollBarImageTransparency = 0.3, ScrollingDirection = Enum.ScrollingDirection.Y, ClipsDescendants = true, CanvasSize = UDim2.fromOffset(0, rows * 157 + (if M.Skin() then 9 else 12)) }, stage)
			for i, entry in ipairs(entries) do
				local face = M.Card(grid, entry.key, 10 + (i - 1) % cols * 174, 10 + (i - 1) // cols * 157, 164, 150, colorOf(entry), entry == now, function()
					M.Sound(api, "Select")
					picked[ctx.tab()] = entry.key
					at = grid.CanvasPosition
					api.refresh()
				end, { picked = entry == now, calm = entry.dim, at = { 82, 58 } })
				if wearing(entry) then
					picture(face, entry, 38, 4, 88)
					M.Text(face, "WEARING", 17, 11, 94, 142, C.Coin)
				else picture(face, entry, 30, 6, 104) end
				M.Text(face, Items.Name(entry), 23, 11, 116, 142, if entry.dim then C.Quiet elseif entry.glow and not M.A then M.Tell(entry.glow) else nil)
				if entry.dim and not entry.count then M.Lock(face, 126, 8, 30) end
				if entry.count then M.Text(face, "x" .. entry.count, 22, if M.Skin() then 94 else 96, 8, 60, nil, Enum.TextXAlignment.Right)
				elseif entry.equipped then M.Icon(face, "check", 122, 6, 36) end
			end
			grid.CanvasPosition = at
			-- the one you tapped
			local face = M.Card(stage, "Picked", 552, 66, 276, 307, if now.glow then now.glow else M.Of("Picked"), nil, nil, { at = { 138, 50 } })
			picture(face, now, 76, -12, 124)
			M.Text(face, Items.Name(now), 30, 16, 110, 244, if now.glow and not M.A then M.Tell(now.glow) else nil) -- (look A: the rim tells how rare, the name stays white)
			local f = facts(now)
			local line = note(now, #f)
			local x0 = 138 - #f * 42
			for i, fact in ipairs(f) do
				M.Icon(face, IconArt.Small(fact[1]), x0 + (i - 1) * 84 + 21, 146, 42)
				M.Text(face, fact[2], 17, x0 + (i - 1) * 84 + 1, 190, 82)
			end
			if #f == 0 and line ~= "" then M.Text(face, line, 17, 16, 160, 244, C.Quiet, nil, { TextWrapped = true, Size = UDim2.fromOffset(244, 62) })
			elseif line ~= "" and not now.chip2 then M.Text(face, line, 17, 16, 218, 244, C.Coin) end
			if wearing(now) then M.Text(face, "WEARING", 20, 16, 214, 244, C.Coin) end
			if now.rank then
				-- (your total, and how far the next rank is: the old page's head)
				-- (a rank you reached stays yours, also when the totals were raised later: never "Lift 4,659" under a rank you have)
				M.Text(face, if now.equipped then "This is your rank" elseif not now.dim then "You have it" else "Lift " .. now.sub .. " total", 17, 16, 218, 244, C.Coin)
				local total, share, nextWords = ctx.rank()
				M.Text(face, "You: " .. total, 19, 16, 243, 244)
				local _, set = M.Bar(face, false, 20, 268, 236, 10)
				set(share)
				M.Text(face, nextWords, if M.A then 16 else 14, 16, if M.A then 281 else 282, 244, C.Quiet)
			end
			local main, chip = now.main, now.chip
			local wide = if main and chip then 142 else 248
			if main then
				local able = main.fn ~= nil and main.style ~= "Disabled"
				local art = if not able then "off" elseif main.style == "Quiet" or main.style == "Red" then "glass" else "green"
				M.Button(face, "Main", art, ACT[main.text] or main.text, if wide > 200 then 29 else 25, 14, 246, wide, 50, function()
					api.click()
					picked[ctx.tab()] = now.key -- (the cards may change places: stay on this one)
					main.fn()
				end)
			end
			if now.chip2 then -- (North Star: the dragon and the star, shown or hidden)
				M.Button(face, "Chip2", "glass", now.chip2.text, 18, 14, 210, 248, 33, function()
					api.click()
					now.chip2.fn()
				end)
			end
			if chip then
				local word = if boostOf(now) then (if chip.text == "Equip" then "Carry" else "Put back") else ACT[chip.text] or chip.text
				M.Button(face, "Chip", "glass", word, 19, 14 + wide + 10, 246, 96, 50, function()
					api.click()
					chip.fn()
				end)
			end
		end })
	return api
end
return Items
