-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- SMALL FAULTS (25 Dec, list in Progress/2026-12-25 Everything before the publish.md; switch SmallFixes). Off = as before
local PATCH = {
	{ S.Config.GlowUI, {
		{ "	IconShop = ", "	SmallFixes = false, -- (25 Dec) VIP gift says what it gave, WRESTLE says what to do, the Frost Titan's own picture\n	IconShop = " },
	} },
	-- VIP DAILY GIFT gave no message: every toast is muted (Notify.Reward does nothing), so the words never came. One line in the hint band, once the player is in the game and the band is free
	{ S.UI.Notify, {
		{ "UIBus.GeneticsVisible.Event:Connect(function(visible)\n", [[
-- (25 Dec) a gift given at the join: one line, after PLAY, when the band and the screen are free
function Notify.Gift(text: string)
	task.spawn(function()
		local player = Players.LocalPlayer
		local untilT = os.clock() + 600
		while os.clock() < untilT do
			task.wait(0.5)
			if player:GetAttribute("MenuPlayed") == true and not held and not player:GetAttribute("WindowOpen") and not player:GetAttribute("LiftHud")
				and not UIBus.TopBusy("Toast") and not UIBus.MomentOn() and (not bandText or bandText.Text == "") then
				showBand(text)
				return
			end
		end
	end)
end

UIBus.GeneticsVisible.Event:Connect(function(visible)
]] },
	} },
	{ C.BoostsClient, {
		{ "		Notify.Reward(\"VIP DAILY GIFT\", words, \"star\", Colors.Gold, \"QuestClaim\", \"vipgift\")\n", [[
		Notify.Reward("VIP DAILY GIFT", words, "star", Colors.Gold, "QuestClaim", "vipgift")
		if require(game:GetService("ReplicatedStorage").Shared.Config.GlowUI).On("SmallFixes") then -- (25 Dec: toasts are muted, so nobody was told)
			Notify.Gift("VIP gift: " .. (if info.item then "+" .. tostring(info.count or 1) .. " " .. tostring(info.text) else "+" .. tostring(info.rolls or 1) .. " free trainer roll"))
		end
]] },
	} },
	-- WRESTLE was grey without a reason when nobody sits at a table: the button now says what to do
	{ C.ArmLadderClient, {
		{ "elseif rung.kind == \"boss\" then \"Challenge\" elseif cleared then \"Rematch\" else \"Wrestle\")", "elseif not canGo and require(Shared.Config.GlowUI).On(\"SmallFixes\") then \"Sit at a table\"\n		elseif rung.kind == \"boss\" then \"Challenge\" elseif cleared then \"Rematch\" else \"Wrestle\")" },
	} },
	-- day 24 opened with a trophy: the skin's own picture (the one on the Prizes page)
	{ C.AdventClient, {
		{ "	if r.unlock then return \"trophy\" end\n", "	if r.unlock then\n		local own = Advent.ShopById[r.unlock]\n		return if own and own.image and require(Shared.Config.GlowUI).On(\"SmallFixes\") then own.image else \"trophy\"\n	end\n" },
	} },
	-- words under 12 px on the smallest phone: the tiles at the top right, and the stamina numbers
	{ S.UI.TopBar, { { "Label = 0.22, LabelBottom = 0.05 }", "Label = 0.3, LabelBottom = 0.02 }" },
		{ "tileGui.Enabled = on and not lift and me:GetAttribute(\"MusicOpen\") ~= true end", "tileGui.Enabled = on and not lift and me:GetAttribute(\"MusicOpen\") ~= true and not (me:GetAttribute(\"WindowOpen\") == true and require(script.Parent.Parent.Config.GlowUI).On(\"SmallFixes\")) end -- (25 Dec: the tiles go while any window is open: they looked tappable)" },
		{ "game:GetService(\"Players\").LocalPlayer:GetAttributeChangedSignal(\"MenuTilted\"):Connect(function() refreshVisible() end)\n", "game:GetService(\"Players\").LocalPlayer:GetAttributeChangedSignal(\"MenuTilted\"):Connect(function() refreshVisible() end)\ngame:GetService(\"Players\").LocalPlayer:GetAttributeChangedSignal(\"WindowOpen\"):Connect(function() refreshVisible() end)\n" },
	} },
	{ S.UI.HudBottom, {
		{ "Text = \"0\", Font = \"Number\", TextSize = 12,", "Text = \"0\", Font = \"Number\", TextSize = 17," },
		{ "Text = \"/ 100\", Font = \"Number\", TextSize = 12,", "Text = \"/ 100\", Font = \"Number\", TextSize = 17," },
	} },
	-- found in the Play (25 Dec): words under 12 px on the phone
	{ C.StoryClient, { { "local buttons = New(\"Frame\", { Name = \"Buttons\", LayoutOrder = 6,", "chapterLabel.TextColor3 = Color3.fromHex(\"#2A1E05\") chapterLabel:SetAttribute(\"KeepColor\", true) -- (25 Dec: grey on gold could not be read)\nfor _, line in ipairs({ quote, stake, status }) do line.TextSize = 18 end -- (25 Dec: 10 px on the smallest phone, now 12)\nlocal buttons = New(\"Frame\", { Name = \"Buttons\", LayoutOrder = 6," } } },
	{ C.XmasPassClient, {
		{ "		return item and item.image or \"\", item and item.name or r.unlock\n", "		return item and item.image or \"\", (string.gsub(item and item.name or r.unlock, \"Gingerbread\", \"Ginger Bread\")) -- (two lines: one long word was 8 px on a phone)\n" },
		{ "if twoLines then 30 else 23)", "if twoLines then 38 else 23)" },
		{ "MaxTextSize = if twoLines then 14 else 20", "MaxTextSize = if twoLines then 16 else 20" },
	} },
	{ S.Config.XmasPass, { { "text = \"Train 2 muscle groups\"", "text = \"Train 2 muscles\"" }, { "text = \"Train 4 muscle groups\"", "text = \"Train 4 muscles\"" } } },
	{ C.GeneticsClient, { { "rollsLabel.TextSize = 13\n", "rollsLabel.TextSize = 15 -- (25 Dec: 12 px or more on the smallest phone)\n" } } },
	{ C.PumpShopClient, { { "Name = \"Text\", Text = words, Font = \"Chunky\", TextSize = 11, Position = UDim2.fromOffset(6, 0)", "Name = \"Text\", Text = words, Font = \"Chunky\", TextSize = 13, Position = UDim2.fromOffset(6, 0)" } } },
	{ C.ActiveBoostsClient, { { "MEASURE_LIMIT).X * 1.14) + 8", "MEASURE_LIMIT).X * 1.24) + 10" } } }, -- (PC: "1.12x Stamina" ran past its strip)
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
