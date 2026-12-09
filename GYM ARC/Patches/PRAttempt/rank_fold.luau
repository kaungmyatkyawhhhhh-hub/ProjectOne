-- (10 Dec, batch 3 #7 + kid sims V8: "RANK UP alone is missed by 88% of kids 7 and under") a rank up that comes with a
-- NEW PR lift folds into the PR banner's line ("135 LB · RANK GOLD III"): no separate RANK UP card on that lift. The
-- first rank ("YOUR RANK") and rank ups without a fresh PR banner keep the card.
local lastPRAt = -math.huge
UIBus.PersonalRecord.Event:Connect(function() lastPRAt = os.clock() end)
local function foldIntoPR(): boolean
	local t0 = os.clock()
	while os.clock() - t0 < 1.2 and os.clock() - lastPRAt > 3 do task.wait(0.1) end
	if not waitingUp or waitingUp.first or os.clock() - lastPRAt > 3 then return false end
	local banner = playerGui:FindFirstChild("PersonalRecord", true)
	local info = banner and banner:IsA("GuiObject") and banner.Visible and banner:FindFirstChild("Info")
	if not (info and info:IsA("TextLabel")) then return false end
	local rank = LiftRanks.Get(waitingUp.to)
	local weight = string.match(info.Text, "^(.-)%s*·") or info.Text
	info.Text = weight .. " · RANK " .. string.upper(tostring(rank.name))
	waitingUp = nil
	return true
end

