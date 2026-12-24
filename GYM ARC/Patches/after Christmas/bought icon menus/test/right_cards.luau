-- RIGHT-HAND CARDS check (25 Dec). Run in a Play (Client), returning player on temporary data. Shows every card of the right column in turn and compares its height with what is in it. Must FAIL on v4881.
local UI = game.Players.LocalPlayer.PlayerGui
local out, bad, n = {}, 0, 0
for _, name in { "NextGoal", "DailyTracker", "LaunchTracker", "XmasGoal", "LiftOffTracker" } do
	for _, card in UI:GetDescendants() do
		if card.Name ~= name or not card:IsA("GuiObject") or not card.Parent or card.Parent.Name ~= name .. "Slot" then continue end
		local slot, was, cardWas = card.Parent, card.Parent.Visible, card.Visible
		slot.Visible, card.Visible = true, true
		task.wait(1.2)
		local list = card:FindFirstChildOfClass("UIListLayout")
		local inside = if list then list.AbsoluteContentSize.Y else 0
		local ok = list ~= nil and card.AbsoluteSize.Y <= inside + 24
		n += 1
		if not ok then bad += 1 end
		table.insert(out, (if ok then "PASS " else "FAIL ") .. name .. " high " .. math.floor(card.AbsoluteSize.Y) .. ", inside " .. math.floor(inside))
		slot.Visible, card.Visible = was, cardWas
	end
end
return (if n == 0 then "FAIL no cards found" elseif bad == 0 then "ALL PASS" else bad .. " FAIL") .. "\n" .. table.concat(out, "\n")
