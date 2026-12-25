-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- A REFUSED BUY says why (switch RefusedBuy). Notify.Toast is muted, so OfferClient's own message never shows. One line on a steel plate at the bottom of the open Shop, 3 s. Must be ON before gifts go on. Money session, 25 Dec
local PATCH = {
	{ S.Config.GlowUI, { { "	SmallFixes = ", "	RefusedBuy = false, -- (25 Dec) the Shop says why a buy was refused\n	SmallFixes = " } } },
	{ S.UI.GlowStore, { { "	modal.gui:GetPropertyChangedSignal(\"Enabled\"):Connect(function() if modal.isOpen() then api.open() else api.close() end end)\n", [[
	modal.gui:GetPropertyChangedSignal("Enabled"):Connect(function() if modal.isOpen() then api.open() else api.close() end end)
	if M and M.Skin() and require(game:GetService("ReplicatedStorage").Shared.Config.GlowUI).On("RefusedBuy") then
		local WHY = { off = "Not on sale right now.", owned = "You already have this.", restricted = "You can't buy this item here.",
			gift = "Your last gift is still on its way. Try again in 2 minutes.", loading = "Still loading. Try again in a moment." }
		local plate = nil
		game:GetService("ReplicatedStorage").Remotes.PlayerEvent.OnClientEvent:Connect(function(kind, info)
			if kind ~= "OfferRefused" or type(info) ~= "table" or not opened or not ui then return end
			if plate then plate:Destroy() end
			local w = math.min(520, ui.stage.Size.X.Offset - 40)
			local mine = New("Frame", { Name = "Refused", BackgroundColor3 = Color3.fromHex("#1B1D24"), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.fromOffset(w, 48), ZIndex = 20000 }, ui.stage)
			plate = mine
			M.Slot(mine, M.Of("Slot"))
			say(mine, WHY[info.reason] or "Try again later.", 17, 12, 12, w - 24, { Name = "Why", TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 20000 })
			task.delay(3, function() if mine.Parent then mine:Destroy() end end)
		end)
	end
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
