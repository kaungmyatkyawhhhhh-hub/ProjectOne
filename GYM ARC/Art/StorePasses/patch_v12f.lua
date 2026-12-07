-- 8 Dec 2026, store-design worker, v12f: the North Star's final perk list (founder + owner, via north-star).
--  * Store detail: one short line per perk, read from Config/Auras.Perks.NorthStar.lines ({label, value}, in order);
--    a fallback copy of the same list if that table isn't there yet.
--  * Card: "+100% EXP · x2 COINS" (EXP ADDS like every boost, so "+100%"; coins really multiply, so "x2") and a small
--    "+8 MORE PERKS" line under it (count = #lines - 2, never typed in).
local SES = game:GetService("ScriptEditorService")
local scr = game.StarterPlayer.StarterPlayerScripts.StoreClient
local src = scr.Source
local pairs_ = {
	{ [[	local itemTextOld = itemText
	itemText = function(entry)]], [[	-- (v12f, founder + owner 8 Dec) the North Star's real perks, in order, from Config/Auras (server-enforced there)
	local NS_LINES12 = {
		{ "Muscle EXP", "+100%" }, { "Coins", "x2.00" }, { "Offline Coins", "+100%" }, { "Show Prizes", "+50%" },
		{ "Spurt Progress", "+15%" }, { "Starlight (30 studs)", "+10% EXP" }, { "Lift VFX", "Custom" },
	}
	local function nsLines12()
		local p = rawget(Auras, "Perks") and Auras.Perks.NorthStar
		local l = type(p) == "table" and p.lines
		if type(l) ~= "table" or #l == 0 then l = NS_LINES12 end
		return l
	end
	local function nsPerkText12(): string
		local out = {}
		for _, ln in ipairs(nsLines12()) do
			local a, b = ln[1] or ln.label, ln[2] or ln.value
			table.insert(out, tostring(a) .. '  <font color="#FFCA42">' .. tostring(b) .. '</font>')
		end
		return table.concat(out, "\n")
	end
	local itemTextOld = itemText
	itemText = function(entry)]] },
	{ [[			return string.format('<font color="#FFCA42">YOURS: #%d OF %s</font>\n+100%% EXP · 2X Coins · Starlight\nCustom lifting effects only on North Star\nWear it from ITEMS > AURAS · your own numbered copy', serial, cap)]],
	  [[			return string.format('<font color="#FFCA42">YOURS: #%d OF %s</font>\n', serial, cap) .. nsPerkText12() .. '\nWear it from ITEMS > AURAS']] },
	{ [[		return string.format('<font color="#FFCA42">%s / %s LEFT</font>\n+100%% EXP · 2X Coins\nStarlight: +10%% EXP for players near you\nCustom lifting effects only on North Star\nAt most %s will ever exist · until %s', Kit.Format(left or 0), cap, cap, limitedEnds(lim))]],
	  [[		return string.format('<font color="#FFCA42">%s / %s LEFT</font>\n', Kit.Format(left or 0), cap) .. nsPerkText12()
			.. string.format('\nAt most %s will ever exist · until %s', cap, limitedEnds(lim))]] },
	{ [[		local psz = math.max(15, math.floor(H * 0.058))
		local perks = label(L, "Perks10", psz, GOLD10, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -y),
			TextXAlignment = Enum.TextXAlignment.Center, Text = "+100% EXP · 2X COINS", Visible = true, ZIndex = 8 })]],
	  [[		local psz = math.max(15, math.floor(H * 0.058))
		-- (v12f) "+8 MORE PERKS" under the headline: every perk past EXP and Coins, counted from the config
		local msz = math.max(13, math.floor(psz * 0.78))
		local p12 = rawget(Auras, "Perks") and Auras.Perks.NorthStar
		local n12 = if type(p12) == "table" and type(p12.lines) == "table" and #p12.lines > 0 then #p12.lines else 7
		label(L, "More12", msz, WHITE10, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -y), TextXAlignment = Enum.TextXAlignment.Center,
			Text = "+" .. math.max(0, n12 - 2) .. " MORE PERKS", Visible = true, ZIndex = 8 })
		y += msz + 1
		local perks = label(L, "Perks10", psz, GOLD10, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -y),
			TextXAlignment = Enum.TextXAlignment.Center, Text = "+100% EXP · x2 COINS", Visible = true, ZIndex = 8 })]] },
}
for _, p in ipairs(pairs_) do
	local a, b = string.find(src, p[1], 1, true)
	assert(a and not string.find(src, p[1], b + 1, true), "not once: " .. p[1]:sub(1, 60))
	src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1)
end
local f, e = loadstring(src)
assert(f, e)
SES:UpdateSourceAsync(scr, function() return src end)
return "v12f applied"
