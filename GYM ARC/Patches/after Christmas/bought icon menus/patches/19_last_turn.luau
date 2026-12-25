-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- LAST SHORT TURN (25 Dec), after 18_tab_edge: (a) the resize loop in Dress, (b) a refused buy in the Christmas Pass and Starter Pack windows (switch RefusedBuy). Not in the game yet
local PATCH = {
	-- (a) "Maximum event re-entrancy depth exceeded": a size event changed sizes, which fired the next. Now measured in the event, written once per frame in the layout step, as Theme.Overlay does
	{ S.UI.IconMenus.Dress, {
		{ "	if list then list:GetPropertyChangedSignal(\"AbsoluteContentSize\"):Connect(fit) end\n	local function watch(item) if item:IsA(\"TextLabel\") then item:GetPropertyChangedSignal(\"TextBounds\"):Connect(fit) end end\n",
			"	local LayoutStep = require(script.Parent.Parent.Layout)\n	local function later() LayoutStep.Dirty(fit) end -- (25 Dec: never write a size inside a size event)\n	if list then list:GetPropertyChangedSignal(\"AbsoluteContentSize\"):Connect(later) end\n	local function watch(item) if item:IsA(\"TextLabel\") then item:GetPropertyChangedSignal(\"TextBounds\"):Connect(later) end end\n" },
		{ "	button:GetPropertyChangedSignal(\"Size\"):Connect(fit)\n", "	button:GetPropertyChangedSignal(\"Size\"):Connect(later)\n" },
		{ "			button:GetPropertyChangedSignal(\"AbsoluteSize\"):Connect(function() local st = state[button] if st then st.refit(0) end end)\n",
			"			local LayoutStep = require(script.Parent.Parent.Layout)\n			local function resized() local st = state[button] if st and st.face.Parent then st.refit(0) end end\n			button:GetPropertyChangedSignal(\"AbsoluteSize\"):Connect(function() LayoutStep.Dirty(resized) end) -- (25 Dec: as above)\n" },
	} },
	-- (b) the Christmas Pass stays open: the reason lies on its bottom edge for 3 s, like in the Shop
	{ C.XmasPassClient, { { "modal.prewarm = refresh\n", [[
modal.prewarm = refresh
-- (25 Dec) a refused buy says why (switch RefusedBuy)
if require(Shared.Config.GlowUI).On("RefusedBuy") and require(Shared.Config.GlowUI).On("IconSkin") then
	local WHY = { off = "Not on sale right now.", owned = "You already have this.", restricted = "You can't buy this item here.",
		gift = "Your last gift is still on its way. Try again in 2 minutes.", loading = "Still loading. Try again in a moment." }
	local plate = nil
	ReplicatedStorage.Remotes.PlayerEvent.OnClientEvent:Connect(function(kind, info)
		if kind ~= "OfferRefused" or type(info) ~= "table" or not modal.isOpen() then return end
		if plate then plate:Destroy() end
		local M = require(Shared.UI.IconMenus)
		local mine = New("Frame", { Name = "Refused", BackgroundColor3 = Color3.fromHex("#1B1D24"), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.fromOffset(560, 48), ZIndex = 20000, Parent = body })
		plate = mine
		M.Slot(mine, M.Of("Slot"))
		M.Text(mine, WHY[info.reason] or "Try again later.", 18, 12, 14, 536, nil, Enum.TextXAlignment.Center, { Name = "Why", ZIndex = 20000 })
		task.delay(3, function() if mine.Parent then mine:Destroy() end end)
	end)
end
]] } } },
	-- the Starter Pack window closes on the tap, and the refusal came while it was closing: the small card waits for that
	{ C.StarterPackClient, { { "	if showing == \"Starter\" then\n		require(Shared.UI.OfferLog).Buy(STARTER.key, \"SideCard\")\n", "	player:SetAttribute(\"PackBuyAt\", os.clock()) -- (25 Dec, for a refusal: OfferClient)\n	if showing == \"Starter\" then\n		require(Shared.UI.OfferLog).Buy(STARTER.key, \"SideCard\")\n" } } },
	{ C.OfferClient, { { "	if current or UIBus.MenuOpen or UIBus.CoverOpen(player.PlayerGui) then return end -- (over a window it would be hidden at once: the Aura Roll and the Shop say it themselves)\n", [[
	-- (25 Dec) these two windows are not in UIBus.CoverGuis: the Christmas Pass says it itself, the Starter Pack closes on the tap
	local function up(name) local g = player.PlayerGui:FindFirstChild(name) return g ~= nil and g:IsA("ScreenGui") and g.Enabled end
	local function covered() return current or UIBus.MenuOpen or UIBus.CoverOpen(player.PlayerGui) or (require(Shared.Config.GlowUI).On("RefusedBuy") and (up("XmasPass") or up("StarterPack"))) end
	if covered() and os.clock() - (player:GetAttribute("PackBuyAt") or -99) < 8 and require(Shared.Config.GlowUI).On("RefusedBuy") then
		player:SetAttribute("PackBuyAt", nil)
		local stop = os.clock() + 3
		while covered() and os.clock() < stop do task.wait(0.1) end -- (25 Dec: the Starter Pack window is still closing)
	end
	if covered() then return end -- (over a window it would be hidden at once: the Aura Roll, the Shop and the Christmas Pass say it themselves)
]] } } },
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
