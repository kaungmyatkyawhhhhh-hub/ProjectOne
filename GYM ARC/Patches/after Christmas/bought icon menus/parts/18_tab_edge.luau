-- TABS: the word of the open tab (BOOSTS on PC) touched the edge. The word may grow up to the end of its box, and the box ended at the edge: 5 px stay free now, and the tab is 5 px wider. Text for one paste; not in the game yet (25 Dec)
local PATCH = {
	{ S.UI.IconMenus, {
		{ "else 48 + wordOf(text) * 15.5 end", "else 53 + wordOf(text) * 15.5 end" },
		{ "s + 8, 21 - y, tw - s - 8, color1, LEFT, clear)", "s + 8, 21 - y, tw - s - 13, color1, LEFT, clear)" },
	} },
}
