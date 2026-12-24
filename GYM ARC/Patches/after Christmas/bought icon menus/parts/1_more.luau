-- MORE (switch IconMore). The MORE tile opens the big screen; each card fires what its old button fires. The old drawer and the top row stay as they are.
local PATCH = {
	{ S.UI.SideMenu, {
		{ "	menuEntry.button.Activated:Connect(function() setDrawer(not drawerOpen) end)\n",
			"	menuEntry.button.Activated:Connect(function()\n		if SideMenu.OpenMore then SideMenu.OpenMore() return end -- (after Christmas: switch IconMore)\n		setDrawer(not drawerOpen)\n	end)\n" },
		{ "		entry.button.Activated:Connect(function()\n			-- a locked tile:", "		entry.tap = function() -- (after Christmas: the More screen's card calls it too)\n			-- a locked tile:" },
		{ "			if entry.inDrawer then setDrawer(false) end\n			activated:Fire()\n		end)\n", "			if entry.inDrawer then setDrawer(false) end\n			activated:Fire()\n		end\n		entry.button.Activated:Connect(entry.tap)\n" },
		{ "	local needMenu = #rest > 0 or anyFooter()\n", "	local needMenu = #rest > 0 or anyFooter() or (SideMenu.OpenMore ~= nil and UIBus.InQuietStart ~= nil and not UIBus.InQuietStart())\n" },
		{ "	menuEntry.dot = inside\n", "	if SideMenu.OpenMore and SideMenu.MoreDot and SideMenu.MoreDot() then inside = true end\n	menuEntry.dot = inside\n" },
		{ "do -- HUD_SHOWN: UIBus.SetHudShown(id, shown) hides / shows a tile by id (no gap left)\n", [[
-- (after Christmas, switch IconMore) the More screen: Shared/UI/IconMenus/More. A row's script puts its tap in FooterTap[row's name]
SideMenu.FooterTap = {}
function SideMenu.Relayout() if relayout and bar then Layout.Dirty(relayout) end end
if require(script.Parent.Parent.Config.GlowUI).On("IconMore") then
	local more
	function SideMenu.OpenMore()
		more = more or require(script.Parent.IconMenus.More).Start({ entries = entries, footers = footers, taps = SideMenu.FooterTap, look = HudIcons.Tiles,
			invitePercent = function() return SideMenu.InvitePercent or 10 end, pinned = function(entry) return SideMenu.ColumnIds[entry.id] == true end })
		more.open()
	end
end
do -- HUD_SHOWN: UIBus.SetHudShown(id, shown) hides / shows a tile by id (no gap left)
]] },
	} },
	{ S.UI.TopBar, {
		{ "local function refreshVisible()\n", "TopBar.Taps, TopBar.Entries = {}, {} -- (after Christmas: the More screen's cards, id -> what a tap does / the tile)\nfunction SideMenu.MoreDot(): boolean -- (a tile that is not in the row any more: MORE shows its red dot)\n	for _, entry in pairs(TopBar.Entries) do\n		if entry.button.Parent and entry.button.Parent.Name == \"IconAway\" and entry.button.Visible and (entry.dot or entry.count > 0) then return true end\n	end\n	return false\nend\nlocal function refreshVisible()\n" },
		{ "	entry.button.Activated:Connect(function() activated:Fire() end)\n", "	entry.button.Activated:Connect(function() activated:Fire() end)\n	TopBar.Taps[id], TopBar.Entries[id] = function() activated:Fire() end, entry\n" },
		{ "	function api.SetDot(_, on) entry.dot = on == true; entry.paintBadge();", "	function api.SetDot(_, on) entry.dot = on == true; entry.paintBadge(); SideMenu.Relayout();" },
		{ "	function api.SetBadge(_, n) entry.count = tonumber(n) or 0; entry.paintBadge();", "	function api.SetBadge(_, n) entry.count = tonumber(n) or 0; entry.paintBadge(); SideMenu.Relayout();" },
	} },
	{ C.FriendClient, { { "SideMenu.AddFooter(inviteButton, 34, 5)\n", "SideMenu.InvitePercent = invitePercent -- (after Christmas: the More screen's green button)\nSideMenu.AddFooter(inviteButton, 34, 5)\n" } } },
	{ C.LikeRewardClient, { { "freeButton.Activated:Connect(function()\n	if modal.isOpen() then return end\n	UIBus.PanelOpened(\"LikeReward\")\n	open()\nend)\n",
		"SideMenu.FooterTap = SideMenu.FooterTap or {}\nSideMenu.FooterTap.LikeReward = function() -- (after Christmas: the More screen's card calls it too)\n	if modal.isOpen() then return end\n	UIBus.PanelOpened(\"LikeReward\")\n	open()\nend\nfreeButton.Activated:Connect(SideMenu.FooterTap.LikeReward)\n" } } },
	{ C.AdminPanelClient, { { "adminButton.Activated:Connect(function()\n", "adminButton.Activated:Connect(function() SideMenu.FooterTap.Admin() end) -- (after Christmas: the More screen's card calls it too)\nSideMenu.FooterTap = SideMenu.FooterTap or {}\nSideMenu.FooterTap.Admin = (function()\n" } } },
	-- (the Sound card mutes effects too: Settings must know, or its music slider turns them back on)
	{ C.SettingsClient, { { "	Audio.VolumesChanged.Event:Connect(function(music)\n		values.music = music\n		rows.music()\n", "	Audio.VolumesChanged.Event:Connect(function(music, effects)\n		values.music = music\n		if effects ~= nil and values.effects ~= effects then\n			values.effects = effects\n			if rows.effects then rows.effects() end\n		end\n		rows.music()\n" } } },
	{ C.RollChipClient, { { "button.Activated:Connect(function() UIBus.OpenRoll:Fire() end)\n", "SideMenu.FooterTap = SideMenu.FooterTap or {}\nSideMenu.FooterTap.RollReady = function() UIBus.OpenRoll:Fire() end -- (after Christmas: a roll is ready = the More screen's Trainers card opens it at once)\nbutton.Activated:Connect(SideMenu.FooterTap.RollReady)\n" } } },
}
