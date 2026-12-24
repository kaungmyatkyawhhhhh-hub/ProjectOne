-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- WALKING (switch IconWalk): the left tiles, coins and EXP, the growth card, the item bar, the skate button. Last of all, after the other five.
-- With IconMore also on, the top right row keeps only Christmas (later Daily) and the show's clock: the rest is in More.
local WALK = "(if require(Shared.Config.GlowUI).On(\"IconWalk\") then require(Shared.UI.IconMenus.Walk) else nil)"
local PATCH = {
	{ S.UI.SideMenu, {
		{ "local function screenScale(): number\n", "local iconWalk = if require(script.Parent.Parent.Config.GlowUI).On(\"IconWalk\") then require(script.Parent.IconMenus.Walk) else nil -- (after Christmas)\nif iconWalk then SideMenu.Gap = iconWalk.Gap end\nlocal function screenScale(): number\n" },
		{ "	local onScreen = SideMenu.TileSize * screenScale()\n", "	local onScreen = SideMenu.TileSize * screenScale()\n	if iconWalk then return iconWalk.Share(onScreen) end\n" },
		{ "	local cols = 1\n", "	local cols = if iconWalk and compact then 2 else 1\n" },
		{ "	gridTop = topY\n", "	if iconWalk and compact then topY += size * 0.2 * s end -- (the icons stand out over their tile)\n	gridTop = topY\n" },
		{ "local function makeTile(id, labelText, iconFactory, cfg, parent)\n", "local function makeTile(id, labelText, iconFactory, cfg, parent)\n	if iconWalk and iconWalk.Has(id) then return iconWalk.Tile(id, cfg, parent, cfg.size or SideMenu.TileSize) end\n" },
	} },
	{ S.UI.TopBar, {
		{ "local function makeRoom()\n	if not (tileRow and tileGui and tileGui.Enabled and tileRow.Visible) then return end\n", "local iconWalk = if require(script.Parent.Parent.Config.GlowUI).On(\"IconWalk\") then require(script.Parent.IconMenus.Walk) else nil -- (after Christmas)\nlocal function makeRoom()\n	if not (tileRow and tileGui and tileGui.Enabled and tileRow.Visible) then return end\n	if iconWalk then iconWalk.Row(tileRow, TopBar.Entries or {}) end\n" },
		{ "TopbarInset.Max.Y + 4 else 6\n", "TopbarInset.Max.Y + (if iconWalk then 14 else 4) else (if iconWalk then 14 else 6)\n" }, -- (the icons stand out over their tile)
	} },
	{ C.TopBarClient, {
		{ "TopBar.NewIcon(\"Coins\", 1):setImage(UI.IconArt.coin)", "TopBar.NewIcon(\"Coins\", 1):setImage(if require(Shared.Config.GlowUI).On(\"IconWalk\") then require(Shared.Config.IconArt).Get(\"coins\") else UI.IconArt.coin)" },
		{ "level:setImage(UI.Icon3D[\"biceps-flexed\"])", "level:setImage(if require(Shared.Config.GlowUI).On(\"IconWalk\") then require(Shared.Config.IconArt).Get(\"star_blue\") else UI.Icon3D[\"biceps-flexed\"])" },
	} },
	{ C.ProgressClient, {
		{ "strip.Activated:Connect(function()\n", "local iconWalk = " .. WALK .. " -- (after Christmas)\nif iconWalk then iconWalk.Strip(strip, stripTitle, stripPct, stripNeeds) end\nstrip.Activated:Connect(function()\n" },
		{ "	strip.Size = UDim2.fromOffset(268, if stripNeeds.Text ~= \"\" then 78 else 62)", "	strip.Size = UDim2.fromOffset(268, if iconWalk or stripNeeds.Text ~= \"\" then 78 else 62)" },
		{ "	Theme.SetButtonStyle(strip, \"Quiet\")\n	stripOutline(stripColor, ready or hallReady)\n	setStripArt(stripTheme)", "	local oldCard = strip:GetAttribute(\"IconStrip\") ~= true -- (after Christmas: the new card paints itself)\n	if oldCard then Theme.SetButtonStyle(strip, \"Quiet\") end\n	if oldCard then stripOutline(stripColor, ready or hallReady) end\n	if oldCard then setStripArt(stripTheme) end" },
	} },
	{ C.HotbarClient, {
		{ "local SLOT = 39 ", "local iconWalk = " .. WALK .. " -- (after Christmas)\nlocal SLOT = if iconWalk then 48 else 39 " },
		{ "local GAP = if glow then 6 else 1\n", "local GAP = if glow or iconWalk then 6 else 1\n" },
		{ "			slots[tool] = slot\n", "			if iconWalk then iconWalk.Slot(face, boostId, count) end\n			slots[tool] = slot\n" },
	} },
	{ S.UI.Spotlight, {
		{ "		local ax = math.max(x1, right) + half + 6 + bounce\n", "		-- (after Christmas) two tiles side by side on a phone: the arrow stands on the neighbour, right beside the tile it means\n		local walk = require(script.Parent.Parent.Config.GlowUI).On(\"IconWalk\")\n		local ax = (if walk then x1 else math.max(x1, right)) + half + 6 + bounce\n" },
		{ "		word.Position = UDim2.fromOffset(ax + half + 4, center.Y)\n	elseif center.X > screen.X * 0.65", "		word.Position = UDim2.fromOffset(if walk then math.max(ax + half, right) + 4 else ax + half + 4, center.Y)\n	elseif center.X > screen.X * 0.65" },
	} },
	{ C.SkateClient, {
		{ "local button = Theme.New(\"ImageButton\", { Name = \"Skate\", Image = UIConfig.SkateButton,", "local newArt = if require(Shared.Config.GlowUI).On(\"IconWalk\") and require(Shared.Config.IconArt).Own.skate ~= \"\" then require(Shared.Config.IconArt).Get(\"skate\") else nil -- (after Christmas)\nlocal button = Theme.New(\"ImageButton\", { Name = \"Skate\", Image = newArt or UIConfig.SkateButton, ScaleType = if newArt then Enum.ScaleType.Fit else Enum.ScaleType.Stretch," },
		{ "	ring.Enabled = on\n", "	ring.Enabled = on and not newArt\n" },
		{ "do wheel.Visible = on end", "do wheel.Visible = on and not newArt end" },
	} },
}
local bad, ready = {}, {}
for _, item in ipairs(PATCH) do
	local where, src = item[1], item[1].Source
	for i, p in ipairs(item[2]) do
		local a, b = string.find(src, p[1], 1, true)
		if not a then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": not found")
		elseif string.find(src, p[2], 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": already in")
		elseif string.find(src, p[1], b + 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": found twice")
		else src = string.sub(src, 1, a - 1) .. p[2] .. string.sub(src, b + 1) end
	end
	local ok, err = loadstring(src)
	if not ok then table.insert(bad, where:GetFullName() .. ": " .. tostring(err)) end
	table.insert(ready, { where, src })
end
if #bad > 0 then return "NOTHING WRITTEN\n" .. table.concat(bad, "\n") end
for _, r in ipairs(ready) do
	-- (a script over 200,000 letters cannot be set through .Source)
	if #r[2] >= 200000 then game:GetService("ScriptEditorService"):UpdateSourceAsync(r[1], function() return r[2] end) else r[1].Source = r[2] end
end
return "patched " .. #ready .. " scripts"
