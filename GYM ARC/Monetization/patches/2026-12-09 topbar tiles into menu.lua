-- (9 Dec, slot 12b, founder) the top-right tiles step aside by IMPORTANCE, not by place: TOP first, then XMAS, SHOW, and
-- PASS last (DAILY and SETTINGS always stay). A tile that steps aside shows up in the MENU drawer (same tile, same tap),
-- so nothing is lost on a small phone. Run in Edit after "2026-12-09 topbar tiles step aside.lua"; asserts every anchor.
local s = game.ReplicatedStorage.Shared.UI.TopBar
local src = s.Source
local function swap(old, new, tag)
	local a, b = src:find(old, 1, true)
	assert(a and not src:find(old, b + 1, true), "anchor " .. tag)
	src = src:sub(1, a - 1) .. new .. src:sub(b + 1)
end

-- 1. ranks + which tiles get a MENU copy
swap('\tPlayers = { order = 0, text = "TOP", icon = "trophy",', '\tPlayers = { order = 0, aside = 1, menu = true, text = "TOP", icon = "trophy",', "players")
swap('\tAdvent = { order = 1, text = "XMAS",', '\tAdvent = { order = 1, aside = 2, menu = true, text = "XMAS",', "advent")
swap('\tXPass = { order = 1.5, text = "PASS",', '\tXPass = { order = 1.5, aside = 4, menu = true, text = "PASS",', "xpass")
swap('\tShow = { order = 2, text = "SHOW",', '\tShow = { order = 2, aside = 3, text = "SHOW",', "show")
swap("local TILE = 48\n", "-- (9 Dec, founder: on a small phone PASS keeps its slot) aside = the order tiles step aside in when the row is too full\n-- (lowest first; none = never); menu = the tile then shows in the MENU drawer\nlocal HudIcons = require(script.Parent.Parent.Config.HudIcons)\nlocal menuMirrors = {} -- top tile name -> its MENU drawer copy (SideMenu.Add api)\nlocal TILE = 48\n", "tile")

-- 2. makeRoom: hide by rank, show / hide the MENU copies
swap([==[	local hide = 0
	-- (9 Dec, slot 12: on a 667 px phone TOP/PASS drew under the EXP pill once PASS joined the row and only two could
	-- step aside) any tile left of DAILY may step aside, leftmost first (TOP, XMAS, PASS, SHOW); DAILY and SETTINGS always stay
	while hide < #tiles - 2 and leftEnd > 0 and rowRight - (width - pad) < leftEnd + ROOM_GAP do
		hide += 1
		width -= TILE * s + pad
	end
	for i, t in ipairs(tiles) do
		local aside = i <= hide
		if (t:GetAttribute("SteppedAside") == true) ~= aside then
			t:SetAttribute("SteppedAside", aside or nil)
			t.Visible = not aside
		end
	end
end]==], [==[	-- (9 Dec, slot 12: on a 667 px phone TOP/PASS drew under the EXP pill once PASS joined the row and only two could
	-- step aside; founder: PASS keeps its slot) tiles step aside by rank (PILLS aside: TOP, XMAS, SHOW, PASS); DAILY and
	-- SETTINGS never. A tile with a MENU copy shows there while it is aside.
	local ranked = {}
	for _, t in ipairs(tiles) do if t:GetAttribute("AsideRank") then table.insert(ranked, t) end end
	table.sort(ranked, function(a, b) return a:GetAttribute("AsideRank") < b:GetAttribute("AsideRank") end)
	local asideSet = {}
	local hide = 0
	while hide < #ranked and leftEnd > 0 and rowRight - (width - pad) < leftEnd + ROOM_GAP do
		hide += 1
		asideSet[ranked[hide]] = true
		width -= TILE * s + pad
	end
	for _, t in ipairs(tiles) do
		local aside = asideSet[t] == true
		if (t:GetAttribute("SteppedAside") == true) ~= aside then
			t:SetAttribute("SteppedAside", aside or nil)
			t.Visible = not aside
			local mirror = menuMirrors[t.Name]
			if mirror then mirror:SetShown(aside) end
		elseif aside and t.Visible then
			t.Visible = false -- (its own script showed it again: it stays aside while there is no room)
		end
	end
end]==], "makeRoom")

-- 3. AddPill: rank attribute + the MENU copy
swap([==[	entry.button.Activated:Connect(function() activated:Fire() end)
	api.button = entry.button]==], [==[	entry.button.Activated:Connect(function() activated:Fire() end)
	if cfg.aside then entry.button:SetAttribute("AsideRank", cfg.aside) end
	local mirror = nil
	if cfg.menu then
		-- (9 Dec) its copy in the MENU drawer: hidden until the top tile steps aside (makeRoom)
		local key = "More" .. id
		local image = (UIConfig.Icon3D and UIConfig.Icon3D[cfg.icon]) or UIConfig.Icons[cfg.icon]
		HudIcons.Tiles[key] = HudIcons.Tiles[key] or { order = 20 + cfg.aside, label = cfg.text, accent = Color3.fromHex(cfg.edge), image = image }
		HudIcons.TileColors[key] = HudIcons.TileColors[key] or { face = Color3.fromHex(cfg.face), edge = Color3.fromHex(cfg.edge) }
		mirror = SideMenu.Add(key, cfg.text)
		mirror:SetShown(entry.button:GetAttribute("SteppedAside") == true)
		mirror.Activated:Connect(function() activated:Fire() end)
		menuMirrors[entry.button.Name] = mirror
		api.menuButton = mirror.button
	end
	api.button = entry.button]==], "addpill")
swap([==[	function api.SetDot(_, on) entry.dot = on == true; entry.paintBadge() end
	function api.SetBadge(_, n) entry.count = tonumber(n) or 0; entry.paintBadge() end]==], [==[	function api.SetDot(_, on) entry.dot = on == true; entry.paintBadge(); if mirror then mirror:SetDot(on == true) end end
	function api.SetBadge(_, n) entry.count = tonumber(n) or 0; entry.paintBadge(); if mirror then mirror:SetBadge(tonumber(n) or 0) end end]==], "dots")

s.Source = src
return "ok"
