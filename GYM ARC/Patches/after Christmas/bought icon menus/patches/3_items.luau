-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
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
