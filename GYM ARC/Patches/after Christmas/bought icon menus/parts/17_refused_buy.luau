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
