-- Small edits so the old screen waits for First.Allowed (list for the patch; not applied anywhere yet). Without FirstMinute = true each does nothing.
-- { script, old text, new text }. Every old text must be found exactly once.
return {
	-- SHOP, BODY, ITEMS, MORE: not in the column (nor in MORE) until the child has met them
	{ "SideMenu", "\t\tif not entry.hidden and not entry.placeholder and not (SideMenu.HideLocked and entry.locked) then table.insert(list, entry) end\n",
		"\t\tif not entry.hidden and not entry.placeholder and not (SideMenu.HideLocked and entry.locked) and (not first or first.Allowed(entry.id)) then table.insert(list, entry) end\n" },
	{ "SideMenu", "\t\tif entry.hidden or entry.placeholder or (SideMenu.HideLocked and entry.locked) then entry.button.Visible = false end\n",
		"\t\tif entry.hidden or entry.placeholder or (SideMenu.HideLocked and entry.locked) or (first and not first.Allowed(entry.id)) then entry.button.Visible = false end\n" },
	{ "SideMenu", "\tmenuEntry.button.Visible = needMenu\n", "\tif first and not first.Allowed(\"Menu\") then needMenu = false end\n\tmenuEntry.button.Visible = needMenu\n" },
	{ "SideMenu", "\tif calm then calm.Changed:Connect(function() Layout.Dirty(relayout) end) end\n",
		"\tif calm then calm.Changed:Connect(function() Layout.Dirty(relayout) end) end\n\tif first then first.Met.Event:Connect(function() Layout.Dirty(relayout) end) end\n\tfor _, name in ipairs(if first then { \"FirstMinute\", \"FirstButtons\" } else {}) do Players.LocalPlayer:GetAttributeChangedSignal(name):Connect(function() Layout.Dirty(relayout) end) end\n" },
	{ "SideMenu", "if calm and not calm.On() then calm = nil end\n", "if calm and not calm.On() then calm = nil end\nlocal first = if calm then require(script.Parent.IconMenus.First) else nil -- (the first minute: each button when it is first needed)\n" },
	-- the slim grow bar and BOOSTS
	{ "Calm", "\tlocal show = Calm.Walking() and rc ~= nil", "\tlocal show = Calm.Walking() and First.Allowed(\"Bar\") and rc ~= nil" },
	{ "Calm", "\tboost.Visible = rowCount > 0\n\tif rowCount > 0 then\n", "\tlocal boosts = rowCount > 0 and First.Allowed(\"Boosts\")\n\tboost.Visible = boosts\n\tif boosts then\n" },
	{ "Calm", "local Glow = require(script.Parent.Parent.Glow)\nlocal LEFT, RIGHT", "local Glow = require(script.Parent.Parent.Glow)\nlocal First = require(script.Parent.First) -- (the first minute)\nlocal LEFT, RIGHT" },
}
