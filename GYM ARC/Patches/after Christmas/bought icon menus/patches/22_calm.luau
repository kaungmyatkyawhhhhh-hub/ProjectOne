-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- (25 Dec) THE CALM WALKING SCREEN (owner's yes). Switch: IconCalm in Config.GlowUI. After 0_modules (IconMenus.Calm, IconMenus.Walk). Off = every line here does nothing.
local PATCH = {
	{ S.Config.GlowUI, {
		{ "	Tilt3D = true, -- the windows above", "	IconCalm = true, -- (25 Dec) the calm walking screen: one slim growth bar, one BOOSTS button, one column, one-line coach, trash by walking over it (Shared/UI/IconMenus/Calm; needs IconWalk and IconSkin). false = the screen of v5003\n	Tilt3D = true, -- the windows above" },
	} },
	{ S.UI.SideMenu, {
		{ "local function screenScale(): number\n", "local calm = if iconWalk then require(script.Parent.IconMenus.Calm) else nil -- (25 Dec, switch IconCalm)\nif calm and not calm.On() then calm = nil end\nlocal function screenScale(): number\n" },
		{ "	local s = navScale()\n	if navScaler then", "	local s = navScale()\n	local small = calm ~= nil and compact and calm.Walking() -- (on a machine: the menu as it was)\n	if small then s, gap = calm.Tile / (size * Kit.Scale()), calm.Gap end\n	if navScaler then" },
		{ "	local cols = if iconWalk and compact then 2 else 1\n", "	local cols = if iconWalk and compact and not small then 2 else 1\n	-- (26 Dec, small phones) one column of four ended on Roblox's thumbstick, whose picture starts 93 px over the bottom edge: then two by two\n	if small and (SideMenu.Top + 6 + (#tiles * (size + gap) - gap) * s) * Kit.Scale() > viewport.Y - 99 then cols = 2 end\n	if calm then for _, entry in ipairs(tiles) do if entry.small then entry.small(small) end end end\n" },
		{ "	if available > 0 then s = math.min(s, available / barH) end\n", "	if available > 0 and not small then s = math.min(s, available / barH) end -- (calm: never under 44 px for a thumb)\n" },
		{ "	if iconWalk and compact then topY += size * 0.2 * s end", "	if iconWalk and compact and not small then topY += size * 0.2 * s end" },
		{ "	Layout.OnViewport(relayout)\n", "	Layout.OnViewport(relayout)\n	if calm then calm.Changed:Connect(function() Layout.Dirty(relayout) end) end\n" },
	} },
	{ S.UI.RightColumn, {
		{ "		if available and card.Visible then table.insert(list, card) end\n", "		if available and card.Visible and not (calm and calm.Away(card)) then table.insert(list, card) end\n" },
		{ "local chosen, lastTop\n", "local chosen, lastTop\nlocal calm = if require(script.Parent.Parent.Config.GlowUI).On(\"IconCalm\") then require(script.Parent.IconMenus.Calm) else nil -- (25 Dec: walking, the growth card is the slim bar and the rest is in MORE)\nif calm then calm.Changed:Connect(function() pickCard() end) end\n" },
	} },
	{ C.ProgressClient, {
		{ "	strip.Size = UDim2.fromOffset(268, if iconWalk", "	if strip:GetAttribute(\"CalmAway\") ~= true then strip.Size = UDim2.fromOffset(268, if iconWalk" },
		{ "then 78 else 62) -- (18 Dec rebuild)", "then 78 else 62) end -- (18 Dec rebuild)" },
	} },
	{ C.TopBarClient, {
		{ "local barTrack, barFill = nil, nil\n", "if require(Shared.Config.GlowUI).On(\"IconCalm\") then -- (25 Dec) walking, the height is on the slim growth bar and the EXP in BODY\n	local calm = require(Shared.UI.IconMenus.Calm)\n	local function away() level:setEnabled(not calm.Walking()) end\n	calm.Changed:Connect(away)\n	away()\nend\nlocal barTrack, barFill = nil, nil\n" },
	} },
	{ C.MusicPlayerClient, {
		{ "	main:setEnabled(game:GetService(\"Players\").LocalPlayer:GetAttribute(\"LiftHud\") ~= true)", "	main:setEnabled(game:GetService(\"Players\").LocalPlayer:GetAttribute(\"LiftHud\") ~= true and not (calm and calm.Walking()))" },
		{ "refresh = function()\n", "local calm = if require(Shared.Config.GlowUI).On(\"IconCalm\") then require(Shared.UI.IconMenus.Calm) else nil -- (25 Dec) walking, the sound is in MORE and in Settings\nif calm then calm.Changed:Connect(function() if refresh then refresh() end end) end\nrefresh = function()\n" },
	} },
	{ C.ActiveBoostsClient, {
		{ "local lastLayout = \"\"\n", "local lastLayout = \"\"\nlocal calm = if rest and require(Shared.Config.GlowUI).On(\"IconCalm\") then require(Shared.UI.IconMenus.Calm) else nil -- (25 Dec) walking: one BOOSTS button, a tap opens the list\nlocal function calmRows(labels)\n	local rows = {}\n	for _, label in ipairs(labels) do\n		local look = WORD[iconOf[label] or \"\"] or { nil, \"star_blue\" }\n		local num, after = label:match(\"^(%S+x)%s+(.+)$\")\n		local word = look[1] or (after or \"\"):match(\"^(.-) today\") or \"\"\n		table.insert(rows, { art = look[2], word = string.upper(string.sub(word, 1, 1)) .. string.sub(word, 2), value = num or \"Max\", time = label:match(\"%((%w+)%)$\") })\n	end\n	return rows\nend\n" },
		{ "	text.Visible = false\n	badgeHolder.Visible = #labels > 0\n", "	text.Visible = false\n	if calm then\n		local walking = calm.Walking()\n		calm.Boosts(if walking then calmRows(labels) else {})\n		if walking then badgeHolder.Visible, lastLayout = false, \"\" return end\n	end\n	badgeHolder.Visible = #labels > 0\n" },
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
