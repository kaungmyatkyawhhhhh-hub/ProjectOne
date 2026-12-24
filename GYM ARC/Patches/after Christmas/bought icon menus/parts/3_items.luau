-- ITEMS (switch IconItems). InventoryClient still makes the list of what you own and does the wearing and using.
local PATCH = { { C.InventoryClient, { { "ClientData.Changed:Connect(function(path)\n	local key = path[1]\n	if modal.isOpen() and (key == \"auras\"", [[
-- (after Christmas, switch IconItems) Shared/UI/IconMenus/Items draws this window
if require(Shared.Config.GlowUI).On("IconItems") then
	local screen = require(Shared.UI.IconMenus.Items).Start({ modal = modal, close = function() close() end, tabs = { { id = "Items", text = "Items" }, { id = "Auras", text = "Auras" }, { id = "Bars", text = "Bars" }, { id = "Ranks", text = "Ranks" } },
		tab = function() return tab end,
		locked = function(id)
			if id ~= "Auras" or not (UIBus.IsLocked and UIBus.IsLocked("Inventory/Auras")) then return false end
			UIBus.ShowLocked("Inventory/Auras")
			return true
		end,
		pickTab = function(id)
			Audio.PlayUI("Click")
			tab = Kit.OpenTab("Inventory", TABS, id)
			modal.selectTab(tab)
			refresh()
		end,
		entries = function(id)
			if not ClientData.IsLoaded() then return {} end
			local data = ClientData.Get()
			return if id == "Items" then itemsEntries(data) elseif id == "Auras" then aurasEntries(data) elseif id == "Bars" then barsEntries(data) else ranksEntries()
		end,
		coach = function()
			UIBus.CloseAllPanels()
			UIBus.GoCoach:Fire()
		end,
		boost = function(id) return Boosts.ById[id] end,
		rank = function() -- your total, the way to the next rank (0 to 1), its words
			local mine = math.clamp(math.floor(tonumber(player:GetAttribute("LiftRank")) or 1), 1, #LiftRanks.Ranks)
			local total, up = tonumber(player:GetAttribute("LiftTotal")) or 0, LiftRanks.Ranks[mine + 1]
			if not up then return commas(total) .. " LB", 1, "Top rank!" end
			local from = LiftRanks.Ranks[mine].total or 0
			return commas(total) .. " LB", math.clamp((total - from) / math.max((up.total or 1) - from, 1), 0, 1), "Next: " .. (if up.secret then "secret rank" else up.name) .. " at " .. commas(up.total or 0) .. " LB"
		end,
		icon = function(entry, parent, props)
			if not entry.icon then return nil end
			props.Parent = parent
			return Kit.IconTile(entry.icon, entry.iconColor or Colors.Gold, props.Size.X.Offset, props)
		end })
	local before = refresh
	refresh = function()
		before()
		screen.refresh()
	end
end
ClientData.Changed:Connect(function(path)
	local key = path[1]
	if modal.isOpen() and (key == "auras"]] } } },
	{ S.Config.Guides, { { "	{ id = \"Inventory\", gui = \"Inventory\", when = \"Root.Group.Panel.Body.Items\", steps = {\n		{ target = \"Root.Group.Panel.TitleRow.Tabs.Items\",", "	{ id = \"Inventory\", gui = \"Inventory\", when = if require(script.Parent.GlowUI).On(\"IconItems\") then nil else \"Root.Group.Panel.Body.Items\", steps = {\n		{ target = if require(script.Parent.GlowUI).On(\"IconItems\") then \"IconItems.GlowRoot.Stage.TabItems\" else \"Root.Group.Panel.TitleRow.Tabs.Items\"," } } },
}
